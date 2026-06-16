import SwiftUI

struct ReadingFlowView: View {
    @EnvironmentObject var appState: AppState
    @State private var currentStep = 0
    @State private var selectedCards: [TarotCard] = []
    @State private var reading: DailyReading?

    // Timing flow state
    @State private var timingQuestion = ""
    @State private var timingCategory: TimingCategory = .love
    @State private var evaluation: TimingEvaluation?

    var body: some View {
        NavigationStack {
            ZStack {
                ThemeColors.deepBlack
                    .ignoresSafeArea()

                switch currentStep {
                // === 选牌解读流程 ===
                case 0:
                    ReadingEntryCardView(onSelectTarot: { currentStep = 1 }, onSelectTiming: { currentStep = 10 })
                case 1:
                    IntentionView(onComplete: { currentStep = 2 })
                case 2:
                    CardDrawView(mode: .reading, selectedCards: $selectedCards, onComplete: { currentStep = 3 })
                case 3:
                    CardRevealView(
                        cards: selectedCards,
                        mode: .reading,
                        onComplete: { result in
                            if let reading = result as? DailyReading {
                                self.reading = reading
                                currentStep = 4
                            }
                        }
                    )
                case 4:
                    if let reading = reading {
                        InsightView(reading: reading, onSave: {
                            appState.cacheTodayReading(reading)
                        }, onReSelect: {
                            selectedCards = []
                            currentStep = 0
                        })
                    }

                // === 决策时机流程 ===
                case 10:
                    TimingInputView(
                        question: $timingQuestion,
                        category: $timingCategory,
                        onNext: { currentStep = 11 }
                    )
                case 11:
                    IntentionView(onComplete: { currentStep = 12 })
                case 12:
                    CardDrawView(mode: .timing, selectedCards: $selectedCards, onComplete: { currentStep = 13 })
                case 13:
                    CardRevealView(
                        cards: selectedCards,
                        mode: .timing(TimingQuestion(question: timingQuestion, category: timingCategory)),
                        onComplete: { result in
                            if let eval = result as? TimingEvaluation {
                                self.evaluation = eval
                                currentStep = 14
                            }
                        }
                    )
                case 14:
                    if let evaluation = evaluation {
                        TimingResultView(evaluation: evaluation, onReSelect: {
                            selectedCards = []
                            timingQuestion = ""
                            currentStep = 0
                        })
                    }

                default:
                    EmptyView()
                }
            }
            .navigationTitle("")
            .navigationBarHidden(true)
        }
    }
}

// MARK: - Timing Input View
struct TimingInputView: View {
    @Binding var question: String
    @Binding var category: TimingCategory
    let onNext: () -> Void

    @State private var showCategoryPicker = false

    var body: some View {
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
                            Image(systemName: category.icon)
                                .foregroundColor(ThemeColors.palaceGold)

                            Text(category.rawValue)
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

                    TextField("例如：是否适合在近期表白...", text: $question, axis: .vertical)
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
                        ForEach(category.keywords, id: \.self) { keyword in
                            Button(action: {
                                question = "是否适合\(keyword)"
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

                // Continue button
                Button(action: onNext) {
                    Text("继续")
                        .font(Theme.Fonts.actionText)
                        .foregroundColor(ThemeColors.deepBlack)
                        .frame(maxWidth: .infinity)
                        .frame(height: Theme.Button.height)
                        .background(
                            question.isEmpty
                                ? AnyShapeStyle(ThemeColors.smokeGray)
                                : AnyShapeStyle(ThemeColors.goldGradient)
                        )
                        .cornerRadius(Theme.Button.cornerRadius)
                }
                .disabled(question.isEmpty)
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.bottom, Theme.Spacing.xxl)
            }
        }
        .sheet(isPresented: $showCategoryPicker) {
            TimingCategoryPicker(selectedCategory: $category)
        }
    }
}

// MARK: - Timing Category Picker
struct TimingCategoryPicker: View {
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

// MARK: - Timing Result View
struct TimingResultView: View {
    let evaluation: TimingEvaluation
    let onReSelect: () -> Void

    var body: some View {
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
                Button(action: onReSelect) {
                    Text("重新选择")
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

// MARK: - Reading Entry Card View
struct ReadingEntryCardView: View {
    let onSelectTarot: () -> Void
    let onSelectTiming: () -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.xl) {
            Spacer()

            // 选牌解读卡片
            Button(action: onSelectTarot) {
                HStack(spacing: Theme.Spacing.lg) {
                    ZStack {
                        Circle()
                            .fill(ThemeColors.nebulaPurple)
                            .frame(width: 60, height: 60)

                        Image(systemName: "tarot.fill")
                            .font(.system(size: 24))
                            .foregroundColor(ThemeColors.palaceGold)
                    }

                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        Text("选牌解读")
                            .font(Theme.Fonts.title)
                            .foregroundColor(ThemeColors.moonlightSilver)

                        Text("抽取3张牌，探索命运")
                            .font(Theme.Fonts.caption)
                            .foregroundColor(ThemeColors.smokeGray)
                    }

                    Spacer()

                    Image(systemName: "chevron.right")
                        .foregroundColor(ThemeColors.smokeGray)
                }
                .padding(Theme.Spacing.lg)
                .background(ThemeColors.nebulaPurple.opacity(0.3))
                .cornerRadius(Theme.CornerRadius.large)
                .overlay(
                    RoundedRectangle(cornerRadius: Theme.CornerRadius.large)
                        .stroke(ThemeColors.palaceGold.opacity(0.2), lineWidth: 1)
                )
            }

            // 决策时机卡片
            Button(action: onSelectTiming) {
                HStack(spacing: Theme.Spacing.lg) {
                    ZStack {
                        Circle()
                            .fill(ThemeColors.nebulaPurple)
                            .frame(width: 60, height: 60)

                        Image(systemName: "clock.badge.checkmark.fill")
                            .font(.system(size: 24))
                            .foregroundColor(ThemeColors.palaceGold)
                    }

                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        Text("决策时机")
                            .font(Theme.Fonts.title)
                            .foregroundColor(ThemeColors.moonlightSilver)

                        Text("评估当前行动的最佳时机")
                            .font(Theme.Fonts.caption)
                            .foregroundColor(ThemeColors.smokeGray)
                    }

                    Spacer()

                    Image(systemName: "chevron.right")
                        .foregroundColor(ThemeColors.smokeGray)
                }
                .padding(Theme.Spacing.lg)
                .background(ThemeColors.nebulaPurple.opacity(0.3))
                .cornerRadius(Theme.CornerRadius.large)
                .overlay(
                    RoundedRectangle(cornerRadius: Theme.CornerRadius.large)
                        .stroke(ThemeColors.palaceGold.opacity(0.2), lineWidth: 1)
                )
            }

            Spacer()
        }
        .padding(.horizontal, Theme.Spacing.lg)
    }
}

// MARK: - Intention View
struct IntentionView: View {
    let onComplete: () -> Void
    @State private var canContinue = false
    @State private var breathingScale: CGFloat = 1.0
    @State private var selectedOrb: String = "MeditationOrb1"

    private let orbImages = ["MeditationOrb1", "MeditationOrb2"]

    var body: some View {
        VStack(spacing: Theme.Spacing.xxl) {
            Spacer()

            // 冥想光球动画 - 边框和图片一起呼吸
            ZStack {
                // 外层：固定尺寸的圆形裁切区域
                ZStack {
                    // 内层：边框+图片整体呼吸
                    ZStack {
                        // 内部冥想图片（先绘制，在底层）
                        Image(selectedOrb)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 160, height: 160)
                            .clipShape(Circle())

                        // 金色边框（后绘制，在顶层）
                        Circle()
                            .stroke(ThemeColors.palaceGold.opacity(0.6), lineWidth: 4)
                            .frame(width: 160, height: 160)
                    }
                    .scaleEffect(breathingScale, anchor: .center)
                }
                .frame(width: 160, height: 160)
                .clipShape(Circle())
            }

            Text("此刻，静下心来")
                .font(Theme.Fonts.title)
                .foregroundColor(ThemeColors.moonlightSilver)

            Text("感受内心的回响……")
                .font(Theme.Fonts.body)
                .foregroundColor(ThemeColors.smokeGray)

            Spacer()

            Button(action: onComplete) {
                ZStack {
                    if canContinue {
                        ThemeColors.goldGradient
                    } else {
                        ThemeColors.nebulaPurple
                    }

                    Text("我准备好了")
                        .font(Theme.Fonts.actionText)
                        .foregroundColor(canContinue ? ThemeColors.deepBlack : ThemeColors.smokeGray)
                }
                .frame(maxWidth: .infinity)
                .frame(height: Theme.Button.height)
                .cornerRadius(Theme.Button.cornerRadius)
            }
            .padding(.horizontal, Theme.Spacing.xl)
            .disabled(!canContinue)
            .padding(.bottom, Theme.Spacing.xxl)
        }
        .onAppear {
            // 随机选择一张冥想图片
            selectedOrb = orbImages.randomElement() ?? "MeditationOrb1"
            startBreathingAnimation()
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                canContinue = true
            }
        }
    }

    private func startBreathingAnimation() {
        withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
            breathingScale = 1.2
        }
    }
}

#Preview {
    ReadingFlowView()
        .environmentObject(AppState())
}
