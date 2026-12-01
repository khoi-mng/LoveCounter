import SwiftUI

struct MilestonesView: View {
    @EnvironmentObject private var store: LoveStore

    @State private var showSettings = false
    @State private var editor: EditorTarget?

    private enum EditorTarget: Identifiable {
        case new
        case edit(SpecialDay)

        var id: String {
            switch self {
            case .new: return "new"
            case .edit(let day): return day.id.uuidString
            }
        }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    if store.upcomingMilestones.isEmpty {
                        Text("Add your start date on the Together tab and milestones will appear here.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(store.upcomingMilestones) { milestone in
                            MilestoneRow(milestone: milestone)
                        }
                    }
                } header: {
                    Text("Coming up")
                }

                if !store.recentMilestones.isEmpty {
                    Section("Recently passed") {
                        ForEach(store.recentMilestones) { milestone in
                            MilestoneRow(milestone: milestone, isPast: true)
                        }
                    }
                }

                Section {
                    if store.data.specialDays.isEmpty {
                        Text("First hand hold, first trip, the day you said I love you — add the little things here.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }

                    ForEach(store.data.specialDays) { day in
                        Button {
                            editor = .edit(day)
                        } label: {
                            SpecialDayRow(day: day)
                        }
                        .buttonStyle(.plain)
                    }
                    .onDelete { indexSet in
                        for index in indexSet {
                            store.deleteSpecialDay(store.data.specialDays[index])
                        }
                    }
                } header: {
                    HStack {
                        Text("Your special days")
                        Spacer()
                        Button {
                            editor = .new
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.body)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Add special day")
                    }
                } footer: {
                    Text("Swipe a row to delete it.")
                }
            }
            .navigationTitle("Milestones")
            .navigationBarTitleDisplayMode(.inline)
            .settingsSheet(isPresented: $showSettings)
            .sheet(item: $editor) { target in
                switch target {
                case .new:
                    AddEditSpecialDayView(day: nil)
                case .edit(let day):
                    AddEditSpecialDayView(day: day)
                }
            }
        }
    }
}

// MARK: - Rows

struct MilestoneRow: View {
    let milestone: Milestone
    var isPast: Bool = false

    private var daysLeft: Int {
        DateMath.dayCount(from: Date(), to: milestone.date)
    }

    var body: some View {
        HStack(spacing: 12) {
            Text(milestone.emoji)
                .font(.title3)
                .frame(width: 38, height: 38)
                .background(Circle().fill(Theme.color(for: milestone.kind).opacity(0.14)))

            VStack(alignment: .leading, spacing: 2) {
                Text(milestone.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                Text(milestone.date.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 4)

            VStack(alignment: .trailing, spacing: 0) {
                Text(value)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(isPast ? Color.secondary : Theme.color(for: milestone.kind))
                if daysLeft != 0 {
                    Text(abs(daysLeft) == 1 ? "day" : "days")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.vertical, 2)
    }

    private var value: String {
        if daysLeft == 0 { return "Today" }
        if daysLeft > 0 { return "\(daysLeft)" }
        return "\(-daysLeft)"
    }
}

struct SpecialDayRow: View {
    let day: SpecialDay

    var body: some View {
        HStack(spacing: 12) {
            Text(day.emoji)
                .font(.title3)
                .frame(width: 38, height: 38)
                .background(Circle().fill(Theme.mint.opacity(0.14)))

            VStack(alignment: .leading, spacing: 2) {
                Text(day.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                Text(day.date.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 4)

            Image(systemName: day.repeatRule.symbolName)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 2)
    }
}
