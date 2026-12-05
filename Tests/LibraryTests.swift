import AppKit

@main struct LibraryTests {
    static func check(_ value: @autoclosure () -> Bool, _ message: String) { precondition(value(), message) }
    static func rejects(_ message: String, _ body: () throws -> Void) {
        do { try body(); fatalError(message) } catch { }
    }
    static func png(_ url: URL, width: Int = 512, height: Int = 512, empty: Bool = false,
                    opaque: Bool = false, oneCell: Bool = false) throws {
        let image = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: width, pixelsHigh: height, bitsPerSample: 8,
            samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
        memset(image.bitmapData!, 0, image.bytesPerRow * height)
        NSGraphicsContext.saveGraphicsState(); NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: image)
        if opaque { NSColor.white.setFill(); NSRect(x: 0, y: 0, width: width, height: height).fill() }
        else if !empty {
            for cell in 0..<(oneCell ? 1 : 4) {
                [NSColor.red, .green, .blue, .orange][cell].setFill()
                NSRect(x: CGFloat(cell % 2) * CGFloat(width) / 2 + 12,
                       y: CGFloat(cell / 2) * CGFloat(height) / 2 + 12,
                       width: CGFloat(width) / 2 - 24, height: CGFloat(height) / 2 - 24).fill()
            }
        }
        NSGraphicsContext.restoreGraphicsState()
        try image.representation(using: .png, properties: [:])!.write(to: url)
    }
    static func main() throws {
        _ = NSApplication.shared
        let root = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent(UUID().uuidString)
        let input = root.appendingPathComponent("input")
        try FileManager.default.createDirectory(at: input, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }
        let single = input.appendingPathComponent("single.png")
        try png(single, width: 256, height: 128)
        let draft = try SkinLibrary.inspect(single, mode: .single)
        check(draft.images[0].size == NSSize(width: 256, height: 128) && draft.hasTransparency, "Single preserves aspect and alpha")
        let opaque = input.appendingPathComponent("opaque.png"); try png(opaque, opaque: true)
        let opaqueDraft = try SkinLibrary.inspect(opaque, mode: .single)
        check(opaqueDraft.hasTransparency == false, "Opaque import must expose its background warning")
        let invalid = input.appendingPathComponent("invalid.png"); try Data("not PNG".utf8).write(to: invalid)
        rejects("Renamed non-PNG must fail") { _ = try SkinLibrary.inspect(invalid, mode: .single) }
        let empty = input.appendingPathComponent("empty.png"); try png(empty, empty: true)
        rejects("Empty image must fail") { _ = try SkinLibrary.inspect(empty, mode: .single) }
        let huge = input.appendingPathComponent("huge.png"); try png(huge, width: 2049, height: 64)
        rejects("Oversized decode must fail") { _ = try SkinLibrary.inspect(huge, mode: .single) }
        let tooLarge = input.appendingPathComponent("large.png"); try Data(repeating: 0, count: 16 * 1024 * 1024 + 1).write(to: tooLarge)
        rejects("Large file must fail before decode") { _ = try SkinLibrary.inspect(tooLarge, mode: .single) }
        let atlas = input.appendingPathComponent("atlas")
        try FileManager.default.createDirectory(at: atlas, withIntermediateDirectories: true)
        for name in SkinLibrary.atlasNames { try png(atlas.appendingPathComponent(name)) }
        let complete = try SkinLibrary.inspect(atlas, mode: .atlas)
        check(complete.images.count == 3 && complete.data.count == 3, "Full atlas imports all three sheets")
        try FileManager.default.removeItem(at: atlas.appendingPathComponent("idle-2.png"))
        rejects("Missing sheet must fail") { _ = try SkinLibrary.inspect(atlas, mode: .atlas) }
        try png(atlas.appendingPathComponent("idle-2.png"), width: 1024, height: 1024)
        rejects("Different sizes must fail") { _ = try SkinLibrary.inspect(atlas, mode: .atlas) }
        try png(atlas.appendingPathComponent("idle-2.png"), width: 513, height: 513)
        rejects("Odd cell size must fail") { _ = try SkinLibrary.inspect(atlas, mode: .atlas) }
        try png(atlas.appendingPathComponent("idle-2.png"), oneCell: true)
        rejects("Any empty action cell must fail") { _ = try SkinLibrary.inspect(atlas, mode: .atlas) }
        rejects("Blank names must fail") { _ = try SkinLibrary.checkedName("  ") }
        rejects("Names over 32 chars must fail") { _ = try SkinLibrary.checkedName(String(repeating: "猫", count: 33)) }

        let store = root.appendingPathComponent("store")
        let library = SkinLibrary(root: store)
        let first = try library.save(draft, name: " 测试猫 ")
        let second = try library.save(draft, name: "测试猫")
        check(first.id != second.id && library.skins.count == 2, "Same names must never overwrite")
        try library.pin(first.reference, replacing: 1)
        check(library.pinned == [SkinStyle.captain.reference, first.reference], "Pins use explicit slots")
        try library.rename(first.reference, name: "新名称")
        let oldFolder = library.skin(first.reference)!.folder
        let changed = try library.save(complete, name: "新名称", replacing: first.reference)
        check(changed.id == first.id && changed.folder != oldFolder && changed.mode == .atlas, "Replace preserves UUID and switches mode")
        check(library.pinned.contains(first.reference), "Replace preserves pins")
        check(!FileManager.default.fileExists(atPath: store.appendingPathComponent(oldFolder).path), "Old resources clean up only after successful replacement")
        try FileManager.default.removeItem(at: input)
        let restored = SkinLibrary(root: store)
        check(restored.skins.count == 2 && restored.title(first.reference) == "新名称", "Reload preserves names and entries")
        check(restored.images(first.reference)?.count == 3 && restored.images(second.reference)?.count == 1, "Moving originals never breaks saved resources")
        check(restored.thumbnail(first.reference) != nil, "Custom cards have a thumbnail")
        try restored.delete(first.reference)
        check(restored.skin(first.reference) == nil && restored.pinned == SkinLibrary.defaultPins, "Delete repairs pinned slots")
        check(SkinLibrary(root: store).skins.count == 1, "Delete persists")
        rejects("Replacing missing ID must fail") { _ = try restored.save(draft, name: "X", replacing: first.reference) }

        let slots = SkinLibrary(root: root.appendingPathComponent("slots"))
        let pinnedSkin = try slots.save(draft, name: "常驻删除验证")
        try slots.pin(pinnedSkin.reference, replacing: 0)
        try slots.delete(pinnedSkin.reference)
        check(slots.pinned == SkinLibrary.defaultPins, "Deleting slot 1 must not move the existing slot 2 skin")

        let corrupt = root.appendingPathComponent("corrupt")
        try FileManager.default.createDirectory(at: corrupt, withIntermediateDirectories: true)
        let badIndex = corrupt.appendingPathComponent("library.json")
        let badData = Data("{broken".utf8); try badData.write(to: badIndex)
        let damaged = SkinLibrary(root: corrupt)
        check(damaged.loadError != nil, "Damaged index must be reported")
        rejects("Damaged index must not be overwritten") { _ = try damaged.save(draft, name: "猫") }
        let remainingBadData = try Data(contentsOf: badIndex)
        check(remainingBadData == badData, "Damaged bytes remain intact")
        let index = store.appendingPathComponent("library.json")
        try FileManager.default.removeItem(at: index); try FileManager.default.createDirectory(at: index, withIntermediateDirectories: false)
        rejects("Failed index write must not change live data") { try restored.rename(second.reference, name: "不能写入") }
        check(restored.title(second.reference) == "测试猫", "Index failure leaves live model unchanged")
        let count = restored.skins.count
        rejects("Import must roll back new resource folder on write failure") { _ = try restored.save(draft, name: "失败") }
        check(restored.skins.count == count, "Import failure must not add a phantom skin")

        if CommandLine.arguments.count > 1 {
            let destination = root.appendingPathComponent("template")
            let task = Process(); task.executableURL = URL(fileURLWithPath: "/usr/bin/ditto")
            task.arguments = ["-x", "-k", CommandLine.arguments[1], destination.path]
            try task.run(); task.waitUntilExit(); check(task.terminationStatus == 0, "Template ZIP must extract")
            let template = destination.appendingPathComponent("随指而行-皮肤模板")
            let example = try SkinLibrary.inspect(template.appendingPathComponent("小白猫示例"), mode: .atlas)
            check(example.images.count == 3, "Downloaded example must be directly importable")
            rejects("Unpainted template must explain the missing character") { _ = try SkinLibrary.inspect(template, mode: .atlas) }
            let singleURL = template.appendingPathComponent("单图模板/小白猫-透明单图.png")
            let transparentSingle = try SkinLibrary.inspect(singleURL, mode: .single)
            check(transparentSingle.hasTransparency && transparentSingle.images[0].size == NSSize(width: 512, height: 512), "Single template must preserve a real transparent background")
            let singlePixels = NSBitmapImageRep(data: transparentSingle.data[0])!
            for point in [(0, 0), (511, 0), (0, 511), (511, 511)] {
                check(singlePixels.colorAt(x: point.0, y: point.1)!.alphaComponent == 0, "All four corners of single template must be transparent")
            }
            let readme = try Data(contentsOf: template.appendingPathComponent("使用说明.md"))
            check(!readme.starts(with: [0xEF, 0xBB, 0xBF]) && String(data: readme, encoding: .utf8) != nil, "Template guide must be UTF-8 without BOM")
        }
        print("LIBRARY PASS: PNG validation, all 12 cells, size limits, same-name imports, atomic persistence, stable replacement IDs, pins, deletion, original independence, index failure rollback and exported template")
    }
}
