import Foundation

// MARK: - User Profile
struct UserProfile: Codable {
    var birthday: Date
    var mbtiType: String?
    var onboardingCompleted: Bool

    var zodiac: Zodiac {
        Zodiac.from(date: birthday)
    }

    var mbti: MBTIType? {
        guard let type = mbtiType else { return nil }
        return MBTIType.from(id: type)
    }

    init(birthday: Date, mbtiType: String? = nil, onboardingCompleted: Bool = false) {
        self.birthday = birthday
        self.mbtiType = mbtiType
        self.onboardingCompleted = onboardingCompleted
    }
}

// MARK: - Daily Reading
struct DailyReading: Identifiable, Codable {
    let id: UUID
    let date: Date
    let cards: [TarotCard]
    let positions: [CardPosition]
    let energy: EnergyValue
    let actions: [String]
    let insights: [String]

    enum CardPosition: String, Codable {
        case past = "回顾"
        case present = "当下"
        case future = "展望"
    }

    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy年M月d日"
        return formatter.string(from: date)
    }
}

// MARK: - Energy Value
struct EnergyValue: Codable {
    let total: Int
    let love: Int
    let career: Int
    let growth: Int

    static let empty = EnergyValue(total: 0, love: 0, career: 0, growth: 0)

    var isValid: Bool {
        total > 0
    }
}

// MARK: - Insight Category
enum InsightCategory: String, CaseIterable, Identifiable {
    case love = "情感"
    case career = "事业"
    case growth = "成长"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .love: return "heart.fill"
        case .career: return "star.fill"
        case .growth: return "arrow.up.circle.fill"
        }
    }

    var color: String {
        switch self {
        case .love: return "D4A843"
        case .career: return "D4A843"
        case .growth: return "D4A843"
        }
    }
}