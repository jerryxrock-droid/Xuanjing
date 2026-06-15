import SwiftUI

struct EnergyMeterView: View {
    let energy: EnergyValue
    @State private var animatedTotal: Int = 0
    @State private var showContent = false

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            // 主能量值
            VStack(spacing: Theme.Spacing.xs) {
                Text("今日能量值")
                    .font(Theme.Fonts.caption)
                    .foregroundColor(ThemeColors.smokeGray)

                HStack(alignment: .lastTextBaseline, spacing: Theme.Spacing.xs) {
                    Text("\(animatedTotal)")
                        .font(Theme.Fonts.energyValue)
                        .foregroundColor(ThemeColors.palaceGold)
                        .contentTransition(.numericText())

                    Text("/ 100")
                        .font(Theme.Fonts.body)
                        .foregroundColor(ThemeColors.smokeGray)
                }
            }
            .opacity(showContent ? 1 : 0)

            // 能量进度条
            EnergyBar(value: animatedTotal, maxValue: 100)
                .frame(height: 8)
                .padding(.horizontal, Theme.Spacing.xl)
                .opacity(showContent ? 1 : 0)

            // 三维度
            HStack(spacing: Theme.Spacing.md) {
                EnergyDimensionView(
                    icon: "heart.fill",
                    label: "情感",
                    value: energy.love,
                    maxValue: 100
                )

                EnergyDimensionView(
                    icon: "star.fill",
                    label: "事业",
                    value: energy.career,
                    maxValue: 100
                )

                EnergyDimensionView(
                    icon: "arrow.up.circle.fill",
                    label: "成长",
                    value: energy.growth,
                    maxValue: 100
                )
            }
        }
        .padding(Theme.Spacing.lg)
        .background(ThemeColors.nebulaPurple)
        .cornerRadius(Theme.CornerRadius.large)
        .padding(.horizontal, Theme.Spacing.md)
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) {
                showContent = true
            }
            animateValue()
        }
    }

    private func animateValue() {
        let steps = 20
        let duration = 0.8
        let stepDuration = duration / Double(steps)
        let increment = energy.total / steps

        for i in 0...steps {
            DispatchQueue.main.asyncAfter(deadline: .now() + stepDuration * Double(i)) {
                withAnimation(.linear(duration: stepDuration)) {
                    animatedTotal = min(i * increment, energy.total)
                }
            }
        }
    }
}

// MARK: - Energy Bar
struct EnergyBar: View {
    let value: Int
    let maxValue: Int

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(ThemeColors.deepBlack)

                RoundedRectangle(cornerRadius: 4)
                    .fill(ThemeColors.energyBarGradient)
                    .frame(width: geometry.size.width * CGFloat(value) / CGFloat(maxValue))
                    .animation(.easeOut(duration: 0.6), value: value)
            }
        }
    }
}

// MARK: - Energy Dimension View
struct EnergyDimensionView: View {
    let icon: String
    let label: String
    let value: Int
    let maxValue: Int

    @State private var animatedValue: Int = 0

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(ThemeColors.palaceGold)

            Text(label)
                .font(.system(size: 10))
                .foregroundColor(ThemeColors.smokeGray)

            Text("\(animatedValue)")
                .font(Theme.Fonts.energySub)
                .foregroundColor(ThemeColors.palaceGold)
                .contentTransition(.numericText())
        }
        .frame(maxWidth: .infinity)
        .onAppear {
            let steps = 15
            let duration = 0.8
            let stepDuration = duration / Double(steps)
            let increment = value / steps

            for i in 0...steps {
                DispatchQueue.main.asyncAfter(deadline: .now() + stepDuration * Double(i)) {
                    animatedValue = min(i * increment, value)
                }
            }
        }
    }
}

#Preview {
    EnergyMeterView(energy: EnergyValue(total: 78, love: 72, career: 85, growth: 76))
        .background(ThemeColors.deepBlack)
}