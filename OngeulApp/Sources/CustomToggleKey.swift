import AppKit

/// 사용자가 직접 지정할 수 있는 전환 키.
///
/// 전환 키는 이벤트를 소비하므로 글자·숫자·Space·Return·Tab·Escape·Delete·방향키를
/// 허용하면 타이핑이 깨진다. 글자를 만들지 않는 키만 허용한다.
enum CustomToggleKey {
    static let labels: [UInt16: String] = [
        122: "F1", 120: "F2", 99: "F3", 118: "F4", 96: "F5",
        97: "F6", 98: "F7", 100: "F8", 101: "F9", 109: "F10",
        103: "F11", 111: "F12", 105: "F13", 107: "F14", 113: "F15",
        106: "F16", 64: "F17", 79: "F18", 80: "F19", 90: "F20",
        114: "Help / Insert", 110: "Menu",
        102: "Eisu (英数)", KeyCode.hangul: "Kana (かな)",
    ]

    static func isAssignable(_ keyCode: UInt16) -> Bool {
        labels[keyCode] != nil
    }
}

/// 설정 패널에서 전환 키를 녹화하는 동안 누른 키를 어떻게 처리할지.
enum ToggleKeyRecordingOutcome: Equatable {
    case accept(ToggleKey)
    case cancel
    case keepRecording

    static func forKeyDown(
        keyCode: UInt16, modifiers: NSEvent.ModifierFlags
    ) -> ToggleKeyRecordingOutcome {
        if keyCode == KeyCode.escape { return .cancel }
        // 키 조합은 저장할 수 없으므로, 조합에서 키만 떼어 저장하지 않는다.
        guard modifiers.isDisjoint(with: [.command, .control, .option]),
              CustomToggleKey.isAssignable(keyCode) else { return .keepRecording }
        return .accept(.custom(keyCode: keyCode))
    }
}
