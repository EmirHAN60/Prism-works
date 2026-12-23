import UIKit

/// The small islands around the works. `drawIsland` in Web/index.html makes the same ones.
extension Pen {
    private struct Paint {
        let wallLeft: UIColor
        let wallRight: UIColor
        let window: UIColor
        let roofLeft: UIColor
        let roofRight: UIColor
        let leaf: UIColor
        let leafDark: UIColor
        let trunk: UIColor
        let glassLeft: UIColor
        let glassRight: UIColor

        static let day = Paint(
            wallLeft: UIColor(hex: 0xFFF3DC), wallRight: UIColor(hex: 0xE6C9B0), window: UIColor(hex: 0xFFC93F),
            roofLeft: UIColor(hex: 0xFF8A66), roofRight: UIColor(hex: 0xD95A55),
            leaf: UIColor(hex: 0x3FAE74), leafDark: UIColor(hex: 0x2A8A5E), trunk: UIColor(hex: 0x8A5A48),
            glassLeft: UIColor(hex: 0xBFF0FF), glassRight: UIColor(hex: 0x4AA7D6)
        )
        static let night = Paint(
            wallLeft: UIColor(hex: 0x40305F), wallRight: UIColor(hex: 0x352751), window: UIColor(hex: 0x251A3B),
            roofLeft: UIColor(hex: 0x4B3A6E), roofRight: UIColor(hex: 0x3A2B59),
            leaf: UIColor(hex: 0x3B2C5A), leafDark: UIColor(hex: 0x30234B), trunk: UIColor(hex: 0x2A1D42),
            glassLeft: UIColor(hex: 0x4B3A6E), glassRight: UIColor(hex: 0x352751)
        )
    }

    /// Asleep in the dark, or awake with warm windows.
    func island(_ kind: IslandKind, isLit: Bool) {
        let paint = isLit ? Paint.day : Paint.night
        slab(halfWidth: 24, depth: 9, look: isLit ? Theme.meadow : Theme.night)
        switch kind {
        case .house: house(paint)
        case .trees: trees(paint)
        case .lighthouse: lighthouse(paint)
        case .dome: dome(paint)
        }
    }

    func islandShadow() {
        context.saveGState()
        context.scaleBy(x: 1, y: 0.48)
        glowingEllipse(
            .zero, 31, 31, lightAt: .zero, radius: 31,
            [(0, Theme.shadow.faded(0.42)), (0.5, Theme.shadow.faded(0.23)), (1, Theme.shadow.faded(0))]
        )
        context.restoreGState()
    }

    private func house(_ paint: Paint) {
        fill([pt(-12, -2), pt(0, 4), pt(0, -10), pt(-12, -16)], paint.wallLeft)
        fill([pt(12, -2), pt(0, 4), pt(0, -10), pt(12, -16)], paint.wallRight)
        fill([pt(-14, -15), pt(0, -8), pt(2, -21), pt(-10, -27)], paint.roofLeft, rounding: 1)
        fill([pt(0, -8), pt(13, -15), pt(2, -21)], paint.roofRight, rounding: 1)
        fill([pt(-8.5, -5), pt(-4, -2.8), pt(-4, -8.8), pt(-8.5, -11)], paint.window)
        fill([pt(4, -2.6), pt(8, -4.6), pt(8, -10), pt(4, -8)], paint.window)
    }

    private func trees(_ paint: Paint) {
        tree(at: pt(-8, -1), size: 0.85, paint)
        tree(at: pt(8, -2), size: 0.75, paint)
        tree(at: pt(1, 5), size: 1.05, paint)
    }

    private func tree(at foot: CGPoint, size: CGFloat, _ paint: Paint) {
        line([foot, foot.shifted(y: -6 * size)], paint.trunk, width: 2.5)
        let tiers: [(low: CGFloat, reach: CGFloat)] = [(-5, 8), (-12, 6.5), (-18, 5)]
        for tier in tiers {
            let middle = foot.shifted(y: (tier.low + 2.5) * size)
            let top = foot.shifted(y: (tier.low - 11) * size)
            fill([foot.shifted(x: -tier.reach * size, y: tier.low * size), middle, top], paint.leaf)
            fill([foot.shifted(x: tier.reach * size, y: tier.low * size), middle, top], paint.leafDark)
        }
    }

    private func lighthouse(_ paint: Paint) {
        fill([pt(-7, 0), pt(0, 3), pt(0, -27), pt(-4.5, -27)], paint.wallLeft, rounding: 1)
        fill([pt(7, 0), pt(0, 3), pt(0, -27), pt(4.5, -27)], paint.wallRight, rounding: 1)
        fill([pt(-6.2, -8), pt(0, -5.5), pt(0, -12), pt(-5.6, -14)], paint.roofLeft)
        fill([pt(6.2, -8), pt(0, -5.5), pt(0, -12), pt(5.6, -14)], paint.roofRight)
        ellipse(pt(0, -28), 6.5, 2.6, paint.roofRight)
        fill([pt(-4, -36), pt(4, -36), pt(4, -28), pt(-4, -28)], paint.window)
        fill([pt(-6, -36), pt(0, -34), pt(6, -36), pt(0, -42)], paint.roofLeft, rounding: 1)
    }

    private func dome(_ paint: Paint) {
        fill([pt(-13, -3), pt(0, 4), pt(0, -5), pt(-13, -11)], paint.wallLeft, rounding: 1)
        fill([pt(13, -3), pt(0, 4), pt(0, -5), pt(13, -11)], paint.wallRight, rounding: 1)
        var glass: [CGPoint] = []
        for step in 0..<48 {
            let angle = CGFloat(step) / 48 * 2 * .pi
            let height: CGFloat = sin(angle) < 0 ? 14 : 6
            glass.append(pt(13 * cos(angle), -10 + height * sin(angle)))
        }
        fill(glass, from: pt(-13, 0), to: pt(13, 0), [(0, paint.glassLeft), (1, paint.glassRight)])
        fill([pt(-1, -7), pt(5, -8.5), pt(4, -19), pt(0, -23)], paint.window)
        fill([pt(-9, -2.6), pt(-5, -0.5), pt(-5, -5), pt(-9, -7.2)], paint.window)
    }
}
