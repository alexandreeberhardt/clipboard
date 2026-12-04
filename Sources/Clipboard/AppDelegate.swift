import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var watcher: PasteboardWatcher?

    @MainActor
    func applicationDidFinishLaunching(_ notification: Notification) {
        let watcher = PasteboardWatcher { HistoryStore.shared.add($0) }
        watcher.start()
        self.watcher = watcher
    }
}
