import Foundation
import simd

/// Glowing blocks fly at you; swing the blade on your hand through them.
final class SlashGame: Game {
    let title = String(localized: "⚔️ Neon Slash")
    var status: String { "Sliced: \(score)  ·  Missed: \(missed)" }
    var summary: GameSummary? { nil }
    var hidesRoom: Bool { true }

    private struct Target { var p: SIMD3<Float>; var velocity: SIMD3<Float>; var left: Bool }
    private struct Spark { var p: SIMD3<Float>; var velocity: SIMD3<Float>; var color: SIMD4<Float>; var life: Float }
    private var targets: [Target] = []
    private var sparks: [Spark] = []
    private var blades: [(SIMD3<Float>, SIMD3<Float>)] = []
    private var score = 0, missed = 0, count = 0
    private var last: Double = 0, wait: Float = 0

    func reset() { targets = []; sparks = []; score = 0; missed = 0; last = 0; wait = 0 }
    func again() { reset() }

    func update(_ context: GameContext) {
        let now = Date().timeIntervalSinceReferenceDate
        let dt = Float(last == 0 ? 0 : min(0.05, now - last))
        last = now
        let ahead = simd_normalize(SIMD3<Float>(context.forward.x, 0, context.forward.z) + SIMD3<Float>(0, 0, -0.001))
        let right = SIMD3<Float>(-ahead.z, 0, ahead.x)
        blades = context.hands.map { hand in
            let tip = hand.joints[HandGeometry.indexTip]
            let direction = simd_normalize(simd_normalize(tip - context.headPosition) + SIMD3<Float>(0, 0.8, 0))
            return (tip, tip + direction * 0.25)
        }
        wait -= dt
        if wait <= 0 {
            wait = 1.1
            count += 1
            let side = Float(count * 5 % 7 - 3) * 0.07
            let start = context.headPosition + ahead * 2.5 + right * side - SIMD3<Float>(0, 0.15 + Float(count % 3) * 0.08, 0)
            targets.append(Target(p: start, velocity: -ahead * 0.9, left: side < 0))
        }
        for i in targets.indices { targets[i].p += targets[i].velocity * dt }
        targets.removeAll { target in
            let sliced = blades.contains { blade in
                (0...5).contains { simd_distance(simd_mix(blade.0, blade.1, SIMD3<Float>(repeating: Float($0) / 5)), target.p) < 0.08 }
            }
            if sliced {
                score += 1
                for k in 0..<8 {
                    let spread = SIMD3<Float>(Float(k % 2) - 0.5, Float(k / 2 % 2) - 0.5, Float(k / 4) - 0.5)
                    sparks.append(Spark(p: target.p, velocity: spread, color: Self.color(target.left), life: 0.5))
                }
                return true
            }
            if simd_dot(target.p - context.headPosition, ahead) < 0 { missed += 1; return true }
            return false
        }
        for i in sparks.indices { sparks[i].p += sparks[i].velocity * dt; sparks[i].life -= dt }
        sparks.removeAll { $0.life <= 0 }
    }

    private static func color(_ left: Bool) -> SIMD4<Float> { left ? [1, 0.2, 0.35, 1] : [0.2, 0.6, 1, 1] }

    func draw(into scene: inout Scene3D, context: GameContext) {}

    func draw(into overlay: inout HandOverlay, context: GameContext) {
        for target in targets { overlay.addCube(target.p, size: 0.11, color: Self.color(target.left)) }
        for spark in sparks { overlay.addCube(spark.p, size: 0.025, color: spark.color) }
        for blade in blades {
            for step in 0...20 {
                overlay.addCube(simd_mix(blade.0, blade.1, SIMD3<Float>(repeating: Float(step) / 20)), size: 0.014, color: [0.6, 0.95, 1, 1])
            }
        }
    }
}
