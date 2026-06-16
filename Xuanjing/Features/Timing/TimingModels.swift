import Foundation

// MARK: - Timing Category
enum TimingCategory: String, CaseIterable, Identifiable {
    case love = "情感"
    case career = "事业"
    case wealth = "财运"
    case travel = "旅行"
    case study = "学习"
    case health = "健康"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .love: return "heart.fill"
        case .career: return "briefcase.fill"
        case .wealth: return "dollarsign.circle.fill"
        case .travel: return "airplane"
        case .study: return "book.fill"
        case .health: return "cross.case.fill"
        }
    }

    var keywords: [String] {
        switch self {
        case .love: return ["表白", "约会", "复合", "暧昧"]
        case .career: return ["辞职", "跳槽", "面试", "谈判"]
        case .wealth: return ["投资", "签约", "创业", "理财"]
        case .travel: return ["旅行", "搬家", "出差", "留学"]
        case .study: return ["考试", "面试", "答辩", "报名"]
        case .health: return ["手术", "体检", "康复", "怀孕"]
        }
    }
}

// MARK: - Timing Question
struct TimingQuestion: Identifiable {
    let id: UUID
    let question: String
    let category: TimingCategory
    let createdAt: Date

    init(question: String, category: TimingCategory) {
        self.id = UUID()
        self.question = question
        self.category = category
        self.createdAt = Date()
    }
}

// MARK: - Timing Score
struct TimingScore: Identifiable {
    let id: UUID
    let dimension: String
    let score: Int
    let description: String

    init(dimension: String, score: Int, description: String) {
        self.id = UUID()
        self.dimension = dimension
        self.score = score
        self.description = description
    }

    static let dimensions = ["总体", "情感", "事业", "财运", "行动力"]
}

// MARK: - Timing Evaluation
struct TimingEvaluation: Identifiable {
    let id: UUID
    let question: TimingQuestion
    let date: Date
    let overallScore: Int
    let scores: [TimingScore]
    let bestDates: [Date]
    let warnings: [String]
    let tarotCards: [TarotCard]
    let advice: String
    let cardAnalysis: String  // 纯牌解读（100% Card Truth）

    init(
        question: TimingQuestion,
        overallScore: Int,
        scores: [TimingScore],
        bestDates: [Date],
        warnings: [String],
        tarotCards: [TarotCard],
        advice: String,
        cardAnalysis: String = ""
    ) {
        self.id = UUID()
        self.question = question
        self.date = Date()
        self.overallScore = overallScore
        self.scores = scores
        self.bestDates = bestDates
        self.warnings = warnings
        self.tarotCards = tarotCards
        self.advice = advice
        self.cardAnalysis = cardAnalysis
    }

    var scoreLevel: String {
        switch overallScore {
        case 80...100: return "极佳时机"
        case 60..<80: return "良好时机"
        case 40..<60: return "一般时机"
        default: return "时机欠佳"
        }
    }

    var scoreColor: String {
        switch overallScore {
        case 80...100: return "palaceGold"
        case 60..<80: return "energyGreen"
        case 40..<60: return "smokeGray"
        default: return "alertRed"
        }
    }
}

// MARK: - Planetary Data
struct PlanetaryTransit {
    let planet: String
    let sign: String
    let startDate: Date
    let endDate: Date
    let influence: Int  // 0-100

    static let currentTransits: [PlanetaryTransit] = [
        // 示例数据 - 实际需接入真实星历数据
        PlanetaryTransit(planet: "金星", sign: "金牛", startDate: Date(), endDate: Date().addingTimeInterval(86400 * 30), influence: 85),
        PlanetaryTransit(planet: "火星", sign: "白羊", startDate: Date(), endDate: Date().addingTimeInterval(86400 * 14), influence: 72),
        PlanetaryTransit(planet: "水星", sign: "双子", startDate: Date(), endDate: Date().addingTimeInterval(86400 * 21), influence: 80),
    ]
}

// MARK: - Tarot Timing Result
struct TarotTimingResult {
    let card: TarotCard
    let position: Int  // 0=当前, 1=阻碍, 2=建议
    let isFavorable: Bool
    let advice: String

    var positionName: String {
        switch position {
        case 0: return "当前能量"
        case 1: return "注意事项"
        case 2: return "行动建议"
        default: return ""
        }
    }
}