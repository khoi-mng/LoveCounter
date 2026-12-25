import SwiftUI

enum Theme {
    // Palette: dark green -> baby yellow

    static let forest = Color(red: 0.04, green: 0.22, blue: 0.14)
    static let accent = Color(red: 0.09, green: 0.42, blue: 0.27)
    static let leaf = Color(red: 0.22, green: 0.48, blue: 0.30)
    static let gold = Color(red: 0.80, green: 0.60, blue: 0.08)
    static let honey = Color(red: 0.93, green: 0.72, blue: 0.18)
    static let babyYellow = Color(red: 1.00, green: 0.94, blue: 0.64)

    static let background = Color(uiColor: .systemGroupedBackground)
    static let card = Color(uiColor: .secondarySystemGroupedBackground)

    /// Hero card: dark green on top, then a balanced fade into baby yellow
    /// so both colours share the card (white text on the green, dark on the yellow).
    static let gradient = LinearGradient(
        stops: [
            .init(color: forest, location: 0.0),
            .init(color: forest, location: 0.66),
            .init(color: babyYellow, location: 0.685),
            .init(color: babyYellow, location: 1.0)
        ],
        startPoint: .top,
        endPoint: .bottom
    )

    /// Widget: dark green holds longer so the white text stays readable,
    /// then the yellow blooms toward the bottom.
    static let widgetGradient = LinearGradient(
        stops: [
            .init(color: forest, location: 0.0),
            .init(color: forest, location: 0.60),
            .init(color: leaf, location: 0.82),
            .init(color: babyYellow, location: 1.0)
        ],
        startPoint: .top,
        endPoint: .bottom
    )

    static func color(for kind: MilestoneKind) -> Color {
        switch kind {
        case .start: return accent
        case .yearly: return gold
        case .monthly: return honey
        case .hundred: return leaf
        case .custom: return forest
        }
    }
}

// MARK: - Card styling

struct LoveCard: ViewModifier {
    var padding: CGFloat = 16

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(Theme.card)
                    .shadow(color: Theme.forest.opacity(0.10), radius: 14, x: 0, y: 8)
            )
    }
}

extension View {
    func loveCard(padding: CGFloat = 16) -> some View {
        modifier(LoveCard(padding: padding))
    }
}

// MARK: - Formatting helpers

extension Date {
    var shortDay: String {
        formatted(date: .abbreviated, time: .omitted)
    }
}
