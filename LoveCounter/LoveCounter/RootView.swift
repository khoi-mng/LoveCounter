import SwiftUI

struct RootView: View {
    @State private var selection = 0

    var body: some View {
        TabView(selection: $selection) {
            CounterView()
                .tabItem { Label("Together", systemImage: "heart.fill") }
                .tag(0)

            CalendarView()
                .tabItem { Label("Calendar", systemImage: "calendar") }
                .tag(1)

            MilestonesView()
                .tabItem { Label("Milestones", systemImage: "sparkles") }
                .tag(2)
        }
        .tint(Theme.accent)
    }
}
