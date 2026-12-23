import SpriteKit

/// One upgrade: what it does now and next, how far the next route boost is, and its price.
final class UpgradeCard: SKNode {
    static let size = CGSize(width: 118, height: 140)

    let upgrade: Upgrade
    private let config: GameConfig
    private let route: Route
    private let title: SKNode
    private let level = TextLabel(size: 13, weight: .bold, color: Theme.inkSoft, align: .right, maxWidth: 64)
    private let effect = TextLabel(size: 13, weight: .semibold, color: Theme.inkSoft, maxWidth: 98)
    private let boost = TextLabel(size: 11.5, weight: .bold, color: Theme.inkSoft, maxWidth: 98)
    private let price = TextLabel(size: 16, weight: .heavy, color: .white, align: .center, maxWidth: 80)
    private let gem = Textures.gem(size: 0.72)
    private let button = RoundedBox(size: CGSize(width: 104, height: 32), radius: 13, color: Theme.plate)
    private let flash = RoundedBox(size: UpgradeCard.size, radius: 18, color: Theme.light)
    private let bar = SKShapeNode()
    private var shown: Content?

    private struct Content: Equatable {
        let level: Int
        let canBuy: Bool
        let isRouteOpen: Bool
    }

    init(upgrade: Upgrade, config: GameConfig) {
        self.upgrade = upgrade
        self.config = config
        route = config.route(boostedBy: upgrade)
        let name = TextLabel(size: 14, weight: .heavy, color: Theme.ink, maxWidth: 98)
        name.show(L10n.name(upgrade))
        title = name
        super.init()

        let shade = RoundedBox(size: UpgradeCard.size, radius: 18, color: Theme.shadow.faded(0.33))
        shade.position = CGPoint(x: 0, y: -3)
        shade.zPosition = 0
        let card = RoundedBox(size: UpgradeCard.size, radius: 18, color: Theme.card)
        card.zPosition = 1
        flash.zPosition = 2
        flash.alpha = 0
        let track = RoundedBox(size: CGSize(width: 98, height: 5), radius: 2.5, color: Theme.track)
        track.position = place(59, 76.5)
        let icon = Textures.icon(upgrade)
        icon.setScale(0.85)
        icon.position = place(20, 20)

        level.position = place(107, 20)
        title.position = place(10, 43)
        effect.position = place(10, 61)
        boost.position = place(10, 89)
        button.position = place(59, 117)
        bar.strokeColor = .clear
        bar.lineWidth = 0
        for node in [track, icon, level, title, effect, boost, button] { node.zPosition = 3 }
        for node in [bar, price, gem] { node.zPosition = 4 }
        for node in [shade, card, flash, track, icon, level, title, effect, boost, button, bar, price, gem] { addChild(node) }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("Cards are created in code")
    }

    /// `point` is in the parent's coordinates.
    func isHit(at point: CGPoint) -> Bool {
        abs(point.x - position.x) <= UpgradeCard.size.width / 2 && abs(point.y - position.y) <= UpgradeCard.size.height / 2
    }

    func flashBought() {
        flash.removeAllActions()
        flash.alpha = 0.7
        flash.run(.fadeOut(withDuration: 0.4))
    }

    func update(simulation: WorksSimulation) {
        let now = Content(
            level: simulation.state.levels[upgrade],
            canBuy: simulation.canBuy(upgrade),
            isRouteOpen: simulation.isUnlocked(route)
        )
        guard now != shown else { return }
        shown = now
        level.show(L10n.level(now.level))
        if simulation.isMaxed(upgrade) {
            showMaxed(level: now.level)
        } else {
            showNext(now)
        }
    }

    private func showNext(_ now: Content) {
        effect.show(effectText(level: now.level) + " → " + effectText(level: now.level + 1))
        let colors = Theme.colors(route)
        let every = config.rule(route).boostEvery
        showBar(part: CGFloat(now.level % every) / CGFloat(every), color: now.isRouteOpen ? colors.main : Theme.barOff)
        boost.show(
            L10n.nextBoost(
                route: now.isRouteOpen ? L10n.name(route) : "?",
                multiplier: NumberText.multiplier(config.routeBoost),
                level: config.nextBoostLevel(route, level: now.level)
            ),
            color: now.isRouteOpen ? colors.deep : Theme.inkSoft
        )
        button.fillColor = now.canBuy ? Theme.plate : Theme.cardOff
        price.show(NumberText.short(config.cost(upgrade, level: now.level)), color: now.canBuy ? .white : Theme.inkSoft)
        price.position = place(68, 117)
        gem.position = place(56 - price.textWidth / 2, 117)
        gem.alpha = now.canBuy ? 1 : 0.55
        gem.isHidden = false
    }

    private func showMaxed(level: Int) {
        effect.show(effectText(level: level))
        showBar(part: 1, color: Theme.colors(route).main)
        boost.show("")
        button.fillColor = Theme.cardOff
        price.show(L10n.max, color: Theme.inkSoft)
        price.position = place(59, 117)
        gem.isHidden = true
    }

    private func effectText(level: Int) -> String {
        switch upgrade {
        case .speed:
            NumberText.multiplier(config.ratePerSec(level: level) / config.ratePerSec(level: config.startLevel))
        case .value:
            // Shown times ten, so that the first steps are easy to see.
            NumberText.short(config.valuePerUnit(level: level) * 10)
        case .capacity:
            String(config.capacity(level: level))
        }
    }

    private func showBar(part: CGFloat, color: SKColor) {
        bar.isHidden = part <= 0
        guard part > 0 else { return }
        let start = place(10, 79)
        let box = CGRect(x: start.x, y: start.y, width: max(5, 98 * part), height: 5)
        bar.path = CGPath(roundedRect: box, cornerWidth: 2.5, cornerHeight: 2.5, transform: nil)
        bar.fillColor = color
    }

    /// Measured from the card's top left corner, y pointing down.
    private func place(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
        CGPoint(x: x - UpgradeCard.size.width / 2, y: UpgradeCard.size.height / 2 - y)
    }
}
