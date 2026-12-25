import SwiftUI

struct DaySelection: Identifiable {
    let date: Date
    var id: TimeInterval { date.timeIntervalSince1970 }
}

struct CalendarView: View {
    @EnvironmentObject private var store: LoveStore

    @State private var month = Date()
    @State private var selection: DaySelection?
    @State private var showSettings = false

    private var calendar: Calendar { DateMath.calendar }
    private var engine: MilestoneEngine { store.engine }

    private var gridColumns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: 2), count: 7)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    monthHeader
                    weekdayHeader
                    grid
                    monthSection
                }
                .padding(.horizontal, 14)
                .padding(.top, 4)
                .padding(.bottom, 28)
            }
            .background(Theme.background.ignoresSafeArea())
            .navigationTitle("Calendar")
            .navigationBarTitleDisplayMode(.inline)
            .settingsSheet(isPresented: $showSettings)
            .sheet(item: $selection) { item in
                DayDetailSheet(date: item.date)
            }
        }
    }

    // MARK: - Header

    private var monthHeader: some View {
        VStack(spacing: 6) {
            HStack(spacing: 16) {
                Button { shiftMonth(-1) } label: {
                    Image(systemName: "chevron.left")
                        .font(.headline)
                        .frame(width: 34, height: 34)
                        .background(Circle().fill(Theme.card))
                }
                .buttonStyle(.plain)

                VStack(spacing: 0) {
                    Text(month.formatted(.dateTime.month(.wide)))
                        .font(.title3.weight(.bold))
                    Text(month.formatted(.dateTime.year()))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(minWidth: 150)

                Button { shiftMonth(1) } label: {
                    Image(systemName: "chevron.right")
                        .font(.headline)
                        .frame(width: 34, height: 34)
                        .background(Circle().fill(Theme.card))
                }
                .buttonStyle(.plain)
            }

            if !calendar.isDate(month, equalTo: Date(), toGranularity: .month) {
                Button("Back to today") {
                    withAnimation(.easeInOut(duration: 0.2)) { month = Date() }
                }
                .font(.caption.weight(.semibold))
            }
        }
        .padding(.top, 4)
    }

    private var weekdayHeader: some View {
        HStack(spacing: 2) {
            ForEach(0..<7, id: \.self) { index in
                Text(weekdaySymbols[index])
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal, 4)
    }

    private var weekdaySymbols: [String] {
        let cal = calendar
        let symbols = cal.shortStandaloneWeekdaySymbols
        let first = cal.firstWeekday - 1
        return (0..<7).map { symbols[(first + $0) % 7] }
    }

    // MARK: - Grid

    private var grid: some View {
        LazyVGrid(columns: gridColumns, spacing: 2) {
            ForEach(Array(cells.indices), id: \.self) { index in
                if let day = cells[index] {
                    dayCell(day)
                } else {
                    Color.clear.frame(height: 48)
                }
            }
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 6)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Theme.card)
        )
    }

    private var cells: [Date?] {
        guard let interval = calendar.dateInterval(of: .month, for: month) else { return [] }
        let weekdayOfFirst = calendar.component(.weekday, from: interval.start)
        let leading = (weekdayOfFirst - calendar.firstWeekday + 7) % 7
        let dayCount = calendar.range(of: .day, in: .month, for: month)?.count ?? 30

        var result: [Date?] = Array(repeating: nil, count: leading)
        for index in 0..<dayCount {
            result.append(calendar.date(byAdding: .day, value: index, to: interval.start))
        }
        while result.count % 7 != 0 {
            result.append(nil)
        }
        return result
    }

    private func dayCell(_ day: Date) -> some View {
        let events = engine.events(on: day)
        let isToday = calendar.isDateInToday(day)
        let isStart = calendar.isDate(day, inSameDayAs: store.data.startDate)
        let isSelected = selection.map { calendar.isDate(day, inSameDayAs: $0.date) } ?? false

        return Button {
            if !events.isEmpty {
                selection = DaySelection(date: day)
            }
        } label: {
            VStack(spacing: 3) {
                ZStack {
                    if isToday {
                        Circle().fill(Theme.accent).frame(width: 28, height: 28)
                    } else if isSelected {
                        Circle().fill(Color.primary.opacity(0.10)).frame(width: 28, height: 28)
                    } else if isStart {
                        Circle().fill(Theme.accent.opacity(0.16)).frame(width: 28, height: 28)
                    }

                    Text("\(calendar.component(.day, from: day))")
                        .font(.system(
                            size: 14,
                            weight: isToday || isStart ? .bold : .regular,
                            design: .rounded
                        ))
                        .foregroundStyle(isToday ? Color.white : (isStart ? Theme.accent : Color.primary))
                }
                .frame(height: 28)

                HStack(spacing: 2) {
                    ForEach(Array(events.prefix(3))) { event in
                        Circle()
                            .fill(Theme.color(for: event.kind))
                            .frame(width: 4, height: 4)
                    }
                }
                .frame(height: 6)
            }
            .frame(maxWidth: .infinity, minHeight: 46)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: - Month events

    private var monthSection: some View {
        let events = engine.events(inMonthOf: month)

        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("This month")
                    .font(.headline)
                Spacer()
                Text("\(events.count)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }

            if events.isEmpty {
                Text("Nothing yet. Add a special day from the Milestones tab and it will show up here.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                ForEach(events) { event in
                    HStack(spacing: 12) {
                        Text(event.emoji)
                            .font(.title3)
                            .frame(width: 34, height: 34)
                            .background(Circle().fill(Theme.color(for: event.kind).opacity(0.14)))

                        VStack(alignment: .leading, spacing: 1) {
                            Text(event.title)
                                .font(.subheadline.weight(.medium))
                            Text(event.date.formatted(date: .abbreviated, time: .omitted))
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }

                        Spacer(minLength: 4)

                        Text(daysLabel(for: event))
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(Theme.color(for: event.kind))
                    }
                    .padding(10)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(Theme.card)
                    )
                }
            }
        }
        .padding(.top, 4)
    }

    private func daysLabel(for milestone: Milestone) -> String {
        let difference = DateMath.dayCount(from: Date(), to: milestone.date)
        if difference == 0 { return "today" }
        if difference > 0 { return "in \(difference)d" }
        return "\(-difference)d ago"
    }

    private func shiftMonth(_ value: Int) {
        withAnimation(.easeInOut(duration: 0.2)) {
            month = calendar.date(byAdding: .month, value: value, to: month) ?? month
        }
    }
}

// MARK: - Day detail

struct DayDetailSheet: View {
    @EnvironmentObject private var store: LoveStore
    @Environment(\.dismiss) private var dismiss

    let date: Date

    private var events: [Milestone] { store.engine.events(on: date) }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(events) { event in
                        VStack(alignment: .leading, spacing: 4) {
                            Text("\(event.emoji)  \(event.title)")
                                .font(.headline)
                            if !event.note.isEmpty {
                                Text(event.note)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                } header: {
                    Text(date.formatted(.dateTime.weekday(.wide).day().month(.wide).year()))
                }

                Section {
                    LabeledContent("Day number", value: "Day \(store.engine.dayNumber(for: date))")
                    LabeledContent("From today", value: relativeLabel)
                }
            }
            .navigationTitle("On this day")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private var relativeLabel: String {
        let difference = DateMath.dayCount(from: Date(), to: date)
        if difference == 0 { return "today" }
        if difference > 0 { return "in \(difference) days" }
        return "\(-difference) days ago"
    }
}
