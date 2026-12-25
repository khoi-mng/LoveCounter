import SwiftUI

struct AddEditSpecialDayView: View {
    @EnvironmentObject private var store: LoveStore
    @Environment(\.dismiss) private var dismiss

    let day: SpecialDay?

    @State private var title = ""
    @State private var date = Date()
    @State private var repeatRule: RepeatRule = .yearly
    @State private var emoji = "💗"
    @State private var note = ""

    private let emojis = [
        "💗", "💞", "💋", "🤝", "🌹", "🎂",
        "✈️", "🏖️", "🎬", "🍽️", "🎁", "💍",
        "🏠", "🐾", "⭐️", "🎵"
    ]

    private var isEditing: Bool { day != nil }

    private var repeatFooter: String {
        switch repeatRule {
        case .none:
            return "A one-off day in your story."
        case .yearly:
            return "Comes back every year — the anniversary of that day."
        case .monthly:
            return "Comes back every month — e.g. 6 months since your first hand hold."
        }
    }

    private var canSave: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("First hand hold", text: $title)
                } header: {
                    Text("What happened?")
                }

                Section {
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                    Picker("Repeat", selection: $repeatRule) {
                        ForEach(RepeatRule.allCases, id: \.self) { rule in
                            Text(rule.label).tag(rule)
                        }
                    }
                } header: {
                    Text("When")
                } footer: {
                    Text(repeatFooter)
                }

                Section("Icon") {
                    emojiPicker
                }

                Section("Note (optional)") {
                    TextField("Add a memory", text: $note, axis: .vertical)
                        .lineLimit(2...4)
                }
            }
            .navigationTitle(isEditing ? "Edit special day" : "New special day")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .fontWeight(.semibold)
                        .disabled(!canSave)
                }
            }
            .onAppear(perform: load)
        }
    }

    private var emojiPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(emojis, id: \.self) { candidate in
                    Button {
                        emoji = candidate
                    } label: {
                        Text(candidate)
                            .font(.title3)
                            .frame(width: 42, height: 42)
                            .background(
                                Circle().fill(emoji == candidate ? Theme.accent.opacity(0.22) : Color.clear)
                            )
                            .overlay(
                                Circle().strokeBorder(
                                    emoji == candidate ? Theme.accent : Color.clear,
                                    lineWidth: 1.5
                                )
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.vertical, 2)
        }
    }

    private func load() {
        guard let day else { return }
        title = day.title
        date = day.date
        repeatRule = day.repeatRule
        emoji = day.emoji
        note = day.note
    }

    private func save() {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        let value = SpecialDay(
            id: day?.id ?? UUID(),
            title: trimmed,
            date: DateMath.startOfDay(date),
            repeatRule: repeatRule,
            emoji: emoji,
            note: note.trimmingCharacters(in: .whitespacesAndNewlines)
        )

        if isEditing {
            store.updateSpecialDay(value)
        } else {
            store.addSpecialDay(value)
        }
        dismiss()
    }
}
