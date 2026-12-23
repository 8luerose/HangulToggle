import Carbon
import Foundation

/// 현재 입력 소스를 확인하고 한글과 영어를 서로 바꾼다.
///
/// 특정 자판 이름을 고정하지 않고 사용자가 켜 둔 입력 소스에서 찾는다.
/// 그래서 두벌식·세벌식, ABC·U.S. 등 어떤 조합에서도 작동한다.
final class InputSourceSwitcher {
    enum ToggleError: Error {
        case koreanSourceMissing
        case englishSourceMissing
        case selectionFailed(OSStatus)
    }

    private var lastKoreanID: String?
    private var lastEnglishID: String?

    var isKorean: Bool {
        guard let source = currentSource else { return false }
        return isKorean(source)
    }

    func toggle() throws {
        rememberCurrentSource()
        let wantsKorean = !isKorean
        guard let target = findSource(korean: wantsKorean) else {
            throw wantsKorean ? ToggleError.koreanSourceMissing : ToggleError.englishSourceMissing
        }
        let status = TISSelectInputSource(target)
        guard status == noErr else { throw ToggleError.selectionFailed(status) }
    }

    private var currentSource: TISInputSource? {
        TISCopyCurrentKeyboardInputSource()?.takeRetainedValue()
    }

    private func rememberCurrentSource() {
        guard let source = currentSource, let id = identifier(of: source) else { return }
        if isKorean(source) { lastKoreanID = id } else { lastEnglishID = id }
    }

    /// 마지막에 쓰던 자판을 먼저 고르고, 없으면 켜져 있는 자판 중 첫 번째를 고른다.
    private func findSource(korean: Bool) -> TISInputSource? {
        let candidates = selectableSources().filter { isKorean($0) == korean }
        let lastID = korean ? lastKoreanID : lastEnglishID
        if let last = candidates.first(where: { identifier(of: $0) == lastID }) { return last }
        if korean { return candidates.first }
        return candidates.first(where: { languages(of: $0).first == "en" })
            ?? candidates.first(where: isASCIICapable)
    }

    private func selectableSources() -> [TISInputSource] {
        let filter = [
            kTISPropertyInputSourceCategory as String: kTISCategoryKeyboardInputSource as Any,
            kTISPropertyInputSourceIsSelectCapable as String: true
        ] as CFDictionary
        return TISCreateInputSourceList(filter, false)?.takeRetainedValue() as? [TISInputSource] ?? []
    }

    private func isKorean(_ source: TISInputSource) -> Bool {
        languages(of: source).first == "ko"
    }

    private func isASCIICapable(_ source: TISInputSource) -> Bool {
        guard let value = TISGetInputSourceProperty(source, kTISPropertyInputSourceIsASCIICapable) else { return false }
        return CFBooleanGetValue(Unmanaged<CFBoolean>.fromOpaque(value).takeUnretainedValue())
    }

    private func identifier(of source: TISInputSource) -> String? {
        guard let value = TISGetInputSourceProperty(source, kTISPropertyInputSourceID) else { return nil }
        return Unmanaged<CFString>.fromOpaque(value).takeUnretainedValue() as String
    }

    private func languages(of source: TISInputSource) -> [String] {
        guard let value = TISGetInputSourceProperty(source, kTISPropertyInputSourceLanguages) else { return [] }
        return Unmanaged<CFArray>.fromOpaque(value).takeUnretainedValue() as? [String] ?? []
    }
}
