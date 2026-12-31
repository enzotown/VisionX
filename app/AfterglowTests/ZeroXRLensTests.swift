import XCTest
@testable import Afterglow

/// The saved lens tuning (headset, Gap, Size, Curve) reaches the viewer that builds the lens warp.
@MainActor
final class ZeroXRLensTests: XCTestCase {
    private let keys = ["zeroxr.lensGap", "zeroxr.lensSize", "zeroxr.lensDistort", "zeroxr.headset"]

    func testLensTuningScalesAndClampsDistortion() {
        let d = UserDefaults.standard
        let saved = keys.map { d.object(forKey: $0) }
        defer {
            for (key, value) in zip(keys, saved) {
                if let value { d.set(value, forKey: key) } else { d.removeObject(forKey: key) }
            }
        }
        for key in keys { d.removeObject(forKey: key) }
        d.set(1, forKey: "zeroxr.headset") // Gear VR
        let base = ViewerParams.chosen()
        XCTAssertEqual(base.interLensDistance, ViewerParams.gearVR.interLensDistance, accuracy: 1e-6)
        XCTAssertEqual(base.leftEyeFieldOfViewAngles[0], 68, accuracy: 1e-4)
        XCTAssertEqual(base.distortionCoefficients[0], 0.242, accuracy: 1e-5)

        d.set(4.0, forKey: "zeroxr.lensGap")
        d.set(-6.0, forKey: "zeroxr.lensSize")
        d.set(150.0, forKey: "zeroxr.lensDistort")
        let tuned = ViewerParams.chosen()
        XCTAssertEqual(tuned.interLensDistance, Float(0.0635 + 0.004), accuracy: 1e-6)
        XCTAssertEqual(tuned.leftEyeFieldOfViewAngles[0], 62, accuracy: 1e-4)
        XCTAssertEqual(tuned.distortionCoefficients[0], 0.242 * 1.5, accuracy: 1e-5)
        XCTAssertEqual(tuned.distortionCoefficients[1], 0.010 * 1.5, accuracy: 1e-5)

        d.set(900.0, forKey: "zeroxr.lensDistort")
        XCTAssertEqual(ViewerParams.chosen().distortionCoefficients[0], Float(0.242 * 2), accuracy: 1e-5)
        d.set(-20.0, forKey: "zeroxr.lensDistort")
        XCTAssertEqual(ViewerParams.chosen().distortionCoefficients[0], 0, accuracy: 1e-6)
    }
}
