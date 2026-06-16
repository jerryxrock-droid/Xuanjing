import Foundation

// MARK: - Zodiac Modulation
/// 星座对塔罗解读的深度影响
/// 同一张牌，不同星座，解读「角度」和「落地方式」不同
extension Zodiac {

    // MARK: - 元素关系计算

    enum ElementRelation {
        case harmonious    // 同元素：和谐共振
        case complementary // 相生：水土/火风 → 互助
        case tension       // 对冲：火水/土风 → 张力
        case neutral       // 中性

        var description: String {
            switch self {
            case .harmonious: return "和谐共振"
            case .complementary: return "相生互助"
            case .tension: return "需要平衡"
            case .neutral: return "中性互动"
            }
        }
    }

    /// 计算牌元素与星座元素的关系
    func elementRelation(with cardElement: String?) -> ElementRelation {
        guard let cardElement = cardElement else { return .neutral }
        let zElement = self.element

        if zElement == cardElement {
            return .harmonious
        }

        // 相生关系
        let complementaryPairs: [(String, String)] = [
            ("火", "土"), ("土", "风"), ("风", "火"),
            ("水", "火"), ("火", "风"), ("风", "土"),
            ("水", "土"), ("土", "水"), ("风", "水")
        ]

        if complementaryPairs.contains(where: { ($0.0 == zElement && $0.1 == cardElement) ||
                                                  ($0.1 == zElement && $0.0 == cardElement) }) {
            return .complementary
        }

        // 对冲关系
        let tensionPairs: [(String, String)] = [
            ("火", "水"), ("水", "火"),
            ("土", "风"), ("风", "土")
        ]

        if tensionPairs.contains(where: { ($0.0 == zElement && $0.1 == cardElement) ||
                                            ($0.1 == zElement && $0.0 == cardElement) }) {
            return .tension
        }

        return .neutral
    }

    // MARK: - 元素能量调制

    struct ElementModulation {
        let actionOrientation: String    // 行动导向描述
        let energyDescription: String    // 能量描述方式
        let recommendationStyle: String   // 建议风格
    }

    /// 获取星座的元素调制特性
    var elementModulation: ElementModulation {
        switch element {
        case "火":
            return ElementModulation(
                actionOrientation: "直接行动、果断决策",
                energyDescription: "充沛、热烈、向外扩散",
                recommendationStyle: "鼓励立即行动、冲锋陷阵"
            )
        case "土":
            return ElementModulation(
                actionOrientation: "稳健落地、务实推进",
                energyDescription: "稳定、持久、向内沉淀",
                recommendationStyle: "建议踏实执行、循序渐进"
            )
        case "风":
            return ElementModulation(
                actionOrientation: "思考先行、灵活应变",
                energyDescription: "轻盈、流动、扩散传播",
                recommendationStyle: "鼓励多元视角、沟通交流"
            )
        case "水":
            return ElementModulation(
                actionOrientation: "感受先行、直觉引领",
                energyDescription: "深邃、流动、向内渗透",
                recommendationStyle: "建议静心感受、倾听内心"
            )
        default:
            return ElementModulation(
                actionOrientation: "平衡发展",
                energyDescription: "中和、平衡",
                recommendationStyle: "建议全面考虑"
            )
        }
    }

    // MARK: - 解读滤镜（影响解读角度）

    /// 星座特质的「叙事滤镜」→ 影响解读措辞
    var narrativeTrait: String {
        switch nameCN {
        case "白羊座":
            return "直接而有力地"
        case "金牛座":
            return "稳健而持久地"
        case "双子座":
            return "灵活而好奇地"
        case "巨蟹座":
            return "温柔而深刻地"
        case "狮子座":
            return "自信而热情地"
        case "处女座":
            return "审慎而精致地"
        case "天秤座":
            return "和谐而平衡地"
        case "天蝎座":
            return "彻底而转化地"
        case "射手座":
            return "开放而探索地"
        case "摩羯座":
            return "务实而坚毅地"
        case "水瓶座":
            return "独特而前瞻地"
        case "双鱼座":
            return "直觉而感应地"
        default:
            return "自然地"
        }
    }

    // MARK: - 深度解读生成

    /// 生成爱情维度的星座解读
    func generateLoveInsight(for card: TarotCard) -> String {
        let elementRel = elementRelation(with: card.element)
        let modulation = elementModulation

        // 牌的核心爱情主题
        let cardLoveTheme = deriveLoveTheme(from: card)

        switch element {
        case "火":
            return "你的火象特质让你以\(modulation.actionOrientation)的方式去体验感情。「\(card.nameCN)」在爱情领域的课题是\(cardLoveTheme)。\(modulation.recommendationStyle)，不要犹豫。"
        case "土":
            return "你的土象本质让你在感情中追求稳定与安全感。「\(card.nameCN)」在爱情领域的课题是\(cardLoveTheme)。\(modulation.recommendationStyle)，让感情在日常中沉淀。"
        case "风":
            return "你的风象智慧让你善于思考与沟通感情议题。「\(card.nameCN)」在爱情领域的课题是\(cardLoveTheme)。\(modulation.recommendationStyle)，多与伴侣交流感受。"
        case "水":
            return "你的水象敏感让你在感情中体验深刻。「\(card.nameCN)」在爱情领域的课题是\(cardLoveTheme)。\(modulation.recommendationStyle)，给感情留出独处与感受的空间。"
        default:
            return "「\(card.nameCN)」在爱情领域指向：\(cardLoveTheme)。"
        }
    }

    /// 生成事业维度的星座解读
    func generateCareerInsight(for card: TarotCard) -> String {
        let elementRel = elementRelation(with: card.element)
        let modulation = elementModulation

        let cardCareerTheme = deriveCareerTheme(from: card)

        switch element {
        case "火":
            return "你的火象领导力在事业战场上独具优势。「\(card.nameCN)」在事业领域的课题是\(cardCareerTheme)。拿出你的行动力，\(modulation.recommendationStyle)。"
        case "土":
            return "你的土象务实让你在事业中稳步积累。「\(card.nameCN)」在事业领域的课题是\(cardCareerTheme)。\(modulation.recommendationStyle)，用时间换取成果。"
        case "风":
            return "你的风象思维让你在事业中善于把握全局。「\(card.nameCN)」在事业领域的课题是\(cardCareerTheme)。\(modulation.recommendationStyle)，用智慧驱动发展。"
        case "水":
            return "你的水象直觉在事业中是你独特的优势。「\(card.nameCN)」在事业领域的课题是\(cardCareerTheme)。\(modulation.recommendationStyle)，相信你的商业直觉。"
        default:
            return "「\(card.nameCN)」在事业领域指向：\(cardCareerTheme)。"
        }
    }

    /// 生成成长维度的星座解读
    func generateGrowthInsight(for card: TarotCard) -> String {
        let elementRel = elementRelation(with: card.element)
        let modulation = elementModulation

        let cardGrowthTheme = deriveGrowthTheme(from: card)

        switch element {
        case "火":
            return "火象的成长往往来自挑战与突破。「\(card.nameCN)」带来的成长课题是\(cardGrowthTheme)。走出舒适区，\(modulation.recommendationStyle)。"
        case "土":
            return "土象的成长是渐进式的积累。「\(card.nameCN)」带来的成长课题是\(cardGrowthTheme)。耐心耕耘，\(modulation.recommendationStyle)。"
        case "风":
            return "风象的成长来自认知升级。「\(card.nameCN)」带来的成长课题是\(cardGrowthTheme)。保持好奇，\(modulation.recommendationStyle)。"
        case "水":
            return "水象的成长是内在的转化。「\(card.nameCN)」带来的成长课题是\(cardGrowthTheme)。向内探索，\(modulation.recommendationStyle)。"
        default:
            return "「\(card.nameCN)」在成长领域指向：\(cardGrowthTheme)。"
        }
    }

    // MARK: - 从牌推导主题（不预设，基于牌本身象征）

    private func deriveLoveTheme(from card: TarotCard) -> String {
        let keywords = card.keywords.joined()

        // 基于牌的元素推导
        if let element = card.element {
            switch element {
            case "火":
                return "关于热情、主动与爱的勇气"
            case "水":
                return "关于情感流动、深层连接与情绪共鸣"
            case "土":
                return "关于稳定、承诺与物质的安全感"
            case "风":
                return "关于沟通、选择与价值观的契合"
            default:
                break
            }
        }

        // 基于关键词
        if keywords.contains("爱") || keywords.contains("恋") {
            return "关于爱的选择与承诺"
        } else if keywords.contains("绑") || keywords.contains("束") {
            return "关于情感束缚或放手"
        } else if keywords.contains("结") || keywords.contains("合") {
            return "关于关系的整合与和谐"
        } else {
            let keyword = card.keywords.first ?? String(card.uprightMeaning.prefix(5))
            return "关于牌面核心象征「\(keyword)」的情感意义"
        }
    }

    private func deriveCareerTheme(from card: TarotCard) -> String {
        let keywords = card.keywords.joined()

        if keywords.contains("成") || keywords.contains("功") || keywords.contains("胜") {
            return "关于事业突破与成就达成"
        } else if keywords.contains("领") || keywords.contains("导") || keywords.contains("权") {
            return "关于领导力与决策"
        } else if keywords.contains("创") || keywords.contains("造") {
            return "关于创造力与新项目"
        } else if keywords.contains("稳") || keywords.contains("序") {
            return "关于稳定与秩序建立"
        } else {
            let keyword = card.keywords.first ?? String(card.uprightMeaning.prefix(5))
            return "关于牌面核心象征「\(keyword)」的事业意义"
        }
    }

    private func deriveGrowthTheme(from card: TarotCard) -> String {
        let keywords = card.keywords.joined()

        if keywords.contains("结束") || keywords.contains("新生") || keywords.contains("转型") {
            return "关于放下旧我、迎接新生"
        } else if keywords.contains("智") || keywords.contains("内省") {
            return "关于内在智慧与自我认知"
        } else if keywords.contains("勇") || keywords.contains("力量") {
            return "关于内在力量与勇气"
        } else if keywords.contains("平衡") || keywords.contains("调和") {
            return "关于整合与平衡"
        } else {
            let keyword = card.keywords.first ?? String(card.uprightMeaning.prefix(5))
            return "关于牌面核心象征「\(keyword)」的成长意义"
        }
    }

    // MARK: - 能量修正

    /// 星座对能量值的修正因子
    var energyModifier: Double {
        // 根据星座特性调整能量发挥
        switch nameCN {
        case "白羊座", "狮子座", "射手座":
            return 0.10   // 火象：能量容易外显，+10%
        case "金牛座", "处女座", "摩羯座":
            return 0.05   // 土象：能量稳定但发挥较慢，+5%
        case "双子座", "天秤座", "水瓶座":
            return 0.00   // 风象：能量灵活，基准值
        case "巨蟹座", "天蝎座", "双鱼座":
            return -0.05  // 水象：能量内敛，可能发挥不足，-5%
        default:
            return 0.0
        }
    }
}
