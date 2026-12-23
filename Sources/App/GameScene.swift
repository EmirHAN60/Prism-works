import SpriteKit
import UIKit

/// Turns taps and time into game steps, shows the result and saves it.
final class GameScene: SKScene {
    private static let longestFrame = 0.25
    private static let holdDelay = 0.45
    private static let holdRepeat = 0.12

    /// Buying on while a finger stays on a card.
    private struct Hold {
        let upgrade: Upgrade
        var secondsLeft: Double
    }

    private let config: GameConfig
    private let store: SaveStore
    private var simulation: WorksSimulation

    /// Everything on screen, 390 points wide. Its position is the bottom left corner.
    private let stage = SKNode()
    private let sky = SKSpriteNode()
    private var world: WorldNode
    private let hud = HUDNode()
    private let panel: UpgradePanel
    private let toast = ToastNode()
    private let goalBar = GoalBar()
    private let buyHint = BuyHint()
    private var card: CardNode?
    private let sound = SoundPlayer()
    private let haptics = Haptics()
    private var insets = (top: CGFloat(0), bottom: CGFloat(0))
    private var stageHeight: CGFloat = 844

    private var hold: Hold?
    private var wantsPrismHint = false
    private var shownLight: Double
    private var secondsSinceSave = 0.0
    private var lastFrame: TimeInterval?
    /// While the app is in the background only `welcomeBack` pays, so no second counts twice.
    private var isAway = false

    init(config: GameConfig, store: SaveStore, size: CGSize) {
        self.config = config
        self.store = store
        let state = store.load(config: config, now: Date().timeIntervalSince1970)
        simulation = WorksSimulation(config: config, state: state)
        shownLight = state.light
        world = WorldNode(config: config, state: state)
        panel = UpgradePanel(config: config)
        super.init(size: size)
        scaleMode = .resizeFill
        backgroundColor = Theme.skies[0][1]

        sky.anchorPoint = .zero
        sky.zPosition = Layer.sky
        world.zPosition = Layer.world
        hud.zPosition = Layer.hud
        panel.zPosition = Layer.panel
        toast.zPosition = Layer.toast
        goalBar.zPosition = Layer.hud + 5
        buyHint.zPosition = Layer.hints
        buyHint.isHidden = true
        for node in [sky, world, hud, goalBar, panel, buyHint, toast] { stage.addChild(node) }
        showSky()
        listenToWorld()
        addChild(stage)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("The scene is created in code")
    }

    override func didMove(to view: SKView) {
        let center = NotificationCenter.default
        center.addObserver(self, selector: #selector(appWillResignActive), name: UIApplication.willResignActiveNotification, object: nil)
        center.addObserver(self, selector: #selector(appDidBecomeActive), name: UIApplication.didBecomeActiveNotification, object: nil)
        sound.prepare()
        haptics.prepare()
        if simulation.state.totalEarned == 0 {
            present(IntroCard(config: config, coveredSize: coveredSize))
        }
        welcomeBack()
    }

    /// Shows the colors of the current sky.
    private func showSky() {
        sky.texture = Textures.sky(simulation.state.sky)
    }

    private func listenToWorld() {
        world.onDelivery = { [weak self] route in
            switch route {
            case .flow: self?.sound.play(.flow)
            case .growth: self?.sound.play(.growth)
            case .pulse: self?.sound.play(.pulse)
            }
        }
    }

    private var coveredSize: CGSize {
        CGSize(width: sky.size.width + 4, height: stageHeight + 4)
    }

    func arrange(size: CGSize, topInset: CGFloat, bottomInset: CGFloat) {
        self.size = size
        insets = (top: topInset, bottom: bottomInset)
        // Very wide windows show the stage in the middle instead of cutting it off.
        let scale = min(size.width / Layout.stageWidth, size.height / 640)
        stage.setScale(scale)
        stage.position = CGPoint(x: (size.width - Layout.stageWidth * scale) / 2, y: 0)
        stageHeight = size.height / scale
        sky.size = CGSize(width: size.width / scale, height: stageHeight)
        sky.position = CGPoint(x: -stage.position.x / scale, y: 0)

        let top = stageHeight - max(8, topInset / scale)
        let bottom = max(6, bottomInset / scale - 8)
        hud.position = CGPoint(x: 0, y: top)
        toast.position = CGPoint(x: Layout.stageWidth / 2, y: top - 139)
        goalBar.position = CGPoint(x: Layout.stageWidth / 2, y: top - 95)
        panel.position = CGPoint(x: 0, y: bottom)
        buyHint.position = CGPoint(x: 71, y: bottom + Layout.panelHeight - 6)

        let ceiling = top - Layout.hudHeight
        let floor = bottom + Layout.panelHeight
        let worldScale = min(Layout.largestWorldScale, (ceiling - floor) / Layout.worldHeight)
        world.setScale(worldScale)
        world.position = CGPoint(x: Layout.stageWidth / 2, y: (ceiling + floor) / 2 + Layout.worldLift * worldScale)
        card?.position = middle
    }

    private var middle: CGPoint {
        CGPoint(x: Layout.stageWidth / 2, y: stageHeight / 2)
    }

    // MARK: Time

    override func update(_ currentTime: TimeInterval) {
        guard !isAway else { return }
        // Time comes from the frame clock, so changing the device clock while playing does nothing.
        let seconds = lastFrame.map { min(Self.longestFrame, max(0, currentTime - $0)) } ?? 0
        lastFrame = currentTime

        let result = simulation.advance(seconds: seconds)
        for harvest in result.harvests { world.showHarvest(harvest) }
        announce(result.unlocked)
        keepBuying(seconds: seconds)

        shownLight += (simulation.state.light - shownLight) * (1 - exp(-seconds * 12))
        hud.show(light: shownLight, incomePerSec: simulation.incomePerSec, route: simulation.state.activeRoute)
        panel.update(simulation: simulation)
        goalBar.update(simulation: simulation, seconds: seconds)
        world.update(simulation: simulation, seconds: seconds, hintText: prismHint)
        buyHint.isHidden = !wantsBuyHint

        secondsSinceSave += seconds
        if secondsSinceSave >= config.secondsBetweenSaves { save() }
    }

    /// The one hint beside the prism that helps most right now.
    private var prismHint: String? {
        guard card == nil else { return nil }
        if wantsPrismHint { return L10n.tapPrism }
        let isAnyRested = Route.allCases.contains { simulation.isRested($0) }
        guard isAnyRested, !simulation.state.knowsSurge else { return nil }
        return L10n.tapForBoost(NumberText.wholeMultiplier(config.surgeBoost))
    }

    private var wantsBuyHint: Bool {
        let state = simulation.state
        let hasBought = Upgrade.allCases.contains { state.levels[$0] > config.startLevel }
        return card == nil && state.sky == 1 && !hasBought && simulation.canBuy(.speed)
    }

    @objc private func appWillResignActive() {
        hold = nil
        save()
        isAway = true
    }

    @objc private func appDidBecomeActive() {
        welcomeBack()
    }

    private func save() {
        secondsSinceSave = 0
        simulation.markActive(now: Date().timeIntervalSince1970)
        store.save(simulation.state)
    }

    /// Pays for the time away. Running it twice pays only once, because `lastActiveAt` has moved on.
    private func welcomeBack() {
        isAway = false
        lastFrame = nil
        let report = simulation.returnFromAway(now: Date().timeIntervalSince1970)
        shownLight = simulation.state.light
        announce(report.unlocked)
        // A new player who has not read the start card yet keeps it.
        if report.awaySeconds >= config.awayReportAfterSeconds, report.earned > 0, !(card is IntroCard) {
            present(AwayCard(report: report, config: config, coveredSize: coveredSize))
        }
        save()
    }

    // MARK: Events

    private func announce(_ routes: [Route]) {
        for route in routes {
            sound.play(.unlock)
            haptics.success()
            toast.show(L10n.unlocked(route), color: Theme.colors(route).main)
            world.celebrate(route)
            wantsPrismHint = true
        }
    }

    private func tapPrism() {
        world.kickPrism()
        if simulation.switchRoute() {
            wantsPrismHint = false
            sound.play(simulation.isSurging ? .surge : .move)
            haptics.switchRoute(isSurge: simulation.isSurging)
            world.showSwitch(to: simulation.state.activeRoute)
            save()
        } else if let next = simulation.nextLockedRoute {
            let goal = NumberText.short(config.rule(next).unlockAt)
            toast.show(L10n.unlocks(next, at: goal), color: Theme.colors(next).main)
        }
    }

    @discardableResult
    private func buy(_ upgrade: Upgrade) -> Bool {
        guard simulation.buy(upgrade) else { return false }
        panel.flashBought(upgrade)
        sound.play(.buy)
        haptics.buy()
        let route = config.route(boostedBy: upgrade)
        let isBoostLevel = simulation.state.levels[upgrade] % config.rule(route).boostEvery == 0
        if isBoostLevel, simulation.isUnlocked(route) {
            let message = L10n.name(route) + " " + NumberText.multiplier(config.routeBoost)
            toast.show(message, color: Theme.colors(route).main)
            world.celebrate(route)
        }
        save()
        return true
    }

    // MARK: Islands and skies

    private func lightIsland() {
        guard simulation.hasDarkIsland else {
            present(TravelCard(config: config, coveredSize: coveredSize))
            return
        }
        guard simulation.lightIsland() else { return }
        sound.play(.send)
        save()
        world.sendLight(toIsland: simulation.state.litIslands - 1) { [weak self] in self?.islandLit() }
    }

    private func islandLit() {
        sound.play(.island)
        haptics.success()
        toast.show(L10n.islandLit(gain: NumberText.gain(config.islandBoost)), color: Theme.light)
        guard !simulation.hasDarkIsland else { return }
        run(.sequence([.wait(forDuration: 1.6), .run { [weak self] in
            guard let self, card == nil, !simulation.hasDarkIsland else { return }
            present(TravelCard(config: config, coveredSize: coveredSize))
        }]))
    }

    private func travel() {
        guard simulation.travel() else { return }
        save()
        shownLight = 0
        wantsPrismHint = false
        world.removeFromParent()
        world = WorldNode(config: config, state: simulation.state)
        world.zPosition = Layer.world
        stage.addChild(world)
        listenToWorld()
        showSky()
        arrange(size: size, topInset: insets.top, bottomInset: insets.bottom)
        sound.play(.travel)
        haptics.success()
        toast.show(L10n.welcome(sky: simulation.state.sky), color: Theme.light)
    }

    // MARK: Cards

    private func present(_ newCard: CardNode) {
        card?.removeFromParent()
        newCard.position = middle
        newCard.zPosition = Layer.report
        stage.addChild(newCard)
        card = newCard
    }

    private func tap(_ shown: CardNode, at point: CGPoint) {
        let isTravel = shown is TravelCard
        // The travel card starts something new, so only its button does that and a tap beside it closes it.
        if isTravel, !shown.isButton(at: point), shown.isInside(point) { return }
        shown.removeFromParent()
        card = nil
        if isTravel, shown.isButton(at: point) {
            travel()
        } else {
            sound.play(.buy)
        }
    }

    private func keepBuying(seconds: Double) {
        guard var held = hold else { return }
        held.secondsLeft -= seconds
        hold = held
        guard held.secondsLeft <= 0 else { return }
        hold = buy(held.upgrade) ? Hold(upgrade: held.upgrade, secondsLeft: Self.holdRepeat) : nil
    }

    // MARK: Touches

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        if let card {
            tap(card, at: touch.location(in: card))
        } else if goalBar.isHit(at: touch.location(in: goalBar)) {
            lightIsland()
        } else if let upgrade = panel.upgrade(at: touch.location(in: panel)) {
            if buy(upgrade) { hold = Hold(upgrade: upgrade, secondsLeft: Self.holdDelay) }
        } else if world.isPrism(at: touch.location(in: world)) {
            tapPrism()
        } else if simulation.canLightIsland, world.isIsland(simulation.state.litIslands, at: touch.location(in: world)) {
            lightIsland()
        } else if let route = world.route(at: touch.location(in: world)),
                  simulation.isUnlocked(route), route != simulation.state.activeRoute {
            // A tap on a chamber points to the prism, which moves the beam.
            wantsPrismHint = true
        }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        hold = nil
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        hold = nil
    }
}
