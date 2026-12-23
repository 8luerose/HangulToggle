import Carbon

/// 시스템 전체에서 작동하는 단축키 하나를 등록한다.
///
/// Carbon 단축키를 쓰므로 손쉬운 사용이나 입력 모니터링 권한이 필요 없다.
/// 등록한 키가 눌렸다는 사실만 전달받고, 다른 키 입력은 읽지 않는다.
final class HotKey {
    private let action: () -> Void
    private var reference: EventHotKeyRef?
    private var handler: EventHandlerRef?

    /// 다른 앱이 이미 쓰는 단축키라서 등록하지 못하면 nil이 된다.
    init?(keyCode: Int, modifiers: Int, action: @escaping () -> Void) {
        self.action = action
        var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        let installed = InstallEventHandler(GetApplicationEventTarget(), { _, _, context in
            guard let context else { return OSStatus(eventNotHandledErr) }
            Unmanaged<HotKey>.fromOpaque(context).takeUnretainedValue().action()
            return noErr
        }, 1, &spec, Unmanaged.passUnretained(self).toOpaque(), &handler)
        let id = EventHotKeyID(signature: 0x484E_4754, id: 1) // "HNGT"
        guard installed == noErr,
              RegisterEventHotKey(UInt32(keyCode), UInt32(modifiers), id, GetApplicationEventTarget(), 0, &reference) == noErr
        else { return nil }
    }

    deinit {
        if let reference { UnregisterEventHotKey(reference) }
        if let handler { RemoveEventHandler(handler) }
    }
}
