import Cocoa

protocol StatusMenuDelegate: AnyObject {
    var isKorean: Bool { get }
    var isLoginItemEnabled: Bool { get }
    func toggleInput()
    func showAllScreens()
    func toggleLoginItem()
}

/// 메뉴 막대 아이콘과 메뉴를 그린다. 실제 동작은 delegate에 맡긴다.
final class StatusMenu: NSObject, NSMenuDelegate {
    private weak var delegate: StatusMenuDelegate?
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private let currentItem = NSMenuItem(title: "", action: nil, keyEquivalent: "")
    private let loginItem = NSMenuItem(title: "로그인 시 실행", action: #selector(loginItemClicked), keyEquivalent: "")

    init(delegate: StatusMenuDelegate) {
        self.delegate = delegate
        super.init()
        configureButton()
        statusItem.menu = makeMenu()
        refresh()
    }

    func refresh() {
        guard let delegate else { return }
        statusItem.button?.title = delegate.isKorean ? " 한" : " A"
        currentItem.title = delegate.isKorean ? "현재 입력: 한글" : "현재 입력: 영어"
        loginItem.state = delegate.isLoginItemEnabled ? .on : .off
    }

    func menuWillOpen(_ menu: NSMenu) { refresh() }

    private func configureButton() {
        let image = NSImage(systemSymbolName: "keyboard", accessibilityDescription: "HangulToggle")
        image?.isTemplate = true
        statusItem.button?.image = image
        statusItem.button?.imagePosition = .imageLeading
        statusItem.button?.toolTip = "HangulToggle: \(Shortcut.toggleInput.title)로 한영 전환"
    }

    private func makeMenu() -> NSMenu {
        let menu = NSMenu()
        menu.delegate = self
        menu.addItem(currentItem)
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "한영 전환 (\(Shortcut.toggleInput.title))", action: #selector(toggleClicked), keyEquivalent: ""))
        menu.addItem(NSMenuItem(title: "모든 화면 보기 (\(Shortcut.showAllScreens.title))", action: #selector(showAllScreensClicked), keyEquivalent: ""))
        menu.addItem(.separator())
        menu.addItem(loginItem)
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "HangulToggle 종료", action: #selector(quitClicked), keyEquivalent: ""))
        for item in menu.items where item.action != nil { item.target = self }
        return menu
    }

    @objc private func toggleClicked() { delegate?.toggleInput() }
    @objc private func showAllScreensClicked() { delegate?.showAllScreens() }
    @objc private func loginItemClicked() { delegate?.toggleLoginItem() }
    @objc private func quitClicked() { NSApp.terminate(nil) }
}
