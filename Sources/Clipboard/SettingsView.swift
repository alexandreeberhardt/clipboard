import ServiceManagement
import SwiftUI

struct SettingsView: View {
    @AppStorage(PrefKey.historySize) private var historySize = HistorySize.standard
    @AppStorage(PrefKey.keepHistory) private var keepHistory = false

    @State private var launchAtLogin = SMAppService.mainApp.status == .enabled

    var body: some View {
        Form {
            Section("History") {
                Picker("Texts kept", selection: $historySize) {
                    ForEach(HistorySize.choices, id: \.self) { Text(verbatim: "\($0)").tag($0) }
                }
                .pickerStyle(.segmented)
                .onChange(of: historySize) {
                    HistoryStore.shared.applySettings()
                }
                Toggle("Keep history after quitting", isOn: $keepHistory)
                    .onChange(of: keepHistory) {
                        HistoryStore.shared.applySettings()
                    }
                // Two Text values rather than one with two strings, so both get translated.
                (keepHistory
                    ? Text("Saved on this Mac, in a file in Application Support.")
                    : Text("Kept in memory only, and forgotten when Clipboard quits."))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                LabeledContent("Copied texts") {
                    Button("Clear History") {
                        HistoryStore.shared.clear()
                    }
                }
            }

            Section("General") {
                Toggle("Open at login", isOn: $launchAtLogin)
                    .onChange(of: launchAtLogin) {
                        setLaunchAtLogin(launchAtLogin)
                    }
                Button("Quit Clipboard") {
                    NSApp.terminate(nil)
                }
            }
        }
        .formStyle(.grouped)
        .frame(width: 380)
        .fixedSize(horizontal: false, vertical: true)
    }

    private func setLaunchAtLogin(_ enabled: Bool) {
        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
        } catch {
            launchAtLogin = SMAppService.mainApp.status == .enabled
        }
    }
}
