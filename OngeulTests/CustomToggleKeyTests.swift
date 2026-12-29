import XCTest
import AppKit

/// 사용자가 직접 지정한 전환 키 (`ToggleKey.custom`).
class CustomToggleKeyTests: XCTestCase {

    private let f18: UInt16 = 79

    // MARK: - 저장 형식

    func testCustomKeyRoundTripsThroughRawValue() {
        let key = ToggleKey(rawValue: "custom:79")
        XCTAssertEqual(key, .custom(keyCode: f18))
        XCTAssertEqual(key?.rawValue, "custom:79")
    }

    func testMalformedCustomRawValueDoesNotParse() {
        for raw in ["custom", "custom:", "custom:abc", "custom:-1", "custom:+79",
                    "custom:079", "custom: 79", "custom:79 ", "custom:70000", "Custom:79"] {
            XCTAssertNil(ToggleKey(rawValue: raw), raw)
        }
    }

    func testRefusedKeyDoesNotParse() {
        let refused: [UInt16] = [
            0, 18, KeyCode.space, KeyCode.enter, 48, KeyCode.escape, KeyCode.backspace, 117,
            KeyCode.arrowLeft, KeyCode.arrowUp, KeyCode.rightCommand, KeyCode.capsLock,
        ]
        for keyCode in refused {
            XCTAssertNil(ToggleKey(rawValue: "custom:\(keyCode)"), "\(keyCode)")
        }
    }

    func testAssignableKeysParse() {
        let functionKeys: [UInt16] = [
            122, 120, 99, 118, 96, 97, 98, 100, 101, 109,
            103, 111, 105, 107, 113, 106, 64, 79, 80, 90,
        ]
        for keyCode in functionKeys + [114, 110, 102, 104] {
            XCTAssertEqual(
                ToggleKey(rawValue: "custom:\(keyCode)"), .custom(keyCode: keyCode), "\(keyCode)")
        }
    }

    func testPresetRawValuesAreUnchanged() {
        let presets: [(String, ToggleKey)] = [
            ("rightCommand", .rightCommand), ("rightOption", .rightOption),
            ("leftShift", .leftShift), ("rightShift", .rightShift),
            ("shiftSpace", .shiftSpace), ("capsLock", .capsLock), ("hangulKey", .hangulKey),
        ]
        for (raw, key) in presets {
            XCTAssertEqual(ToggleKey(rawValue: raw), key)
            XCTAssertEqual(key.rawValue, raw)
        }
        XCTAssertNil(ToggleKey(rawValue: "unknown"))
    }

    // MARK: - modifier 억제 대상이 아님

    func testCustomKeyIsNotOfferedModifierSuppression() {
        XCTAssertFalse(ToggleKey.custom(keyCode: f18).suppressesModifier)
    }

    func testCustomKeyNeverChangesModifierFlags() {
        let flags: CGEventFlags = [
            .maskCommand, .maskAlternate,
            CGEventFlags(rawValue: ToggleModifierSuppression.deviceRightCommand),
            CGEventFlags(rawValue: ToggleModifierSuppression.deviceRightOption),
        ]
        XCTAssertNil(ToggleModifierSuppression.apply(
            to: flags, toggleKey: .custom(keyCode: f18)))
    }

    // MARK: - 녹화

    private func record(
        _ keyCode: UInt16, _ modifiers: NSEvent.ModifierFlags = []
    ) -> ToggleKeyRecordingOutcome {
        .forKeyDown(keyCode: keyCode, modifiers: modifiers)
    }

    func testRecordingAcceptsAssignableKey() {
        XCTAssertEqual(record(f18, .function), .accept(.custom(keyCode: f18)))
        XCTAssertEqual(record(114, .shift), .accept(.custom(keyCode: 114)))
    }

    func testEscapeCancelsRecording() {
        XCTAssertEqual(record(KeyCode.escape), .cancel)
    }

    func testRefusedKeyKeepsRecording() {
        for keyCode in [0, KeyCode.space, KeyCode.enter, KeyCode.backspace, KeyCode.arrowLeft] {
            XCTAssertEqual(record(keyCode), .keepRecording, "\(keyCode)")
        }
    }

    /// 키 조합은 저장할 수 없으므로, 조합을 누르면 그 키만 저장하지 않고 계속 기다린다.
    func testShortcutKeepsRecording() {
        for modifiers in [NSEvent.ModifierFlags.command, .control, .option] {
            XCTAssertEqual(record(f18, modifiers), .keepRecording)
        }
    }
}
