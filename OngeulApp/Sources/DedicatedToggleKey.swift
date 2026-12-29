import AppKit

extension ToggleKey {
    /// 이 이벤트가 전용 전환 키(한/영 키, 직접 지정한 키)의 전환 입력인지.
    ///
    /// 직접 지정한 키는 ⌘F5 같은 단축키에도 쓰이므로 ⌘/⌃/⌥와 함께면 전환 입력이 아니다.
    /// 한/영 키는 다른 기능이 없으므로 modifier를 가리지 않는다.
    func isDedicatedToggle(keyCode: UInt16, modifiers: NSEvent.ModifierFlags) -> Bool {
        switch self {
        case .hangulKey:
            return keyCode == KeyCode.hangul
        case .custom(let customKeyCode):
            return keyCode == customKeyCode
                && modifiers.isDisjoint(with: [.command, .control, .option])
        default:
            return false
        }
    }
}

/// 전용 전환 키 이벤트를 CGEventTap이 어떻게 처리할지.
enum DedicatedToggleKeyAction: Equatable {
    case pass
    case toggle
    case consume
}

/// 전용 전환 키의 누름 하나를 추적한다.
///
/// keyUp은 짝이 되는 keyDown을 소비했을 때만 소비한다. 누르는 동안 modifier가 바뀌어도
/// 앱이 keyDown이나 keyUp 한쪽만 받는 일이 없게 하기 위해서다.
struct DedicatedToggleKeyPress {
    private var consumedKeyCode: UInt16?

    /// - Parameter canToggle: 전환을 적용할 살아있는 client가 있는지. 전환 입력일 때만 평가한다.
    ///   없으면 통과시켜 IMK 폴백(routeKeyDown)이 처리하게 한다 (doc 33).
    mutating func handle(
        _ type: CGEventType,
        keyCode: UInt16,
        modifiers: NSEvent.ModifierFlags,
        isRepeat: Bool,
        toggleKey: ToggleKey,
        canToggle: @autoclosure () -> Bool
    ) -> DedicatedToggleKeyAction {
        switch type {
        case .keyDown:
            if consumedKeyCode == keyCode {
                if isRepeat { return .consume }
                // keyUp을 놓친 이전 누름의 상태를 버린다.
                consumedKeyCode = nil
            }
            guard toggleKey.isDedicatedToggle(keyCode: keyCode, modifiers: modifiers),
                  canToggle() else { return .pass }
            // 누르고 있는 동안(Karabiner의 CapsLock → F18 등) 모드가 계속 뒤집히지 않게 한다.
            if isRepeat { return .consume }
            consumedKeyCode = keyCode
            return .toggle
        case .keyUp:
            guard consumedKeyCode == keyCode else { return .pass }
            consumedKeyCode = nil
            return .consume
        default:
            return .pass
        }
    }
}
