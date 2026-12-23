import SpriteKit

/// Light, income and the route the beam is on. Its position is the top left corner of the stage.
final class HUDNode: SKNode {
    private let amount = TextLabel(size: 32, weight: .heavy, color: .white, maxWidth: 170)
    private let income = TextLabel(size: 15, weight: .semibold, color: Theme.light, maxWidth: 170)
    private let routeBox = RoundedBox(size: CGSize(width: 100, height: 32), radius: 16, color: .white)
    private let routeDot = Textures.dot(radius: 6, color: .white)
    private let routeName = TextLabel(size: 17, weight: .heavy, color: .white, maxWidth: 130)
    private let routeTrait = TextLabel(size: 13, weight: .semibold, color: Theme.mist, align: .right, maxWidth: 170)
    private var shownRoute: Route?

    override init() {
        super.init()
        let gem = Textures.gem(size: 1.25)
        gem.position = CGPoint(x: 30, y: -34)
        amount.position = CGPoint(x: 48, y: -34)
        income.position = CGPoint(x: 48, y: -60)
        routeTrait.position = CGPoint(x: Layout.stageWidth - 18, y: -62)
        routeDot.zPosition = 1
        routeName.zPosition = 1
        for node in [gem, amount, income, routeBox, routeDot, routeName, routeTrait] { addChild(node) }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("The HUD is created in code")
    }

    func show(light: Double, incomePerSec: Double, route: Route) {
        amount.show(NumberText.short(light))
        income.show("+" + L10n.perSecond(NumberText.short(incomePerSec)))
        guard shownRoute != route else { return }
        shownRoute = route
        let colors = Theme.colors(route)
        routeName.show(L10n.name(route), color: colors.text)
        routeTrait.show(L10n.trait(route))
        let width = routeName.textWidth + 40
        let left = Layout.stageWidth - 16 - width
        routeBox.resize(to: CGSize(width: width, height: 32), radius: 16)
        routeBox.fillColor = colors.main
        routeBox.position = CGPoint(x: left + width / 2, y: -34)
        routeDot.position = CGPoint(x: left + 17, y: -34)
        routeName.position = CGPoint(x: left + 29, y: -34)
    }
}
