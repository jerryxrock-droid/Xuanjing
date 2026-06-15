import Foundation

// MARK: - Timing Calculator
final class TimingCalculator {

    static let shared = TimingCalculator()

    private let semanticAnalyzer = TimingSemanticAnalyzer()

    private init() {}

    // MARK: - Generate Evaluation
    func generateEvaluation(for question: TimingQuestion, zodiac: Zodiac, selectedCards: [TarotCard]? = nil) -> TimingEvaluation {
        // 生成随机评分（基于种子算法确保同一天结果一致）
        let seed = generateSeed(for: Date(), question: question.question)

        // 语义分析
        let semanticResult = semanticAnalyzer.analyze(question.question, category: question.category)

        let overallScore = randomInRange(55...95, seed: seed)
        let loveScore = randomInRange(50...98, seed: abs(seed &* 2))
        let careerScore = randomInRange(50...98, seed: abs(seed &* 3))
        let wealthScore = randomInRange(50...98, seed: abs(seed &* 5))
        let actionScore = randomInRange(50...98, seed: abs(seed &* 7))

        // 应用语义调整
        let baseScores = [overallScore, loveScore, careerScore, wealthScore, actionScore]
        let adjustedScores = semanticAnalyzer.adjustScores(baseScores, using: semanticResult, seed: seed)

        let scores = [
            TimingScore(dimension: "总体", score: adjustedScores[0], description: scoreDescription(for: adjustedScores[0])),
            TimingScore(dimension: "情感", score: adjustedScores[1], description: scoreDescription(for: adjustedScores[1])),
            TimingScore(dimension: "事业", score: adjustedScores[2], description: scoreDescription(for: adjustedScores[2])),
            TimingScore(dimension: "财运", score: adjustedScores[3], description: scoreDescription(for: adjustedScores[3])),
            TimingScore(dimension: "行动力", score: adjustedScores[4], description: scoreDescription(for: adjustedScores[4]))
        ]

        // 生成最佳日期（未来7-14天内随机选取3天）
        let bestDates = generateBestDates(seed: seed, count: 3)

        // 生成风险提示
        let warnings = generateWarnings(score: adjustedScores[0], seed: seed)

        // 塔罗校验 - 优先使用用户选择的牌，否则随机选取
        let tarotCards = selectedCards ?? selectTarotCards(for: question.category, seed: seed)
        let tarotResults = generateTarotAdvice(cards: tarotCards)

        // 综合建议（融入语义分析结果）
        let advice = generateAdvice(question: question, scores: scores, semanticResult: semanticResult, tarotResults: tarotResults)

        return TimingEvaluation(
            question: question,
            overallScore: adjustedScores[0],
            scores: scores,
            bestDates: bestDates,
            warnings: warnings,
            tarotCards: tarotCards,
            advice: advice
        )
    }

    // MARK: - Seed Generation
    private func generateSeed(for date: Date, question: String) -> Int {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let dateString = formatter.string(from: date)
        let combined = "\(dateString)_\(question)"
        return abs(combined.hashValue)
    }

    private func randomInRange(_ range: ClosedRange<Int>, seed: Int) -> Int {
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

    // MARK: - Best Dates
    private func generateBestDates(seed: Int, count: Int) -> [Date] {
        var dates: [Date] = []
        var currentSeed = seed

        for i in 0..<count {
            let dayOffset = 7 + randomInRange(0...7, seed: abs(currentSeed &* (i + 1)))
            if let date = Calendar.current.date(byAdding: .day, value: dayOffset, to: Date()) {
                dates.append(date)
            }
        }

        return dates.sorted()
    }

    // MARK: - Warnings
    private func generateWarnings(score: Int, seed: Int) -> [String] {
        var warnings: [String] = []

        if score < 70 {
            let warningOptions = [
                "建议避开水星逆行期间做重大决策",
                "近期情绪波动较大，宜静不宜动",
                "火星过境可能带来冲动行为，请保持理性",
                "他人意见需谨慎听取，不可盲目自信"
            ]
            let index = randomInRange(0...(warningOptions.count - 1), seed: abs(seed &* 13))
            warnings.append(warningOptions[index])
        }

        if score < 50 {
            let criticalWarning = [
                "当前能量较弱，建议延迟重要行动3-5天",
                "明日火星与太阳相冲，谨慎处理冲突",
                "金星状态不佳，人际关系需多加注意"
            ]
            let index = randomInRange(0...(criticalWarning.count - 1), seed: abs(seed &* 17))
            warnings.append(criticalWarning[index])
        }

        return warnings
    }

    // MARK: - Tarot Cards
    private func selectTarotCards(for category: TimingCategory, seed: Int) -> [TarotCard] {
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

    // MARK: - Tarot Advice
    private func generateTarotAdvice(cards: [TarotCard]) -> [TarotTimingResult] {
        return cards.enumerated().map { index, card in
            let isFavorable = card.energyWeight >= 6
            let advice: String

            switch index {
            case 0:
                advice = card.uprightMeaning
            case 1:
                if card.energyWeight < 5 {
                    advice = "需要特别注意：\(card.reversedMeaning)"
                } else {
                    advice = "暂无明显阻碍"
                }
            case 2:
                let actions = card.growthActions ?? [card.uprightMeaning]
                advice = actions.first ?? card.uprightMeaning
            default:
                advice = card.uprightMeaning
            }

            return TarotTimingResult(
                card: card,
                position: index,
                isFavorable: isFavorable,
                advice: advice
            )
        }
    }

    // MARK: - Generate Advice
    private func generateAdvice(question: TimingQuestion, scores: [TimingScore], semanticResult: SemanticResult, tarotResults: [TarotTimingResult]) -> String {
        let category = question.category
        let overallScore = scores.first { $0.dimension == "总体" }?.score ?? 50

        var advice = ""

        // 融入语义分析建议
        if !semanticResult.advice.isEmpty {
            advice = semanticResult.advice
        }

        // 基于评分补充建议
        if overallScore >= 75 {
            advice += "\(category.rawValue)相关事项可积极推进。塔罗显示\(tarotResults.first?.card.nameCN ?? "")能量支持，建议把握时机。"
        } else if overallScore >= 55 {
            advice += "能量良好，但需耐心等待最佳日期。\(tarotResults.last?.advice ?? "")，这将有助于提升成功率。"
        } else {
            advice += "当前时机欠佳，建议等待。塔罗提示需要更多准备时间，建议关注近期最佳日期再行动。"
        }

        return advice
    }

    // MARK: - Score Description
    private func scoreDescription(for score: Int) -> String {
        switch score {
        case 80...100: return "能量充沛，时机绝佳"
        case 70..<80: return "状态良好，可积极行动"
        case 60..<70: return "能量平稳，顺其自然"
        case 50..<60: return "能量较弱，需等待时机"
        case 40..<50: return "状态低迷，不宜冒进"
        default: return "能量较弱，建议暂缓"
        }
    }
}