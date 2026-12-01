import Foundation
import Combine
#if canImport(WidgetKit)
import WidgetKit
#endif

// MARK: - Shared container configuration

enum SharedConfig {
    /// AltStore / free Apple ID signing cannot use App Groups, so this stays `nil`
    /// and the app simply uses its own UserDefaults.
    ///
    /// With a paid Apple Developer account:
    ///   1. Add the "App Groups" capability to BOTH targets.
    ///   2. Create a group (e.g. `group.com.lovecounter.shared`).
    ///   3. Put that identifier here.
    /// The widget then reads the app's data automatically.
    static let appGroupID: String? = nil
}

// MARK: - Persistence

enum LoveDataStore {
    static let storageKey = "lovecounter.data.v1"

    static var defaults: UserDefaults {
        if let groupID = SharedConfig.appGroupID,
           let shared = UserDefaults(suiteName: groupID) {
            return shared
        }
        return .standard
    }

    static func load() -> LoveData? {
        guard let raw = defaults.data(forKey: storageKey) else { return nil }
        return try? JSONDecoder().decode(LoveData.self, from: raw)
    }

    static func save(_ data: LoveData) {
        guard let raw = try? JSONEncoder().encode(data) else { return }
        defaults.set(raw, forKey: storageKey)
    }

    static func clear() {
        defaults.removeObject(forKey: storageKey)
    }
}

// MARK: - Observable store used by the app

final class LoveStore: ObservableObject {
    @Published var data: LoveData {
        didSet {
            LoveDataStore.save(data)
            refreshWidgets()
        }
    }

    init() {
        data = LoveDataStore.load() ?? LoveData.fresh()
    }

    // MARK: Derived values

    var engine: MilestoneEngine {
        MilestoneEngine(startDate: data.startDate, specialDays: data.specialDays)
    }

    var daysTogether: Int {
        DateMath.daysTogether(start: data.startDate)
    }

    var nextMilestone: Milestone? {
        engine.upcoming(limit: 1).first
    }

    var upcomingMilestones: [Milestone] {
        engine.upcoming(limit: 12)
    }

    var recentMilestones: [Milestone] {
        engine.past(limit: 5)
    }

    var hasStarted: Bool {
        DateMath.startOfDay(data.startDate) <= DateMath.startOfDay(Date())
    }

    // MARK: Mutations

    func addSpecialDay(_ day: SpecialDay) {
        data.specialDays.append(day)
    }

    func updateSpecialDay(_ day: SpecialDay) {
        guard let index = data.specialDays.firstIndex(where: { $0.id == day.id }) else { return }
        data.specialDays[index] = day
    }

    func deleteSpecialDay(_ day: SpecialDay) {
        data.specialDays.removeAll { $0.id == day.id }
    }

    func reset() {
        data = LoveData.fresh()
        LoveDataStore.clear()
    }

    // MARK: Widget refresh

    private func refreshWidgets() {
        #if canImport(WidgetKit)
        WidgetCenter.shared.reloadAllTimelines()
        #endif
    }
}
