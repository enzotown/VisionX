import SwiftUI
import UIKit

/// ZeroXR Home in a Meta Horizon OS style: solid dark surfaces, one blue accent, a left rail, a
/// main content area with artwork cards, and a Control Center on the right with the clock and
/// quick toggles. Every control is a `ScenePanel.Button`, so the gaze hits exactly what is drawn.
struct ZeroHomeView: View {
    let buttons: [ScenePanel.Button]
    let hovered: String?
    let title: String
    let clock: Date

    private static let accents: [Color] = [
        Color(red: 0.14, green: 0.44, blue: 1.00),
        Color(red: 0.52, green: 0.36, blue: 0.96),
        Color(red: 0.10, green: 0.66, blue: 0.62),
        Color(red: 0.95, green: 0.56, blue: 0.18),
    ]

    @MainActor static var images: [String: UIImage] = [:]
    @MainActor static func world(_ name: String) -> UIImage? {
        if let cached = images[name] { return cached }
        guard let url = Bundle.main.url(forResource: name, withExtension: "jpg", subdirectory: "Places"),
              let image = UIImage(contentsOfFile: url.path)?.preparingThumbnail(of: CGSize(width: 640, height: 360)) else { return nil }
        images[name] = image
        return image
    }

    private var accent: Color { Self.accents[min(3, max(0, UserDefaults.standard.integer(forKey: "zeroxr.accent")))] }

    private let glassTop = Color(red: 0.16, green: 0.20, blue: 0.30).opacity(0.92)
    private let glassBottom = Color(red: 0.05, green: 0.07, blue: 0.13).opacity(0.94)
    private let card = Color.white.opacity(0.08)
    private let cardHover = Color.white.opacity(0.15)
    private let rail = Color.black.opacity(0.28)
    private let stroke = Color.white.opacity(0.16)

    var body: some View {
        ZStack(alignment: .topLeading) {
            backdrop
            chrome
            ForEach(buttons, id: \.id) { button in
                let r = rect(button)
                item(button, r)
                    .frame(width: r.width, height: r.height)
                    .scaleEffect(hovered == button.id && button.style != .label ? 1.02 : 1)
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

    // MARK: - Surfaces

    private var backdrop: some View {
        ZStack(alignment: .topLeading) {
            Color(red: 0.024, green: 0.031, blue: 0.043)
            LinearGradient(colors: [Color(red: 0.055, green: 0.075, blue: 0.115), Color(red: 0.024, green: 0.031, blue: 0.043)],
                           startPoint: .topLeading, endPoint: .bottom)
            RadialGradient(colors: [accent.opacity(0.22), .clear], center: .center, startRadius: 10, endRadius: 560)
                .frame(width: 1100, height: 780).position(x: 760, y: 160)
            window(x: 24, y: 20, w: 1152, h: 860)
            // Left rail, solid and slightly darker, with a hairline separator.
            UnevenRoundedRectangle(topLeadingRadius: 36, bottomLeadingRadius: 36, bottomTrailingRadius: 0, topTrailingRadius: 0, style: .continuous)
                .fill(rail).frame(width: 412, height: 860).position(x: 24 + 206, y: 450)
            Rectangle().fill(stroke).frame(width: 1, height: 860).position(x: 436, y: 450)
            // Clock + quick controls: a separate compact island floating beside Home, not part of it.
            window(x: 1216, y: 36, w: 360, h: 772)
        }
        .frame(width: 1600, height: 900, alignment: .topLeading)
    }

    private func window(x: CGFloat, y: CGFloat, w: CGFloat, h: CGFloat) -> some View {
        let shape = RoundedRectangle(cornerRadius: 36, style: .continuous)
        return ZStack {
            shape.fill(LinearGradient(colors: [glassTop, glassBottom], startPoint: .topLeading, endPoint: .bottomTrailing))
            shape.fill(LinearGradient(colors: [.white.opacity(0.12), .clear, .white.opacity(0.04)], startPoint: .top, endPoint: .bottom))
            shape.strokeBorder(LinearGradient(colors: [.white.opacity(0.45), .white.opacity(0.06), .white.opacity(0.20)], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1.5)
        }
        .frame(width: w, height: h)
        .shadow(color: .black.opacity(0.55), radius: 30, y: 16)
        .position(x: x + w / 2, y: y + h / 2)
    }

    private var chrome: some View {
        ZStack(alignment: .topLeading) {
            Image("ZeroLogo").resizable().frame(width: 66, height: 66).clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(.white.opacity(0.18), lineWidth: 1))
                .position(x: 86, y: 86)
            VStack(alignment: .leading, spacing: 2) {
                Text("ZeroXR").font(.system(size: 36, weight: .bold))
                Text("Powered by ZeroOS").font(.system(size: 15, weight: .medium)).foregroundStyle(.white.opacity(0.45))
            }
            .position(x: 250, y: 86)
            Text("NAVIGATION").font(.system(size: 13, weight: .bold)).tracking(2.0).foregroundStyle(.white.opacity(0.32))
                .frame(width: 360, alignment: .leading).position(x: 206, y: 158)

            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.system(size: 58, weight: .bold)).lineLimit(1)
                Text(subtitle).font(.system(size: 21, weight: .medium)).foregroundStyle(.white.opacity(0.5)).lineLimit(1)
            }
            .frame(width: 680, alignment: .leading).position(x: 780, y: 76)

            VStack(spacing: 2) {
                Text(clock, format: .dateTime.hour().minute()).font(.system(size: 76, weight: .semibold)).monospacedDigit()
                Text(clock, format: .dateTime.weekday(.wide).day().month(.wide)).font(.system(size: 19, weight: .medium)).foregroundStyle(.white.opacity(0.5))
            }
            .position(x: 1388, y: 96)
        }
        .frame(width: 1600, height: 900, alignment: .topLeading)
    }

    private var subtitle: String {
        switch title {
        case "Home": return "Your spatial dashboard"
        case "Games": return "Pick a game and jump in"
        case "Settings": return "Look, comfort and device"
        case "Calibration": return "Align the lenses"
        case "Hands check": return "Live hand tracking"
        case "SteamVR Link": return "PC streaming is coming"
        case "Controls": return "Quick controls"
        case "App Library": return "Web apps and services"
        case "Worlds": return "360° places to visit"
        default: return "ZeroXR"
        }
    }

    // MARK: - Controls

    @ViewBuilder private func item(_ button: ScenePanel.Button, _ r: CGRect) -> some View {
        if button.id == "status" || button.style == .label {
            labelRow(button, r)
        } else if button.id == "hero:games" {
            hero(button, r)
        } else if button.id.hasPrefix("world:") {
            worldTile(button, r)
        } else if button.style == .tile {
            tile(button, r)
        } else {
            row(button, r)
        }
    }

    private func hero(_ button: ScenePanel.Button, _ r: CGRect) -> some View {
        let lit = hovered == button.id
        let shape = RoundedRectangle(cornerRadius: 20, style: .continuous)
        return ZStack(alignment: .leading) {
            if let image = Self.world("beach-bungalows-sunset") {
                Image(uiImage: image).resizable().aspectRatio(contentMode: .fill).frame(width: r.width, height: r.height).clipped()
            } else {
                LinearGradient(colors: [Color(red: 0.12, green: 0.20, blue: 0.34), Color(red: 0.07, green: 0.10, blue: 0.18)], startPoint: .topLeading, endPoint: .bottomTrailing)
            }
            LinearGradient(colors: [.black.opacity(0.72), .black.opacity(0.22), .clear], startPoint: .leading, endPoint: .trailing)
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(button.label).font(.system(size: 38, weight: .bold))
                    Text("15 games ready to play").font(.system(size: 19, weight: .medium)).foregroundStyle(.white.opacity(0.78))
                }
                Spacer(minLength: 0)
                Text("Launch").font(.system(size: 23, weight: .semibold))
                    .padding(.horizontal, 26).padding(.vertical, 11)
                    .background(accent, in: Capsule())
            }
            .padding(.horizontal, 26)
        }
        .frame(width: r.width, height: r.height)
        .clipShape(shape)
        .overlay(shape.strokeBorder(lit ? accent : stroke, lineWidth: lit ? 2.5 : 1.5))
    }

    private func worldTile(_ button: ScenePanel.Button, _ r: CGRect) -> some View {
        let lit = hovered == button.id
        let shape = RoundedRectangle(cornerRadius: 16, style: .continuous)
        let labelH = max(40, r.height * 0.24)
        return VStack(spacing: 0) {
            ZStack {
                if let image = Self.world(String(button.id.dropFirst(6))) {
                    Image(uiImage: image).resizable().aspectRatio(contentMode: .fill).frame(width: r.width, height: r.height - labelH).clipped()
                } else {
                    LinearGradient(colors: [Color(red: 0.16, green: 0.24, blue: 0.40), Color(red: 0.08, green: 0.11, blue: 0.20)], startPoint: .topLeading, endPoint: .bottomTrailing)
                }
            }
            .frame(width: r.width, height: r.height - labelH)
            .clipped()
            Text(button.label).font(.system(size: max(18, min(24, labelH * 0.48)), weight: .semibold)).lineLimit(1).minimumScaleFactor(0.6)
                .frame(width: r.width, height: labelH, alignment: .leading).padding(.horizontal, 14)
                .background(lit ? cardHover : card)
        }
        .frame(width: r.width, height: r.height)
        .clipShape(shape)
        .overlay(shape.strokeBorder(lit ? accent : stroke, lineWidth: lit ? 3 : 1.5))
    }

    @ViewBuilder private func tile(_ button: ScenePanel.Button, _ r: CGRect) -> some View {
        let lit = hovered == button.id
        if button.rect.minX > 0.75 {
            let d = min(r.width * 0.58, r.height * 0.56)
            VStack(spacing: 6) {
                Circle()
                    .fill(button.accent ? accent : (lit ? cardHover : card))
                    .overlay(Circle().strokeBorder(Color.white.opacity(lit ? 0.35 : 0.10), lineWidth: 1.5))
                    .overlay(ZeroIcon(name: button.icon ?? "circle.fill", size: d * 0.46).foregroundStyle(.white))
                    .frame(width: d, height: d)
                Text(button.label).font(.system(size: 17, weight: .semibold)).lineLimit(1).minimumScaleFactor(0.6)
            }
            .frame(width: r.width, height: r.height)
        } else {
            let shape = RoundedRectangle(cornerRadius: 18, style: .continuous)
            VStack(spacing: 10) {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(button.accent ? accent : Color.white.opacity(0.08))
                    .overlay(Group { if let icon = button.icon, icon.hasPrefix("icon3d-") { Image(icon).resizable().scaledToFit().frame(width: r.height * 0.34, height: r.height * 0.34) } else { ZeroIcon(name: button.icon ?? "square.grid.2x2.fill", size: r.height * 0.22).foregroundStyle(.white) } })
                    .frame(width: r.height * 0.36, height: r.height * 0.36)
                Text(button.label).font(.system(size: max(19, min(24, r.height * 0.15)), weight: .semibold)).lineLimit(1).minimumScaleFactor(0.6)
            }
            .padding(8)
            .frame(width: r.width, height: r.height)
            .background(lit ? cardHover : card, in: shape)
            .overlay(shape.strokeBorder(lit ? accent : stroke, lineWidth: lit ? 2 : 1))
        }
    }

    @ViewBuilder private func row(_ button: ScenePanel.Button, _ r: CGRect) -> some View {
        let lit = hovered == button.id
        let shape = RoundedRectangle(cornerRadius: 14, style: .continuous)
        if button.rect.minX < 0.27 {
            HStack(spacing: 14) {
                ZeroIcon(name: button.icon ?? "circle.fill", size: 22).foregroundStyle(.white)
                    .frame(width: 34, height: 34)
                Text(button.label).font(.system(size: 24, weight: button.accent ? .semibold : .medium)).lineLimit(1).minimumScaleFactor(0.65)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 14)
            .frame(width: r.width, height: r.height)
            .background(button.accent ? accent : (lit ? cardHover : Color.clear), in: shape)
        } else if button.rect.minX > 0.75 {
            HStack(spacing: 8) {
                if let icon = button.icon { ZeroIcon(name: icon, size: min(20, r.height * 0.28)) }
                Text(button.label).font(.system(size: max(17, min(22, r.height * 0.28)), weight: .semibold)).lineLimit(1).minimumScaleFactor(0.55)
            }
            .frame(width: r.width, height: r.height)
            .background(button.accent ? accent : (lit ? cardHover : card), in: shape)
            .overlay(shape.strokeBorder(stroke, lineWidth: 1))
        } else {
            HStack(spacing: 14) {
                if let icon = button.icon {
                    let side = min(50, max(38, r.width * 0.18))
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(button.accent ? Color.white.opacity(0.20) : Color.white.opacity(0.08))
                        .overlay(Group { if icon.hasPrefix("icon3d-") { Image(icon).resizable().scaledToFit().frame(width: side * 0.82, height: side * 0.82) } else { ZeroIcon(name: icon, size: side * 0.54).foregroundStyle(.white) } })
                        .frame(width: side, height: side)
                }
                Text(button.label).font(.system(size: max(20, min(30, r.height * 0.36, r.width * 0.11)), weight: .semibold)).lineLimit(1).minimumScaleFactor(0.6)
                Spacer(minLength: 0)
                if r.width >= 300 { ZeroIcon(name: "chevron.right", size: 22).foregroundStyle(.white.opacity(0.4)) }
            }
            .padding(.horizontal, r.width < 300 ? 14 : 20)
            .frame(width: r.width, height: r.height)
            .background(button.accent ? accent : (lit ? cardHover : card), in: shape)
            .overlay(shape.strokeBorder(button.accent ? Color.white.opacity(0.25) : stroke, lineWidth: 1))
        }
    }

    private func labelRow(_ button: ScenePanel.Button, _ r: CGRect) -> some View {
        let control = button.rect.minX > 0.75
        return HStack(spacing: 8) {
            if button.id == "status" {
                Circle().fill(Color(red: 0.25, green: 0.82, blue: 0.52)).frame(width: 10, height: 10)
            } else if let icon = button.icon {
                ZeroIcon(name: icon, size: min(22, r.height * 0.5))
            }
            Text(button.label).font(.system(size: max(16, min(24, r.height * 0.44)), weight: .medium)).lineLimit(2).minimumScaleFactor(0.6)
                .multilineTextAlignment(control ? .center : .leading)
        }
        .foregroundStyle(button.accent ? accent : .white.opacity(0.72))
        .padding(.horizontal, control ? 4 : 10)
        .frame(width: r.width, height: r.height, alignment: control ? .center : .leading)
    }
}
