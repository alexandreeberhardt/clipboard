import Foundation

// One copied text and when it was last copied.
struct Clip: Identifiable, Codable, Equatable {
    var id = UUID()
    let text: String
    var date: Date

    // The start of the text on a single line, for a row of the panel. Only the start is
    // read, so a very long text costs no more to show than a short one.
    var preview: String {
        text.prefix(300).split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }
}
