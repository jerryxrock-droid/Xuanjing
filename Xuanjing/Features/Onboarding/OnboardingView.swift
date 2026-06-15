import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var appState: AppState
    @State private var currentStep = 0
    @State private var selectedDate = Date()
    @State private var selectedMBTI: String?

    var body: some View {
        ZStack {
            ThemeColors.deepBlack
                .ignoresSafeArea()

            switch currentStep {
            case 0:
                WelcomeView(onContinue: { currentStep = 1 })
            case 1:
                BirthdayView(selectedDate: $selectedDate, onContinue: { currentStep = 2 })
            case 2:
                MBTIView(selectedMBTI: $selectedMBTI, onContinue: { currentStep = 3 })
            case 3:
                ConfirmView(
                    zodiac: Zodiac.from(date: selectedDate),
                    mbti: selectedMBTI.flatMap { MBTIType.from(id: $0) },
                    onStart: {
                        appState.completeOnboarding(birthday: selectedDate, mbtiType: selectedMBTI)
                    }
                )
            default:
                EmptyView()
            }
        }
        .animation(.easeInOut(duration: 0.4), value: currentStep)
    }
}

// MARK: - Welcome View
struct WelcomeView: View {
    let onContinue: () -> Void
    @State private var showTitle = false

    var body: some View {
        ZStack {
            // 星空背景
            StarFieldView()
                .ignoresSafeArea()

            VStack(spacing: Theme.Spacing.xl) {
                Spacer()

                VStack(spacing: Theme.Spacing.md) {
                    Text("玄镜")
                        .font(.system(size: 56, weight: .bold, design: .serif))
                        .foregroundColor(ThemeColors.palaceGold)
                        .opacity(showTitle ? 1 : 0)
                        .scaleEffect(showTitle ? 1 : 0.8)

                    Text("Mystic Mirror")
                        .font(.system(size: 18, weight: .light))
                        .foregroundColor(ThemeColors.moonlightSilver.opacity(0.6))
                        .tracking(8)
                        .opacity(showTitle ? 1 : 0)

                    Text("探索属于你的内在密码")
                        .font(.system(size: 15))
                        .foregroundColor(ThemeColors.smokeGray)
                        .opacity(showTitle ? 1 : 0)
                }

                Spacer()

                Button(action: onContinue) {
                    Text("点击开始")
                        .font(Theme.Fonts.actionText)
                        .foregroundColor(ThemeColors.deepBlack)
                        .frame(maxWidth: .infinity)
                        .frame(height: Theme.Button.height)
                        .background(ThemeColors.goldGradient)
                        .cornerRadius(Theme.Button.cornerRadius)
                }
                .padding(.horizontal, Theme.Spacing.xl)
                .padding(.bottom, Theme.Spacing.xxl)
                .opacity(showTitle ? 1 : 0)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 1.0)) {
                showTitle = true
            }
        }
    }
}

// MARK: - Star Field View
struct StarFieldView: View {
    @State private var stars: [Star] = []

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                ThemeColors.deepBlack

                ForEach(stars) { star in
                    Circle()
                        .fill(ThemeColors.palaceGold.opacity(star.opacity))
                        .frame(width: star.size, height: star.size)
                        .position(star.position)
                }
            }
            .onAppear {
                generateStars(in: geometry.size)
            }
        }
    }

    private func generateStars(in size: CGSize) {
        stars = (0..<60).map { _ in
            Star(
                position: CGPoint(x: CGFloat.random(in: 0...size.width), y: CGFloat.random(in: 0...size.height)),
                size: CGFloat.random(in: 1...3),
                opacity: Double.random(in: 0.2...0.8)
            )
        }
    }
}

struct Star: Identifiable {
    let id = UUID()
    let position: CGPoint
    let size: CGFloat
    let opacity: Double
}

#Preview {
    OnboardingView()
        .environmentObject(AppState())
}