import Foundation

// How long ago a text was copied, as short as possible: "now", "5m", "2h", "3d".
enum RelativeTime {
    // Units follow the interface language, not the region, so a French interface never says "5m".
    private static let formatter: DateComponentsFormatter = {
        let formatter = DateComponentsFormatter()
        var calendar = Calendar.current
        calendar.locale = Locale(identifier: Bundle.main.preferredLocalizations.first ?? "en")
        formatter.calendar = calendar
        formatter.unitsStyle = .abbreviated
        formatter.allowedUnits = [.minute, .hour, .day, .weekOfMonth]
        formatter.maximumUnitCount = 1
        return formatter
    }()

    static func string(for date: Date, now: Date) -> String {
        let elapsed = now.timeIntervalSince(date)
        if elapsed < 60 { return String(localized: "now") }
        return formatter.string(from: elapsed) ?? ""
    }
}
