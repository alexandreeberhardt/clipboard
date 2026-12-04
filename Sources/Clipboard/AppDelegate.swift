import AppKit
import SwiftUI

// Starts watching the pasteboard. MenuBarExtra only handles the left click, so the right
// click is caught here and turned into a small menu under the status item.
@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var watcher: PasteboardWatcher?
    private var rightClickMonitor: Any?
    private var settingsWindow: NSWindow?

    func applicationDidFinishLaunching(_ notification: Notification) {
        let watcher = PasteboardWatcher { HistoryStore.shared.add($0) }
        watcher.start()
        self.watcher = watcher

        rightClickMonitor = NSEvent.addLocalMonitorForEvents(matching: .rightMouseDown) { [weak self] event in
            guard let self, let window = event.window, window.className.contains("StatusBarWindow") else {
                return event
            }
            self.showMenu(under: window)
            return nil
        }
        if CommandLine.arguments.contains("--settings") {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in
                self?.openSettings()
            }
        }
    }

    private func showMenu(under window: NSWindow) {
        guard let view = window.contentView else { return }
        let menu = NSMenu()
        // Items are enabled by hand, so Clear History can be greyed out when there is nothing to clear.
        menu.autoenablesItems = false
        let settingsItem = menu.addItem(withTitle: String(localized: "Settings…"), action: #selector(openSettings), keyEquivalent: ",")
        settingsItem.target = self
        let clearItem = menu.addItem(withTitle: String(localized: "Clear History"), action: #selector(clearHistory), keyEquivalent: "")
        clearItem.target = self
        clearItem.isEnabled = !HistoryStore.shared.clips.isEmpty
        menu.addItem(.separator())
        let quitItem = menu.addItem(withTitle: String(localized: "Quit Clipboard"), action: #selector(quit), keyEquivalent: "q")
        quitItem.target = self
        let bottom = view.isFlipped ? view.bounds.maxY + 5 : view.bounds.minY - 5
        menu.popUp(positioning: nil, at: NSPoint(x: 0, y: bottom), in: view)
    }

    @objc func openSettings() {
        if settingsWindow == nil {
            let controller = NSHostingController(rootView: SettingsView())
            controller.sizingOptions = [.preferredContentSize]
            let window = NSWindow(contentViewController: controller)
            window.title = String(localized: "Clipboard Settings")
            window.styleMask = [.titled, .closable]
            window.isReleasedWhenClosed = false
            settingsWindow = window
        }
        guard let window = settingsWindow else { return }
        if !window.isVisible {
            window.center()
        }
        NSApp.activate()
        window.makeKeyAndOrderFront(nil)
    }

    @objc private func clearHistory() {
        HistoryStore.shared.clear()
    }

    @objc private func quit() {
        NSApp.terminate(nil)
    }
}
