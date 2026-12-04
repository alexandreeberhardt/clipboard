import Foundation

enum PrefKey {
    static let historySize = "historySize"
    static let keepHistory = "keepHistory"
}

// How many texts the history keeps.
enum HistorySize {
    static let choices = [10, 20, 50]
    static let standard = 20

    static var current: Int {
        let size = UserDefaults.standard.integer(forKey: PrefKey.historySize)
        return choices.contains(size) ? size : standard
    }
}
