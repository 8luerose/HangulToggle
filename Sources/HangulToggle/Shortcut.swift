import Carbon

/// 앱에서 쓰는 단축키 목록. 번호는 어떤 단축키가 눌렸는지 구분하는 데 쓴다.
enum Shortcut: UInt32, CaseIterable {
    case toggleInput = 1
    case showAllScreens = 2

    var title: String {
        switch self {
        case .toggleInput: return "Shift + Space"
        case .showAllScreens: return "Control + Shift + ↑"
        }
    }

    var keyCode: Int {
        switch self {
        case .toggleInput: return kVK_Space
        case .showAllScreens: return kVK_UpArrow
        }
    }

    var modifiers: Int {
        switch self {
        case .toggleInput: return shiftKey
        case .showAllScreens: return controlKey | shiftKey
        }
    }
}
