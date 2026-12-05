import AppKit

enum HamsterSkin {
    static let clickDuration = 0.46
    static let basic = load("hamster-basic")
    private static let idleOne = load("hamster-idle-1")
    private static let idleTwo = load("hamster-idle-2")

    private static func load(_ name: String) -> NSImage? {
        Bundle.main.url(forResource: name, withExtension: "png").flatMap(NSImage.init(contentsOf:))
    }

    private static func image(_ sprite: HamsterSprite) -> NSImage? {
        sprite.rawValue < 4 ? basic : sprite.rawValue < 8 ? idleOne : idleTwo
    }

    static func source(_ sprite: HamsterSprite) -> NSRect {
        let size = image(sprite)?.size ?? .zero
        let tile = sprite.rawValue % 4
        return NSRect(x: CGFloat(tile % 2) * size.width / 2,
                      y: CGFloat(1 - tile / 2) * size.height / 2,
                      width: size.width / 2, height: size.height / 2)
    }

    private static func drawSprite(_ sprite: HamsterSprite, side: CGFloat, stride: Double, phase: Double) {
        guard let image = image(sprite) else { return }
        let source = source(sprite)
        let target = NSRect(x: -side / 2, y: -side / 2, width: side, height: side)
        guard sprite == .rest && stride > 0.001 else {
            image.draw(in: target, from: source, operation: .sourceOver, fraction: 1)
            return
        }
        // Keep the face fixed; stretch only the lower paw band from its top edge.
        let band = 0.23
        image.draw(in: NSRect(x: target.minX, y: target.minY + side * band,
                             width: side, height: side * (1 - band)),
                   from: NSRect(x: source.minX, y: source.minY + source.height * band,
                                width: source.width, height: source.height * (1 - band)),
                   operation: .sourceOver, fraction: 1)
        for i in 0..<32 {
            let u = (Double(i) + 0.5) / 32
            let left = exp(-pow((u - 0.37) / 0.10, 2)) * max(0, sin(phase))
            let right = exp(-pow((u - 0.65) / 0.10, 2)) * max(0, -sin(phase))
            let lift = 3.0 * stride * (left + right)
            let x = max(0, Double(i) / 32 - 0.002)
            let width = min(1, Double(i + 1) / 32 + 0.002) - x
            image.draw(in: NSRect(x: target.minX + side * x, y: target.minY + lift,
                                 width: side * width, height: side * band - lift + 0.15),
                       from: NSRect(x: source.minX + source.width * x, y: source.minY,
                                    width: source.width * width, height: source.height * band),
                       operation: .sourceOver, fraction: 1)
        }
    }

    static func draw(at point: NSPoint, in bounds: NSRect, pose: HamsterPose, clickRemaining: Double) {
        let frame = WhaleSkin.frame(at: point, in: bounds)
        var pose = pose
        if clickRemaining > 0 {
            let elapsed = max(0, clickDuration - clickRemaining)
            let progress = min(1, elapsed / clickDuration)
            pose.sprite = .click
            pose.blend = min(1, elapsed / 0.05, clickRemaining / 0.07)
            pose.angle = -5 * sin(.pi * progress)
            pose.bob = 3 * sin(.pi * progress)
            pose.stretchX = 1
            pose.stretchY = 1
            pose.stride = 0
        }
        NSGraphicsContext.saveGraphicsState()
        defer { NSGraphicsContext.restoreGraphicsState() }
        NSBezierPath(rect: frame.insetBy(dx: -18, dy: -34)).addClip()
        let transform = NSAffineTransform()
        transform.translateX(by: frame.midX, yBy: frame.midY + pose.bob)
        transform.scaleX(by: pose.mirror, yBy: 1)
        transform.rotate(byDegrees: pose.angle)
        // Use one silhouette during transitions; overlapping full-body poses produce ghost ears and paws.
        let transition = sin(.pi * pose.blend)
        transform.scaleX(by: pose.stretchX * (1 + 0.035 * transition),
                         yBy: pose.stretchY * (1 - 0.055 * transition))
        transform.concat()
        NSGraphicsContext.current?.imageInterpolation = .high
        if pose.blend >= 0.5 && pose.sprite == .wheel {
            // A narrow light rim keeps the dark wheel readable over dark desktop backgrounds.
            let rim = NSShadow()
            rim.shadowColor = NSColor(srgbRed: 1, green: 0.95, blue: 0.84, alpha: 0.95)
            rim.shadowBlurRadius = 1.5
            rim.shadowOffset = .zero
            rim.set()
        }
        drawSprite(pose.blend >= 0.5 ? pose.sprite : .rest,
                   side: frame.width, stride: pose.stride, phase: pose.phase)
    }
}
