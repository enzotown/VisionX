import SwiftUI
import UIKit

/// The ZeroXR Home: three floating glass panels (navigation, content, quick settings).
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

    private func panel(_ x: CGFloat, _ width: CGFloat) -> some View {
        PanelStyle.glass(radius: 64).frame(width: width, height: 892).position(x: x + width / 2, y: 450)
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            panel(4, 332)
            panel(360, 820)
            panel(1200, 396)
            Image("ZeroLogo").resizable().frame(width: 130, height: 130).clipShape(Circle()).position(x: 170, y: 100)
            Text("ZeroXR").font(.system(size: 60, weight: .bold, design: .rounded)).position(x: 170, y: 200)
            Text("Powered by ZeroOS").font(.system(size: 26, design: .rounded)).foregroundStyle(PanelStyle.dim).position(x: 170, y: 242)
            Text(title).font(.system(size: 62, weight: .semibold, design: .rounded)).position(x: 770, y: 72)
            Text(clock, format: .dateTime.hour().minute()).font(.system(size: 92, weight: .semibold, design: .rounded)).position(x: 1398, y: 92)
            Text(clock, format: .dateTime.weekday().day().month()).font(.system(size: 40, design: .rounded)).foregroundStyle(PanelStyle.dim).position(x: 1398, y: 165)
            ForEach(buttons, id: \.id) { button in
                let r = CGRect(x: button.rect.minX * 1600, y: button.rect.minY * 900,
                               width: button.rect.width * 1600, height: button.rect.height * 900)
                item(button, r).frame(width: r.width, height: r.height)
                    .scaleEffect(hovered == button.id ? 1.06 : 1)
                    .position(x: r.midX, y: r.midY)
            }
        }
        .foregroundStyle(.white)
        .frame(width: 1600, height: 900)
    }

    @ViewBuilder private func item(_ button: ScenePanel.Button, _ r: CGRect) -> some View {
        let lit = hovered == button.id
        let shape = RoundedRectangle(cornerRadius: min(34, r.height * 0.3), style: .continuous)
        let fill = button.accent || lit ? Color(red: 0.24, green: 0.46, blue: 0.95) : Color.white.opacity(0.09)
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
                Image(systemName: button.icon ?? "app").font(.system(size: r.height * 0.3, weight: .semibold))
                Text(button.label).font(.system(size: 36, weight: .semibold, design: .rounded)).lineLimit(1).minimumScaleFactor(0.6)
            }
            .padding(8).frame(width: r.width, height: r.height)
            .background(fill, in: shape).overlay(shape.strokeBorder(Color.white.opacity(0.2), lineWidth: 2))
        } else {
            HStack(spacing: 16) {
                if let icon = button.icon { Image(systemName: icon).font(.system(size: 36)).frame(width: 46) }
                Text(button.label).font(.system(size: 40, weight: .medium, design: .rounded)).lineLimit(1).minimumScaleFactor(0.6)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 22).frame(width: r.width, height: r.height).background(fill, in: shape)
        }
    }
}
