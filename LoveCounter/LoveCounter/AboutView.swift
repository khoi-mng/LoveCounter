import SwiftUI

struct AboutView: View {
    var body: some View {
        List {
            Section {
                VStack(spacing: 10) {
                    ZStack {
                        Circle()
                            .fill(Theme.gradient)
                            .frame(width: 88, height: 88)
                        Image(systemName: "heart.fill")
                            .font(.system(size: 38, weight: .bold))
                            .foregroundStyle(.white)
                    }
                    .shadow(color: Theme.pink.opacity(0.28), radius: 12, y: 6)
                    .padding(.bottom, 2)

                    Text("Khi and Chuot")
                        .font(.title2.bold())

                    Text("Love Counter")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .listRowBackground(Color.clear)
            }

            Section {
                Text("A little home for Khi and Chuot's story: every day together, every anniversary and every milestone, counted with love.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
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
