import Foundation

// MARK: - MBTI Modulation
/// MBTI对塔罗解读的深度影响
/// 同一张牌，不同MBTI，叙事风格和行动建议类型不同
extension MBTIType {

    // MARK: - 叙事风格

    enum NarrativeTone {
        case analytical      // 分析性：逻辑严谨、结构清晰
        case emotional      // 情感性：共情丰富、感受导向
        case visionary      // 预见性：面向未来、可能性的探索
        case grounded       // 落地性：务实具体、关注当下

        var prefix: String {
            switch self {
            case .analytical: return "从逻辑分析的角度来看"
            case .emotional: return "从内心感受的角度来看"
            case .visionary: return "从可能性的视角来看"
            case .grounded: return "从现实的角度来看"
            }
        }
    }

    /// MBTI认知功能 → 叙事风格
    var narrativeTone: NarrativeTone {
        switch id.prefix(2) {
        case "IN", "EN":
            if id.contains("T") {
                return .analytical
            } else {
                return .visionary
            }
        case "IS", "ES":
            if id.contains("F") {
                return .emotional
            } else {
                return .grounded
            }
        default:
            return .analytical
        }
    }

    // MARK: - 行动风格

    enum ActionStyle {
        case direct         // 直接行动型：立即执行
        case exploratory    // 探索扩展型：多元尝试
        case contemplative  // 沉思内省型：先想再做
        case systematic     // 系统规划型：计划驱动

        var callToAction: (String) -> String {
            switch self {
            case .direct:
                return { cardName in
                    "今天，当机立断。牌面\(cardName)的能量支持你立即行动，不要犹豫。"
                }
            case .exploratory:
                return { cardName in
                    "今天，带着好奇心探索牌面\(cardName)揭示的可能性。敞开去尝试不同的方式。"
                }
            case .contemplative:
                return { cardName in
                    "今天，给自己留出独处时间，在安静中消化牌面\(cardName)的信息。内在答案会浮现。"
                }
            case .systematic:
                return { cardName in
                    "今天，制定一个逐步推进的计划，让牌面\(cardName)的能量有序释放。按步骤执行。"
                }
            }
        }
    }

    /// MBTI偏好行动风格
    var preferredActionStyle: ActionStyle {
        switch id.prefix(2) {
        case "ES", "ET":
            return .direct      // 外向实感 → 直接行动
        case "EN", "EF":
            return .exploratory // 外向直觉 → 探索扩展
        case "IN", "IS":
            if id.contains("J") {
                return .systematic // 内向判断 → 系统规划
            } else {
                return .contemplative // 内向感知 → 沉思内省
            }
        default:
            return .direct
        }
    }

    // MARK: - 认知框架

    /// MBTI认知偏好 → 解读框架描述
    var cognitiveFramework: String {
        switch id {
        case "INTJ":
            return "你善于构建系统性框架，用战略眼光解读牌面结构与深层逻辑"
        case "INTP":
            return "你偏好探索概念的内在逻辑，解读牌面时关注因果关系与理论结构"
        case "ENTJ":
            return "你用目标导向思维解读牌面，追求战略最优解"
        case "ENTP":
            return "你以可能性为导向，在牌面中发现连接与新的诠释角度"
        case "INFJ":
            return "你深度共情意象象征，在牌面中寻找个人意义与生命方向"
        case "INFP":
            return "你通过价值观滤镜解读牌面，洞察情感与人格的深层联系"
        case "ENFJ":
            return "你通过人际视角解读牌面，关注关系动态与他人成长"
        case "ENFP":
            return "你在牌面中发现可能性与灵感，关联创意与情感价值"
        case "ISTJ":
            return "你务实解读牌面信息，关注可执行的历史经验与事实基础"
        case "ISFJ":
            return "你通过关怀滤镜解读牌面，关注守护与照顾主题的现实映射"
        case "ESTJ":
            return "你以组织管理视角解读牌面，关注责任与秩序的执行路径"
        case "ESFJ":
            return "你在人际互动中解读牌面，关注关系维护与社交支持的建议"
        case "ISTP":
            return "你关注牌面中的逻辑自洽性，用工程思维拆解问题"
        case "ISFP":
            return "你在感官体验中解读牌面，关注美学与感受的当下呈现"
        case "ESTP":
            return "你在行动与机遇中解读牌面，关注即时反馈与效果验证"
        case "ESFP":
            return "你在舞台表现中解读牌面，关注魅力呈现与情感共鸣"
        default:
            return "你以独特的方式解读牌面"
        }
    }

    // MARK: - 能量描述方式

    /// MBTI → 能量描述风格
    var energyDescriptionStyle: String {
        switch id.prefix(2) {
        case "EN", "ES":
            return "外放型"   // 外向型：能量向外释放
        case "IN", "IS":
            return "内敛型"   // 内向型：能量向内沉淀
        default:
            return "平衡型"
        }
    }

    // MARK: - 深度解读生成

    /// 生成MBTI调制后的行动建议
    func generateActionAdvice(for card: TarotCard, dimension: InsightCategory) -> String {
        let style = preferredActionStyle
        let tone = narrativeTone

        // 基于牌的关键词生成建议
        let cardKeyword = card.keywords.first ?? "牌面指示"

        let baseAdvice: String
        switch dimension {
        case .love:
            baseAdvice = "在感情方面，牌面「\(card.nameCN)」的核心主题「\(cardKeyword)」提示你："
        case .career:
            baseAdvice = "在事业方面，牌面「\(card.nameCN)」的核心主题「\(cardKeyword)」提示你："
        case .growth:
            baseAdvice = "在成长方面，牌面「\(card.nameCN)」的核心主题「\(cardKeyword)」提示你："
        }

        let actionPhrase = style.callToAction(card.nameCN)

        return "\(baseAdvice)\n\(actionPhrase)"
    }

    /// 生成MBTI风格的叙事引导语
    func generateNarrativeLead(for card: TarotCard, position: DailyReading.CardPosition) -> String {
        let tone = narrativeTone
        let framework = cognitiveFramework

        let positionWord: String
        switch position {
        case .past: positionWord = "回顾"
        case .present: positionWord = "当下"
        case .future: positionWord = "展望"
        }

        return "\(tone.prefix)。\(framework)。现在让我们来看看「\(card.nameCN)」落在\(positionWord)位对你意味着什么。"
    }

    // MARK: - MBTI能量修正

    /// MBTI对能量值的修正因子
    var energyModifier: Double {
        // 根据MBTI认知功能偏好调整
        switch id {
        case "ENTJ", "ESTP", "ESFP", "ENFP":
            return 0.05   // 外向型：能量容易外显，+5%
        case "INTJ", "ISTJ", "ISFJ", "INTP":
            return -0.05  // 内向型：能量内敛，可能发挥不足，-5%
        default:
            return 0.0
        }
    }

    // MARK: - 与星座的协同调制

    /// 检测MBTI与星座是否在解读风格上协同
    func harmonyLevel(with zodiac: Zodiac) -> Double {
        // 风象/火象 + NT/NF → 理解力强，协同度高
        // 水象/土象 + SJ/SP → 务实稳健，协同度中
        let element = zodiac.element

        let mbtiGroup = id.prefix(2)

        // 高协同组合
        if (element == "风" && (mbtiGroup == "EN" || mbtiGroup == "IN")) ||
           (element == "火" && (mbtiGroup == "EN" || mbtiGroup == "ES")) {
            return 0.1
        }

        // 中协同组合
        if (element == "土" && (mbtiGroup == "IS" || mbtiGroup == "ES")) ||
           (element == "水" && (mbtiGroup == "IN" || mbtiGroup == "IS")) {
            return 0.05
        }

        return 0.0
    }
}
