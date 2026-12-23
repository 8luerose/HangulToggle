import Foundation
import ServiceManagement

/// 로그인할 때 앱을 자동으로 켤지 정한다.
final class LoginItem {
    private let firstLaunchKey = "didSetLoginItem"
    private let service = SMAppService.mainApp

    var isEnabled: Bool { service.status == .enabled }

    func setEnabled(_ enabled: Bool) throws {
        if enabled { try service.register() } else { try service.unregister() }
    }

    /// 처음 켤 때 한 번만 자동 실행을 켠다. 그 뒤에는 사용자의 선택을 따른다.
    func enableOnFirstLaunch() {
        guard !UserDefaults.standard.bool(forKey: firstLaunchKey) else { return }
        do {
            try setEnabled(true)
            UserDefaults.standard.set(true, forKey: firstLaunchKey)
        } catch {
            NSLog("로그인 시 실행 등록 실패: %@", error.localizedDescription)
        }
    }
}
