import CoreGraphics

enum EventTapMask {
    /// keyDown + keyUp + flagsChanged 모두 가로채기
    /// - shiftSpace: keyDown/keyUp에서 Space 소비
    /// - modifier 키: flagsChanged에서 tap 감지 (이벤트는 통과)
    static let requested: CGEventMask = (1 << CGEventType.keyDown.rawValue)
        | (1 << CGEventType.keyUp.rawValue)
        | (1 << CGEventType.flagsChanged.rawValue)
        | (1 << CGEventType.tapDisabledByTimeout.rawValue)
        | (1 << CGEventType.tapDisabledByUserInput.rawValue)

    private static let keyEvents: CGEventMask = (1 << CGEventType.keyDown.rawValue)
        | (1 << CGEventType.keyUp.rawValue)

    /// macOS는 탭을 만드는 시점에 프로세스를 신뢰하지 않으면 keyDown/keyUp 비트를 지우고
    /// flagsChanged만 남긴 탭을 돌려준다. 권한이 생긴 뒤에도 그 탭은 복구되지 않는다.
    static func lacksKeyEvents(_ mask: CGEventMask) -> Bool {
        mask & keyEvents != keyEvents
    }

    /// 이 프로세스가 설치한 탭의 실제 마스크. 읽을 수 없으면 nil.
    static func current() -> CGEventMask? {
        var count: UInt32 = 0
        guard CGGetEventTapList(0, nil, &count) == .success, count > 0 else { return nil }
        var taps = [CGEventTapInformation](repeating: CGEventTapInformation(), count: Int(count))
        guard CGGetEventTapList(count, &taps, &count) == .success else { return nil }
        let pid = getpid()
        return taps.prefix(Int(count))
            .first { $0.tappingProcess == pid && $0.options == .defaultTap }?
            .eventsOfInterest
    }
}
