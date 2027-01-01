import Foundation

/// Physical description of a Cardboard-style viewer, mirroring the Cardboard SDK's DeviceParams
/// protobuf and the Unity app's `ViewerParams.cs`. Lengths are in metres, angles in degrees.
struct ViewerParams: Sendable {
    enum VerticalAlignment: Int, Sendable {
        case bottom = 0 // phone rests against a fixed bottom tray
        case center = 1 // screen is centred on the lenses
        case top = 2    // phone rests against a fixed top tray
    }

    var vendor: String
    var model: String
    var screenToLensDistance: Float
    var interLensDistance: Float
    /// Left eye's view extent (left, right, bottom, top) from the optical axis. The right eye
    /// mirrors left and right.
    var leftEyeFieldOfViewAngles: [Float]
    var verticalAlignment: VerticalAlignment
    var trayToLensDistance: Float
    /// K1, K2, ... of p' = p (1 + K1 r^2 + K2 r^4 + ...), r in tan-angle units.
    var distortionCoefficients: [Float]

    /// The 2015 Google Cardboard, whose lenses the printed viewers use; values decoded from a
    /// real viewer's QR code in the Unity app's tests.
    static let cardboardV2 = ViewerParams(
        vendor: "Google", model: "Cardboard",
        screenToLensDistance: 0.0393, interLensDistance: 0.0639,
        leftEyeFieldOfViewAngles: [47, 47, 47, 47],
        verticalAlignment: .bottom, trayToLensDistance: 0.035,
        distortionCoefficients: [0.3358, 0.5535])

    /// Samsung / Oculus Gear VR: bigger lenses with a wider view and a flatter curve than the
    /// Cardboard, so the eye image fills the large Gear VR lenses.
    static let gearVR = ViewerParams(
        vendor: "Samsung/Oculus", model: "Gear VR",
        screenToLensDistance: 0.039, interLensDistance: 0.0635,
        leftEyeFieldOfViewAngles: [68, 68, 68, 68],
        verticalAlignment: .center, trayToLensDistance: 0.035,
        distortionCoefficients: [0.242, 0.010])

    /// The printed viewers: Cardboard v2's lenses and spacing, centred on the screen rather
    /// than above a bottom tray. The same numbers as the Unity app's `AfterglowViewer`.
    static let afterglowViewer = ViewerParams(
        vendor: "Afterglow", model: "Afterglow Viewer",
        screenToLensDistance: 0.0393, interLensDistance: 0.0639,
        leftEyeFieldOfViewAngles: [47, 47, 47, 47],
        verticalAlignment: .center, trayToLensDistance: 0.035,
        distortionCoefficients: [0.3358, 0.5535])
}

extension ViewerParams {
    /// The headset picked on the start screen or in Settings, with Gap, Size and Curve fine-tuning.
    static func chosen() -> ViewerParams {
        let store = UserDefaults.standard
        var viewer: ViewerParams
        // Unset means Gear VR: the large-lens fit is the default; Cardboard/Original stay selectable.
        let choice = store.object(forKey: "zeroxr.headset") == nil ? 1 : store.integer(forKey: "zeroxr.headset")
        switch choice {
        case 1:
            // Gear VR: large lenses, 63.5 mm spacing, wide flat view.
            viewer = .gearVR
        case 2:
            viewer = .afterglowViewer
        default:
            viewer = .cardboardV2
        }
        viewer.interLensDistance += Float(store.double(forKey: "zeroxr.lensGap") / 1000)
        let base = viewer.leftEyeFieldOfViewAngles.first ?? 47
        let angle = Float(min(90, max(30, Double(base) + store.double(forKey: "zeroxr.lensSize"))))
        viewer.leftEyeFieldOfViewAngles = [angle, angle, angle, angle]
        let stored = store.object(forKey: "zeroxr.lensDistort") as? Double ?? 100
        let strength = Float(min(200, max(0, stored)) / 100)
        viewer.distortionCoefficients = viewer.distortionCoefficients.map { $0 * strength }
        return viewer
    }
}
