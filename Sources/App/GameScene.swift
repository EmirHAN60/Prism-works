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
    private let sky = SKSpriteNode(texture: Textures.sky())
    private let world: WorldNode
    private let hud = HUDNode()
    private let panel: UpgradePanel
    private let toast = ToastNode()
    private var awayReport: AwayReportNode?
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
        world = WorldNode(config: config, activeRoute: state.activeRoute)
        panel = UpgradePanel(config: config)
        super.init(size: size)
        scaleMode = .resizeFill
        backgroundColor = Theme.skyMiddle

        sky.anchorPoint = .zero
        sky.zPosition = Layer.sky
        world.zPosition = Layer.world
        hud.zPosition = Layer.hud
        panel.zPosition = Layer.panel
        toast.zPosition = Layer.toast
        for node in [sky, world, hud, panel, toast] { stage.addChild(node) }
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
        welcomeBack()
    }

    func arrange(size: CGSize, topInset: CGFloat, bottomInset: CGFloat) {
        self.size = size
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
        toast.position = CGPoint(x: Layout.stageWidth / 2, y: top - 99)
        panel.position = CGPoint(x: 0, y: bottom)

        let ceiling = top - Layout.hudHeight
        let floor = bottom + Layout.panelHeight
        let worldScale = min(Layout.largestWorldScale, (ceiling - floor) / Layout.worldHeight)
        world.setScale(worldScale)
        world.position = CGPoint(x: Layout.stageWidth / 2, y: (ceiling + floor) / 2 + Layout.worldLift * worldScale)
        awayReport?.position = middle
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
        world.update(simulation: simulation, seconds: seconds, wantsHint: wantsPrismHint && awayReport == nil)

        secondsSinceSave += seconds
        if secondsSinceSave >= config.secondsBetweenSaves { save() }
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
        if report.awaySeconds >= config.awayReportAfterSeconds, report.earned > 0 { show(report) }
        save()
    }

    private func show(_ report: AwayReport) {
        awayReport?.removeFromParent()
        let covered = CGSize(width: sky.size.width + 4, height: stageHeight + 4)
        let node = AwayReportNode(report: report, config: config, coveredSize: covered)
        node.position = middle
        node.zPosition = Layer.report
        stage.addChild(node)
        awayReport = node
    }

    // MARK: Events

    private func announce(_ routes: [Route]) {
        for route in routes {
            toast.show(L10n.unlocked(route), color: Theme.colors(route).main)
            world.celebrate(route)
            wantsPrismHint = true
        }
    }

    private func tapPrism() {
        world.kickPrism()
        if simulation.switchRoute() {
            wantsPrismHint = false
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
        if let report = awayReport {
            report.removeFromParent()
            awayReport = nil
            return
        }
        if let upgrade = panel.upgrade(at: touch.location(in: panel)) {
            if buy(upgrade) { hold = Hold(upgrade: upgrade, secondsLeft: Self.holdDelay) }
        } else if world.isPrism(at: touch.location(in: world)) {
            tapPrism()
        }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        hold = nil
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        hold = nil
    }
}
