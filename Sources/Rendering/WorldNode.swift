import SpriteKit
import UIKit

/// The floating works: lamp, prism, chambers, rails and hub, with all their motion.
final class WorldNode: SKNode {
    private static let deliverySeconds = 0.8
    /// At high speed only some deliveries are drawn. The numbers always count all of them.
    private static let secondsBetweenDeliveries = 0.4

    private let sunbeam = BeamNode(color: Theme.sunbeam, name: "sun")
    private let lampGlow = Textures.glow(Theme.sunbeam, name: "sun", radius: 44)
    private let hub = Textures.hub()
    private let hubGlow = Textures.glow(Theme.light, name: "hub", radius: 52)
    private let prism = SKNode()
    private let hint = SKNode()
    private let hintRing = SKShapeNode(circleOfRadius: 34)
    private var beams: [Route: BeamNode] = [:]
    private var prisms: [Route: SKSpriteNode] = [:]
    private var prismGlows: [Route: SKSpriteNode] = [:]
    private var chambers: [Route: ChamberNode] = [:]
    private var pills: [Route: RoutePill] = [:]
    private var railLights: [Route: SKShapeNode] = [:]

    private var time = 0.0
    /// How strongly the beam rests on each route. Eases from one to the other after a tap.
    private var lit: [Route: CGFloat] = [:]
    private var flash: [Route: CGFloat] = [:]
    private var lastDelivery: [Route: Double] = [:]
    private var prismKick: CGFloat = 0
    private var hubKick: CGFloat = 0

    init(config: GameConfig, activeRoute: Route) {
        super.init()
        let haze = Textures.glow(Theme.haze, name: "haze", radius: 260)
        haze.alpha = 0.35
        haze.zPosition = Layer.haze
        addChild(haze)
        let backdrop = Textures.backdrop()
        backdrop.zPosition = Layer.backdrop
        addChild(backdrop)

        for route in Route.allCases {
            lit[route] = route == activeRoute ? 1 : 0
            addRoute(route, config: config)
        }
        addHub()
        addPrism()
        addHint()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("The world is created in code")
    }

    // MARK: Input

    /// `point` is in this node's coordinates.
    func isPrism(at point: CGPoint) -> Bool {
        let heart = Layout.prismHeart.onStage
        return hypot(point.x - heart.x, point.y - heart.y) <= Layout.prismTouchRadius
    }

    // MARK: Events

    func kickPrism() {
        prismKick = 1
    }

    func showSwitch(to route: Route) {
        addRing(at: Layout.prismHeart, color: Theme.colors(route).main, radius: 60)
    }

    /// A route opened or got a multiplier.
    func celebrate(_ route: Route) {
        flash[route] = 1
        addRing(at: Layout.chamber(route), color: Theme.colors(route).main, radius: 90)
    }

    func showHarvest(_ harvest: Harvest) {
        let route = harvest.route
        flash[route] = 1
        if let last = lastDelivery[route], time - last < Self.secondsBetweenDeliveries { return }
        lastDelivery[route] = time

        let packets: Int
        switch route {
        case .flow: packets = 1
        case .growth: packets = 2
        case .pulse: packets = 5
        }
        for index in 0..<packets {
            let isLast = index == packets - 1
            sendPacket(route, delay: Double(index) * 0.09, amount: isLast ? harvest.amount : nil)
        }
        if route == .pulse {
            addRing(at: Layout.chamber(.pulse), color: Theme.colors(.pulse).main, radius: 130)
        }
        addSparks(route)
    }

    // MARK: Every frame

    func update(simulation: WorksSimulation, seconds: Double, wantsHint: Bool) {
        time += seconds
        let state = simulation.state
        let ease = CGFloat(1 - exp(-seconds * 12))
        let fade = CGFloat(exp(-seconds * 5))
        prismKick *= fade
        hubKick *= fade

        let isCalm = UIAccessibility.isReduceMotionEnabled
        let bob: CGFloat = isCalm ? 0 : CGFloat(sin(time * 1.6)) * 3
        let flicker: CGFloat = isCalm ? 1 : 1 + CGFloat(sin(time * 9)) * 0.05
        let heart = Layout.prismHeart.onStage.shifted(y: -bob)
        prism.position = heart
        prism.setScale(1 + prismKick * 0.14)
        sunbeam.shine(from: Layout.emitter.shifted(y: -8).onStage, to: heart.shifted(y: 20), strength: 1, flicker: flicker)

        for route in Route.allCases {
            let isActive = route == state.activeRoute
            let isOpen = simulation.isUnlocked(route)
            let goal: CGFloat = isActive ? 1 : 0
            let before = lit[route] ?? goal
            let light = before + (goal - before) * ease
            let shine = (flash[route] ?? 0) * fade
            lit[route] = light
            flash[route] = shine

            let speed = simulation.currentHarvestsPerSec(route)
            let progress = state.progress[route]
            chambers[route]?.show(
                isOpen: isOpen, progress: progress, harvestsPerSec: speed,
                capacity: simulation.config.capacity(level: state.levels.capacity), lit: light, flash: shine, time: time
            )
            let isFast = speed > ChamberNode.fastestVisibleCadence
            pills[route]?.show(isOpen: isOpen, isActive: isActive, progress: isFast ? 1 : progress)
            beams[route]?.isHidden = !isOpen
            beams[route]?.shine(
                from: heart.shifted(y: -4), to: Layout.chamber(route).shifted(y: -8).onStage,
                strength: 0.16 + 0.84 * light, flicker: flicker
            )
            prisms[route]?.alpha = isActive ? 1 : 0
            prismGlows[route]?.alpha = light * (0.5 + prismKick * 0.4)
            railLights[route]?.alpha = isOpen ? 0.75 : 0.18
        }

        hub.setScale(1 + hubKick * 0.05)
        hubGlow.alpha = min(1, 0.35 + hubKick * 0.5)
        updateHint(isShown: wantsHint)
    }

    // MARK: Building

    private func addRoute(_ route: Route, config: GameConfig) {
        let colors = Theme.colors(route)
        let place = Layout.chamber(route)

        let path = CGMutablePath()
        path.addLines(between: Pen.railPoints(route).map(\.onStage))
        let railLight = SKShapeNode(path: path)
        railLight.strokeColor = colors.main
        railLight.lineWidth = 3.5
        railLight.lineCap = .round
        railLight.zPosition = Layer.rails
        railLights[route] = railLight
        addChild(railLight)

        let chamber = ChamberNode(route: route)
        chamber.position = place.onStage
        chambers[route] = chamber
        addChild(chamber)

        let beam = BeamNode(color: colors.main, name: route.rawValue)
        beam.zPosition = Layer.beams
        beams[route] = beam
        addChild(beam)

        let pill = RoutePill(route: route, unlockAt: config.rule(route).unlockAt)
        pill.position = place.shifted(y: 51).onStage
        pill.zPosition = Layer.labels
        pills[route] = pill
        addChild(pill)

        let glow = Textures.glow(colors.main, name: route.rawValue, radius: 74)
        glow.zPosition = 0
        prismGlows[route] = glow
        prism.addChild(glow)
        let picture = Textures.prism(route)
        picture.zPosition = 1
        prisms[route] = picture
        prism.addChild(picture)
    }

    private func addPrism() {
        sunbeam.zPosition = Layer.beams + 1
        addChild(sunbeam)
        lampGlow.position = Layout.emitter.shifted(y: -20).onStage
        lampGlow.alpha = 0.55
        lampGlow.zPosition = Layer.beams + 2
        addChild(lampGlow)
        prism.zPosition = Layer.prism
        addChild(prism)
    }

    private func addHub() {
        hub.position = Layout.hub.onStage
        hub.zPosition = Layer.hub
        addChild(hub)
        hubGlow.position = Layout.hub.shifted(y: -10).onStage
        hubGlow.yScale = hubGlow.xScale * 0.6
        hubGlow.zPosition = Layer.hub + 1
        addChild(hubGlow)
    }

    // MARK: Hint

    private func addHint() {
        let label = TextLabel(size: 14, weight: .bold, color: Theme.ink, maxWidth: 118)
        label.show(L10n.tapPrism)
        let width = label.textWidth + 20
        let box = RoundedBox(size: CGSize(width: width, height: 30), radius: 15, color: .white)
        box.position = CGPoint(x: 48 + width / 2, y: 0)
        label.position = CGPoint(x: 58, y: 0)
        label.zPosition = 1
        hintRing.fillColor = .clear
        hintRing.strokeColor = .white
        hintRing.lineWidth = 3
        for node in [box, label, hintRing] { hint.addChild(node) }
        hint.position = Layout.prism.shifted(y: -6).onStage
        hint.zPosition = Layer.effects
        hint.isHidden = true
        addChild(hint)
    }

    private func updateHint(isShown: Bool) {
        hint.isHidden = !isShown
        guard isShown else { return }
        let part = CGFloat((time * 0.8).truncatingRemainder(dividingBy: 1))
        hintRing.setScale(1 + 0.65 * part)
        hintRing.alpha = 1 - part
    }

    // MARK: Effects

    private func addRing(at place: CGPoint, color: SKColor, radius: CGFloat) {
        let ring = SKShapeNode(ellipseOf: CGSize(width: radius * 2, height: radius))
        ring.strokeColor = color
        ring.fillColor = .clear
        ring.lineWidth = 4
        ring.position = place.onStage
        ring.zPosition = Layer.effects
        ring.setScale(0.05)
        addChild(ring)
        let grow = SKAction.scale(to: 1, duration: 0.7)
        grow.timingMode = .easeOut
        ring.run(.sequence([.group([grow, .fadeOut(withDuration: 0.7)]), .removeFromParent()]))
    }

    private func addSparks(_ route: Route) {
        let isBurst = route == .pulse
        let color = Theme.colors(route).main
        for _ in 0..<(isBurst ? 14 : 5) {
            let angle = CGFloat.random(in: 0 ..< 2 * .pi)
            let reach = 16 + CGFloat.random(in: 0 ..< (isBurst ? 72 : 28))
            let spark = Textures.dot(radius: 2.8, color: color)
            spark.position = Layout.chamber(route).shifted(y: -12).onStage
            spark.zPosition = Layer.effects
            addChild(spark)
            let move = SKAction.moveBy(x: cos(angle) * reach, y: sin(angle) * reach * 0.6 + 10, duration: 0.8)
            move.timingMode = .easeOut
            let vanish = SKAction.group([move, .fadeOut(withDuration: 0.8), .scale(to: 0.05, duration: 0.8)])
            spark.run(.sequence([vanish, .removeFromParent()]))
        }
    }

    /// Sends crystals along the rail. The one with the amount shows it when it reaches the hub.
    private func sendPacket(_ route: Route, delay: Double, amount: Double?) {
        let packet = SKNode()
        let glow = Textures.glow(Theme.colors(route).main, name: route.rawValue, radius: 22)
        glow.alpha = 0.8
        let crystal = Textures.crystal(route)
        crystal.setScale(0.6)
        crystal.position = CGPoint(x: 0, y: -10)
        crystal.zPosition = 0.1
        packet.addChild(glow)
        packet.addChild(crystal)
        packet.zPosition = Layer.packets
        packet.position = Layout.railPoint(route, at: 0).shifted(y: -5).onStage
        packet.isHidden = true
        addChild(packet)

        let duration = Self.deliverySeconds
        let ride = SKAction.customAction(withDuration: duration) { node, elapsed in
            let part = min(1, elapsed / CGFloat(duration))
            let eased = part * part * (3 - 2 * part)
            node.position = Layout.railPoint(route, at: eased).shifted(y: -5).onStage
        }
        let arrive = SKAction.run { [weak self] in
            self?.hubKick = 1
            if let amount { self?.addAmount(amount, route: route) }
        }
        packet.run(.sequence([.wait(forDuration: delay), .unhide(), ride, arrive, .removeFromParent()]))
    }

    private func addAmount(_ amount: Double, route: Route) {
        let label = TextLabel(size: 16, weight: .heavy, color: Theme.colors(route).bright, align: .center, maxWidth: 120)
        label.show("+" + NumberText.short(amount))
        let side: CGFloat
        switch route {
        case .flow: side = -34
        case .growth: side = 34
        case .pulse: side = 0
        }
        label.position = Layout.hub.shifted(x: side, y: -34).onStage
        label.zPosition = Layer.effects
        addChild(label)
        let fade = SKAction.sequence([.wait(forDuration: 0.7), .fadeOut(withDuration: 0.4)])
        label.run(.sequence([.group([.moveBy(x: 0, y: 29, duration: 1.1), fade]), .removeFromParent()]))
    }
}
