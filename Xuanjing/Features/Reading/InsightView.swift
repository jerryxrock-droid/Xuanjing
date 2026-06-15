import SwiftUI

struct InsightView: View {
    let reading: DailyReading
    let onSave: () -> Void

    @State private var selectedCategory: InsightCategory = .love
    @State private var showContent = false
    @State private var isSaved = false

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                // 顶部牌面展示
                CardsHeaderView(cards: reading.cards, positions: reading.positions)
                    .opacity(showContent ? 1 : 0)

                // Tab切换
                CategoryTabView(selectedCategory: $selectedCategory)
                    .opacity(showContent ? 1 : 0)

                // 洞察内容
                InsightContentView(
                    reading: reading,
                    category: selectedCategory
                )
                .opacity(showContent ? 1 : 0)

                // 行动建议卡片
                ActionCardView(actions: reading.actions, category: selectedCategory)
                    .opacity(showContent ? 1 : 0)

                // 保存按钮
                Button(action: {
                    isSaved = true
                    onSave()
                }) {
                    Text(isSaved ? "已记录 ✓" : "保存到历史")
                        .font(Theme.Fonts.actionText)
                        .foregroundColor(isSaved ? ThemeColors.deepBlack : ThemeColors.palaceGold)
                        .frame(maxWidth: .infinity)
                        .frame(height: Theme.Button.height)
                        .background(isSaved ? ThemeColors.energyGreen : Color.clear)
                        .overlay(
                            RoundedRectangle(cornerRadius: Theme.Button.cornerRadius)
                                .stroke(ThemeColors.palaceGold, lineWidth: isSaved ? 0 : 1)
                        )
                        .cornerRadius(Theme.Button.cornerRadius)
                }
                .padding(.horizontal, Theme.Spacing.md)
                .disabled(isSaved)
                .opacity(showContent ? 1 : 0)

                Spacer(minLength: Theme.Spacing.xxl)
            }
            .padding(.top, Theme.Spacing.md)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) {
                showContent = true
            }
        }
    }
}

// MARK: - Cards Header View
struct CardsHeaderView: View {
    let cards: [TarotCard]
    let positions: [DailyReading.CardPosition]

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            ForEach(Array(zip(cards.indices, cards)), id: \.0) { index, card in
                VStack(spacing: Theme.Spacing.xs) {
                    Text(card.symbol ?? "")
                        .font(.system(size: 40))

                    Text(card.nameCN)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(ThemeColors.moonlightSilver)

                    Text(positions[index].rawValue)
                        .font(.system(size: 10))
                        .foregroundColor(ThemeColors.palaceGold)
                }
                .frame(maxWidth: .infinity)
                .padding(Theme.Spacing.md)
                .background(ThemeColors.nebulaPurple)
                .cornerRadius(Theme.CornerRadius.medium)
            }
        }
        .padding(.horizontal, Theme.Spacing.md)
    }
}

// MARK: - Category Tab View
struct CategoryTabView: View {
    @Binding var selectedCategory: InsightCategory

    var body: some View {
        HStack(spacing: 0) {
            ForEach(InsightCategory.allCases) { category in
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedCategory = category
                    }
                }) {
                    Text(category.rawValue)
                        .font(Theme.Fonts.caption)
                        .foregroundColor(selectedCategory == category ? ThemeColors.deepBlack : ThemeColors.smokeGray)
                        .frame(maxWidth: .infinity)
                        .frame(height: 36)
                        .background(selectedCategory == category ? ThemeColors.palaceGold : Color.clear)
                        .cornerRadius(Theme.CornerRadius.capsule)
                }
            }
        }
        .padding(Theme.Spacing.xs)
        .background(ThemeColors.nebulaPurple)
        .cornerRadius(Theme.CornerRadius.capsule)
        .padding(.horizontal, Theme.Spacing.md)
    }
}

// MARK: - Insight Content View
struct InsightContentView: View {
    let reading: DailyReading
    let category: InsightCategory

    private var cardIndex: Int {
        switch category {
        case .love: return 0
        case .career: return 1
        case .growth: return 2
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            // 星座洞察
            if let profile = UserDefaultsManager.shared.userProfile {
                InsightSection(title: "星座提示", content: profile.zodiac.traits.joined(separator: "、"))
            }

            // MBTI视角
            if let mbti = UserDefaultsManager.shared.userProfile?.mbti {
                InsightSection(title: "MBTI视角", content: mbti.cognitiveTendency)
            }

            // 牌面指引
            if cardIndex < reading.cards.count {
                InsightSection(
                    title: "牌面指引",
                    content: reading.cards[cardIndex].uprightMeaning
                )
            }
        }
        .padding(Theme.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(ThemeColors.nebulaPurple)
        .cornerRadius(Theme.CornerRadius.large)
        .padding(.horizontal, Theme.Spacing.md)
    }

    private var profile: UserProfile? {
        UserDefaultsManager.shared.userProfile
    }
}

// MARK: - Insight Section
struct InsightSection: View {
    let title: String
    let content: String

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text(title)
                .font(Theme.Fonts.caption)
                .foregroundColor(ThemeColors.palaceGold)

            Text(content)
                .font(Theme.Fonts.body)
                .foregroundColor(ThemeColors.moonlightSilver)
        }
    }
}

// MARK: - Action Card View
struct ActionCardView: View {
    let actions: [String]
    let category: InsightCategory

    private var currentAction: String? {
        let index: Int
        switch category {
        case .love: index = 0
        case .career: index = 1
        case .growth: index = 2
        }
        return index < actions.count ? actions[index] : nil
    }

    var body: some View {
        if let action = currentAction {
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                Text("今日行动")
                    .font(Theme.Fonts.caption)
                    .foregroundColor(ThemeColors.smokeGray)

                Text(action)
                    .font(Theme.Fonts.body)
                    .foregroundColor(ThemeColors.moonlightSilver)
            }
            .padding(Theme.Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(ThemeColors.nebulaPurple)
            .overlay(
                RoundedRectangle(cornerRadius: Theme.CornerRadius.large)
                    .stroke(ThemeColors.palaceGold, lineWidth: 1)
            )
            .cornerRadius(Theme.CornerRadius.large)
            .padding(.horizontal, Theme.Spacing.md)
        }
    }
}

#Preview {
    let reading = DailyReading(
        id: UUID(),
        date: Date(),
        cards: Array(TarotCard.allCards.prefix(3)),
        positions: [.past, .present, .future],
        energy: EnergyValue(total: 78, love: 72, career: 85, growth: 76),
        actions: ["行动1", "行动2", "行动3"],
        insights: ["洞察1", "洞察2", "洞察3"]
    )
    return InsightView(reading: reading, onSave: {})
        .background(ThemeColors.deepBlack)
}