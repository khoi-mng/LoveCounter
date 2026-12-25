import SwiftUI
import Combine

struct CounterView: View {
    @EnvironmentObject private var store: LoveStore

    @State private var now = Date()
    @State private var showDatePicker = false
    @State private var showSettings = false

    private let ticker = Timer.publish(every: 60, on: .main, in: .common).autoconnect()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    heroCard
                    statsRow
                    nextMilestoneCard
                    if SharedConfig.appGroupID == nil {
                        widgetHint
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 8)
                .padding(.bottom, 32)
            }
            .background(Theme.background.ignoresSafeArea())
            .navigationTitle("Love Counter")
            .navigationBarTitleDisplayMode(.inline)
            .settingsSheet(isPresented: $showSettings)
            .sheet(isPresented: $showDatePicker) {
                StartDateSheet()
            }
            .onReceive(ticker) { now = $0 }
        }
    }

    // MARK: - Values

    private var daysTogether: Int {
        DateMath.daysTogether(start: store.data.startDate, today: now)
    }

    private var breakdown: (years: Int, months: Int, days: Int) {
        let calendar = DateMath.calendar
        let components = calendar.dateComponents(
            [.year, .month, .day],
            from: calendar.startOfDay(for: store.data.startDate),
            to: calendar.startOfDay(for: now)
        )
        return (
            max(0, components.year ?? 0),
            max(0, components.month ?? 0),
            max(0, components.day ?? 0)
        )
    }

    private var namesLine: String {
        let yours = store.data.yourName.trimmingCharacters(in: .whitespaces)
        let theirs = store.data.partnerName.trimmingCharacters(in: .whitespaces)
        switch (yours.isEmpty, theirs.isEmpty) {
        case (true, true): return "Our story"
        case (false, true): return yours
        case (true, false): return theirs
        default: return "\(yours)  &  \(theirs)"
        }
    }

    private var shareText: String {
        "We've been together for \(daysTogether) days 💕"
    }

    // MARK: - Hero

    private var heroCard: some View {
        ZStack(alignment: .topTrailing) {
            VStack(spacing: 4) {
                Text(namesLine)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.white.opacity(0.92))
                    .lineLimit(1)

                Text("\(daysTogether)")
                    .font(.system(size: 78, weight: .heavy, design: .rounded))
                    .foregroundStyle(Color.white)
                    .monospacedDigit()
                    .contentTransition(.numericText())
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)

                Text(daysTogether == 1 ? "day together" : "days together")
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(Color.white.opacity(0.92))

                Text("since \(DateMath.mediumDate(store.data.startDate))")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(Theme.forest.opacity(0.85))
                    .padding(.top, 10)

                Text("\(breakdown.years)y · \(breakdown.months)m · \(breakdown.days)d")
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(Theme.forest)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(Theme.forest.opacity(0.12)))
                    .padding(.top, 6)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 34)
            .padding(.horizontal, 24)

            HStack(spacing: 8) {
                Button {
                    showDatePicker = true
                } label: {
                    heroIcon("calendar")
                }
                .accessibilityLabel("Change start date")

                ShareLink(item: shareText) {
                    heroIcon("square.and.arrow.up")
                }
                .accessibilityLabel("Share")
            }
            .padding(14)
        }
        .background(heroBackground)
        .shadow(color: Theme.forest.opacity(0.30), radius: 20, x: 0, y: 12)
    }

    private var heroBackground: some View {
        RoundedRectangle(cornerRadius: 30, style: .continuous)
            .fill(Theme.gradient)
            .overlay(alignment: .topLeading) {
                Image(systemName: "heart.fill")
                    .font(.system(size: 110))
                    .foregroundStyle(Color.white.opacity(0.10))
                    .rotationEffect(.degrees(-16))
                    .offset(x: -26, y: -34)
            }
            .overlay(alignment: .bottomTrailing) {
                Image(systemName: "heart.fill")
                    .font(.system(size: 140))
                    .foregroundStyle(Theme.forest.opacity(0.09))
                    .rotationEffect(.degrees(14))
                    .offset(x: 34, y: 44)
            }
            .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
    }

    private func heroIcon(_ systemName: String) -> some View {
        Image(systemName: systemName)
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(Color.white)
            .frame(width: 30, height: 30)
            .background(Circle().fill(Color.white.opacity(0.18)))
    }

    // MARK: - Stats

    private var statsRow: some View {
        HStack(spacing: 10) {
            statCard(value: "\(daysTogether / 7)", label: "weeks")
            statCard(value: "\(breakdown.years * 12 + breakdown.months)", label: "months")
            statCard(value: "\(breakdown.years)", label: "years")
        }
    }

    private func statCard(value: String, label: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundStyle(Theme.accent)
                .minimumScaleFactor(0.6)
                .lineLimit(1)
            Text(label)
                .font(.caption2.weight(.medium))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Theme.card)
        )
    }

    // MARK: - Next milestone

    @ViewBuilder
    private var nextMilestoneCard: some View {
        if let next = store.nextMilestone {
            let daysLeft = DateMath.dayCount(from: now, to: next.date)
            VStack(alignment: .leading, spacing: 10) {
                Text("NEXT MILESTONE")
                    .font(.caption2.weight(.bold))
                    .tracking(1.2)
                    .foregroundStyle(.secondary)

                HStack(spacing: 12) {
                    Text(next.emoji)
                        .font(.system(size: 28))
                        .frame(width: 46, height: 46)
                        .background(Circle().fill(Theme.color(for: next.kind).opacity(0.14)))

                    VStack(alignment: .leading, spacing: 2) {
                        Text(next.title)
                            .font(.headline)
                            .foregroundStyle(.primary)
                        Text(next.date.formatted(date: .abbreviated, time: .omitted))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Spacer(minLength: 4)

                    VStack(alignment: .trailing, spacing: 0) {
                        Text(daysLeft == 0 ? "today" : "\(daysLeft)")
                            .font(daysLeft == 0 ? Font.headline : Font.title2.bold())
                            .foregroundStyle(Theme.accent)
                        if daysLeft != 0 {
                            Text(daysLeft == 1 ? "day" : "days")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .loveCard()
        }
    }

    // MARK: - Widget hint

    private var widgetHint: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "rectangle.3.group.fill")
                .font(.title3)
                .foregroundStyle(Theme.gold)

            VStack(alignment: .leading, spacing: 4) {
                Text("Add the widget")
                    .font(.subheadline.weight(.semibold))
                Text("Long-press the Home Screen → + → Love Counter. Because the app is signed with AltStore, tap the widget → Edit Widget and pick the same start date once.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .loveCard(padding: 14)
    }
}

// MARK: - Start date sheet

struct StartDateSheet: View {
    @EnvironmentObject private var store: LoveStore
    @Environment(\.dismiss) private var dismiss

    @State private var date = Date()

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    DatePicker(
                        "Start date",
                        selection: $date,
                        in: ...Date(),
                        displayedComponents: .date
                    )
                    .datePickerStyle(.graphical)
                } header: {
                    Text("Our story started on")
                } footer: {
                    Text("The count includes this day as day 1.")
                }
            }
            .navigationTitle("Start date")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        store.data.startDate = DateMath.startOfDay(date)
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
            .onAppear {
                date = store.data.startDate
            }
        }
        .presentationDetents([.large])
    }
}
