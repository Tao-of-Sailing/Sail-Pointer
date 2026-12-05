import AppKit
import Carbon
import ImageIO
import os

struct Palette {
    let name: String
    let color: NSColor
    static let all = [
        Palette(name: "琥珀", color: NSColor(srgbRed: 1, green: 0.65, blue: 0.05, alpha: 1)),
        Palette(name: "青绿", color: NSColor(srgbRed: 0.02, green: 0.69, blue: 0.65, alpha: 1)),
        Palette(name: "洋红", color: NSColor(srgbRed: 0.91, green: 0.20, blue: 0.52, alpha: 1))
    ]
}

final class Settings {
    let defaults: UserDefaults
    let library: SkinLibrary
    var skinNotice: String?
    var customSkinID: String? { didSet { defaults.set(customSkinID, forKey: "customSkinID") } }
    var selectedReference: String { skin == .custom ? "custom:\(customSkinID ?? "")" : skin.reference }
    var skinTitle: String { library.title(selectedReference) }
    func choose(_ reference: String) throws {
        if let builtin = SkinStyle.builtin(reference) { skin = builtin; return }
        guard let entry = library.skin(reference), library.images(reference) != nil else {
            throw SkinLibraryError(message: "皮肤素材无法读取，请在管理窗口中替换素材。")
        }
        customSkinID = entry.id; skin = .custom
    }
    var enabled = true
    var focus: Bool { didSet { defaults.set(focus, forKey: "focus") } }
    var modifierEffects: Bool { didSet { defaults.set(modifierEffects, forKey: "modifierEffects") } }
    var modifierBindings: ModifierBindings { didSet { defaults.set(modifierBindings.keys, forKey: "modifierBindings") } }
    func effect(for flags: NSEvent.ModifierFlags) -> PointerEffect {
        modifierEffects ? modifierBindings.effect(for: flags) : .none
    }
    var skin: SkinStyle { didSet { defaults.set(skin.rawValue, forKey: "skinStyle") } }
    var ripples: Bool { didSet { defaults.set(ripples, forKey: "ripples") } }
    var diameter: Double { didSet { defaults.set(diameter, forKey: "diameter") } }
    var opacity: Double { didSet { defaults.set(opacity, forKey: "opacity") } }
    var palette: Int { didSet { defaults.set(palette, forKey: "palette") } }
    var color: NSColor { Palette.all[palette].color }
    static func migratePreferences(_ defaults: UserDefaults, domain: String, from legacyDomains: [String]) {
        guard defaults.persistentDomain(forName: domain) == nil else { return }
        for legacy in legacyDomains where legacy != domain {
            guard let previous = defaults.persistentDomain(forName: legacy) else { continue }
            defaults.setPersistentDomain(previous, forName: domain)
            break
        }
    }
    init(defaults: UserDefaults = .standard, library: SkinLibrary = SkinLibrary()) {
        self.defaults = defaults
        self.library = library
        if defaults === UserDefaults.standard, let identifier = Bundle.main.bundleIdentifier {
            Self.migratePreferences(defaults, domain: identifier,
                from: ["local.wwm.WhalePointerApp", "local.wwm.WhalePointer", "local.wwm.PresenterPointer"])
        }
        customSkinID = defaults.string(forKey: "customSkinID")
        defaults.register(defaults: ["focus": true, "modifierEffects": true, "whale": true, "ripples": true, "diameter": 72.0, "opacity": 0.18, "palette": 0])
        focus = defaults.bool(forKey: "focus")
        modifierEffects = defaults.bool(forKey: "modifierEffects")
        modifierBindings = ModifierBindings(stored: defaults.array(forKey: "modifierBindings") as? [Int])
        let savedSkin = defaults.object(forKey: "skinStyle") as? Int
        skin = savedSkin.flatMap(SkinStyle.init(rawValue:)) ?? (defaults.bool(forKey: "whale") ? .whale : .none)
        ripples = defaults.bool(forKey: "ripples")
        diameter = min(140, max(40, defaults.double(forKey: "diameter")))
        opacity = min(0.40, max(0.05, defaults.double(forKey: "opacity")))
        palette = min(Palette.all.count - 1, max(0, defaults.integer(forKey: "palette")))
        if skin == .custom && library.images("custom:\(customSkinID ?? "")") == nil {
            skin = .none
            defaults.set(SkinStyle.none.rawValue, forKey: "skinStyle")
            skinNotice = library.loadError ?? "上次选择的皮肤素材无法读取，已切换为无皮肤。请在管理皮肤中替换素材。"
        }
    }
}

func isMenuBarFrame(_ frame: NSRect, screens: [NSRect]) -> Bool {
    frame.width > 0 && frame.height > 0 && screens.contains {
        $0.contains(frame) && abs(frame.maxY - $0.maxY) <= 1
    }
}

enum WhaleSkin {
    static let atlas: NSImage? = {
        guard let url = Bundle.main.url(forResource: "whale-atlas-v1", withExtension: "png"),
              let image = NSImage(contentsOf: url) else { return nil }
        image.size = NSSize(width: 1536, height: 1024)
        return image
    }()
    static func frame(at point: NSPoint, in bounds: NSRect) -> NSRect {
        let x = point.x + 112 > bounds.maxX ? point.x - 94 : point.x + 18
        let centerY = min(max(point.y - 30, bounds.minY + 72), bounds.maxY - 72)
        return NSRect(x: x, y: centerY - 38, width: 76, height: 76)
    }
    static func draw(at point: NSPoint, in bounds: NSRect, clicked: Bool, swimming: Swimming = Swimming(), pose: WhalePose = WhalePose()) {
        let source = NSRect(x: clicked ? 512 : 0, y: 512, width: 512, height: 512)
        let frame = frame(at: point, in: bounds)
        guard swimming.isActive || pose.tail != 0 || pose.blink > 0 else {
            atlas?.draw(in: frame, from: source, operation: .sourceOver, fraction: 1)
            return
        }
        NSGraphicsContext.saveGraphicsState()
        // Leave room for the selected jump and bubbles without enlarging the fish.
        NSBezierPath(rect: frame.insetBy(dx: -18, dy: -34)).addClip()
        let strength = swimming.strength
        let facing = pose.mirror >= 0 ? 1.0 : -1.0
        let bubbleStrength = swimming.isActive ? strength : pose.bubbles
        for i in 0..<(swimming.isActive ? 3 : 4) {
            let progress = (swimming.isActive ? swimming.phase / (2 * .pi) + Double(i) / 3 : pose.bubblePhase + Double(i) * 0.24).truncatingRemainder(dividingBy: 1)
            let x = swimming.isActive ? frame.midX + facing * (33 - progress * 9) : frame.midX - facing * (24 + progress * 12)
            let y = swimming.isActive ? frame.midY - swimming.direction * (10 + progress * 20) : frame.midY + 5 + progress * 42
            let radius = swimming.isActive ? 1 + progress * 1.5 : (2 + progress * 3.5) * bubbleStrength
            NSColor(srgbRed: 0.25, green: 0.6, blue: 1, alpha: bubbleStrength * (1 - progress) * 0.75).setFill()
            NSBezierPath(ovalIn: NSRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)).fill()
        }
        let wave = sin(swimming.isActive ? swimming.phase : pose.phase)
        let tailAmplitude = swimming.isActive ? strength * 4 : pose.tail
        NSGraphicsContext.saveGraphicsState()
        let transform = NSAffineTransform()
        transform.translateX(by: frame.midX, yBy: frame.midY + (swimming.isActive ? swimming.direction * strength * wave * 2 : pose.bob))
        transform.rotate(byDegrees: swimming.isActive ? swimming.lean * facing : pose.angle)
        transform.scaleX(by: pose.mirror * pose.stretchX * (1 + 0.025 * strength * wave),
                         yBy: pose.stretchY * (1 - 0.035 * strength * wave))
        transform.concat()
        // Deform the tail more than the head while reusing the original transparent sprite.
        for i in 0..<32 {
            let u = (Double(i) + 0.5) / 32
            let tail = pow(max(0, (u - 0.55) / 0.45), 1.5)
            // Overlap source pixels to prevent antialiased seams between moving slices.
            let start = Double(max(0, i * 16 - 4))
            let width = Double(min(512, (i + 1) * 16 + 4)) - start
            let destination = NSRect(x: -38 + start * 76 / 512,
                                     y: -38 + wave * tailAmplitude * tail,
                                     width: width * 76 / 512, height: 76)
            atlas?.draw(in: destination,
                        from: NSRect(x: source.minX + start, y: source.minY, width: width, height: 512),
                        operation: .sourceOver, fraction: 1)
        }
        if pose.blink > 0.01 && !clicked && !swimming.isActive {
            // Cover only the eye with nearby skin, then squash the eye into a closed lid.
            let scale = 76.0 / 512
            atlas?.draw(in: NSRect(x: -38 + 162 * scale, y: -38 + 233 * scale, width: 46 * scale, height: 46 * scale),
                        from: NSRect(x: source.minX + 212, y: source.minY + 233, width: 46, height: 46),
                        operation: .sourceOver, fraction: 1)
            let height = max(0.6, 4.8 * (1 - pose.blink))
            NSColor(srgbRed: 0.06, green: 0.09, blue: 0.24, alpha: 1).setFill()
            NSBezierPath(ovalIn: NSRect(x: -12.9, y: -height / 2, width: 4.8, height: height)).fill()
            NSColor.white.withAlphaComponent(1 - pose.blink).setFill()
            NSBezierPath(ovalIn: NSRect(x: -11.8, y: height * 0.1, width: 1.2, height: height * 0.26)).fill()
        }
        NSGraphicsContext.restoreGraphicsState()
        if pose.sleep > 0.01 && !swimming.isActive {
            let attributes: [NSAttributedString.Key: Any] = [
                .font: NSFont.systemFont(ofSize: 14),
                .foregroundColor: NSColor.labelColor.withAlphaComponent(0.7 * pose.sleep)]
            "Z".draw(at: NSPoint(x: frame.midX + facing * 28, y: frame.midY + 15), withAttributes: attributes)
            "z".draw(at: NSPoint(x: frame.midX + facing * 37, y: frame.midY + 28), withAttributes: attributes)
        }
        if pose.splash > 0.01 && !swimming.isActive {
            NSColor(srgbRed: 0.25, green: 0.6, blue: 1, alpha: pose.splash).setStroke()
            let splash = NSBezierPath()
            splash.lineWidth = 1.8
            for i in 0..<3 {
                splash.move(to: NSPoint(x: frame.midX + facing * Double(25 + i * 6), y: frame.midY + 24))
                splash.line(to: NSPoint(x: frame.midX + facing * Double(27 + i * 8), y: frame.midY + Double(30 + i * 3)))
            }
            splash.stroke()
        }
        NSGraphicsContext.restoreGraphicsState()
    }
}

func drawHotspot(at point: NSPoint) {
    // The empty center is the actual click location, including the Word I-beam.
    let ring = NSBezierPath(ovalIn: NSRect(x: point.x - 6, y: point.y - 6, width: 12, height: 12))
    NSColor.white.setStroke()
    ring.lineWidth = 4
    ring.stroke()
    NSColor.black.setStroke()
    ring.lineWidth = 1.5
    ring.stroke()
    let ticks = NSBezierPath()
    ticks.move(to: NSPoint(x: point.x - 16, y: point.y))
    ticks.line(to: NSPoint(x: point.x - 10, y: point.y))
    ticks.move(to: NSPoint(x: point.x, y: point.y + 10))
    ticks.line(to: NSPoint(x: point.x, y: point.y + 16))
    NSColor.white.setStroke()
    ticks.lineWidth = 4
    ticks.stroke()
    NSColor.black.setStroke()
    ticks.lineWidth = 1.5
    ticks.stroke()
}

struct Ripple {
    let location: NSPoint
    let start: TimeInterval
    let right: Bool
    static let duration: TimeInterval = 0.48
    func progress(at time: TimeInterval) -> Double { min(1, max(0, (time - start) / Self.duration)) }
}

struct TrailSegment {
    let from: NSPoint
    let to: NSPoint
    let start: TimeInterval
    let effect: PointerEffect
    var duration: TimeInterval { effect == .highlighter ? 1.4 : 0.7 }
    func alpha(at time: TimeInterval) -> CGFloat { max(0, min(1, 1 - (time - start) / duration)) }
}

func drawHalo(at point: NSPoint, settings: Settings) {
    let radius = settings.diameter / 2
    let rect = NSRect(x: point.x - radius, y: point.y - radius, width: radius * 2, height: radius * 2)
    let fill = NSBezierPath(ovalIn: rect)
    // Keep the pointer hotspot and nearby text unobscured.
    fill.appendOval(in: NSRect(x: point.x - 9, y: point.y - 9, width: 18, height: 18))
    fill.windingRule = .evenOdd
    settings.color.withAlphaComponent(settings.opacity).setFill()
    fill.fill()
    let edge = NSBezierPath(ovalIn: rect.insetBy(dx: 1, dy: 1))
    NSColor.black.withAlphaComponent(0.32).setStroke()
    edge.lineWidth = 3
    edge.stroke()
    settings.color.withAlphaComponent(0.95).setStroke()
    edge.lineWidth = 1.5
    edge.stroke()
}

struct SkinFrame {
    var whale = WhalePose()
    var captain = CaptainPose()
    var whiteCat = WhiteCatPose()
    var hamster = HamsterPose()
    var swimming = Swimming()
    var customImages: [NSImage] = []
    var customMode = CustomSkinMode.single

    func draw(_ skin: SkinStyle, at point: NSPoint, in bounds: NSRect, clickRemaining: Double) {
        switch skin {
        case .none: break
        case .whale: WhaleSkin.draw(at: point, in: bounds, clicked: clickRemaining > 0, swimming: swimming, pose: whale)
        case .captain: CaptainSkin.draw(at: point, in: bounds, pose: captain, clickRemaining: clickRemaining)
        case .whiteCat: WhiteCatSkin.draw(at: point, in: bounds, pose: whiteCat, clickRemaining: clickRemaining)
        case .hamster: HamsterSkin.draw(at: point, in: bounds, pose: hamster, clickRemaining: clickRemaining)
        case .custom: CustomSkinRenderer.draw(at: point, in: bounds, pose: whiteCat, images: customImages, mode: customMode, clickRemaining: clickRemaining)
        }
    }
}

final class OverlayView: NSView {
    let settings: Settings
    var point: NSPoint?
    var ripples: [Ripple] = []
    var clickedUntil: TimeInterval = 0
    var effect = PointerEffect.none
    var trail: [TrailSegment] = []
    var skinFrame = SkinFrame()
    init(frame: NSRect, settings: Settings) { self.settings = settings; super.init(frame: frame) }
    required init?(coder: NSCoder) { fatalError("init(coder:) is unavailable") }
    override var isOpaque: Bool { false }
    override func draw(_ dirtyRect: NSRect) {
        NSColor.clear.setFill()
        dirtyRect.fill(using: .copy)
        drawContent()
    }
    func drawContent() {
        guard settings.enabled else { return }
        let now = ProcessInfo.processInfo.systemUptime
        if effect == .spotlight {
            let shade = NSBezierPath(rect: bounds)
            if let point {
                shade.appendOval(in: NSRect(x: point.x - 86, y: point.y - 86, width: 172, height: 172))
            }
            shade.windingRule = .evenOdd
            NSColor.black.withAlphaComponent(0.45).setFill()
            shade.fill()
        }
        for segment in trail {
            let line = NSBezierPath()
            line.move(to: segment.from)
            line.line(to: segment.to)
            line.lineCapStyle = .round
            let highlighter = segment.effect == .highlighter
            let color = highlighter ? NSColor(srgbRed: 1, green: 0.82, blue: 0, alpha: 1) : .systemRed
            color.withAlphaComponent(segment.alpha(at: now) * (highlighter ? 0.38 : 0.95)).setStroke()
            line.lineWidth = highlighter ? 22 : 4
            line.stroke()
        }
        if let point {
            if settings.focus { drawHalo(at: point, settings: settings) }
            skinFrame.draw(settings.skin, at: point, in: bounds, clickRemaining: clickedUntil - now)
            if settings.focus { drawHotspot(at: point) }
            if effect == .laser {
                NSColor.systemRed.setFill()
                NSBezierPath(ovalIn: NSRect(x: point.x - 3, y: point.y - 3, width: 6, height: 6)).fill()
            }
        }
        for ripple in ripples {
            let progress = ripple.progress(at: now)
            let radius = 10 + (settings.diameter * 0.7) * (1 - pow(1 - progress, 2))
            let ring = NSBezierPath(ovalIn: NSRect(x: ripple.location.x - radius, y: ripple.location.y - radius,
                                                 width: radius * 2, height: radius * 2))
            let color = ripple.right ? NSColor.systemPink : settings.color
            color.withAlphaComponent(1 - progress).setStroke()
            ring.lineWidth = 4 * (1 - progress) + 1
            ring.stroke()
        }
    }
}

final class Overlay {
    let panel: NSPanel
    let view: OverlayView
    init(screen: NSScreen, settings: Settings) {
        panel = NSPanel(contentRect: screen.frame, styleMask: [.borderless, .nonactivatingPanel],
                        backing: .buffered, defer: false)
        panel.setFrame(screen.frame, display: false)
        panel.backgroundColor = .clear
        panel.isOpaque = false
        panel.hasShadow = false
        panel.ignoresMouseEvents = true
        panel.hidesOnDeactivate = false
        panel.level = NSWindow.Level(rawValue: NSWindow.Level.statusBar.rawValue + 1)
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle, .stationary]
        panel.isReleasedWhenClosed = false
        view = OverlayView(frame: NSRect(origin: .zero, size: screen.frame.size), settings: settings)
        panel.contentView = view
        panel.orderFrontRegardless()
    }
    func local(_ p: NSPoint) -> NSPoint { NSPoint(x: p.x - panel.frame.minX, y: p.y - panel.frame.minY) }
    func invalidate(around point: NSPoint, radius: Double) {
        view.setNeedsDisplay(NSRect(x: point.x - radius, y: point.y - radius, width: radius * 2, height: radius * 2))
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate, NSWindowDelegate {
    let settings: Settings
    init(settings: Settings = Settings()) { self.settings = settings; super.init() }
    var overlays: [Overlay] = []
    var timer: Timer?
    var monitors: [Any] = []
    var statusItem: NSStatusItem!
    var toggleItem: NSMenuItem!
    var focusItem: NSMenuItem!
    var skinMenu = NSMenu(title: L10n.tr("皮肤样式", "Skin Style"))
    var ripplesItem: NSMenuItem!
    var effectsItem: NSMenuItem!
    var skinWorkshop: SkinWorkshop?
    var menuLibraryRevision = -1
    var settingsPanel: SettingsPanel?
    var window: NSWindow?
    var preview: Preview?
    var hotKey: EventHotKeyRef?
    var lastPoint: NSPoint?
    var hotKeyHandler: EventHandlerRef?
    var observedClicks = 0
    var observedMoves = 0
    var toggleCount = 0
    var swimming = Swimming()
    var life = WhaleLife()
    var captainLife = CaptainLife()
    var whiteCatLife = WhiteCatLife()
    var hamsterLife = HamsterLife()
    var lastSkinDraw: Double = 0
    var scrollUpCount = 0
    var scrollDownCount = 0

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        NSApp.applicationIconImage = Brand.icon
        configureMainMenu()
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        // Assign the stable menu identity before requesting visibility.
        statusItem.autosaveName = "WhalePointer.MenuBar"
        statusItem.behavior = []
        statusItem.isVisible = true
        statusItem.button?.image = Brand.menuIcon
        statusItem.button?.setAccessibilityLabel(L10n.tr("随指而行菜单", "Sail-Pointer Menu"))
        let menu = makeMenu()
        statusItem.menu = menu
        syncMenu()
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            let frame = self.statusItem.button?.window?.frame ?? .zero
            Logger(subsystem: Bundle.main.bundleIdentifier!, category: "MenuBar").notice(
                "Menu status: inMenuBar=\(isMenuBarFrame(frame, screens: NSScreen.screens.map(\.frame)), privacy: .public), policy=\(NSApp.activationPolicy().rawValue, privacy: .public), frame=\(String(describing: frame), privacy: .public)")
        }
        rebuildOverlays()
        NotificationCenter.default.addObserver(self, selector: #selector(rebuildOverlays),
                                               name: NSApplication.didChangeScreenParametersNotification, object: nil)
        let mask: NSEvent.EventTypeMask = [.leftMouseDown, .rightMouseDown, .scrollWheel]
        if let monitor = NSEvent.addGlobalMonitorForEvents(matching: mask, handler: { [weak self] event in
            self?.handleMouseEvent(event)
        }) { monitors.append(monitor) }
        if let monitor = NSEvent.addLocalMonitorForEvents(matching: mask, handler: { [weak self] event in
            self?.handleMouseEvent(event)
            return event
        }) { monitors.append(monitor) }
        timer = Timer(timeInterval: 1.0 / 60, repeats: true) { [weak self] _ in self?.tick() }
        timer?.tolerance = 0.004
        RunLoop.main.add(timer!, forMode: .common)
        registerHotKey()
        if !CommandLine.arguments.contains("--background") { showSettings() }
        if let notice = settings.skinNotice {
            DispatchQueue.main.async { self.presentSkinError(SkinLibraryError(message: notice)) }
        }
        if let i = CommandLine.arguments.firstIndex(of: "--window-test"), i + 1 < CommandLine.arguments.count {
            runWindowTest(output: URL(fileURLWithPath: CommandLine.arguments[i + 1]))
        }
        if let i = CommandLine.arguments.firstIndex(of: "--smoke-test"), i + 1 < CommandLine.arguments.count,
           let seconds = Double(CommandLine.arguments[i + 1]) {
            DispatchQueue.main.asyncAfter(deadline: .now() + seconds) {
                print("SMOKE PASS: screens=\(self.overlays.count), overlays=\(self.overlays.allSatisfy { $0.panel.ignoresMouseEvents }), timer=\(self.timer?.isValid == true), whaleAsset=\(WhaleSkin.atlas != nil), clickMonitors=\(self.monitors.count), hotkey=\(self.hotKey != nil), moves=\(self.observedMoves), clicks=\(self.observedClicks), toggles=\(self.toggleCount)")
                print("MENU: visible=\(self.statusItem.isVisible), image=\(self.statusItem.button?.image != nil), items=\(self.statusItem.menu?.items.count ?? 0), frame=\(String(describing: self.statusItem.button?.window?.frame))")
                print("SCROLL: up=\(self.scrollUpCount), down=\(self.scrollDownCount), active=\(self.swimming.isActive)")
                print("LIFE: focus=\(self.settings.focus), whale=\(self.settings.skin == .whale), facing=\(self.life.facing), idle=\(String(describing: self.life.idleAction))")
                NSApp.terminate(nil)
            }
        }
    }
    func configureMainMenu() {
        let main = NSMenu()
        let application = NSMenu(title: Brand.name)
        let applicationItem = NSMenuItem(title: Brand.name, action: nil, keyEquivalent: "")
        applicationItem.submenu = application
        main.addItem(applicationItem)
        let quit = item(L10n.tr("退出随指而行", "Quit Sail-Pointer"), #selector(quit), application)
        quit.keyEquivalent = "q"
        quit.keyEquivalentModifierMask = .command
        let file = NSMenu(title: L10n.tr("文件", "File"))
        let fileItem = NSMenuItem(title: L10n.tr("文件", "File"), action: nil, keyEquivalent: "")
        fileItem.submenu = file
        main.addItem(fileItem)
        let close = NSMenuItem(title: L10n.tr("关闭窗口", "Close Window"), action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w")
        close.keyEquivalentModifierMask = .command
        file.addItem(close)
        NSApp.mainMenu = main
    }
    func makeMenu() -> NSMenu {
        let menu = NSMenu()
        menu.delegate = self
        let title = NSMenuItem(title: L10n.tr("随指而行  ·  Tao.S", "Sail-Pointer  ·  Tao.S"), action: nil, keyEquivalent: "")
        menu.addItem(title)
        menu.addItem(.separator())
        toggleItem = item(L10n.tr("暂停鼠标效果", "Pause Effects"), #selector(toggle), menu)
        focusItem = item(L10n.tr("显示指针聚焦", "Pointer Focus"), #selector(toggleFocus), menu)
        skinMenu.title = L10n.tr("皮肤样式", "Companion Skin")
        let skins = NSMenuItem(title: skinMenu.title, action: nil, keyEquivalent: "")
        menu.addItem(skins)
        skins.submenu = skinMenu
        rebuildSkinMenu()
        ripplesItem = item(L10n.tr("点击波纹", "Click Ripples"), #selector(toggleRipples), menu)
        effectsItem = item(L10n.tr("修饰键特效", "Modifier Effects"), #selector(toggleModifierEffects), menu)
        menu.addItem(.separator())
        item(L10n.tr("外观与设置…", "Appearance & Settings…"), #selector(showSettings), menu)
        item(L10n.tr("管理皮肤…", "Skin Workshop…"), #selector(showWorkshop), menu)
        item(L10n.tr("放大 / 改色系统指针…", "System Pointer Settings…"), #selector(openPointerSettings), menu)
        menu.addItem(.separator())
        let quit = item(L10n.tr("退出随指而行", "Quit Sail-Pointer"), #selector(quit), menu)
        quit.keyEquivalent = "q"
        quit.keyEquivalentModifierMask = .command
        return menu
    }
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        statusItem.isVisible = true
        showSettings()
        return true
    }
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { false }
    func presentSettingsWindow(_ window: NSWindow) {
        window.delegate = self
        if NSApp.activationPolicy() != .regular { NSApp.setActivationPolicy(.regular) }
        if window.isMiniaturized { window.deminiaturize(nil) }
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        statusItem?.isVisible = true
    }
    func windowWillClose(_ notification: Notification) {
        guard let closing = notification.object as? NSWindow else { return }
        let remaining = [window, skinWorkshop?.window].compactMap { $0 }
            .contains { $0 !== closing && ($0.isVisible || $0.isMiniaturized) }
        if !remaining { NSApp.setActivationPolicy(.accessory) }
        statusItem?.isVisible = true
    }
    func runWindowTest(output: URL) {
        let steps: [(String, NSApplication.ActivationPolicy, () -> Void)] = [
            ("settings-open", .regular, { self.showSettings() }),
            ("settings-minimized", .regular, { self.window?.miniaturize(nil) }),
            ("dock-reopen", .regular, { _ = self.applicationShouldHandleReopen(NSApp, hasVisibleWindows: true) }),
            ("both-open", .regular, { self.showWorkshop() }),
            ("main-closed-workshop-open", .regular, { self.window?.performClose(nil) }),
            ("all-closed", .accessory, { self.skinWorkshop?.window?.performClose(nil) }),
            ("settings-reopened", .regular, { self.showSettings() }),
            ("closed-again", .accessory, { self.window?.performClose(nil) })
        ]
        var results: [[String: Any]] = []
        func advance(_ index: Int) {
            guard steps.indices.contains(index) else {
                try! JSONSerialization.data(withJSONObject: results, options: [.prettyPrinted, .sortedKeys]).write(to: output)
                print("WINDOW PASS: open, minimize, restore, two windows, close, reopen; menu, timer and overlays survive")
                NSApp.terminate(nil)
                return
            }
            let (name, policy, action) = steps[index]
            action()
            DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                precondition(NSApp.activationPolicy() == policy, "Dock policy mismatch: \(name)")
                precondition(self.statusItem.isVisible && self.statusItem.button?.image != nil)
                let frame = self.statusItem.button!.window!.frame
                precondition(frame.height > 0 && frame.height <= 40 && self.statusItem.button!.window!.screen != nil)
                precondition(isMenuBarFrame(frame, screens: NSScreen.screens.map(\.frame)), "Menu item must occupy the actual menu bar, not an offscreen proxy")
                precondition(self.timer?.isValid == true && !self.overlays.isEmpty)
                precondition(self.overlays.allSatisfy { $0.panel.isVisible && $0.panel.ignoresMouseEvents })
                if name == "dock-reopen" { precondition(self.window!.isVisible && !self.window!.isMiniaturized) }
                if policy == .accessory {
                    precondition(self.window?.isVisible == false && self.skinWorkshop?.window?.isVisible == false)
                }
                results.append(["state": name, "policy": policy.rawValue, "menuFrame": NSStringFromRect(frame),
                    "settingsVisible": self.window?.isVisible ?? false, "workshopVisible": self.skinWorkshop?.window?.isVisible ?? false,
                    "minimized": self.window?.isMiniaturized ?? false, "timer": true, "overlays": true])
                advance(index + 1)
            }
        }
        DispatchQueue.main.async { advance(0) }
    }
    func menuWillOpen(_ menu: NSMenu) { syncMenu() }
    func rebuildSkinMenu() {
        skinMenu.removeAllItems()
        for style in SkinStyle.displayOrder {
            let entry = item(L10n.skinTitle(style), #selector(selectSkinFromMenu(_:)), skinMenu)
            entry.tag = style.rawValue; entry.representedObject = style.reference
        }
        if !settings.library.skins.isEmpty { skinMenu.addItem(.separator()) }
        for skin in settings.library.skins {
            let entry = item(skin.name, #selector(selectSkinFromMenu(_:)), skinMenu)
            entry.tag = SkinStyle.custom.rawValue; entry.representedObject = skin.reference
        }
        menuLibraryRevision = settings.library.revision
    }
    func syncMenu() {
        if menuLibraryRevision != settings.library.revision { rebuildSkinMenu() }
        toggleItem.title = settings.enabled ? L10n.tr("暂停鼠标效果", "Pause Effects") : L10n.tr("恢复鼠标效果", "Resume Effects")
        focusItem.state = settings.focus ? .on : .off
        for item in skinMenu.items {
            item.state = (item.representedObject as? String) == settings.selectedReference ? .on : .off
        }
        ripplesItem.state = settings.ripples ? .on : .off
        effectsItem.state = settings.modifierEffects ? .on : .off
        statusItem?.button?.image = Brand.menuIcon
        statusItem?.button?.toolTip = settings.enabled
            ? L10n.tr("随指而行 · 点击打开菜单 · 效果已开启", "Sail-Pointer · Click for menu · Active")
            : L10n.tr("随指而行 · 点击打开菜单 · 效果已暂停", "Sail-Pointer · Click for menu · Paused")
        settingsPanel?.sync(settings)
    }
    @objc func selectSkinFromMenu(_ sender: NSMenuItem) {
        if let reference = sender.representedObject as? String { selectSkin(reference: reference) }
    }
    @objc func selectSkinFromButton(_ sender: NSButton) {
        if let card = sender as? SkinCard { selectSkin(reference: card.reference) }
    }
    func selectSkin(reference: String) {
        do { try settings.choose(reference); resetSkinMotion(); refresh() }
        catch { presentSkinError(error) }
    }
    func presentSkinError(_ error: Error) {
        let alert = NSAlert(); alert.messageText = L10n.tr("皮肤操作未完成", "Skin Action Failed")
        alert.informativeText = L10n.errorMessage(error); alert.runModal()
    }
    func changeLanguage(_ language: AppLanguage) {
        settings.defaults.set(language.rawValue, forKey: "appLanguage")
        L10n.preference = language
        configureMainMenu()
        statusItem?.menu = makeMenu()
        statusItem?.button?.setAccessibilityLabel(L10n.tr("随指而行菜单", "Sail-Pointer Menu"))
        rebuildSkinMenu()
        if let window {
            let activePage = settingsPanel?.currentPage ?? 0
            let wasExpanded = settingsPanel?.expanded ?? false
            let panel = SettingsPanel(app: self)
            if wasExpanded { panel.setExpanded(true) }
            panel.showPage(activePage)
            settingsPanel = panel
            preview = panel.preview
            window.title = Brand.name
            window.contentView = panel.root
            window.initialFirstResponder = panel.nav.first
        }
        if let workshop = skinWorkshop {
            let wasVisible = workshop.window?.isVisible == true
            workshop.window?.close()
            skinWorkshop = nil
            if wasVisible { showWorkshop() }
        }
        refresh()
    }
    @objc func showWorkshop() {
        if skinWorkshop == nil {
            skinWorkshop = SkinWorkshop(settings: settings) { [weak self] reference in
                guard let self else { return }
                if let reference { self.selectSkin(reference: reference) }
                else {
                    if self.settings.skin == .custom && self.settings.library.skin(self.settings.selectedReference) == nil { self.settings.skin = .none }
                    self.resetSkinMotion(); self.refresh()
                }
            }
        }
        skinWorkshop?.reload()
        if let window = skinWorkshop?.window { presentSettingsWindow(window) }
    }
    @objc func toggleFocus() { settings.focus.toggle(); refresh() }
    @objc func toggleRipples() { settings.ripples.toggle(); refresh() }
    @objc func toggleModifierEffects() { settings.modifierEffects.toggle(); refresh() }
    @objc func openQuickMenu(_ sender: NSButton) {
        statusItem.menu?.popUp(positioning: nil, at: NSPoint(x: 0, y: sender.bounds.maxY), in: sender)
    }
    @discardableResult
    func item(_ title: String, _ action: Selector, _ menu: NSMenu) -> NSMenuItem {
        let item = NSMenuItem(title: title, action: action, keyEquivalent: "")
        item.target = self
        menu.addItem(item)
        return item
    }
    func registerHotKey() {
        var eventType = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        let context = Unmanaged.passUnretained(self).toOpaque()
        let installed = InstallEventHandler(GetApplicationEventTarget(), { _, _, pointer in
            guard let pointer else { return OSStatus(eventNotHandledErr) }
            let app = Unmanaged<AppDelegate>.fromOpaque(pointer).takeUnretainedValue()
            app.toggle()
            return noErr
        }, 1, &eventType, context, &hotKeyHandler)
        guard installed == noErr else { return }
        let keyID = EventHotKeyID(signature: OSType(0x50505452), id: 1)
        let registered = RegisterEventHotKey(UInt32(kVK_ANSI_H), UInt32(cmdKey | optionKey | shiftKey), keyID,
                                            GetApplicationEventTarget(), 0, &hotKey)
        if registered != noErr { hotKey = nil }
    }
    @objc func rebuildOverlays() {
        overlays.forEach { $0.panel.close() }
        overlays = NSScreen.screens.map { Overlay(screen: $0, settings: settings) }
        if !settings.enabled { overlays.forEach { $0.panel.orderOut(nil) } }
        lastPoint = nil
        tick()
    }
    func tick() {
        guard settings.enabled else { return }
        let point = NSEvent.mouseLocation
        let now = ProcessInfo.processInfo.systemUptime
        let animating = swimming.advance(to: now)
        var frame = SkinFrame()
        switch settings.skin {
        case .none: break
        case .whale:
            life.advance(point: point, at: now, scrolling: swimming.isActive)
            frame.whale = life.pose(at: now)
            frame.swimming = swimming
        case .captain:
            captainLife.advance(point: point, at: now, scrolling: swimming.isActive)
            frame.captain = captainLife.pose(at: now, swimming: swimming)
        case .hamster:
            hamsterLife.advance(point: point, at: now, scrolling: swimming.isActive)
            frame.hamster = hamsterLife.pose(at: now, swimming: swimming)
        case .whiteCat, .custom:
            whiteCatLife.advance(point: point, at: now, scrolling: swimming.isActive)
            frame.whiteCat = whiteCatLife.pose(at: now, swimming: swimming)
            if settings.skin == .custom {
                frame.customImages = settings.library.images(settings.selectedReference) ?? []
                frame.customMode = settings.library.skin(settings.selectedReference)?.mode ?? .single
            }
        }
        let frameDue = now - lastSkinDraw >= 1.0 / 30
        let drawSkin = settings.skin != .none && frameDue
        if frameDue {
            lastSkinDraw = now
            if window?.isVisible == true { preview?.advance(to: now) }
            preview?.needsDisplay = true
        }
        let effect = settings.effect(for: NSEvent.modifierFlags)
        if point != lastPoint { observedMoves += 1 }
        for overlay in overlays {
            overlay.view.skinFrame = frame
            if animating || drawSkin, let p = overlay.view.point { overlay.invalidate(around: p, radius: 160) }
            let current = overlay.panel.frame.contains(point) ? overlay.local(point) : nil
            if point != lastPoint, effect == overlay.view.effect,
               effect == .highlighter || effect == .laser,
               let previous = overlay.view.point, let current {
                if overlay.view.trail.count >= 240 { overlay.view.trail.removeFirst() }
                overlay.view.trail.append(TrailSegment(from: previous, to: current, start: now, effect: effect))
            }
            let hadTrail = !overlay.view.trail.isEmpty
            overlay.view.trail.removeAll { $0.alpha(at: now) == 0 }
            if overlay.view.effect != effect || hadTrail || (effect == .spotlight && point != lastPoint) {
                overlay.view.needsDisplay = true
            }
            overlay.view.effect = effect
            if point != lastPoint {
                if let old = overlay.view.point { overlay.invalidate(around: old, radius: 160) }
                overlay.view.point = current
                if let p = overlay.view.point { overlay.invalidate(around: p, radius: 160) }
            }
            if overlay.view.clickedUntil > 0, let p = overlay.view.point {
                overlay.invalidate(around: p, radius: 160)
                if now >= overlay.view.clickedUntil { overlay.view.clickedUntil = 0 }
            }
            if !overlay.view.ripples.isEmpty {
                for ripple in overlay.view.ripples { overlay.invalidate(around: ripple.location, radius: 120) }
                overlay.view.ripples.removeAll { now - $0.start >= Ripple.duration }
            }
        }
        lastPoint = point
    }
    func handleMouseEvent(_ event: NSEvent) {
        if let preview, event.window === window, preview.bounds.contains(preview.convert(event.locationInWindow, from: nil)) { return }
        if event.type == .scrollWheel {
            guard settings.enabled && settings.skin != .none else { return }
            let now = ProcessInfo.processInfo.systemUptime
            if swimming.push(deltaY: event.scrollingDeltaY, inverted: event.isDirectionInvertedFromDevice, at: now) {
                noteSkinInput(at: now)
                if swimming.direction > 0 { scrollUpCount += 1 } else { scrollDownCount += 1 }
            }
        } else {
            click(at: NSEvent.mouseLocation, right: event.type == .rightMouseDown)
        }
    }
    func noteSkinInput(at time: TimeInterval) {
        switch settings.skin {
        case .none: break
        case .whale: life.noteInput(at: time)
        case .captain: captainLife.noteInput(at: time)
        case .hamster: hamsterLife.noteInput(at: time)
        case .whiteCat, .custom: whiteCatLife.noteInput(at: time)
        }
    }
    func click(at point: NSPoint, right: Bool) {
        guard settings.enabled else { return }
        let now = ProcessInfo.processInfo.systemUptime
        noteSkinInput(at: now)
        let until = now + (settings.skin == .captain ? CaptainSkin.saluteDuration : settings.skin == .hamster ? HamsterSkin.clickDuration : (settings.skin == .whiteCat || settings.skin == .custom) ? WhiteCatSkin.clickDuration : 0.32)
        observedClicks += 1
        for overlay in overlays where overlay.panel.frame.contains(point) {
            overlay.view.clickedUntil = until
            guard settings.ripples else { continue }
            // Bound the animation list during repeated clicks.
            if overlay.view.ripples.count >= 12 { overlay.view.ripples.removeFirst() }
            overlay.view.ripples.append(Ripple(location: overlay.local(point), start: ProcessInfo.processInfo.systemUptime, right: right))
        }
    }
    func resetSkinMotion() {
        swimming = Swimming()
        life = WhaleLife()
        captainLife = CaptainLife()
        whiteCatLife = WhiteCatLife()
        hamsterLife = HamsterLife()
        lastSkinDraw = 0
        preview?.reset()
        for overlay in overlays {
            overlay.view.skinFrame = SkinFrame()
            overlay.view.clickedUntil = 0
        }
    }
    @objc func toggle() {
        toggleCount += 1
        settings.enabled.toggle()
        resetSkinMotion()
        for overlay in overlays {
            overlay.view.ripples.removeAll()
            overlay.view.trail.removeAll()
            overlay.view.effect = .none
            if settings.enabled { overlay.panel.orderFrontRegardless() } else { overlay.panel.orderOut(nil) }
        }
        lastPoint = nil
        refresh()
        tick()
    }
    func refresh() {
        syncMenu()
        if !settings.modifierEffects {
            overlays.forEach { $0.view.trail.removeAll(); $0.view.effect = .none }
        }
        overlays.forEach { $0.view.needsDisplay = true }
        preview?.needsDisplay = true
    }
    @objc func showSettings() {
        if let window { presentSettingsWindow(window); return }
        let panel = SettingsPanel(app: self)
        settingsPanel = panel
        preview = panel.preview
        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 820, height: 712),
                              styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView], backing: .buffered, defer: false)
        window.titlebarAppearsTransparent = true
        window.titleVisibility = .hidden
        window.title = Brand.name
        window.contentMinSize = NSSize(width: 780, height: 600)
        window.isReleasedWhenClosed = false
        window.contentView = panel.root
        window.acceptsMouseMovedEvents = true
        window.initialFirstResponder = panel.nav.first
        window.autorecalculatesKeyViewLoop = true
        if CommandLine.arguments.contains("--qa-small") { window.setContentSize(NSSize(width: 780, height: 600)) }
        if CommandLine.arguments.contains("--qa-dark") { window.appearance = NSAppearance(named: .darkAqua) }
        window.center()
        self.window = window
        refresh()
        presentSettingsWindow(window)
        panel.root.layoutSubtreeIfNeeded()
        let top = panel.effects.isFlipped ? 0 : max(0, panel.effects.bounds.height - panel.scroll.contentView.bounds.height)
        panel.scroll.contentView.scroll(to: NSPoint(x: 0, y: top))
        panel.scroll.reflectScrolledClipView(panel.scroll.contentView)
        if CommandLine.arguments.contains("--qa-expanded") { panel.setExpanded(true) }
        if CommandLine.arguments.contains("--qa-workshop") { showWorkshop() }
    }
    @objc func changeColor(_ sender: NSPopUpButton) { settings.palette = sender.indexOfSelectedItem; refresh() }
    @objc func changeFocus(_ sender: NSButton) { settings.focus = sender.state == .on; refresh() }
    @objc func changeModifierEffects(_ sender: NSButton) { settings.modifierEffects = sender.state == .on; refresh() }
    @objc func changeSize(_ sender: NSSlider) { settings.diameter = sender.doubleValue.rounded(); refresh() }
    @objc func changeOpacity(_ sender: NSSlider) { settings.opacity = sender.doubleValue; refresh() }
    @objc func changeRipples(_ sender: NSButton) { settings.ripples = sender.state == .on; refresh() }
    @objc func openPointerSettings() {
        let url = URL(string: "x-apple.systempreferences:com.apple.Accessibility-Settings.extension?Seeing_Display")!
        NSWorkspace.shared.open(url)
    }
    @objc func quit() { NSApp.terminate(nil) }
    func applicationWillTerminate(_ notification: Notification) {
        timer?.invalidate()
        monitors.forEach { NSEvent.removeMonitor($0) }
        if let hotKey { UnregisterEventHotKey(hotKey) }
        if let hotKeyHandler { RemoveEventHandler(hotKeyHandler) }
        overlays.forEach { $0.panel.close() }
    }
}

func runSelfTests() {
    let suiteName = "local.wwm.WhalePointer.tests.\(UUID().uuidString)"
    let isolatedDefaults = UserDefaults(suiteName: suiteName)!
    defer { isolatedDefaults.removePersistentDomain(forName: suiteName) }
    let libraryRoot = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent(UUID().uuidString)
    let testLibrary = SkinLibrary(root: libraryRoot)
    defer { try? FileManager.default.removeItem(at: libraryRoot) }
    let isolated = Settings(defaults: isolatedDefaults, library: testLibrary)
    precondition(isolated.focus && isolated.skin == .whale && isolated.ripples && isolated.modifierEffects)
    isolatedDefaults.set(false, forKey: "whale")
    precondition(Settings(defaults: isolatedDefaults, library: testLibrary).skin == .none, "An old hidden whale stays hidden")
    isolated.skin = .whale
    isolated.focus = false
    let restored = Settings(defaults: isolatedDefaults, library: testLibrary)
    precondition(!restored.focus && restored.skin == .whale && restored.ripples && restored.modifierEffects)
    let legacyDomain = suiteName + ".legacy"
    let migratedDomain = suiteName + ".migrated"
    defer {
        isolatedDefaults.removePersistentDomain(forName: legacyDomain)
        isolatedDefaults.removePersistentDomain(forName: migratedDomain)
    }
    let legacyValues: [String: Any] = ["focus": false, "modifierEffects": true, "modifierBindings": [9, 2, 4],
        "skinStyle": 2, "customSkinID": "preserved-id", "ripples": false, "diameter": 79.0,
        "opacity": 0.095, "palette": 1, "NSNavPanelExpandedStateForSaveMode": true]
    isolatedDefaults.setPersistentDomain(legacyValues, forName: legacyDomain)
    Settings.migratePreferences(isolatedDefaults, domain: migratedDomain, from: [legacyDomain])
    precondition(NSDictionary(dictionary: isolatedDefaults.persistentDomain(forName: migratedDomain)!).isEqual(to: legacyValues), "Migration must retain the complete preference domain")
    let migratedDefaults = UserDefaults(suiteName: migratedDomain)!
    let migrated = Settings(defaults: migratedDefaults, library: testLibrary)
    precondition(migrated.skin == .captain && migrated.customSkinID == "preserved-id" && migrated.modifierBindings.keys == [9, 2, 4] && migrated.diameter == 79)
    migrated.diameter = 88
    Settings.migratePreferences(migratedDefaults, domain: migratedDomain, from: [legacyDomain])
    precondition(migratedDefaults.double(forKey: "diameter") == 88, "Existing destination preferences must not be overwritten")
    let menuScreen = NSRect(x: 0, y: 0, width: 1470, height: 956)
    precondition(isMenuBarFrame(NSRect(x: 937, y: 923, width: 38, height: 33), screens: [menuScreen]))
    for y in [-39.0, -6.0] {
        precondition(!isMenuBarFrame(NSRect(x: 0, y: y, width: 38, height: 22), screens: [menuScreen]), "Blocked proxy geometry must never pass menu visibility checks")
    }
    print("MIGRATION PASS: all preferences, selected/custom skin and bindings preserved; blocked menu proxies rejected")
    isolated.modifierBindings.set(9, for: .highlighter)
    precondition(Settings(defaults: isolatedDefaults, library: testLibrary).modifierBindings.keys == [9, 2, 4], "Bindings persist")
    precondition(isolated.effect(for: [.control, .shift]) == .highlighter)
    isolated.modifierEffects = false
    precondition(isolated.effect(for: [.control, .shift]) == .none, "Master switch disables custom bindings")
    isolated.modifierEffects = true
    isolated.modifierBindings = ModifierBindings()
    let _ = NSApplication.shared
    let view = OverlayView(frame: NSRect(x: 0, y: 0, width: 220, height: 160), settings: isolated)
    view.point = NSPoint(x: 80, y: 80)
    func pixels() -> Int {
        let bitmap = view.bitmapImageRepForCachingDisplay(in: view.bounds)!
        view.cacheDisplay(in: view.bounds, to: bitmap)
        var count = 0
        for x in 0..<bitmap.pixelsWide {
            for y in 0..<bitmap.pixelsHigh where bitmap.colorAt(x: x, y: y)!.alphaComponent > 0.05 { count += 1 }
        }
        return count
    }
    precondition(pixels() > 50, "Whale remains visible with focus off")
    isolated.skin = .captain
    precondition(Settings(defaults: isolatedDefaults, library: testLibrary).skin == .captain, "Captain selection persists")
    func captainPixels() -> Data {
        precondition(pixels() > 200, "Bundled captain sprite must be visible")
        let bitmap = view.bitmapImageRepForCachingDisplay(in: view.bounds)!
        view.cacheDisplay(in: view.bounds, to: bitmap)
        return bitmap.representation(using: .png, properties: [:])!
    }
    var frames = Set([captainPixels()])
    for action in CaptainIdle.allCases {
        var pose = CaptainPose()
        pose.idle(action, progress: 0.4)
        view.skinFrame.captain = pose
        precondition(frames.insert(captainPixels()).inserted, "Each boat action must draw its own frame")
    }
    view.skinFrame.captain = CaptainPose()
    view.clickedUntil = ProcessInfo.processInfo.systemUptime + CaptainSkin.saluteDuration
    precondition(frames.insert(captainPixels()).inserted, "Click must show the bundled salute pose")
    view.clickedUntil = 0
    isolated.skin = .whiteCat
    precondition(Settings(defaults: isolatedDefaults, library: testLibrary).skin == .whiteCat, "Cat selection persists")
    var catFrames = Set([captainPixels()])
    for action in WhiteCatIdle.allCases {
        var pose = WhiteCatPose()
        pose.idle(action, progress: 0.4)
        view.skinFrame.whiteCat = pose
        precondition(catFrames.insert(captainPixels()).inserted, "Each cat idle must render distinct bundled artwork")
    }
    for sprite in [WhiteCatSprite.up, .down] {
        var pose = WhiteCatPose(); pose.sprite = sprite; pose.blend = 1
        view.skinFrame.whiteCat = pose
        precondition(catFrames.insert(captainPixels()).inserted, "Cat wheel directions must render distinct poses")
    }
    view.clickedUntil = ProcessInfo.processInfo.systemUptime + 0.20
    precondition(catFrames.insert(captainPixels()).inserted, "Cat click must render the raised paw")
    view.clickedUntil = 0
    view.skinFrame.whiteCat = WhiteCatPose()
    view.skinFrame.whiteCat.stride = 1
    view.skinFrame.whiteCat.phase = .pi / 2
    let leftStep = captainPixels()
    view.skinFrame.whiteCat.phase = 3 * .pi / 2
    precondition(leftStep != captainPixels(), "Walking must visibly alternate the cat paws")
    view.skinFrame.whiteCat = WhiteCatPose()
    isolated.skin = .hamster
    precondition(Settings(defaults: isolatedDefaults, library: testLibrary).skin == .hamster, "Hamster selection persists")
    var hamsterFrames = Set<Data>()
    for sprite in HamsterSprite.allCases {
        var pose = HamsterPose(); pose.sprite = sprite; pose.blend = 1
        view.skinFrame.hamster = pose
        precondition(hamsterFrames.insert(captainPixels()).inserted, "All twelve hamster sprites render distinct artwork")
    }
    view.skinFrame.hamster = HamsterPose()
    let hamsterRest = captainPixels()
    view.clickedUntil = ProcessInfo.processInfo.systemUptime + 0.23
    precondition(hamsterRest != captainPixels(), "Hamster click overrides its resting pose")
    view.clickedUntil = 0
    view.skinFrame.hamster.stride = 1; view.skinFrame.hamster.phase = .pi / 2
    let hamsterStep = captainPixels()
    view.skinFrame.hamster.phase = 3 * .pi / 2
    precondition(hamsterStep != captainPixels(), "Hamster walking alternates its feet")
    for name in ["hamster-basic", "hamster-idle-1", "hamster-idle-2"] {
        let image = NSBitmapImageRep(data: try! Data(contentsOf: Bundle.main.url(forResource: name, withExtension: "png")!))!
        precondition(image.hasAlpha && image.pixelsWide == image.pixelsHigh && image.pixelsWide % 2 == 0)
        for x in [0, image.pixelsWide - 1] {
            for y in [0, image.pixelsHigh - 1] { precondition(image.colorAt(x: x, y: y)!.alphaComponent == 0, "Sprite background is truly transparent") }
        }
    }
    if let i = CommandLine.arguments.firstIndex(of: "--render-panel"), i + 1 < CommandLine.arguments.count {
        let folder = URL(fileURLWithPath: CommandLine.arguments[i + 1])
        func hamsterContact(progress: Double?) -> NSBitmapImageRep {
            let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 1440, pixelsHigh: 928, bitsPerSample: 8,
                samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
            NSGraphicsContext.saveGraphicsState()
            NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)
            NSGraphicsContext.current!.cgContext.scaleBy(x: 2, y: 2)
            let titles = ["小步走", "点击欢呼", "向上攀爬", "向下滑行", "跑轮", "惊喜鼓腮", "嗑瓜子", "趴睡", "团身打滚", "招手", "搓脸", "伸懒腰"]
            for dark in 0...1 {
                (dark == 0 ? NSColor.white : NSColor(calibratedRed: 0.1, green: 0.19, blue: 0.23, alpha: 1)).setFill()
                NSRect(x: 0, y: dark * 232, width: 720, height: 232).fill()
                for sprite in HamsterSprite.allCases {
                    let rect = NSRect(x: (sprite.rawValue % 6) * 120, y: dark * 232 + (1 - sprite.rawValue / 6) * 116, width: 120, height: 116)
                    var pose = HamsterPose(); pose.sprite = sprite; pose.blend = 1
                    if let progress {
                        if sprite.rawValue >= 4 { pose.idle(HamsterIdle(rawValue: sprite.rawValue - 4)!, progress: progress) }
                        else if sprite == .rest { pose.stride = 1; pose.phase = progress * 12 * .pi }
                        else { pose.bob = 3 * sin(progress * 8 * .pi) }
                    }
                    HamsterSkin.draw(at: NSPoint(x: rect.minX + 4, y: rect.midY + 30),
                        in: NSRect(x: -1000, y: -1000, width: 3000, height: 3000), pose: pose, clickRemaining: 0)
                    titles[sprite.rawValue].draw(at: NSPoint(x: rect.minX + 20, y: rect.minY + 3),
                        withAttributes: [.font: NSFont.systemFont(ofSize: 12), .foregroundColor: dark == 0 ? NSColor.black : .white])
                }
            }
            NSGraphicsContext.restoreGraphicsState()
            return bitmap
        }
        try! hamsterContact(progress: nil).representation(using: .png, properties: [:])!.write(to: folder.appendingPathComponent("hamster-contact.png"))
        let gif = CGImageDestinationCreateWithURL(folder.appendingPathComponent("hamster-motion.gif") as CFURL, "com.compuserve.gif" as CFString, 48, nil)!
        CGImageDestinationSetProperties(gif, [kCGImagePropertyGIFDictionary: [kCGImagePropertyGIFLoopCount: 0]] as CFDictionary)
        for frame in 0..<48 {
            let bitmap = hamsterContact(progress: Double(frame) / 48)
            CGImageDestinationAddImage(gif, bitmap.cgImage!, [kCGImagePropertyGIFDictionary: [kCGImagePropertyGIFDelayTime: 1.0 / 12]] as CFDictionary)
        }
        precondition(CGImageDestinationFinalize(gif))
    }
    isolated.skin = .none
    precondition(Settings(defaults: isolatedDefaults, library: testLibrary).skin == .none, "Selected skin persists over legacy default")
    precondition(pixels() == 0, "Both focus rings must disappear")
    isolated.focus = true
    precondition(pixels() > 50, "Focus works with whale off")
    isolated.focus = false
    view.effect = .laser
    precondition(pixels() > 0, "Modifier effects remain independent")
    view.effect = .none
    view.ripples = [Ripple(location: view.point!, start: ProcessInfo.processInfo.systemUptime, right: false)]
    precondition(pixels() > 0, "Click ripples remain independent")
    isolated.enabled = false
    precondition(pixels() == 0, "Pause hides every effect")
    let ripple = Ripple(location: .zero, start: 10, right: false)
    precondition(ripple.progress(at: 9) == 0)
    precondition(ripple.progress(at: 10) == 0)
    precondition(abs(ripple.progress(at: 10.24) - 0.5) < 0.0001)
    precondition(ripple.progress(at: 11) == 1)
    let secondary = NSRect(x: -1920, y: 200, width: 1920, height: 1080)
    let point = NSPoint(x: -100, y: 800)
    precondition(secondary.contains(point))
    precondition(NSPoint(x: point.x - secondary.minX, y: point.y - secondary.minY) == NSPoint(x: 1820, y: 600))
    let settings = Settings(defaults: isolatedDefaults, library: testLibrary)
    precondition((40...140).contains(settings.diameter))
    precondition((0.05...0.4).contains(settings.opacity))
    precondition(Palette.all.indices.contains(settings.palette))
    precondition(ModifierBindings().effect(for: []) == .none)
    precondition(ModifierBindings().effect(for: .control) == .highlighter)
    precondition(ModifierBindings().effect(for: .option) == .laser)
    precondition(ModifierBindings().effect(for: .command) == .spotlight)
    precondition(ModifierBindings().effect(for: [.command, .option, .shift]) == .none)
    let segment = TrailSegment(from: .zero, to: NSPoint(x: 20, y: 10), start: 10, effect: .highlighter)
    precondition(segment.alpha(at: 10) == 1)
    precondition(abs(segment.alpha(at: 10.7) - 0.5) < 0.0001)
    precondition(segment.alpha(at: 11.5) == 0)
    var up = Swimming()
    var naturalUp = Swimming()
    var down = Swimming()
    precondition(!up.push(deltaY: 0, inverted: false, at: 10))
    precondition(!up.isActive)
    up.push(deltaY: -3, inverted: false, at: 10)
    naturalUp.push(deltaY: 3, inverted: true, at: 10)
    down.push(deltaY: 3, inverted: false, at: 10)
    precondition(up.direction == 1 && down.direction == -1)
    for step in 1...10 {
        let time = 10 + Double(step) / 60
        up.advance(to: time); naturalUp.advance(to: time); down.advance(to: time)
    }
    precondition(up.lean < 0 && down.lean > 0)
    precondition(abs(up.lean - naturalUp.lean) < 0.0001)
    precondition(abs(up.lean + down.lean) < 0.0001)
    let previousStrength = up.strength
    up.push(deltaY: -3, inverted: false, at: 10.17)
    precondition(up.strength > previousStrength)
    let previousLean = up.lean
    up.push(deltaY: 3, inverted: false, at: 10.18)
    precondition(up.direction == -1 && up.lean == previousLean)
    for step in 11...25 { up.advance(to: 10 + Double(step) / 60) }
    precondition(up.lean > 0)
    for step in 26...150 { up.advance(to: 10 + Double(step) / 60) }
    precondition(!up.isActive && up.strength == 0 && up.lean == 0)
    var slow = Swimming()
    var fast = Swimming()
    slow.push(deltaY: 1, inverted: false, at: 10)
    fast.push(deltaY: 20, inverted: false, at: 10)
    slow.advance(to: 10.016); fast.advance(to: 10.016)
    precondition(fast.phase > slow.phase)
    precondition(SkinStyle.displayOrder.map { $0.rawValue } == [0, 2, 1, 3, 5])
    precondition(Brand.menuIcon.isTemplate && Brand.menuIcon.size == NSSize(width: 22, height: 18))
    precondition(Brand.icon != nil)
    precondition(WhaleSkin.atlas != nil, "Bundled whale atlas is missing")
    let screen = NSRect(x: 0, y: 0, width: 1440, height: 900)
    for point in [NSPoint(x: 0, y: 0), NSPoint(x: 1439, y: 0),
                  NSPoint(x: 0, y: 899), NSPoint(x: 1439, y: 899), NSPoint(x: 700, y: 450)] {
        let frame = WhaleSkin.frame(at: point, in: screen)
        precondition(screen.contains(frame), "Whale must stay inside screen edges")
        precondition(screen.contains(frame.insetBy(dx: -18, dy: -34)), "All animation margins stay inside screen edges")
        precondition(!frame.contains(point), "Whale must not cover the click location")
    }
    precondition(Bundle.main.url(forResource: "AppIcon", withExtension: "icns") != nil)
    let delegate = AppDelegate(settings: isolated)
    isolated.enabled = true
    isolated.skin = .captain
    let menu = delegate.makeMenu()
    let panel = SettingsPanel(app: delegate)
    delegate.settingsPanel = panel
    delegate.preview = panel.preview
    let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 820, height: 712), styleMask: [.titled], backing: .buffered, defer: false)
    window.contentView = panel.root
    window.isReleasedWhenClosed = false
    delegate.window = window
    panel.root.layoutSubtreeIfNeeded()
    precondition(panel.cards.map { $0.tag } == [0, 2, 1, 3, 5])
    precondition(delegate.skinMenu.items.map { $0.title } == ["无皮肤", "船长阿渡", "肥鱼鲸鲸", "小白喵喵", "鼠鼠布丁"])
    let skinBeforeDIY = isolated.selectedReference
    func diyPixels() -> Data {
        let card = panel.diyCard!
        let bitmap = card.bitmapImageRepForCachingDisplay(in: card.bounds)!
        card.cacheDisplay(in: card.bounds, to: bitmap)
        return bitmap.representation(using: .png, properties: [:])!
    }
    let diyBeforeClick = diyPixels()
    for _ in 0..<3 {
        panel.diyCard!.performClick(nil)
        precondition(delegate.skinWorkshop?.window?.isVisible == true, "DIY opens the workshop")
        precondition(isolated.selectedReference == skinBeforeDIY, "DIY does not select a skin")
        precondition(diyPixels() == diyBeforeClick, "DIY must not draw a selection border or checkmark after opening")
        delegate.skinWorkshop?.window?.close()
        precondition(diyPixels() == diyBeforeClick, "Closing the workshop must not leave DIY checked")
    }
    print("DIY BUTTON PASS: repeated open/close preserves selected skin and unchanged unselected card pixels")
    precondition(panel.bindingArea.isHidden && panel.bindingPickers.count == 3)
    panel.configureModifiers.performClick(nil)
    precondition(!panel.bindingArea.isHidden)
    let highlighterPicker = panel.bindingPickers[0]
    precondition(highlighterPicker.itemArray.first { $0.tag == 2 }?.isEnabled == false, "Occupied triggers are disabled")
    highlighterPicker.selectItem(withTag: 9)
    precondition(highlighterPicker.sendAction(highlighterPicker.action!, to: highlighterPicker.target))
    precondition(isolated.effect(for: [.control, .shift]) == .highlighter && isolated.effect(for: .control) == .none)
    precondition(Settings(defaults: isolatedDefaults, library: testLibrary).modifierBindings.keys[0] == 9)
    highlighterPicker.selectItem(withTag: 0)
    precondition(highlighterPicker.sendAction(highlighterPicker.action!, to: highlighterPicker.target))
    precondition(isolated.effect(for: [.control, .shift]) == .none)
    isolated.modifierBindings = ModifierBindings(); panel.sync(isolated)
    panel.configureModifiers.performClick(nil)
    isolated.skin = .none
    isolated.modifierBindings.set(9, for: .highlighter)
    func previewStroke(_ flags: NSEvent.ModifierFlags) -> Data {
        panel.preview.reset(); panel.preview.point = NSPoint(x: 220, y: 65)
        let end = panel.preview.convert(NSPoint(x: 300, y: 65), to: nil)
        let event = NSEvent.mouseEvent(with: .mouseMoved, location: end, modifierFlags: flags,
            timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: window.windowNumber,
            context: nil, eventNumber: 0, clickCount: 0, pressure: 0)!
        panel.preview.mouseMoved(with: event)
        let bitmap = panel.preview.bitmapImageRepForCachingDisplay(in: panel.preview.bounds)!
        panel.preview.cacheDisplay(in: panel.preview.bounds, to: bitmap)
        return bitmap.representation(using: .png, properties: [:])!
    }
    let unboundStroke = previewStroke(.control)
    precondition(unboundStroke != previewStroke([.control, .shift]), "Preview uses the customized trigger to draw a trail")
    isolated.modifierEffects = false
    precondition(unboundStroke == previewStroke([.control, .shift]), "Preview respects the master switch")
    isolated.modifierEffects = true; isolated.modifierBindings = ModifierBindings()
    isolated.skin = .captain; panel.preview.reset(); panel.sync(isolated)
    precondition(window.makeFirstResponder(panel.cards[0]))
    precondition(window.firstResponder === panel.cards[0] && panel.cards[0].canBecomeKeyView)
    precondition(panel.nav.allSatisfy { $0.acceptsFirstResponder && $0.canBecomeKeyView })
    panel.cards[2].performClick(nil)
    precondition(isolated.skin == .whale && delegate.skinMenu.items[2].state == .on)
    delegate.skinMenu.performActionForItem(at: 1)
    precondition(isolated.skin == .captain && panel.cards[1].state == .on)
    panel.more.performClick(nil)
    precondition(panel.expanded && !panel.extraSkins.isHidden)
    panel.cards[3].performClick(nil)
    precondition(isolated.skin == .whiteCat && delegate.skinMenu.items[3].state == .on)
    panel.preview.advance(to: 1)
    panel.cards[4].performClick(nil)
    precondition(isolated.skin == .hamster && delegate.skinMenu.items[4].state == .on)
    panel.preview.advance(to: 1)
    panel.preview.point.x += 10
    panel.preview.advance(to: 1.05)
    precondition(panel.preview.skinFrame.hamster.stride > 0, "Preview drives the hamster motion model")
    let expandedCards = panel.extraSkins.arrangedSubviews.compactMap { $0 as? NSStackView }.flatMap(\.arrangedSubviews).compactMap { $0 as? SkinCard }
    precondition(expandedCards.map(\.reference) == [SkinStyle.whiteCat.reference, SkinStyle.hamster.reference, "action:diy"], "DIY entry stays last")
    delegate.skinMenu.performActionForItem(at: 1)
    precondition(isolated.skin == .captain && panel.preview.whiteCat.idleAction == nil && panel.preview.clickedUntil == 0)
    precondition(panel.cards.allSatisfy { $0.frame.width >= 142 }, "Expanded cards fit the compact panel")
    panel.more.performClick(nil)
    precondition(!panel.expanded && panel.primaryCards.count == 3)
    precondition(panel.effects.isFlipped && abs(panel.scroll.contentView.bounds.minY) < 1, "Compact document must keep the top anchor")
    for (control, read) in [(panel.focus, { isolated.focus }), (panel.ripples, { isolated.ripples }), (panel.modifiers, { isolated.modifierEffects })] {
        let previous = read()
        precondition(control.sendAction(control.action!, to: control.target))
        precondition(read() != previous && control.state == (read() ? .on : .off))
    }
    panel.pause.performClick(nil)
    precondition(!isolated.enabled && panel.pause.title == "恢复效果")
    panel.pause.performClick(nil)
    precondition(isolated.enabled)
    panel.diameter.doubleValue = 93
    delegate.changeSize(panel.diameter)
    precondition(isolated.diameter == 93 && panel.sizeValue.stringValue == "93 pt")
    panel.opacity.doubleValue = 0.23
    delegate.changeOpacity(panel.opacity)
    precondition(panel.opacityValue.stringValue == "23%")
    isolated.diameter = 40; isolated.opacity = 0.05; delegate.refresh()
    panel.nav[1].performClick(nil)
    precondition(!panel.about.isHidden && panel.scroll.isHidden)
    panel.nav[0].performClick(nil)
    precondition(panel.about.isHidden && !panel.scroll.isHidden)
    for skin in SkinStyle.displayOrder {
        isolated.skin = skin
        precondition(Settings(defaults: isolatedDefaults, library: testLibrary).skin == skin)
    }
    let templateFolder = libraryRoot.appendingPathComponent("fixture")
    try! FileManager.default.createDirectory(at: templateFolder, withIntermediateDirectories: true)
    for (resource, name) in zip(["white-cat-basic", "white-cat-idle-1", "white-cat-idle-2"], SkinLibrary.atlasNames) {
        try! Data(contentsOf: Bundle.main.url(forResource: resource, withExtension: "png")!).write(to: templateFolder.appendingPathComponent(name))
    }
    let draft = try! SkinLibrary.inspect(templateFolder, mode: .atlas)
    let custom = try! testLibrary.save(draft, name: "测试皮肤")
    delegate.selectSkin(reference: custom.reference)
    precondition(isolated.skin == .custom && Settings(defaults: isolatedDefaults, library: testLibrary).selectedReference == custom.reference)
    precondition(delegate.skinMenu.items.last!.state == .on && panel.currentSkin.stringValue.contains("测试皮肤"))
    let importedOrder = panel.extraSkins.arrangedSubviews.compactMap { $0 as? NSStackView }.flatMap(\.arrangedSubviews).compactMap { $0 as? SkinCard }.map(\.reference)
    precondition(importedOrder.suffix(2) == [custom.reference, "action:diy"], "Imported skins precede the final DIY entry")
    try! testLibrary.pin(custom.reference, replacing: 1)
    delegate.refresh(); panel.root.layoutSubtreeIfNeeded()
    precondition(panel.primaryCards.map(\.reference) == [SkinStyle.none.reference, SkinStyle.captain.reference, custom.reference])
    precondition(abs(panel.scroll.contentView.bounds.minY) < 1, "Library rebuild must preserve the top origin")
    view.skinFrame.customImages = draft.images; view.skinFrame.customMode = .atlas
    view.skinFrame.whiteCat = WhiteCatPose()
    precondition(pixels() > 200, "Custom atlas must render")
    let customRest = captainPixels()
    view.skinFrame.whiteCat.sprite = .down; view.skinFrame.whiteCat.blend = 1
    precondition(customRest != captainPixels(), "Custom atlas uses the downward pose")
    let workshop = SkinWorkshop(settings: isolated) { reference in
        if let reference { delegate.selectSkin(reference: reference) }
    }
    workshop.reload(select: custom.reference)
    precondition(workshop.rename.isEnabled && workshop.replace.isEnabled && workshop.remove.isEnabled && !workshop.pin.isEnabled)
    workshop.reload(select: SkinStyle.whiteCat.reference)
    precondition(!workshop.rename.isEnabled && !workshop.replace.isEnabled && !workshop.remove.isEnabled)
    workshop.window?.close()
    try! testLibrary.delete(custom.reference)
    precondition(testLibrary.pinned == SkinLibrary.defaultPins)
    delegate.selectSkin(reference: SkinStyle.whiteCat.reference)
    panel.root.layoutSubtreeIfNeeded()
    isolated.skin = .whiteCat
    let now = ProcessInfo.processInfo.systemUptime
    let cursorPoint = panel.preview.convert(NSPoint(x: 180, y: 76), to: nil)
    let mouse = NSEvent.mouseEvent(with: .leftMouseDown, location: cursorPoint, modifierFlags: [], timestamp: now,
                                  windowNumber: window.windowNumber, context: nil, eventNumber: 0, clickCount: 1, pressure: 1)!
    panel.preview.mouseMoved(with: mouse)
    panel.preview.mouseDown(with: mouse)
    precondition(panel.preview.point == NSPoint(x: 180, y: 76))
    precondition(panel.preview.clickedUntil > now && delegate.observedClicks == 0)
    for delta: Int32 in [-10, 10] {
        let event = CGEvent(scrollWheelEvent2Source: nil, units: .line, wheelCount: 1, wheel1: delta, wheel2: 0, wheel3: 0)!
        panel.preview.scrollWheel(with: NSEvent(cgEvent: event)!)
    }
    precondition(panel.preview.swimming.isActive && !delegate.swimming.isActive)
    panel.preview.reset()
    precondition(!panel.preview.swimming.isActive && panel.preview.clickedUntil == 0)
    panel.preview.advance(to: now)
    panel.preview.point.x += 5
    panel.preview.advance(to: now + 0.05)
    precondition(panel.preview.skinFrame.whiteCat.stride > 0, "Preview drives the same cat walking model")
    panel.preview.reset()
    panel.preview.point = NSPoint(x: 300, y: 74)
    panel.sync(isolated)
    for appearanceName in [NSAppearance.Name.aqua, .darkAqua] {
        panel.root.appearance = NSAppearance(named: appearanceName)
        panel.root.layoutSubtreeIfNeeded()
        if let i = CommandLine.arguments.firstIndex(of: "--render-panel"), i + 1 < CommandLine.arguments.count {
            let bitmap = panel.root.bitmapImageRepForCachingDisplay(in: panel.root.bounds)!
            panel.root.cacheDisplay(in: panel.root.bounds, to: bitmap)
            let name = appearanceName == .aqua ? "panel-light.png" : "panel-dark.png"
            try! bitmap.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: CommandLine.arguments[i + 1]).appendingPathComponent(name))
        }
    }
    if let i = CommandLine.arguments.firstIndex(of: "--render-panel"), i + 1 < CommandLine.arguments.count {
        let contact = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 720, pixelsHigh: 464, bitsPerSample: 8,
                                      samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: contact)
        let titles = ["默认", "点击", "向上滚", "向下滚", "回望", "招呼", "洗脸", "挠耳", "伸懒腰", "打滚", "追尾", "打盹"]
        for dark in 0...1 {
            (dark == 0 ? NSColor.white : NSColor(calibratedRed: 0.1, green: 0.19, blue: 0.23, alpha: 1)).setFill()
            NSRect(x: 0, y: dark * 232, width: 720, height: 232).fill()
            for sprite in WhiteCatSprite.allCases {
                let rect = NSRect(x: (sprite.rawValue % 6) * 120, y: dark * 232 + (1 - sprite.rawValue / 6) * 116, width: 120, height: 116)
                var pose = WhiteCatPose(); pose.sprite = sprite; pose.blend = 1
                WhiteCatSkin.draw(at: NSPoint(x: rect.minX + 12, y: rect.midY + 30),
                                  in: NSRect(x: -1000, y: -1000, width: 3000, height: 3000), pose: pose, clickRemaining: 0)
                titles[sprite.rawValue].draw(at: NSPoint(x: rect.minX + 32, y: rect.minY + 3),
                    withAttributes: [.font: NSFont.systemFont(ofSize: 12), .foregroundColor: dark == 0 ? NSColor.black : .white])
            }
        }
        NSGraphicsContext.restoreGraphicsState()
        try! contact.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: CommandLine.arguments[i + 1]).appendingPathComponent("cat-contact.png"))
        let transition = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 720, pixelsHigh: 116, bitsPerSample: 8,
                                         samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: transition)
        NSColor(calibratedRed: 0.1, green: 0.19, blue: 0.23, alpha: 1).setFill()
        NSRect(x: 0, y: 0, width: 720, height: 116).fill()
        for (index, progress) in [0.0, 0.04, 0.08, 0.5, 0.94, 0.98].enumerated() {
            var pose = WhiteCatPose(); pose.idle(.sleep, progress: progress)
            WhiteCatSkin.draw(at: NSPoint(x: index * 120 + 12, y: 88),
                              in: NSRect(x: -1000, y: -1000, width: 3000, height: 3000), pose: pose, clickRemaining: 0)
            "\(Int(progress * 100))%".draw(at: NSPoint(x: index * 120 + 40, y: 3),
                withAttributes: [.font: NSFont.systemFont(ofSize: 12), .foregroundColor: NSColor.white])
        }
        NSGraphicsContext.restoreGraphicsState()
        try! transition.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: CommandLine.arguments[i + 1]).appendingPathComponent("cat-transition.png"))
        let sheet = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 360, pixelsHigh: 108, bitsPerSample: 8,
                                     samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: sheet)
        NSColor.white.setFill(); NSRect(x: 0, y: 0, width: 180, height: 108).fill()
        NSColor(calibratedRed: 0.1, green: 0.19, blue: 0.23, alpha: 1).setFill()
        NSRect(x: 180, y: 0, width: 180, height: 108).fill()
        for (index, scale) in [1.0, 2.0, 3.0].enumerated() {
            let rect = NSRect(x: [8.0, 50, 105][index], y: 54 - 9 * scale, width: 22 * scale, height: 18 * scale)
            Brand.menuIcon.draw(in: rect)
            let white = NSImage(size: rect.size, flipped: false) { box in
                Brand.menuIcon.draw(in: box)
                NSColor.white.setFill(); box.fill(using: .sourceIn)
                return true
            }
            white.draw(in: rect.offsetBy(dx: 180, dy: 0))
        }
        NSGraphicsContext.restoreGraphicsState()
        try! sheet.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: CommandLine.arguments[i + 1]).appendingPathComponent("menu-sail.png"))
    }
    window.close()
    _ = menu
    let savedLang = L10n.preference
    L10n.preference = .en
    let enPanel = SettingsPanel(app: delegate)
    let enWindow = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 820, height: 712), styleMask: [.titled], backing: .buffered, defer: false)
    enWindow.contentView = enPanel.root
    enPanel.root.layoutSubtreeIfNeeded()
    precondition(enPanel.cards.map(\.title) == ["None", "Captain A'du", "Chubby Whale", "Snowball Cat", "Pudding Hamster"])
    precondition(enPanel.pause.title == "Pause Effects")
    enPanel.showPage(1)
    enPanel.root.layoutSubtreeIfNeeded()
    precondition(!enPanel.about.isHidden && enPanel.scroll.isHidden)
    enWindow.close()
    L10n.preference = savedLang
    print("PANEL PASS: skin order and saved values, menu/card actions, sliders, navigation and actual native rendering")
    print("SELF TEST PASS: captain, cat and hamster artwork, custom modifier bindings, click and wheel poses, skin selection, legacy migration, focus persistence and independent rendering, ripple, coordinates, settings, skin placement, modifiers, trail fading, icon, scroll direction and settling")
}

if CommandLine.arguments.contains("--self-test") {
    runSelfTests()
} else {
    // Only one instance owns the overlays and global shortcut.
    let app = NSApplication.shared
    let others = NSRunningApplication.runningApplications(withBundleIdentifier: Bundle.main.bundleIdentifier!)
        .filter { $0.processIdentifier != ProcessInfo.processInfo.processIdentifier }
    if let existing = others.first {
        existing.activate(options: [])
    } else {
        let delegate: AppDelegate
        if let i = CommandLine.arguments.firstIndex(of: "--qa-library"), i + 1 < CommandLine.arguments.count {
            let library = SkinLibrary(root: URL(fileURLWithPath: CommandLine.arguments[i + 1], isDirectory: true))
            delegate = AppDelegate(settings: Settings(defaults: UserDefaults(suiteName: "local.wwm.WhalePointer.DIYQA")!, library: library))
        } else { delegate = AppDelegate() }
        app.delegate = delegate
        app.run()
    }
}
