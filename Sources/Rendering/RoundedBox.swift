import SpriteKit

/// A rounded rectangle whose position is its middle.
final class RoundedBox: SKShapeNode {
    convenience init(size: CGSize, radius: CGFloat, color: SKColor) {
        self.init()
        resize(to: size, radius: radius)
        fillColor = color
        strokeColor = .clear
        lineWidth = 0
    }

    func resize(to size: CGSize, radius: CGFloat) {
        let box = CGRect(x: -size.width / 2, y: -size.height / 2, width: size.width, height: size.height)
        path = CGPath(roundedRect: box, cornerWidth: radius, cornerHeight: radius, transform: nil)
    }
}
