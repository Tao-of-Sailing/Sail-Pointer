import AppKit
import ImageIO
import UniformTypeIdentifiers

enum SkinStyle: Int, CaseIterable {
    case none = 0, whale = 1, captain = 2, whiteCat = 3, custom = 4, hamster = 5
    static let displayOrder: [SkinStyle] = [.none, .captain, .whale, .whiteCat, .hamster]
    var reference: String { "builtin:\(rawValue)" }
    var title: String {
        switch self {
        case .none: return "无皮肤"
        case .whale: return "肥鱼鲸鲸"
        case .captain: return "船长阿渡"
        case .whiteCat: return "小白喵喵"
        case .hamster: return "鼠鼠布丁"
        case .custom: return "自定义皮肤"
        }
    }
    static func builtin(_ reference: String) -> SkinStyle? {
        displayOrder.first { $0.reference == reference }
    }
}

enum CustomSkinMode: String, Codable { case single, atlas }
struct CustomSkin: Codable, Equatable {
    let id: String
    var name: String
    let mode: CustomSkinMode
    let folder: String
    var reference: String { "custom:\(id)" }
}
struct SkinLibraryError: LocalizedError {
    let message: String
    var errorDescription: String? { message }
}
struct SkinDraft {
    let mode: CustomSkinMode
    let data: [Data]
    let images: [NSImage]
    let hasTransparency: Bool
    var preview: NSImage {
        let image = images[0]
        let source = mode == .single ? NSRect(origin: .zero, size: image.size) :
            NSRect(x: 0, y: image.size.height / 2, width: image.size.width / 2, height: image.size.height / 2)
        return NSImage(size: NSSize(width: 128, height: 128), flipped: false) { box in
            let scale = min(box.width / source.width, box.height / source.height)
            let size = NSSize(width: source.width * scale, height: source.height * scale)
            image.draw(in: NSRect(x: (box.width - size.width) / 2, y: (box.height - size.height) / 2,
                                 width: size.width, height: size.height), from: source, operation: .sourceOver, fraction: 1)
            return true
        }
    }
}

final class SkinLibrary {
    static let atlasNames = ["basic.png", "idle-1.png", "idle-2.png"]
    static let defaultPins = [SkinStyle.captain.reference, SkinStyle.whale.reference]
    struct Index: Codable {
        var version = 1
        var skins: [CustomSkin] = []
        var pinned: [String] = SkinLibrary.defaultPins
    }
    let root: URL
    private(set) var skins: [CustomSkin] = []
    private(set) var pinned = defaultPins
    private(set) var revision = 0
    private(set) var loadError: String?
    private var activeFolder: String?
    private var activeImages: [NSImage] = []
    private var thumbnails: [String: NSImage] = [:]

    init(root: URL = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("随指而行/Skins", isDirectory: true)) {
        self.root = root
        let index = root.appendingPathComponent("library.json")
        guard FileManager.default.fileExists(atPath: index.path) else { return }
        do {
            let saved = try JSONDecoder().decode(Index.self, from: Data(contentsOf: index))
            guard saved.version == 1, Set(saved.skins.map(\.id)).count == saved.skins.count,
                  saved.skins.allSatisfy({ UUID(uuidString: $0.id) != nil && UUID(uuidString: $0.folder) != nil }) else {
                throw SkinLibraryError(message: "皮肤库索引格式不受支持。")
            }
            skins = saved.skins
            pinned = normalized(saved.pinned, skins: skins)
        } catch {
            loadError = "皮肤库无法读取，原索引未被覆盖。请备份 \(index.path) 后修复或移走该文件，再重新启动。\n\(error.localizedDescription)"
        }
    }
    func skin(_ reference: String) -> CustomSkin? { skins.first { $0.reference == reference } }
    func title(_ reference: String) -> String { SkinStyle.builtin(reference)?.title ?? skin(reference)?.name ?? "皮肤不可用" }
    var references: [String] { SkinStyle.displayOrder.dropFirst().map(\.reference) + skins.map(\.reference) }
    func files(_ skin: CustomSkin) -> [URL] {
        let folder = root.appendingPathComponent(skin.folder, isDirectory: true)
        return (skin.mode == .single ? ["single.png"] : Self.atlasNames).map { folder.appendingPathComponent($0) }
    }
    func images(_ reference: String) -> [NSImage]? {
        guard let skin = skin(reference) else { return nil }
        if activeFolder == skin.folder { return activeImages }
        let urls = files(skin)
        let images = urls.compactMap { NSImage(contentsOf: $0) }
        guard images.count == urls.count else { return nil }
        activeFolder = skin.folder; activeImages = images
        return images
    }
    func thumbnail(_ reference: String) -> NSImage? {
        guard let skin = skin(reference) else { return nil }
        if let cached = thumbnails[skin.folder] { return cached }
        guard let url = files(skin).first,
              let source = CGImageSourceCreateWithURL(url as CFURL, nil),
              let cg = CGImageSourceCreateThumbnailAtIndex(source, 0, [kCGImageSourceCreateThumbnailFromImageAlways: true,
                  kCGImageSourceThumbnailMaxPixelSize: 512] as CFDictionary) else { return nil }
        let image = NSImage(cgImage: cg, size: NSSize(width: cg.width, height: cg.height))
        thumbnails[skin.folder] = image
        return image
    }
    private func normalized(_ pins: [String], skins: [CustomSkin]) -> [String] {
        let valid = Set(SkinStyle.displayOrder.dropFirst().map(\.reference) + skins.map(\.reference))
        var result = ["", ""]
        for (slot, reference) in pins.prefix(2).enumerated() where valid.contains(reference) && !result.contains(reference) {
            result[slot] = reference
        }
        for slot in result.indices where result[slot].isEmpty {
            result[slot] = (Self.defaultPins + [SkinStyle.whiteCat.reference]).first { !result.contains($0) }!
        }
        return result
    }
    private func commit(_ entries: [CustomSkin], pins: [String]) throws {
        if let loadError { throw SkinLibraryError(message: loadError) }
        let fixed = normalized(pins, skins: entries)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        let encoder = JSONEncoder(); encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        try encoder.encode(Index(skins: entries, pinned: fixed)).write(to: root.appendingPathComponent("library.json"), options: .atomic)
        skins = entries; pinned = fixed; revision += 1
        activeFolder = nil; activeImages = []; thumbnails.removeAll()
    }
    static func inspect(_ url: URL, mode: CustomSkinMode) throws -> SkinDraft {
        let urls = mode == .single ? [url] : atlasNames.map { url.appendingPathComponent($0) }
        var data: [Data] = [], images: [NSImage] = [], size: NSSize?
        var transparent = true
        for file in urls {
            guard file.pathExtension.lowercased() == "png",
                  let bytes = try? file.resourceValues(forKeys: [.fileSizeKey, .isRegularFileKey]), bytes.isRegularFile == true,
                  let count = bytes.fileSize, count <= 16 * 1024 * 1024 else {
                throw SkinLibraryError(message: "\(file.lastPathComponent)：需要完整的 PNG 文件，每张不超过 16 MiB。")
            }
            let contents = try Data(contentsOf: file)
            guard let source = CGImageSourceCreateWithData(contents as CFData, nil),
                  CGImageSourceGetType(source) as String? == UTType.png.identifier,
                  CGImageSourceGetStatus(source) == .statusComplete,
                  let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
                  let width = properties[kCGImagePropertyPixelWidth] as? Int,
                  let height = properties[kCGImagePropertyPixelHeight] as? Int,
                  (32...2048).contains(width), (32...2048).contains(height),
                  let cg = CGImageSourceCreateImageAtIndex(source, 0, nil) else {
                throw SkinLibraryError(message: "\(file.lastPathComponent)：PNG 无法解码，或宽高不在 32—2048 px 范围。")
            }
            let current = NSSize(width: width, height: height)
            if mode == .atlas && (width != height || width < 512 || width % 2 != 0 || (size != nil && size != current)) {
                throw SkinLibraryError(message: "\(file.lastPathComponent)：三张图必须同尺寸，边长为 512—2048 px 的偶数，采用正方形 2×2 排版。")
            }
            var sample = [UInt8](repeating: 0, count: 128 * 128 * 4)
            sample.withUnsafeMutableBytes { buffer in
                let context = CGContext(data: buffer.baseAddress, width: 128, height: 128, bitsPerComponent: 8,
                    bytesPerRow: 128 * 4, space: CGColorSpaceCreateDeviceRGB(),
                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue | CGBitmapInfo.byteOrder32Big.rawValue)!
                context.draw(cg, in: CGRect(x: 0, y: 0, width: 128, height: 128))
            }
            let alpha = stride(from: 3, to: sample.count, by: 4).map { sample[$0] }
            guard alpha.contains(where: { $0 > 0 }) else { throw SkinLibraryError(message: "\(file.lastPathComponent)：图片完全透明，请先画入角色。") }
            if mode == .atlas {
                for row in 0..<2 {
                    for column in 0..<2 {
                        let visible = (row * 64..<(row + 1) * 64).contains { y in
                            (column * 64..<(column + 1) * 64).contains { x in sample[(y * 128 + x) * 4 + 3] > 0 }
                        }
                        guard visible else { throw SkinLibraryError(message: "\(file.lastPathComponent)：某个动作格完全透明，请补全四格角色。") }
                    }
                }
            }
            transparent = transparent && alpha.contains(where: { $0 < 250 })
            data.append(contents); images.append(NSImage(cgImage: cg, size: current)); size = current
        }
        return SkinDraft(mode: mode, data: data, images: images, hasTransparency: transparent)
    }
    static func checkedName(_ name: String) throws -> String {
        let name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty, name.count <= 32 else { throw SkinLibraryError(message: "皮肤名称需要 1—32 个字符。") }
        return name
    }
    @discardableResult
    func save(_ draft: SkinDraft, name: String, replacing reference: String? = nil) throws -> CustomSkin {
        let name = try Self.checkedName(name)
        if let loadError { throw SkinLibraryError(message: loadError) }
        let old = reference.flatMap(skin)
        if reference != nil && old == nil { throw SkinLibraryError(message: "只能替换已有的自定义皮肤。") }
        let entry = CustomSkin(id: old?.id ?? UUID().uuidString, name: name, mode: draft.mode, folder: UUID().uuidString)
        let directory = root.appendingPathComponent(entry.folder, isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        do {
            let names = draft.mode == .single ? ["single.png"] : Self.atlasNames
            for (name, data) in zip(names, draft.data) { try data.write(to: directory.appendingPathComponent(name), options: .atomic) }
            var entries = skins
            if let index = entries.firstIndex(where: { $0.id == entry.id }) { entries[index] = entry } else { entries.append(entry) }
            try commit(entries, pins: pinned)
        } catch {
            try? FileManager.default.removeItem(at: directory)
            throw error
        }
        if let old { try? FileManager.default.removeItem(at: root.appendingPathComponent(old.folder)) }
        return entry
    }
    func rename(_ reference: String, name: String) throws {
        guard let index = skins.firstIndex(where: { $0.reference == reference }) else { return }
        var entries = skins; entries[index].name = try Self.checkedName(name)
        try commit(entries, pins: pinned)
    }
    func delete(_ reference: String) throws {
        guard let old = skin(reference) else { return }
        try commit(skins.filter { $0.id != old.id }, pins: pinned.map { $0 == reference ? "" : $0 })
        try? FileManager.default.removeItem(at: root.appendingPathComponent(old.folder))
    }
    func pin(_ reference: String, replacing slot: Int) throws {
        guard references.contains(reference), pinned.indices.contains(slot) else { throw SkinLibraryError(message: "无法固定此皮肤。") }
        if pinned.contains(reference) { return }
        var pins = pinned; pins[slot] = reference
        try commit(skins, pins: pins)
    }
}
