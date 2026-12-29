import XCTest
import AppKit

/// 전용 전환 키(한/영 키, 직접 지정한 키)의 라우팅.
class DedicatedToggleKeyTests: XCTestCase {

    private let f18: UInt16 = 79
    private let custom = ToggleKey.custom(keyCode: 79)
    private let shortcutModifiers: [NSEvent.ModifierFlags] = [.command, .control, .option]

    private func route(
        _ keyCode: UInt16, _ modifiers: NSEvent.ModifierFlags = [],
        isRepeat: Bool = false, mode: InputMode, toggleKey: ToggleKey
    ) -> KeyDownAction {
        routeKeyDown(
            keyCode: keyCode, characters: "\u{F715}",
            modifiers: modifiers.union(.function), isRepeat: isRepeat, engineMode: mode, toggleKey: toggleKey)
    }

    private func send(
        _ press: inout DedicatedToggleKeyPress, _ type: CGEventType,
        _ modifiers: NSEvent.ModifierFlags = [], keyCode: UInt16 = 79,
        isRepeat: Bool = false, toggleKey: ToggleKey = .custom(keyCode: 79), canToggle: Bool = true
    ) -> DedicatedToggleKeyAction {
        press.handle(
            type, keyCode: keyCode, modifiers: modifiers.union(.function),
            isRepeat: isRepeat, toggleKey: toggleKey, canToggle: canToggle)
    }

    // MARK: - IMK 폴백 경로

    func testCustomKeyRoutesToToggleInBothModes() {
        XCTAssertEqual(route(f18, mode: .korean, toggleKey: custom), .customKeyToggle)
        XCTAssertEqual(route(f18, mode: .english, toggleKey: custom), .customKeyToggle)
    }

    func testCustomKeyWithShiftRoutesToToggle() {
        XCTAssertEqual(route(f18, .shift, mode: .korean, toggleKey: custom), .customKeyToggle)
        XCTAssertEqual(route(f18, .shift, mode: .english, toggleKey: custom), .customKeyToggle)
    }

    func testCustomKeyWithShortcutModifierDoesNotRouteToToggle() {
        for modifiers in shortcutModifiers {
            for mode in [InputMode.korean, .english] {
                XCTAssertNotEqual(
                    route(f18, modifiers, mode: mode, toggleKey: custom), .customKeyToggle)
            }
        }
    }

    func testOtherKeysDoNotRouteToCustomToggle() {
        XCTAssertEqual(route(80, mode: .english, toggleKey: custom), .passToSystem)
        XCTAssertEqual(route(f18, mode: .english, toggleKey: .rightCommand), .passToSystem)
    }

    // MARK: - CGEventTap 경로

    func testPressTogglesOnceAndConsumesDownAndUp() {
        var press = DedicatedToggleKeyPress()
        XCTAssertEqual(send(&press, .keyDown), .toggle)
        XCTAssertEqual(send(&press, .keyUp), .consume)
        XCTAssertEqual(send(&press, .keyDown), .toggle)
    }

    func testPressWithShiftToggles() {
        var press = DedicatedToggleKeyPress()
        XCTAssertEqual(send(&press, .keyDown, .shift), .toggle)
        XCTAssertEqual(send(&press, .keyUp, .shift), .consume)
    }

    func testPressWithShortcutModifierPassesDownAndUp() {
        for modifiers in shortcutModifiers {
            var press = DedicatedToggleKeyPress()
            XCTAssertEqual(send(&press, .keyDown, modifiers), .pass)
            // modifier를 먼저 떼도, 앱이 받은 keyDown의 짝은 앱에 전달되어야 한다.
            XCTAssertEqual(send(&press, .keyUp), .pass)
        }
    }

    func testKeyUpIsConsumedEvenIfModifierWasPressedMeanwhile() {
        var press = DedicatedToggleKeyPress()
        XCTAssertEqual(send(&press, .keyDown), .toggle)
        XCTAssertEqual(send(&press, .keyUp, .command), .consume)
    }

    func testRolloverLetterPassesWhileToggleKeyIsHeld() {
        var press = DedicatedToggleKeyPress()
        XCTAssertEqual(send(&press, .keyDown), .toggle)
        XCTAssertEqual(send(&press, .keyDown, keyCode: 0), .pass)
        XCTAssertEqual(send(&press, .keyUp, keyCode: 0), .pass)
        XCTAssertEqual(send(&press, .keyUp), .consume)
    }

    func testPressPassesWhenNoClientCanToggle() {
        var press = DedicatedToggleKeyPress()
        XCTAssertEqual(send(&press, .keyDown, canToggle: false), .pass)
        XCTAssertEqual(send(&press, .keyUp), .pass)
    }

    func testHangulKeyTogglesWithAnyModifier() {
        for modifiers in shortcutModifiers + [[], .shift] {
            var press = DedicatedToggleKeyPress()
            XCTAssertEqual(
                send(&press, .keyDown, modifiers, keyCode: KeyCode.hangul, toggleKey: .hangulKey),
                .toggle)
            XCTAssertEqual(
                send(&press, .keyUp, modifiers, keyCode: KeyCode.hangul, toggleKey: .hangulKey),
                .consume)
        }
    }

    func testOtherToggleKeysPass() {
        for toggleKey in [ToggleKey.rightCommand, .shiftSpace, .capsLock] {
            var press = DedicatedToggleKeyPress()
            XCTAssertEqual(send(&press, .keyDown, toggleKey: toggleKey), .pass)
        }
    }

    // MARK: - 자동 반복

    func testRepeatRoutesToConsumeInBothModes() {
        for mode in [InputMode.korean, .english] {
            XCTAssertEqual(
                route(f18, isRepeat: true, mode: mode, toggleKey: custom), .consumeToggleKeyRepeat)
            XCTAssertEqual(
                route(KeyCode.hangul, isRepeat: true, mode: mode, toggleKey: .hangulKey),
                .consumeToggleKeyRepeat)
        }
    }

    func testRepeatIsConsumedWithoutToggling() {
        for (keyCode, toggleKey) in [(f18, custom), (KeyCode.hangul, ToggleKey.hangulKey)] {
            var press = DedicatedToggleKeyPress()
            XCTAssertEqual(send(&press, .keyDown, keyCode: keyCode, toggleKey: toggleKey), .toggle)
            for _ in 0..<3 {
                XCTAssertEqual(
                    send(&press, .keyDown, keyCode: keyCode, isRepeat: true, toggleKey: toggleKey),
                    .consume)
            }
            XCTAssertEqual(send(&press, .keyUp, keyCode: keyCode, toggleKey: toggleKey), .consume)
        }
    }

    func testRepeatIsConsumedEvenIfModifierWasPressedMeanwhile() {
        var press = DedicatedToggleKeyPress()
        XCTAssertEqual(send(&press, .keyDown), .toggle)
        XCTAssertEqual(send(&press, .keyDown, .command, isRepeat: true), .consume)
    }

    func testRepeatOfOtherKeysPasses() {
        var press = DedicatedToggleKeyPress()
        XCTAssertEqual(send(&press, .keyDown, keyCode: 0, isRepeat: true), .pass)
        XCTAssertEqual(route(80, isRepeat: true, mode: .english, toggleKey: custom), .passToSystem)
    }

    /// 탭이 잠시 비활성화돼 keyUp을 놓쳐도 다음 단축키의 짝이 깨지지 않는다.
    func testMissedKeyUpDoesNotAffectNextShortcut() {
        var press = DedicatedToggleKeyPress()
        XCTAssertEqual(send(&press, .keyDown), .toggle)
        XCTAssertEqual(send(&press, .keyDown, .command), .pass)
        XCTAssertEqual(send(&press, .keyUp, .command), .pass)
    }
}
