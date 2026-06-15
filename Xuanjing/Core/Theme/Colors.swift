import SwiftUI

enum ThemeColors {
    // 深色主题颜色 (Dark Mode Only)
    static let deepBlack = Color(hex: "0A0910")        // 主背景
    static let nebulaPurple = Color(hex: "1C1530")     // 卡片背景
    static let palaceGold = Color(hex: "D4A843")       // 强调色、CTA、标题
    static let palaceGoldDark = Color(hex: "B8902A")   // 浅色模式下的金色
    static let moonlightSilver = Color(hex: "E8E4D9")  // 正文主色
    static let smokeGray = Color(hex: "8A8280")         // 辅助文字
    static let alertRed = Color(hex: "8B2020")          // 警告、逆位标注
    static let energyGreen = Color(hex: "2E7D5B")       // 能量值上升趋势

    // 半透明变体
    static let goldBorder = Color(hex: "D4A843").opacity(0.25)
    static let cardBorder = Color(hex: "D4A843").opacity(0.15)
    static let goldGlow = Color(hex: "D4A843").opacity(0.4)

    // 渐变
    static let goldGradient = LinearGradient(
        colors: [Color(hex: "D4A843"), Color(hex: "B8902A")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let energyBarGradient = LinearGradient(
        colors: [Color(hex: "D4A843").opacity(0.3), Color(hex: "D4A843")],
        startPoint: .bottom,
        endPoint: .top
    )
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r, g, b: UInt64
        switch hex.count {
        case 6:
            (r, g, b) = (int >> 16, int >> 8 & 0xFF, int & 0xFF)
        default:
            (r, g, b) = (0, 0, 0)
        }
        self.init(.sRGB, red: Double(r) / 255, green: Double(g) / 255, blue: Double(b) / 255, opacity: 1)
    }
}