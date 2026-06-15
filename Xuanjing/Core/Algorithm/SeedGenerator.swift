import Foundation

// MARK: - Seed Generator
///每日固定种子算法，确保同一用户同一天的选牌和能量值结果一致
final class SeedGenerator {
    private let birthday: Date
    private let mbti: String?

    init(birthday: Date, mbti: String?) {
        self.birthday = birthday
        self.mbti = mbti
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

    /// 生成完整今日洞察
    func generateTodayReading() -> DailyReading {
        let cards = selectTodayCards()
        let energy = generateEnergy(cards: cards)
        let actions = selectActions(for: cards, energy: energy)

        let positions: [DailyReading.CardPosition] = [.past, .present, .future]

        // 生成洞察文本
        var insights: [String] = []
        for card in cards {
            insights.append(card.uprightMeaning)
        }

        return DailyReading(
            id: UUID(),
            date: Date(),
            cards: cards,
            positions: positions,
            energy: energy,
            actions: actions,
            insights: insights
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