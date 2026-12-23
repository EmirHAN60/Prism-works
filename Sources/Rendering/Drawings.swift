import UIKit

/// The shapes of the works. The drawing functions in Web/index.html make the same ones.
extension Pen {
    /// A stone block seen from above. `a` is half its width.
    func slab(halfWidth a: CGFloat, depth: CGFloat) {
        let b = a / 2
        let low = b + depth
        fill(
            [pt(-a, 0), pt(0, b), pt(0, low), pt(-a, depth)],
            from: pt(-a, 0), to: pt(0, low), [(0, Theme.stoneLeftEdge), (1, Theme.stoneLeft)], rounding: 6
        )
        fill(
            [pt(a, 0), pt(0, b), pt(0, low), pt(a, depth)],
            from: pt(a, 0), to: pt(0, low), [(0, Theme.stoneRightEdge), (1, Theme.stoneRight)], rounding: 6
        )
        fill(
            [pt(-a, 0), pt(0, -b), pt(a, 0), pt(0, b)],
            from: pt(0, -b), to: pt(0, b), [(0, Theme.stoneTopFar), (1, Theme.stoneTop)], rounding: 6
        )
        line([pt(-a, 0.5), pt(0, b + 0.5), pt(a, 0.5)], UIColor.white.faded(0.75), width: 1.5)
    }

    func chamber(_ route: Route) {
        let color = Theme.colors(route).main
        let k: CGFloat = 38
        let wallHeight: CGFloat = 40
        let floor = [pt(-k, 0), pt(0, -k / 2), pt(k, 0), pt(0, k / 2)]
        slab(halfWidth: 52, depth: 16)
        fill(floor, Theme.plate, rounding: 4)
        glow(floor, center: .zero, radius: k, [(0, color.faded(0.55)), (1, color.faded(0.08))])
        glassWall(side: -1, reach: k, height: wallHeight, shine: 0.3, color: color)
        glassWall(side: 1, reach: k, height: wallHeight, shine: 0.2, color: color)
        line([pt(0, -k / 2), pt(0, -k / 2 - wallHeight)], UIColor.white.faded(0.45), width: 1.2)
    }

    private func glassWall(side: CGFloat, reach k: CGFloat, height: CGFloat, shine: CGFloat, color: UIColor) {
        let bottomOuter = pt(side * k, 0)
        let bottomInner = pt(0, -k / 2)
        let topInner = pt(0, -k / 2 - height)
        let topOuter = pt(side * k, -height)
        fill(
            [bottomOuter, bottomInner, topInner, topOuter],
            from: pt(0, -height), to: .zero, [(0, UIColor.white.faded(shine)), (1, color.faded(0.22))]
        )
        line([topOuter, topInner], UIColor.white.faded(0.8), width: 1.5)
        line([bottomOuter, topOuter], UIColor.white.faded(0.45), width: 1.2)
    }

    func crystal(_ route: Route) {
        let colors = Theme.colors(route)
        fill([pt(-7, -5), pt(0, 0), pt(0, -30), pt(-7, -25)], from: pt(0, -30), to: .zero, [(0, colors.bright), (1, colors.main)])
        fill([pt(7, -5), pt(0, 0), pt(0, -30), pt(7, -25)], from: pt(0, -30), to: .zero, [(0, colors.main), (1, colors.deep)])
        fill([pt(-7, -25), pt(-1, -38), pt(0, -30)], .white)
        fill([pt(7, -25), pt(-1, -38), pt(0, -30)], colors.bright)
        line([pt(-4, -21), pt(-4, -11)], UIColor.white.faded(0.7), width: 1.4)
    }

    func prism(_ route: Route) {
        let colors = Theme.colors(route)
        let top = pt(0, -42)
        let left = pt(-31, 12)
        let right = pt(31, 12)
        let front = pt(0, 28)
        fill([top, left, right], colors.bright.faded(0.5))
        fill(
            [top, left, front], from: left, to: pt(0, -20),
            [(0, colors.main.faded(0.9)), (0.55, UIColor.white.faded(0.92)), (1, colors.bright.faded(0.95))]
        )
        fill(
            [top, right, front], from: pt(0, -30), to: right,
            [(0, colors.bright.faded(0.95)), (0.5, colors.main.faded(0.92)), (1, colors.deep.faded(0.92))]
        )
        fill([pt(-4, -26), pt(-20, 9), pt(-12, 12), pt(-2, -14)], UIColor.white.faded(0.75))
        line([left, front, right], UIColor.white.faded(0.85), width: 1.6)
        line([front, top], .white, width: 1.8)
        line([left, top, right], UIColor.white.faded(0.95), width: 1.6)
    }

    func emitter() {
        slab(halfWidth: 40, depth: 12)
        moved(x: 0, y: -8) { $0.slab(halfWidth: 24, depth: 14) }
        // The lamp: a dark ring that holds a bright lens.
        ellipse(pt(0, -20), 19, 19, Theme.plate)
        ellipse(pt(-1.5, -21.5), 17, 17, Theme.ring)
        glowingEllipse(
            pt(0, -20), 13.5, 13.5, lightAt: pt(-3, -24), radius: 17,
            [(0, .white), (0.55, UIColor(hex: 0xFFF6D8)), (1, Theme.light)]
        )
    }

    func pedestal() {
        slab(halfWidth: 44, depth: 14)
        ellipse(.zero, 22, 11, Theme.plate)
        ellipse(pt(0, 1), 17, 8, Theme.ring)
    }

    /// The hub, with a round basin that glows with collected light.
    func hub() {
        slab(halfWidth: 62, depth: 18)
        var wall = [pt(34, -10)]
        for step in 0..<25 {
            let angle = CGFloat(step) / 24 * .pi
            wall.append(pt(34 * cos(angle), 4 + 17 * sin(angle)))
        }
        wall.append(pt(-34, -10))
        fill(wall, from: pt(-34, 0), to: pt(34, 0), [(0, UIColor(hex: 0xC9BBE4)), (1, UIColor(hex: 0x7C69A6))])
        ellipse(pt(0, -10), 34, 17, UIColor(hex: 0xF4EEFC))
        ellipse(pt(0, -9), 28, 13.5, Theme.plate)
        glowingEllipse(
            pt(0, -7.5), 25, 11.5, lightAt: pt(0, -9), radius: 25,
            [(0, UIColor(hex: 0xFFFBE8)), (0.5, Theme.light), (1, UIColor(hex: 0xD98A3A))]
        )
    }

    /// The currency.
    func gem() {
        fill([pt(-9, -2), pt(-5, -9), pt(5, -9), pt(9, -2), pt(0, 10)], Theme.light, rounding: 1)
        fill([pt(-9, -2), pt(-5, -9), pt(0, -2)], UIColor(hex: 0xFFF0B8))
        fill([pt(5, -9), pt(9, -2), pt(0, -2)], UIColor(hex: 0xFFBF3D))
        fill([pt(-5, -9), pt(5, -9), pt(0, -2)], .white)
        fill([pt(0, -2), pt(9, -2), pt(0, 10)], UIColor(hex: 0xEB9A2E))
    }

    func lock() {
        context.setStrokeColor(Theme.mist.cgColor)
        context.setLineWidth(2.4)
        context.setLineCap(.butt)
        context.addArc(center: pt(0, -3), radius: 5, startAngle: .pi, endAngle: .pi * 2, clockwise: false)
        context.strokePath()
        context.setFillColor(Theme.mist.cgColor)
        context.addPath(CGPath(roundedRect: CGRect(x: -7.5, y: -3, width: 15, height: 12), cornerWidth: 3, cornerHeight: 3, transform: nil))
        context.fillPath()
    }

    func icon(_ upgrade: Upgrade) {
        switch upgrade {
        case .speed:
            for x: CGFloat in [-7, 0, 7] {
                line([pt(x - 3, -6), pt(x + 3, 0), pt(x - 3, 6)], Theme.ink, width: 3)
            }
        case .value:
            fill([pt(-9, -2), pt(-5, -8), pt(5, -8), pt(9, -2), pt(0, 9)], Theme.ink, rounding: 2)
            line([pt(-8, -2), pt(8, -2)], Theme.card, width: 1.5)
        case .capacity:
            fill([pt(-9, -4), pt(0, -9), pt(9, -4), pt(9, 5), pt(0, 10), pt(-9, 5)], Theme.ink, rounding: 2)
            line([pt(-9, -4), pt(0, 1), pt(9, -4)], Theme.card, width: 1.5)
            line([pt(0, 1), pt(0, 10)], Theme.card, width: 1.5)
        }
    }

    // MARK: Backdrop

    /// Everything that never moves: far blocks, soft shadows, struts, lamp, pedestal and rails.
    func backdrop() {
        let farBlocks: [(CGPoint, CGFloat, CGFloat)] = [
            (pt(-165, -150), 0.5, 0.22), (pt(160, -190), 0.36, 0.18), (pt(172, 120), 0.42, 0.16), (pt(-172, 150), 0.3, 0.14)
        ]
        for (place, scale, alpha) in farBlocks {
            moved(to: place, scale: scale, alpha: alpha) { $0.slab(halfWidth: 52, depth: 16) }
        }
        shadow(under: Layout.emitter, size: 62)
        shadow(under: Layout.prism, size: 66)
        for route in Route.allCases { shadow(under: Layout.chamber(route), size: 82) }
        shadow(under: Layout.hub, size: 96)

        strut(from: Layout.emitter, to: Layout.prism)
        for route in Route.allCases { strut(from: Layout.prism, to: Layout.chamber(route)) }
        moved(x: Layout.emitter.x, y: Layout.emitter.y) { $0.emitter() }
        moved(x: Layout.prism.x, y: Layout.prism.y + 18) { $0.pedestal() }
        for route in Route.allCases { rail(route) }
    }

    private func shadow(under place: CGPoint, size: CGFloat) {
        context.saveGState()
        context.translateBy(x: place.x, y: place.y + 44)
        context.scaleBy(x: 1, y: 0.5)
        glowingEllipse(
            .zero, size, size, lightAt: .zero, radius: size,
            [(0, Theme.shadow.faded(0.54)), (0.5, Theme.shadow.faded(0.3)), (1, Theme.shadow.faded(0))]
        )
        context.restoreGState()
    }

    private func strut(from start: CGPoint, to end: CGPoint) {
        line([start.shifted(y: 8), end.shifted(y: 8)], UIColor(hex: 0x6A5793), width: 9)
        line([start.shifted(y: 4), end.shifted(y: 4)], UIColor(hex: 0xB8A9D8), width: 7)
    }

    private func rail(_ route: Route) {
        let points = Self.railPoints(route)
        line(points.map { $0.shifted(y: 5) }, Theme.shadow.faded(0.25), width: 13)
        line(points, UIColor(hex: 0x8B79B3), width: 13)
        line(points, UIColor(hex: 0x5B4684), width: 9)
        line(points.map { $0.shifted(x: -4, y: -1) }, UIColor.white.faded(0.4), width: 1.2)
    }

    static func railPoints(_ route: Route) -> [CGPoint] {
        (0..<21).map { Layout.railPoint(route, at: CGFloat($0) / 20) }
    }
}
