import SpriteKit

/// A short message under the HUD that disappears by itself.
final class ToastNode: SKNode {
    func show(_ message: String, color: SKColor) {
        removeAllChildren()
        removeAllActions()
        let label = TextLabel(size: 15, weight: .bold, color: Theme.ink, align: .center, maxWidth: 300)
        label.show(message)
        let width = label.textWidth
        let box = RoundedBox(size: CGSize(width: width + 36, height: 34), radius: 17, color: .white)
        let dot = Textures.dot(radius: 4.5, color: color)
        dot.position = CGPoint(x: -width / 2 - 5, y: 0)
        label.position = CGPoint(x: 5, y: 0)
        dot.zPosition = 1
        label.zPosition = 1
        for node in [box, dot, label] { addChild(node) }
        alpha = 0
        run(.sequence([.fadeIn(withDuration: 0.16), .wait(forDuration: 2.2), .fadeOut(withDuration: 0.25)]))
    }
}
