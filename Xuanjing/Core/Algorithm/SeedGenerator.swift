import Foundation

// MARK: - Seed Generator
///每日固定种子算法，确保同一用户同一天的选牌和能量值结果一致
final class SeedGenerator {
    private let birthday: Date
    private let mbti: String?
    private let overrideZodiac: Zodiac?
    private let overrideMBTI: MBTIType?

    init(birthday: Date, mbti: String?, overrideZodiac: Zodiac? = nil, overrideMBTI: MBTIType? = nil) {
        self.birthday = birthday
        self.mbti = mbti
        self.overrideZodiac = overrideZodiac
        self.overrideMBTI = overrideMBTI
    }

    /// 用户星座（优先使用override，否则从生日计算）
    var zodiac: Zodiac {
        overrideZodiac ?? Zodiac.from(date: birthday)
    }

    /// 用户MBTI类型（优先使用override）
    var mbtiType: MBTIType? {
        overrideMBTI ?? (mbti != nil ? MBTIType.from(id: mbti!) : nil)
    }

    /// 生成今日种子值
    var todaySeed: Int {
        generateSeed(for: Date())
    }

    /// 根据日期生成种子值
    func generateSeed(for date: Date) -> Int {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        let dateString = dateFormatter.string(from: date)

        let birthdayString = dateFormatter.string(from: birthday)
        let mbtiString = mbti ?? "unknown"

        let combined = "\(birthdayString)_\(mbtiString)_\(dateString)"
        return abs(combined.hashValue)
    }

    /// 生成随机数（使用线性同余生成器）
    func randomInRange(_ range: ClosedRange<Int>, seed: Int? = nil) -> Int {
        let actualSeed = seed ?? todaySeed
        var state = actualSeed

        // LCG算法 (使用 &+ 和 &* 避免溢出)
        func lcg(_ state: Int) -> Int {
            let a = 1103515245
            let c = 12345
            let m = 1 << 31
            return (a &* state &+ c) % m
        }

        state = lcg(state)
        let randomValue = Int(state) & 0x7FFFFFFF
        let count = range.upperBound - range.lowerBound + 1
        return range.lowerBound + (randomValue % count)
    }

    /// 牌池选项
    enum CardPool {
        case majorOnly      // 仅大阿尔卡纳（22张）
        case minorOnly      // 仅小阿尔卡纳（56张）
        case all           // 全部78张
    }

    /// 选取3张今日意象牌
    func selectTodayCards(from pool: CardPool = .majorOnly) -> [TarotCard] {
        var cards: [TarotCard] = []
        let availableCards: [TarotCard]

        switch pool {
        case .majorOnly:
            availableCards = TarotCard.majorArcanaCards
        case .minorOnly:
            availableCards = TarotCard.minorArcanaCards
        case .all:
            availableCards = TarotCard.allCards
        }

        var currentSeed = todaySeed

        // 从牌池中随机选择3张（不重复）
        while cards.count < 3 {
            let index = randomInRange(0...availableCards.count - 1, seed: currentSeed)
            cards.append(availableCards[index])
            var filtered = availableCards
            filtered.remove(at: index)
            currentSeed = abs(currentSeed &* 1103515245 &+ 12345)
        }

        return cards
    }

    /// 生成能量值
    func generateEnergy(cards: [TarotCard]) -> EnergyValue {
        var totalWeight = 0
        for card in cards {
            totalWeight += card.energyWeight
        }

        let seed = todaySeed
        //基础能量值 55-95
        let baseEnergy = randomInRange(55...95, seed: seed)

        //三个子维度50-95
        let loveEnergy = randomInRange(50...95, seed: abs(seed &* 2 &+ 1))
        let careerEnergy = randomInRange(50...95, seed: abs(seed &* 3 &+ 2))
        let growthEnergy = randomInRange(50...95, seed: abs(seed &* 5 &+ 3))

        return EnergyValue(
            total: baseEnergy,
            love: loveEnergy,
            career: careerEnergy,
            growth: growthEnergy
        )
    }

    ///选取行动建议
    func selectActions(for cards: [TarotCard], energy: EnergyValue) -> [String] {
        var actions: [String] = []
        var seed = todaySeed

        for (index, card) in cards.enumerated() {
            let actionCategory: [String]
            switch index {
            case 0: actionCategory = card.loveActions ?? ["今天关注内心的情感需求", "感受当下的情绪流动", "倾听你真实的感受"]
            case 1: actionCategory = card.careerActions ?? ["今天专注于手头的任务", "保持专注和高效", "思考如何提升工作质量"]
            case 2: actionCategory = card.growthActions ?? ["今天尝试新的思考方式", "回顾今天的收获", "为明天做准备"]
            default: actionCategory = card.growthActions ?? ["今天尝试新的思考方式", "回顾今天的收获", "为明天做准备"]
            }

            let actionIndex = randomInRange(0...(actionCategory.count - 1), seed: abs(seed &* (index + 1)))
            actions.append(actionCategory[actionIndex])
            seed = abs(seed &* 7 &+ 11)
        }

        return actions
    }

    /// 生成三张牌的组合洞察
    func generateCombinationInsight(cards: [TarotCard]) -> String {
        guard cards.count == 3 else { return "" }

        let pastCard = cards[0]
        let presentCard = cards[1]
        let futureCard = cards[2]

        // 分析元素组合
        let elements = [pastCard.element, presentCard.element, futureCard.element].compactMap { $0 }
        let uniqueElements = Set(elements)

        // 分析关键词重叠
        let allKeywords = pastCard.keywords + presentCard.keywords + futureCard.keywords
        var keywordCount: [String: Int] = [:]
        for keyword in allKeywords {
            keywordCount[keyword, default: 0] += 1
        }
        let sharedKeywords = keywordCount.filter { $0.value > 1 }.map { $0.key }

        // 生成叙事
        var insights: [String] = []

        // 1. 整体主题
        if !sharedKeywords.isEmpty {
            insights.append("这三张牌以「\(sharedKeywords.joined(separator: "」「"))」为核心主题形成一条连贯的成长路径。")
        }

        // 2. 能量流动解读
        if uniqueElements.count == 1 {
            insights.append("统一的\(elements.first ?? "能量")元素能量贯穿你的过去、现在与未来，带来和谐与一致的发展动力。")
        } else if uniqueElements.count == 3 {
            insights.append("从\(elements.joined(separator: "到"))的能量转化，暗示着你正在经历一场全面的转变与整合。")
        } else {
            insights.append("不同元素的交织呼应着你多元化的内在需求，平衡是当下的关键课题。")
        }

        // 3. 时间线叙事
        insights.append("\(pastCard.nameCN)带来的经验正在当下转化为智慧，并引导你朝向\(futureCard.nameCN)的可能性迈进。")

        // 4. 内在联系
        let pastEnergy = pastCard.energyWeight
        let presentEnergy = presentCard.energyWeight
        let futureEnergy = futureCard.energyWeight

        if futureEnergy > pastEnergy && futureEnergy > presentEnergy {
            insights.append("未来牌的高能量值预示着更大的释放与突破，值得期待。")
        } else if presentEnergy < pastEnergy {
            insights.append("当下的能量稍显沉淀，这可能是整合过往、蓄势待发的时刻。")
        } else {
            insights.append("三张牌能量相对均衡，暗示着一条稳定而持续的成长之路。")
        }

        return insights.joined(separator: "\n")
    }

    /// 生成位置洞察
    func generatePositionInsights(cards: [TarotCard], positions: [DailyReading.CardPosition]) -> [String] {
        guard cards.count == 3 && positions.count == 3 else { return [] }

        var insights: [String] = []

        for (index, card) in cards.enumerated() {
            let position = positions[index]
            var insight = ""

            switch position {
            case .past:
                insight = "「\(card.nameCN)」落在回顾位：\(position.description)——\(position.guidance)。这张牌提醒你从\(card.nameEN)的经历中汲取教训，那些已经形成的模式正在影响你的当下选择。"
            case .present:
                insight = "「\(card.nameCN)」落在当下位：\(position.description)。它邀请你全然拥抱此刻的能量，让\(card.nameEN)的智慧指引你眼前的行动，不评判、不抗拒。"
            case .future:
                insight = "「\(card.nameCN)」落在展望位：\(position.description)。这预示着\(card.nameEN)的能量即将在你生命中显现，带着期待与意图去迎接它，让它成为你努力的方向。"
            }

            insights.append(insight)
        }

        return insights
    }

    /// 生成个性化命运叙事（方案D）
    /// - Parameters:
    ///   - cards: 三张塔罗牌
    ///   - zodiac: 用户星座
    ///   - mbti: 用户MBTI类型（可选）
    ///   - category: 当前维度（情感/事业/成长）
    /// - Returns: 300-700字的个性化叙事
    func generatePersonalizedNarrative(cards: [TarotCard], zodiac: Zodiac, mbti: MBTIType?, category: InsightCategory) -> String {
        guard cards.count == 3 else { return "" }

        let cardIndex: Int
        switch category {
        case .love: cardIndex = 0
        case .career: cardIndex = 1
        case .growth: cardIndex = 2
        }

        let mainCard = cards[cardIndex]
        let pastCard = cards[0]
        let futureCard = cards[2]

        // 星座元素映射
        let zodiacElementMap = ["火": "火", "土": "土", "风": "风", "水": "水"]
        let cardElement = mainCard.element ?? ""
        let zodiacElement = zodiac.element

        // MBTI认知风格简述
        let mbtiLens: String
        if let mbti = mbti {
            let lensMap: [String: String] = [
                "INTJ": "战略眼光审视全局",
                "INTP": "逻辑框架解读因果",
                "ENTJ": "目标导向驱动行动",
                "ENTP": "可能性中寻找连接",
                "INFJ": "价值观滤镜深度共情",
                "INFP": "理想主义解读意义",
                "ENFJ": "人际视角关注成长",
                "ENFP": "灵感联想关联创意",
                "ISTJ": "务实基于历史经验",
                "ISFJ": "守护基于责任担当",
                "ESTJ": "组织基于效率优先",
                "ESFJ": "关怀基于关系维护",
                "ISTP": "分析基于实际效果",
                "ISFP": "感受基于当下体验",
                "ESTP": "行动基于即时反馈",
                "ESFP": "体验基于生活热情"
            ]
            mbtiLens = lensMap[mbti.id] ?? "独特视角解读"
        } else {
            mbtiLens = "直觉感受解读"
        }

        // 元素共鸣分析（融合星座/MBTI特质）
        let elementHarmony: String
        let elementsMatch = zodiacElement == cardElement

        // MBTI特质关键词（用于增强叙事）
        let mbtiTraitEnhancement: String
        if let mbti = mbti {
            switch mbti.group {
            case "NT":
                mbtiTraitEnhancement = "你善于构建系统性框架的思维优势正在配合这股能量"
            case "NF":
                mbtiTraitEnhancement = "你深度共情与寻找意义的本能与牌面主题产生共鸣"
            case "ST":
                mbtiTraitEnhancement = "你务实的处事方式让这份能量落地生根"
            case "SP":
                mbtiTraitEnhancement = "你活在当下的态度与牌面能量自然契合"
            default:
                mbtiTraitEnhancement = ""
            }
        } else {
            mbtiTraitEnhancement = ""
        }

        if elementsMatch {
            elementHarmony = "你的\(zodiacElement)元素本质与「\(mainCard.nameCN)」的\(cardElement)元素完美共鸣。\(mbtiTraitEnhancement)。这份和谐让你今天做事格外顺手。"
        } else {
            let elementTransitions: [String: String] = [
                "火-风": "火与风的结合带来行动力与沟通力的双重加持。\(mbtiTraitEnhancement)。",
                "火-土": "火的热情与土的稳健相遇，需要你找到平衡点。\(mbtiTraitEnhancement)。",
                "火-水": "火的推动与水的流动碰撞，可能带来情感的深刻体验。\(mbtiTraitEnhancement)。",
                "土-火": "土的积累等待火的点燃，蓄势待发。\(mbtiTraitEnhancement)。",
                "土-风": "土的实在与风的灵活并置，思考与行动需要协调。\(mbtiTraitEnhancement)。",
                "土-水": "土的沉稳与水的深邃交汇，可能有深层的情感觉察。\(mbtiTraitEnhancement)。",
                "风-火": "风的自由与火的热情共振，创意与行动力高涨。\(mbtiTraitEnhancement)。",
                "风-土": "风的快速与土的缓慢形成对比，需要耐心等待时机。\(mbtiTraitEnhancement)。",
                "风-水": "风的灵动与水的包容结合，直觉与情感更加敏锐。\(mbtiTraitEnhancement)。",
                "水-火": "水的情感与火的热情交融，可能有意外的情绪波动。\(mbtiTraitEnhancement)。",
                "水-土": "水的流动与土的静止对抗，需要寻找情感的出口。\(mbtiTraitEnhancement)。",
                "水-风": "水的深沉与风的轻快转换，理性与感性平衡。\(mbtiTraitEnhancement)。"
            ]
            let key = "\(zodiacElement)-\(cardElement)"
            elementHarmony = elementTransitions[key] ?? "你的\(zodiacElement)元素与「\(mainCard.nameCN)」的\(cardElement)元素形成独特组合。\(mbtiTraitEnhancement)。"
        }

        // 位置主题句
        let positionTheme: String
        switch category {
        case .love:
            positionTheme = "在情感领域，「\(mainCard.nameCN)」正在诉说关于爱与连接的主题"
        case .career:
            positionTheme = "在事业方向，「\(mainCard.nameCN)」指向目标与成就的道路"
        case .growth:
            positionTheme = "在成长旅程，「\(mainCard.nameCN)」邀请你探索内在的智慧"
        }

        // 构建叙事
        var narrative = ""
        let cardSymbol = mainCard.symbol ?? mainCard.nameCN

        // 第一段：开场（关于今天的主题）
        if cardIndex == 1 {
            // 当下位置的牌
            narrative += "今天，\(cardSymbol)「\(mainCard.nameCN)」出现在你面前。「\(mainCard.nameCN)」牌在你的生命中代表着「\(mainCard.uprightMeaning.prefix(15))」的力量。\n\n"
        } else if cardIndex == 0 {
            // 回顾位
            narrative += "在回望中，\(cardSymbol)「\(mainCard.nameCN)」浮现。「\(pastCard.nameCN)」的经验正在转化为当下的智慧，提醒你过去的哪些模式值得保留。\n\n"
        } else {
            // 展望位
            narrative += "向前看，\(cardSymbol)「\(mainCard.nameCN)」在前方等候。「\(futureCard.nameCN)」的能量预示着变化正在酝酿，带着期待迎接它。\n\n"
        }

        // 第二段：元素共鸣（融合星座/MBTI特质）
        narrative += elementHarmony
        narrative += "\n\n"

        // 第三段：核心主题
        narrative += "\(positionTheme)。这不仅是巧合——是你的\(zodiacElement)元素特质与塔罗智慧共同编织的信号。"

        // 第四段：行动召唤
        let actionCall: String
        switch cardIndex {
        case 0:
            actionCall = "今天，带着这份关于爱的智慧去行动。"
        case 1:
            actionCall = "今天，让这个事业方向的指引照亮你的选择。"
        default:
            actionCall = "今天，拥抱这份成长能量，让改变自然发生。"
        }
        narrative += " \(actionCall)"

        return narrative
    }

    /// 生成完整今日洞察
    /// - Parameter selectedCards: 用户选择的牌，如果为nil则随机生成
    func generateTodayReading(selectedCards: [TarotCard]? = nil) -> DailyReading {
        let cards = selectedCards ?? selectTodayCards()
        let energy = generateEnergy(cards: cards)
        let actions = selectActions(for: cards, energy: energy)

        let positions: [DailyReading.CardPosition] = [.past, .present, .future]

        // 生成洞察文本
        var insights: [String] = []
        for card in cards {
            insights.append(card.uprightMeaning)
        }

        // 生成组合洞察和位置洞察
        let combinationInsight = generateCombinationInsight(cards: cards)
        let positionInsights = generatePositionInsights(cards: cards, positions: positions)

        // 生成三个维度的个性化叙事
        let loveNarrative = generatePersonalizedNarrative(cards: cards, zodiac: zodiac, mbti: mbtiType, category: .love)
        let careerNarrative = generatePersonalizedNarrative(cards: cards, zodiac: zodiac, mbti: mbtiType, category: .career)
        let growthNarrative = generatePersonalizedNarrative(cards: cards, zodiac: zodiac, mbti: mbtiType, category: .growth)
        let personalizedNarratives = [loveNarrative, careerNarrative, growthNarrative]

        return DailyReading(
            id: UUID(),
            date: Date(),
            cards: cards,
            positions: positions,
            energy: energy,
            actions: actions,
            insights: insights,
            combinationInsight: combinationInsight,
            positionInsights: positionInsights,
            personalizedNarratives: personalizedNarratives
        )
    }

    /// 检查是否为同一天
    static func isSameDay(_ date1: Date, _ date2: Date) -> Bool {
        let calendar = Calendar.current
        return calendar.isDate(date1, inSameDayAs: date2)
    }

    /// 获取今日日期字符串
    static func todayString() -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        return dateFormatter.string(from: Date())
    }
}