import Foundation

enum AppLanguage: String, CaseIterable {
    case system
    case zh
    case en

    var isChinese: Bool {
        switch self {
        case .zh: return true
        case .en: return false
        case .system:
            return Locale.preferredLanguages.first?.lowercased().hasPrefix("zh") ?? false
        }
    }
}

enum L10n {
    static var preference: AppLanguage = {
        if let index = CommandLine.arguments.firstIndex(of: "--qa-lang"),
           index + 1 < CommandLine.arguments.count,
           let explicit = AppLanguage(rawValue: CommandLine.arguments[index + 1]) {
            return explicit
        }
        if CommandLine.arguments.contains("--self-test") {
            return .zh
        }
        if let saved = UserDefaults.standard.string(forKey: "appLanguage"),
           let parsed = AppLanguage(rawValue: saved) {
            return parsed
        }
        return .system
    }()

    static var isChinese: Bool { preference.isChinese }

    static func tr(_ zh: String, _ en: String) -> String {
        isChinese ? zh : en
    }

    static var appName: String { tr("随指而行", "Sail-Pointer") }

    static func skinTitle(_ style: SkinStyle) -> String {
        switch style {
        case .none: return tr("无皮肤", "None")
        case .whale: return tr("肥鱼鲸鲸", "Chubby Whale")
        case .captain: return tr("船长阿渡", "Captain A'du")
        case .whiteCat: return tr("小白喵喵", "Snowball Cat")
        case .hamster: return tr("鼠鼠布丁", "Pudding Hamster")
        case .custom: return tr("自定义皮肤", "Custom Skin")
        }
    }

    static func libraryTitle(_ library: SkinLibrary, reference: String) -> String {
        if let builtin = SkinStyle.builtin(reference) {
            return skinTitle(builtin)
        }
        return library.skin(reference)?.name ?? tr("皮肤不可用", "Skin Unavailable")
    }

    static func effectTitle(_ effect: PointerEffect) -> String {
        switch effect {
        case .none: return tr("关闭", "Off")
        case .highlighter: return tr("荧光笔", "Highlighter")
        case .laser: return tr("激光笔", "Laser")
        case .spotlight: return tr("聚光灯", "Spotlight")
        }
    }

    static func chordTitle(_ mask: Int) -> String {
        if mask == 0 { return tr("未绑定", "Unbound") }
        let symbols = ModifierChord.symbols.enumerated()
            .filter { mask & (1 << $0.offset) != 0 }
            .map(\.element)
            .joined()
        let names = [1: "Control", 2: "Option", 4: "Command", 8: "Shift"]
        return names[mask].map { "\(symbols) \($0)" } ?? tr("\(symbols) 组合键", "\(symbols) Chord")
    }

    static func bindingsSummary(_ bindings: ModifierBindings) -> String {
        zip(bindings.keys, PointerEffect.assignable).filter { $0.0 != 0 }.map {
            "\(chordTitle($0.0).components(separatedBy: " ")[0]) \(effectTitle($0.1))"
        }.joined(separator: " · ")
    }

    static func paletteName(at index: Int) -> String {
        switch index {
        case 0: return tr("琥珀", "Amber")
        case 1: return tr("青绿", "Teal")
        case 2: return tr("洋红", "Magenta")
        default: return Palette.all.indices.contains(index) ? Palette.all[index].name : ""
        }
    }

    static func errorMessage(_ error: Error) -> String {
        let message = error.localizedDescription
        if isChinese { return message }
        if message == "皮肤素材无法读取，请在管理窗口中替换素材。" {
            return "Unable to load skin artwork. Please replace the artwork in Skin Workshop."
        }
        if message == "皮肤名称需要 1—32 个字符。" {
            return "Skin name must be 1 to 32 characters."
        }
        if message == "只能替换已有的自定义皮肤。" {
            return "Only existing custom skins can be replaced."
        }
        if message == "无法固定此皮肤。" {
            return "Unable to pin this skin."
        }
        if message == "皮肤库索引格式不受支持。" {
            return "Unsupported skin library index format."
        }
        if message == "模板包缺失，请重新安装应用。" {
            return "Template archive is missing. Please reinstall the app."
        }
        if message.contains("需要完整的 PNG 文件，每张不超过 16 MiB") {
            let prefix = message.components(separatedBy: "：").first ?? "File"
            return "\(prefix): Requires a valid PNG file under 16 MiB."
        }
        if message.contains("PNG 无法解码，或宽高不在 32—2048 px 范围") {
            let prefix = message.components(separatedBy: "：").first ?? "File"
            return "\(prefix): Cannot decode PNG, or size is outside 32–2048 px."
        }
        if message.contains("三张图必须同尺寸，边长为 512—2048 px 的偶数") {
            let prefix = message.components(separatedBy: "：").first ?? "File"
            return "\(prefix): All 3 sheets must be matching squares (even side 512–2048 px, 2×2 grid)."
        }
        if message.contains("图片完全透明，请先画入角色") {
            let prefix = message.components(separatedBy: "：").first ?? "File"
            return "\(prefix): Image is completely transparent. Please draw a character first."
        }
        if message.contains("某个动作格完全透明，请补全四格角色") {
            let prefix = message.components(separatedBy: "：").first ?? "File"
            return "\(prefix): One or more 2×2 action cells are empty. Please fill all 4 cells."
        }
        if message.contains("皮肤库无法读取，原索引未被覆盖") {
            return "Unable to read the skin library; existing index was preserved intact.\n\(message)"
        }
        return message
    }
}
