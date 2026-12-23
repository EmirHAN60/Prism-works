import SpriteKit

/// Shown after a break: how long it was and what the works earned. A tap closes it.
/// Its position is the middle of the screen.
final class AwayReportNode: SKNode {
    init(report: AwayReport, config: GameConfig, coveredSize: CGSize) {
        super.init()
        let shade = SKSpriteNode(color: Theme.shadow.faded(0.7), size: coveredSize)
        let card = RoundedBox(size: CGSize(width: 310, height: 250), radius: 28, color: Theme.card)
        card.zPosition = 1
        addChild(shade)
        addChild(card)

        addText(L10n.awayTitle, size: 20, weight: .heavy, color: Theme.ink, y: 89)
        addText(L10n.duration(seconds: report.awaySeconds), size: 15, weight: .semibold, color: Theme.inkSoft, y: 63)

        let amount = TextLabel(size: 38, weight: .heavy, color: Theme.ink, align: .center, maxWidth: 230)
        amount.show("+" + NumberText.short(report.earned))
        amount.position = CGPoint(x: 14, y: 18)
        amount.zPosition = 2
        addChild(amount)
        let gem = Textures.gem(size: 1.5)
        gem.position = CGPoint(x: -amount.textWidth / 2 - 8, y: 19)
        gem.zPosition = 2
        addChild(gem)

        var notes: [String] = []
        if report.bursts > 0 { notes.append(L10n.bursts(report.bursts)) }
        if report.isCapped { notes.append(L10n.capped(L10n.duration(seconds: config.maxOfflineSeconds))) }
        for (index, note) in notes.enumerated() {
            addText(note, size: 14, weight: .semibold, color: Theme.inkSoft, y: -18 - CGFloat(index) * 20)
        }

        let button = RoundedBox(size: CGSize(width: 220, height: 46), radius: 18, color: Theme.light)
        button.position = CGPoint(x: 0, y: -86)
        button.zPosition = 2
        addChild(button)
        addText(L10n.collect, size: 18, weight: .heavy, color: Theme.ink, y: -86)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("The report is created in code")
    }

    private func addText(_ text: String, size: CGFloat, weight: UIFont.Weight, color: SKColor, y: CGFloat) {
        let label = TextLabel(size: size, weight: weight, color: color, align: .center, maxWidth: 270)
        label.show(text)
        label.position = CGPoint(x: 0, y: y)
        label.zPosition = 3
        addChild(label)
    }
}
