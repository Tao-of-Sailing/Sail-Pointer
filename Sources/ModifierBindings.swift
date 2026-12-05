import AppKit

enum PointerEffect: String, CaseIterable {
    case none, highlighter, laser, spotlight
    static let assignable: [PointerEffect] = [.highlighter, .laser, .spotlight]
    var title: String {
        switch self {
        case .none: return "关闭"
        case .highlighter: return "荧光笔"
        case .laser: return "激光笔"
        case .spotlight: return "聚光灯"
        }
    }
}

struct ModifierChord {
    static let flags: [NSEvent.ModifierFlags] = [.control, .option, .command, .shift]
    static let symbols = ["⌃", "⌥", "⌘", "⇧"]
    static func mask(_ flags: NSEvent.ModifierFlags) -> Int {
        Self.flags.enumerated().reduce(0) { $0 | (flags.contains($1.element) ? 1 << $1.offset : 0) }
    }
    static func title(_ mask: Int) -> String {
        if mask == 0 { return "未绑定" }
        let symbols = Self.symbols.enumerated().filter { mask & (1 << $0.offset) != 0 }.map(\.element).joined()
        let names = [1: "Control", 2: "Option", 4: "Command", 8: "Shift"]
        return names[mask].map { "\(symbols) \($0)" } ?? "\(symbols) 组合键"
    }
    static let choices = [0, 1, 2, 4, 8, 3, 5, 9, 6, 10, 12, 7, 11, 13, 14, 15]
}

struct ModifierBindings {
    private(set) var keys: [Int]
    init(stored: [Int]? = nil) {
        if let stored, stored.count == 3, stored.allSatisfy({ (0...15).contains($0) }),
           Set(stored.filter { $0 != 0 }).count == stored.filter({ $0 != 0 }).count {
            keys = stored
        } else { keys = [1, 2, 4] }
    }
    @discardableResult
    mutating func set(_ key: Int, for effect: PointerEffect) -> Bool {
        guard (0...15).contains(key), let index = PointerEffect.assignable.firstIndex(of: effect),
              key == 0 || !keys.enumerated().contains(where: { $0.offset != index && $0.element == key }) else { return false }
        keys[index] = key
        return true
    }
    func effect(for flags: NSEvent.ModifierFlags) -> PointerEffect {
        let key = ModifierChord.mask(flags)
        guard key != 0, let index = keys.firstIndex(of: key) else { return .none }
        return PointerEffect.assignable[index]
    }
    var summary: String {
        zip(keys, PointerEffect.assignable).filter { $0.0 != 0 }.map {
            "\(ModifierChord.title($0.0).components(separatedBy: " ")[0]) \($0.1.title)"
        }.joined(separator: " · ")
    }
}
