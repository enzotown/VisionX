import SwiftUI
import UIKit

/// The ZeroXR Home: one centred glass card with artwork and stacked actions.
struct ZeroHomeView: View {
    let buttons: [ScenePanel.Button]
    let hovered: String?
    let title: String
    let clock: Date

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
            PanelStyle.glass(radius: 56).frame(width: 1180, height: 892).position(x: 594, y: 450)
            PanelStyle.glass(radius: 56).frame(width: 392, height: 892).position(x: 1400, y: 450)
            UnevenRoundedRectangle(topLeadingRadius: 56, bottomLeadingRadius: 56).fill(Color.black.opacity(0.22))
                .frame(width: 440, height: 892).position(x: 224, y: 450)
            Image("ZeroLogo").resizable().frame(width: 110, height: 110).clipShape(Circle()).position(x: 220, y: 90)
            Text("ZeroXR").font(.system(size: 52, weight: .bold)).position(x: 220, y: 190)
            Text(title == "Home" ? "hello, welcome guest" : title).font(title == "Home" ? .custom("SnellRoundhand-Bold", size: 68) : .system(size: 54, weight: .semibold)).frame(width: 640, alignment: .leading).position(x: 800, y: 84)
            Text(clock, format: .dateTime.hour().minute()).font(.system(size: 86, weight: .semibold)).position(x: 1400, y: 85)
            Text(clock, format: .dateTime.weekday().day().month()).font(.system(size: 36))
                .foregroundStyle(PanelStyle.dim).position(x: 1400, y: 155)
            if title == "Calibration" {
                // Line up the two eyes: with Gap set well, you see one sharp cross inside the circles.
                Path { p in
                    p.move(to: CGPoint(x: 390, y: 450)); p.addLine(to: CGPoint(x: 1090, y: 450))
                    p.move(to: CGPoint(x: 740, y: 150)); p.addLine(to: CGPoint(x: 740, y: 750))
                    for r in [100.0, 200.0, 290.0] { p.addEllipse(in: CGRect(x: 740 - r, y: 450 - r, width: r * 2, height: r * 2)) }
                }
                .stroke(Color.white, lineWidth: 4)
            }
            ForEach(buttons, id: \.id) { button in
                let r = CGRect(x: button.rect.minX * 1600, y: button.rect.minY * 900,
                               width: button.rect.width * 1600, height: button.rect.height * 900)
                item(button, r).frame(width: r.width, height: r.height)
                    .scaleEffect(hovered == button.id ? 1.04 : 1)
                    .position(x: r.midX, y: r.midY)
            }
        }
        .foregroundStyle(.white)
        .frame(width: 1600, height: 900)
    }

    @ViewBuilder private func item(_ button: ScenePanel.Button, _ r: CGRect) -> some View {
        let lit = hovered == button.id
        let shape = RoundedRectangle(cornerRadius: min(20, r.height * 0.25), style: .continuous)
        let accents = [Color(red: 0.26, green: 0.56, blue: 0.98), Color(red: 0.6, green: 0.4, blue: 0.95),
                       Color(red: 0.16, green: 0.68, blue: 0.45), Color(red: 0.95, green: 0.55, blue: 0.18)]
        let blue = accents[min(3, max(0, UserDefaults.standard.integer(forKey: "zeroxr.accent")))]
        let side = button.rect.minX < 0.1
        let fill = button.accent ? blue : lit ? Color.white.opacity(0.2) : side ? Color.clear : Color.white.opacity(0.09)
        if button.id.hasPrefix("world:") {
            ZStack(alignment: .bottomLeading) {
                if let image = Self.world(String(button.id.dropFirst(6))) {
                    Image(uiImage: image).resizable().aspectRatio(contentMode: .fill).frame(width: r.width, height: r.height).clipped()
                }
                LinearGradient(colors: [.clear, .black.opacity(0.75)], startPoint: .center, endPoint: .bottom)
                Text(button.label).font(.system(size: 40, weight: .semibold, design: .rounded)).padding(18)
            }
            .clipShape(shape).overlay(shape.strokeBorder(Color.white.opacity(lit ? 1 : 0.2), lineWidth: lit ? 6 : 2))
        } else if button.style == .tile {
            VStack(spacing: 10) {
                ZeroIcon(name: button.icon ?? "square.grid.2x2.fill", size: r.height * 0.3)
                Text(button.label).font(.system(size: 36, weight: .semibold, design: .rounded)).lineLimit(1).minimumScaleFactor(0.6)
            }
            .padding(8).frame(width: r.width, height: r.height)
            .background(fill, in: shape).overlay(shape.strokeBorder(Color.white.opacity(0.2), lineWidth: 2))
        } else {
            HStack(spacing: 16) {
                if let icon = button.icon { ZeroIcon(name: icon, size: 36).frame(width: 46) }
                Text(button.label).font(.system(size: 40, weight: .medium, design: .rounded)).lineLimit(1).minimumScaleFactor(0.6)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 22).frame(width: r.width, height: r.height).background(fill, in: shape)
        }
    }
}
