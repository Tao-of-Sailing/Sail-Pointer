import AppKit
import UniformTypeIdentifiers

final class SkinWorkshop: NSWindowController, NSTableViewDataSource, NSTableViewDelegate {
    let settings: Settings
    let onChange: (String?) -> Void
    let table = NSTableView()
    let preview = NSImageView()
    let detail = NSTextField(wrappingLabelWithString: "")
    let use = NSButton(title: L10n.tr("使用", "Use"), target: nil, action: nil)
    let pin = NSButton(title: L10n.tr("固定到首页…", "Pin to Home…"), target: nil, action: nil)
    let rename = NSButton(title: L10n.tr("改名…", "Rename…"), target: nil, action: nil)
    let replace = NSButton(title: L10n.tr("替换素材…", "Replace Art…"), target: nil, action: nil)
    let remove = NSButton(title: L10n.tr("删除…", "Delete…"), target: nil, action: nil)
    private var rows: [String] = []
    var selectedReference: String? { rows.indices.contains(table.selectedRow) ? rows[table.selectedRow] : nil }

    init(settings: Settings, onChange: @escaping (String?) -> Void) {
        self.settings = settings; self.onChange = onChange
        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 680, height: 660),
                              styleMask: [.titled, .closable, .resizable], backing: .buffered, defer: false)
        window.title = L10n.tr("皮肤工坊 · DIY", "Skin Workshop · DIY")
        window.contentMinSize = NSSize(width: 650, height: 620)
        window.isReleasedWhenClosed = false
        if CommandLine.arguments.contains("--qa-dark") { window.appearance = NSAppearance(named: .darkAqua) }
        super.init(window: window)
        build(); reload(); window.center()
    }
    required init?(coder: NSCoder) { fatalError() }
    private func label(_ text: String, size: CGFloat = 13) -> NSTextField {
        let label = NSTextField(wrappingLabelWithString: text)
        label.font = .systemFont(ofSize: size)
        label.textColor = Brand.color(0x193C53, 0xE1EFF7)
        return label
    }
    private func button(_ title: String, action: Selector) -> NSButton {
        let button = NSButton(title: title, target: self, action: action)
        button.bezelStyle = .rounded; button.font = .systemFont(ofSize: 13)
        return button
    }
    private func line(_ views: [NSView]) -> NSStackView {
        let line = NSStackView(views: views); line.spacing = 8; line.alignment = .centerY
        return line
    }
    private func build() {
        guard let window else { return }
        let surface = PanelSurface(color: Brand.color(0xF4F9FE, 0x1A2B36))
        window.contentView = surface
        let root = NSStackView(); root.orientation = .vertical; root.alignment = .leading; root.spacing = 14
        surface.addSubview(root); root.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([root.leadingAnchor.constraint(equalTo: surface.leadingAnchor, constant: 24),
            root.trailingAnchor.constraint(equalTo: surface.trailingAnchor, constant: -24),
            root.topAnchor.constraint(equalTo: surface.topAnchor, constant: 20),
            root.bottomAnchor.constraint(lessThanOrEqualTo: surface.bottomAnchor, constant: -20)])
        func add(_ view: NSView) { root.addArrangedSubview(view); view.widthAnchor.constraint(equalTo: root.widthAnchor).isActive = true }
        let heading = label(L10n.tr("让自己的角色，随指而行。", "Let your own character sail with the pointer."), size: 22); heading.font = .systemFont(ofSize: 22, weight: .semibold)
        add(heading)
        add(label(L10n.tr("单张图片也能使用。想要不同动作造型，可以参考小白喵喵的 12 姿势模板。", "A single PNG works out of the box. For 12 full action poses, export and follow the Snowball Cat template.")))
        let imports = line([button(L10n.tr("导入 PNG…", "Import PNG…"), action: #selector(importPNG)),
                            button(L10n.tr("导入动作模板…", "Import 12-Pose Folder…"), action: #selector(importAtlas)),
                            NSView(), button(L10n.tr("保存模板…", "Save Template…"), action: #selector(exportTemplate))])
        add(imports)
        let guide = label(L10n.tr(
            "单图：32—2048 px，推荐透明背景。每张 PNG 不超过 16 MiB。\n动作模板：同尺寸的三张正方形 2×2 图集，边长 512—2048 px，且为偶数。\n模板包含透明单图示例、空白画布、三张动作图集及槽位说明；解压后按类型导入。",
            "Single PNG: 32–2048 px (transparent background recommended), max 16 MiB.\n12-Pose Sheet Folder: 3 matching square 2×2 PNGs (even side 512–2048 px each).\nThe template ZIP includes a transparent single sample, blank canvases, 3 example sheets, and slot layout guide."
        ), size: 12)
        guide.textColor = .secondaryLabelColor; add(guide)
        if let error = settings.library.loadError { let warning = label(L10n.errorMessage(SkinLibraryError(message: error)), size: 12); warning.textColor = .systemRed; add(warning) }
        add(NSBox.separator())
        for (id, title, width) in [("name", L10n.tr("皮肤", "Skin"), 330.0), ("mode", L10n.tr("类型", "Type"), 130.0), ("pin", L10n.tr("首页", "Home"), 90.0)] {
            let column = NSTableColumn(identifier: NSUserInterfaceItemIdentifier(id))
            column.title = title; column.width = width
            (column.dataCell as? NSTextFieldCell)?.isEditable = false
            table.addTableColumn(column)
        }
        table.dataSource = self; table.delegate = self; table.rowHeight = 36
        table.usesAlternatingRowBackgroundColors = true; table.columnAutoresizingStyle = .lastColumnOnlyAutoresizingStyle
        table.target = self; table.doubleAction = #selector(useSelected)
        table.setAccessibilityLabel(L10n.tr("皮肤库", "Skin Library"))
        let scroll = NSScrollView(); scroll.hasVerticalScroller = true; scroll.borderType = .lineBorder
        scroll.documentView = table; scroll.heightAnchor.constraint(equalToConstant: 164).isActive = true
        add(scroll)
        preview.imageScaling = .scaleProportionallyUpOrDown
        preview.widthAnchor.constraint(equalToConstant: 104).isActive = true
        preview.heightAnchor.constraint(equalToConstant: 104).isActive = true
        preview.setAccessibilityLabel(L10n.tr("所选皮肤预览", "Selected Skin Preview"))
        detail.font = .systemFont(ofSize: 13); detail.textColor = Brand.color(0x193C53, 0xE1EFF7)
        add(line([preview, detail]))
        for (button, action) in [(use, #selector(useSelected)), (pin, #selector(pinSelected)),
                                 (rename, #selector(renameSelected)), (replace, #selector(replaceSelected)), (remove, #selector(deleteSelected))] {
            button.target = self; button.action = action; button.bezelStyle = .rounded
            button.setAccessibilityLabel(button.title)
        }
        add(line([use, pin, NSView(), rename, replace, remove]))
        let note = label(L10n.tr("首页保留两个常驻位置。内置皮肤可固定；自定义皮肤还可改名、替换和删除。", "Home keeps 2 pinned slots. Built-in skins can be pinned; custom skins can also be renamed, replaced, and deleted."), size: 12)
        note.textColor = .secondaryLabelColor; add(note)
    }
    func reload(select reference: String? = nil) {
        let wanted = reference ?? selectedReference ?? settings.selectedReference
        rows = settings.library.references
        table.reloadData()
        if !rows.isEmpty {
            let index = rows.firstIndex(of: wanted) ?? 0
            table.selectRowIndexes(IndexSet(integer: index), byExtendingSelection: false)
            table.scrollRowToVisible(index)
        }
        updateSelection()
    }
    func numberOfRows(in tableView: NSTableView) -> Int { rows.count }
    func tableView(_ tableView: NSTableView, objectValueFor tableColumn: NSTableColumn?, row: Int) -> Any? {
        let reference = rows[row]
        switch tableColumn?.identifier.rawValue {
        case "mode": return settings.library.skin(reference).map { $0.mode == .single ? L10n.tr("单张 PNG", "Single PNG") : L10n.tr("12 姿势", "12 Poses") } ?? L10n.tr("内置", "Built-in")
        case "pin": return settings.library.pinned.firstIndex(of: reference).map { L10n.tr("常驻 \($0 + 1)", "Slot \($0 + 1)") } ?? ""
        default: return (settings.selectedReference == reference ? "✓  " : "") + L10n.libraryTitle(settings.library, reference: reference)
        }
    }
    func tableViewSelectionDidChange(_ notification: Notification) { updateSelection() }
    private func thumbnail(_ reference: String) -> NSImage? {
        let image: NSImage?
        let source: NSRect
        if let builtin = SkinStyle.builtin(reference) {
            switch builtin {
            case .captain:
                image = Bundle.main.url(forResource: "captain-helm", withExtension: "png").flatMap(NSImage.init(contentsOf:))
                let size = image?.size ?? .zero
                source = NSRect(x: size.width * 0.077, y: 0, width: size.width * 0.802, height: size.height)
            case .whale: image = WhaleSkin.atlas; source = NSRect(x: 0, y: 512, width: 512, height: 512)
            case .hamster: image = HamsterSkin.basic; source = HamsterSkin.source(.rest)
            default: image = WhiteCatSkin.basic; source = WhiteCatSkin.source(.rest)
            }
        } else {
            image = settings.library.thumbnail(reference)
            let size = image?.size ?? .zero
            source = settings.library.skin(reference)?.mode == .atlas ?
                NSRect(x: 0, y: size.height / 2, width: size.width / 2, height: size.height / 2) : NSRect(origin: .zero, size: size)
        }
        guard let image, source.width > 0, source.height > 0 else { return nil }
        return NSImage(size: NSSize(width: 128, height: 128), flipped: false) { box in
            let scale = min(box.width / source.width, box.height / source.height)
            let width = source.width * scale, height = source.height * scale
            image.draw(in: NSRect(x: (128 - width) / 2, y: (128 - height) / 2, width: width, height: height),
                       from: source, operation: .sourceOver, fraction: 1)
            return true
        }
    }
    private func updateSelection() {
        guard let reference = selectedReference else { return }
        let custom = settings.library.skin(reference)
        preview.image = thumbnail(reference)
        use.isEnabled = preview.image != nil
        pin.isEnabled = !settings.library.pinned.contains(reference)
        pin.title = pin.isEnabled ? L10n.tr("固定到首页…", "Pin to Home…") : L10n.tr("已固定到首页", "Pinned")
        rename.isEnabled = custom != nil; replace.isEnabled = custom != nil; remove.isEnabled = custom != nil
        let mode = custom.map {
            $0.mode == .single
                ? L10n.tr("单张图片 · 通用轻摆、转向、点击和滚轮抬落", "Single PNG · Sway, turn, click bounce, and scroll tilt")
                : L10n.tr("完整模板 · 点击、移动、上下滚动和八种待机", "12-Pose Sheet · Click, walk, scroll up/down, and 8 idles")
        } ?? L10n.tr("内置皮肤 · 可使用或固定到首页", "Built-in Skin · Ready to use or pin to home")
        detail.stringValue = L10n.libraryTitle(settings.library, reference: reference) + "\n" + mode +
            (preview.image == nil
                ? L10n.tr("\n素材无法读取，请替换素材。", "\nUnable to read artwork; please replace it.")
                : L10n.tr("\n点击「使用」保存选择，关闭窗口后效果继续运行。", "\nClick \"Use\" to activate; effects continue after closing."))
    }
    private func showError(_ error: Error) {
        let alert = NSAlert(); alert.messageText = L10n.tr("操作未完成", "Action Failed"); alert.informativeText = L10n.errorMessage(error)
        alert.alertStyle = .warning; alert.runModal()
    }
    @objc func useSelected() {
        guard let reference = selectedReference else { return }
        onChange(reference); reload(select: reference)
    }
    @objc func pinSelected() {
        guard let reference = selectedReference, !settings.library.pinned.contains(reference) else { return }
        let alert = NSAlert(); alert.messageText = L10n.tr("替换哪个常驻位置？", "Replace Which Pinned Slot?")
        alert.informativeText = L10n.tr("首页始终保留「无皮肤」和两个常驻皮肤。", "Home always keeps \"None\" plus 2 pinned skins.")
        let slots = NSPopUpButton(frame: NSRect(x: 0, y: 0, width: 300, height: 28))
        slots.addItems(withTitles: settings.library.pinned.enumerated().map {
            L10n.tr("位置 \($0.offset + 1)：\(L10n.libraryTitle(settings.library, reference: $0.element))",
                    "Slot \($0.offset + 1): \(L10n.libraryTitle(settings.library, reference: $0.element))")
        })
        alert.accessoryView = slots; alert.addButton(withTitle: L10n.tr("固定", "Pin")); alert.addButton(withTitle: L10n.tr("取消", "Cancel"))
        if alert.runModal() == .alertFirstButtonReturn {
            do { try settings.library.pin(reference, replacing: slots.indexOfSelectedItem); onChange(nil); reload(select: reference) }
            catch { showError(error) }
        }
    }
    @objc func renameSelected() {
        guard let reference = selectedReference, let entry = settings.library.skin(reference) else { return }
        let alert = NSAlert(); alert.messageText = L10n.tr("修改皮肤名称", "Rename Skin")
        let name = NSTextField(string: entry.name); name.frame = NSRect(x: 0, y: 0, width: 320, height: 26)
        alert.accessoryView = name; alert.addButton(withTitle: L10n.tr("保存", "Save")); alert.addButton(withTitle: L10n.tr("取消", "Cancel"))
        if alert.runModal() == .alertFirstButtonReturn {
            do { try settings.library.rename(reference, name: name.stringValue); onChange(nil); reload(select: reference) }
            catch { showError(error) }
        }
    }
    @objc func deleteSelected() {
        guard let reference = selectedReference, let entry = settings.library.skin(reference) else { return }
        let alert = NSAlert(); alert.messageText = L10n.tr("删除「\(entry.name)」？", "Delete \"\(entry.name)\"?")
        alert.informativeText = L10n.tr("这会从皮肤库中移除该皮肤，原始图片不会被删除。正在使用时会切换为无皮肤。", "Removes this skin from your library without deleting your original files. Switches to None if active.")
        alert.alertStyle = .warning; alert.addButton(withTitle: L10n.tr("删除", "Delete")); alert.addButton(withTitle: L10n.tr("取消", "Cancel"))
        if alert.runModal() == .alertFirstButtonReturn {
            do { try settings.library.delete(reference); onChange(nil); reload() }
            catch { showError(error) }
        }
    }
    @objc func importPNG() { importSkin(mode: .single) }
    @objc func importAtlas() { importSkin(mode: .atlas) }
    @objc func replaceSelected() {
        guard let reference = selectedReference, settings.library.skin(reference) != nil else { return }
        let alert = NSAlert(); alert.messageText = L10n.tr("选择新的素材类型", "Choose Replacement Type")
        alert.informativeText = L10n.tr("替换会保留皮肤名称、选择和常驻位置。", "Replacement preserves skin name, selection, and pinned slot.")
        alert.addButton(withTitle: L10n.tr("单张 PNG", "Single PNG")); alert.addButton(withTitle: L10n.tr("动作模板", "12-Pose Folder")); alert.addButton(withTitle: L10n.tr("取消", "Cancel"))
        let response = alert.runModal()
        if response == .alertFirstButtonReturn { importSkin(mode: .single, replacing: reference) }
        if response == .alertSecondButtonReturn { importSkin(mode: .atlas, replacing: reference) }
    }
    private func importSkin(mode: CustomSkinMode, replacing reference: String? = nil) {
        let panel = NSOpenPanel(); panel.canChooseFiles = mode == .single; panel.canChooseDirectories = mode == .atlas
        panel.allowsMultipleSelection = false
        panel.title = mode == .single ? L10n.tr("选择皮肤 PNG", "Select Skin PNG") : L10n.tr("选择三张图集所在文件夹", "Select 3-Sheet Folder")
        panel.message = mode == .single
            ? L10n.tr("推荐透明背景、角色完整并留出边距。", "Transparent background with padding recommended.")
            : L10n.tr("文件夹中需要 basic.png、idle-1.png、idle-2.png。", "Folder must contain basic.png, idle-1.png, and idle-2.png.")
        if mode == .single { panel.allowedContentTypes = [.png] }
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            let draft = try SkinLibrary.inspect(url, mode: mode)
            let alert = NSAlert()
            alert.messageText = reference == nil ? L10n.tr("预览并导入皮肤", "Preview & Import Skin") : L10n.tr("预览并替换素材", "Preview & Replace Artwork")
            alert.informativeText = mode == .single
                ? L10n.tr("单张图使用通用动作，不会自动生成新的角色姿势。", "Single PNG uses generic motion and does not synthesize new poses.")
                : L10n.tr("12 个姿势将用于点击、上下滚动和随机待机。", "12 poses drive click, scroll up/down, and random idles.")
            let accessory = NSView(frame: NSRect(x: 0, y: 0, width: 360, height: 206))
            let image = NSImageView(frame: NSRect(x: 124, y: 78, width: 112, height: 112))
            image.image = draft.preview; image.imageScaling = .scaleProportionallyUpOrDown
            accessory.addSubview(image)
            let name = NSTextField(string: settings.library.skin(reference ?? "")?.name ?? url.deletingPathExtension().lastPathComponent)
            name.frame = NSRect(x: 0, y: 42, width: 360, height: 26); name.placeholderString = L10n.tr("皮肤名称（1—32 字）", "Skin name (1–32 chars)")
            name.setAccessibilityLabel(L10n.tr("皮肤名称", "Skin name")); accessory.addSubview(name)
            let note = label(draft.hasTransparency
                ? L10n.tr("透明背景 · 保存后不再依赖原图片位置", "Transparent background · Copied safely into app library")
                : L10n.tr("此图没有透明区域，方形背景会保留。", "No transparency detected; opaque background will be shown."), size: 12)
            note.frame = NSRect(x: 0, y: 0, width: 360, height: 34); accessory.addSubview(note)
            alert.accessoryView = accessory
            alert.addButton(withTitle: reference == nil ? L10n.tr("保存并使用", "Save & Use") : L10n.tr("替换并使用", "Replace & Use"))
            alert.addButton(withTitle: L10n.tr("取消", "Cancel"))
            while alert.runModal() == .alertFirstButtonReturn {
                do {
                    let entry = try settings.library.save(draft, name: name.stringValue, replacing: reference)
                    onChange(entry.reference); reload(select: entry.reference)
                    return
                } catch { showError(error) }
            }
        } catch { showError(error) }
    }
    @objc func exportTemplate() {
        let panel = NSSavePanel(); panel.nameFieldStringValue = L10n.tr("随指而行-皮肤模板.zip", "Sail-Pointer-Skin-Template.zip")
        panel.allowedContentTypes = [.zip]; panel.canCreateDirectories = true
        guard panel.runModal() == .OK, let destination = panel.url else { return }
        do {
            guard let resource = Bundle.main.url(forResource: "SkinTemplate", withExtension: "zip") else {
                throw SkinLibraryError(message: L10n.tr("模板包缺失，请重新安装应用。", "Template archive is missing. Please reinstall the app."))
            }
            try Data(contentsOf: resource).write(to: destination, options: .atomic)
        } catch { showError(error) }
    }
}
