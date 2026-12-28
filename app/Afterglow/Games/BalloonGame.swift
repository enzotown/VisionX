import Foundation
import simd

/// Balloons float up in front of you; pinch one to pop it.
final class BalloonGame: Game {
    let title = String(localized: "🎈 Balloon Pop")
    var status: String { "Popped: \(score)  ·  Pinch the balloons" }
    var summary: GameSummary? { nil }
    var hidesRoom: Bool { false }

    private var score = 0
    private var balloons: [SIMD3<Float>] = []
    private var last: Double = 0
    private var next = 0

    func reset() { score = 0; balloons = []; last = 0 }
    func again() { reset() }

    func update(_ context: GameContext) {
        let now = Date().timeIntervalSinceReferenceDate
        let dt = Float(last == 0 ? 0 : min(0.05, now - last))
        last = now
        for i in balloons.indices { balloons[i].y += dt * 0.08 }
        balloons.removeAll { $0.y > context.headPosition.y + 0.45 }
        for hand in context.hands where hand.pinched {
            let before = balloons.count
            balloons.removeAll { simd_distance($0, hand.pinchPoint) < 0.09 }
            score += before - balloons.count
        }
        if balloons.count < 4 {
            next += 1
            let ahead = simd_normalize(SIMD3<Float>(context.forward.x, 0, context.forward.z) + SIMD3<Float>(0, 0, -0.001))
            let right = SIMD3<Float>(-ahead.z, 0, ahead.x)
            var p = context.headPosition + ahead * 0.45 + right * (Float(next * 7 % 9 - 4) * 0.06)
            p.y -= 0.25 + Float(next % 4) * 0.09
            balloons.append(p)
        }
    }

    func draw(into scene: inout Scene3D, context: GameContext) {}

    func draw(into overlay: inout HandOverlay, context: GameContext) {
        for (i, centre) in balloons.enumerated() {
            let color: SIMD4<Float> = i % 2 == 0 ? [1, 0.3, 0.45, 1] : [0.25, 0.7, 1, 1]
            overlay.addCube(centre, size: 0.07, color: color)
        }
    }
}
