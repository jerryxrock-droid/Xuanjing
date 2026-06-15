import SwiftUI

struct TodayView: View {
    @EnvironmentObject var appState: AppState
    @State private var showContent = false

    private var hasReading: Bool {
        appState.todayReading != nil
    }

    var body: some View {
        NavigationStack {
            ZStack {
                ThemeColors.deepBlack
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: Theme.Spacing.lg) {
                        // 顶部身份栏
                        if let profile = appState.userProfile {
                            IdentityBar(zodiac: profile.zodiac, mbti: profile.mbti)
                        }

                        // 日期显示
                        DateDisplay()

                        // 能量温度计
                        if let reading = appState.todayReading {
                            EnergyMeterView(energy: reading.energy)
                        } else {
                            EmptyEnergyMeter()
                        }

                        // 今日指引预览
                        TodayPreviewCard(reading: appState.todayReading)

                        // CTA按钮
                        NavigationLink(destination: ReadingFlowView()) {
                            Text(hasReading ? "重读今日指引" : "开始今日探索")
                                .font(Theme.Fonts.actionText)
                                .foregroundColor(ThemeColors.deepBlack)
                                .frame(maxWidth: .infinity)
                                .frame(height: Theme.Button.height)
                                .background(ThemeColors.goldGradient)
                                .cornerRadius(Theme.Button.cornerRadius)
                        }
                        .padding(.horizontal, Theme.Spacing.md)

                        // 今日行动预览
                        if let reading = appState.todayReading {
                            ActionPreviewCard(actions: reading.actions)
                        }

                        // 快速入口
                        QuickAccessRow()

                        Spacer(minLength: Theme.Spacing.xxl)
                    }
                    .padding(.top, Theme.Spacing.md)
                }
            }
            .navigationTitle("")
            .navigationBarHidden(true)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) {
                showContent = true
            }
        }
    }
}

// MARK: - Identity Bar
struct IdentityBar: View {
    let zodiac: Zodiac
    let mbti: MBTIType?

    var body: some View {
        HStack {
            HStack(spacing: Theme.Spacing.xs) {
                Text(zodiac.symbol)
                    .font(.system(size: 20))

                Text(zodiac.nameCN)
                    .font(Theme.Fonts.caption)
                    .foregroundColor(ThemeColors.moonlightSilver)
            }

            Spacer()

            if let mbti = mbti {
                Text(mbti.id)
                    .font(Theme.Fonts.caption)
                    .foregroundColor(ThemeColors.palaceGold)
                    .padding(.horizontal, Theme.Spacing.sm)
                    .padding(.vertical, Theme.Spacing.xs)
                    .background(ThemeColors.nebulaPurple)
                    .cornerRadius(Theme.CornerRadius.small)
            }
        }
        .padding(.horizontal, Theme.Spacing.md)
    }
}

// MARK: - Date Display
struct DateDisplay: View {
    var body: some View {
        Text("今日 · \(formattedDate())")
            .font(Theme.Fonts.caption)
            .foregroundColor(ThemeColors.smokeGray)
    }

    private func formattedDate() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "M月d日"
        return formatter.string(from: Date())
    }
}

// MARK: - Empty Energy Meter
struct EmptyEnergyMeter: View {
    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            RoundedRectangle(cornerRadius: Theme.CornerRadius.large)
                .fill(ThemeColors.nebulaPurple)
                .frame(height: 200)
                .overlay(
                    VStack(spacing: Theme.Spacing.sm) {
                        Image(systemName: "moon.stars.fill")
                            .font(.system(size: 40))
                            .foregroundColor(ThemeColors.smokeGray)

                        Text("等待开启")
                            .font(Theme.Fonts.caption)
                            .foregroundColor(ThemeColors.smokeGray)
                    }
                )
        }
        .padding(.horizontal, Theme.Spacing.md)
    }
}

// MARK: - Today Preview Card
struct TodayPreviewCard: View {
    let reading: DailyReading?

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            if let reading = reading {
                HStack(spacing: Theme.Spacing.md) {
                    ForEach(Array(zip(reading.cards.indices, reading.cards)), id: \.0) { index, card in
                        TarotCardMini(card: card, position: reading.positions[index])
                    }
                }

                Text(reading.cards[1].keywords.first ?? "")
                    .font(Theme.Fonts.caption)
                    .foregroundColor(ThemeColors.smokeGray)
            } else {
                Text("今日尚未探索")
                    .font(Theme.Fonts.caption)
                    .foregroundColor(ThemeColors.smokeGray)
            }
        }
        .padding(Theme.Spacing.md)
        .frame(maxWidth: .infinity)
        .background(ThemeColors.nebulaPurple)
        .cornerRadius(Theme.CornerRadius.large)
        .padding(.horizontal, Theme.Spacing.md)
    }
}

// MARK: - Tarot Card Mini
struct TarotCardMini: View {
    let card: TarotCard
    let position: DailyReading.CardPosition

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            ZStack {
                RoundedRectangle(cornerRadius: Theme.CornerRadius.small)
                    .fill(ThemeColors.deepBlack)
                    .frame(width: 50, height: 70)

                // 显示塔罗牌图像
                Image("tarot_\(card.id)")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 45, height: 65)
                    .cornerRadius(Theme.CornerRadius.small)
            }
            .overlay(
                RoundedRectangle(cornerRadius: Theme.CornerRadius.small)
                    .stroke(ThemeColors.goldBorder, lineWidth: 0.5)
            )

            Text(position.rawValue)
                .font(.system(size: 9))
                .foregroundColor(ThemeColors.smokeGray)
        }
    }
}

// MARK: - Action Preview Card
struct ActionPreviewCard: View {
    let actions: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("今日行动")
                .font(Theme.Fonts.caption)
                .foregroundColor(ThemeColors.smokeGray)

            if let action = actions.first {
                Text(action)
                    .font(Theme.Fonts.body)
                    .foregroundColor(ThemeColors.moonlightSilver)
            }
        }
        .padding(Theme.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(ThemeColors.nebulaPurple)
        .overlay(
            RoundedRectangle(cornerRadius: Theme.CornerRadius.large)
                .stroke(ThemeColors.goldBorder, lineWidth: 1)
        )
        .cornerRadius(Theme.CornerRadius.large)
        .padding(.horizontal, Theme.Spacing.md)
    }
}

// MARK: - Quick Access Row
struct QuickAccessRow: View {
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Theme.Spacing.sm) {
                QuickAccessButton(title: "历史", systemImage: "clock") {
                    // Navigate to history
                }

                QuickAccessButton(title: "星座百科", systemImage: "star") {
                    // Navigate to zodiac wiki
                }

                QuickAccessButton(title: "意象牌义", systemImage: "square.stack.fill") {
                    // Navigate to tarot wiki
                }
            }
            .padding(.horizontal, Theme.Spacing.md)
        }
    }
}

struct QuickAccessButton: View {
    let title: String
    let systemImage: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.xs) {
                Image(systemName: systemImage)
                    .font(.system(size: 12))
                Text(title)
                    .font(Theme.Fonts.caption)
            }
            .foregroundColor(ThemeColors.moonlightSilver)
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
            .background(ThemeColors.nebulaPurple)
            .cornerRadius(Theme.CornerRadius.capsule)
        }
    }
}

#Preview {
    TodayView()
        .environmentObject(AppState())
}