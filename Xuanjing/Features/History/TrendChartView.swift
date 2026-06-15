import SwiftUI
import Charts

struct TrendChartView: View {
    let readings: [DailyReading]

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("近7日能量趋势")
                .font(Theme.Fonts.caption)
                .foregroundColor(ThemeColors.smokeGray)

            if #available(iOS 16.0, *) {
                Chart {
                    ForEach(readings) { reading in
                        BarMark(
                            x: .value("日期", reading.formattedDate),
                            y: .value("能量", reading.energy.total)
                        )
                        .foregroundStyle(ThemeColors.palaceGold.gradient)
                        .cornerRadius(Theme.Chart.barCornerRadius)
                    }
                }
                .frame(height: 120)
                .chartXAxis {
                    AxisMarks(values: .automatic) { _ in
                        AxisValueLabel()
                            .foregroundStyle(ThemeColors.smokeGray)
                    }
                }
                .chartYAxis {
                    AxisMarks(values: .automatic) { _ in
                        AxisGridLine()
                            .foregroundStyle(ThemeColors.smokeGray.opacity(0.2))
                        AxisValueLabel()
                            .foregroundStyle(ThemeColors.smokeGray)
                    }
                }
            } else {
                // Fallback for older iOS versions
                LegacyBarChartView(readings: readings)
            }
        }
        .padding(Theme.Spacing.md)
        .background(ThemeColors.nebulaPurple)
        .cornerRadius(Theme.CornerRadius.large)
        .padding(.horizontal, Theme.Spacing.md)
    }
}

// MARK: - Legacy Bar Chart (Fallback)
struct LegacyBarChartView: View {
    let readings: [DailyReading]

    var body: some View {
        HStack(alignment: .bottom, spacing: Theme.Spacing.sm) {
            ForEach(readings) { reading in
                VStack(spacing: Theme.Spacing.xs) {
                    RoundedRectangle(cornerRadius: Theme.Chart.barCornerRadius)
                        .fill(ThemeColors.palaceGold.gradient)
                        .frame(width: Theme.Chart.barWidth, height: CGFloat(reading.energy.total) * 0.8)

                    Text(reading.formattedDate)
                        .font(.system(size: 9))
                        .foregroundColor(ThemeColors.smokeGray)
                }
            }
        }
        .frame(height: 120)
    }
}

#Preview {
    let readings = [
        DailyReading(id: UUID(), date: Date(), cards: [], positions: [], energy: EnergyValue(total: 72, love: 70, career: 75, growth: 71), actions: [], insights: [], combinationInsight: "", positionInsights: [], personalizedNarratives: []),
        DailyReading(id: UUID(), date: Date(), cards: [], positions: [], energy: EnergyValue(total: 80, love: 78, career: 82, growth: 80), actions: [], insights: [], combinationInsight: "", positionInsights: [], personalizedNarratives: [])
    ]
    TrendChartView(readings: readings)
        .background(ThemeColors.deepBlack)
}