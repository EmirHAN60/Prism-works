import SpriteKit

/// A straight beam of light: a soft haze and a bright core.
final class BeamNode: SKNode {
    private let haze: SKSpriteNode
    private let core: SKSpriteNode

    init(color: SKColor, name: String) {
        haze = SKSpriteNode(texture: Textures.beamHaze(color, name: name), size: CGSize(width: 32, height: 4))
        core = SKSpriteNode(texture: Textures.beamCore(color, name: name), size: CGSize(width: 12, height: 4))
        super.init()
        for sprite in [haze, core] {
            sprite.anchorPoint = CGPoint(x: 0.5, y: 0)
            addChild(sprite)
        }
        haze.blendMode = .add
        core.zPosition = 0.1
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("Beams are created in code")
    }

    /// `strength` runs from 0 to 1. Weak beams are thin and faint.
    func shine(from start: CGPoint, to end: CGPoint, strength: CGFloat, flicker: CGFloat) {
        let dx = end.x - start.x
        let dy = end.y - start.y
        position = start
        zRotation = atan2(dy, dx) - .pi / 2
        let length = hypot(dx, dy)
        haze.size = CGSize(width: 32 * flicker, height: length)
        core.size = CGSize(width: 3 + 9 * strength, height: length)
        alpha = strength
    }
}
