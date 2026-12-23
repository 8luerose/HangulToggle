import Carbon

/// 시스템 전체에서 작동하는 단축키 하나를 등록한다.
///
/// Carbon 단축키를 쓰므로 손쉬운 사용이나 입력 모니터링 권한이 필요 없다.
/// 등록한 키가 눌렸다는 사실만 전달받고, 다른 키 입력은 읽지 않는다.
final class HotKey {
    private static let signature: OSType = 0x484E_4754 // "HNGT"

    private let shortcut: Shortcut
    private let action: () -> Void
    private var reference: EventHotKeyRef?
    private var handler: EventHandlerRef?

    /// 다른 앱이 이미 쓰는 단축키라서 등록하지 못하면 nil이 된다.
    init?(_ shortcut: Shortcut, action: @escaping () -> Void) {
        self.shortcut = shortcut
        self.action = action
        var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        let installed = InstallEventHandler(GetApplicationEventTarget(), { _, event, context in
            guard let event, let context else { return OSStatus(eventNotHandledErr) }
            return Unmanaged<HotKey>.fromOpaque(context).takeUnretainedValue().handle(event)
        }, 1, &spec, Unmanaged.passUnretained(self).toOpaque(), &handler)
        let id = EventHotKeyID(signature: Self.signature, id: shortcut.rawValue)
        guard installed == noErr,
              RegisterEventHotKey(UInt32(shortcut.keyCode), UInt32(shortcut.modifiers), id, GetApplicationEventTarget(), 0, &reference) == noErr
        else { return nil }
    }

    /// 다른 단축키의 신호는 처리하지 않고 넘겨서, 그 단축키를 맡은 HotKey가 받게 한다.
    private func handle(_ event: EventRef) -> OSStatus {
        var id = EventHotKeyID()
        let status = GetEventParameter(
            event, EventParamName(kEventParamDirectObject), EventParamType(typeEventHotKeyID), nil,
            MemoryLayout<EventHotKeyID>.size, nil, &id)
        guard status == noErr, id.signature == Self.signature, id.id == shortcut.rawValue else {
            return OSStatus(eventNotHandledErr)
        }
        action()
        return noErr
    }

    deinit {
        if let reference { UnregisterEventHotKey(reference) }
        if let handler { RemoveEventHandler(handler) }
    }
}
