import WidgetKit
import SwiftUI
import AppIntents

// MARK: - Configuration

struct LoveWidgetIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Love Counter"
    static var description = IntentDescription("Count the days since your story started.")

    @Parameter(title: "Start date")
    var startDate: Date?
}

// MARK: - Entry

struct LoveEntry: TimelineEntry {
    let date: Date
    let startDate: Date?
    let days: Int
    let next: Milestone?
    let configured: Bool
}

// MARK: - Provider

struct LoveProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> LoveEntry {
        LoveEntry(
            date: Date(),
            startDate: Date().addingTimeInterval(-86_400 * 128),
            days: 128,
            next: nil,
            configured: true
        )
    }

    func snapshot(for configuration: LoveWidgetIntent, in context: Context) async -> LoveEntry {
        makeEntry(configuration: configuration, date: Date())
    }

    func timeline(for configuration: LoveWidgetIntent, in context: Context) async -> Timeline<LoveEntry> {
        let calendar = DateMath.calendar
        let today = calendar.startOfDay(for: Date())

        var entries: [LoveEntry] = []
        for offset in 0..<7 {
            guard let day = calendar.date(byAdding: .day, value: offset, to: today) else { continue }
            entries.append(makeEntry(configuration: configuration, date: day))
        }

        return Timeline(entries: entries, policy: .atEnd)
    }

    private func makeEntry(configuration: LoveWidgetIntent, date: Date) -> LoveEntry {
        let shared = LoveDataStore.load()
        let start = shared?.startDate ?? configuration.startDate

        guard let startDate = start else {
            return LoveEntry(date: date, startDate: nil, days: 0, next: nil, configured: false)
        }

        let engine = MilestoneEngine(startDate: startDate, specialDays: shared?.specialDays ?? [])
        let days = DateMath.daysTogether(start: startDate, today: date)
        let next = engine.upcoming(from: date, limit: 1).first

        return LoveEntry(
            date: date,
            startDate: startDate,
            days: days,
            next: next,
            configured: true
        )
    }
}

// MARK: - View

struct LoveWidgetEntryView: View {
    @Environment(\.widgetFamily) private var family

    let entry: LoveEntry

    var body: some View {
        content
            .containerBackground(for: .widget) { background }
    }

    @ViewBuilder
    private var content: some View {
        if !entry.configured {
            unconfigured
        } else {
            switch family {
            case .accessoryCircular:
                circular
            case .accessoryRectangular:
                rectangular
            case .accessoryInline:
                inline
            case .systemMedium:
                medium
            default:
                small
            }
        }
    }

    @ViewBuilder
    private var background: some View {
        if isAccessory {
            Color.clear
        } else {
            Theme.widgetGradient
        }
    }

    private var isAccessory: Bool {
        family == .accessoryCircular || family == .accessoryRectangular || family == .accessoryInline
    }

    private func daysUntil(_ milestone: Milestone) -> Int {
        DateMath.dayCount(from: entry.date, to: milestone.date)
    }

    // MARK: Unconfigured

    private var unconfigured: some View {
        VStack(spacing: 6) {
            Image(systemName: "heart.text.square")
                .font(.title2)
                .foregroundStyle(isAccessory ? Color.primary : Color.white)
            Text("Set a start date")
                .font(.caption2.weight(.semibold))
                .foregroundStyle(isAccessory ? Color.primary : Color.white)
                .multilineTextAlignment(.center)
            if !isAccessory {
                Text("Edit Widget → Start date")
                    .font(.system(size: 9))
                    .foregroundStyle(Color.white.opacity(0.8))
                    .multilineTextAlignment(.center)
            }
        }
        .padding(8)
    }

    // MARK: System families

    private var small: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 4) {
                Image(systemName: "heart.fill")
                    .font(.system(size: 10))
                Text("Love Counter")
                    .font(.system(size: 10, weight: .semibold))
                Spacer(minLength: 0)
            }
            .foregroundStyle(Color.white.opacity(0.85))

            Spacer(minLength: 0)

            Text("\(entry.days)")
                .font(.system(size: 46, weight: .heavy, design: .rounded))
                .foregroundStyle(Color.white)
                .minimumScaleFactor(0.5)
                .lineLimit(1)

            Text(entry.days == 1 ? "day together" : "days together")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Color.white.opacity(0.9))

            Spacer(minLength: 0)

            if let next = entry.next {
                Text("\(next.emoji) \(next.title)")
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(Theme.forest.opacity(0.9))
                    .lineLimit(1)
            }
        }
        .padding(12)
    }

    private var medium: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 0) {
                Text("\(entry.days)")
                    .font(.system(size: 46, weight: .heavy, design: .rounded))
                    .foregroundStyle(Color.white)
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
                Text(entry.days == 1 ? "day together" : "days together")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(Color.white.opacity(0.9))
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Rectangle()
                .fill(Color.white.opacity(0.25))
                .frame(width: 1)
                .padding(.vertical, 4)

            VStack(alignment: .leading, spacing: 4) {
                Text("NEXT")
                    .font(.system(size: 9, weight: .bold))
                    .tracking(1.2)
                    .foregroundStyle(Color.white.opacity(0.7))

                if let next = entry.next {
                    Text("\(next.emoji) \(next.title)")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(Color.white)
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)

                    Text(next.date.formatted(date: .abbreviated, time: .omitted))
                        .font(.system(size: 10))
                        .foregroundStyle(Color.white.opacity(0.75))

                    Text(daysUntil(next) == 0 ? "today" : "in \(daysUntil(next)) days")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(Color.white)
                } else {
                    Text("Add a special day")
                        .font(.system(size: 11))
                        .foregroundStyle(Color.white.opacity(0.8))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(14)
    }

    // MARK: Lock screen families

    private var circular: some View {
        VStack(spacing: 0) {
            Image(systemName: "heart.fill")
                .font(.system(size: 9))
            Text("\(entry.days)")
                .font(.system(size: 19, weight: .bold, design: .rounded))
                .minimumScaleFactor(0.5)
                .lineLimit(1)
        }
        .widgetAccentable()
    }

    private var rectangular: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text("\(entry.days) \(entry.days == 1 ? "day" : "days") together")
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .lineLimit(1)
            if let next = entry.next {
                Text("\(next.emoji) \(next.title) · \(daysUntil(next))d")
                    .font(.system(size: 11))
                    .lineLimit(1)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .widgetAccentable()
    }

    private var inline: some View {
        Text("\(entry.days) days together 💕")
    }
}

// MARK: - Widget

struct LoveCounterWidget: Widget {
    let kind = "LoveCounterWidget"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: kind,
            intent: LoveWidgetIntent.self,
            provider: LoveProvider()
        ) { entry in
            LoveWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Love Counter")
        .description("Days since your story started, plus the next milestone.")
        .supportedFamilies([
            .systemSmall,
            .systemMedium,
            .accessoryCircular,
            .accessoryRectangular,
            .accessoryInline
        ])
    }
}

@main
struct LoveCounterWidgetBundle: WidgetBundle {
    var body: some Widget {
        LoveCounterWidget()
    }
}
