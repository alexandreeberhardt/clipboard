import AppKit

// The copied texts, newest first.
@MainActor
final class HistoryStore: ObservableObject {
    static let shared = HistoryStore()

    @Published private(set) var clips: [Clip] = []

    // A text copied again moves to the top instead of showing twice.
    func add(_ text: String, date: Date = Date()) {
        clips.removeAll { $0.text == text }
        clips.insert(Clip(text: text, date: date), at: 0)
        trim()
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
    }

    // Called when the history size changes, so a smaller size takes effect at once.
    func trim() {
        let size = HistorySize.current
        if clips.count > size {
            clips.removeLast(clips.count - size)
        }
    }
}
