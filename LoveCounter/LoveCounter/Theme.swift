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
