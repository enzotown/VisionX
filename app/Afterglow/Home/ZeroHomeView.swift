import SwiftUI
import UIKit

/// ZeroXR Home: a floating Horizon OS / visionOS style shell. A tall glass sidebar on the left,
/// a large glass content window beside it, and a Control Center panel on the right with a big
/// clock, quick toggles and sliders. Every control is still the same `ScenePanel.Button` the gaze
/// and pinch system already knows, so what is drawn is exactly what can be pressed.
struct ZeroHomeView: View {
    let buttons: [ScenePanel.Button]
    let hovered: String?
    let title: String
    let clock: Date

    /// Four accent colours (Settings still offers all of them); the default is clean blue.
    private static let accents: [Color] = [
        Color(red: 0.16, green: 0.50, blue: 1.00),
        Color(red: 0.58, green: 0.40, blue: 0.98),
        Color(red: 0.14, green: 0.72, blue: 0.68),
        Color(red: 0.98, green: 0.60, blue: 0.22),
    ]

    @MainActor static var images: [String: UIImage] = [:]
    @MainActor static func world(_ name: String) -> UIImage? {
        if let cached = images[name] { return cached }
        guard let url = Bundle.main.url(forResource: name, withExtension: "jpg", subdirectory: "Places"),
              let image = UIImage(contentsOfFile: url.path)?.preparingThumbnail(of: CGSize(width: 512, height: 256)) else { return nil }
        images[name] = image
        return image
    }

    private var accent: Color { Self.accents[min(3, max(0, UserDefaults.standard.integer(forKey: "zeroxr.accent")))] }

    var body: some View {
        ZStack(alignment: .topLeading) {
            backdrop
            if title == "Calibration" { calibrationPattern }
            chrome
            ForEach(buttons, id: \.id) { button in
                let r = rect(button)
                item(button, r)
                    .frame(width: r.width, height: r.height)
                    .scaleEffect(hovered == button.id && button.style != .label ? 1.035 : 1)
                    .position(x: r.midX, y: r.midY)
            }
        }
        .foregroundStyle(.white)
        .frame(width: 1600, height: 900)
    }

    private func rect(_ button: ScenePanel.Button) -> CGRect {
        CGRect(x: button.rect.minX * 1600, y: button.rect.minY * 900,
               width: button.rect.width * 1600, height: button.rect.height * 900)
    }

    private func isSide(_ b: ScenePanel.Button) -> Bool { b.rect.minX < 0.27 }
    private func isControl(_ b: ScenePanel.Button) -> Bool { b.rect.minX > 0.75 }

    // MARK: - Backdrop and floating windows

    private var backdrop: some View {
        ZStack(alignment: .topLeading) {
            LinearGradient(colors: [Color(red: 0.035, green: 0.045, blue: 0.075), Color(red: 0.012, green: 0.016, blue: 0.030), .black],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
            RadialGradient(colors: [accent.opacity(0.24), .clear], center: .center, startRadius: 10, endRadius: 520)
                .frame(width: 1100, height: 800).position(x: 760, y: 180)
            RadialGradient(colors: [Color(red: 0.42, green: 0.24, blue: 0.82).opacity(0.16), .clear], center: .center, startRadius: 10, endRadius: 460)
                .frame(width: 900, height: 900).position(x: 120, y: 820)
            window(x: 24, y: 20, w: 1152, h: 860, radius: 44)
            window(x: 1200, y: 20, w: 376, h: 860, radius: 44)
        }
        .frame(width: 1600, height: 900, alignment: .topLeading)
    }

    /// One visionOS-style glass window: translucent dark fill, top sheen, hairline rim, soft shadow.
    private func window(x: CGFloat, y: CGFloat, w: CGFloat, h: CGFloat, radius: CGFloat) -> some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        return ZStack {
            shape.fill(LinearGradient(colors: [Color(red: 0.13, green: 0.15, blue: 0.21).opacity(0.86),
                                               Color(red: 0.045, green: 0.055, blue: 0.085).opacity(0.92)],
                                      startPoint: .topLeading, endPoint: .bottomTrailing))
            shape.fill(LinearGradient(colors: [.white.opacity(0.10), .clear, .white.opacity(0.025)],
                                      startPoint: .topLeading, endPoint: .bottomTrailing))
            shape.strokeBorder(LinearGradient(colors: [.white.opacity(0.42), .white.opacity(0.06), .white.opacity(0.16)],
                                              startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 2)
            // Curved-screen shading: darker at the bent edges, a soft vertical highlight.
            shape.fill(LinearGradient(colors: [.black.opacity(0.34), .clear, .white.opacity(0.05), .clear, .black.opacity(0.34)], startPoint: .leading, endPoint: .trailing))
            shape.fill(LinearGradient(colors: [.white.opacity(0.08), .clear], startPoint: .top, endPoint: .center))
        }
        .frame(width: w, height: h)
        .rotation3DEffect(.degrees(x < 800 ? 1.6 : -1.6), axis: (x: 0, y: 1, z: 0), perspective: 0.28)
        .shadow(color: .black.opacity(0.55), radius: 34, y: 18)
        .position(x: x + w / 2, y: y + h / 2)
    }

    /// Static chrome that is not a button: brand, rail divider, page title and the big clock.
    private var chrome: some View {
        ZStack(alignment: .topLeading) {
            // Sidebar brand
            Image("ZeroLogo").resizable().frame(width: 74, height: 74).clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(.white.opacity(0.28), lineWidth: 1.5))
                .shadow(color: accent.opacity(0.55), radius: 18, y: 4)
                .position(x: 86, y: 86)
            VStack(alignment: .leading, spacing: 2) {
                Text("ZeroXR").font(.system(size: 38, weight: .bold, design: .rounded))
                Text("Powered by ZeroOS").font(.system(size: 16, weight: .medium)).foregroundStyle(.white.opacity(0.46))
            }
            .position(x: 250, y: 86)
            Text("NAVIGATION").font(.system(size: 15, weight: .bold)).tracking(2.4).foregroundStyle(.white.opacity(0.34))
                .frame(width: 360, alignment: .leading).position(x: 210, y: 158)
            // Rail divider
            Rectangle().fill(LinearGradient(colors: [.clear, .white.opacity(0.14), .clear], startPoint: .top, endPoint: .bottom))
                .frame(width: 2, height: 720).position(x: 436, y: 470)

            // Content heading
            VStack(alignment: .leading, spacing: 6) {
                Text(title).font(.system(size: 62, weight: .bold, design: .rounded)).lineLimit(1)
                Text(subtitle).font(.system(size: 22, weight: .medium)).foregroundStyle(.white.opacity(0.52)).lineLimit(1)
            }
            .frame(width: 680, alignment: .leading).position(x: 780, y: 78)

            // Control Center clock
            VStack(spacing: 2) {
                Text(clock, format: .dateTime.hour().minute()).font(.system(size: 78, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                Text(clock, format: .dateTime.weekday(.wide).day().month(.wide)).font(.system(size: 20, weight: .medium)).foregroundStyle(.white.opacity(0.55))
            }
            .position(x: 1388, y: 100)
        }
        .frame(width: 1600, height: 900, alignment: .topLeading)
    }

    private var subtitle: String {
        switch title {
        case "Home": return "Your spatial dashboard"
        case "Games": return "Pick a game and jump in"
        case "Settings": return "Look, comfort and device"
        case "Calibration": return "Align the two lenses"
        case "Hands check": return "Live hand tracking"
        case "SteamVR Link": return "PC streaming is coming"
        case "Controls": return "Quick controls"
        case "App Library": return "Web apps and services"
        case "Worlds": return "360° places to visit"
        default: return "ZeroXR"
        }
    }

    /// Line up the two eyes: with Gap and Curve set well, the two images of the cross and the
    /// circles become one sharp cross, and the grid lines stay straight to the edges.
    private var calibrationPattern: some View {
        ZStack {
            Path { p in
                for i in 1..<10 {
                    let x = CGFloat(i) * 160
                    p.move(to: CGPoint(x: x, y: 120)); p.addLine(to: CGPoint(x: x, y: 780))
                }
                for j in 1..<7 {
                    let y = 120 + CGFloat(j) * 110
                    p.move(to: CGPoint(x: 200, y: y)); p.addLine(to: CGPoint(x: 1280, y: y))
                }
            }
            .stroke(Color(red: 0.35, green: 0.7, blue: 1).opacity(0.16), lineWidth: 2)
            Path { p in
                p.move(to: CGPoint(x: 390, y: 450)); p.addLine(to: CGPoint(x: 1090, y: 450))
                p.move(to: CGPoint(x: 740, y: 150)); p.addLine(to: CGPoint(x: 740, y: 750))
                for r in [100.0, 200.0, 290.0] { p.addEllipse(in: CGRect(x: 740 - r, y: 450 - r, width: r * 2, height: r * 2)) }
            }
            .stroke(Color.white.opacity(0.8), lineWidth: 4)
        }
        .frame(width: 1600, height: 900)
    }

    // MARK: - Controls

    @ViewBuilder private func item(_ button: ScenePanel.Button, _ r: CGRect) -> some View {
        if button.id == "status" || button.style == .label {
            labelRow(button, r)
        } else if button.id == "page:games" {
            hero(button, r)
        } else if button.id.hasPrefix("world:") {
            worldTile(button, r)
        } else if button.style == .tile {
            tile(button, r)
        } else {
            row(button, r)
        }
    }

    /// Featured hero card, like the environment grid in Horizon OS: artwork behind, title and a
    /// blue Launch pill in front.
    private func hero(_ button: ScenePanel.Button, _ r: CGRect) -> some View {
        let lit = hovered == button.id
        let shape = RoundedRectangle(cornerRadius: 24, style: .continuous)
        return ZStack(alignment: .leading) {
            if let image = Self.world("space-station") {
                Image(uiImage: image).resizable().aspectRatio(contentMode: .fill).frame(width: r.width, height: r.height).clipped()
            }
            LinearGradient(colors: [.black.opacity(0.72), .black.opacity(0.25), accent.opacity(0.35)], startPoint: .leading, endPoint: .trailing)
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("FEATURED").font(.system(size: 14, weight: .bold)).tracking(2.2).foregroundStyle(.white.opacity(0.7))
                    Text(button.label).font(.system(size: 38, weight: .bold, design: .rounded))
                    Text("15 games ready to play").font(.system(size: 19, weight: .medium)).foregroundStyle(.white.opacity(0.72))
                }
                Spacer(minLength: 0)
                Text("Launch").font(.system(size: 24, weight: .bold, design: .rounded))
                    .padding(.horizontal, 26).padding(.vertical, 12)
                    .background(LinearGradient(colors: [accent, accent.opacity(0.75)], startPoint: .topLeading, endPoint: .bottomTrailing), in: Capsule())
                    .shadow(color: accent.opacity(0.55), radius: 16, y: 4)
            }
            .padding(.horizontal, 28)
        }
        .frame(width: r.width, height: r.height)
        .clipShape(shape)
        .overlay(shape.strokeBorder(lit ? accent : .white.opacity(0.22), lineWidth: lit ? 4 : 1.5))
        .shadow(color: accent.opacity(lit ? 0.5 : 0.2), radius: lit ? 26 : 14, y: 6)
    }

    private func worldTile(_ button: ScenePanel.Button, _ r: CGRect) -> some View {
        let lit = hovered == button.id
        let shape = RoundedRectangle(cornerRadius: min(26, r.height * 0.16), style: .continuous)
        return ZStack(alignment: .bottomLeading) {
            if let image = Self.world(String(button.id.dropFirst(6))) {
                Image(uiImage: image).resizable().aspectRatio(contentMode: .fill).frame(width: r.width, height: r.height).clipped()
            } else {
                LinearGradient(colors: [Color(red: 0.18, green: 0.30, blue: 0.55), Color(red: 0.08, green: 0.12, blue: 0.24)], startPoint: .topLeading, endPoint: .bottomTrailing)
            }
            LinearGradient(colors: [.clear, .black.opacity(0.80)], startPoint: .center, endPoint: .bottom)
            Text(button.label).font(.system(size: max(24, min(34, r.height * 0.17)), weight: .semibold, design: .rounded)).padding(18)
        }
        .clipShape(shape)
        .overlay(shape.strokeBorder(lit ? accent : Color.white.opacity(0.18), lineWidth: lit ? 5 : 2))
        .shadow(color: lit ? accent.opacity(0.45) : .black.opacity(0.35), radius: lit ? 24 : 12, y: 6)
    }

    private func tile(_ button: ScenePanel.Button, _ r: CGRect) -> some View {
        let lit = hovered == button.id
        let color = accent
        if isControl(button) {
            // Control Center quick toggles: round glass button with the name beneath.
            let d = min(r.width * 0.72, r.height * 0.68)
            return AnyView(VStack(spacing: 8) {
                Circle()
                    .fill(button.accent ? AnyShapeStyle(LinearGradient(colors: [color, color.opacity(0.68)], startPoint: .topLeading, endPoint: .bottomTrailing)) : AnyShapeStyle(Color.white.opacity(lit ? 0.20 : 0.09)))
                    .overlay(Circle().strokeBorder(.white.opacity(lit ? 0.85 : 0.18), lineWidth: lit ? 3 : 1.5))
                    .overlay(ZeroIcon(name: button.icon ?? "circle.fill", size: d * 0.42).foregroundStyle(.white))
                    .frame(width: d, height: d)
                    .shadow(color: button.accent ? color.opacity(0.55) : .clear, radius: 18, y: 4)
                Text(button.label).font(.system(size: max(15, min(21, r.height * 0.19)), weight: .semibold, design: .rounded))
                    .lineLimit(1).minimumScaleFactor(0.6).foregroundStyle(.white.opacity(0.9))
            }
            .frame(width: r.width, height: r.height))
        }
        let shape = RoundedRectangle(cornerRadius: min(28, r.height * 0.22), style: .continuous)
        return AnyView(VStack(spacing: 12) {
            RoundedRectangle(cornerRadius: min(22, r.height * 0.16), style: .continuous)
                .fill(button.accent ? AnyShapeStyle(LinearGradient(colors: [color, color.opacity(0.66)], startPoint: .topLeading, endPoint: .bottomTrailing)) : AnyShapeStyle(Color.white.opacity(lit ? 0.18 : 0.09)))
                .overlay(ZeroIcon(name: button.icon ?? "square.grid.2x2.fill", size: r.height * 0.20).foregroundStyle(.white))
                .frame(width: r.height * 0.40, height: r.height * 0.40)
                .shadow(color: button.accent ? color.opacity(0.5) : .clear, radius: 16, y: 4)
            Text(button.label).font(.system(size: max(20, min(30, r.height * 0.16)), weight: .semibold, design: .rounded)).lineLimit(1).minimumScaleFactor(0.55)
        }
        .padding(8)
        .frame(width: r.width, height: r.height)
        .background(LinearGradient(colors: [.white.opacity(lit ? 0.17 : 0.075), .white.opacity(0.03)], startPoint: .topLeading, endPoint: .bottomTrailing), in: shape)
        .overlay(shape.strokeBorder(lit ? color : Color.white.opacity(0.11), lineWidth: lit ? 3 : 1.5))
        .shadow(color: lit ? color.opacity(0.32) : .black.opacity(0.22), radius: 16, y: 6))
    }

    private func row(_ button: ScenePanel.Button, _ r: CGRect) -> some View {
        let lit = hovered == button.id
        let color = accent
        let shape = RoundedRectangle(cornerRadius: min(20, r.height * 0.34), style: .continuous)
        if isSide(button) {
            return AnyView(HStack(spacing: 16) {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(button.accent ? Color.white.opacity(0.22) : Color.white.opacity(lit ? 0.16 : 0.08))
                    .overlay(ZeroIcon(name: button.icon ?? "circle.fill", size: 24).foregroundStyle(.white))
                    .frame(width: 40, height: 40)
                Text(button.label).font(.system(size: 27, weight: button.accent ? .bold : .semibold, design: .rounded)).lineLimit(1).minimumScaleFactor(0.6)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 16)
            .frame(width: r.width, height: r.height)
            .background(button.accent ? AnyShapeStyle(LinearGradient(colors: [color, color.opacity(0.72)], startPoint: .leading, endPoint: .trailing)) : AnyShapeStyle(Color.white.opacity(lit ? 0.14 : 0.035)), in: shape)
            .overlay(shape.strokeBorder(button.accent ? Color.white.opacity(0.30) : Color.white.opacity(lit ? 0.28 : 0.07), lineWidth: lit || button.accent ? 2.5 : 1))
            .shadow(color: button.accent ? color.opacity(0.50) : .clear, radius: 18, y: 5))
        }
        if isControl(button) {
            return AnyView(HStack(spacing: 8) {
                if let icon = button.icon { ZeroIcon(name: icon, size: min(24, r.height * 0.34)) }
                Text(button.label).font(.system(size: max(18, min(26, r.height * 0.34)), weight: .semibold, design: .rounded)).lineLimit(1).minimumScaleFactor(0.55)
            }
            .frame(width: r.width, height: r.height)
            .background(Color.white.opacity(button.accent ? 0.20 : lit ? 0.16 : 0.07), in: shape)
            .overlay(shape.strokeBorder(button.accent ? color : Color.white.opacity(lit ? 0.5 : 0.12), lineWidth: button.accent || lit ? 2.5 : 1))
            .shadow(color: button.accent ? color.opacity(0.4) : .clear, radius: 14, y: 4))
        }
        return AnyView(HStack(spacing: 18) {
            if let icon = button.icon {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(button.accent ? Color.white.opacity(0.22) : Color.white.opacity(0.09))
                    .overlay(ZeroIcon(name: icon, size: 30).foregroundStyle(.white))
                    .frame(width: 54, height: 54)
            }
            Text(button.label).font(.system(size: max(24, min(34, r.height * 0.38)), weight: .semibold, design: .rounded)).lineLimit(1).minimumScaleFactor(0.55)
            Spacer(minLength: 0)
            ZeroIcon(name: "chevron.right", size: 26).foregroundStyle(.white.opacity(0.45))
        }
        .padding(.horizontal, 22)
        .frame(width: r.width, height: r.height)
        .background(button.accent ? AnyShapeStyle(LinearGradient(colors: [color, color.opacity(0.70)], startPoint: .leading, endPoint: .trailing)) : AnyShapeStyle(LinearGradient(colors: [.white.opacity(lit ? 0.16 : 0.075), .white.opacity(0.03)], startPoint: .topLeading, endPoint: .bottomTrailing)), in: shape)
        .overlay(shape.strokeBorder(button.accent ? Color.white.opacity(0.28) : Color.white.opacity(lit ? 0.5 : 0.10), lineWidth: lit || button.accent ? 2.5 : 1))
        .shadow(color: button.accent ? color.opacity(0.42) : .black.opacity(lit ? 0.3 : 0), radius: 18, y: 6))
    }

    private func labelRow(_ button: ScenePanel.Button, _ r: CGRect) -> some View {
        let control = isControl(button)
        return HStack(spacing: 10) {
            if button.id == "status" {
                Circle().fill(Color(red: 0.30, green: 0.86, blue: 0.58)).frame(width: 12, height: 12)
                    .shadow(color: Color(red: 0.30, green: 0.86, blue: 0.58).opacity(0.8), radius: 6)
            } else if let icon = button.icon {
                ZeroIcon(name: icon, size: min(24, r.height * 0.5))
            }
            Text(button.label).font(.system(size: max(17, min(28, r.height * 0.46)), weight: .medium, design: .rounded)).lineLimit(2).minimumScaleFactor(0.6)
                .multilineTextAlignment(control ? .center : .leading)
        }
        .foregroundStyle(button.accent ? accent : .white.opacity(0.68))
        .padding(.horizontal, control ? 4 : 14)
        .frame(width: r.width, height: r.height, alignment: control ? .center : .leading)
    }
}
