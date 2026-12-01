import Foundation

// MARK: - How often a special day comes back

enum RepeatRule: String, Codable, Hashable, CaseIterable {
    case none
    case yearly
    case monthly

    var label: String {
        switch self {
        case .none: return "Once"
        case .yearly: return "Every year"
        case .monthly: return "Every month"
        }
    }

    var symbolName: String {
        switch self {
        case .none: return "calendar"
        case .yearly: return "arrow.triangle.2.circlepath"
        case .monthly: return "repeat"
        }
    }
}

// MARK: - Persisted model

struct LoveData: Codable {
    var startDate: Date
    var yourName: String
    var partnerName: String
    var specialDays: [SpecialDay]

    init(startDate: Date, yourName: String = "", partnerName: String = "", specialDays: [SpecialDay] = []) {
        self.startDate = startDate
        self.yourName = yourName
        self.partnerName = partnerName
        self.specialDays = specialDays
    }

    static func fresh() -> LoveData {
        LoveData(startDate: Calendar.current.startOfDay(for: Date()))
    }

    private enum CodingKeys: String, CodingKey {
        case startDate, yourName, partnerName, specialDays
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        startDate = try container.decodeIfPresent(Date.self, forKey: .startDate) ?? Date()
        yourName = try container.decodeIfPresent(String.self, forKey: .yourName) ?? ""
        partnerName = try container.decodeIfPresent(String.self, forKey: .partnerName) ?? ""
        specialDays = try container.decodeIfPresent([SpecialDay].self, forKey: .specialDays) ?? []
    }
}

// MARK: - A day the couple wants to remember

struct SpecialDay: Identifiable, Codable, Hashable {
    var id: UUID
    var title: String
    var date: Date
    var repeatRule: RepeatRule
    var emoji: String
    var note: String

    init(
        id: UUID = UUID(),
        title: String,
        date: Date,
        repeatRule: RepeatRule = .yearly,
        emoji: String = "💗",
        note: String = ""
    ) {
        self.id = id
        self.title = title
        self.date = date
        self.repeatRule = repeatRule
        self.emoji = emoji
        self.note = note
    }

    private enum CodingKeys: String, CodingKey {
        case id, title, date, repeatRule, emoji, note
    }

    private enum LegacyKeys: String, CodingKey {
        case repeatsYearly
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        title = try container.decodeIfPresent(String.self, forKey: .title) ?? ""
        date = try container.decodeIfPresent(Date.self, forKey: .date) ?? Date()
        emoji = try container.decodeIfPresent(String.self, forKey: .emoji) ?? "💗"
        note = try container.decodeIfPresent(String.self, forKey: .note) ?? ""

        if let rule = try container.decodeIfPresent(RepeatRule.self, forKey: .repeatRule) {
            repeatRule = rule
        } else {
            let legacy = try decoder.container(keyedBy: LegacyKeys.self)
            let yearly = try legacy.decodeIfPresent(Bool.self, forKey: .repeatsYearly) ?? true
            repeatRule = yearly ? .yearly : .none
        }
    }
}
