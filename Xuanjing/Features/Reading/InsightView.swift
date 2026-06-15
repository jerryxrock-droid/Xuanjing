import SwiftUI

struct InsightView: View {
    let reading: DailyReading
    let onSave: () -> Void
    let onReSelect: () -> Void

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

                // 重新选牌按钮
                Button(action: onReSelect) {
                    Text("重新选择意象牌")
                        .font(Theme.Fonts.caption)
                        .foregroundColor(ThemeColors.smokeGray)
                        .frame(maxWidth: .infinity)
                        .frame(height: Theme.Button.height)
                        .background(Color.clear)
                        .overlay(
                            RoundedRectangle(cornerRadius: Theme.Button.cornerRadius)
                                .stroke(ThemeColors.smokeGray, lineWidth: 1)
                        )
                        .cornerRadius(Theme.Button.cornerRadius)
                }
                .padding(.horizontal, Theme.Spacing.md)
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
            // 个性化叙事（核心内容，300-700字）
            if cardIndex < reading.personalizedNarratives.count && !reading.personalizedNarratives[cardIndex].isEmpty {
                PersonalizedNarrativeSection(
                    title: "你的今日故事",
                    content: reading.personalizedNarratives[cardIndex]
                )
            }

            // 牌面指引
            if cardIndex < reading.cards.count {
                let card = reading.cards[cardIndex]
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    InsightSection(title: "牌面解读", content: card.uprightMeaning)

                    // 关键词标签
                    if !card.keywords.isEmpty {
                        FlowLayout(spacing: Theme.Spacing.xs) {
                            ForEach(card.keywords, id: \.self) { keyword in
                                Text(keyword)
                                    .font(.system(size: 11))
                                    .foregroundColor(ThemeColors.palaceGold)
                                    .padding(.horizontal, Theme.Spacing.sm)
                                    .padding(.vertical, Theme.Spacing.xs)
                                    .background(ThemeColors.nebulaPurple.opacity(0.5))
                                    .cornerRadius(Theme.CornerRadius.capsule)
                            }
                        }
                    }
                }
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

// MARK: - Personalized Narrative Section
struct PersonalizedNarrativeSection: View {
    let title: String
    let content: String

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text(title)
                .font(Theme.Fonts.caption)
                .foregroundColor(ThemeColors.palaceGold)

            Text(content)
                .font(Theme.Fonts.body)
                .foregroundColor(ThemeColors.moonlightSilver)
                .lineSpacing(4)
        }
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
        insights: ["洞察1", "洞察2", "洞察3"],
        combinationInsight: "这三张牌形成一条关于创造、智慧与行动的成长路径。",
        positionInsights: [
            "「愚者」落在回顾位：代表过去的经历或已经形成的影响——需要回顾和整合的经验。",
            "「魔术师」落在当下位：代表当前的状态或正在发生的事——需要觉察和全然接纳的当下。",
            "「女祭司」落在展望位：代表未来的方向或即将到来的可能——需要意图和期待的方向。"
        ],
        personalizedNarratives: [
            "今天，0「愚者」出现在你面前。作为白羊座的你，勇敢是深植内心的本能。而作为INTJ类型，你倾向于战略眼光审视全局。你的火元素与愚者的风元素形成独特组合，火的推动与风的自由交汇，带来创意的迸发。在情感领域，「愚者」正在诉说关于爱与连接的主题。这不仅是巧合——是你的火元素特质与塔罗智慧共同编织的信号。今天，带着这份关于爱的智慧去行动。",
            "今天，I「魔术师」出现在你面前。作为白羊座的你，勇敢是深植内心的本能。而作为INTJ类型，你倾向于战略眼光审视全局。你的火元素与魔术师的风元素完美共鸣，这份和谐让你今天做事格外顺手。在事业方向，「魔术师」指向目标与成就的道路。今天，让这个事业方向的指引照亮你的选择。",
            "今天，II「女祭司」出现在你面前。作为白羊座的你，勇敢是深植内心的本能。而作为INTJ类型，你倾向于战略眼光审视全局。你的火元素与女祭司的水元素形成独特组合，火的推动与水的深邃交汇，可能带来情感的深刻体验。在成长旅程，「女祭司」邀请你探索内在的智慧。今天，拥抱这份成长能量，让改变自然发生。"
        ]
    )
    return InsightView(reading: reading, onSave: {}, onReSelect: {})
        .background(ThemeColors.deepBlack)
}