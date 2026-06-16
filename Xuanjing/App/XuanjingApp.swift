import SwiftUI

@main
struct XuanjingApp: App {
    @StateObject private var appState = AppState()
    @State private var showLaunchAnimation = true

    var body: some Scene {
        WindowGroup {
            ZStack {
                ContentView()
                    .environmentObject(appState)
                    .preferredColorScheme(.dark)
                    .opacity(showLaunchAnimation ? 0 : 1)

                if showLaunchAnimation {
                    LaunchAnimationView()
                        .transition(.opacity)
                }
            }
            .animation(.easeOut(duration: 0.3), value: showLaunchAnimation)
            .onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.3) {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        showLaunchAnimation = false
                    }
                }
            }
        }
    }
}

// MARK: - Launch Animation View
struct LaunchAnimationView: View {
    @State private var cardRotation: Double = 180
    @State private var showCardFront = false
    @State private var cardScale: CGFloat = 1.0
    @State private var cardOffset: CGFloat = 0
    @State private var contentOpacity: Double = 0

    var body: some View {
        ZStack {
            ThemeColors.deepBlack
                .ignoresSafeArea()

            ZStack {
                // Card Back
                cardBackView
                    .opacity(showCardFront ? 0 : 1)

                // Card Front
                cardFrontView
                    .opacity(showCardFront ? 1 : 0)
            }
            .rotation3DEffect(
                .degrees(cardRotation),
                axis: (x: 0, y: 1, z: 0)
            )
            .scaleEffect(cardScale)
            .offset(y: cardOffset)
        }
        .onAppear {
            startAnimation()
        }
    }

    private var cardBackView: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(ThemeColors.nebulaPurple)
                .frame(width: 280, height: 400)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(ThemeColors.palaceGold, lineWidth: 3)
                )

            ZStack {
                Circle()
                    .stroke(ThemeColors.palaceGold.opacity(0.3), lineWidth: 2)
                    .frame(width: 120, height: 120)

                Circle()
                    .stroke(ThemeColors.palaceGold.opacity(0.2), lineWidth: 1)
                    .frame(width: 60, height: 60)
            }
        }
    }

    private var cardFrontView: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(ThemeColors.nebulaPurple)
                .frame(width: 280, height: 400)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(ThemeColors.palaceGold, lineWidth: 3)
                )

            RoundedRectangle(cornerRadius: 12)
                .stroke(ThemeColors.palaceGold.opacity(0.3), lineWidth: 1)
                .frame(width: 250, height: 370)

            Text("☽")
                .font(.system(size: 48))
                .foregroundColor(ThemeColors.palaceGold.opacity(0.8))
                .offset(y: -50)
                .opacity(contentOpacity)

            Text("明镜")
                .font(.system(size: 72, weight: .light))
                .foregroundColor(ThemeColors.palaceGold)
                .opacity(contentOpacity)
        }
    }

    private func startAnimation() {
        withAnimation(.easeInOut(duration: 0.7).delay(0.2)) {
            cardRotation = 0
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) {
            showCardFront = true
            withAnimation(.easeOut(duration: 0.4)) {
                contentOpacity = 1
            }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation(.easeInOut(duration: 0.2).repeatCount(2, autoreverses: true)) {
                cardScale = 1.02
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                withAnimation(.easeIn(duration: 0.3)) {
                    cardScale = 0.8
                    cardOffset = -100
                }
                withAnimation(.easeIn(duration: 0.3)) {
                    contentOpacity = 0
                }
            }
        }
    }
}

// MARK: - App State
final class AppState: ObservableObject {
    @Published var userProfile: UserProfile?
    @Published var todayReading: DailyReading?
    @Published var showOnboarding: Bool
    @Published var temporaryZodiac: Zodiac?
    @Published var temporaryMBTI: MBTIType?

    private let userDefaults = UserDefaultsManager.shared

    init() {
        self.userProfile = userDefaults.userProfile
        self.showOnboarding = !userDefaults.onboardingCompleted
        self.todayReading = userDefaults.getTodayReadingIfValid()
    }

    func completeOnboarding(birthday: Date, mbtiType: String?) {
        userDefaults.saveProfile(birthday: birthday, mbtiType: mbtiType)
        userProfile = userDefaults.userProfile
        showOnboarding = false
    }

    func cacheTodayReading(_ reading: DailyReading) {
        userDefaults.cacheTodayReading(reading)
        todayReading = reading
    }

    func clearTodayCache() {
        userDefaults.clearTodayCache()
        todayReading = nil
    }

    func resetAllData() {
        userDefaults.resetAllData()
        userProfile = nil
        todayReading = nil
        showOnboarding = true
    }

    func updateTemporaryZodiac(_ zodiac: Zodiac?) {
        temporaryZodiac = zodiac
    }

    func updateTemporaryMBTI(_ mbti: MBTIType?) {
        temporaryMBTI = mbti
    }

    var effectiveZodiac: Zodiac {
        temporaryZodiac ?? userProfile?.zodiac ?? Zodiac.allZodiacs[0]
    }

    var effectiveMBTI: MBTIType? {
        temporaryMBTI ?? userProfile?.mbti
    }
}