import SwiftUI

enum Theme {
    static let pink = Color(red: 0.96, green: 0.30, blue: 0.52)
    static let rose = Color(red: 0.99, green: 0.52, blue: 0.66)
    static let lilac = Color(red: 0.60, green: 0.42, blue: 0.95)
    static let peach = Color(red: 1.00, green: 0.76, blue: 0.62)
    static let mint = Color(red: 0.24, green: 0.72, blue: 0.62)

    static let background = Color(uiColor: .systemGroupedBackground)
    static let card = Color(uiColor: .secondarySystemGroupedBackground)

    static let gradient = LinearGradient(
        colors: [pink, lilac],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let warmGradient = LinearGradient(
        colors: [rose, peach],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    // MARK: Widget palette (dark green -> baby yellow)

    /// Deep forest green: top of the widget gradient, behind the white text.
    static let forest = Color(red: 0.04, green: 0.22, blue: 0.14)
    /// Mid green the dark green passes through on its way to the yellow.
    static let leaf = Color(red: 0.22, green: 0.48, blue: 0.30)
    /// Soft baby yellow: blooms toward the bottom of the widget.
    static let babyYellow = Color(red: 1.00, green: 0.94, blue: 0.64)

    /// Keeps the upper part dark green so the white text stays readable,
    /// then blends into baby yellow toward the bottom.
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
        case .start: return pink
        case .yearly: return lilac
        case .monthly: return rose
        case .hundred: return peach
        case .custom: return mint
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
                    .shadow(color: Theme.pink.opacity(0.10), radius: 14, x: 0, y: 8)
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
