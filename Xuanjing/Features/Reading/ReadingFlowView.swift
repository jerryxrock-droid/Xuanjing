import SwiftUI

struct ReadingFlowView: View {
    @EnvironmentObject var appState: AppState
    @State private var currentStep = 0
    @State private var selectedCards: [TarotCard] = []
    @State private var reading: DailyReading?

    var body: some View {
        NavigationStack {
            ZStack {
                ThemeColors.deepBlack
                    .ignoresSafeArea()

                switch currentStep {
                case 0:
                    ReadingEntryCardView(onSelectTarot: { currentStep = 1 }, onSelectTiming: { currentStep = 10 })
                case 1:
                    IntentionView(onComplete: { currentStep = 2 })
                case 2:
                    CardDrawView(selectedCards: $selectedCards, onComplete: { currentStep = 3 })
                case 3:
                    CardRevealView(
                        cards: selectedCards,
                        onComplete: { reading = $0; currentStep = 4 },
                        overrideZodiac: appState.effectiveZodiac,
                        overrideMBTI: appState.effectiveMBTI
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
                case 10:
                    TimingView(onBack: { currentStep = 0 })
                default:
                    EmptyView()
                }
            }
            .navigationTitle("")
            .navigationBarHidden(true)
        }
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