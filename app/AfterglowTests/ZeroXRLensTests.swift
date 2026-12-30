import XCTest
@testable import Afterglow

/// The saved lens tuning (Gap, Size, Curve) reaches the viewer that builds the lens warp.
@MainActor
final class ZeroXRLensTests: XCTestCase {
    private let keys = ["zeroxr.lensGap", "zeroxr.lensSize", "zeroxr.lensDistort"]

    func testLensTuningScalesAndClampsDistortion() {
        let d = UserDefaults.standard
        let saved = keys.map { d.object(forKey: $0) }
        defer {
            for (key, value) in zip(keys, saved) {
                if let value { d.set(value, forKey: key) } else { d.removeObject(forKey: key) }
            }
        }
        for key in keys { d.removeObject(forKey: key) }
        let base = Renderer.configuredViewer()
        XCTAssertEqual(base.interLensDistance, ViewerParams.afterglowViewer.interLensDistance, accuracy: 1e-6)
        XCTAssertEqual(base.leftEyeFieldOfViewAngles[0], 60, accuracy: 1e-4)
        XCTAssertEqual(base.distortionCoefficients[0], 0.3358, accuracy: 1e-5)

        d.set(4.0, forKey: "zeroxr.lensGap")
        d.set(-6.0, forKey: "zeroxr.lensSize")
        d.set(150.0, forKey: "zeroxr.lensDistort")
        let tuned = Renderer.configuredViewer()
        XCTAssertEqual(tuned.interLensDistance, Float(0.0639 + 0.004), accuracy: 1e-6)
        XCTAssertEqual(tuned.leftEyeFieldOfViewAngles[0], 54, accuracy: 1e-4)
        XCTAssertEqual(tuned.distortionCoefficients[0], 0.3358 * 1.5, accuracy: 1e-5)
        XCTAssertEqual(tuned.distortionCoefficients[1], 0.5535 * 1.5, accuracy: 1e-5)

        d.set(900.0, forKey: "zeroxr.lensDistort")
        XCTAssertEqual(Renderer.configuredViewer().distortionCoefficients[0], Float(0.3358 * 2), accuracy: 1e-5)
        d.set(-20.0, forKey: "zeroxr.lensDistort")
        XCTAssertEqual(Renderer.configuredViewer().distortionCoefficients[0], 0, accuracy: 1e-6)
    }
}
