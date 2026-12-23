import SpriteKit

/// A golden ×2 over a chamber whose rest is over. While a surge lasts, a ring counts it down.
final class SurgeBadge: SKNode {
    private let countdown = SKShapeNode()

    init(boost: Double) {
        super.init()
        let glow = Textures.glow(Theme.light, name: "hub", radius: 30)
        glow.alpha = 0.6
        let disc = Textures.dot(radius: 15, color: Theme.light)
        disc.zPosition = 0.1
        let label = TextLabel(size: 15, weight: .heavy, color: Theme.ink, align: .center, maxWidth: 26)
        label.show(NumberText.wholeMultiplier(boost))
        label.zPosition = 0.2
        countdown.strokeColor = .white
        countdown.fillColor = .clear
        countdown.lineWidth = 3
        countdown.lineCap = .round
        countdown.zPosition = 0.2
        for node in [glow, disc, label, countdown] { addChild(node) }
        isHidden = true
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("Badges are created in code")
    }

    /// `remaining` runs from 1 to 0 during a surge and is nil while the route only waits for the beam.
    func show(remaining: Double?) {
        guard let remaining else {
            countdown.isHidden = true
            return
        }
        countdown.isHidden = false
        let path = CGMutablePath()
        let top = CGFloat.pi / 2
        path.addArc(center: .zero, radius: 17.5, startAngle: top, endAngle: top - 2 * .pi * CGFloat(remaining), clockwise: true)
        countdown.path = path
    }
}
