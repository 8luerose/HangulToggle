import Carbon
import Cocoa

final class AppDelegate: NSObject, NSApplicationDelegate {
    private let switcher = InputSourceSwitcher()
    private let loginItem = LoginItem()
    private var hotKeys: [HotKey] = []
    private var statusMenu: StatusMenu?

    func applicationDidFinishLaunching(_ notification: Notification) {
        observeInputSource()
        loginItem.enableOnFirstLaunch()
        statusMenu = StatusMenu(delegate: self)
        registerHotKeys()
    }

    private func registerHotKeys() {
        var failed: [Shortcut] = []
        for shortcut in Shortcut.allCases {
            if let hotKey = HotKey(shortcut, action: { [weak self] in self?.perform(shortcut) }) {
                hotKeys.append(hotKey)
            } else {
                failed.append(shortcut)
            }
        }
        guard !failed.isEmpty else { return }
        showAlert("쓸 수 없는 단축키가 있습니다.",
                  failed.map(\.title).joined(separator: "\n") + "\n\n다른 앱이 이 단축키를 쓰고 있는지 확인해 주세요.")
    }

    private func perform(_ shortcut: Shortcut) {
        switch shortcut {
        case .toggleInput: toggleInput()
        case .showAllScreens: showAllScreens()
        }
    }

    private func observeInputSource() {
        DistributedNotificationCenter.default().addObserver(
            self, selector: #selector(inputSourceChanged),
            name: NSNotification.Name(kTISNotifySelectedKeyboardInputSourceChanged as String), object: nil,
            suspensionBehavior: .deliverImmediately)
    }

    @objc private func inputSourceChanged() { statusMenu?.refresh() }

    private func showAlert(_ message: String, _ detail: String) {
        let alert = NSAlert()
        alert.messageText = message
        alert.informativeText = detail
        NSApp.activate(ignoringOtherApps: true)
        alert.runModal()
    }
}

extension AppDelegate: StatusMenuDelegate {
    var isKorean: Bool { switcher.isKorean }
    var isLoginItemEnabled: Bool { loginItem.isEnabled }

    func toggleInput() {
        do {
            try switcher.toggle()
        } catch InputSourceSwitcher.ToggleError.koreanSourceMissing {
            showAlert("한글 자판이 없습니다.", "시스템 설정 → 키보드 → 입력 소스에서 한국어 자판을 추가해 주세요.")
        } catch InputSourceSwitcher.ToggleError.englishSourceMissing {
            showAlert("영어 자판이 없습니다.", "시스템 설정 → 키보드 → 입력 소스에서 ABC 자판을 추가해 주세요.")
        } catch {
            NSLog("입력 소스 전환 실패: %@", String(describing: error))
        }
        statusMenu?.refresh()
    }

    func showAllScreens() { MissionControl.open() }

    func toggleLoginItem() {
        do { try loginItem.setEnabled(!loginItem.isEnabled) }
        catch { showAlert("로그인 시 실행 설정을 바꾸지 못했습니다.", error.localizedDescription) }
        statusMenu?.refresh()
    }
}
