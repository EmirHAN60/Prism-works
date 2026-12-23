import UIKit

/// Colors, fonts and positions. `THEME`, `PLACE` and `RAILS` in Web/index.html hold the same ones.
enum Theme {
    struct RouteColors {
        let main: UIColor
        let bright: UIColor
        let deep: UIColor
        let text: UIColor
    }

    static let skyTop = UIColor(hex: 0x2A1B46)
    static let skyMiddle = UIColor(hex: 0x4C2F63)
    static let skyBottom = UIColor(hex: 0x7A4468)
    static let haze = UIColor(hex: 0xB77BD6)
    static let shadow = UIColor(hex: 0x1C0F33)

    static let stoneTop = UIColor(hex: 0xE9E1F5)
    static let stoneTopFar = UIColor(hex: 0xCFC3E6)
    static let stoneLeftEdge = UIColor(hex: 0xB9A8DA)
    static let stoneLeft = UIColor(hex: 0xA896CC)
    static let stoneRightEdge = UIColor(hex: 0x9280BB)
    static let stoneRight = UIColor(hex: 0x8371AD)
    static let plate = UIColor(hex: 0x3A2A58)
    static let ring = UIColor(hex: 0x6B5490)

    static let ink = UIColor(hex: 0x2D1F47)
    static let inkSoft = UIColor(hex: 0x75678F)
    static let mist = UIColor(hex: 0xD9CDEE)
    static let light = UIColor(hex: 0xFFD45C)
    static let sunbeam = UIColor(hex: 0xFFF1C9)
    static let card = UIColor(hex: 0xF3EDFB)
    static let cardOff = UIColor(hex: 0xCFC4E2)
    static let barOff = UIColor(hex: 0xB9ACD0)
    static let track = UIColor(hex: 0xD6CBE9)

    private static let flow = RouteColors(
        main: UIColor(hex: 0x27B4F5), bright: UIColor(hex: 0xA9E8FF), deep: UIColor(hex: 0x1271C4), text: UIColor(hex: 0x08263F)
    )
    private static let growth = RouteColors(
        main: UIColor(hex: 0x5FD068), bright: UIColor(hex: 0xD3FFC4), deep: UIColor(hex: 0x24894F), text: UIColor(hex: 0x0B3118)
    )
    private static let pulse = RouteColors(
        main: UIColor(hex: 0xFF6A4A), bright: UIColor(hex: 0xFFD2A8), deep: UIColor(hex: 0xC22F55), text: UIColor(hex: 0x43101A)
    )

    static func colors(_ route: Route) -> RouteColors {
        switch route {
        case .flow: flow
        case .growth: growth
        case .pulse: pulse
        }
    }

    static func font(size: CGFloat, weight: UIFont.Weight) -> UIFont {
        let plain = UIFont.systemFont(ofSize: size, weight: weight)
        guard let rounded = plain.fontDescriptor.withDesign(.rounded) else { return plain }
        return UIFont(descriptor: rounded, size: size)
    }
}

/// The stage is always 390 points wide and is scaled to the screen.
enum Layout {
    static let stageWidth: CGFloat = 390
    static let hudHeight: CGFloat = 92
    static let panelHeight: CGFloat = 156
    /// Height the world needs, and how far it sits above the middle of its space.
    static let worldHeight: CGFloat = 516
    static let worldLift: CGFloat = 11
    static let largestWorldScale: CGFloat = 1.12

    // Positions in the world, measured from its middle with y pointing down.
    static let emitter = CGPoint(x: 0, y: -196)
    static let prism = CGPoint(x: 0, y: -84)
    static let hub = CGPoint(x: 0, y: 208)
    /// Middle of the floating prism, and how far from it a tap still counts.
    static let prismHeart = CGPoint(x: 0, y: -98)
    static let prismTouchRadius: CGFloat = 56

    static func chamber(_ route: Route) -> CGPoint {
        switch route {
        case .flow: CGPoint(x: -122, y: 8)
        case .growth: CGPoint(x: 122, y: 8)
        case .pulse: CGPoint(x: 0, y: 76)
        }
    }

    /// Start, bend and end of the glass rail to the hub.
    static func rail(_ route: Route) -> [CGPoint] {
        switch route {
        case .flow: [CGPoint(x: -122, y: 40), CGPoint(x: -122, y: 176), CGPoint(x: -30, y: 200)]
        case .growth: [CGPoint(x: 122, y: 40), CGPoint(x: 122, y: 176), CGPoint(x: 30, y: 200)]
        case .pulse: [CGPoint(x: 0, y: 108), CGPoint(x: 0, y: 150), CGPoint(x: 0, y: 190)]
        }
    }

    static func railPoint(_ route: Route, at part: CGFloat) -> CGPoint {
        let points = rail(route)
        let rest = 1 - part
        let first = rest * rest
        let second = 2 * rest * part
        let third = part * part
        return CGPoint(
            x: first * points[0].x + second * points[1].x + third * points[2].x,
            y: first * points[0].y + second * points[1].y + third * points[2].y
        )
    }
}

extension CGPoint {
    /// Turns a drawing position (y down) into a SpriteKit position (y up).
    var onStage: CGPoint { CGPoint(x: x, y: -y) }

    func shifted(x dx: CGFloat = 0, y dy: CGFloat = 0) -> CGPoint {
        CGPoint(x: x + dx, y: y + dy)
    }
}

extension UIColor {
    convenience init(hex: UInt32) {
        self.init(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: 1
        )
    }

    func faded(_ alpha: CGFloat) -> UIColor {
        withAlphaComponent(alpha)
    }
}
