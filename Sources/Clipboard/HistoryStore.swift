import AppKit

// The copied texts, newest first. They stay in memory, and are written to a small file in
// Application Support only when the user asks for the history to outlive the app.
@MainActor
final class HistoryStore: ObservableObject {
    static let shared = HistoryStore(fileURL: HistoryStore.defaultFileURL)

    static var defaultFileURL: URL {
        let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return support.appendingPathComponent("Clipboard", isDirectory: true).appendingPathComponent("History.json")
    }

    @Published private(set) var clips: [Clip] = []

    // nil for a history that never touches the disk.
    private let fileURL: URL?

    private var keepsHistory: Bool {
        fileURL != nil && UserDefaults.standard.bool(forKey: PrefKey.keepHistory)
    }

    init(fileURL: URL?) {
        self.fileURL = fileURL
        if keepsHistory {
            load()
        } else {
            removeFile()
        }
    }

    // A text copied again moves to the top instead of showing twice.
    func add(_ text: String, date: Date = Date()) {
        clips.removeAll { $0.text == text }
        clips.insert(Clip(text: text, date: date), at: 0)
        trim()
        save()
    }

    // Puts a text back on the pasteboard, ready to paste, and moves it to the top.
    func copy(_ clip: Clip) {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(clip.text, forType: .string)
        add(clip.text)
    }

    func clear() {
        clips = []
        save()
    }

    // Called when a setting changes: a smaller size takes effect at once, and turning
    // the saved history off deletes the file right away.
    func applySettings() {
        trim()
        save()
    }

    private func trim() {
        let size = HistorySize.current
        if clips.count > size {
            clips.removeLast(clips.count - size)
        }
    }

    // An unreadable file only costs the old history, so it is not worth stopping for.
    private func load() {
        guard let fileURL, let data = try? Data(contentsOf: fileURL),
              let saved = try? JSONDecoder().decode([Clip].self, from: data) else { return }
        clips = saved
        trim()
    }

    private func save() {
        guard let fileURL else { return }
        guard keepsHistory else {
            removeFile()
            return
        }
        do {
            try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
            try JSONEncoder().encode(clips).write(to: fileURL, options: .atomic)
            // Copied texts can be private, so only the user can read the file.
            try FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: fileURL.path)
        } catch {
            NSLog("Clipboard: could not save \(fileURL.path): \(error.localizedDescription)")
        }
    }

    private func removeFile() {
        guard let fileURL, FileManager.default.fileExists(atPath: fileURL.path) else { return }
        try? FileManager.default.removeItem(at: fileURL)
    }
}
