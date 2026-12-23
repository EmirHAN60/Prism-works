import SpriteKit

/// Points at the first upgrade until the player buys something. Its position is the tip of the arrow.
final class BuyHint: SKNode {
    override init() {
        super.init()
        let bubble = SKNode()
        let label = TextLabel(size: 14, weight: .bold, color: Theme.ink, maxWidth: 230)
        label.show(L10n.buyHint)
        let width = label.textWidth + 24
        let left: CGFloat = -57
        let box = RoundedBox(size: CGSize(width: width, height: 32), radius: 16, color: .white)
        box.position = CGPoint(x: left + width / 2, y: 26)
        label.position = CGPoint(x: left + 12, y: 26)
        label.zPosition = 1
        let path = CGMutablePath()
        path.addLines(between: [CGPoint(x: -9, y: 12), CGPoint(x: 9, y: 12), CGPoint(x: 0, y: 2)])
        path.closeSubpath()
        let arrow = SKShapeNode(path: path)
        arrow.fillColor = .white
        arrow.strokeColor = .clear
        for node in [box, label, arrow] { bubble.addChild(node) }
        addChild(bubble)
        let up = SKAction.moveBy(x: 0, y: 5, duration: 0.5)
        up.timingMode = .easeInEaseOut
        bubble.run(.repeatForever(.sequence([up, up.reversed()])))
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("Hints are created in code")
    }
}
