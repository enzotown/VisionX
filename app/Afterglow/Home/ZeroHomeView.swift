import SwiftUI
import UIKit

/// The ZeroXR Home, restyled after Horizon OS: deep navy glass, one clean blue accent, rounded
/// cards and pill buttons. Every action the old dashboard had is still here, with Hands check,
/// Lens tuning and SteamVR Link added to the Hub.
struct ZeroHomeView: View {
    let buttons: [ScenePanel.Button]
    let hovered: String?
    let title: String
    let clock: Date

    /// Four accent colours (Settings still offers all of them); the default is clean blue.
    private static let accents: [Color] = [
        Color(red: 0.10, green: 0.48, blue: 0.98),
        Color(red: 0.55, green: 0.38, blue: 0.96),
        Color(red: 0.12, green: 0.66, blue: 0.62),
        Color(red: 0.95, green: 0.55, blue: 0.18),
    ]

    @MainActor static var images: [String: UIImage] = [:]
    @MainActor static func world(_ name: String) -> UIImage? {
        if let cached = images[name] { return cached }
        guard let url = Bundle.main.url(forResource: name, withExtension: "jpg", subdirectory: "Places"),
              let image = UIImage(contentsOfFile: url.path)?.preparingThumbnail(of: CGSize(width: 512, height: 256)) else { return nil }
        images[name] = image
        return image
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            backdrop
            header
            if title == "Calibration" { calibrationPattern }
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

    private func accent(for button: ScenePanel.Button) -> Color {
        Self.accents[min(3, max(0, UserDefaults.standard.integer(forKey: "zeroxr.accent")))]
    }

    // MARK: - Backdrop and header

    private var backdrop: some View {
        ZStack(alignment: .topLeading) {
            PanelStyle.glass(radius: 56).frame(width: 1180, height: 892).position(x: 594, y: 450)
            PanelStyle.glass(radius: 56).frame(width: 392, height: 892).position(x: 1400, y: 450)
            UnevenRoundedRectangle(topLeadingRadius: 56, bottomLeadingRadius: 56).fill(Color.black.opacity(0.28))
                .frame(width: 440, height: 892).position(x: 224, y: 450)
            RadialGradient(colors: [Self.accents[0].opacity(0.22), .clear], center: .center, startRadius: 20, endRadius: 560)
                .frame(width: 1080, height: 760).position(x: 820, y: 250)
        }
        .frame(width: 1600, height: 900, alignment: .topLeading)
    }

    private var header: some View {
        ZStack(alignment: .topLeading) {
            Image("ZeroLogo").resizable().frame(width: 110, height: 110).clipShape(Circle())
                .overlay(Circle().strokeBorder(Self.accents[0].opacity(0.75), lineWidth: 3))
                .position(x: 220, y: 90)
            Text("ZeroXR").font(.system(size: 52, weight: .bold, design: .rounded)).position(x: 220, y: 192)
            Text(title == "Home" ? "hello, welcome guest" : title)
                .font(title == "Home" ? .custom("SnellRoundhand-Bold", size: 68) : .system(size: 54, weight: .semibold, design: .rounded))
                .frame(width: 640, alignment: .leading).position(x: 800, y: 84)
            Text(clock, format: .dateTime.hour().minute()).font(.system(size: 86, weight: .semibold, design: .rounded)).position(x: 1400, y: 85)
            Text(clock, format: .dateTime.weekday().day().month()).font(.system(size: 36))
                .foregroundStyle(PanelStyle.dim).position(x: 1400, y: 155)
        }
        .frame(width: 1600, height: 220, alignment: .topLeading)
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
            .stroke(Color(red: 0.35, green: 0.7, blue: 1).opacity(0.22), lineWidth: 2)
            Path { p in
                p.move(to: CGPoint(x: 390, y: 450)); p.addLine(to: CGPoint(x: 1090, y: 450))
                p.move(to: CGPoint(x: 740, y: 150)); p.addLine(to: CGPoint(x: 740, y: 750))
                for r in [100.0, 200.0, 290.0] { p.addEllipse(in: CGRect(x: 740 - r, y: 450 - r, width: r * 2, height: r * 2)) }
            }
            .stroke(Color.white, lineWidth: 4)
        }
        .frame(width: 1600, height: 900)
    }

    // MARK: - Controls

    @ViewBuilder private func item(_ button: ScenePanel.Button, _ r: CGRect) -> some View {
        if button.style == .label {
            labelRow(button, r)
        } else if button.id.hasPrefix("world:") {
            worldTile(button, r)
        } else if button.style == .tile {
            tile(button, r)
        } else {
            row(button, r)
        }
    }

    private func worldTile(_ button: ScenePanel.Button, _ r: CGRect) -> some View {
        let lit = hovered == button.id
        let shape = RoundedRectangle(cornerRadius: min(24, r.height * 0.2), style: .continuous)
        return ZStack(alignment: .bottomLeading) {
            if let image = Self.world(String(button.id.dropFirst(6))) {
                Image(uiImage: image).resizable().aspectRatio(contentMode: .fill).frame(width: r.width, height: r.height).clipped()
            }
            LinearGradient(colors: [.clear, .black.opacity(0.78)], startPoint: .center, endPoint: .bottom)
            Text(button.label).font(.system(size: 38, weight: .semibold, design: .rounded)).padding(16)
        }
        .clipShape(shape)
        .overlay(shape.strokeBorder(lit ? Self.accents[0] : Color.white.opacity(0.16), lineWidth: lit ? 5 : 2))
    }

    private func tile(_ button: ScenePanel.Button, _ r: CGRect) -> some View {
        let lit = hovered == button.id
        let color = accent(for: button)
        let shape = RoundedRectangle(cornerRadius: min(28, r.height * 0.24), style: .continuous)
        return VStack(spacing: 10) {
            ZeroIcon(name: button.icon ?? "square.grid.2x2.fill", size: r.height * 0.28)
            Text(button.label).font(.system(size: 34, weight: .semibold, design: .rounded)).lineLimit(1).minimumScaleFactor(0.55)
        }
        .padding(8)
        .frame(width: r.width, height: r.height)
        .background(tileFill(button, lit: lit, color: color), in: shape)
        .overlay(shape.strokeBorder(button.accent ? color.opacity(lit ? 1 : 0.9) : lit ? color : Color.white.opacity(0.10), lineWidth: lit ? 4 : 2))
        .shadow(color: button.accent ? color.opacity(0.38) : .clear, radius: 18, y: 4)
    }

    private func tileFill(_ button: ScenePanel.Button, lit: Bool, color: Color) -> AnyShapeStyle {
        if button.accent {
            return AnyShapeStyle(LinearGradient(colors: [color, color.opacity(0.72)], startPoint: .topLeading, endPoint: .bottomTrailing))
        }
        return AnyShapeStyle(lit ? Color.white.opacity(0.16) : Color.white.opacity(0.055))
    }

    private func row(_ button: ScenePanel.Button, _ r: CGRect) -> some View {
        let lit = hovered == button.id
        let color = accent(for: button)
        let side = button.rect.minX < 0.1
        let shape = RoundedRectangle(cornerRadius: min(22, r.height * 0.36), style: .continuous)
        return HStack(spacing: 16) {
            if let icon = button.icon { ZeroIcon(name: icon, size: 36).frame(width: 46) }
            Text(button.label).font(.system(size: 38, weight: .semibold, design: .rounded)).lineLimit(1).minimumScaleFactor(0.55)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 20)
        .frame(width: r.width, height: r.height)
        .background(rowFill(button, lit: lit, side: side, color: color), in: shape)
        .overlay(shape.strokeBorder(rowStroke(button, lit: lit, side: side, color: color), lineWidth: lit ? 3 : 1.5))
        .shadow(color: button.accent ? color.opacity(0.32) : .clear, radius: 16, y: 4)
    }

    private func rowFill(_ button: ScenePanel.Button, lit: Bool, side: Bool, color: Color) -> AnyShapeStyle {
        if button.accent {
            return AnyShapeStyle(LinearGradient(colors: [color, color.opacity(0.74)], startPoint: .leading, endPoint: .trailing))
        }
        if lit { return AnyShapeStyle(color.opacity(0.30)) }
        return AnyShapeStyle(side ? Color.clear : Color.white.opacity(0.055))
    }

    private func rowStroke(_ button: ScenePanel.Button, lit: Bool, side: Bool, color: Color) -> Color {
        if button.accent { return Color.white.opacity(0.22) }
        if lit { return color.opacity(0.9) }
        return side ? Color.clear : Color.white.opacity(0.10)
    }

    private func labelRow(_ button: ScenePanel.Button, _ r: CGRect) -> some View {
        HStack(spacing: 12) {
            if let icon = button.icon { ZeroIcon(name: icon, size: min(34, r.height * 0.55)) }
            Text(button.label).font(.system(size: min(32, max(18, r.height * 0.46)), weight: .medium, design: .rounded))
                .lineLimit(1).minimumScaleFactor(0.55)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 16)
        .frame(width: r.width, height: r.height)
        .foregroundStyle(Color.white.opacity(0.82))
        .background(RoundedRectangle(cornerRadius: min(18, r.height * 0.32), style: .continuous).fill(Color.white.opacity(0.05)))
    }
}
