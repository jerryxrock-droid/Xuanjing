import SwiftUI

// MARK: - Timing View
struct TimingView: View {
    @EnvironmentObject var appState: AppState
    let onBack: () -> Void

    @State private var questionText = ""
    @State private var selectedCategory: TimingCategory = .love
    @State private var evaluation: TimingEvaluation?
    @State private var showResult = false
    @State private var showCardSelection = false
    @State private var selectedTimingCards: [TarotCard] = []
    @State private var showCategoryPicker = false

    var body: some View {
        ZStack {
            ThemeColors.deepBlack
                .ignoresSafeArea()

            if showCardSelection {
                TimingCardSelectionView(
                    selectedCards: $selectedTimingCards,
                    onComplete: { cards in
                        selectedTimingCards = cards
                        generateResult()
                    },
                    onBack: {
                        showCardSelection = false
                    }
                )
            } else if showResult, let evaluation = evaluation {
                resultView(evaluation: evaluation)
            } else {
                inputView
            }
        }
        .navigationTitle(showCardSelection ? "选择塔罗牌" : (showResult ? "时机评估" : "决策时机雷达"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(ThemeColors.deepBlack, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                if showResult {
                    Button(action: { showResult = false }) {
                        Image(systemName: "chevron.left")
                            .foregroundColor(ThemeColors.palaceGold)
                    }
                } else if showCardSelection {
                    Button(action: { showCardSelection = false }) {
                        Image(systemName: "chevron.left")
                            .foregroundColor(ThemeColors.palaceGold)
                    }
                }
            }
        }
    }

    // MARK: - Input View
    private var inputView: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                // Header
                VStack(spacing: Theme.Spacing.md) {
                    Image(systemName: "clock.badge.checkmark")
                        .font(.system(size: 48))
                        .foregroundColor(ThemeColors.palaceGold)

                    Text("评估你的最佳行动时机")
                        .font(Theme.Fonts.body)
                        .foregroundColor(ThemeColors.smokeGray)
                }
                .padding(.top, Theme.Spacing.xl)

                // Category selector
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text("决策领域")
                        .font(Theme.Fonts.caption)
                        .foregroundColor(ThemeColors.palaceGold)

                    Button(action: { showCategoryPicker = true }) {
                        HStack {
                            Image(systemName: selectedCategory.icon)
                                .foregroundColor(ThemeColors.palaceGold)

                            Text(selectedCategory.rawValue)
                                .font(Theme.Fonts.body)
                                .foregroundColor(ThemeColors.moonlightSilver)

                            Spacer()

                            Image(systemName: "chevron.down")
                                .foregroundColor(ThemeColors.smokeGray)
                        }
                        .padding(Theme.Spacing.md)
                        .background(ThemeColors.nebulaPurple)
                        .cornerRadius(Theme.CornerRadius.medium)
                    }
                }
                .padding(.horizontal, Theme.Spacing.md)

                // Question input
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text("决策事项")
                        .font(Theme.Fonts.caption)
                        .foregroundColor(ThemeColors.palaceGold)

                    TextField("例如：是否适合在近期表白...", text: $questionText, axis: .vertical)
                        .font(Theme.Fonts.body)
                        .foregroundColor(ThemeColors.moonlightSilver)
                        .padding(Theme.Spacing.md)
                        .background(ThemeColors.nebulaPurple)
                        .cornerRadius(Theme.CornerRadius.medium)
                        .lineLimit(3...5)
                }
                .padding(.horizontal, Theme.Spacing.md)

                // Quick suggestions
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text("快捷问题")
                        .font(Theme.Fonts.caption)
                        .foregroundColor(ThemeColors.smokeGray)

                    FlowLayout(spacing: Theme.Spacing.sm) {
                        ForEach(selectedCategory.keywords, id: \.self) { keyword in
                            Button(action: {
                                questionText = "是否适合\(keyword)"
                            }) {
                                Text(keyword)
                                    .font(Theme.Fonts.caption)
                                    .foregroundColor(ThemeColors.moonlightSilver)
                                    .padding(.horizontal, Theme.Spacing.md)
                                    .padding(.vertical, Theme.Spacing.xs)
                                    .background(ThemeColors.nebulaPurple.opacity(0.5))
                                    .cornerRadius(Theme.CornerRadius.capsule)
                            }
                        }
                    }
                }
                .padding(.horizontal, Theme.Spacing.md)

                Spacer(minLength: Theme.Spacing.xxl)

                // Evaluate button
                Button(action: evaluateTiming) {
                    Text("开始评估")
                        .font(Theme.Fonts.actionText)
                        .foregroundColor(ThemeColors.deepBlack)
                        .frame(maxWidth: .infinity)
                        .frame(height: Theme.Button.height)
                        .background(
                            questionText.isEmpty
                                ? AnyShapeStyle(ThemeColors.smokeGray)
                                : AnyShapeStyle(ThemeColors.goldGradient)
                        )
                        .cornerRadius(Theme.Button.cornerRadius)
                }
                .disabled(questionText.isEmpty)
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.bottom, Theme.Spacing.xxl)
            }
        }
        .sheet(isPresented: $showCategoryPicker) {
            CategoryPickerView(selectedCategory: $selectedCategory)
        }
    }

    // MARK: - Card Selection View
    private func generateResult() {
        let question = TimingQuestion(question: questionText, category: selectedCategory)
        let zodiac = appState.effectiveZodiac
        evaluation = TimingCalculator.shared.generateEvaluation(
            for: question,
            zodiac: zodiac,
            selectedCards: selectedTimingCards
        )
        showCardSelection = false
        showResult = true
    }

    // MARK: - Result View
    private func resultView(evaluation: TimingEvaluation) -> some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                // Radar Chart
                TimingRadarChart(scores: evaluation.scores)
                    .frame(height: 300)
                    .padding(.top, Theme.Spacing.md)

                // Score Level
                HStack(spacing: Theme.Spacing.md) {
                    Text(evaluation.scoreLevel)
                        .font(Theme.Fonts.title)
                        .foregroundColor(ThemeColors.palaceGold)

                    Text("(\(evaluation.overallScore)/100)")
                        .font(Theme.Fonts.body)
                        .foregroundColor(ThemeColors.smokeGray)
                }

                // Best Dates
                VStack(spacing: Theme.Spacing.sm) {
                    Text("最佳时机日期")
                        .font(Theme.Fonts.caption)
                        .foregroundColor(ThemeColors.palaceGold)

                    HStack(spacing: Theme.Spacing.md) {
                        ForEach(evaluation.bestDates, id: \.self) { date in
                            VStack(spacing: 4) {
                                Text(formatDate(date))
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(ThemeColors.moonlightSilver)

                                Text(weekdayName(date))
                                    .font(.system(size: 10))
                                    .foregroundColor(ThemeColors.smokeGray)
                            }
                            .padding(.horizontal, Theme.Spacing.md)
                            .padding(.vertical, Theme.Spacing.sm)
                            .background(ThemeColors.nebulaPurple)
                            .cornerRadius(Theme.CornerRadius.medium)
                        }
                    }
                }

                // Tarot Cards
                VStack(spacing: Theme.Spacing.sm) {
                    Text("塔罗校验")
                        .font(Theme.Fonts.caption)
                        .foregroundColor(ThemeColors.palaceGold)

                    HStack(spacing: Theme.Spacing.md) {
                        ForEach(evaluation.tarotCards, id: \.id) { card in
                            VStack(spacing: Theme.Spacing.xs) {
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(ThemeColors.nebulaPurple)
                                    .frame(width: 70, height: 100)
                                    .overlay(
                                        Text(card.symbol ?? "")
                                            .font(.system(size: 24))
                                            .foregroundColor(ThemeColors.palaceGold)
                                    )

                                Text(card.nameCN)
                                    .font(.system(size: 10))
                                    .foregroundColor(ThemeColors.smokeGray)
                            }
                        }
                    }
                }

                // Advice
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text("综合建议")
                        .font(Theme.Fonts.caption)
                        .foregroundColor(ThemeColors.palaceGold)

                    Text(evaluation.advice)
                        .font(Theme.Fonts.body)
                        .foregroundColor(ThemeColors.moonlightSilver)
                        .padding(Theme.Spacing.md)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(ThemeColors.nebulaPurple)
                        .cornerRadius(Theme.CornerRadius.medium)
                }
                .padding(.horizontal, Theme.Spacing.md)

                // Warnings
                if !evaluation.warnings.isEmpty {
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        Text("注意事项")
                            .font(Theme.Fonts.caption)
                            .foregroundColor(ThemeColors.alertRed)

                        ForEach(evaluation.warnings, id: \.self) { warning in
                            HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .foregroundColor(ThemeColors.alertRed)

                                Text(warning)
                                    .font(Theme.Fonts.caption)
                                    .foregroundColor(ThemeColors.moonlightSilver)
                            }
                            .padding(Theme.Spacing.sm)
                            .background(ThemeColors.alertRed.opacity(0.1))
                            .cornerRadius(Theme.CornerRadius.small)
                        }
                    }
                    .padding(.horizontal, Theme.Spacing.md)
                }

                Spacer(minLength: Theme.Spacing.lg)

                // 返回按钮
                Button(action: {
                    onBack()
                }) {
                    Text("返回选牌界面")
                        .font(Theme.Fonts.actionText)
                        .foregroundColor(ThemeColors.moonlightSilver)
                        .frame(maxWidth: .infinity)
                        .frame(height: Theme.Button.height)
                        .background(ThemeColors.nebulaPurple)
                        .cornerRadius(Theme.Button.cornerRadius)
                        .overlay(
                            RoundedRectangle(cornerRadius: Theme.Button.cornerRadius)
                                .stroke(ThemeColors.palaceGold.opacity(0.3), lineWidth: 1)
                        )
                }
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.bottom, Theme.Spacing.xl)
            }
        }
    }

    // MARK: - Actions
    private func evaluateTiming() {
        showCardSelection = true
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "M月d日"
        return formatter.string(from: date)
    }

    private func weekdayName(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "E"
        return formatter.string(from: date)
    }
}

// MARK: - Timing Card Selection View
struct TimingCardSelectionView: View {
    @Binding var selectedCards: [TarotCard]
    let onComplete: ([TarotCard]) -> Void
    let onBack: () -> Void

    @State private var shuffledCards: [TarotCard] = []
    @State private var showCards = false

    private let selectionCount = 3
    private let columns = [
        GridItem(.adaptive(minimum: 80, maximum: 100), spacing: Theme.Spacing.sm)
    ]

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            // Header
            VStack(spacing: Theme.Spacing.xs) {
                Text("请选择3张塔罗牌作为校验")
                    .font(Theme.Fonts.body)
                    .foregroundColor(ThemeColors.moonlightSilver)

                Text("从22张大阿尔卡纳中选择\(selectionCount)张")
                    .font(Theme.Fonts.caption)
                    .foregroundColor(ThemeColors.smokeGray)
            }
            .opacity(showCards ? 1 : 0)

            // Selected cards display
            HStack(spacing: Theme.Spacing.md) {
                ForEach(0..<selectionCount, id: \.self) { index in
                    if index < selectedCards.count {
                        VStack(spacing: 4) {
                            // 显示选中牌的正面
                            Image("tarot_\(selectedCards[index].id)")
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: 50, height: 80)
                                .cornerRadius(4)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 4)
                                        .stroke(ThemeColors.palaceGold, lineWidth: 2)
                                )

                            Text(selectedCards[index].nameCN)
                                .font(.system(size: 10))
                                .foregroundColor(ThemeColors.palaceGold)
                        }
                    } else {
                        VStack(spacing: 4) {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(ThemeColors.nebulaPurple)
                                .frame(width: 50, height: 80)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 4)
                                        .stroke(ThemeColors.smokeGray.opacity(0.3), lineWidth: 1)
                                )

                            Text("待选")
                                .font(.system(size: 10))
                                .foregroundColor(ThemeColors.smokeGray)
                        }
                    }
                }
            }
            .opacity(showCards ? 1 : 0)

            // Card grid - showing backs
            ScrollView {
                LazyVGrid(columns: columns, spacing: Theme.Spacing.sm) {
                    ForEach(shuffledCards) { card in
                        TimingCardBack(
                            card: card,
                            isSelected: selectedCards.contains(where: { $0.id == card.id }),
                            isDisabled: selectedCards.count >= selectionCount && !selectedCards.contains(where: { $0.id == card.id })
                        ) {
                            toggleCard(card)
                        }
                        .opacity(showCards ? 1 : 0)
                    }
                }
                .padding(.horizontal, Theme.Spacing.md)
            }

            Spacer()

            // Confirm button
            Button(action: {
                if selectedCards.count == selectionCount {
                    onComplete(selectedCards)
                }
            }) {
                ZStack {
                    if selectedCards.count == selectionCount {
                        ThemeColors.goldGradient
                    } else {
                        ThemeColors.nebulaPurple
                    }

                    Text("确认选择")
                        .font(Theme.Fonts.actionText)
                        .foregroundColor(selectedCards.count == selectionCount ? ThemeColors.deepBlack : ThemeColors.smokeGray)
                }
                .frame(maxWidth: .infinity)
                .frame(height: Theme.Button.height)
                .cornerRadius(Theme.Button.cornerRadius)
            }
            .disabled(selectedCards.count != selectionCount)
            .opacity(showCards ? 1 : 0)
        }
        .padding(.top, Theme.Spacing.md)
        .onAppear {
            shuffledCards = TarotCard.majorArcanaCards.shuffled()
            withAnimation(.easeOut(duration: 0.6)) {
                showCards = true
            }
        }
    }

    private func toggleCard(_ card: TarotCard) {
        if selectedCards.count < selectionCount && !selectedCards.contains(where: { $0.id == card.id }) {
            selectedCards.append(card)
        }
    }
}

// MARK: - Timing Card Back
struct TimingCardBack: View {
    let card: TarotCard
    let isSelected: Bool
    let isDisabled: Bool
    let action: () -> Void

    @State private var isRevealed = false

    var body: some View {
        Button(action: {
            if !isRevealed && !isDisabled {
                withAnimation(.easeInOut(duration: 0.5)) {
                    isRevealed = true
                }
                // 动画完成后调用 action 选中
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    action()
                }
            }
        }) {
            ZStack {
                if isRevealed || isSelected {
                    // 正面 - 显示塔罗牌图像
                    VStack(spacing: Theme.Spacing.sm) {
                        Image("tarot_\(card.id)")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: Theme.Card.width, height: Theme.Card.height)
                            .cornerRadius(Theme.CornerRadius.small)

                        Text(card.nameCN)
                            .font(.system(size: 10))
                            .foregroundColor(ThemeColors.moonlightSilver)
                    }
                    .frame(width: Theme.Card.width + 10, height: Theme.Card.height + 20)
                } else {
                    // 背面
                    RoundedRectangle(cornerRadius: Theme.CornerRadius.small)
                        .fill(ThemeColors.nebulaPurple)
                        .frame(width: Theme.Card.width, height: Theme.Card.height)

                    Image("tarot_card_back")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: Theme.Card.width - 4, height: Theme.Card.height - 4)
                        .cornerRadius(Theme.CornerRadius.small)
                }
            }
            .overlay(
                RoundedRectangle(cornerRadius: Theme.CornerRadius.small)
                    .stroke(isSelected ? ThemeColors.palaceGold : ThemeColors.goldBorder, lineWidth: isSelected ? 2 : 0.5)
            )
            .shadow(color: isSelected ? ThemeColors.goldGlow : Color.clear, radius: 10)
            .offset(y: isSelected ? -12 : 0)
            .animation(.spring(response: 0.4, dampingFraction: 0.6), value: isSelected)
            .opacity(isDisabled ? 0.3 : 1)
        }
        .disabled(isRevealed || isDisabled)
    }
}

// MARK: - Category Picker
struct CategoryPickerView: View {
    @Binding var selectedCategory: TimingCategory
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                ThemeColors.deepBlack
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: Theme.Spacing.md) {
                        ForEach(TimingCategory.allCases) { category in
                            Button(action: {
                                selectedCategory = category
                                dismiss()
                            }) {
                                HStack {
                                    Image(systemName: category.icon)
                                        .font(.system(size: 24))
                                        .foregroundColor(ThemeColors.palaceGold)
                                        .frame(width: 40)

                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(category.rawValue)
                                            .font(Theme.Fonts.body)
                                            .foregroundColor(ThemeColors.moonlightSilver)

                                        Text(category.keywords.joined(separator: "、"))
                                            .font(Theme.Fonts.caption)
                                            .foregroundColor(ThemeColors.smokeGray)
                                    }

                                    Spacer()

                                    if selectedCategory == category {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundColor(ThemeColors.palaceGold)
                                    }
                                }
                                .padding(Theme.Spacing.md)
                                .background(
                                    selectedCategory == category
                                        ? ThemeColors.nebulaPurple
                                        : ThemeColors.nebulaPurple.opacity(0.5)
                                )
                                .cornerRadius(Theme.CornerRadius.medium)
                            }
                        }
                    }
                    .padding(Theme.Spacing.md)
                }
            }
            .navigationTitle("选择决策领域")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(ThemeColors.deepBlack, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") { dismiss() }
                        .foregroundColor(ThemeColors.smokeGray)
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        TimingView(onBack: {})
            .environmentObject(AppState())
    }
}