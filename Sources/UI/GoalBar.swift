import SpriteKit

/// The purpose of the game in one line: the next island and how much light it still needs.
/// When it is full it turns gold, and a tap lights the island. Its position is its middle.
final class GoalBar: SKNode {
    static let size = CGSize(width: 362, height: 34)

    private enum Look {
        case filling
        case ready
        case allLit
    }

    private let background = RoundedBox(size: GoalBar.size, radius: 17, color: Theme.shadow.faded(0.6))
    private let fillClip = SKCropNode()
    private let fill = SKSpriteNode(color: Theme.goalFill, size: GoalBar.size)
    private let outline = RoundedBox(size: GoalBar.size, radius: 17, color: .clear)
    private let glow = Textures.glow(Theme.light, name: "hub", radius: 190)
    private let title = TextLabel(size: 15, weight: .bold, color: .white, maxWidth: 190)
    private let amount = TextLabel(size: 14, weight: .bold, color: .white, align: .right, maxWidth: 125)
    private let call = TextLabel(size: 16, weight: .heavy, color: Theme.ink, align: .center, maxWidth: 300)
    private var time = 0.0

    override init() {
        super.init()
        let left = -GoalBar.size.width / 2
        fillClip.maskNode = RoundedBox(size: GoalBar.size, radius: 17, color: .white)
        fill.anchorPoint = CGPoint(x: 0, y: 0.5)
        fill.position = CGPoint(x: left, y: 0)
        fillClip.addChild(fill)
        outline.strokeColor = .white
        outline.lineWidth = 2.5
        glow.yScale = glow.xScale * 0.25
        let icon = Textures.island(.lighthouse, isLit: true)
        icon.setScale(0.52)
        icon.position = CGPoint(x: left + 20, y: -7)
        title.position = CGPoint(x: left + 38, y: 0)
        amount.position = CGPoint(x: -left - 14, y: 0)
        call.position = CGPoint(x: 10, y: 0)

        glow.zPosition = -1
        fillClip.zPosition = 0.1
        outline.zPosition = 0.2
        for node in [icon, title, amount, call] { node.zPosition = 0.3 }
        for node in [glow, background, fillClip, outline, icon, title, amount, call] { addChild(node) }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("The goal bar is created in code")
    }

    /// `point` is in this node's coordinates.
    func isHit(at point: CGPoint) -> Bool {
        abs(point.x) <= GoalBar.size.width / 2 && abs(point.y) <= GoalBar.size.height / 2 + 4
    }

    func update(simulation: WorksSimulation, seconds: Double) {
        time += seconds
        let state = simulation.state
        guard let goal = simulation.goal else {
            show(.allLit)
            call.show(L10n.flyReady)
            return
        }
        guard !simulation.canLightIsland else {
            show(.ready)
            call.show(L10n.lightIsland)
            return
        }
        show(.filling)
        fill.xScale = max(0.001, CGFloat(min(1, state.skyEarned / goal)))
        title.show(L10n.goal(island: state.litIslands + 1, of: simulation.config.islandGoals.count))
        amount.show(NumberText.short(state.skyEarned) + " / " + NumberText.short(goal))
    }

    private func show(_ look: Look) {
        let isGold = look != .filling
        background.fillColor = isGold ? Theme.light : Theme.shadow.faded(0.6)
        for node in [fillClip, title, amount] { node.isHidden = isGold }
        for node in [outline, glow, call] { node.isHidden = !isGold }
        let beat = 0.5 + 0.5 * CGFloat(sin(time * 6))
        outline.alpha = 0.4 + 0.6 * beat
        glow.alpha = 0.25 + 0.25 * beat
    }
}
