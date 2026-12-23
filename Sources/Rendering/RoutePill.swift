import SpriteKit

/// The name under a chamber. Its background fills up like the chamber does.
final class RoutePill: SKNode {
    private static let openSize = CGSize(width: 88, height: 24)
    private static let lockedSize = CGSize(width: 104, height: 24)

    private let title: String
    private let colors: Theme.RouteColors
    private let background = RoundedBox(size: RoutePill.lockedSize, radius: 12, color: Theme.plate.faded(0.9))
    private let outline = RoundedBox(size: RoutePill.openSize, radius: 12, color: .clear)
    private let fillClip = SKCropNode()
    private let fill = SKSpriteNode(color: .white, size: RoutePill.openSize)
    private let nameLabel = TextLabel(size: 14, weight: .bold, color: .white, align: .center, maxWidth: 74)
    private let lockedName = TextLabel(size: 12, weight: .semibold, color: Theme.mist, maxWidth: 48)
    private let price = TextLabel(size: 12, weight: .bold, color: Theme.light, align: .right, maxWidth: 40)
    private let incomeBox = RoundedBox(size: CGSize(width: 66, height: 18), radius: 9, color: Theme.shadow.faded(0.65))
    private let income = TextLabel(size: 12.5, weight: .bold, color: Theme.mist, align: .center, maxWidth: 58)
    private let gem = Textures.gem(size: 0.55)
    private var wasOpen: Bool?

    init(route: Route, unlockAt: Double) {
        title = L10n.name(route)
        colors = Theme.colors(route)
        super.init()
        let mask = RoundedBox(size: RoutePill.openSize, radius: 12, color: .white)
        fillClip.maskNode = mask
        fill.anchorPoint = CGPoint(x: 0, y: 0.5)
        fill.position = CGPoint(x: -RoutePill.openSize.width / 2, y: 0)
        fillClip.addChild(fill)
        outline.strokeColor = .white
        outline.lineWidth = 2

        nameLabel.show(title)
        lockedName.show(title)
        price.show(NumberText.short(unlockAt))
        let edge = RoutePill.lockedSize.width / 2 - 9
        lockedName.position = CGPoint(x: -edge, y: 0)
        price.position = CGPoint(x: edge, y: 0)
        gem.position = CGPoint(x: edge - price.textWidth - 8, y: 0)

        incomeBox.position = CGPoint(x: 0, y: -24)
        income.position = CGPoint(x: 0, y: -24)
        income.zPosition = 0.3
        addChild(incomeBox)
        addChild(income)

        fillClip.zPosition = 0.1
        outline.zPosition = 0.2
        for node in [nameLabel, lockedName, price, gem] { node.zPosition = 0.3 }
        for node in [background, fillClip, outline, nameLabel, lockedName, price, gem] { addChild(node) }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("Pills are created in code")
    }

    /// `litIncome` is what the route earns with the beam on it. The best route shows it in gold.
    func show(isOpen: Bool, isActive: Bool, progress: Double, litIncome: Double, isBest: Bool) {
        incomeBox.isHidden = !isOpen
        income.isHidden = !isOpen
        income.show(L10n.perSecond(NumberText.short(litIncome)), color: isBest ? Theme.light : Theme.mist)
        if wasOpen != isOpen {
            wasOpen = isOpen
            background.resize(to: isOpen ? RoutePill.openSize : RoutePill.lockedSize, radius: 12)
            for node in [lockedName, price, gem] { node.isHidden = isOpen }
            for node in [fillClip, nameLabel] { node.isHidden = !isOpen }
        }
        outline.isHidden = !isActive
        background.fillColor = isActive ? colors.main : Theme.plate.faded(0.9)
        fill.color = isActive ? colors.bright : colors.main
        fill.alpha = isActive ? 0.75 : 0.5
        fill.xScale = max(0.001, CGFloat(progress))
        nameLabel.show(title, color: isActive ? colors.text : .white)
    }
}
