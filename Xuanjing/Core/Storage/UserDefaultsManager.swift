import Foundation

// MARK: - UserDefaults Manager
final class UserDefaultsManager {
    static let shared = UserDefaultsManager()

    private let defaults = UserDefaults.standard

    private enum Keys {
        static let userProfile = "userProfile"
        static let onboardingCompleted = "onboardingCompleted"
        static let todayDate = "todayDate"
        static let todayReading = "todayReading"
    }

    private init() {}

    // MARK: - User Profile

    var userProfile: UserProfile? {
        get {
            guard let data = defaults.data(forKey: Keys.userProfile) else { return nil }
            return try? JSONDecoder().decode(UserProfile.self, from: data)
        }
        set {
            if let profile = newValue {
                if let data = try? JSONEncoder().encode(profile) {
                    defaults.set(data, forKey: Keys.userProfile)
                }
            } else {
                defaults.removeObject(forKey: Keys.userProfile)
            }
        }
    }

    var onboardingCompleted: Bool {
        get { defaults.bool(forKey: Keys.onboardingCompleted) }
        set { defaults.set(newValue, forKey: Keys.onboardingCompleted) }
    }

    // MARK: - Today's Reading Cache

    var todayDate: String? {
        get { defaults.string(forKey: Keys.todayDate) }
        set { defaults.set(newValue, forKey: Keys.todayDate) }
    }

    var todayReading: DailyReading? {
        get {
            guard let data = defaults.data(forKey: Keys.todayReading) else { return nil }
            return try? JSONDecoder().decode(DailyReading.self, from: data)
        }
        set {
            if let reading = newValue {
                if let data = try? JSONEncoder().encode(reading) {
                    defaults.set(data, forKey: Keys.todayReading)
                }
            } else {
                defaults.removeObject(forKey: Keys.todayReading)
            }
        }
    }

    // MARK: - Helpers

    func saveProfile(birthday: Date, mbtiType: String?) {
        let profile = UserProfile(birthday: birthday, mbtiType: mbtiType, onboardingCompleted: true)
        userProfile = profile
        onboardingCompleted = true
    }

    func getTodayReadingIfValid() -> DailyReading? {
        guard let cached = todayReading,
              let cachedDate = todayDate,
              cachedDate == SeedGenerator.todayString() else {
            return nil
        }
        return cached
    }

    func cacheTodayReading(_ reading: DailyReading) {
        todayDate = SeedGenerator.todayString()
        todayReading = reading
    }

    func clearTodayCache() {
        todayDate = nil
        todayReading = nil
    }

    func resetAllData() {
        userProfile = nil
        onboardingCompleted = false
        clearTodayCache()
    }
}