import AppKit

enum Brand {
    static var name: String { L10n.appName }
    static let icon = Bundle.main.url(forResource: "app-icon-v2", withExtension: "png").flatMap(NSImage.init(contentsOf:))
    static let sidebarIcon: NSImage? = {
        guard let icon else { return nil }
        return NSImage(size: NSSize(width: 128, height: 128), flipped: false) { rect in
            icon.draw(in: rect, from: NSRect(x: 200, y: 224, width: 850, height: 850), operation: .sourceOver, fraction: 1)
            return true
        }
    }()
    static let signature = Bundle.main.url(forResource: "signature", withExtension: "png").flatMap(NSImage.init(contentsOf:))
    static let darkSignature = Bundle.main.url(forResource: "signature-dark", withExtension: "png").flatMap(NSImage.init(contentsOf:))
    static let waves = Bundle.main.url(forResource: "preview-waves", withExtension: "png").flatMap(NSImage.init(contentsOf:))
    static let menuIcon: NSImage = {
        let image = NSImage(size: NSSize(width: 22, height: 18), flipped: false) { _ in
            NSColor.black.setFill()
            let sail = NSBezierPath()
            sail.move(to: NSPoint(x: 7, y: 17))
            sail.curve(to: NSPoint(x: 4.5, y: 5.8), controlPoint1: NSPoint(x: 10, y: 11), controlPoint2: NSPoint(x: 7.5, y: 7))
            sail.curve(to: NSPoint(x: 11, y: 9), controlPoint1: NSPoint(x: 7, y: 6.2), controlPoint2: NSPoint(x: 9, y: 7.5))
            sail.line(to: NSPoint(x: 13, y: 6.2))
            sail.line(to: NSPoint(x: 15.2, y: 7.6))
            sail.line(to: NSPoint(x: 13.4, y: 10))
            sail.line(to: NSPoint(x: 17, y: 10))
            sail.curve(to: NSPoint(x: 17.5, y: 10.6), controlPoint1: NSPoint(x: 17.5, y: 10), controlPoint2: NSPoint(x: 17.8, y: 10.4))
            sail.close()
            sail.fill()
            let hull = NSBezierPath()
            hull.move(to: NSPoint(x: 2, y: 4.5))
            hull.curve(to: NSPoint(x: 20, y: 4.5), controlPoint1: NSPoint(x: 7, y: 3.8), controlPoint2: NSPoint(x: 15, y: 3.8))
            hull.curve(to: NSPoint(x: 2, y: 4.5), controlPoint1: NSPoint(x: 18, y: 0.4), controlPoint2: NSPoint(x: 5, y: 0.4))
            hull.fill()
            return true
        }
        let raster = NSImage(data: image.tiffRepresentation!)!
        raster.isTemplate = true
        return raster
    }()
    static func color(_ light: UInt32, _ dark: UInt32) -> NSColor {
        NSColor(name: nil) { appearance in
            let hex = appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua ? dark : light
            return NSColor(srgbRed: Double((hex >> 16) & 255) / 255,
                           green: Double((hex >> 8) & 255) / 255, blue: Double(hex & 255) / 255, alpha: 1)
        }
    }
}

final class PanelSurface: NSView {
    let color: NSColor
    init(color: NSColor) { self.color = color; super.init(frame: .zero) }
    required init?(coder: NSCoder) { fatalError() }
    override func draw(_ dirtyRect: NSRect) { color.setFill(); bounds.fill() }
}

final class PanelButton: NSButton {
    override var acceptsFirstResponder: Bool { true }
    override var canBecomeKeyView: Bool { true }
    var plain = false
    override var isFlipped: Bool { false }
    override func draw(_ dirtyRect: NSRect) {
        let selected = state == .on
        if !plain || selected || isHighlighted {
            (selected ? Brand.color(0xBFE5FC, 0x2D576E) : Brand.color(0xF2F9FF, 0x243E50)).setFill()
            let path = NSBezierPath(roundedRect: bounds.insetBy(dx: 1, dy: 1), xRadius: 8, yRadius: 8)
            path.fill()
            if !plain {
                Brand.color(0xC0D8E8, 0x4B6577).setStroke()
                path.lineWidth = 1
                path.stroke()
            }
        }
        let attributes: [NSAttributedString.Key:Any] = [.font: NSFont.systemFont(ofSize: font?.pointSize ?? 13, weight: selected ? .semibold : .medium), .foregroundColor: Brand.color(0x193C53, 0xE1EFF7)]
        let label = NSAttributedString(string: title, attributes: attributes)
        let gap: CGFloat = image == nil ? 0 : 9
        let iconSize: CGFloat = image == nil ? 0 : 17
        let x = (bounds.width - label.size().width - iconSize - gap) / 2
        image?.withSymbolConfiguration(NSImage.SymbolConfiguration(paletteColors: [Brand.color(0x193C53, 0xE1EFF7)]))?.draw(in: NSRect(x: x, y: (bounds.height - iconSize) / 2, width: iconSize, height: iconSize))
        label.draw(at: NSPoint(x: x + iconSize + gap, y: (bounds.height - label.size().height) / 2))
        if window?.firstResponder === self {
            NSColor.keyboardFocusIndicatorColor.setStroke()
            let focus = NSBezierPath(roundedRect: bounds.insetBy(dx: 3, dy: 3), xRadius: 7, yRadius: 7)
            focus.lineWidth = 2; focus.stroke()
        }
    }
}

final class SignatureView: NSImageView {
    override func viewDidChangeEffectiveAppearance() {
        super.viewDidChangeEffectiveAppearance()
        image = effectiveAppearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua ? Brand.darkSignature : Brand.signature
    }
}

final class SkinCard: NSButton {
    override var acceptsFirstResponder: Bool { true }
    override var canBecomeKeyView: Bool { true }
    override var isFlipped: Bool { false }
    let skin: SkinStyle
    let reference: String
    let settings: Settings
    init(reference: String, app: AppDelegate) {
        self.reference = reference
        settings = app.settings
        skin = SkinStyle.builtin(reference) ?? .custom
        super.init(frame: .zero)
        target = app
        action = reference == "action:diy" ? #selector(AppDelegate.showWorkshop) : #selector(AppDelegate.selectSkinFromButton(_:))
        tag = skin.rawValue
        title = reference == "action:diy" ? L10n.tr("DIY 自定义", "DIY Custom") : L10n.libraryTitle(settings.library, reference: reference)
        setButtonType(reference == "action:diy" ? .momentaryPushIn : .toggle)
        isBordered = false
        focusRingType = .none
        setAccessibilityLabel(title)
        toolTip = title
        widthAnchor.constraint(greaterThanOrEqualToConstant: 142).isActive = true
        heightAnchor.constraint(equalToConstant: 138).isActive = true
    }
    required init?(coder: NSCoder) { fatalError() }
    override func draw(_ dirtyRect: NSRect) {
        let selected = reference != "action:diy" && reference == settings.selectedReference
        (selected ? Brand.color(0xDCEFFF, 0x214A64) : Brand.color(0xF3F9FE, 0x23343F)).setFill()
        let border = NSBezierPath(roundedRect: bounds.insetBy(dx: 1, dy: 1), xRadius: 12, yRadius: 12)
        border.fill()
        (selected ? NSColor.controlAccentColor : Brand.color(0xD3E3EF, 0x3B5360)).setStroke()
        border.lineWidth = selected ? 2 : 1
        border.stroke()
        let art = NSRect(x: 0, y: 27, width: bounds.width, height: 104)
        if reference == "action:diy" {
            NSImage(systemSymbolName: "plus.circle", accessibilityDescription: nil)?.withSymbolConfiguration(NSImage.SymbolConfiguration(paletteColors: [Brand.color(0x377E9E, 0x9FD9F5)]))?.draw(in: NSRect(x: art.midX - 24, y: art.midY - 24, width: 48, height: 48))
        } else if skin == .none {
            NSImage(systemSymbolName: "nosign", accessibilityDescription: nil)?.withSymbolConfiguration(NSImage.SymbolConfiguration(paletteColors: [Brand.color(0x9AAEBF, 0xA6BAC8)]))?.draw(in: NSRect(x: art.midX - 19, y: art.midY - 19, width: 38, height: 38))
        } else {
            let image: NSImage?
            let source: NSRect
            if skin == .captain {
                image = Bundle.main.url(forResource: "captain-helm", withExtension: "png").flatMap(NSImage.init(contentsOf:))
                let size = image?.size ?? .zero
                source = NSRect(x: size.width * 0.077, y: 0, width: size.width * 0.802, height: size.height)
            } else if skin == .whiteCat {
                image = WhiteCatSkin.basic
                source = WhiteCatSkin.source(.rest)
            } else if skin == .hamster {
                image = HamsterSkin.basic
                source = HamsterSkin.source(.rest)
            } else if skin == .custom {
                image = settings.library.thumbnail(reference)
                let size = image?.size ?? .zero
                source = settings.library.skin(reference)?.mode == .atlas ?
                    NSRect(x: 0, y: size.height / 2, width: size.width / 2, height: size.height / 2) : NSRect(origin: .zero, size: size)
            } else {
                image = WhaleSkin.atlas
                source = NSRect(x: 0, y: 512, width: 512, height: 512)
            }
            let scale = min(104 / max(1, source.height), (bounds.width - 20) / max(1, source.width))
            let size = NSSize(width: source.width * scale, height: source.height * scale)
            image?.draw(in: NSRect(x: bounds.midX - size.width / 2, y: art.midY - size.height / 2, width: size.width, height: size.height), from: source, operation: .sourceOver, fraction: 1)
        }
        let paragraph = NSMutableParagraphStyle(); paragraph.alignment = .center; paragraph.lineBreakMode = .byTruncatingTail
        title.draw(in: NSRect(x: 12, y: 9, width: bounds.width - 24, height: 22),
                   withAttributes: [.font: NSFont.systemFont(ofSize: 15, weight: selected ? .semibold : .regular),
                                    .foregroundColor: NSColor.labelColor, .paragraphStyle: paragraph])
        if selected {
            NSColor.controlAccentColor.setFill()
            NSBezierPath(ovalIn: NSRect(x: bounds.width - 25, y: bounds.height - 25, width: 16, height: 16)).fill()
            "✓".draw(at: NSPoint(x: bounds.width - 23, y: bounds.height - 25), withAttributes: [.font: NSFont.systemFont(ofSize: 12, weight: .bold), .foregroundColor: NSColor.white])
        }
        if window?.firstResponder === self {
            NSColor.keyboardFocusIndicatorColor.setStroke()
            let focus = NSBezierPath(roundedRect: bounds.insetBy(dx: 3, dy: 3), xRadius: 10, yRadius: 10)
            focus.lineWidth = 2
            focus.stroke()
        }
    }
}

final class Preview: NSView {
    let settings: Settings
    var skinFrame = SkinFrame()
    var clickedUntil: TimeInterval = 0
    var point = NSPoint(x: 240, y: 74)
    var whale = WhaleLife()
    var captain = CaptainLife()
    var whiteCat = WhiteCatLife()
    var hamster = HamsterLife()
    var swimming = Swimming()
    private let content: OverlayView
    var tracking: NSTrackingArea?
    init(settings: Settings) { self.settings = settings; content = OverlayView(frame: .zero, settings: settings); super.init(frame: .zero) }
    required init?(coder: NSCoder) { fatalError() }
    func reset() {
        whale = WhaleLife(); captain = CaptainLife(); whiteCat = WhiteCatLife(); hamster = HamsterLife(); swimming = Swimming()
        skinFrame = SkinFrame(); clickedUntil = 0
        content.trail.removeAll(); content.ripples.removeAll(); content.effect = .none
        needsDisplay = true
    }
    func advance(to now: TimeInterval) {
        guard settings.enabled else { return }
        swimming.advance(to: now)
        content.effect = settings.effect(for: NSEvent.modifierFlags)
        content.trail.removeAll { $0.alpha(at: now) == 0 }
        content.ripples.removeAll { now - $0.start >= Ripple.duration }
        switch settings.skin {
        case .none: break
        case .whale:
            whale.advance(point: point, at: now, scrolling: swimming.isActive)
            skinFrame.whale = whale.pose(at: now)
            skinFrame.swimming = swimming
        case .captain:
            captain.advance(point: point, at: now, scrolling: swimming.isActive)
            skinFrame.captain = captain.pose(at: now, swimming: swimming)
        case .hamster:
            hamster.advance(point: point, at: now, scrolling: swimming.isActive)
            skinFrame.hamster = hamster.pose(at: now, swimming: swimming)
        case .whiteCat, .custom:
            whiteCat.advance(point: point, at: now, scrolling: swimming.isActive)
            skinFrame.whiteCat = whiteCat.pose(at: now, swimming: swimming)
            if settings.skin == .custom {
                skinFrame.customImages = settings.library.images(settings.selectedReference) ?? []
                skinFrame.customMode = settings.library.skin(settings.selectedReference)?.mode ?? .single
            }
        }
        needsDisplay = true
    }
    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        if let tracking { removeTrackingArea(tracking) }
        let area = NSTrackingArea(rect: .zero, options: [.activeInKeyWindow, .inVisibleRect, .mouseMoved], owner: self)
        addTrackingArea(area); tracking = area
    }
    override func mouseMoved(with event: NSEvent) {
        let previous = point
        point = convert(event.locationInWindow, from: nil)
        let effect = settings.effect(for: event.modifierFlags)
        if effect == .highlighter || effect == .laser {
            if content.trail.count >= 240 { content.trail.removeFirst() }
            content.trail.append(TrailSegment(from: previous, to: point, start: ProcessInfo.processInfo.systemUptime, effect: effect))
        }
        needsDisplay = true
    }
    private func noteInput() {
        let now = ProcessInfo.processInfo.systemUptime
        whale.noteInput(at: now); captain.noteInput(at: now); whiteCat.noteInput(at: now)
        hamster.noteInput(at: now)
    }
    override func mouseDown(with event: NSEvent) {
        point = convert(event.locationInWindow, from: nil)
        noteInput()
        let now = ProcessInfo.processInfo.systemUptime
        clickedUntil = now + (settings.skin == .captain ? CaptainSkin.saluteDuration : settings.skin == .hamster ? HamsterSkin.clickDuration : (settings.skin == .whiteCat || settings.skin == .custom) ? WhiteCatSkin.clickDuration : 0.32)
        if settings.ripples {
            if content.ripples.count >= 12 { content.ripples.removeFirst() }
            content.ripples.append(Ripple(location: point, start: now, right: event.type == .rightMouseDown))
        }
        needsDisplay = true
    }
    override func rightMouseDown(with event: NSEvent) { mouseDown(with: event) }
    override func scrollWheel(with event: NSEvent) {
        guard settings.enabled else { return }
        if swimming.push(deltaY: event.scrollingDeltaY, inverted: event.isDirectionInvertedFromDevice, at: ProcessInfo.processInfo.systemUptime) { noteInput() }
    }
    override func draw(_ dirtyRect: NSRect) {
        NSGraphicsContext.saveGraphicsState()
        defer { NSGraphicsContext.restoreGraphicsState() }
        NSBezierPath(roundedRect: bounds, xRadius: 12, yRadius: 12).addClip()
        Brand.color(0xE1F2FC, 0x183748).setFill()
        bounds.fill()
        if effectiveAppearance.bestMatch(from: [.aqua, .darkAqua]) != .darkAqua {
            Brand.waves?.draw(in: bounds, from: .zero, operation: .sourceOver, fraction: 1)
        }
        L10n.tr("效果预览", "Live Preview").draw(at: NSPoint(x: 14, y: bounds.height - 26), withAttributes: [.font: NSFont.systemFont(ofSize: 14, weight: .medium), .foregroundColor: Brand.color(0x193C53, 0xE1EFF7)])
        guard settings.enabled else { return }
        content.frame = bounds
        content.point = point
        content.skinFrame = skinFrame
        content.clickedUntil = clickedUntil
        content.drawContent()
        let cursor = NSCursor.arrow
        cursor.image.draw(at: NSPoint(x: point.x - cursor.hotSpot.x, y: point.y - cursor.image.size.height + cursor.hotSpot.y), from: .zero, operation: .sourceOver, fraction: 1)
    }
}

final class PalettePicker: NSPopUpButton {
    override var acceptsFirstResponder: Bool { true }
    override var canBecomeKeyView: Bool { true }
    override var intrinsicContentSize: NSSize { NSSize(width: 145, height: 32) }
    override func draw(_ dirtyRect: NSRect) {
        Brand.color(0xF3FAFF, 0x243E50).setFill()
        let path = NSBezierPath(roundedRect: bounds.insetBy(dx: 1, dy: 1), xRadius: 8, yRadius: 8)
        path.fill()
        Brand.color(0xBED7E8, 0x4B6577).setStroke(); path.lineWidth = 1; path.stroke()
        let index = max(0, min(Palette.all.count - 1, indexOfSelectedItem))
        Palette.all[index].color.setFill()
        NSBezierPath(ovalIn: NSRect(x: 12, y: (bounds.height - 16) / 2, width: 16, height: 16)).fill()
        title.draw(at: NSPoint(x: 37, y: (bounds.height - 18) / 2), withAttributes: [.font: NSFont.systemFont(ofSize: 14), .foregroundColor: Brand.color(0x193C53, 0xE1EFF7)])
        NSImage(systemSymbolName: "chevron.down", accessibilityDescription: nil)?.withSymbolConfiguration(NSImage.SymbolConfiguration(paletteColors: [Brand.color(0x193C53, 0xE1EFF7)]))?.draw(in: NSRect(x: bounds.width - 24, y: (bounds.height - 12) / 2, width: 12, height: 12))
        if window?.firstResponder === self {
            NSColor.keyboardFocusIndicatorColor.setStroke(); path.lineWidth = 2; path.stroke()
        }
    }
}

final class SettingsDocument: NSStackView {
    override var isFlipped: Bool { true }
}

final class SettingsPanel {
    unowned let app: AppDelegate
    let root = PanelSurface(color: Brand.color(0xF4F9FE, 0x1A2B36))
    let sidebar = PanelSurface(color: Brand.color(0xE4F2FC, 0x172F40))
    let effects = SettingsDocument()
    let about = NSStackView()
    let scroll = NSScrollView()
    var cards: [SkinCard] = []
    var primaryCards: [SkinCard] = []
    var diyCard: SkinCard?
    let skinArea = NSStackView()
    let extraSkins = NSStackView()
    let more = PanelButton()
    let currentSkin = NSTextField(labelWithString: "")
    private(set) var expanded = false
    private var libraryRevision = -1
    let pause = PanelButton()
    let focus = NSSwitch()
    let ripples = NSSwitch()
    let modifiers = NSSwitch()
    let configureModifiers = PanelButton()
    let bindingSummary = NSTextField(labelWithString: "")
    let bindingArea = NSStackView()
    var bindingPickers: [NSPopUpButton] = []
    let palette = PalettePicker()
    let diameter = NSSlider()
    let opacity = NSSlider()
    let sizeValue = NSTextField(labelWithString: "")
    let opacityValue = NSTextField(labelWithString: "")
    let preview: Preview
    var nav: [NSButton] = []
    let languagePicker = NSPopUpButton(frame: .zero, pullsDown: false)
    private(set) var currentPage = 0

    init(app: AppDelegate) {
        self.app = app
        preview = Preview(settings: app.settings)
        build()
    }
    func text(_ string: String, size: CGFloat = 13, weight: NSFont.Weight = .regular) -> NSTextField {
        let t = NSTextField(wrappingLabelWithString: string)
        t.font = .systemFont(ofSize: size, weight: weight)
        t.textColor = Brand.color(0x193C53, 0xE1EFF7)
        return t
    }
    func stack(_ views: [NSView], vertical: Bool = false, spacing: CGFloat = 12) -> NSStackView {
        let s = NSStackView(views: views)
        s.orientation = vertical ? .vertical : .horizontal
        s.alignment = vertical ? .leading : .centerY
        s.spacing = spacing
        return s
    }
    func button(_ title: String, action: Selector) -> NSButton {
        NSButton(title: title, target: app, action: action)
    }
    func build() {
        root.addSubview(sidebar)
        sidebar.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([sidebar.leadingAnchor.constraint(equalTo: root.leadingAnchor), sidebar.topAnchor.constraint(equalTo: root.topAnchor),
            sidebar.bottomAnchor.constraint(equalTo: root.bottomAnchor), sidebar.widthAnchor.constraint(equalToConstant: 196)])
        let logo = NSImageView(image: Brand.sidebarIcon ?? NSImage())
        logo.imageScaling = .scaleProportionallyUpOrDown
        let title = text(Brand.name, size: L10n.isChinese ? 26 : 20, weight: .semibold)
        let navEffects = PanelButton(title: L10n.tr("外观与效果", "Appearance"), target: self, action: #selector(navigate(_:)))
        let navAbout = PanelButton(title: L10n.tr("关于", "About"), target: self, action: #selector(navigate(_:)))
        nav = [navEffects, navAbout]
        for (i, b) in nav.enumerated() {
            b.tag = i; b.setButtonType(.pushOnPushOff); b.isBordered = false; b.focusRingType = .none
            b.imagePosition = .imageLeading; b.setAccessibilityLabel(b.title)
            (b as? PanelButton)?.plain = true
            b.image = NSImage(systemSymbolName: i == 0 ? "wand.and.stars" : "info.circle", accessibilityDescription: nil)
            b.font = .systemFont(ofSize: 15)
            sidebar.addSubview(b); b.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([b.leadingAnchor.constraint(equalTo: sidebar.leadingAnchor, constant: 14),
                b.trailingAnchor.constraint(equalTo: sidebar.trailingAnchor, constant: -14),
                b.topAnchor.constraint(equalTo: sidebar.topAnchor, constant: CGFloat(248 + i * 49)), b.heightAnchor.constraint(equalToConstant: 40)])
        }
        for view in [logo, title] { sidebar.addSubview(view); view.translatesAutoresizingMaskIntoConstraints = false }
        NSLayoutConstraint.activate([logo.centerXAnchor.constraint(equalTo: sidebar.centerXAnchor), logo.topAnchor.constraint(equalTo: sidebar.topAnchor, constant: 58),
            logo.widthAnchor.constraint(equalToConstant: 120), logo.heightAnchor.constraint(equalToConstant: 120),
            title.centerXAnchor.constraint(equalTo: sidebar.centerXAnchor), title.topAnchor.constraint(equalTo: logo.bottomAnchor, constant: 15)])
        let signature = SignatureView(image: Brand.signature ?? NSImage())
        signature.imageScaling = .scaleProportionallyUpOrDown
        sidebar.addSubview(signature); signature.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([signature.centerXAnchor.constraint(equalTo: sidebar.centerXAnchor), signature.bottomAnchor.constraint(equalTo: sidebar.bottomAnchor, constant: -22),
            signature.widthAnchor.constraint(equalToConstant: 180), signature.heightAnchor.constraint(equalToConstant: 44)])
        signature.setAccessibilityLabel(L10n.tr("Tao.S 航道署名", "Tao.S Signature"))

        root.addSubview(scroll); scroll.translatesAutoresizingMaskIntoConstraints = false
        scroll.hasVerticalScroller = true; scroll.scrollerStyle = .overlay
        scroll.drawsBackground = false; scroll.documentView = effects
        effects.orientation = .vertical; effects.alignment = .leading; effects.spacing = 0
        effects.edgeInsets = NSEdgeInsets(top: 14, left: 28, bottom: 10, right: 24)
        effects.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([scroll.leadingAnchor.constraint(equalTo: sidebar.trailingAnchor), scroll.trailingAnchor.constraint(equalTo: root.trailingAnchor),
            scroll.topAnchor.constraint(equalTo: root.topAnchor), scroll.bottomAnchor.constraint(equalTo: root.bottomAnchor),
            effects.widthAnchor.constraint(equalTo: scroll.contentView.widthAnchor)])
        pause.focusRingType = .none
        palette.focusRingType = .none
        pause.imagePosition = .imageLeading
        pause.title = L10n.tr("暂停效果", "Pause Effects"); pause.target = app; pause.action = #selector(AppDelegate.toggle)
        pause.image = NSImage(systemSymbolName: "pause.fill", accessibilityDescription: nil)
        pause.widthAnchor.constraint(equalToConstant: 138).isActive = true
        pause.heightAnchor.constraint(equalToConstant: 38).isActive = true
        let heading = stack([text(L10n.tr("外观与效果", "Appearance & Effects"), size: 25, weight: .semibold), NSView(), pause])
        heading.heightAnchor.constraint(equalToConstant: 42).isActive = true
        add(heading); effects.setCustomSpacing(10, after: heading)
        let skinLabel = text(L10n.tr("皮肤", "Companion Skin"), size: 15, weight: .medium)
        currentSkin.font = .systemFont(ofSize: 12); currentSkin.textColor = .secondaryLabelColor
        currentSkin.lineBreakMode = .byTruncatingTail
        currentSkin.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        more.title = L10n.tr("更多皮肤", "More Skins"); more.font = .systemFont(ofSize: 12)
        more.target = self; more.action = #selector(toggleSkins)
        more.isBordered = false; more.focusRingType = .none
        more.widthAnchor.constraint(equalToConstant: 112).isActive = true
        more.heightAnchor.constraint(equalToConstant: 30).isActive = true
        let skinHeading = stack([skinLabel, currentSkin, NSView(), more], spacing: 10)
        add(skinHeading); effects.setCustomSpacing(8, after: skinHeading)
        skinArea.orientation = .vertical; skinArea.alignment = .leading; skinArea.spacing = 10
        extraSkins.orientation = .vertical; extraSkins.alignment = .leading; extraSkins.spacing = 10
        add(skinArea); effects.setCustomSpacing(10, after: skinArea)
        rebuildSkins()
        preview.heightAnchor.constraint(equalToConstant: 124).isActive = true
        add(preview); effects.setCustomSpacing(10, after: preview)

        let rows = stack([], vertical: true, spacing: 0)
        let first = switchRow(L10n.tr("指针聚焦", "Pointer Focus"), detail: nil, symbol: "scope", control: focus, selector: #selector(changeFocus))
        first.toolTip = L10n.tr("黑白定位环与高亮光圈", "High-contrast center ring and halo")
        let second = switchRow(L10n.tr("点击波纹", "Click Ripples"), detail: nil, symbol: "smallcircle.filled.circle", control: ripples, selector: #selector(changeRipples))
        let third = switchRow(L10n.tr("修饰键特效", "Modifier Effects"), detail: nil, symbol: "command", control: modifiers, selector: #selector(changeModifiers))
        bindingSummary.font = .systemFont(ofSize: 11); bindingSummary.textColor = .secondaryLabelColor
        bindingSummary.lineBreakMode = .byTruncatingTail
        bindingSummary.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        (third.arrangedSubviews[1] as? NSStackView)?.addArrangedSubview(bindingSummary)
        configureModifiers.title = L10n.tr("配置按键…", "Configure…"); configureModifiers.font = .systemFont(ofSize: 12)
        configureModifiers.target = self; configureModifiers.action = #selector(toggleBindings)
        configureModifiers.isBordered = false; configureModifiers.focusRingType = .none
        configureModifiers.widthAnchor.constraint(equalToConstant: 108).isActive = true
        configureModifiers.heightAnchor.constraint(equalToConstant: 30).isActive = true
        third.insertArrangedSubview(configureModifiers, at: 3)
        for row in [first, NSBox.separator(), second, NSBox.separator(), third] {
            rows.addArrangedSubview(row)
            row.widthAnchor.constraint(equalTo: rows.widthAnchor).isActive = true
        }
        first.heightAnchor.constraint(equalToConstant: 38).isActive = true
        second.heightAnchor.constraint(equalToConstant: 38).isActive = true
        third.heightAnchor.constraint(equalToConstant: 54).isActive = true
        add(rows)
        bindingArea.orientation = .vertical; bindingArea.alignment = .leading; bindingArea.spacing = 8
        bindingArea.edgeInsets = NSEdgeInsets(top: 4, left: 36, bottom: 14, right: 0)
        for (index, effect) in PointerEffect.assignable.enumerated() {
            let picker = NSPopUpButton(frame: .zero, pullsDown: false)
            picker.autoenablesItems = false
            for key in ModifierChord.choices {
                picker.addItem(withTitle: L10n.chordTitle(key)); picker.lastItem?.tag = key
            }
            picker.tag = index; picker.target = self; picker.action = #selector(changeBinding(_:))
            picker.setAccessibilityLabel(L10n.tr("\(effect.title)触发键", "\(L10n.effectTitle(effect)) trigger key"))
            picker.widthAnchor.constraint(equalToConstant: 190).isActive = true
            bindingPickers.append(picker)
            let line = stack([text(L10n.effectTitle(effect)), NSView(), picker], spacing: 10)
            bindingArea.addArrangedSubview(line)
            line.widthAnchor.constraint(equalTo: bindingArea.widthAnchor, constant: -36).isActive = true
        }
        let bindingHint = text(L10n.tr("按住按键移动鼠标。组合键需同时按下；已占用的组合不可重复选择。", "Hold the configured key(s) while moving the pointer. Occupied chords cannot be duplicated."), size: 11)
        bindingHint.textColor = .secondaryLabelColor
        bindingArea.addArrangedSubview(bindingHint)
        bindingHint.widthAnchor.constraint(equalTo: bindingArea.widthAnchor, constant: -36).isActive = true
        add(bindingArea); bindingArea.isHidden = true
        let divider = NSBox.separator(); add(divider); effects.setCustomSpacing(12, after: divider)
        palette.addItems(withTitles: Palette.all.indices.map { L10n.paletteName(at: $0) })
        palette.target = app; palette.action = #selector(AppDelegate.changeColor(_:))
        diameter.minValue = 40; diameter.maxValue = 140; diameter.target = app; diameter.action = #selector(AppDelegate.changeSize(_:))
        opacity.minValue = 0.05; opacity.maxValue = 0.4; opacity.target = app; opacity.action = #selector(AppDelegate.changeOpacity(_:))
        for s in [diameter, opacity] { s.isContinuous = true }
        for label in [sizeValue, opacityValue] {
            label.font = .systemFont(ofSize: 14)
            label.textColor = Brand.color(0x193C53, 0xE1EFF7)
            label.widthAnchor.constraint(equalToConstant: 46).isActive = true
        }
        let colorColumn = stack([text(L10n.tr("高亮配色", "Highlight Color"), size: 15, weight: .medium), palette], vertical: true, spacing: 8)
        let sizeRow = stack([diameter, sizeValue], spacing: 8)
        let opacityRow = stack([opacity, opacityValue], spacing: 8)
        let sizeColumn = stack([text(L10n.tr("光圈直径", "Halo Diameter"), size: 15, weight: .medium), sizeRow], vertical: true, spacing: 8)
        let opacityColumn = stack([text(L10n.tr("填充强度", "Fill Opacity"), size: 15, weight: .medium), opacityRow], vertical: true, spacing: 8)
        for (slider, name) in [(diameter, L10n.tr("光圈直径", "Halo Diameter")), (opacity, L10n.tr("填充强度", "Fill Opacity"))] {
            slider.setAccessibilityLabel(name)
            slider.widthAnchor.constraint(greaterThanOrEqualToConstant: 80).isActive = true
        }
        for (row, column) in [(palette as NSView, colorColumn), (sizeRow, sizeColumn), (opacityRow, opacityColumn)] {
            row.widthAnchor.constraint(equalTo: column.widthAnchor).isActive = true
        }
        for row in [sizeRow, opacityRow] { row.heightAnchor.constraint(equalToConstant: 32).isActive = true }
        palette.heightAnchor.constraint(equalToConstant: 32).isActive = true
        let appearance = stack([colorColumn, sizeColumn, opacityColumn], spacing: 25)
        appearance.distribution = .fillEqually
        appearance.heightAnchor.constraint(equalToConstant: 64).isActive = true
        add(appearance); effects.setCustomSpacing(14, after: appearance)
        let footerLine = NSBox.separator(); add(footerLine); effects.setCustomSpacing(10, after: footerLine)
        let author = PanelButton(title: "航道 Tao.S", target: self, action: #selector(openProfile))
        let github = PanelButton(title: "GitHub ↗", target: self, action: #selector(openRepo))
        let system = PanelButton(title: L10n.tr("系统指针设置…", "System Pointer…"), target: app, action: #selector(AppDelegate.openPointerSettings))
        for b in [author, github, system] { b.font = .systemFont(ofSize: 11); b.isBordered = false; b.focusRingType = .none }
        author.plain = true; github.plain = true
        for b in [author, github, system] { b.heightAnchor.constraint(equalToConstant: 26).isActive = true }
        author.widthAnchor.constraint(equalToConstant: 92).isActive = true
        github.widthAnchor.constraint(equalToConstant: 78).isActive = true
        system.widthAnchor.constraint(equalToConstant: 126).isActive = true
        let shortcut = text(app.hotKey != nil ? "⌘ ⇧ ⌥ H" : L10n.tr("快捷键未注册", "Hotkey Unavailable"), size: 11)
        let hint = text(L10n.tr("关闭窗口后，效果继续运行。", "Effects keep running after closing this window."), size: 11)
        let links = stack([author, github, system, NSView(), shortcut], spacing: 8)
        links.heightAnchor.constraint(equalToConstant: 26).isActive = true
        let footer = stack([links, hint], vertical: true, spacing: 5)
        links.widthAnchor.constraint(equalTo: footer.widthAnchor).isActive = true
        footer.toolTip = L10n.tr("快捷键可暂停或恢复效果，也可点击顶部帆形指针图标打开菜单。", "Press the shortcut to pause/resume effects, or click the sail icon in the top menu bar.")
        add(footer)

        about.orientation = .vertical; about.alignment = .leading; about.spacing = 14
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
        let buildNumber = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? ""
        languagePicker.addItems(withTitles: [
            L10n.tr("跟随系统 (System)", "Follow System"),
            "简体中文",
            "English"
        ])
        for (idx, item) in languagePicker.itemArray.enumerated() { item.tag = idx }
        languagePicker.target = self; languagePicker.action = #selector(changeLanguage(_:))
        languagePicker.widthAnchor.constraint(equalToConstant: 190).isActive = true
        let langRow = stack([text(L10n.tr("界面语言 / Language", "Language / 界面语言"), size: 13, weight: .medium), NSView(), languagePicker], spacing: 12)
        let aboutHeading = text(L10n.tr("随指而行 · Sail-Pointer", "Sail-Pointer · 随指而行"), size: 25, weight: .semibold)
        let aboutVer = text(L10n.tr("版本 \(version)（Build \(buildNumber)）· macOS 13.0+ · 本地离线运行", "Version \(version) (Build \(buildNumber)) · macOS 13.0+ · Offline Local Build"), size: 13)
        aboutVer.textColor = .secondaryLabelColor
        let aboutMotto = text(L10n.tr("航道 Tao.S · 顺风轻舵，自然而为。", "Tao.S (航道) · Light on the helm, moving with the wind."), size: 14, weight: .medium)
        let aboutLicense = text(L10n.tr(
            "开源协议与素材边界：源代码、构建脚本及四款内置角色／预览海浪素材采用 Apache License 2.0（Copyright 2026 Tao-of-Sailing）。Tao.S 品牌名称、双帆标志、篆印及签字落款保留版权。",
            "License & Provenance: Source code, build scripts, and built-in character/wave artwork are licensed under Apache-2.0 (Copyright 2026 Tao-of-Sailing). Tao.S brand marks, seal, and signatures retain All Rights Reserved copyright."
        ), size: 12)
        let aboutCompanions = text(L10n.tr(
            "内置伙伴：船长阿渡、肥鱼鲸鲸、小白喵喵、鼠鼠布丁，搭配皮肤工坊 DIY 单图／12 姿势图集。菜单栏帆形图标由原生 AppKit 代码绘制；本地构建采用 ad-hoc 签名（未经 Apple 公证），详细实测边界与第三方声明见仓库 docs/。",
            "Built-in companions: Captain A'du, Chubby Whale, Snowball Cat, and Pudding Hamster, plus DIY Skin Workshop (single PNG & 12-pose sheets). Local builds use ad-hoc signing (not notarized); see repository LICENSE, ASSET_PROVENANCE.md, and THIRD_PARTY_NOTICES.md."
        ), size: 12)
        aboutCompanions.textColor = .secondaryLabelColor
        let repoBtn = NSButton(title: L10n.tr("项目仓库 · Sail-Pointer ↗", "Repository · Sail-Pointer ↗"), target: self, action: #selector(openRepo))
        let issuesBtn = NSButton(title: L10n.tr("问题反馈 · Issues ↗", "Feedback · Issues ↗"), target: self, action: #selector(openIssues))
        let profileBtn = NSButton(title: "Tao-of-Sailing ↗", target: self, action: #selector(openProfile))
        for b in [repoBtn, issuesBtn, profileBtn] { b.bezelStyle = .rounded }
        let aboutLinks = stack([repoBtn, issuesBtn, profileBtn], spacing: 10)
        for view in [aboutHeading, aboutVer, aboutMotto, NSBox.separator(), langRow, NSBox.separator(), aboutLicense, aboutCompanions, aboutLinks] {
            about.addArrangedSubview(view)
            view.widthAnchor.constraint(equalTo: about.widthAnchor).isActive = true
        }
        root.addSubview(about); about.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([about.leadingAnchor.constraint(equalTo: sidebar.trailingAnchor, constant: 30),
            about.trailingAnchor.constraint(equalTo: root.trailingAnchor, constant: -30), about.topAnchor.constraint(equalTo: root.topAnchor, constant: 34)])
        showPage(0); sync(app.settings)
    }
    private func add(_ view: NSView) {
        effects.addArrangedSubview(view)
        view.translatesAutoresizingMaskIntoConstraints = false
        view.widthAnchor.constraint(equalTo: effects.widthAnchor, constant: -52).isActive = true
    }
    private func switchRow(_ title: String, detail: String?, symbol: String, control: NSSwitch, selector: Selector) -> NSStackView {
        let labels = stack([text(title, size: 15, weight: .medium)], vertical: true, spacing: 4)
        if let detail { let hint = text(detail, size: 11); hint.textColor = .secondaryLabelColor; labels.addArrangedSubview(hint) }
        control.target = self; control.action = selector; control.setAccessibilityLabel(title)
        let icon = NSImageView(image: NSImage(systemSymbolName: symbol, accessibilityDescription: nil) ?? NSImage())
        icon.contentTintColor = Brand.color(0x193C53, 0xE1EFF7)
        icon.widthAnchor.constraint(equalToConstant: 22).isActive = true
        icon.heightAnchor.constraint(equalToConstant: 22).isActive = true
        let row = stack([icon, labels, NSView(), control], spacing: 14)
        return row
    }
    func rebuildSkins() {
        for view in skinArea.arrangedSubviews { skinArea.removeArrangedSubview(view); view.removeFromSuperview() }
        for view in extraSkins.arrangedSubviews { extraSkins.removeArrangedSubview(view); view.removeFromSuperview() }
        let library = app.settings.library
        cards = ([SkinStyle.none.reference] + library.references).map { SkinCard(reference: $0, app: app) }
        let byID = Dictionary(uniqueKeysWithValues: cards.map { ($0.reference, $0) })
        primaryCards = ([SkinStyle.none.reference] + library.pinned).compactMap { byID[$0] }
        func row(_ views: [NSView], parent: NSStackView) {
            var views = views
            while views.count < 3 { views.append(NSView()) }
            let line = stack(views, spacing: 10); line.distribution = .fillEqually
            line.heightAnchor.constraint(equalToConstant: 138).isActive = true
            parent.addArrangedSubview(line)
            line.widthAnchor.constraint(equalTo: parent.widthAnchor).isActive = true
        }
        row(primaryCards, parent: skinArea)
        diyCard = SkinCard(reference: "action:diy", app: app)
        let fullOrder = SkinStyle.displayOrder.dropFirst().map(\.reference) + library.skins.map(\.reference) + ["action:diy"]
        let extras = fullOrder.filter { !library.pinned.contains($0) }.compactMap { $0 == "action:diy" ? diyCard : byID[$0] }
        for start in stride(from: 0, to: extras.count, by: 3) { row(Array(extras[start..<min(start + 3, extras.count)]), parent: extraSkins) }
        skinArea.addArrangedSubview(extraSkins)
        extraSkins.widthAnchor.constraint(equalTo: skinArea.widthAnchor).isActive = true
        extraSkins.isHidden = !expanded
        libraryRevision = library.revision
        if root.window != nil {
            root.layoutSubtreeIfNeeded()
            let top = effects.isFlipped ? 0 : max(0, effects.bounds.height - scroll.contentView.bounds.height)
            scroll.contentView.scroll(to: NSPoint(x: 0, y: top))
            scroll.reflectScrolledClipView(scroll.contentView)
        }
    }
    func setExpanded(_ value: Bool) {
        expanded = value; extraSkins.isHidden = !value
        more.title = value ? L10n.tr("收起皮肤 ⌃", "Collapse ⌃") : L10n.tr("更多皮肤 ⌄", "More Skins ⌄"); more.needsDisplay = true
        more.setAccessibilityValue(value ? L10n.tr("已展开", "Expanded") : L10n.tr("已折叠", "Collapsed"))
        root.layoutSubtreeIfNeeded()
        let top = effects.isFlipped ? 0 : max(0, effects.bounds.height - scroll.contentView.bounds.height)
        scroll.contentView.scroll(to: NSPoint(x: 0, y: top))
        scroll.reflectScrolledClipView(scroll.contentView)
    }
    @objc private func toggleSkins() { setExpanded(!expanded) }
    func sync(_ settings: Settings) {
        if libraryRevision != settings.library.revision { rebuildSkins() }
        for card in cards { card.state = card.reference == settings.selectedReference ? .on : .off; card.needsDisplay = true }
        let activeName = L10n.libraryTitle(settings.library, reference: settings.selectedReference)
        currentSkin.stringValue = L10n.tr("当前：\(activeName)", "Active: \(activeName)")
        currentSkin.toolTip = currentSkin.stringValue
        currentSkin.isHidden = primaryCards.contains { $0.reference == settings.selectedReference }
        more.title = expanded ? L10n.tr("收起皮肤 ⌃", "Collapse ⌃") : L10n.tr("更多皮肤 ⌄", "More Skins ⌄"); more.needsDisplay = true
        pause.title = settings.enabled ? L10n.tr("暂停效果", "Pause Effects") : L10n.tr("恢复效果", "Resume Effects")
        focus.state = settings.focus ? .on : .off
        ripples.state = settings.ripples ? .on : .off
        modifiers.state = settings.modifierEffects ? .on : .off
        let summary = L10n.bindingsSummary(settings.modifierBindings)
        bindingSummary.stringValue = summary.isEmpty ? L10n.tr("所有特效均未绑定", "All effects unbound") : summary
        bindingSummary.toolTip = bindingSummary.stringValue
        for (index, picker) in bindingPickers.enumerated() {
            let selected = settings.modifierBindings.keys[index]
            picker.selectItem(withTag: selected)
            for item in picker.itemArray {
                item.isEnabled = item.tag == 0 || item.tag == selected || !settings.modifierBindings.keys.contains(item.tag)
            }
        }
        palette.selectItem(at: settings.palette)
        let langIdx = AppLanguage.allCases.firstIndex(of: L10n.preference) ?? 0
        languagePicker.selectItem(at: langIdx)
        diameter.doubleValue = settings.diameter; opacity.doubleValue = settings.opacity
        sizeValue.stringValue = "\(Int(settings.diameter)) pt"
        opacityValue.stringValue = "\(Int((settings.opacity * 100).rounded()))%"
        preview.needsDisplay = true
    }
    func showPage(_ index: Int) {
        currentPage = index
        scroll.isHidden = index != 0; about.isHidden = index == 0
        for b in nav {
            b.state = b.tag == index ? .on : .off
            b.needsDisplay = true
        }
    }
    @objc private func navigate(_ sender: NSButton) { showPage(sender.tag) }
    @objc private func openProfile() { NSWorkspace.shared.open(URL(string: "https://github.com/Tao-of-Sailing")!) }
    @objc private func openRepo() { NSWorkspace.shared.open(URL(string: "https://github.com/Tao-of-Sailing/Sail-Pointer")!) }
    @objc private func openIssues() { NSWorkspace.shared.open(URL(string: "https://github.com/Tao-of-Sailing/Sail-Pointer/issues")!) }
    @objc private func changeLanguage(_ sender: NSPopUpButton) {
        let index = sender.indexOfSelectedItem
        guard AppLanguage.allCases.indices.contains(index) else { return }
        app.changeLanguage(AppLanguage.allCases[index])
    }
    @objc private func changeFocus() { app.toggleFocus() }
    @objc private func changeRipples() { app.toggleRipples() }
    @objc private func changeModifiers() { app.toggleModifierEffects() }
    @objc private func toggleBindings() {
        bindingArea.isHidden.toggle()
        configureModifiers.title = bindingArea.isHidden ? L10n.tr("配置按键…", "Configure…") : L10n.tr("收起配置 ⌃", "Hide Keys ⌃")
        configureModifiers.setAccessibilityValue(bindingArea.isHidden ? L10n.tr("已折叠", "Collapsed") : L10n.tr("已展开", "Expanded"))
        configureModifiers.needsDisplay = true
    }
    @objc private func changeBinding(_ sender: NSPopUpButton) {
        guard let key = sender.selectedItem?.tag else { return }
        app.settings.modifierBindings.set(key, for: PointerEffect.assignable[sender.tag])
        app.refresh()
    }
}

extension NSBox {
    static func separator() -> NSBox { let box = NSBox(); box.boxType = .separator; return box }
}
