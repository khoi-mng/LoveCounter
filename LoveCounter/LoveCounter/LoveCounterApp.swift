import SwiftUI

@main
struct LoveCounterApp: App {
    @StateObject private var store = LoveStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .tint(Theme.accent)
        }
    }
}
