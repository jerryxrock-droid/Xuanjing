import Foundation

// MARK: - Timing Calculator
/// 时机决策分析器
/// 100% Card Truth：纯牌解读，无任何个人属性绑定
/// 问的是「客观时机好不好」，不是「对我意味着什么」
final class TimingCalculator {

    static let shared = TimingCalculator()

    private let semanticAnalyzer = TimingSemanticAnalyzer()

    private init() {}

    // MARK: - Generate Evaluation
    /// 生成时机评估
    /// - Parameters:
    ///   - question: 用户的问题
    ///   - date: 评估日期（默认今天）
    ///   - selectedCards: 用户预选的牌（可选），否则随机生成
    func generateEvaluation(
        for question: TimingQuestion,
        date: Date = Date(),
        selectedCards: [TarotCard]? = nil
    ) -> TimingEvaluation {
        // 基于日期+问题生成seed（保证同一天同一问题结果一致）
        let seed = generateSeed(for: date, question: question.question)

        // 纯牌分析（100% Card Truth）
        let cardTruth = analyzeCardTruth(
            cards: selectedCards ?? selectCards(for: question.category, seed: seed)
        )

        // 语义分析：问题类型 → 哪些牌适合回答
        let semanticResult = semanticAnalyzer.analyze(question.question, category: question.category)

        // 综合评分（基于牌能量 + 语义调整）
        let overallScore = calculateOverallScore(cardTruth: cardTruth, semantic: semanticResult, seed: seed, question: question)
        let scores = generateDimensionScores(cardTruth: cardTruth, semantic: semanticResult, seed: seed, semanticResult: semanticResult, question: question)

        // 最佳日期（基于牌能量和日期）
        let bestDates = generateBestDates(cardTruth: cardTruth, seed: seed, count: 3)

        // 风险提示（基于牌能量）
        let warnings = generateTimingWarnings(cardTruth: cardTruth, score: overallScore, seed: seed)

        // 纯牌解读（核心）
        let cardAnalysis = generatePureCardAnalysis(cardTruth: cardTruth, question: question)

        // 综合建议
        let advice = generatePureCardAdvice(cardTruth: cardTruth, semantic: semanticResult, question: question, scores: scores)

        return TimingEvaluation(
            question: question,
            overallScore: overallScore,
            scores: scores,
            bestDates: bestDates,
            warnings: warnings,
            tarotCards: cardTruth.cards,
            advice: advice,
            cardAnalysis: cardAnalysis
        )
    }

    // MARK: - Pure Card Truth Analysis (100%)

    /// 纯牌真相分析
    struct CardTruthAnalysis {
        let cards: [TarotCard]
        let elementHarmony: ElementHarmony
        let energyLevel: Int
        let timingSignal: TimingSignal
        let narrative: String
        let bestDimension: InsightCategory
        let cardEnergies: [Int]  // 每张牌的原始能量
    }

    enum ElementHarmony {
        case harmonious    // 同元素：和谐、一致、适合推进
        case dynamic       // 多元素：活力、转变、需要平衡
        case tense         // 对冲元素：紧张、需要谨慎

        var description: String {
            switch self {
            case .harmonious: return "和谐一致"
            case .dynamic: return "动态平衡"
            case .tense: return "需要调和"
            }
        }
    }

    enum TimingSignal {
        case favorable   // 有利：可以行动
        case cautious   // 谨慎：需要条件
        case wait       // 等待：时机未到

        var description: String {
            switch self {
            case .favorable: return "时机良好"
            case .cautious: return "时机一般"
            case .wait: return "时机未到"
            }
        }
    }

    /// 分析牌真相
    func analyzeCardTruth(cards: [TarotCard]) -> CardTruthAnalysis {
        // 1. 元素分析
        let elements = cards.compactMap { $0.element }
        let harmony = calculateElementHarmony(elements)

        // 2. 能量分析
        let totalEnergy = cards.reduce(0) { $0 + $1.energyWeight }
        let cardEnergies = cards.map { $0.energyWeight }
        let energyLevel = mapToEnergyLevel(totalEnergy)

        // 3. 时机信号
        let signal = determineTimingSignal(harmony: harmony, energy: energyLevel)

        // 4. 最佳维度
        let bestDimension = determineBestDimension(cards: cards)

        // 5. 纯牌叙事
        let narrative = generateCardTruthNarrative(cards: cards, harmony: harmony, energy: energyLevel, signal: signal)

        return CardTruthAnalysis(
            cards: cards,
            elementHarmony: harmony,
            energyLevel: energyLevel,
            timingSignal: signal,
            narrative: narrative,
            bestDimension: bestDimension,
            cardEnergies: cardEnergies
        )
    }

    /// 元素和谐度计算
    func calculateElementHarmony(_ elements: [String]) -> ElementHarmony {
        let unique = Set(elements)

        if unique.count == 1 {
            return .harmonious
        }

        // 对冲检测
        let tensionPairs: [(String, String)] = [
            ("火", "水"), ("水", "火"),
            ("土", "风"), ("风", "土")
        ]

        for element in unique {
            for other in unique where element != other {
                if tensionPairs.contains(where: { ($0.0 == element && $0.1 == other) }) {
                    return .tense
                }
            }
        }

        return .dynamic
    }

    /// 能量等级映射
    func mapToEnergyLevel(_ totalEnergy: Int) -> Int {
        switch totalEnergy {
        case 22...: return 9   // 非常高
        case 18..<22: return 7 // 高
        case 14..<18: return 5 // 中
        case 10..<14: return 3 // 低
        default: return 1      // 非常低
        }
    }

    /// 确定时机信号
    func determineTimingSignal(harmony: ElementHarmony, energy: Int) -> TimingSignal {
        if harmony == .harmonious && energy >= 6 {
            return .favorable
        } else if harmony == .tense || energy < 4 {
            return .wait
        } else {
            return .cautious
        }
    }

    /// 确定最佳行动维度
    func determineBestDimension(cards: [TarotCard]) -> InsightCategory {
        let maxEnergyCard = cards.max { $0.energyWeight < $1.energyWeight } ?? cards[1]
        let keywords = maxEnergyCard.keywords.joined().lowercased()

        if keywords.contains("爱") || keywords.contains("情") {
            return .love
        } else if keywords.contains("事") || keywords.contains("业") || keywords.contains("创") {
            return .career
        } else {
            return .growth
        }
    }

    // MARK: - Pure Card Truth Narrative

    /// 生成纯牌解读叙事（无任何个人属性）
    func generateCardTruthNarrative(cards: [TarotCard], harmony: ElementHarmony, energy: Int, signal: TimingSignal) -> String {
        """
        【塔罗时机分析】

        牌阵：「\(cards[0].nameCN)」—「\(cards[1].nameCN)」—「\(cards[2].nameCN)」

        ◆ 元素和谐度：\(harmony.description)
        \(generateElementNarrative(harmony: harmony, cards: cards))

        ◆ 能量水平：\(energyLevelDescription(energy))
        \(generateEnergyNarrative(level: energy, cards: cards))

        ◆ 时机判断：\(signal.description)
        \(generateSignalAdvice(signal: signal, cards: cards))

        ◆ 建议行动领域：\(determineBestDimension(cards: cards).rawValue)
        """
    }

    func generateElementNarrative(harmony: ElementHarmony, cards: [TarotCard]) -> String {
        switch harmony {
        case .harmonious:
            let element = cards[0].element ?? "统一"
            return "三张牌同属\(element)元素，能量高度一致。牌阵形成协同共振，当前时机适合稳步推进。"

        case .dynamic:
            let elements = cards.compactMap { $0.element }.joined(separator: "、")
            return "三张牌带来\(elements)元素的交汇。能量多元并存，需要找到平衡点才能发挥最大效力。"

        case .tense:
            let elementSet = Array(Set(cards.compactMap { $0.element }))
            if elementSet.count >= 2 {
                return "\(elementSet[0])与\(elementSet[1])能量形成张力。牌阵中存在内在矛盾，不宜冒进，需要先化解冲突。"
            }
            return "牌阵能量复杂，需要谨慎应对。"
        }
    }

    func generateEnergyNarrative(level: Int, cards: [TarotCard]) -> String {
        let total = cards.reduce(0) { $0 + $1.energyWeight }

        switch level {
        case 8...9:
            return "能量充沛（三牌合计：\(total)）。时机能量饱满，适合启动新计划、做出重大决策。"
        case 5...7:
            return "能量中等（三牌合计：\(total)）。时机成熟度适中，适合维持现状或小步推进。"
        default:
            return "能量偏弱（三牌合计：\(total)）。时机尚未完全成熟，建议等待或做准备工作。"
        }
    }

    func generateSignalAdvice(signal: TimingSignal, cards: [TarotCard]) -> String {
        switch signal {
        case .favorable:
            return "牌阵显示有利时机。「\(cards[1].nameCN)」作为核心牌，能量支持行动。"
        case .cautious:
            return "牌阵显示中性时机。「\(cards[1].nameCN)」需要配合其他条件才能发挥最佳效果。"
        case .wait:
            return "牌阵显示时机未到。「\(cards[0].nameCN)」与「\(cards[2].nameCN)」的能量尚未到位，建议等待。"
        }
    }

    func energyLevelDescription(_ level: Int) -> String {
        switch level {
        case 8...9: return "★★★★★ 充沛"
        case 5...7: return "★★★☆☆ 中等"
        default: return "★☆☆☆☆ 偏弱"
        }
    }

    // MARK: - Scoring

    /// 计算综合评分
    func calculateOverallScore(cardTruth: CardTruthAnalysis, semantic: SemanticResult, seed: Int, question: TimingQuestion) -> Int {
        // 牌能量比例 (0.0-1.0)，三张牌最大能量权重为30 (10+10+10)
        let cardEnergyRatio = Double(cardTruth.cardEnergies.reduce(0, +)) / 30.0

        // 基础分：40-80，基于牌能量比例
        let baseScore = Int(40.0 + cardEnergyRatio * 40.0)

        // 语义调整 (-15 to +15)
        let semanticBonus: Int
        switch semantic.sentiment {
        case .positive: semanticBonus = 15
        case .negative: semanticBonus = -15
        case .neutral: semanticBonus = 0
        }

        // 元素和谐调整 (-20 to +15)
        let harmonyBonus: Int
        switch cardTruth.elementHarmony {
        case .harmonious: harmonyBonus = 15
        case .dynamic: harmonyBonus = 0
        case .tense: harmonyBonus = -20
        }

        // 时机信号调整 (-10 to +10)
        let signalBonus: Int
        switch cardTruth.timingSignal {
        case .favorable: signalBonus = 10
        case .cautious: signalBonus = 0
        case .wait: signalBonus = -10
        }

        // 加入seed随机性 (±10)
        let seedBonus = randomInRange(-10...10, seed: seed)

        let adjusted = baseScore + semanticBonus + harmonyBonus + signalBonus + seedBonus
        return clamp(adjusted, 25, 95)
    }

    /// 生成分维度评分
    func generateDimensionScores(cardTruth: CardTruthAnalysis, semantic: SemanticResult, seed: Int, semanticResult: SemanticResult, question: TimingQuestion) -> [TimingScore] {
        // 基础分基于牌能量
        let totalEnergy = cardTruth.cardEnergies.reduce(0, +)
        let energyRatio = Double(totalEnergy) / 30.0
        let base = Int(40.0 + energyRatio * 40.0)

        // 根据问题类目调整各维度权重
        let category = question.category

        // 各维度基础分
        let loveBase = category == .love ? Int(Double(base) * 1.1) : base
        let careerBase = category == .career ? Int(Double(base) * 1.1) : base
        let wealthBase = Int(Double(base) * 0.95)
        let actionBase = cardTruth.timingSignal == .favorable ? Int(Double(base) * 1.15) : base

        // 加入随机性
        let loveScore = loveBase + randomInRange(-8...8, seed: abs(seed &* 2))
        let careerScore = careerBase + randomInRange(-8...8, seed: abs(seed &* 3))
        let wealthScore = wealthBase + randomInRange(-8...8, seed: abs(seed &* 5))
        let actionScore = actionBase + randomInRange(-8...8, seed: abs(seed &* 7))

        return [
            TimingScore(dimension: "总体", score: calculateOverallScore(cardTruth: cardTruth, semantic: semantic, seed: seed, question: question), description: scoreDescription(for: calculateOverallScore(cardTruth: cardTruth, semantic: semantic, seed: seed, question: question))),
            TimingScore(dimension: "情感", score: clamp(loveScore, 30, 100), description: scoreDescription(for: loveScore)),
            TimingScore(dimension: "事业", score: clamp(careerScore, 30, 100), description: scoreDescription(for: careerScore)),
            TimingScore(dimension: "财运", score: clamp(wealthScore, 30, 100), description: scoreDescription(for: wealthScore)),
            TimingScore(dimension: "行动力", score: clamp(actionScore, 30, 100), description: scoreDescription(for: actionScore))
        ]
    }

    func scoreDescription(for score: Int) -> String {
        switch score {
        case 80...100: return "能量充沛，时机绝佳"
        case 70..<80: return "状态良好，可积极行动"
        case 60..<70: return "能量平稳，顺其自然"
        case 50..<60: return "能量较弱，需等待时机"
        default: return "状态低迷，不宜冒进"
        }
    }

    // MARK: - Best Dates

    func generateBestDates(cardTruth: CardTruthAnalysis, seed: Int, count: Int) -> [Date] {
        var dates: [Date] = []
        var currentSeed = seed

        for i in 0..<count {
            // 基于牌能量决定偏移范围
            let dayOffset = 7 + randomInRange(0...7, seed: abs(currentSeed &* (i + 1)))
            if let date = Calendar.current.date(byAdding: .day, value: dayOffset, to: Date()) {
                dates.append(date)
            }
        }

        return dates.sorted()
    }

    // MARK: - Warnings

    func generateTimingWarnings(cardTruth: CardTruthAnalysis, score: Int, seed: Int) -> [String] {
        var warnings: [String] = []

        // 基于时机信号
        switch cardTruth.timingSignal {
        case .wait:
            warnings.append("牌阵显示当前时机尚未完全成熟，建议等待最佳日期再行动。")
        case .cautious:
            warnings.append("注意牌阵中存在的能量张力，决策前需平衡各方因素。")
        case .favorable:
            break  // 无警告
        }

        // 基于综合评分
        if score < 70 {
            let options = [
                "建议关注近期最佳日期，把握时机",
                "能量处于调整期，不宜做出重大决定",
                "需要更多准备时间，建议耐心等待"
            ]
            let index = randomInRange(0...(options.count - 1), seed: abs(seed &* 13))
            warnings.append(options[index])
        }

        if score < 50 {
            warnings.append("当前能量较弱，建议延迟重要行动3-5天。")
        }

        return warnings
    }

    // MARK: - Pure Card Advice

    func generatePureCardAnalysis(cardTruth: CardTruthAnalysis, question: TimingQuestion) -> String {
        cardTruth.narrative
    }

    /// 生成综合建议（基于5步算法）
    /// 1. 总体时机定级  2. 维度分析  3. 牌阵解读  4. 类目适配  5. 日期整合
    func generatePureCardAdvice(cardTruth: CardTruthAnalysis, semantic: SemanticResult, question: TimingQuestion, scores: [TimingScore]) -> String {
        var advice = ""

        // === Step 1: 总体时机定级 ===
        let overallScore = scores.first { $0.dimension == "总体" }?.score ?? 50
        let timingLevel = getTimingLevel(score: overallScore)
        let timingSignal = cardTruth.timingSignal

        // === Step 2: 维度分析 ===
        let dimensionAnalysis = analyzeDimensions(scores: scores, category: question.category)

        // === Step 3: 牌阵解读 ===
        let centerCard = cardTruth.cards[1]
        let elementHarmony = cardTruth.elementHarmony

        // === Step 4: 类目适配建议 ===
        let categoryAdvice = generateCategoryAdvice(
            category: question.category,
            dimensionAnalysis: dimensionAnalysis,
            centerCard: centerCard
        )

        // === Step 5: 整合输出 ===
        // 时机定性开头
        advice += timingLevel.prefixIndicator + "："

        // 牌阵核心信息
        advice += "「\(centerCard.nameCN)」"

        switch elementHarmony {
        case .harmonious:
            advice += "与同元素牌形成共振，"
        case .dynamic:
            advice += "汇聚多元能量，"
        case .tense:
            advice += "与对冲元素形成张力，"
        }

        // 维度强弱分析
        if dimensionAnalysis.isBalanced {
            advice += "能量分布均衡。\(categoryAdvice)"
        } else if dimensionAnalysis.strongestDimension != nil {
            let strong = dimensionAnalysis.strongestDimension ?? ""
            let weak = dimensionAnalysis.weakestDimension ?? ""
            advice += "在\(strong)维度表现突出，\(weak)维度需加强。\(categoryAdvice)"
        } else {
            advice += categoryAdvice
        }

        // 行动时机判断
        switch timingSignal {
        case .favorable:
            advice += "整体适合行动，把握最佳日期。"
        case .cautious:
            advice += "时机尚可，需要创造条件再行动。"
        case .wait:
            advice += "建议等待，待能量到位再推进。"
        }

        return advice
    }

    /// 根据分数获取时机级别
    private func getTimingLevel(score: Int) -> (level: String, prefixIndicator: String) {
        switch score {
        case 80...100:
            return ("极佳", "极佳时机")
        case 65..<80:
            return ("良好", "良好时机")
        case 50..<65:
            return ("一般", "时机一般")
        case 35..<50:
            return ("较弱", "时机较弱")
        default:
            return ("欠佳", "时机欠佳")
        }
    }

    /// 维度分析结果
    private struct DimensionAnalysis {
        let isBalanced: Bool
        let strongestDimension: String?
        let weakestDimension: String?
        let dimensionScores: [String: Int]
    }

    /// 分析维度得分
    private func analyzeDimensions(scores: [TimingScore], category: TimingCategory) -> DimensionAnalysis {
        var dimensionScores: [String: Int] = [:]
        for score in scores where score.dimension != "总体" {
            dimensionScores[score.dimension] = score.score
        }

        let values = Array(dimensionScores.values)
        guard values.count >= 2 else {
            return DimensionAnalysis(isBalanced: true, strongestDimension: nil, weakestDimension: nil, dimensionScores: dimensionScores)
        }

        let maxScore = values.max() ?? 0
        let minScore = values.min() ?? 0
        let spread = maxScore - minScore

        // 差距小于15视为均衡
        let isBalanced = spread < 15

        let strongest = dimensionScores.first { $0.value == maxScore }?.key
        let weakest = dimensionScores.first { $0.value == minScore }?.key

        return DimensionAnalysis(
            isBalanced: isBalanced,
            strongestDimension: strongest,
            weakestDimension: weakest,
            dimensionScores: dimensionScores
        )
    }

    /// 生成类目适配建议
    private func generateCategoryAdvice(category: TimingCategory, dimensionAnalysis: DimensionAnalysis, centerCard: TarotCard) -> String {
        let cardKeywords = centerCard.keywords.joined()

        switch category {
        case .love:
            let loveScore = dimensionAnalysis.dimensionScores["情感"] ?? 50
            if loveScore >= 70 {
                return "感情能量充沛，适宜推进感情议题。"
            } else if loveScore >= 50 {
                return "感情能量平稳，顺其自然发展。"
            } else {
                return "感情能量较弱，建议暂缓感情重大决策。"
            }

        case .career:
            let careerScore = dimensionAnalysis.dimensionScores["事业"] ?? 50
            if careerScore >= 70 {
                return "事业能量强劲，适宜职业发展与决策。"
            } else if careerScore >= 50 {
                return "事业能量平稳，适宜维持现状或小步推进。"
            } else {
                return "事业能量不足，建议等待更好时机。"
            }

        case .wealth:
            let wealthScore = dimensionAnalysis.dimensionScores["财运"] ?? 50
            if wealthScore >= 70 {
                return "财运能量充沛，适宜财务决策。"
            } else if wealthScore >= 50 {
                return "财运能量一般，谨慎投资。"
            } else {
                return "财运能量偏弱，不宜重大财务行动。"
            }

        case .travel:
            // 旅行类目通用建议
            let actionScore = dimensionAnalysis.dimensionScores["行动力"] ?? 50
            if actionScore >= 70 {
                return "行动能量充足，适宜出行安排。"
            } else {
                return "行动能量有限，建议延后出行计划。"
            }

        case .study:
            // 学习类目通用建议
            let growthScore = dimensionAnalysis.dimensionScores["行动力"] ?? 50
            if growthScore >= 65 {
                return "学习能量良好，适宜学习新知识。"
            } else {
                return "学习能量一般，静心准备为宜。"
            }

        case .health:
            // 健康类目通用建议
            let overallAnalysis = dimensionAnalysis.dimensionScores.values.reduce(0, +) / max(1, dimensionAnalysis.dimensionScores.count)
            if overallAnalysis >= 65 {
                return "身心状态良好，适宜健康相关行动。"
            } else {
                return "身心能量较弱，休养调理为宜。"
            }
        }
    }

    // MARK: - Seed & Random

    func generateSeed(for date: Date, question: String) -> Int {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let dateString = formatter.string(from: date)
        let combined = "\(dateString)_\(question)"
        return abs(combined.hashValue)
    }

    func randomInRange(_ range: ClosedRange<Int>, seed: Int) -> Int {
        var state = seed
        func lcg(_ s: Int) -> Int {
            let a = 1103515245
            let c = 12345
            let m = 1 << 31
            return (a &* s &+ c) % m
        }
        state = lcg(state)
        let value = Int(state) & 0x7FFFFFFF
        let count = range.upperBound - range.lowerBound + 1
        return range.lowerBound + (value % count)
    }

    // MARK: - Card Selection

    func selectCards(for category: TimingCategory, seed: Int) -> [TarotCard] {
        let allCards = TarotCard.majorArcanaCards
        var selectedCards: [TarotCard] = []
        var currentSeed = seed

        for i in 0..<3 {
            let index = randomInRange(0...(allCards.count - 1), seed: abs(currentSeed &* (i + 1)))
            selectedCards.append(allCards[index])
            currentSeed = abs(currentSeed &* 7 &+ 11)
        }

        return selectedCards
    }

    // MARK: - Helper

    private func clamp(_ value: Int, _ minVal: Int, _ maxVal: Int) -> Int {
        Swift.min(maxVal, Swift.max(minVal, value))
    }
}
