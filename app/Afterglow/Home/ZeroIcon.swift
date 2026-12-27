import SwiftUI

/// Draws the app's icons with Lucide (lucide.dev) artwork; names with no match use the system symbol.
struct ZeroIcon: View {
    let name: String
    let size: CGFloat
    static let lucide: [String: String] = ["arrow.clockwise": "rotate-cw", "arrow.counterclockwise": "rotate-ccw", "arrow.left": "arrow-left", "arrow.right": "arrow-right", "arrow.triangle.2.circlepath": "refresh-cw", "arrow.up.and.down.and.arrow.left.and.right": "move", "arrow.up.left.and.arrow.down.right": "maximize-2", "arrow.up.right": "arrow-up-right", "arrow.uturn.backward": "undo-2", "backward.end.fill": "skip-back", "backward.fill": "rewind", "bag.fill": "shopping-bag", "bubble.left.and.bubble.right.fill": "messages-square", "bubble.left.fill": "message-circle", "camera.fill": "camera", "chevron.down": "chevron-down", "chevron.left": "chevron-left", "chevron.right": "chevron-right", "chevron.up": "chevron-up", "circle.fill": "circle", "cube.transparent": "box", "eye.fill": "eye", "eyeglasses": "glasses", "figure.walk": "footprints", "figure.walk.motion": "footprints", "film.fill": "film", "flag.fill": "flag", "folder.badge.plus": "folder-plus", "folder.fill": "folder", "forward.end.fill": "skip-forward", "forward.fill": "fast-forward", "gamecontroller.fill": "gamepad-2", "gearshape.fill": "settings", "globe.americas.fill": "globe", "hand.raised": "hand", "hand.raised.fill": "hand", "hand.raised.slash": "hand", "house.fill": "house", "key.fill": "key", "line.3.horizontal": "menu", "mappin.and.ellipse": "map-pin", "message.fill": "message-square", "mic.fill": "mic", "minus": "minus", "moon.stars.fill": "moon-star", "moon.zzz.fill": "moon", "mountain.2.fill": "mountain", "music.note": "music", "music.note.list": "list-music", "music.quarternote.3": "music", "paintbrush.pointed.fill": "paintbrush", "pause.fill": "pause", "photo.on.rectangle": "images", "play.circle": "circle-play", "play.fill": "play", "play.rectangle.fill": "square-play", "play.tv.fill": "tv-minimal-play", "plus": "plus", "puzzlepiece.fill": "puzzle", "record.circle": "circle-dot", "rectangle.stack": "layers", "rectangle.stack.fill": "layers", "safari.fill": "compass", "scope": "crosshair", "scribble.variable": "pen-line", "shippingbox.fill": "package", "shuffle": "shuffle", "slider.horizontal.3": "sliders-horizontal", "speaker.wave.2.fill": "volume-2", "square.grid.2x2.fill": "layout-grid", "star.fill": "star", "stop.circle.fill": "circle-stop", "stop.fill": "square", "sun.horizon.fill": "sunset", "sun.max.fill": "sun", "sun.min.fill": "sun-dim", "video.fill": "video", "viewfinder": "scan", "waveform": "audio-lines", "waveform.path": "audio-waveform", "wifi": "wifi", "xmark": "x", "🎮": "gamepad-2", "🌐": "globe", "🖼": "images", "📁": "folder", "🌄": "mountain", "🎵": "music", "🎛": "sliders-horizontal", "⚙": "settings", "✦": "house"]

    var body: some View {
        // Emoji can carry an invisible variation selector; drop it before the lookup.
        let key = name.replacingOccurrences(of: "\u{FE0F}", with: "")
        if let asset = Self.lucide[key] {
            Image("lucide-" + asset).renderingMode(.template).resizable().scaledToFit()
                .frame(width: size * 1.15, height: size * 1.15)
        } else if name.unicodeScalars.first?.isASCII == true {
            Image(systemName: name).font(.system(size: size, weight: .medium))
        } else {
            Text(name).font(.system(size: size))
        }
    }
}
