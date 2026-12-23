import SpriteKit

/// A card in the middle of the screen over a dark shade, with one button.
class CardNode: SKNode {
    let size: CGSize
    private let button = RoundedBox(size: CGSize(width: 10, height: 10), radius: 5, color: Theme.light)
    private let buttonSize: CGSize

    init(size: CGSize, buttonText: String, coveredSize: CGSize) {
        self.size = size
        buttonSize = CGSize(width: size.width - 90, height: 46)
        super.init()
        let shade = SKSpriteNode(color: Theme.shadow.faded(0.7), size: coveredSize)
        let card = RoundedBox(size: size, radius: 28, color: Theme.card)
        card.zPosition = 1
        addChild(shade)
        addChild(card)
        button.resize(to: buttonSize, radius: 18)
        button.position = CGPoint(x: 0, y: -size.height / 2 + 39)
        button.zPosition = 2
        addChild(button)
        addText(buttonText, size: 18, weight: .heavy, color: Theme.ink, y: button.position.y)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("Cards are created in code")
    }

    /// `point` is in this node's coordinates.
    func isButton(at point: CGPoint) -> Bool {
        abs(point.x - button.position.x) <= buttonSize.width / 2 && abs(point.y - button.position.y) <= buttonSize.height / 2
    }

    func isInside(_ point: CGPoint) -> Bool {
        abs(point.x) <= size.width / 2 && abs(point.y) <= size.height / 2
    }

    func addText(_ text: String, size textSize: CGFloat, weight: UIFont.Weight, color: SKColor, y: CGFloat) {
        let label = TextLabel(size: textSize, weight: weight, color: color, align: .center, maxWidth: size.width - 40)
        label.show(text)
        label.position = CGPoint(x: 0, y: y)
        label.zPosition = 3
        addChild(label)
    }

    /// A large number with a gem in front of it.
    func addAmount(_ text: String, y: CGFloat) {
        let amount = TextLabel(size: 38, weight: .heavy, color: Theme.ink, align: .center, maxWidth: 230)
        amount.show(text)
        amount.position = CGPoint(x: 14, y: y)
        amount.zPosition = 3
        addChild(amount)
        let gem = Textures.gem(size: 1.5)
        gem.position = CGPoint(x: -amount.textWidth / 2 - 8, y: y + 1)
        gem.zPosition = 3
        addChild(gem)
    }
}

/// Shown after a break: how long it was and what the works earned.
final class AwayCard: CardNode {
    init(report: AwayReport, config: GameConfig, coveredSize: CGSize) {
        super.init(size: CGSize(width: 310, height: 250), buttonText: L10n.collect, coveredSize: coveredSize)
        addText(L10n.awayTitle, size: 20, weight: .heavy, color: Theme.ink, y: 89)
        addText(L10n.duration(seconds: report.awaySeconds), size: 15, weight: .semibold, color: Theme.inkSoft, y: 63)
        addAmount("+" + NumberText.short(report.earned), y: 18)
        var notes: [String] = []
        if report.bursts > 0 { notes.append(L10n.bursts(report.bursts)) }
        if report.isCapped { notes.append(L10n.capped(L10n.duration(seconds: config.maxOfflineSeconds))) }
        for (index, note) in notes.enumerated() {
            addText(note, size: 14, weight: .semibold, color: Theme.inkSoft, y: -18 - CGFloat(index) * 20)
        }
    }
}

/// The first card says what the game is about, in four pictures.
final class IntroCard: CardNode {
    init(config: GameConfig, coveredSize: CGSize) {
        super.init(size: CGSize(width: 334, height: 380), buttonText: L10n.start, coveredSize: coveredSize)
        addText(L10n.introTitle, size: 21, weight: .heavy, color: Theme.ink, y: 150)

        let speed = Textures.icon(.speed)
        speed.setScale(1.1)
        let prism = Textures.prism(.flow)
        prism.setScale(0.5)
        prism.position.y = -4
        let island = Textures.island(.house, isLit: true)
        island.setScale(0.75)
        island.position.y = -6
        let rows: [(SKSpriteNode, String)] = [
            (Textures.gem(size: 1.3), L10n.introLight),
            (speed, L10n.introUpgrade),
            (prism, L10n.introPrism),
            (island, L10n.introIslands(config.islandGoals.count))
        ]
        for (index, row) in rows.enumerated() {
            let y = 98 - CGFloat(index) * 56
            row.0.position = CGPoint(x: -121, y: y + row.0.position.y)
            row.0.zPosition = 3
            addChild(row.0)
            let words = TextLabel(size: 16, weight: .semibold, color: Theme.ink, maxWidth: 236)
            words.show(row.1)
            words.position = CGPoint(x: -85, y: y)
            words.zPosition = 3
            addChild(words)
        }
    }
}

/// Shown when every island shines: the way to the next sky.
final class TravelCard: CardNode {
    init(config: GameConfig, coveredSize: CGSize) {
        super.init(size: CGSize(width: 310, height: 250), buttonText: L10n.travel, coveredSize: coveredSize)
        addText(L10n.travelTitle, size: 20, weight: .heavy, color: Theme.ink, y: 87)
        addAmount(NumberText.wholeMultiplier(config.skyBoost), y: 36)
        addText(L10n.travelBoost, size: 15, weight: .bold, color: Theme.ink, y: -3)
        addText(L10n.travelReset, size: 14, weight: .semibold, color: Theme.inkSoft, y: -27)
    }
}
