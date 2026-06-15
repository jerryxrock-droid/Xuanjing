import SwiftUI

enum Theme {
    enum Fonts {
        static let largeTitle = Font.system(size: 34, weight: .bold)
        static let title = Font.system(size: 22, weight: .semibold)
        static let headline = Font.system(size: 17, weight: .semibold)
        static let body = Font.system(size: 16, weight: .regular)
        static let actionText = Font.system(size: 15, weight: .medium)
        static let caption = Font.system(size: 13, weight: .medium)
        static let cardNameEnglish = Font.system(size: 12, weight: .regular, design: .serif).italic()
        static let energyValue = Font.system(size: 42, weight: .bold, design: .rounded)
        static let energySub = Font.system(size: 18, weight: .semibold, design: .rounded)
    }

    enum Spacing {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
        static let xxl: CGFloat = 48
    }

    enum CornerRadius {
        static let small: CGFloat = 8
        static let medium: CGFloat = 12
        static let large: CGFloat = 16
        static let card: CGFloat = 10
        static let capsule: CGFloat = 18
    }

    enum Button {
        static let height: CGFloat = 52
        static let cornerRadius: CGFloat = 12
        static let borderWidth: CGFloat = 1
    }

    enum Card {
        static let width: CGFloat = 80
        static let height: CGFloat = 120
        static let cornerRadius: CGFloat = 8
        static let borderWidth: CGFloat = 0.5
        static let selectedBorderWidth: CGFloat = 2
    }

    enum Chart {
        static let barWidth: CGFloat = 28
        static let barCornerRadius: CGFloat = 3
    }
}