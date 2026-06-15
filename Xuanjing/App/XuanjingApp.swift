import SwiftUI

@main
struct XuanjingApp: App {
    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
                .preferredColorScheme(.dark)
        }
    }
}

// MARK: - App State
final class AppState: ObservableObject {
    @Published var userProfile: UserProfile?
    @Published var todayReading: DailyReading?
    @Published var showOnboarding: Bool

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
}