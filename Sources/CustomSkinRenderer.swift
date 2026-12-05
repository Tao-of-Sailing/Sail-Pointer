import AppKit

enum CustomSkinRenderer {
    static func draw(at point: NSPoint, in bounds: NSRect, pose: WhiteCatPose,
                     images: [NSImage], mode: CustomSkinMode, clickRemaining: Double) {
        guard !images.isEmpty else { return }
        var pose = pose
        if clickRemaining > 0 {
            let elapsed = max(0, WhiteCatSkin.clickDuration - clickRemaining)
            let progress = min(1, elapsed / WhiteCatSkin.clickDuration)
            pose.sprite = .click; pose.blend = min(1, elapsed / 0.05, clickRemaining / 0.07)
            pose.angle = -5 * sin(.pi * progress); pose.bob = 3 * sin(.pi * progress)
            pose.stretchX = 1 + 0.04 * sin(.pi * progress)
            pose.stretchY = 1 - 0.04 * sin(.pi * progress)
        }
        let frame = WhaleSkin.frame(at: point, in: bounds)
        let sprite = pose.blend >= 0.5 ? pose.sprite.rawValue : 0
        let sheet = mode == .single ? 0 : sprite / 4
        guard images.indices.contains(sheet) else { return }
        let image = images[sheet]
        let size = image.size
        let source: NSRect
        if mode == .single { source = NSRect(origin: .zero, size: size) }
        else {
            let tile = sprite % 4
            source = NSRect(x: CGFloat(tile % 2) * size.width / 2, y: CGFloat(1 - tile / 2) * size.height / 2,
                            width: size.width / 2, height: size.height / 2)
        }
        let scale = min(frame.width / source.width, frame.height / source.height)
        let width = source.width * scale, height = source.height * scale
        NSGraphicsContext.saveGraphicsState()
        defer { NSGraphicsContext.restoreGraphicsState() }
        NSBezierPath(rect: frame.insetBy(dx: -18, dy: -34)).addClip()
        let transform = NSAffineTransform()
        transform.translateX(by: frame.midX, yBy: frame.midY + pose.bob)
        transform.scaleX(by: pose.mirror, yBy: 1)
        transform.rotate(byDegrees: pose.angle)
        let transition = sin(.pi * pose.blend)
        transform.scaleX(by: pose.stretchX * (1 + 0.035 * transition), yBy: pose.stretchY * (1 - 0.055 * transition))
        transform.concat()
        NSGraphicsContext.current?.imageInterpolation = .high
        image.draw(in: NSRect(x: -width / 2, y: -height / 2, width: width, height: height),
                   from: source, operation: .sourceOver, fraction: 1)
    }
}
