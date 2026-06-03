import SwiftUI

enum Theme {
    enum Color {
        static let accent = SwiftUI.Color(red: 0.49, green: 0.23, blue: 0.93)
        static let accentAlt = SwiftUI.Color(red: 0.39, green: 0.40, blue: 0.95)
        static let heroTop = SwiftUI.Color(red: 0.22, green: 0.12, blue: 0.45)
        static let heroBottom = SwiftUI.Color(red: 0.10, green: 0.10, blue: 0.14)
        static let card = SwiftUI.Color(.secondarySystemGroupedBackground)
        static let background = SwiftUI.Color(.systemGroupedBackground)
    }

    enum Spacing {
        static let xs: CGFloat = 8
        static let sm: CGFloat = 12
        static let md: CGFloat = 16
        static let lg: CGFloat = 20
        static let xl: CGFloat = 24
        static let xxl: CGFloat = 32
    }

    enum Radius {
        static let md: CGFloat = 14
        static let card: CGFloat = 18
    }

    static func horizontalPadding(width: CGFloat) -> CGFloat {
        width < 360 ? Spacing.md : Spacing.lg
    }
}
