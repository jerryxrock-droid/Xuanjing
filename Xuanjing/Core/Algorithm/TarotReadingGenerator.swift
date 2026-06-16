import Foundation

// MARK: - Tarot Reading Generator
/// 塔罗翻牌解读生成器
/// 架构：Card Truth (50%) + Zodiac+MBTI (35%) + Position (15%)
/// 核心：牌是骨骼，Zodiac/MBTI是血肉
final class TarotReadingGenerator {

    // MARK: - Properties

    let cards: [TarotCard]
    let positions: [DailyReading.CardPosition]
    let zodiac: Zodiac
    let mbti: MBTIType?
    let seed: Int

    // MARK: - Init

    init(cards: [TarotCard], positions: [DailyReading.CardPosition], zodiac: Zodiac, mbti: MBTIType?, birthday: Date, date: Date) {
        self.cards = cards
        self.positions = positions
        self.zodiac = zodiac
        self.mbti = mbti

        // 生成融入牌ID的seed（保证同一天同一三张牌结果一致）
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        let dateString = dateFormatter.string(from: date)
        let birthdayString = dateFormatter.string(from: birthday)
        let cardIdString = cards.map { String($0.id) }.joined(separator: "-")
        let mbtiString = mbti?.id ?? "unknown"
        let combined = "\(birthdayString)_\(mbtiString)_\(dateString)_\(cardIdString)"
        self.seed = abs(combined.hashValue)
    }

    // MARK: - Layer 1: Card Truth (50%)

    /// 从牌本身提取核心含义（不经过任何中介）
    struct CardCoreMeaning {
        let nameCN: String
        let nameEN: String
        let element: String?
        let keywords: [String]
        let uprightMeaning: String
        let symbol: String?
        let energyWeight: Int
    }

    func extractCardCoreMeaning(_ card: TarotCard) -> CardCoreMeaning {
        CardCoreMeaning(
            nameCN: card.nameCN,
            nameEN: card.nameEN,
            element: card.element,
            keywords: card.keywords,
            uprightMeaning: card.uprightMeaning,
            symbol: card.symbol,
            energyWeight: card.energyWeight
        )
    }

    // MARK: - Layer 2: Zodiac + MBTI Integration (35%)

    /// 牌+星座的融合解读
    func applyZodiacIntegration(to card: TarotCard, position: DailyReading.CardPosition) -> ZodiacIntegratedInsight {
        let cardMeaning = extractCardCoreMeaning(card)
        let elementRelation = zodiac.elementRelation(with: card.element)
        let elementModulation = zodiac.elementModulation

        // 星座特质的解读角度
        let narrativeTrait = zodiac.narrativeTrait

        // 位置决定维度
        let dimensionInsight: String
        switch position {
        case .past:
            dimensionInsight = zodiac.generateGrowthInsight(for: card)
        case .present:
            dimensionInsight = zodiac.generateLoveInsight(for: card)
        case .future:
            dimensionInsight = zodiac.generateCareerInsight(for: card)
        }

        return ZodiacIntegratedInsight(
            cardMeaning: cardMeaning,
            elementRelation: elementRelation,
            narrativeTrait: narrativeTrait,
            dimensionInsight: dimensionInsight,
            elementModulation: elementModulation
        )
    }

    struct ZodiacIntegratedInsight {
        let cardMeaning: CardCoreMeaning
        let elementRelation: Zodiac.ElementRelation
        let narrativeTrait: String
        let dimensionInsight: String
        let elementModulation: Zodiac.ElementModulation
    }

    /// MBTI调制后的叙事
    func applyMBTIModulation(to insight: ZodiacIntegratedInsight, position: DailyReading.CardPosition, actualCard: TarotCard) -> FullModulatedInsight {
        guard let mbti = mbti else {
            return FullModulatedInsight(
                zodiacInsight: insight,
                mbtiInsight: nil,
                narrativeTone: .grounded,
                actionAdvice: generateActionAdviceFromCard(insight.cardMeaning, position: position)
            )
        }

        let narrativeTone = mbti.narrativeTone
        let cognitiveFramework = mbti.cognitiveFramework
        let actionAdvice = mbti.generateActionAdvice(for: actualCard, dimension: dimensionForPosition(position))

        return FullModulatedInsight(
            zodiacInsight: insight,
            mbtiInsight: MBTIIntegratedInsight(
                narrativeTone: narrativeTone,
                cognitiveFramework: cognitiveFramework,
                energyStyle: mbti.energyDescriptionStyle
            ),
            narrativeTone: narrativeTone,
            actionAdvice: actionAdvice
        )
    }

    struct FullModulatedInsight {
        let zodiacInsight: ZodiacIntegratedInsight
        let mbtiInsight: MBTIIntegratedInsight?
        let narrativeTone: MBTIType.NarrativeTone
        let actionAdvice: String
    }

    struct MBTIIntegratedInsight {
        let narrativeTone: MBTIType.NarrativeTone
        let cognitiveFramework: String
        let energyStyle: String
    }

    private func dimensionForPosition(_ position: DailyReading.CardPosition) -> InsightCategory {
        switch position {
        case .past: return .growth
        case .present: return .love
        case .future: return .career
        }
    }

    // MARK: - Layer 3: Position Context (15%)

    /// 位置赋予牌的维度
    func getPositionContext(card: TarotCard, position: DailyReading.CardPosition) -> String {
        let cardMeaning = extractCardCoreMeaning(card)

        switch position {
        case .past:
            let keyword = cardMeaning.keywords.first ?? String(cardMeaning.uprightMeaning.prefix(5))
            return """
            【回顾位】
            「\(cardMeaning.nameCN)」落在回顾位，代表一个已经过去的课题。

            它指向：\(cardMeaning.uprightMeaning)

            这个过去的能量正在被整合，成为你现在做决定的底层参照。那些关于「\(keyword)」的经历正在被消化吸收。
            """

        case .present:
            let keyword = cardMeaning.keywords.first ?? String(cardMeaning.uprightMeaning.prefix(5))
            let elem = cardMeaning.element ?? "这张牌"
            return """
            【当下位】
            「\(cardMeaning.nameCN)」落在当下位，代表你此刻最核心的能量。

            它的主题：\(cardMeaning.uprightMeaning)

            \(elem)的元素能量正在你的生命中显化。邀请你全然体验它带来的礼物——关于「\(keyword)」的课题正在当下展开。
            """

        case .future:
            let keyword = cardMeaning.keywords.first ?? String(cardMeaning.uprightMeaning.prefix(5))
            return """
            【展望位】
            「\(cardMeaning.nameCN)」落在展望位，预示一个可能的未来方向。

            它的可能：\(cardMeaning.uprightMeaning)

            这不是必然，而是潜在的未来。关于「\(keyword)」的可能性正在前方等候。带着意图去迎接，它就更可能成为现实。
            """
        }
    }

    // MARK: - 组合分析

    /// 牌与牌之间的互动分析
    func generateCrossCardNarrative() -> String {
        let past = cards[0], present = cards[1], future = cards[2]

        var narrative = "【三牌组合解读】\n\n"

        // 1. 元素分析
        let elements = [past.element, present.element, future.element].compactMap { $0 }
        let uniqueElements = Set(elements)

        if uniqueElements.count == 1 {
            let element = elements.first ?? ""
            narrative += "◆ 元素和谐：\(element)元素贯穿三张牌\n"
            narrative += "「\(past.nameCN)」的初始能量，流经「\(present.nameCN)」的当下转化，导向「\(future.nameCN)」的最终方向。这是高度一致的能量流动，暗示你当前的道路清晰而专注。\n\n"
        } else if uniqueElements.count == 3 {
            let elementSeq = elements.joined(separator: " → ")
            narrative += "◆ 元素转化：\(elementSeq)\n"
            narrative += "从「\(past.nameCN)」到「\(present.nameCN)」再到「\(future.nameCN)」——这是一条完整的元素转化之路。你正在经历从「\(past.element ?? "")」状态向「\(future.element ?? "")」状态的蜕变。\n\n"
        } else {
            let elemList = Array(uniqueElements).joined(separator: "与")
            narrative += "◆ 元素交汇：\(elemList)\n"
            narrative += "「\(present.nameCN)」作为当下牌，扮演着多元能量调停者的角色。不同元素的对话正在你的内在发生，需要找到平衡点。\n\n"
        }

        // 2. 关键词重叠分析
        let allKeywords = past.keywords + present.keywords + future.keywords
        var keywordCount: [String: Int] = [:]
        for keyword in allKeywords {
            keywordCount[keyword, default: 0] += 1
        }
        let overlaps = keywordCount.filter { $0.value > 1 }.map { $0.key }

        if !overlaps.isEmpty {
            narrative += "◆ 贯穿主题：「\(overlaps.joined(separator: "」「"))」\n"
            narrative += "这三个关键词贯穿三张牌，是你当前人生课题的核心。\n\n"
        }

        // 3. 时间线叙事
        narrative += "◆ 成长弧线\n"
        narrative += "从「\(past.nameCN)」的起点出发，你正在「\(present.nameCN)」中经历核心考验，而「\(future.nameCN)」指向一个可能的突破方向。这三张牌形成了一个完整的成长叙事。"

        return narrative
    }

    // MARK: - 能量值生成

    /// 生成个性化能量值（牌+星座+MBTI三重调制）
    func generateEnergy() -> EnergyValue {
        // 基础：牌的能量权重
        let cardEnergySum = cards.reduce(0) { $0 + $1.energyWeight }

        // 位置权重：现在位最重要
        let pastBoost = Double(cards[0].energyWeight) * 0.2
        let presentBoost = Double(cards[1].energyWeight) * 0.5
        let futureBoost = Double(cards[2].energyWeight) * 0.3

        // 星座修正
        let zodiacModifier = zodiac.energyModifier

        // MBTI修正
        let mbtiModifier = mbti?.energyModifier ?? 0

        // MBTI与星座协同
        let harmonyBonus = mbti?.harmonyLevel(with: zodiac) ?? 0

        // 综合计算
        let baseTotal = cardEnergySum + Int(pastBoost + presentBoost + futureBoost)
        let multiplier = 1.0 + zodiacModifier + mbtiModifier + harmonyBonus
        let totalEnergy = clamp(Int(Double(baseTotal) * multiplier), 40, 100)

        // 三维度能量
        let loveEnergy = calculateDimensionEnergy(.love, baseEnergy: baseTotal)
        let careerEnergy = calculateDimensionEnergy(.career, baseEnergy: baseTotal)
        let growthEnergy = calculateDimensionEnergy(.growth, baseEnergy: baseTotal)

        return EnergyValue(
            total: totalEnergy,
            love: loveEnergy,
            career: careerEnergy,
            growth: growthEnergy
        )
    }

    private func calculateDimensionEnergy(_ dimension: InsightCategory, baseEnergy: Int) -> Int {
        let dimensionCard: TarotCard
        let dimensionWeight: Double

        switch dimension {
        case .love:
            dimensionCard = cards[1]  // 现在位主导情感
            dimensionWeight = 0.5
        case .career:
            dimensionCard = cards[2]  // 未来位主导事业
            dimensionWeight = 0.5
        case .growth:
            dimensionCard = cards[0]  // 回顾位主导成长
            dimensionWeight = 0.5
        }

        let cardComponent = Double(dimensionCard.energyWeight) * dimensionWeight
        let baseComponent = Double(baseEnergy) * (1 - dimensionWeight)
        let combined = Int(cardComponent + baseComponent)

        let zodiacMod = zodiac.energyModifier
        let mbtiMod = mbti?.energyModifier ?? 0

        return clamp(Int(Double(combined) * (1.0 + zodiacMod + mbtiMod)), 40, 100)
    }

    // MARK: - 最终解读生成

    /// 生成完整的个性化叙事
    func generatePersonalizedNarrative(for dimension: InsightCategory) -> String {
        let cardIndex: Int
        switch dimension {
        case .love: cardIndex = 1   // 现在位
        case .career: cardIndex = 2 // 未来位
        case .growth: cardIndex = 0 // 回顾位
        }

        let mainCard = cards[cardIndex]
        let position = positions[cardIndex]

        // Layer 1: Card Truth
        let cardMeaning = extractCardCoreMeaning(mainCard)

        // Layer 2: Zodiac Integration
        let zodiacInsight = applyZodiacIntegration(to: mainCard, position: position)

        // Layer 3: MBTI Modulation
        let fullInsight = applyMBTIModulation(to: zodiacInsight, position: position, actualCard: mainCard)

        // 组装叙事
        var narrative = ""

        // 开场：牌+位置
        narrative += "【\(cardMeaning.nameCN)·\(position.rawValue)位】\n\n"

        // 牌的核心含义（50%）
        narrative += "「\(cardMeaning.nameCN)」代表着「\(String(cardMeaning.uprightMeaning.prefix(20)))」的力量。\n\n"

        // 星座解读（35%）
        narrative += zodiacInsight.dimensionInsight + "\n\n"

        // 位置上下文（15%）
        narrative += getPositionContext(card: mainCard, position: position) + "\n\n"

        // MBTI行动建议
        narrative += "【行动建议】\n"
        narrative += fullInsight.actionAdvice

        return narrative
    }

    /// 生成行动建议（从牌本身提取）
    private func generateActionAdviceFromCard(_ card: CardCoreMeaning, position: DailyReading.CardPosition) -> String {
        let keyword = card.keywords.first ?? String(card.uprightMeaning.prefix(5))

        switch position {
        case .past:
            return "今天，回顾「\(card.nameCN)」的课题。花时间反思过去关于「\(keyword)」的经历，从中提取智慧。"
        case .present:
            return "今天，拥抱「\(card.nameCN)」的能量。在当下践行它关于「\(keyword)」的教诲。"
        case .future:
            return "今天，为「\(card.nameCN)」预示的可能性做准备。带着意图朝着「\(keyword)」的方向前进。"
        }
    }

    // MARK: - 完整解读生成

    /// 生成完整的今日解读
    func generateReading() -> DailyReading {
        // 行动建议：从每张牌的关键词中提取
        let actions = cards.enumerated().map { index, card -> String in
            let position = positions[index]
            let keyword = card.keywords.first ?? String(card.uprightMeaning.prefix(5))

            switch position {
            case .past:
                return "回顾「\(card.nameCN)」：关于「\(keyword)」的过去经验正在指引你"
            case .present:
                return "拥抱「\(card.nameCN)」：关于「\(keyword)」的当下能量正在显化"
            case .future:
                return "期待「\(card.nameCN)」：关于「\(keyword)」的可能性正在前方等候"
            }
        }

        // 单牌洞察
        let insights = cards.map { card in
            card.uprightMeaning
        }

        // 组合洞察
        let combinationInsight = generateCrossCardNarrative()

        // 位置洞察
        let positionInsights = cards.enumerated().map { index, card in
            let position = positions[index]
            let zodiacInsight = applyZodiacIntegration(to: card, position: position)
            return "「\(card.nameCN)」落在\(position.rawValue)位：\(zodiacInsight.dimensionInsight)"
        }

        // 三个维度的个性化叙事
        let loveNarrative = generatePersonalizedNarrative(for: .love)
        let careerNarrative = generatePersonalizedNarrative(for: .career)
        let growthNarrative = generatePersonalizedNarrative(for: .growth)
        let personalizedNarratives = [loveNarrative, careerNarrative, growthNarrative]

        return DailyReading(
            id: UUID(),
            date: Date(),
            cards: cards,
            positions: positions,
            energy: generateEnergy(),
            actions: actions,
            insights: insights,
            combinationInsight: combinationInsight,
            positionInsights: positionInsights,
            personalizedNarratives: personalizedNarratives
        )
    }

    // MARK: - Helper

    private func clamp(_ value: Int, _ minVal: Int, _ maxVal: Int) -> Int {
        Swift.min(maxVal, Swift.max(minVal, value))
    }
}
