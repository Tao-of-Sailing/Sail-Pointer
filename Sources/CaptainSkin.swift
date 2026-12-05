import AppKit

enum CaptainSkin {
    static let saluteDuration = 0.42
    private static let helm = load("captain-helm")
    private static let captain = load("captain-poses")
    private static let harbor = load("captain-harbor")

    private static func load(_ name: String) -> NSImage? {
        Bundle.main.url(forResource: name, withExtension: "png").flatMap(NSImage.init(contentsOf:))
    }

    private static func drawSprite(_ sprite: CaptainSprite, side: CGFloat) {
        // Artwork rows count from the top. AppKit source rectangles count from the bottom.
        let tile: (image: NSImage?, column: Int, row: Int, baseline: CGFloat)
        switch sprite {
        case .salute: tile = (captain, 0, 0, 0.93)
        case .scope:  tile = (captain, 1, 0, 0.93)
        case .map:    tile = (captain, 0, 1, 0.93)
        case .sleep:  tile = (captain, 1, 1, 0.93)
        case .gull:   tile = (harbor, 0, 0, 0.90)
        case .anchor: tile = (harbor, 1, 0, 0.90)
        case .flag:   tile = (harbor, 0, 1, 0.90)
        case .tea:    tile = (harbor, 1, 1, 0.90)
        case .helm:
            guard let helm else { return }
            let size = helm.size
            let source = NSRect(x: size.width * 0.077, y: 0, width: size.width * 0.802, height: size.height)
            let width = side * 0.96
            let height = width * source.height / source.width
            helm.draw(in: NSRect(x: -width / 2, y: -side * 0.43, width: width, height: height),
                      from: source, operation: .sourceOver, fraction: 1)
            return
        }
        guard let image = tile.image else { return }
        let w = image.size.width / 2, h = image.size.height / 2
        let source = NSRect(x: CGFloat(tile.column) * w, y: CGFloat(1 - tile.row) * h, width: w, height: h)
        let target = NSRect(x: -side / 2, y: side * (tile.baseline - 1.43), width: side, height: side)
        image.draw(in: target, from: source, operation: .sourceOver, fraction: 1)
    }

    static func draw(at point: NSPoint, in bounds: NSRect, pose: CaptainPose, clickRemaining: Double) {
        let frame = WhaleSkin.frame(at: point, in: bounds)
        let clicked = clickRemaining > 0
        let progress = clicked ? max(0, 1 - clickRemaining / saluteDuration) : 0
        let bounce = 0.07 * sin(2 * .pi * progress)
        NSGraphicsContext.saveGraphicsState()
        defer { NSGraphicsContext.restoreGraphicsState() }
        NSBezierPath(rect: frame.insetBy(dx: -18, dy: -34)).addClip()
        let transform = NSAffineTransform()
        transform.translateX(by: frame.midX, yBy: frame.midY + pose.bob)
        transform.scaleX(by: pose.mirror, yBy: 1)
        transform.rotate(byDegrees: pose.angle - 5 * sin(.pi * progress))
        transform.scaleX(by: 1 + bounce, yBy: 1 - bounce)
        transform.concat()
        NSGraphicsContext.current?.imageInterpolation = .high
        if pose.wake > 0.03 {
            for i in 0..<3 {
                let u = (pose.phase + Double(i) / 3).truncatingRemainder(dividingBy: 1)
                let x = frame.width * (0.32 + u * 0.29)
                let y = frame.width * (-0.39 + u * 0.07 - 0.03 * sin(2 * .pi * u))
                NSColor(srgbRed: 0.12, green: 0.55, blue: 0.69, alpha: 0.82 * pose.wake * (1 - u)).setStroke()
                let line = NSBezierPath()
                line.move(to: NSPoint(x: x, y: y))
                line.curve(to: NSPoint(x: x + 6.5, y: y + 0.8), controlPoint1: NSPoint(x: x + 2, y: y + 2),
                           controlPoint2: NSPoint(x: x + 4, y: y + 1.5))
                line.lineWidth = 1.2
                line.lineCapStyle = .round
                line.stroke()
            }
        }
        drawSprite(clicked ? .salute : pose.sprite, side: frame.width)
    }
}
