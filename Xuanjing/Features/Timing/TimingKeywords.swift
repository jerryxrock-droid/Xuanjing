import Foundation

// MARK: - Sentiment
enum Sentiment: String {
    case positive = "positive"
    case negative = "negative"
    case neutral = "neutral"

    var description: String {
        switch self {
        case .positive: return "积极"
        case .negative: return "消极"
        case .neutral: return "中性"
        }
    }
}

// MARK: - Timing Dimension
enum TimingDimension: String, CaseIterable {
    case overall = "总体"
    case love = "情感"
    case career = "事业"
    case wealth = "财运"
    case action = "行动力"
}

// MARK: - Semantic Result
struct SemanticResult: Identifiable {
    let id = UUID()
    let extractedKeywords: [String]
    let sentiment: Sentiment
    let dimensionWeights: [TimingDimension: Int]
    let urgencyLevel: Int
    let advice: String

    func weight(for dimension: TimingDimension) -> Int {
        dimensionWeights[dimension] ?? 0
    }

    static let neutral = SemanticResult(
        extractedKeywords: [],
        sentiment: .neutral,
        dimensionWeights: [:],
        urgencyLevel: 5,
        advice: ""
    )
}

// MARK: - Keyword Mapping
struct KeywordMapping {
    let keyword: String
    let dimension: TimingDimension
    let weight: Int
    let sentiment: Sentiment
    let urgencyBonus: Int

    init(keyword: String, dimension: TimingDimension, weight: Int, sentiment: Sentiment = .neutral, urgencyBonus: Int = 0) {
        self.keyword = keyword
        self.dimension = dimension
        self.weight = weight
        self.sentiment = sentiment
        self.urgencyBonus = urgencyBonus
    }
}

// MARK: - Keyword Library
struct KeywordLibrary {

    // MARK: - Positive Keywords (利于行动)
    static let positiveKeywords: [String] = [
        "适合", "好时机", "顺利", "应该", "可以", "正好", "恰好",
        "准备好了", "有信心", "有把握", "期待", "希望"
    ]

    // MARK: - Negative Keywords (不利行动)
    static let negativeKeywords: [String] = [
        "担心", "怕", "犹豫", "不确定", "不知道", "纠结", "不安",
        "焦虑", "紧张", "害怕", "顾虑", "烦恼"
    ]

    // MARK: - Urgency Keywords
    static let urgentKeywords: [String] = [
        "马上", "立刻", "尽快", "紧急", "急", "迫在眉睫",
        "明天", "下周", "最近", "近期", "马上要"
    ]

    // MARK: - Delay Keywords
    static let delayKeywords: [String] = [
        "等一等", "再等等", "不着急", "慢慢来", "以后", "将来",
        "暂时", "先放一放", "观望"
    ]

    // MARK: - Dimension-Specific Keywords
    static func keywords(for category: TimingCategory) -> [KeywordMapping] {
        switch category {
        case .love:
            return [
                // 正面行动
                KeywordMapping(keyword: "表白", dimension: .love, weight: 15, sentiment: .positive, urgencyBonus: 8),
                KeywordMapping(keyword: "告白", dimension: .love, weight: 15, sentiment: .positive, urgencyBonus: 8),
                KeywordMapping(keyword: "追求", dimension: .love, weight: 12, sentiment: .positive, urgencyBonus: 5),
                KeywordMapping(keyword: "约会", dimension: .love, weight: 10, sentiment: .positive, urgencyBonus: 3),
                KeywordMapping(keyword: "复合", dimension: .love, weight: 8, sentiment: .positive, urgencyBonus: 4),
                KeywordMapping(keyword: "求婚", dimension: .love, weight: 18, sentiment: .positive, urgencyBonus: 9),
                KeywordMapping(keyword: "结婚", dimension: .love, weight: 18, sentiment: .positive, urgencyBonus: 9),
                // 负面信号
                KeywordMapping(keyword: "分手", dimension: .love, weight: -15, sentiment: .negative, urgencyBonus: 7),
                KeywordMapping(keyword: "离婚", dimension: .love, weight: -18, sentiment: .negative, urgencyBonus: 8),
                KeywordMapping(keyword: "冷战", dimension: .love, weight: -10, sentiment: .negative, urgencyBonus: 5),
                KeywordMapping(keyword: "争吵", dimension: .love, weight: -8, sentiment: .negative, urgencyBonus: 6),
                KeywordMapping(keyword: "出轨", dimension: .love, weight: -20, sentiment: .negative, urgencyBonus: 9),
                KeywordMapping(keyword: "暧昧", dimension: .love, weight: 5, sentiment: .neutral, urgencyBonus: 4),
            ]

        case .career:
            return [
                // 正面行动
                KeywordMapping(keyword: "跳槽", dimension: .career, weight: 12, sentiment: .positive, urgencyBonus: 6),
                KeywordMapping(keyword: "面试", dimension: .career, weight: 10, sentiment: .positive, urgencyBonus: 7),
                KeywordMapping(keyword: "谈判", dimension: .career, weight: 8, sentiment: .positive, urgencyBonus: 5),
                KeywordMapping(keyword: "晋升", dimension: .career, weight: 15, sentiment: .positive, urgencyBonus: 6),
                KeywordMapping(keyword: "加薪", dimension: .career, weight: 12, sentiment: .positive, urgencyBonus: 5),
                KeywordMapping(keyword: "辞职", dimension: .career, weight: -8, sentiment: .negative, urgencyBonus: 7),
                KeywordMapping(keyword: "离职", dimension: .career, weight: -8, sentiment: .negative, urgencyBonus: 7),
                KeywordMapping(keyword: "裁员", dimension: .career, weight: -15, sentiment: .negative, urgencyBonus: 8),
                KeywordMapping(keyword: "被裁", dimension: .career, weight: -18, sentiment: .negative, urgencyBonus: 9),
                KeywordMapping(keyword: "提案", dimension: .career, weight: 8, sentiment: .positive, urgencyBonus: 4),
                KeywordMapping(keyword: "汇报", dimension: .career, weight: 5, sentiment: .neutral, urgencyBonus: 3),
                KeywordMapping(keyword: "创业", dimension: .career, weight: 10, sentiment: .positive, urgencyBonus: 6),
            ]

        case .wealth:
            return [
                // 正面行动
                KeywordMapping(keyword: "投资", dimension: .wealth, weight: 8, sentiment: .positive, urgencyBonus: 5),
                KeywordMapping(keyword: "理财", dimension: .wealth, weight: 8, sentiment: .positive, urgencyBonus: 4),
                KeywordMapping(keyword: "签约", dimension: .wealth, weight: 10, sentiment: .positive, urgencyBonus: 6),
                KeywordMapping(keyword: "合作", dimension: .wealth, weight: 10, sentiment: .positive, urgencyBonus: 5),
                KeywordMapping(keyword: "创业", dimension: .wealth, weight: 10, sentiment: .positive, urgencyBonus: 6),
                KeywordMapping(keyword: "买房", dimension: .wealth, weight: 12, sentiment: .positive, urgencyBonus: 7),
                KeywordMapping(keyword: "开店", dimension: .wealth, weight: 10, sentiment: .positive, urgencyBonus: 5),
                // 负面信号
                KeywordMapping(keyword: "亏损", dimension: .wealth, weight: -15, sentiment: .negative, urgencyBonus: 8),
                KeywordMapping(keyword: "借债", dimension: .wealth, weight: -12, sentiment: .negative, urgencyBonus: 7),
                KeywordMapping(keyword: "风险", dimension: .wealth, weight: -10, sentiment: .negative, urgencyBonus: 6),
                KeywordMapping(keyword: "被骗", dimension: .wealth, weight: -18, sentiment: .negative, urgencyBonus: 9),
                KeywordMapping(keyword: "赌博", dimension: .wealth, weight: -20, sentiment: .negative, urgencyBonus: 8),
            ]

        case .travel:
            return [
                KeywordMapping(keyword: "旅行", dimension: .action, weight: 8, sentiment: .positive, urgencyBonus: 4),
                KeywordMapping(keyword: "搬家", dimension: .action, weight: 5, sentiment: .neutral, urgencyBonus: 6),
                KeywordMapping(keyword: "出差", dimension: .action, weight: 6, sentiment: .neutral, urgencyBonus: 5),
                KeywordMapping(keyword: "留学", dimension: .action, weight: 12, sentiment: .positive, urgencyBonus: 6),
                KeywordMapping(keyword: "移民", dimension: .action, weight: 15, sentiment: .positive, urgencyBonus: 7),
            ]

        case .study:
            return [
                KeywordMapping(keyword: "考试", dimension: .action, weight: 8, sentiment: .neutral, urgencyBonus: 7),
                KeywordMapping(keyword: "面试", dimension: .career, weight: 10, sentiment: .positive, urgencyBonus: 7),
                KeywordMapping(keyword: "答辩", dimension: .action, weight: 10, sentiment: .neutral, urgencyBonus: 8),
                KeywordMapping(keyword: "报名", dimension: .action, weight: 6, sentiment: .positive, urgencyBonus: 5),
                KeywordMapping(keyword: "考研", dimension: .action, weight: 12, sentiment: .positive, urgencyBonus: 6),
                KeywordMapping(keyword: "留学申请", dimension: .action, weight: 12, sentiment: .positive, urgencyBonus: 5),
                KeywordMapping(keyword: "挂科", dimension: .action, weight: -12, sentiment: .negative, urgencyBonus: 8),
            ]

        case .health:
            return [
                KeywordMapping(keyword: "手术", dimension: .action, weight: -5, sentiment: .negative, urgencyBonus: 9),
                KeywordMapping(keyword: "体检", dimension: .action, weight: 6, sentiment: .neutral, urgencyBonus: 5),
                KeywordMapping(keyword: "康复", dimension: .action, weight: 10, sentiment: .positive, urgencyBonus: 4),
                KeywordMapping(keyword: "怀孕", dimension: .love, weight: 12, sentiment: .positive, urgencyBonus: 6),
                KeywordMapping(keyword: "减肥", dimension: .action, weight: 6, sentiment: .positive, urgencyBonus: 4),
                KeywordMapping(keyword: "戒烟", dimension: .action, weight: 10, sentiment: .positive, urgencyBonus: 3),
            ]
        }
    }
}