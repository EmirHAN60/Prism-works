import SpriteKit
import UIKit

/// One line of text that shrinks to fit and is laid out again only when it changes.
final class TextLabel: SKNode {
    private let label = SKLabelNode()
    private let font: UIFont
    private let color: UIColor
    private let maxWidth: CGFloat
    private var shownText = ""
    private var shownColor: UIColor?

    init(
        size: CGFloat, weight: UIFont.Weight, color: UIColor,
        align: SKLabelHorizontalAlignmentMode = .left, maxWidth: CGFloat
    ) {
        font = Theme.font(size: size, weight: weight)
        self.color = color
        self.maxWidth = maxWidth
        super.init()
        label.horizontalAlignmentMode = align
        label.verticalAlignmentMode = .center
        addChild(label)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("Labels are created in code")
    }

    /// Width of the text as shown.
    var textWidth: CGFloat { shownText.isEmpty ? 0 : label.frame.width }

    func show(_ text: String, color newColor: UIColor? = nil) {
        let wanted = newColor ?? color
        guard text != shownText || wanted != shownColor else { return }
        shownText = text
        shownColor = wanted
        label.isHidden = text.isEmpty
        label.setScale(1)
        label.attributedText = NSAttributedString(string: text, attributes: [.font: font, .foregroundColor: wanted])
        let width = label.frame.width
        if width > maxWidth { label.setScale(maxWidth / width) }
    }
}
