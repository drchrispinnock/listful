import Foundation

/// A calendar day a task is due, with no time or time zone: written in the
/// file as `due=2026-12-10` in the task's `<!-- listful: … -->` comment.
public struct DueDate: Hashable, Comparable, Sendable, CustomStringConvertible {
    public let year: Int
    public let month: Int
    public let day: Int

    public init?(year: Int, month: Int, day: Int) {
        var components = DateComponents(year: year, month: month, day: day)
        components.calendar = Self.gregorian
        guard (1...12).contains(month), (1...31).contains(day), components.isValidDate else { return nil }
        self.year = year
        self.month = month
        self.day = day
    }

    /// Parses `YYYY-MM-DD`.
    public init?(_ string: String) {
        let parts = string.split(separator: "-", omittingEmptySubsequences: false)
        guard parts.count == 3, parts[0].count == 4, parts[1].count == 2, parts[2].count == 2,
              let y = Int(parts[0]), let m = Int(parts[1]), let d = Int(parts[2])
        else { return nil }
        self.init(year: y, month: m, day: d)
    }

    /// The day `date` falls on in `calendar` (by default the user's).
    public init(_ date: Date, calendar: Calendar = .current) {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        year = c.year!
        month = c.month!
        day = c.day!
    }

    public static func today(calendar: Calendar = .current) -> DueDate { DueDate(Date(), calendar: calendar) }

    /// `YYYY-MM-DD`, as in the file.
    public var description: String {
        String(format: "%04d-%02d-%02d", year, month, day)
    }

    /// Midnight at the start of the day in `calendar`.
    public func date(calendar: Calendar = .current) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day))!
    }

    public func adding(days: Int) -> DueDate {
        let next = Self.gregorian.date(byAdding: .day, value: days, to: date(calendar: Self.gregorian))!
        return DueDate(next, calendar: Self.gregorian)
    }

    /// Whole days from `other` to this day (negative if it's earlier).
    public func days(from other: DueDate) -> Int {
        Self.gregorian.dateComponents([.day], from: other.date(calendar: Self.gregorian),
                                      to: date(calendar: Self.gregorian)).day!
    }

    public static func < (a: DueDate, b: DueDate) -> Bool {
        (a.year, a.month, a.day) < (b.year, b.month, b.day)
    }

    /// How to show the day next to a task or over a group: "Today",
    /// "Tomorrow", "Yesterday", a weekday within the coming week ("Friday"),
    /// else a short date ("Fri 11 Dec", with the year if it isn't this one).
    public func label(today: DueDate, locale: Locale = .current) -> String {
        switch days(from: today) {
        case 0: return "Today"
        case 1: return "Tomorrow"
        case -1: return "Yesterday"
        case 2...6: return format("EEEE", locale: locale)
        default: return format(year == today.year ? "EEEdMMM" : "EEEdMMMy", locale: locale)
        }
    }

    private func format(_ template: String, locale: Locale) -> String {
        let formatter = DateFormatter()
        formatter.calendar = Self.gregorian
        formatter.timeZone = Self.gregorian.timeZone
        formatter.locale = locale
        formatter.setLocalizedDateFormatFromTemplate(template)
        return formatter.string(from: date(calendar: Self.gregorian))
    }

    /// For date arithmetic: fixed calendar and zone, so it can't be thrown
    /// by daylight saving.
    private static let gregorian: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar
    }()
}
