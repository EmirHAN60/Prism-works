import SpriteKit

/// The two small buttons above the panel: the video offer on the left and the menu on the right.
/// While a video boost lasts, the left one shows the time left. Its position is the left end of the row's middle.
final class CornerButtons: SKNode {
    private static let height: CGFloat = 32
    private static let gearX = Layout.stageWidth - 29

    private let offer = SKNode()
    private let timer = SKNode()
    private let timeLeft = TextLabel(size: 15, weight: .heavy, color: Theme.ink, align: .center, maxWidth: 84)
    private let offerWidth: CGFloat
    private let boost: String

    init(config: GameConfig) {
        boost = NumberText.wholeMultiplier(config.videoBoost)
        let words = TextLabel(size: 15, weight: .heavy, color: Theme.light, maxWidth: 110)
        words.show(boost + "  " + L10n.duration(seconds: config.videoBoostSeconds))
        offerWidth = words.textWidth + 44
        super.init()

        let box = RoundedBox(size: CGSize(width: offerWidth, height: Self.height), radius: 16, color: Theme.shadow.faded(0.7))
        box.strokeColor = Theme.light
        box.lineWidth = 1.5
        box.position.x = 12 + offerWidth / 2
        let mark = Textures.playMark(size: 12, color: Theme.light)
        mark.position.x = 29
        words.position.x = 40
        let timerBox = RoundedBox(size: CGSize(width: 96, height: Self.height), radius: 16, color: Theme.light)
        timerBox.position.x = 60
        timeLeft.position.x = 60
        for node in [mark, words, timeLeft] as [SKNode] { node.zPosition = 1 }
        for node in [box, mark, words] as [SKNode] { offer.addChild(node) }
        for node in [timerBox, timeLeft] as [SKNode] { timer.addChild(node) }
        let gear = Textures.gear()
        gear.position.x = Self.gearX
        for node in [offer, timer, gear] as [SKNode] { addChild(node) }
        show(secondsLeft: 0, isOffered: false)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("The buttons are created in code")
    }

    func show(secondsLeft: Double, isOffered: Bool) {
        timer.isHidden = secondsLeft <= 0
        offer.isHidden = !timer.isHidden || !isOffered
        guard !timer.isHidden else { return }
        let seconds = Int(secondsLeft.rounded(.up))
        timeLeft.show(boost + "  " + String(format: "%d:%02d", seconds / 60, seconds % 60))
    }

    /// Both take points in this node's coordinates.
    func isOffer(at point: CGPoint) -> Bool {
        !offer.isHidden && point.x >= 4 && point.x <= 20 + offerWidth && abs(point.y) <= 20
    }

    func isGear(at point: CGPoint) -> Bool {
        abs(point.x - Self.gearX) <= 24 && abs(point.y) <= 22
    }
}
