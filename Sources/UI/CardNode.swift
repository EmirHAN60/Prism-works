import SpriteKit

/// What a button on a card does.
enum CardAction {
    /// Closes the card and goes on with the game.
    case goOn
    case watchVideo
    case travel
    case buyRemoveAds
}

struct CardButton {
    enum Style {
        case gold
        case plain
        /// Only words, for the least important choice.
        case link
    }

    let text: String
    let action: CardAction
    var style = Style.gold
    var hasPlayMark = false

    fileprivate var height: CGFloat { style == .link ? 30 : 46 }
}

/// A card in the middle of the screen over a dark shade, with one or more buttons below its content.
class CardNode: SKNode {
    static let width: CGFloat = 310
    let size: CGSize
    /// Seconds since the card appeared.
    var age = 0.0
    private var places: [(action: CardAction, frame: CGRect)] = []

    init(width: CGFloat = CardNode.width, contentHeight: CGFloat, buttons: [CardButton], coveredSize: CGSize) {
        let gap: CGFloat = 8
        size = CGSize(width: width, height: contentHeight + buttons.reduce(0) { $0 + $1.height + gap } + 8)
        super.init()
        let shade = SKSpriteNode(color: Theme.shadow.faded(0.7), size: coveredSize)
        let card = RoundedBox(size: size, radius: 28, color: Theme.card)
        card.zPosition = 1
        addChild(shade)
        addChild(card)
        var top = size.height / 2 - contentHeight
        for button in buttons {
            add(button, top: top)
            top -= button.height + gap
        }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("Cards are created in code")
    }

    private func add(_ button: CardButton, top: CGFloat) {
        let frame = CGRect(x: 30 - size.width / 2, y: top - button.height, width: size.width - 60, height: button.height)
        places.append((button.action, frame))
        let isLink = button.style == .link
        if !isLink {
            let box = RoundedBox(size: frame.size, radius: 18, color: button.style == .gold ? Theme.light : Theme.track)
            box.position = CGPoint(x: 0, y: frame.midY)
            box.zPosition = 2
            addChild(box)
        }
        let label = TextLabel(
            size: isLink ? 14 : 17,
            weight: isLink ? .bold : .heavy,
            color: isLink ? Theme.inkSoft : Theme.ink,
            align: .center,
            maxWidth: frame.width - (button.hasPlayMark ? 56 : 24)
        )
        label.show(button.text)
        label.position = CGPoint(x: button.hasPlayMark ? 9 : 0, y: frame.midY)
        label.zPosition = 3
        addChild(label)
        guard button.hasPlayMark else { return }
        let mark = Textures.playMark(size: 15, color: Theme.ink)
        mark.position = CGPoint(x: -label.textWidth / 2 - 7, y: frame.midY)
        mark.zPosition = 3
        addChild(mark)
    }

    /// `point` is in this node's coordinates.
    func action(at point: CGPoint) -> CardAction? {
        places.first { $0.frame.contains(point) }?.action
    }

    func isInside(_ point: CGPoint) -> Bool {
        abs(point.x) <= size.width / 2 && abs(point.y) <= size.height / 2
    }

    /// `y` counts down from the top edge of the card.
    func fromTop(_ y: CGFloat) -> CGFloat { size.height / 2 - y }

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
    let report: AwayReport

    init(report: AwayReport, hasVideo: Bool, config: GameConfig, coveredSize: CGSize) {
        self.report = report
        var buttons = [CardButton(text: L10n.collect, action: .goOn, style: hasVideo ? .plain : .gold)]
        if hasVideo {
            let text = L10n.videoCollect(NumberText.wholeMultiplier(config.videoBoost))
            buttons.insert(CardButton(text: text, action: .watchVideo, hasPlayMark: true), at: 0)
        }
        super.init(contentHeight: 178, buttons: buttons, coveredSize: coveredSize)
        addText(L10n.awayTitle, size: 20, weight: .heavy, color: Theme.ink, y: fromTop(36))
        addText(L10n.duration(seconds: report.awaySeconds), size: 15, weight: .semibold, color: Theme.inkSoft, y: fromTop(62))
        addAmount("+" + NumberText.short(report.earned), y: fromTop(101))
        var notes: [String] = []
        if report.bursts > 0 { notes.append(L10n.bursts(report.bursts)) }
        if report.isCapped { notes.append(L10n.capped(L10n.duration(seconds: config.maxOfflineSeconds))) }
        for (index, note) in notes.enumerated() {
            addText(note, size: 14, weight: .semibold, color: Theme.inkSoft, y: fromTop(136 + CGFloat(index) * 20))
        }
    }
}

/// Shown after every lit island: what it brought and what comes next.
final class IslandCard: CardNode {
    /// `removeAdsPrice` adds the purchase, for the moments when an ad would follow.
    init(state: WorksState, hasVideo: Bool, removeAdsPrice: String?, config: GameConfig, coveredSize: CGSize) {
        var buttons = [CardButton(text: L10n.next, action: .goOn, style: hasVideo ? .plain : .gold)]
        if hasVideo {
            let duration = L10n.duration(seconds: config.videoBoostSeconds)
            let text = L10n.videoBoost(NumberText.wholeMultiplier(config.videoBoost), duration: duration)
            buttons.insert(CardButton(text: text, action: .watchVideo, hasPlayMark: true), at: 0)
        }
        if let removeAdsPrice {
            buttons.append(CardButton(text: L10n.removeAds(price: removeAdsPrice), action: .buyRemoveAds, style: .link))
        }
        super.init(contentHeight: 200, buttons: buttons, coveredSize: coveredSize)
        let glow = Textures.glow(Theme.light, name: "hub", radius: 80)
        // Adding light to an almost white card would only make a white spot.
        glow.blendMode = .alpha
        glow.position = CGPoint(x: 0, y: fromTop(74))
        glow.zPosition = 2
        addChild(glow)
        let index = min(max(0, state.litIslands - 1), Layout.islands.count - 1)
        let island = Textures.island(Layout.islands[index].kind, isLit: true)
        island.setScale(1.5)
        island.position = CGPoint(x: 0, y: fromTop(86))
        island.zPosition = 3
        addChild(island)
        addText(L10n.islandLit(gain: NumberText.gain(config.islandBoost)), size: 19, weight: .heavy, color: Theme.ink, y: fromTop(148))
        if state.litIslands < config.islandGoals.count {
            let next = L10n.goal(island: state.litIslands + 1, of: config.islandGoals.count)
            addText(next, size: 14, weight: .semibold, color: Theme.inkSoft, y: fromTop(174))
        }
    }
}

/// The first card says what the game is about, in four pictures.
final class IntroCard: CardNode {
    init(config: GameConfig, coveredSize: CGSize) {
        super.init(width: 334, contentHeight: 318, buttons: [CardButton(text: L10n.start, action: .goOn)], coveredSize: coveredSize)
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
        super.init(contentHeight: 188, buttons: [CardButton(text: L10n.travel, action: .travel)], coveredSize: coveredSize)
        addText(L10n.travelTitle, size: 20, weight: .heavy, color: Theme.ink, y: 87)
        addAmount(NumberText.wholeMultiplier(config.skyBoost), y: 36)
        addText(L10n.travelBoost, size: 15, weight: .bold, color: Theme.ink, y: -3)
        addText(L10n.travelReset, size: 14, weight: .semibold, color: Theme.inkSoft, y: -27)
    }
}
