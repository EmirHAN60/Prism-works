import SpriteKit

/// One glass chamber: its block, its growing crystals and, for Pulse, the charge ring.
final class ChamberNode: SKNode {
    /// Above this many harvests a second a chamber looks full and shimmers instead of flickering.
    static let fastestVisibleCadence = 1.6
    private static let pipCount = 12

    private let route: Route
    private let base: SKSpriteNode
    private let lock = Textures.lock()
    private let glow: SKSpriteNode
    private let chargeGlow: SKSpriteNode?
    private var pips: [SKSpriteNode] = []
    private var crystals: [SKSpriteNode] = []
    private let crystalSize: CGFloat

    init(route: Route) {
        self.route = route
        let colors = Theme.colors(route)
        base = Textures.chamber(route)
        glow = Textures.glow(colors.main, name: route.rawValue, radius: 60)
        chargeGlow = route == .pulse ? Textures.glow(colors.bright, name: "charge", radius: 34) : nil
        switch route {
        case .flow: crystalSize = 0.95
        case .growth: crystalSize = 1.4
        case .pulse: crystalSize = 1.75
        }
        super.init()

        base.zPosition = Layer.chamber
        addChild(base)
        lock.setScale(1.5)
        lock.position = CGPoint(x: 0, y: 14)
        lock.zPosition = Layer.chamber + 1
        addChild(lock)
        glow.position = CGPoint(x: 0, y: 8)
        glow.zPosition = Layer.crystals
        addChild(glow)
        if let chargeGlow {
            chargeGlow.position = CGPoint(x: 0, y: 20)
            chargeGlow.zPosition = Layer.crystals + 3
            addChild(chargeGlow)
            addPips()
        }
        for spot in ChamberNode.spots(route) {
            let crystal = Textures.crystal(route)
            crystal.position = CGPoint(x: spot.x, y: -spot.y - 1)
            // Crystals further to the front cover the ones behind.
            crystal.zPosition = Layer.crystals + 2 + (spot.y + 10) * 0.01
            crystals.append(crystal)
            addChild(crystal)
        }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("Chambers are created in code")
    }

    /// `lit` and `flash` run from 0 to 1. `time` only drives the shimmer.
    func show(isOpen: Bool, progress: Double, harvestsPerSec: Double, capacity: Int, lit: CGFloat, flash: CGFloat, time: Double) {
        base.alpha = isOpen ? 1 : 0.45
        lock.isHidden = isOpen
        glow.isHidden = !isOpen
        chargeGlow?.isHidden = !isOpen
        for pip in pips { pip.isHidden = !isOpen }

        let isFast = harvestsPerSec > ChamberNode.fastestVisibleCadence
        let grown = isFast ? 0.9 + 0.06 * CGFloat(sin(time * 12)) : CGFloat(progress)
        let glowScale = (60 + 20 * lit) / 50
        glow.xScale = glowScale
        glow.yScale = glowScale * 0.7
        glow.alpha = min(1, 0.25 + 0.4 * lit + 0.6 * flash)
        chargeGlow?.alpha = grown * grown * 0.8

        let colors = Theme.colors(route)
        for (index, pip) in pips.enumerated() {
            let isOn = grown * CGFloat(pips.count) > CGFloat(index)
            pip.color = isOn ? colors.bright : colors.deep
            pip.alpha = isOn ? 1 : 0.55
        }

        let shown = min(capacity, crystals.count)
        for (index, crystal) in crystals.enumerated() {
            crystal.isHidden = !isOpen || index >= shown
            guard !crystal.isHidden else { continue }
            let delay: CGFloat = shown > 1 ? CGFloat(index) / CGFloat(shown - 1) * 0.3 : 0.15
            let part = min(1, max(0, grown * 1.3 - delay))
            let eased = 1 - (1 - part) * (1 - part)
            crystal.setScale(crystalSize * (0.25 + 0.75 * eased))
        }
    }

    private func addPips() {
        for index in 0..<ChamberNode.pipCount {
            let angle = -CGFloat.pi / 2 + (CGFloat(index) + 0.5) / CGFloat(ChamberNode.pipCount) * 2 * .pi
            let pip = Textures.dot(radius: 3.6, color: .white)
            pip.yScale = pip.xScale * 0.67
            pip.position = CGPoint(x: cos(angle) * 29, y: -sin(angle) * 14)
            pip.zPosition = Layer.crystals + 1
            pips.append(pip)
            addChild(pip)
        }
    }

    /// Where crystals stand, in the order they appear as Chamber Capacity grows. y points down.
    private static func spots(_ route: Route) -> [CGPoint] {
        switch route {
        case .flow:
            [pt(0, 0), pt(-14, 0), pt(14, 0), pt(0, -9), pt(0, 9), pt(-26, 0), pt(26, 0), pt(-12, 9), pt(12, -8)]
        case .growth:
            [pt(-12, 2), pt(13, 0), pt(0, 9), pt(0, -9), pt(-24, 0)]
        case .pulse:
            [pt(0, 5)]
        }
    }
}
