import Cocoa

/// 열려 있는 모든 화면과 창을 한눈에 보여 주는 Mission Control을 연다.
///
/// 키 입력을 흉내 내지 않고 macOS의 Mission Control 앱을 열기 때문에 별도 권한이 필요 없다.
enum MissionControl {
    private static let url = URL(fileURLWithPath: "/System/Applications/Mission Control.app")

    static func open() {
        NSWorkspace.shared.openApplication(at: url, configuration: NSWorkspace.OpenConfiguration()) { _, error in
            if let error { NSLog("Mission Control 열기 실패: %@", error.localizedDescription) }
        }
    }
}
