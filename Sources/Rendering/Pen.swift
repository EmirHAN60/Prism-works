import UIKit

/// Small drawing helpers. Coordinates have y pointing down, like the browser version.
struct Pen {
    typealias Stop = (at: CGFloat, color: UIColor)

    let context: CGContext

    func moved(x: CGFloat, y: CGFloat, draw: (Pen) -> Void) {
        context.saveGState()
        context.translateBy(x: x, y: y)
        draw(self)
        context.restoreGState()
    }

    func moved(to point: CGPoint, scale: CGFloat, alpha: CGFloat, draw: (Pen) -> Void) {
        context.saveGState()
        context.translateBy(x: point.x, y: point.y)
        context.scaleBy(x: scale, y: scale)
        context.setAlpha(alpha)
        context.beginTransparencyLayer(auxiliaryInfo: nil)
        draw(self)
        context.endTransparencyLayer()
        context.restoreGState()
    }

    // MARK: Shapes

    func fill(_ points: [CGPoint], _ color: UIColor, rounding: CGFloat = 0) {
        let path = Self.closedPath(points)
        context.setFillColor(color.cgColor)
        context.addPath(path)
        context.fillPath()
        guard rounding > 0 else { return }
        context.setStrokeColor(color.cgColor)
        context.setLineWidth(rounding)
        context.setLineJoin(.round)
        context.addPath(path)
        context.strokePath()
    }

    func fill(_ points: [CGPoint], from start: CGPoint, to end: CGPoint, _ stops: [Stop], rounding: CGFloat = 0) {
        let path = Self.closedPath(points)
        gradient(in: path, from: start, to: end, stops)
        guard rounding > 0 else { return }
        let edge = path.copy(strokingWithWidth: rounding, lineCap: .round, lineJoin: .round, miterLimit: 10)
        gradient(in: edge, from: start, to: end, stops)
    }

    func glow(_ points: [CGPoint], center: CGPoint, radius: CGFloat, _ stops: [Stop]) {
        glow(in: Self.closedPath(points), center: center, radius: radius, stops)
    }

    func ellipse(_ center: CGPoint, _ radiusX: CGFloat, _ radiusY: CGFloat, _ color: UIColor) {
        context.setFillColor(color.cgColor)
        context.fillEllipse(in: Self.box(center, radiusX, radiusY))
    }

    func glowingEllipse(
        _ center: CGPoint, _ radiusX: CGFloat, _ radiusY: CGFloat, lightAt: CGPoint, radius: CGFloat, _ stops: [Stop]
    ) {
        glow(in: CGPath(ellipseIn: Self.box(center, radiusX, radiusY), transform: nil), center: lightAt, radius: radius, stops)
    }

    func line(_ points: [CGPoint], _ color: UIColor, width: CGFloat) {
        context.setStrokeColor(color.cgColor)
        context.setLineWidth(width)
        context.setLineCap(.round)
        context.setLineJoin(.round)
        context.addLines(between: points)
        context.strokePath()
    }

    private func gradient(in path: CGPath, from start: CGPoint, to end: CGPoint, _ stops: [Stop]) {
        guard let gradient = Self.gradient(stops) else { return }
        context.saveGState()
        context.addPath(path)
        context.clip()
        context.drawLinearGradient(
            gradient, start: start, end: end, options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
        )
        context.restoreGState()
    }

    private func glow(in path: CGPath, center: CGPoint, radius: CGFloat, _ stops: [Stop]) {
        guard let gradient = Self.gradient(stops) else { return }
        context.saveGState()
        context.addPath(path)
        context.clip()
        context.drawRadialGradient(
            gradient, startCenter: center, startRadius: 0, endCenter: center, endRadius: radius, options: [.drawsAfterEndLocation]
        )
        context.restoreGState()
    }

    private static func gradient(_ stops: [Stop]) -> CGGradient? {
        CGGradient(
            colorsSpace: CGColorSpaceCreateDeviceRGB(),
            colors: stops.map { $0.color.cgColor } as CFArray,
            locations: stops.map { $0.at }
        )
    }

    private static func closedPath(_ points: [CGPoint]) -> CGPath {
        let path = CGMutablePath()
        path.addLines(between: points)
        path.closeSubpath()
        return path
    }

    private static func box(_ center: CGPoint, _ radiusX: CGFloat, _ radiusY: CGFloat) -> CGRect {
        CGRect(x: center.x - radiusX, y: center.y - radiusY, width: radiusX * 2, height: radiusY * 2)
    }
}

/// Short way to write a point in the drawings.
func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
    CGPoint(x: x, y: y)
}
