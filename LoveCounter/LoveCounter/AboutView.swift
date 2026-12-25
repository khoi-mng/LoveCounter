import SwiftUI

struct AboutView: View {
    var body: some View {
        List {
            Section {
                VStack(spacing: 10) {
                    ZStack {
                        Circle()
                            .fill(Theme.babyYellow)
                            .frame(width: 88, height: 88)
                        Image(systemName: "heart.fill")
                            .font(.system(size: 38, weight: .bold))
                            .foregroundStyle(Theme.forest)
                    }
                    .shadow(color: Theme.honey.opacity(0.45), radius: 12, y: 6)
                    .padding(.bottom, 2)

                    Text("Love Counter")
                        .font(.title2.bold())

                    Text("An app for and only for Khi and Chuot")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .listRowBackground(Color.clear)
            }

            Section {
                LabeledContent("Version", value: "1.0")
                LabeledContent("Storage", value: "On this iPhone")
                LabeledContent("Network", value: "None, stays private")
            }
        }
        .navigationTitle("About")
        .navigationBarTitleDisplayMode(.inline)
    }
}
