import Metal
import simd
import SwiftUI
import Network
import AVFoundation
import Darwin

/// The kinds of window the app opens; each app is one, and several can be open at once.
enum WindowKind: String, CaseIterable, Sendable {
    case home, browser, media, files, games, places, settings, music, gameControls
    var title: String {
        switch self {
        case .home: return "ZeroXR"
        case .browser: return String(localized: "Browser")
        case .media: return String(localized: "Media")
        case .files: return String(localized: "Files")
        case .games: return String(localized: "Games")
        case .places: return String(localized: "Places")
        case .settings: return String(localized: "Settings")
        case .music: return String(localized: "Music")
        case .gameControls: return String(localized: "Controls")
        }
    }
    var icon: String {
        switch self {
        case .home: return "✦"
        case .browser: return "🌐"
        case .media: return "🖼"
        case .files: return "📁"
        case .games: return "🎮"
        case .places: return "🌄"
        case .settings: return "⚙"
        case .music: return "🎵"
        case .gameControls: return "🎛"
        }
    }
}

/// A window in the scene: a pane for its content, a title bar above with minimize, size and
/// close, and a state. Moved by holding a pinch on its title bar (the window follows the gaze at
/// the distance it was grabbed) or by the bar's move mode, resized with the bar's size buttons.
@MainActor
final class AppWindow {
    let kind: WindowKind
    var pane = BrowserWindow()
    let titleBar: ScenePanel
    var minimized = false
    var moving = false
    /// The bar hidden with the app's own controls (the media viewer's hide), out of the gaze too.
    var barHidden = false
    var grabDistance: Float = 1.3
    var sizeIndex = 1
    /// Extra room above the pane for the app's own bar (the browser's tabs and address).
    var barGap: Float = 0.015
    static let widths: [Float] = [0.95, 1.15, 1.35, 1.6]

    init(kind: WindowKind, device: MTLDevice, aspect: Float) {
        self.kind = kind
        titleBar = ScenePanel(device: device, pixelWidth: 1600, pixelHeight: 150)
        pane.aspect = aspect
        pane.widthMeters = Self.widths[sizeIndex]
        layoutBar()
    }

    func layoutBar() {
        var b: [ScenePanel.Button] = []
        // Only a grab handle: pinch it and drag to move, pull it down and let go to close.
        b.append(.init(id: "title", rect: CGRect(x: 0.3, y: 0.2, width: 0.4, height: 0.6), label: kind.title, wide: true, icon: "line.3.horizontal", style: .pill, accent: moving))
        titleBar.set(buttons: b, version: "bar|\(kind.rawValue)|\(moving)|\(sizeIndex)")
    }

    /// The bar sits above the pane, the same width.
    func placeBar() {
        titleBar.pane.widthMeters = pane.widthMeters
        titleBar.pane.right = pane.right
        titleBar.pane.up = pane.up
        titleBar.pane.centre = pane.centre + pane.up * (pane.heightMeters / 2 + titleBar.pane.heightMeters / 2 + barGap)
    }

    func render() {
        titleBar.render(ButtonsView(size: CGSize(width: 1600, height: 150), buttons: titleBar.buttons, hovered: titleBar.hovered, title: nil, titleHighlight: false, transparent: true))
    }
}

/// The windows and the dock: which are open, where they hang, which has the gaze, the moves
/// and resizes, and the minimized ones as chips on the dock. New windows open to the right of
/// the last, in an arc round the user.
@MainActor
final class WindowManager {
    private(set) var windows: [AppWindow] = []
    private let device: MTLDevice
    private var dragging: AppWindow?
    private var dragStart: Double = 0
    var onClose: ((WindowKind) -> Void)?
    var onFocus: ((WindowKind) -> Void)?

    init(device: MTLDevice) { self.device = device }

    static let lift: Float = 0.04
    func window(_ kind: WindowKind) -> AppWindow? { windows.first { $0.kind == kind } }

    /// Opens a window (or brings it back from the dock), hung ahead of the head or beside the
    /// last window.
    @discardableResult
    func open(_ kind: WindowKind, head: simd_float4x4, aspect: Float, width: Float? = nil, headroom: Float = 0) -> AppWindow {
        if let existing = window(kind) {
            existing.minimized = false
            return existing
        }
        let w = AppWindow(kind: kind, device: device, aspect: aspect)
        if let width { w.pane.widthMeters = width }
        let open = windows.filter { !$0.minimized }
        w.pane.place(ahead: head, distance: kind == .home ? 1.15 : 1.4)
        // A little above the eyes, with the bar over it and what hangs under it both in view: the
        // lenses show about 58 degrees up and down, and 12 cm cut the bar off (owner, 2026-11-08).
        let lift = Self.lift - headroom / 2
        w.pane.centre.y += lift
        if !open.isEmpty {
            // Round the user: the nearest free arc, ahead first, then alternately right and left,
            // where "free" means no open window's arc (its width at its distance, plus a gap)
            // overlaps the new one's. Windows never open through one another.
            let position = head.columns.3.xyz
            let f = -head.columns.2.xyz
            let aheadYaw = atan2(f.x, -f.z)
            let distance: Float = 1.4
            let halfArc = { (width: Float, d: Float) -> Float in atan(width / 2 / max(d, 0.3)) }
            let mine = halfArc(w.pane.widthMeters, distance) + 0.06
            func free(_ yaw: Float) -> Bool {
                for o in open {
                    let to = o.pane.centre - position
                    let oYaw = atan2(to.x, -to.z)
                    let oArc = halfArc(o.pane.widthMeters, simd_length(SIMD3(to.x, 0, to.z)))
                    var d = yaw - oYaw
                    d = atan2(sin(d), cos(d))
                    if abs(d) < mine + oArc { return false }
                }
                return true
            }
            var yaw = aheadYaw
            var found = free(yaw)
            var stepIndex = 1
            while !found && stepIndex < 24 {
                let offset = Float((stepIndex + 1) / 2) * 0.35 * (stepIndex % 2 == 1 ? 1 : -1)
                yaw = aheadYaw + offset
                found = free(yaw)
                stepIndex += 1
            }
            let forward = SIMD3(sin(yaw), 0, -cos(yaw))
            w.pane.centre = position + forward * distance + SIMD3(0, lift, 0)
            w.pane.right = simd_normalize(simd_cross(forward, SIMD3(0, 1, 0)))
            w.pane.up = SIMD3(0, 1, 0)
        }
        w.placeBar()
        windows.append(w)
        log("[Windows] Opened \(kind.rawValue) (\(windows.count) windows)")
        return w
    }

    /// Hangs every open window again in an arc round where the head looks now, in the order they
    /// were in, left to right. A switch between 6DoF and 3DoF (or a fresh world-tracking start)
    /// changes the tracker's frame, which left windows sideways or behind (owner, 2026-11-08).
    func rearrange(head: simd_float4x4) {
        let open = visible
        guard !open.isEmpty else { return }
        // Their order: by the way each faces, round the circular mean.
        let yaws = open.map { w -> Float in let d = -w.pane.normal; return atan2(d.x, -d.z) }
        let meanX = yaws.reduce(0) { $0 + sin($1) }, meanZ = yaws.reduce(0) { $0 + cos($1) }
        let mean = atan2(meanX, meanZ)
        let order = open.indices.sorted { a, b in
            atan2(sin(yaws[a] - mean), cos(yaws[a] - mean)) < atan2(sin(yaws[b] - mean), cos(yaws[b] - mean))
        }
        let position = head.columns.3.xyz
        let f = -head.columns.2.xyz
        let aheadYaw = atan2(f.x, -f.z)
        let distance: Float = 1.4
        let gap: Float = 0.06
        let arcs = order.map { atan(open[$0].pane.widthMeters / 2 / distance) }
        let total = arcs.reduce(0) { $0 + 2 * $1 } + gap * Float(max(order.count - 1, 0))
        var yaw = aheadYaw - total / 2
        for (k, i) in order.enumerated() {
            let w = open[i]
            yaw += arcs[k]
            let forward = SIMD3(sin(yaw), 0, -cos(yaw))
            let lift: Float = w.kind == .gameControls ? -0.3 : Self.lift - w.barGap / 2
            w.pane.centre = position + forward * distance + SIMD3(0, lift, 0)
            w.pane.right = simd_normalize(simd_cross(forward, SIMD3(0, 1, 0)))
            w.pane.up = SIMD3(0, 1, 0)
            w.moving = false
            w.placeBar()
            yaw += arcs[k] + gap
        }
        dragging = nil
        log("[Windows] Rearranged \(open.count) windows round the view")
    }

    func close(_ kind: WindowKind) {
        windows.removeAll { $0.kind == kind }
        onClose?(kind)
        log("[Windows] Closed \(kind.rawValue)")
    }

    func minimize(_ kind: WindowKind) {
        window(kind)?.minimized = true
    }

    var visible: [AppWindow] { windows.filter { !$0.minimized } }
    var minimized: [AppWindow] { windows.filter { $0.minimized } }

    /// A press on a title bar's button.
    func press(_ w: AppWindow, id: String) {
        switch id {
        case "close": close(w.kind)
        case "minimize": w.minimized = true
        case "larger": w.sizeIndex = (w.sizeIndex + 1) % AppWindow.widths.count; w.pane.widthMeters = AppWindow.widths[w.sizeIndex]
        case "move": w.moving.toggle()
        default: break
        }
        w.layoutBar()
        w.placeBar()
    }

    /// Per frame: the gaze over the title bars, holds that drag a window, move mode. Returns the
    /// window whose bar the gaze is on, and whether the select was consumed.
    func frame(head: simd_float4x4, select: Bool, pinchHeld: Bool, time: Double) -> (hovered: AppWindow?, consumed: Bool) {
        let origin = head.columns.3.xyz
        let forward = -head.columns.2.xyz
        var consumed = false
        var hovered: AppWindow?
        for w in visible {
            w.placeBar()
            if !w.barHidden, let hit = w.titleBar.pane.hit(origin: origin, direction: forward) {
                _ = w.titleBar.hover(hit.uv)
                hovered = w
                onFocus?(w.kind)
                if select, let id = w.titleBar.hovered {
                    if id == "title" {
                        // A select on the title starts a drag that lasts while the pinch is held.
                        dragging = w
                        dragStart = time
                        w.grabDistance = simd_length(w.pane.centre - origin)
                    } else {
                        press(w, id: id)
                    }
                    consumed = true
                }
            } else {
                _ = w.titleBar.hover(nil)
            }
            if w.moving {
                w.pane.place(ahead: head, distance: w.grabDistance)
                w.placeBar()
                if select && hovered !== w { w.moving = false; w.layoutBar(); consumed = true }
            }
            w.render()
        }
        if let d = dragging {
            if pinchHeld {
                if time - dragStart > 0.6 {
                    d.pane.place(ahead: head, distance: d.grabDistance)
                    d.placeBar()
                }
            } else {
                dragging = nil
                if time - dragStart > 0.6 && d.pane.centre.y < origin.y - 0.6 { close(d.kind) }
            }
        }
        return (hovered, consumed)
    }
}

/// What the hands are doing this frame, for the Home menu's Hands check page.
struct HandStatus: Equatable, Sendable {
    var left = false
    var right = false
    var pinch = false
    var count = 0
    var hz = 20
    var dof = 6
}

/// The Home menu: the apps as tiles, the open windows, and a lock button.
@MainActor
final class HomeMenu {
    let panel: ScenePanel
    var onLaunch: ((WindowKind) -> Void)?
    var onRecentre: (() -> Void)?
    var liveHands = HandStatus()
    var onOpenWebApp: ((String) -> Void)?
    var onLock: (() -> Void)?
    var onRecord: (() -> Void)?
    var onQuitGame: (() -> Void)?
    var notice: String?
    var onPlay: ((Int) -> Void)?
    var onLensChange: (() -> Void)?
    var recordStart: (() -> Date?)?
    var onWorld: ((String) -> Void)?
    private var page = "home"
    private var openKinds: [WindowKind] = []
    private static let recentKey = "zeroxr.recents"
    private static let network: NWPathMonitor = {
        let monitor = NWPathMonitor()
        monitor.start(queue: .global(qos: .utility))
        return monitor
    }()

    /// The last three apps opened, newest first.
    static func remember(_ kind: WindowKind) {
        guard kind != .home else { return }
        let old = UserDefaults.standard.stringArray(forKey: recentKey) ?? []
        let new = [kind.rawValue] + old.filter { $0 != kind.rawValue }
        UserDefaults.standard.set(Array(new.prefix(3)), forKey: recentKey)
    }

    /// The iPhone's IPv4 address on the Wi-Fi interface, for the future PC streamer to reach.
    private static func wifiAddress() -> String? {
        var address: String?
        var ifaddr: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&ifaddr) == 0, let first = ifaddr else { return nil }
        defer { freeifaddrs(ifaddr) }
        for ptr in sequence(first: first, next: { $0.pointee.ifa_next }) {
            guard let sa = ptr.pointee.ifa_addr else { continue }
            let flags = Int32(ptr.pointee.ifa_flags)
            guard (flags & IFF_UP) != 0, (flags & IFF_LOOPBACK) == 0, sa.pointee.sa_family == UInt8(AF_INET) else { continue }
            guard String(cString: ptr.pointee.ifa_name).hasPrefix("en") else { continue }
            var host = [CChar](repeating: 0, count: Int(NI_MAXHOST))
            if getnameinfo(sa, socklen_t(sa.pointee.sa_len), &host, socklen_t(host.count), nil, 0, NI_NUMERICHOST) == 0 {
                let bytes = host.prefix { $0 != 0 }.map { UInt8(bitPattern: $0) }
                address = String(decoding: bytes, as: UTF8.self)
                break
            }
        }
        return address
    }

    private var status: String {
        let path = Self.network.currentPath
        let link = path.status != .satisfied ? "Offline" : path.usesInterfaceType(.wifi) ? "Wi-Fi" : path.usesInterfaceType(.cellular) ? "Cellular" : "Online"
        let level = UIDevice.current.batteryLevel
        return level < 0 ? link : "\(link)  ·  \(Int((level * 100).rounded()))%"
    }

    init(device: MTLDevice) {
        panel = ScenePanel(device: device, pixelWidth: 1600, pixelHeight: 900)
        UIDevice.current.isBatteryMonitoringEnabled = true
        layout(open: [])
    }

    func layout(open: [WindowKind]) {
        openKinds = open
        var b: [ScenePanel.Button] = []
        func add(_ id: String, _ label: String, _ icon: String?, _ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat,
                 _ style: ScenePanel.Button.Style = .row, on: Bool = false) {
            b.append(.init(id: id, rect: CGRect(x: x, y: y, width: w, height: h), label: label, icon: icon, style: style, accent: on))
        }
        let status = self.status
        let settings = Settings.shared
        let activePage = page == "hands" || page == "calibrate" ? "home" : page
        let nav = [("page:home", "Home", "house.fill"), ("page:library", "Library", "square.grid.2x2.fill"), ("page:games", "Games", "gamecontroller.fill"),
                   ("page:worlds", "Worlds", "sun.max.fill"), ("nav:media", "Video", "play.rectangle.fill"), ("nav:files", "Files", "folder.fill"),
                   ("nav:browser", "Browser", "safari.fill"), ("nav:music", "Music", "music.note"), ("page:steamvr", "SteamVR soon", "link"),
                   ("page:settings", "Settings", "slider.horizontal.3")]
        for (i, n) in nav.enumerated() {
            add(n.0, n.1, n.2, 0.015, 0.27 + CGFloat(i) * 0.065, 0.245, 0.061, on: n.0 == "page:" + activePage)
        }
        let recents = (UserDefaults.standard.stringArray(forKey: Self.recentKey) ?? []).compactMap { WindowKind(rawValue: $0) }
        if page == "library" {
            let apps = [("youtube", "play.rectangle.fill", "YouTube"), ("tiktok", "music.note", "TikTok"), ("discord", "bubble.left.and.bubble.right.fill", "Discord"),
                        ("wx", "message.fill", "WX Chat"), ("spotify", "waveform", "Spotify"), ("twitch", "video.fill", "Twitch"),
                        ("roblox", "gamecontroller.fill", "Roblox"), ("netflix", "play.tv.fill", "Netflix"), ("prime", "film.fill", "Prime Video"),
                        ("instagram", "camera.fill", "Instagram"), ("reddit", "bubble.left.fill", "Reddit"), ("itch", "puzzlepiece.fill", "itch.io")]
            for (i, app) in apps.enumerated() {
                add("webapp:" + app.0, app.2, app.1, 0.292 + CGFloat(i % 4) * 0.174, 0.17 + CGFloat(i / 4) * 0.27, 0.164, 0.25, .tile)
            }
        } else if page == "worlds" {
            let worlds = [("mountain-lake-dawn", "Lake Dawn"), ("treehouse-night", "Treehouse"), ("space-station", "Space Station"),
                          ("japanese-garden-autumn", "Garden"), ("zero-lounge", "ZeroXR Lounge"), ("beach-bungalows-sunset", "Sunset Beach")]
            for (i, w) in worlds.enumerated() {
                add("world:" + w.0, w.1, nil, 0.292 + CGFloat(i % 3) * 0.232, 0.17 + CGFloat(i / 3) * 0.34, 0.224, 0.32)
            }
            add("nav:places", "My photo & all worlds", "mountain.2.fill", 0.45, 0.87, 0.36, 0.09)
        } else if page == "games" {
            // The game library, inside Home. The order matches GameHost's list.
            let names = ["Paint", "Blobs", "Vacuum", "Toys", "Mini golf", "Coaster", "Portal", "Rhythm",
                         "Tower", "Glow garden", "Orbital pong", "Skyline drive", "Blocks", "Balloon Pop", "Neon Slash"]
            let icons = ["paintbrush.pointed.fill", "scope", "wifi", "puzzlepiece.fill", "flag.fill", "gamecontroller.fill", "record.circle", "music.note",
                         "rectangle.stack.fill", "star.fill", "circle.fill", "forward.fill", "shippingbox.fill", "circle.fill", "xmark"]
            for (i, name) in names.enumerated() {
                add("play:\(i)", name, icons[i], 0.292 + CGFloat(i % 5) * 0.138, 0.17 + CGFloat(i / 5) * 0.27, 0.132, 0.25, .tile)
            }
        } else if page == "settings" {
            let store = UserDefaults.standard, laser = store.bool(forKey: "zeroxr.laser"), accent = store.integer(forKey: "zeroxr.accent")
            add("set:look", "Look + pinch", "eye.fill", 0.295, 0.17, 0.33, 0.11, on: !laser)
            add("set:laser", "Hand laser + pinch", "hand.raised.fill", 0.645, 0.17, 0.33, 0.11, on: laser)
            for (i, name) in ["Blue", "Purple", "Green", "Orange"].enumerated() {
                add("set:accent\(i)", name, "paintbrush.pointed.fill", 0.295 + CGFloat(i) * 0.172, 0.32, 0.165, 0.11, on: accent == i)
            }
            add("set:lenswidget", "Lens widget", "eyeglasses", 0.295, 0.47, 0.33, 0.11, on: !store.bool(forKey: "zeroxr.hideLens"))
            add("set:battery", "Battery widget", "wifi", 0.645, 0.47, 0.33, 0.11, on: !store.bool(forKey: "zeroxr.hideBattery"))
            add("page:calibrate", "Lens calibration", "scope", 0.295, 0.62, 0.68, 0.11)
            add("set:break", "Break reminder", "moon.zzz.fill", 0.295, 0.77, 0.33, 0.11, on: !store.bool(forKey: "zeroxr.noBreak"))
            add("nav:settings", "All settings", "gearshape.fill", 0.645, 0.77, 0.33, 0.11)
        } else if page == "calibrate" {
            let gap = UserDefaults.standard.double(forKey: "zeroxr.lensGap")
            let size = UserDefaults.standard.double(forKey: "zeroxr.lensSize")
            let curve = UserDefaults.standard.object(forKey: "zeroxr.lensDistort") as? Double ?? 100
            add("lens:gap-", "Gap −", "minus", 0.295, 0.55, 0.16, 0.10)
            add("lens:gap+", "Gap +", "plus", 0.46, 0.55, 0.16, 0.10)
            add("lens:size-", "Size −", "minus", 0.625, 0.55, 0.16, 0.10)
            add("lens:size+", "Size +", "plus", 0.79, 0.55, 0.16, 0.10)
            add("lens:distort-", "Curve −", "minus", 0.295, 0.675, 0.33, 0.105)
            add("lens:distort+", "Curve +", "plus", 0.645, 0.675, 0.33, 0.105)
            add("lens:values", String(format: "Gap %+.0f mm · Size %+.0f° · Curve %.0f%%", gap, size, curve), "scope", 0.295, 0.79, 0.68, 0.07, .label)
            add("lens:reset", "Reset lens", "arrow.counterclockwise", 0.295, 0.875, 0.33, 0.095)
            add("page:home", "Back", "chevron.left", 0.645, 0.875, 0.33, 0.095)
        } else if page == "hands" {
            let h = liveHands
            add("hand:left", "Left hand", "hand.raised.fill", 0.295, 0.16, 0.21, 0.24, .tile, on: h.left)
            add("hand:right", "Right hand", "hand.raised.fill", 0.53, 0.16, 0.21, 0.24, .tile, on: h.right)
            add("hand:pinch", "Pinch", "hand.pinch.fill", 0.765, 0.16, 0.21, 0.24, .tile, on: h.pinch)
            add("set:showhands", "Show hands", "eye.fill", 0.295, 0.43, 0.21, 0.24, .tile, on: settings.showHandsLive)
            add("handhz:-", "Rate −", "minus", 0.53, 0.43, 0.21, 0.24, .tile)
            add("handhz:+", "Rate +", "plus", 0.765, 0.43, 0.21, 0.24, .tile)
            add("hand:recentre", "Recentre", "scope", 0.295, 0.70, 0.33, 0.13)
            add("page:home", "Back", "chevron.left", 0.645, 0.70, 0.33, 0.13)
            add("hand:live", "\(h.count)/2 hands · \(h.hz)/s · \(h.dof == 3 ? "3DoF" : "6DoF")", "hand.raised", 0.295, 0.855, 0.68, 0.065, .label)
            add("hand:tip", "25–60 cm away · palms to the camera · pinch to select", "lightbulb.fill", 0.295, 0.935, 0.68, 0.055, .label)
        } else if page == "steamvr" {
            let path = Self.network.currentPath
            let wifi = path.status == .satisfied && path.usesInterfaceType(.wifi)
            add("steam:wifi", wifi ? "Wi-Fi ready" : path.status == .satisfied ? "Use Wi-Fi" : "Offline", "wifi", 0.295, 0.17, 0.33, 0.22, .tile, on: wifi)
            add("steam:ip", Self.wifiAddress().map { "iPhone \($0)" } ?? "No Wi-Fi address", "network", 0.645, 0.17, 0.33, 0.22, .tile, on: wifi)
            add("steam:soon", "SteamVR Link · coming soon", "link", 0.295, 0.42, 0.68, 0.13, on: true)
            add("steam:note", "Stream PC VR over Wi-Fi — Gorilla Tag included", "gamecontroller.fill", 0.295, 0.57, 0.68, 0.075, .label)
            add("steam:now", "PC streaming is not in this build yet", "info.circle.fill", 0.295, 0.655, 0.68, 0.075, .label)
            add("steam:settings", "Open iPhone Wi-Fi settings", "gearshape.fill", 0.295, 0.77, 0.33, 0.11)
            add("page:home", "Back", "chevron.left", 0.645, 0.77, 0.33, 0.11)
        } else {
            add("page:games", "Game library", "play.fill", 0.295, 0.28, 0.68, 0.10, on: true)
            add("page:hands", "Hands check", "hand.raised.fill", 0.295, 0.405, 0.33, 0.10)
            add("page:calibrate", "Lens tuning", "scope", 0.645, 0.405, 0.33, 0.10)
            add("page:steamvr", "SteamVR Link · soon", "link", 0.295, 0.53, 0.68, 0.10)
            for (i, kind) in recents.enumerated() {
                add("recent:" + kind.rawValue, kind.title, kind.icon, 0.295 + CGFloat(i) * 0.23, 0.66, 0.22, 0.10)
            }
        }
        // Squeeze the page to the left, to leave room for the separate quick-settings island.
        b = b.map { button -> ScenePanel.Button in
            guard button.rect.minX > 0.27 else { return button }
            let r = button.rect
            return ScenePanel.Button(id: button.id, rect: CGRect(x: 0.275 + (r.minX - 0.292) * 0.655, y: r.minY, width: r.width * 0.655, height: r.height),
                         label: button.label, icon: button.icon, style: button.style, accent: button.accent)
        }
        if !UserDefaults.standard.bool(forKey: "zeroxr.hideBattery") { add("status", status, "wifi", 0.765, 0.21, 0.22, 0.07, .label) }
        let started = recordStart?()
        let seconds = started.map { max(0, Int(Date().timeIntervalSince($0))) } ?? 0
        add("record", started == nil ? "Record" : String(format: "Stop  %02d:%02d", seconds / 60, seconds % 60),
            "record.circle", 0.765, 0.30, 0.108, 0.12, on: started != nil)
        let torchOn = AVCaptureDevice.default(for: .video)?.torchMode == .on
        add("torch", "Light", "sun.horizon.fill", 0.877, 0.30, 0.108, 0.12, on: torchOn)
        if let notice {
            if notice.hasPrefix("It’s dark") {
                add("status:notice", notice, "eye.fill", 0.295, 0.015, 0.33, 0.11, on: true)
                add("notice:light", "Turn on light", "sun.max.fill", 0.645, 0.015, 0.2, 0.11, on: true)
                add("notice:ok", "Cancel", "xmark", 0.855, 0.015, 0.12, 0.11)
            } else {
                add("notice:ok", notice, "eye.fill", 0.295, 0.015, 0.68, 0.11, on: true)
            }
        }
        add("bright:down", "Dim", "sun.min.fill", 0.765, 0.44, 0.108, 0.15, .tile)
        add("bright:up", "Bright", "sun.max.fill", 0.877, 0.44, 0.108, 0.15, .tile)
        if !UserDefaults.standard.bool(forKey: "zeroxr.hideLens") { for (i, l) in [("lens:gap-", "Gap −"), ("lens:gap+", "Gap +"), ("lens:size-", "Size −"), ("lens:size+", "Size +")].enumerated() {
            add(l.0, l.1, nil, 0.765 + CGFloat(i % 2) * 0.112, 0.62 + CGFloat(i / 2) * 0.105, 0.108, 0.095)
        } }
        if open.contains(.games) { add("quit", "Quit game", "xmark", 0.765, 0.85, 0.22, 0.11) }
        let minute = Int(Date().timeIntervalSince1970 / (started == nil ? 60 : 1))
        let prefs = ["zeroxr.laser", "zeroxr.accent", "zeroxr.hideLens", "zeroxr.hideBattery", "zeroxr.noBreak"].map { String(UserDefaults.standard.integer(forKey: $0)) }.joined()
        let lensKey = "\(UserDefaults.standard.double(forKey: "zeroxr.lensGap"))|\(UserDefaults.standard.double(forKey: "zeroxr.lensSize"))|\(UserDefaults.standard.object(forKey: "zeroxr.lensDistort") as? Double ?? 100)"
        let handKey = page == "hands" ? "\(liveHands.left)|\(liveHands.right)|\(liveHands.pinch)|\(liveHands.count)|\(liveHands.hz)|\(liveHands.dof)|\(Settings.shared.showHandsLive)" : ""
        let steamKey = page == "steamvr" ? "\(Self.wifiAddress() ?? "")|\(String(describing: Self.network.currentPath.status))|\(Self.network.currentPath.usesInterfaceType(.wifi))" : ""
        panel.set(buttons: b, version: "zerohome|\(prefs)|\(notice ?? "")|\(torchOn)|\(page)|\(minute)|\(status)|\(lensKey)|\(handKey)|\(steamKey)|\(open.map(\.rawValue).joined())|\(recents.map(\.rawValue).joined())")
    }

    func press(_ id: String) -> Bool {
        if id.hasPrefix("app:"), let kind = WindowKind(rawValue: String(id.dropFirst(4))) { onLaunch?(kind); return true }
        if id.hasPrefix("nav:"), let kind = WindowKind(rawValue: String(id.dropFirst(4))) { onLaunch?(kind); return true }
        if id.hasPrefix("dock:"), let kind = WindowKind(rawValue: String(id.dropFirst(5))) { onLaunch?(kind); return true }
        if id.hasPrefix("lens:") {
            if id == "lens:reset" {
                UserDefaults.standard.set(0, forKey: "zeroxr.lensGap")
                UserDefaults.standard.set(0, forKey: "zeroxr.lensSize")
                UserDefaults.standard.set(100, forKey: "zeroxr.lensDistort")
                onLensChange?()
                return false
            }
            let key: String, limit: Double, step: Double, floor: Double
            if id.hasPrefix("lens:gap") { key = "zeroxr.lensGap"; limit = 10; step = 2; floor = -10 }
            else if id.hasPrefix("lens:size") { key = "zeroxr.lensSize"; limit = 12; step = 4; floor = -12 }
            else { key = "zeroxr.lensDistort"; limit = 200; step = 5; floor = 0 }
            let current = key == "zeroxr.lensDistort" ? (UserDefaults.standard.object(forKey: key) as? Double ?? 100) : UserDefaults.standard.double(forKey: key)
            UserDefaults.standard.set(min(limit, max(floor, current + (id.hasSuffix("+") ? step : -step))), forKey: key)
            onLensChange?()
            return false
        }
        if id == "set:showhands" { Settings.shared.showHandsLive.toggle(); return false }
        if id == "handhz:-" { Settings.shared.handHzLive = max(5, Settings.shared.handHzLive - 5); return false }
        if id == "handhz:+" { Settings.shared.handHzLive = min(60, Settings.shared.handHzLive + 5); return false }
        if id == "hand:recentre" { onRecentre?(); return false }
        if id == "steam:settings" || id == "steam:wifi" || id == "steam:ip" {
            if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) }
            return false
        }
        if id.hasPrefix("set:") {
            let store = UserDefaults.standard
            switch id {
            case "set:break": store.set(!store.bool(forKey: "zeroxr.noBreak"), forKey: "zeroxr.noBreak")
            case "set:look": store.set(false, forKey: "zeroxr.laser")
            case "set:laser": store.set(true, forKey: "zeroxr.laser")
            case "set:lenswidget": store.set(!store.bool(forKey: "zeroxr.hideLens"), forKey: "zeroxr.hideLens")
            case "set:battery": store.set(!store.bool(forKey: "zeroxr.hideBattery"), forKey: "zeroxr.hideBattery")
            default: store.set(Int(String(id.suffix(1))) ?? 0, forKey: "zeroxr.accent")
            }
            return false
        }
        if id.hasPrefix("page:") { page = String(id.dropFirst(5)); return false }
        if id.hasPrefix("world:") { onWorld?(String(id.dropFirst(6))); return false }
        if id.hasPrefix("recent:"), let kind = WindowKind(rawValue: String(id.dropFirst(7))) { onLaunch?(kind); return true }
        if id == "hero:games" { onLaunch?(.games); return true }
        if id == "more:library" { onLaunch?(.games); return true }
        if id == "more:worlds" { onLaunch?(.places); return true }
        if id.hasPrefix("webapp:") {
            let app = String(id.dropFirst("webapp:".count))
            let urls = [
                "youtube": "https://www.youtube.com/",
                "tiktok": "https://www.tiktok.com/",
                "discord": "https://discord.com/app",
                "wx": "https://wx.lovable.app/",
                "spotify": "https://open.spotify.com/",
                "twitch": "https://www.twitch.tv/",
                "roblox": "https://www.roblox.com/",
                "netflix": "https://www.netflix.com/",
                "prime": "https://www.primevideo.com/",
                "reddit": "https://www.reddit.com/",
                "instagram": "https://www.instagram.com/",
                "itch": "https://itch.io/games"
            ]
            if let url = urls[app] { onOpenWebApp?(url); return true }
        }
        if id == "quick:settings" || id.hasPrefix("quick:") { onLaunch?(.settings); return true }
        if id == "lock" { onLock?(); return true }
        if id == "record" { onRecord?(); return false }
        if id == "notice:ok" { notice = nil; return false }
        if id.hasPrefix("play:"), let index = Int(id.dropFirst(5)) { onPlay?(index); return true }
        if id == "torch" || id == "notice:light" {
            if id == "notice:light" { notice = nil }
            if let camera = AVCaptureDevice.default(for: .video), camera.hasTorch, (try? camera.lockForConfiguration()) != nil {
                camera.torchMode = id == "torch" && camera.torchMode == .on ? .off : .on
                camera.unlockForConfiguration()
            }
            return false
        }
        if id == "quit" { onQuitGame?(); return false }
        if id == "bright:down" || id == "bright:up" {
            let screen = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.screen }.first
            if let screen { screen.brightness = min(1, max(0.1, screen.brightness + (id == "bright:up" ? 0.1 : -0.1))) }
            return false
        }
        return id == "close"
    }

    func render() {
        let title = page == "games" ? "Games" : page == "settings" ? "Settings" : page == "calibrate" ? "Calibration" : page == "hands" ? "Hands check" : page == "steamvr" ? "SteamVR Link" : page == "quick" ? "Controls" : page == "library" ? "App Library" : page == "worlds" ? "Worlds" : "Home"
        panel.render(ZeroHomeView(buttons: panel.buttons, hovered: panel.hovered, title: title, clock: Date()))
    }
}
