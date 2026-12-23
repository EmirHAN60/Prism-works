import SpriteKit

/// The three upgrades in a row. Its position is the bottom left corner of the stage.
final class UpgradePanel: SKNode {
    private let cards: [UpgradeCard]

    init(config: GameConfig) {
        cards = Upgrade.allCases.map { UpgradeCard(upgrade: $0, config: config) }
        super.init()
        for (index, card) in cards.enumerated() {
            card.position = CGPoint(x: 71 + CGFloat(index) * 124, y: Layout.panelHeight - 8 - UpgradeCard.size.height / 2)
            addChild(card)
        }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("The panel is created in code")
    }

    /// `point` is in this node's coordinates.
    func upgrade(at point: CGPoint) -> Upgrade? {
        cards.first { $0.isHit(at: point) }?.upgrade
    }

    func flashBought(_ upgrade: Upgrade) {
        cards.first { $0.upgrade == upgrade }?.flashBought()
    }

    func update(simulation: WorksSimulation) {
        for card in cards { card.update(simulation: simulation) }
    }
}
