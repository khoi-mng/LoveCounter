import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var store: LoveStore
    @Environment(\.dismiss) private var dismiss

    @State private var showResetAlert = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Your name", text: $store.data.yourName)
                    TextField("Partner's name", text: $store.data.partnerName)
                } header: {
                    Text("Us")
                } footer: {
                    Text("Shown on the main card and in the widget label.")
                }

                Section {
                    DatePicker(
                        "Start date",
                        selection: $store.data.startDate,
                        in: ...Date(),
                        displayedComponents: .date
                    )
                } header: {
                    Text("Our story started")
                } footer: {
                    Text("That day counts as day 1.")
                }

                Section {
                    if SharedConfig.appGroupID == nil {
                        VStack(alignment: .leading, spacing: 6) {
                            Label("Widget date", systemImage: "rectangle.3.group")
                                .font(.subheadline.weight(.semibold))
                            Text("AltStore signs the app with a free Apple ID, which cannot use App Groups. The widget therefore keeps its own copy of the date: long-press it → Edit Widget → pick the same start date.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(.vertical, 2)
                    } else {
                        Label("The widget is synced automatically.", systemImage: "checkmark.seal.fill")
                            .font(.subheadline)
                            .foregroundStyle(.green)
                    }
                } header: {
                    Text("Widget")
                }

                Section {
                    Button("Reset everything", role: .destructive) {
                        showResetAlert = true
                    }
                }

                Section {
                    NavigationLink {
                        AboutView()
                    } label: {
                        Label("About Khi and Chuot", systemImage: "heart.circle.fill")
                    }
                } footer: {
                    Text("Made for two. ❤️")
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .alert("Reset everything?", isPresented: $showResetAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Reset", role: .destructive) { store.reset() }
            } message: {
                Text("This clears the start date and every special day.")
            }
        }
    }
}

// MARK: - Shared toolbar entry point

private struct SettingsSheetModifier: ViewModifier {
    @Binding var isPresented: Bool

    func body(content: Content) -> some View {
        content
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isPresented = true
                    } label: {
                        Image(systemName: "gearshape")
                    }
                    .accessibilityLabel("Settings")
                }
            }
            .sheet(isPresented: $isPresented) {
                SettingsView()
            }
    }
}

extension View {
    func settingsSheet(isPresented: Binding<Bool>) -> some View {
        modifier(SettingsSheetModifier(isPresented: isPresented))
    }
}
