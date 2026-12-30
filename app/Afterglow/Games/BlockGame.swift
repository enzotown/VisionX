import Foundation
import simd

/// Pinch with both hands to stretch out a block, let go to drop it on the plate or on other blocks.
final class BlockGame: Game {
    let title = String(localized: "🧱 Blocks")
    var status: String { "Blocks: \(blocks.count)  ·  Pinch with both hands" }
    var summary: GameSummary? { nil }
    var hidesRoom: Bool { true }

    private struct Block { var centre: SIMD3<Float>; var size: Float; var color: SIMD4<Float> }
    private static let colors: [SIMD4<Float>] = [[0.15, 0.55, 1, 1], [0.7, 0.3, 1, 1], [0.2, 0.85, 0.5, 1], [1, 0.6, 0.15, 1]]
    private var blocks: [Block] = []
    private var shaping: Block?
    private var plate: SIMD3<Float>?

    func reset() { blocks = []; shaping = nil; plate = nil }
    func again() { reset() }

    func update(_ context: GameContext) {
        if plate == nil {
            let ahead = simd_normalize(SIMD3<Float>(context.forward.x, 0, context.forward.z) + SIMD3<Float>(0, 0, -0.001))
            let p = context.headPosition + ahead * 0.6
            plate = SIMD3(p.x, context.floorHeight, p.z)
        }
        let pinching = context.hands.filter(\.pinched)
        if pinching.count == 2 && !context.pointerOnInterface {
            let a = pinching[0].pinchPoint, b = pinching[1].pinchPoint
            shaping = Block(centre: (a + b) / 2, size: min(0.3, max(0.04, simd_distance(a, b) * 0.7)),
                            color: Self.colors[blocks.count % Self.colors.count])
        } else if var block = shaping {
            shaping = nil
            // Fall onto the highest thing underneath.
            var top = plate?.y ?? 0
            for other in blocks {
                let reach = (other.size + block.size) / 2
                if abs(other.centre.x - block.centre.x) < reach && abs(other.centre.z - block.centre.z) < reach {
                    top = max(top, other.centre.y + other.size / 2)
                }
            }
            block.centre.y = top + block.size / 2
            blocks.append(block)
            if blocks.count > 60 { blocks.removeFirst() }
        }
    }

    func draw(into scene: inout Scene3D, context: GameContext) {}

    func draw(into overlay: inout HandOverlay, context: GameContext) {
        if let plate {
            // The map: a 30 m baseplate with a grid that fades into the dark.
            func flat(_ x: Float, _ z: Float, _ w: Float, _ d: Float, _ y: Float, _ color: SIMD4<Float>) {
                let c = plate + SIMD3<Float>(x, y, z)
                overlay.addQuad(c + [-w / 2, 0, -d / 2], c + [w / 2, 0, -d / 2], c + [w / 2, 0, d / 2], c + [-w / 2, 0, d / 2], color: color)
            }
            flat(0, 0, 30, 30, -0.004, [0.035, 0.037, 0.045, 1])
            for i in -15...15 {
                let glow = max(0.05, 0.3 - Float(abs(i)) * 0.018)
                let color: SIMD4<Float> = [glow, glow, glow * 1.2, 1]
                flat(Float(i), 0, 0.012, 30, 0, color)
                flat(0, Float(i), 30, 0.012, 0, color)
            }
        }
        for block in blocks { overlay.addCube(block.centre, size: block.size, color: block.color) }
        if let shaping { overlay.addCube(shaping.centre, size: shaping.size, color: shaping.color * 0.6) }
    }
}
