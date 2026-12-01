import Foundation

enum MilestoneKind: String, Codable, Hashable {
    case start
    case yearly
    case monthly
    case hundred
    case custom
}

/// One thing that happens on one calendar day.
struct Milestone: Identifiable, Hashable {
    let id: String
    let kind: MilestoneKind
    let title: String
    let date: Date
    let emoji: String
    let note: String

    var isAutomatic: Bool { kind != .custom }
}

/// Turns a start date (+ optional custom days) into dated events.
struct MilestoneEngine {
    let startDate: Date
    let specialDays: [SpecialDay]
    let calendar: Calendar

    init(startDate: Date, specialDays: [SpecialDay], calendar: Calendar = DateMath.calendar) {
        self.startDate = calendar.startOfDay(for: startDate)
        self.specialDays = specialDays
        self.calendar = calendar
    }

    // MARK: - Day numbering

    func dayNumber(for date: Date) -> Int {
        DateMath.dayCount(from: startDate, to: date, calendar: calendar) + 1
    }

    // MARK: - Everything that happens on one day

    func events(on date: Date) -> [Milestone] {
        let day = calendar.startOfDay(for: date)
        let number = dayNumber(for: day)
        var result: [Milestone] = []

        if number >= 1 {
            if number == 1 {
                result.append(Milestone(
                    id: "start",
                    kind: .start,
                    title: "The day it began",
                    date: day,
                    emoji: "💞",
                    note: "Where our story starts."
                ))
            }
            appendAutomaticMilestones(for: day, dayNumber: number, into: &result)
        }

        appendCustomMilestones(for: day, into: &result)
        return result.sorted { lhs, rhs in
            priority(lhs.kind) < priority(rhs.kind)
        }
    }

    private func appendAutomaticMilestones(for day: Date, dayNumber: Int, into result: inout [Milestone]) {
        let startParts = calendar.dateComponents([.year, .month, .day], from: startDate)
        let dayParts = calendar.dateComponents([.year, .month, .day], from: day)

        guard
            let startYear = startParts.year, let startMonth = startParts.month, let startDay = startParts.day,
            let year = dayParts.year, let month = dayParts.month, let dayOfMonth = dayParts.day
        else { return }

        // Yearly anniversary
        if month == startMonth, dayOfMonth == startDay, year > startYear {
            let years = year - startYear
            result.append(Milestone(
                id: "year-\(year)",
                kind: .yearly,
                title: "\(years) \(years == 1 ? "year" : "years") together",
                date: day,
                emoji: "🎉",
                note: ""
            ))
        }

        // Monthly anniversary (skipped when it doubles as a full year)
        let months = (year - startYear) * 12 + (month - startMonth)
        if months > 0, months % 12 != 0 {
            let daysInMonth = calendar.range(of: .day, in: .month, for: day)?.count ?? startDay
            let expectedDay = min(startDay, daysInMonth)
            if dayOfMonth == expectedDay {
                result.append(Milestone(
                    id: "month-\(year)-\(month)",
                    kind: .monthly,
                    title: "\(months) \(months == 1 ? "month" : "months") together",
                    date: day,
                    emoji: "🌙",
                    note: ""
                ))
            }
        }

        // Every 100 days
        if dayNumber > 1, dayNumber % 100 == 0 {
            result.append(Milestone(
                id: "hundred-\(dayNumber)",
                kind: .hundred,
                title: "\(dayNumber) days together",
                date: day,
                emoji: "💯",
                note: ""
            ))
        }
    }

    private func appendCustomMilestones(for day: Date, into result: inout [Milestone]) {
        for special in specialDays {
            switch special.repeatRule {
            case .none:
                let date = calendar.startOfDay(for: special.date)
                guard calendar.isDate(date, inSameDayAs: day) else { continue }
                result.append(milestone(for: special, on: date, title: special.title, note: special.note))

            case .yearly:
                let year = calendar.component(.year, from: day)
                guard let date = DateMath.anniversary(of: special.date, inYear: year, calendar: calendar),
                      calendar.isDate(date, inSameDayAs: day) else { continue }
                let years = calendar.dateComponents([.year], from: special.date, to: day).year ?? 0
                let note = years > 0 ? "\(years) \(years == 1 ? "year" : "years") since" : special.note
                result.append(milestone(for: special, on: date, title: special.title, note: note))

            case .monthly:
                guard let months = monthsBetween(special.date, and: day), months > 0 else { continue }
                let date = calendar.startOfDay(for: day)
                let label: String
                if months % 12 == 0 {
                    let years = months / 12
                    label = "\(years) \(years == 1 ? "year" : "years")"
                } else {
                    label = "\(months) \(months == 1 ? "month" : "months")"
                }
                result.append(milestone(
                    for: special,
                    on: date,
                    title: "\(label) · \(special.title)",
                    note: special.note
                ))
            }
        }
    }

    private func milestone(for special: SpecialDay, on date: Date, title: String, note: String) -> Milestone {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        let suffix = "\(parts.year ?? 0)-\(parts.month ?? 0)-\(parts.day ?? 0)"
        return Milestone(
            id: "custom-\(special.id.uuidString)-\(suffix)",
            kind: .custom,
            title: title,
            date: date,
            emoji: special.emoji,
            note: note
        )
    }

    /// Number of whole months between two dates, or nil when the day of month doesn't line up.
    private func monthsBetween(_ from: Date, and to: Date) -> Int? {
        let fromParts = calendar.dateComponents([.year, .month, .day], from: from)
        let toParts = calendar.dateComponents([.year, .month, .day], from: to)
        guard
            let fromYear = fromParts.year, let fromMonth = fromParts.month, let fromDay = fromParts.day,
            let toYear = toParts.year, let toMonth = toParts.month, let toDay = toParts.day
        else { return nil }

        let months = (toYear - fromYear) * 12 + (toMonth - fromMonth)
        guard months > 0 else { return nil }

        let daysInMonth = calendar.range(of: .day, in: .month, for: to)?.count ?? fromDay
        return toDay == min(fromDay, daysInMonth) ? months : nil
    }

    private func priority(_ kind: MilestoneKind) -> Int {
        switch kind {
        case .start: return 0
        case .custom: return 1
        case .yearly: return 2
        case .monthly: return 3
        case .hundred: return 4
        }
    }

    // MARK: - Ranges

    /// Next events, in date order. Today counts as "upcoming".
    func upcoming(from now: Date = Date(), limit: Int = 10, horizon: Int = 800) -> [Milestone] {
        let today = calendar.startOfDay(for: now)
        var collected: [Milestone] = []

        for offset in 0...horizon {
            guard let day = calendar.date(byAdding: .day, value: offset, to: today) else { break }
            let events = self.events(on: day)
            if !events.isEmpty {
                collected.append(contentsOf: events)
                if collected.count >= limit { break }
            }
        }
        return Array(collected.prefix(limit))
    }

    /// Most recent events, newest first.
    func past(from now: Date = Date(), limit: Int = 5, horizon: Int = 800) -> [Milestone] {
        let today = calendar.startOfDay(for: now)
        var collected: [Milestone] = []

        for offset in 1...horizon {
            guard let day = calendar.date(byAdding: .day, value: -offset, to: today) else { break }
            let events = self.events(on: day)
            if !events.isEmpty {
                collected.append(contentsOf: events)
                if collected.count >= limit { break }
            }
        }
        return Array(collected.prefix(limit))
    }

    /// Every event inside the calendar month that contains `date`.
    func events(inMonthOf date: Date) -> [Milestone] {
        guard let interval = calendar.dateInterval(of: .month, for: date) else { return [] }
        var result: [Milestone] = []
        var day = interval.start
        while day < interval.end {
            result.append(contentsOf: events(on: day))
            guard let next = calendar.date(byAdding: .day, value: 1, to: day) else { break }
            day = next
        }
        return result
    }
}
