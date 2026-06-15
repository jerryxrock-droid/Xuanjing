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
                    CardRevealView(cards: selectedCards, onComplete: { reading = $0; currentStep = 3 })
                case 3:
                    if let reading = reading {
                        InsightView(reading: reading) {
                            appState.cacheTodayReading(reading)
                        }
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

    var body: some View {
        VStack(spacing: Theme.Spacing.xxl) {
            Spacer()

            // 呼吸动画圈
            ZStack {
                Circle()
                    .fill(ThemeColors.nebulaPurple)
                    .frame(width: 150, height: 150)
                    .scaleEffect(breathingScale)

                Circle()
                    .stroke(ThemeColors.palaceGold.opacity(0.3), lineWidth: 2)
                    .frame(width: 160, height: 160)
                    .scaleEffect(breathingScale)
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