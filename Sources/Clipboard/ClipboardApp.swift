import SwiftUI

@main
struct ClipboardApp: App {
    var body: some Scene {
        MenuBarExtra {
            Text("No copied text yet")
                .padding(14)
        } label: {
            Image(systemName: "list.clipboard")
                .accessibilityLabel("Clipboard")
        }
        .menuBarExtraStyle(.window)
    }
}
