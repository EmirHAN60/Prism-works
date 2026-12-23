import CoreGraphics

/// Drawing order, back to front.
enum Layer {
    static let sky: CGFloat = 0
    static let world: CGFloat = 1
    static let hud: CGFloat = 200
    static let panel: CGFloat = 220
    static let hints: CGFloat = 230
    static let toast: CGFloat = 260
    static let report: CGFloat = 300

    // Inside the world.
    static let haze: CGFloat = 0
    static let islands: CGFloat = 0.6
    static let backdrop: CGFloat = 1.5
    static let rails: CGFloat = 2
    static let chamber: CGFloat = 4
    static let hub: CGFloat = 10
    static let beams: CGFloat = 20
    static let crystals: CGFloat = 30
    static let prism: CGFloat = 40
    static let packets: CGFloat = 50
    static let labels: CGFloat = 60
    static let effects: CGFloat = 70
}
