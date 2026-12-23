import SpriteKit
import UIKit

/// Pictures are drawn once and reused, so the game draws very little per frame.
@MainActor
enum Textures {
    private struct Picture {
        let texture: SKTexture
        let box: CGRect
    }

    private static var ready: [String: Picture] = [:]

    // MARK: Pictures

    static func backdrop() -> SKSpriteNode {
        sprite("backdrop", box: CGRect(x: -215, y: -262, width: 430, height: 560), scale: 3) { $0.backdrop() }
    }

    static func sky(_ number: Int) -> SKTexture {
        let index = (number - 1) % Theme.skies.count
        let colors = Theme.skies[index]
        let box = CGRect(x: 0, y: 0, width: 4, height: 256)
        return picture("sky-\(index)", box: box, scale: 2) { pen in
            pen.fill(
                [pt(0, 0), pt(4, 0), pt(4, 256), pt(0, 256)], from: .zero, to: pt(0, 256),
                [(0, colors[0]), (0.55, colors[1]), (1, colors[2])]
            )
        }.texture
    }

    static func chamber(_ route: Route) -> SKSpriteNode {
        sprite("chamber-\(route.rawValue)", box: CGRect(x: -58, y: -64, width: 116, height: 112)) { $0.chamber(route) }
    }

    static func crystal(_ route: Route) -> SKSpriteNode {
        sprite("crystal-\(route.rawValue)", box: CGRect(x: -9, y: -40, width: 18, height: 42), scale: 6) { $0.crystal(route) }
    }

    static func prism(_ route: Route) -> SKSpriteNode {
        sprite("prism-\(route.rawValue)", box: CGRect(x: -34, y: -45, width: 68, height: 76)) { $0.prism(route) }
    }

    static func hub() -> SKSpriteNode {
        sprite("hub", box: CGRect(x: -68, y: -37, width: 136, height: 92)) { $0.hub() }
    }

    static func island(_ kind: IslandKind, isLit: Bool) -> SKSpriteNode {
        sprite("island-\(kind.rawValue)-\(isLit)", box: CGRect(x: -31, y: -48, width: 62, height: 78)) { $0.island(kind, isLit: isLit) }
    }

    static func islandShadow() -> SKSpriteNode {
        sprite("island-shadow", box: CGRect(x: -31, y: -15, width: 62, height: 30), scale: 2) { $0.islandShadow() }
    }

    static func gem(size: CGFloat) -> SKSpriteNode {
        let node = sprite("gem", box: CGRect(x: -11, y: -11, width: 22, height: 23), scale: 6) { $0.gem() }
        node.setScale(size)
        return node
    }

    static func lock() -> SKSpriteNode {
        sprite("lock", box: CGRect(x: -10, y: -11, width: 20, height: 22), scale: 6) { $0.lock() }
    }

    static func icon(_ upgrade: Upgrade) -> SKSpriteNode {
        sprite("icon-\(upgrade.rawValue)", box: CGRect(x: -13, y: -13, width: 26, height: 26)) { $0.icon(upgrade) }
    }

    /// A white dot to be tinted.
    static func dot(radius: CGFloat, color: UIColor) -> SKSpriteNode {
        let node = sprite("dot", box: CGRect(x: -8, y: -8, width: 16, height: 16)) { $0.ellipse(.zero, 7, 7, .white) }
        node.setScale(radius / 7)
        node.color = color
        node.colorBlendFactor = 1
        return node
    }

    /// The triangle that stands for a video.
    static func playMark(size: CGFloat, color: UIColor) -> SKSpriteNode {
        let node = sprite("play-mark", box: CGRect(x: -6, y: -6, width: 12, height: 12), scale: 6) { pen in
            pen.fill([pt(-4, -5), pt(5, 0), pt(-4, 5)], .white)
        }
        node.setScale(size / 10)
        node.color = color
        node.colorBlendFactor = 1
        return node
    }

    static func gear() -> SKSpriteNode {
        sprite("gear", box: CGRect(x: -18, y: -18, width: 36, height: 36)) { pen in
            pen.ellipse(.zero, 17, 17, Theme.shadow.faded(0.6))
            for tooth in 0..<8 {
                let angle = CGFloat(tooth) * .pi / 4
                let way = pt(cos(angle), sin(angle))
                pen.line([pt(way.x * 6, way.y * 6), pt(way.x * 9.5, way.y * 9.5)], Theme.mist, width: 3)
            }
            pen.ellipse(.zero, 7, 7, Theme.mist)
            pen.ellipse(.zero, 3.2, 3.2, Theme.shadow)
        }
    }

    /// A soft additive light.
    static func glow(_ color: UIColor, name: String, radius: CGFloat) -> SKSpriteNode {
        let node = sprite("glow-\(name)", box: CGRect(x: -50, y: -50, width: 100, height: 100), scale: 2) { pen in
            pen.glowingEllipse(
                .zero, 50, 50, lightAt: .zero, radius: 50,
                [(0, color.faded(0.9)), (0.35, color.faded(0.35)), (1, color.faded(0))]
            )
        }
        node.setScale(radius / 50)
        node.blendMode = .add
        return node
    }

    /// The cross-section of a beam, to be stretched to its length.
    static func beamCore(_ color: UIColor, name: String) -> SKTexture {
        picture("core-\(name)", box: CGRect(x: -6, y: 0, width: 12, height: 4), scale: 4) { pen in
            pen.fill(
                [pt(-6, 0), pt(6, 0), pt(6, 4), pt(-6, 4)], from: pt(-6, 0), to: pt(6, 0),
                [
                    (0, color.faded(0)), (0.2, color.faded(0.9)), (0.36, color), (0.42, .white),
                    (0.58, .white), (0.64, color), (0.8, color.faded(0.9)), (1, color.faded(0))
                ]
            )
        }.texture
    }

    static func beamHaze(_ color: UIColor, name: String) -> SKTexture {
        picture("haze-\(name)", box: CGRect(x: -16, y: 0, width: 32, height: 4), scale: 2) { pen in
            pen.fill(
                [pt(-16, 0), pt(16, 0), pt(16, 4), pt(-16, 4)], from: pt(-16, 0), to: pt(16, 0),
                [(0, color.faded(0)), (0.5, color.faded(0.42)), (1, color.faded(0))]
            )
        }.texture
    }

    // MARK: Drawing

    private static func sprite(_ name: String, box: CGRect, scale: CGFloat = 4, draw: (Pen) -> Void) -> SKSpriteNode {
        let made = picture(name, box: box, scale: scale, draw: draw)
        let node = SKSpriteNode(texture: made.texture, size: made.box.size)
        // The drawing's own (0, 0) becomes the position of the node.
        node.anchorPoint = CGPoint(x: -box.minX / box.width, y: box.maxY / box.height)
        return node
    }

    private static func picture(_ name: String, box: CGRect, scale: CGFloat, draw: (Pen) -> Void) -> Picture {
        if let known = ready[name] { return known }
        let format = UIGraphicsImageRendererFormat()
        format.scale = scale
        format.opaque = false
        let image = UIGraphicsImageRenderer(size: box.size, format: format).image { renderer in
            renderer.cgContext.translateBy(x: -box.minX, y: -box.minY)
            draw(Pen(context: renderer.cgContext))
        }
        let made = Picture(texture: SKTexture(image: image), box: box)
        ready[name] = made
        return made
    }
}
