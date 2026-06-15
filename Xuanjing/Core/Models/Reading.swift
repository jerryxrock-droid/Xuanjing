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
    let combinationInsight: String
    let positionInsights: [String]
    let personalizedNarratives: [String] // 情感/事业/成长 三个维度的个性化叙事

    enum CardPosition: String, Codable {
        case past = "回顾"
        case present = "当下"
        case future = "展望"

        var description: String {
            switch self {
            case .past: return "代表过去的经历或已经形成的影响"
            case .present: return "代表当前的状态或正在发生的事"
            case .future: return "代表未来的方向或即将到来的可能"
            }
        }

        var guidance: String {
            switch self {
            case .past: return "需要回顾和整合的经验"
            case .present: return "需要觉察和全然接纳的当下"
            case .future: return "需要意图和期待的方向"
            }
        }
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