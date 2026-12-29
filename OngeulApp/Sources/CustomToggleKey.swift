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
