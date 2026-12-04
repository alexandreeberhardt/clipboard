import SwiftUI

@main
struct ClipboardApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var store = HistoryStore.shared

    var body: some Scene {
        MenuBarExtra {
            HistoryView(store: store)
        } label: {
            Image(systemName: "list.clipboard")
                .accessibilityLabel("Clipboard")
        }
        .menuBarExtraStyle(.window)
    }
}
