import SwiftUI

@main
struct ClipboardApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var store = HistoryStore.shared

    var body: some Scene {
        MenuBarExtra {
            Text(store.clips.first?.preview ?? "No copied text yet")
                .padding(14)
        } label: {
            Image(systemName: "list.clipboard")
                .accessibilityLabel("Clipboard")
        }
        .menuBarExtraStyle(.window)
    }
}
