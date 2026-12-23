import SpriteKit

/// One island. It sleeps in the dark until the player lights it.
final class IslandNode: SKNode {
    enum Mood {
        case dark
        /// The next goal, still out of reach.
        case next
        /// A tap lights it now.
        case ready
        case lit
    }

    private let body = SKNode()
    private let day: SKSpriteNode
    private let glow = Textures.glow(Theme.light, name: "hub", radius: 46)
    private let ring = SKShapeNode(ellipseOf: CGSize(width: 64, height: 36))
    private let phase: Double
    /// 0 in the dark, 1 when fully lit.
    private(set) var brightness: CGFloat

    init(kind: IslandKind, index: Int, isLit: Bool) {
        day = Textures.island(kind, isLit: true)
        phase = Double(index) * 1.7
        brightness = isLit ? 1 : 0
        super.init()
        let shadow = Textures.islandShadow()
        shadow.position = CGPoint(x: 0, y: -34)
        addChild(shadow)
        let night = Textures.island(kind, isLit: false)
        glow.position = CGPoint(x: 0, y: 8)
        ring.position = CGPoint(x: 0, y: -4)
        ring.strokeColor = Theme.light
        ring.fillColor = .clear
        glow.zPosition = 0.1
        ring.zPosition = 0.2
        night.zPosition = 0.3
        day.zPosition = 0.4
        for node in [glow, ring, night, day] { body.addChild(node) }
        addChild(body)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("Islands are created in code")
    }

    func update(mood: Mood, time: Double, seconds: Double, isCalm: Bool) {
        if mood == .lit { brightness += (1 - brightness) * CGFloat(1 - exp(-seconds * 4)) }
        body.position.y = isCalm ? 0 : -CGFloat(sin(time * 1.1 + phase)) * 2
        day.alpha = brightness
        let beat = 0.5 + 0.5 * CGFloat(sin(time * 6))
        switch mood {
        case .dark:
            ring.isHidden = true
            glow.alpha = 0
        case .next:
            ring.isHidden = false
            ring.setScale(1)
            ring.lineWidth = 1.6
            ring.alpha = 0.55
            glow.alpha = 0
        case .ready:
            ring.isHidden = false
            ring.setScale(1 + 0.08 * beat)
            ring.lineWidth = 3
            ring.alpha = 1
            glow.alpha = 0.4 + 0.4 * beat
        case .lit:
            ring.isHidden = true
            glow.alpha = 0.55 * brightness
        }
    }
}
