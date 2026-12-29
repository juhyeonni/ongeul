import XCTest
import CoreGraphics

/// 키 이벤트가 빠진 채 만들어진 CGEventTap의 판정.
class EventTapMaskTests: XCTestCase {

    func testFlagsChangedOnlyNeedsNewTap() {
        XCTAssertTrue(EventTapMask.lacksKeyEvents(0x1000))
    }

    func testMissingEitherKeyEventNeedsNewTap() {
        XCTAssertTrue(EventTapMask.lacksKeyEvents(0x1400))
        XCTAssertTrue(EventTapMask.lacksKeyEvents(0x1800))
    }

    func testFullMaskKeepsTap() {
        XCTAssertFalse(EventTapMask.lacksKeyEvents(0x1c00))
    }

    func testRequestedMaskKeepsTap() {
        XCTAssertEqual(EventTapMask.requested & 0x1c00, 0x1c00)
        XCTAssertFalse(EventTapMask.lacksKeyEvents(EventTapMask.requested))
    }
}
