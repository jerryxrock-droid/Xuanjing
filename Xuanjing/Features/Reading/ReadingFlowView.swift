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
                    IntentionView(onComplete: { currentStep = 1 })
                case 1:
                    CardDrawView(selectedCards: $selectedCards, onComplete: { currentStep = 2 })
                case 2:
                    CardRevealView(
                        cards: selectedCards,
                        onComplete: { reading = $0; currentStep = 3 },
                        overrideZodiac: appState.effectiveZodiac,
                        overrideMBTI: appState.effectiveMBTI
                    )
                case 3:
                    if let reading = reading {
                        InsightView(reading: reading, onSave: {
                            appState.cacheTodayReading(reading)
                        }, onReSelect: {
                            selectedCards = []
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

            // 冥想光球动画 - 圆形边框内填充冥想图片
            ZStack {
                // 外圈金色边框
                Circle()
                    .stroke(ThemeColors.palaceGold.opacity(0.5), lineWidth: 3)
                    .frame(width: 160, height: 160)

                // 内部冥想图片
                Image(selectedOrb)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 150, height: 150)
                    .scaleEffect(breathingScale)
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