import SwiftUI
import Charts

struct HistoryView: View {
    @EnvironmentObject var appState: AppState
    @State private var showContent = false
    @State private var historyReadings: [DailyReading] = []

    var body: some View {
        NavigationStack {
            ZStack {
                ThemeColors.deepBlack
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: Theme.Spacing.lg) {
                        // 7日能量趋势图
                        if !historyReadings.isEmpty {
                            TrendChartView(readings: historyReadings)
                                .opacity(showContent ? 1 : 0)
                        }

                        // 历史列表
                        if historyReadings.isEmpty {
                            EmptyHistoryView()
                        } else {
                            HistoryListView(readings: historyReadings)
                        }
                    }
                    .padding(.top, Theme.Spacing.md)
                }
            }
            .navigationTitle("历史")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(ThemeColors.deepBlack, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .tint(ThemeColors.palaceGold)
        .onAppear {
            loadHistory()
            withAnimation(.easeOut(duration: 0.6)) {
                showContent = true
            }
        }
    }

    private func loadHistory() {
        // 加载历史记录（目前只显示今日缓存）
        if let today = appState.todayReading {
            historyReadings = [today]
        }
    }
}

// MARK: - Empty History View
struct EmptyHistoryView: View {
    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Spacer()

            Image(systemName: "clock")
                .font(.system(size: 60))
                .foregroundColor(ThemeColors.smokeGray)

            Text("还没有记录")
                .font(Theme.Fonts.headline)
                .foregroundColor(ThemeColors.moonlightSilver)

            Text("开始你的第一次探索吧")
                .font(Theme.Fonts.caption)
                .foregroundColor(ThemeColors.smokeGray)

            Spacer()
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 100)
    }
}

// MARK: - History List View
struct HistoryListView: View {
    let readings: [DailyReading]

    var body: some View {
        LazyVStack(spacing: Theme.Spacing.md) {
            ForEach(readings) { reading in
                HistoryItemView(reading: reading)
            }
        }
        .padding(.horizontal, Theme.Spacing.md)
    }
}

// MARK: - History Item View
struct HistoryItemView: View {
    let reading: DailyReading

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            // 日期和能量
            HStack {
                Text(reading.formattedDate)
                    .font(Theme.Fonts.caption)
                    .foregroundColor(ThemeColors.smokeGray)

                Spacer()

                Text("能量 \(reading.energy.total)")
                    .font(Theme.Fonts.caption)
                    .foregroundColor(ThemeColors.palaceGold)
            }

            // 牌面缩略
            HStack(spacing: Theme.Spacing.md) {
                ForEach(Array(zip(reading.cards.indices, reading.cards)), id: \.0) { index, card in
                    HStack(spacing: Theme.Spacing.xs) {
                        Text(card.symbol ?? "")
                            .font(.system(size: 20))

                        Text(card.nameCN)
                            .font(.system(size: 12))
                            .foregroundColor(ThemeColors.moonlightSilver)
                    }
                }
            }

            // 行动建议
            if let action = reading.actions.first {
                Text(action)
                    .font(.system(size: 13))
                    .foregroundColor(ThemeColors.smokeGray)
                    .lineLimit(2)
            }
        }
        .padding(Theme.Spacing.md)
        .background(ThemeColors.nebulaPurple)
        .cornerRadius(Theme.CornerRadius.large)
    }
}

#Preview {
    HistoryView()
        .environmentObject(AppState())
}