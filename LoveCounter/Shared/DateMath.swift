import Foundation

/// Small, deterministic date helpers shared by the app and the widget.
enum DateMath {
    /// A gregorian calendar in the device's current time zone.
    static var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current
        return calendar
    }

    static func startOfDay(_ date: Date, calendar: Calendar = DateMath.calendar) -> Date {
        calendar.startOfDay(for: date)
    }

    /// Whole calendar days between two dates (ignores the time of day).
    static func dayCount(from start: Date, to end: Date, calendar: Calendar = DateMath.calendar) -> Int {
        calendar.dateComponents(
            [.day],
            from: calendar.startOfDay(for: start),
            to: calendar.startOfDay(for: end)
        ).day ?? 0
    }

    /// Inclusive day count: the start day itself is day 1.
    static func daysTogether(start: Date, today: Date = Date(), calendar: Calendar = DateMath.calendar) -> Int {
        max(0, dayCount(from: start, to: today, calendar: calendar) + 1)
    }

    /// The same month/day as `date`, moved into `year`.
    /// Feb 29 falls back to Feb 28 in non-leap years.
    static func anniversary(of date: Date, inYear year: Int, calendar: Calendar = DateMath.calendar) -> Date? {
        let components = calendar.dateComponents([.month, .day], from: date)
        guard let month = components.month, let day = components.day else { return nil }

        var target = DateComponents()
        target.year = year
        target.month = month
        target.day = day
        if let result = calendar.date(from: target) {
            return calendar.startOfDay(for: result)
        }

        target.day = 28
        if let result = calendar.date(from: target) {
            return calendar.startOfDay(for: result)
        }
        return nil
    }

    /// "14 Feb 2024"
    static func mediumDate(_ date: Date) -> String {
        date.formatted(date: .abbreviated, time: .omitted)
    }
}
