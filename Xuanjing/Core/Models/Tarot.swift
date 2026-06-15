import Foundation

// MARK: - Tarot Suit
enum TarotSuit: String, Codable {
    case major = "大阿尔卡纳"
    case wands = "权杖"
    case cups = "圣杯"
    case swords = "宝剑"
    case pentacles = "星币"

    var element: String {
        switch self {
        case .major: return ""
        case .wands: return "火"
        case .cups: return "水"
        case .swords: return "风"
        case .pentacles: return "土"
        }
    }

    var emoji: String {
        switch self {
        case .major: return "🌟"
        case .wands: return "🔥"
        case .cups: return "💧"
        case .swords: return "⚔️"
        case .pentacles: return "🌙"
        }
    }
}

// MARK: - Card Type
enum TarotCardType: String, Codable {
    case major = "Major"
    case minor = "Minor"
}

// MARK: - Tarot Card (Extended for 78 cards)
struct TarotCard: Identifiable, Codable, Equatable {
    let id: Int
    let nameCN: String
    let nameEN: String
    let cardType: TarotCardType
    let suit: TarotSuit?
    let suitRank: Int?

    let keywords: [String]
    let energyWeight: Int
    let uprightMeaning: String
    let reversedMeaning: String
    let loveActions: [String]?
    let careerActions: [String]?
    let growthActions: [String]?

    // 大阿尔卡纳专属字段
    let symbol: String?
    let element: String?
    let rulingPlanet: String?
    let zodiacSign: String?
    let planets: String?
    let season: String?
    let numerology: String?
    let meditation: String?
    let famousPeople: [String]?

    // 小阿尔卡纳专属字段
    let elementMinor: String?  // 火/水/风/土

    var cardSymbol: String {
        if cardType == .major {
            let symbols = ["0", "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI", "XII", "XIII", "XIV", "XV", "XVI", "XVII", "XVIII", "XIX", "XX", "XXI"]
            return symbols[safe: id] ?? "\(id)"
        } else {
            let rankSymbols = ["", "A", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "侍从", "骑士", "王后", "国王"]
            let suitName = suit?.rawValue ?? ""
            let rank = suitRank ?? 1
            return "\(rankSymbols[safe: rank] ?? "\(rank)")\(suitName)"
        }
    }

    static let allCards: [TarotCard] = [
        // MARK: - 大阿尔卡纳 (Major Arcana) 22张
        TarotCard(id: 0, nameCN: "愚者", nameEN: "The Fool", cardType: .major, suit: .major, suitRank: nil,
                 keywords: ["冒险", "天真", "从零开始"], energyWeight: 7,
                 uprightMeaning: "全新开端，凭直觉行动，充满未知可能性，无畏探索", reversedMeaning: "鲁莽冲动，盲目乐观，缺乏规划，陷入无谓风险，停滞不前",
                 loveActions: ["今天可以主动联系一位久未联系的朋友", "给自己一个尝试新事物的机会", "写下你对关系的三个期待"],
                 careerActions: ["把你一直拖延的那件事先做第一步", "尝试用新的方式介绍你的想法", "今天适合规划一个新项目"],
                 growthActions: ["花3分钟写下今天让你开心的一件小事", "尝试一件以前没做过的小事", "思考：我最近的成长是什么？"],
                 symbol: "0", element: "风", rulingPlanet: "天王星", zodiacSign: "水瓶座", planets: "上升点", season: "初春", numerology: "0", meditation: "拥抱未知的旅程", famousPeople: ["约翰·列侬", "汤姆·希尔德斯顿"], elementMinor: nil),
        TarotCard(id: 1, nameCN: "魔术师", nameEN: "The Magician", cardType: .major, suit: .major, suitRank: nil,
                 keywords: ["行动力", "资源整合", "创造力"], energyWeight: 9,
                 uprightMeaning: "主动出击，善用手边资源，能力出众，顺利开启新计划，沟通顺畅", reversedMeaning: "能力不足，犹豫不决，资源浪费，言而无信，执行力差",
                 loveActions: ["今天适合主动表达你的感情", "用创意的方式给伴侣一个惊喜", "思考：我在关系中能创造什么？"],
                 careerActions: ["把你桌上的创意付诸行动", "展示你的专业技能给同事看", "今天适合谈判或展示成果"],
                 growthActions: ["列出你最近学会的新技能", "今天尝试用新方法解决问题", "思考：我有哪些资源还没充分使用？"],
                 symbol: "I", element: "风", rulingPlanet: "水星", zodiacSign: "双子座", planets: "太阳", season: "春末", numerology: "1", meditation: "我是创造力的源头", famousPeople: ["马拉拉·尤萨夫扎伊", "大卫·芬奇"], elementMinor: nil),
        TarotCard(id: 2, nameCN: "女祭司", nameEN: "High Priestess", cardType: .major, suit: .major, suitRank: nil,
                 keywords: ["直觉", "潜意识", "智慧"], energyWeight: 6,
                 uprightMeaning: "直觉敏锐，能洞察真相，拥有内在智慧，冷静自持，接触隐藏信息", reversedMeaning: "直觉失灵，忽略内心感受，隐瞒真相，情绪化，认知片面",
                 loveActions: ["今天适合独处思考你的感情状态", "关注你对伴侣的第一直觉", "写下一件你想对TA说但没说出口的事"],
                 careerActions: ["相信你对某个项目的直觉判断", "今天适合做需要洞察力的工作", "给自己一段安静的思考时间"],
                 growthActions: ["今天适合冥想或静坐", "关注你的梦境，它可能有信息给你", "花10分钟安静地回顾你的生活"],
                 symbol: "II", element: "水", rulingPlanet: "月亮", zodiacSign: "巨蟹座", planets: "月亮", season: "夏初", numerology: "2", meditation: "倾听内在的低语", famousPeople: ["戴安娜王妃", "科波拉"], elementMinor: nil),
        TarotCard(id: 3, nameCN: "皇后", nameEN: "The Empress", cardType: .major, suit: .major, suitRank: nil,
                 keywords: ["丰饶", "孕育", "创造力"], energyWeight: 8,
                 uprightMeaning: "收获成果，创意迸发，感情融洽，物质充裕，孕育新生/新计划", reversedMeaning: "发展停滞，过度依赖，创意枯竭，物质匮乏，感情矛盾频发",
                 loveActions: ["今天适合为伴侣准备一顿用心的餐食", "关注关系中的浪漫和温馨时刻", "表达你对伴侣的感激之情"],
                 careerActions: ["今天适合创意类或艺术类工作", "给自己一个舒适的工作环境", "享受完成工作带来的成就感"],
                 growthActions: ["做一些滋养自己的事情", "今天适合接触艺术或自然", "关注你的感官体验：今天看到了什么美的东西？"],
                 symbol: "III", element: "土", rulingPlanet: "金星", zodiacSign: "金牛座", planets: "金星", season: "暮春", numerology: "3", meditation: "我接纳丰盛流入生命", famousPeople: ["伊丽莎白·泰勒", "碧昂丝"], elementMinor: nil),
        TarotCard(id: 4, nameCN: "皇帝", nameEN: "The Emperor", cardType: .major, suit: .major, suitRank: nil,
                 keywords: ["权威", "秩序", "理性"], energyWeight: 8,
                 uprightMeaning: "稳固掌控局面，理性决策，建立规则，领导力强，踏实可靠", reversedMeaning: "专制独裁，固执己见，秩序混乱，缺乏担当，控制欲过强",
                 loveActions: ["今天适合规划你们的未来目标", "建立关系中的一些稳定习惯", "对伴侣的需求保持耐心和理解"],
                 careerActions: ["今天适合制定计划和时间表", "按优先级处理你的工作清单", "建立一个新的工作习惯"],
                 growthActions: ["思考：我在哪些方面需要更多自律？", "今天适合建立新的日常习惯", "回顾你的长期目标是否还适用"],
                 symbol: "IV", element: "火", rulingPlanet: "白羊座", zodiacSign: "白羊座", planets: "太阳", season: "初夏", numerology: "4", meditation: "我以秩序创造安全", famousPeople: ["唐纳德·特朗普", "希拉里·克林顿"], elementMinor: nil),
        TarotCard(id: 5, nameCN: "教皇", nameEN: "The Hierophant", cardType: .major, suit: .major, suitRank: nil,
                 keywords: ["传统", "规则", "信仰"], energyWeight: 6,
                 uprightMeaning: "遵循既定规则，获得权威指引，学业/精神成长，融入群体", reversedMeaning: "打破常规，挑战权威，思想叛逆，缺乏方向，与集体格格不入",
                 loveActions: ["今天适合和伴侣一起参加有意义的活动", "分享你成长过程中的重要价值观", "思考：我们的关系建立在什么信念上？"],
                 careerActions: ["今天适合学习新的专业知识", "寻求导师或有经验者的建议", "参加一个能提升自己的培训"],
                 growthActions: ["思考：有哪些传统价值观对我很重要？", "今天适合阅读启发性的内容", "和一个有智慧的人交谈"],
                 symbol: "V", element: "土", rulingPlanet: "金牛座", zodiacSign: "金牛座", planets: "太阳", season: "春末", numerology: "5", meditation: "我接收传统的智慧", famousPeople: ["教皇约翰·保罗二世", "马丁·路德·金"], elementMinor: nil),
        TarotCard(id: 6, nameCN: "恋人", nameEN: "The Lovers", cardType: .major, suit: .major, suitRank: nil,
                 keywords: ["选择", "爱情", "价值观"], energyWeight: 8,
                 uprightMeaning: "感情融洽两情相悦，做出重要人生选择，价值观契合，合作顺利", reversedMeaning: "感情矛盾分歧，做出错误选择，价值观不合，犹豫纠结，面临分手",
                 loveActions: ["今天适合和伴侣深入沟通你们的关系", "思考：我在关系中真正想要的是什么？", "做一个促进关系的积极选择"],
                 careerActions: ["今天可能面临一个重要选择", "权衡利弊，考虑长远影响", "和信任的人讨论你的选项"],
                 growthActions: ["思考：最近有什么选择需要我做？", "写下你的核心价值观清单", "今天适合做重要决定前的反思"],
                 symbol: "VI", element: "风", rulingPlanet: "双子座", zodiacSign: "双子座", planets: "金星", season: "初夏", numerology: "6", meditation: "我以爱做出选择", famousPeople: ["安吉丽娜·朱莉", "约翰·肯尼迪"], elementMinor: nil),
        TarotCard(id: 7, nameCN: "战车", nameEN: "The Chariot", cardType: .major, suit: .major, suitRank: nil,
                 keywords: ["意志力", "行动力", "胜利"], energyWeight: 9,
                 uprightMeaning: "靠意志力取胜，突破重重阻碍，掌控局面，行动力强，最终获得胜利", reversedMeaning: "局面失控，方向混乱，意志力薄弱，阻碍重重，冲动行事导致失误",
                 loveActions: ["今天适合主动推进你们的关系", "用积极的态度解决一个冲突", "对伴侣表达你的支持和信心"],
                 careerActions: ["今天适合处理挑战性的任务", "保持专注，完成一个重要目标", "展示你的领导能力"],
                 growthActions: ["思考：我在什么方面需要更多决心？", "今天克服一个阻碍你的障碍", "写下你想达成的目标并开始行动"],
                 symbol: "VII", element: "水", rulingPlanet: "月亮", zodiacSign: "巨蟹座", planets: "月亮", season: "仲夏", numerology: "7", meditation: "我以意志驾驭方向", famousPeople: ["亚历山大大帝", "哈利王子"], elementMinor: nil),
        TarotCard(id: 8, nameCN: "力量", nameEN: "Strength", cardType: .major, suit: .major, suitRank: nil,
                 keywords: ["内在力量", "勇气", "耐心"], energyWeight: 8,
                 uprightMeaning: "以温柔化解矛盾，内在坚韧勇敢，耐心应对难题，自信从容", reversedMeaning: "内心脆弱，缺乏自信，急躁易怒，情绪失控，无力应对困境",
                 loveActions: ["今天用温柔的方式表达你的立场", "对伴侣展现耐心和理解", "做一个需要勇气的感情决定"],
                 careerActions: ["今天适合处理需要耐心的任务", "用勇气面对一个困难对话", "相信你可以克服挑战"],
                 growthActions: ["思考：我的内在力量是什么？", "今天做一个需要勇气的决定", "回顾你过去克服困难的经历"],
                 symbol: "VIII", element: "火", rulingPlanet: "狮子座", zodiacSign: "狮子座", planets: "太阳", season: "盛夏", numerology: "8", meditation: "我以内在力量战胜挑战", famousPeople: ["特蕾莎修女", "艾玛·沃特森"], elementMinor: nil),
        TarotCard(id: 9, nameCN: "隐者", nameEN: "The Hermit", cardType: .major, suit: .major, suitRank: nil,
                 keywords: ["独处", "内省", "智慧"], energyWeight: 4,
                 uprightMeaning: "深度思考沉淀，独处自省，获得内在指引，追求真理，低调积累", reversedMeaning: "孤独自闭，逃避现实，迷失方向，固执己见，得不到有效指引",
                 loveActions: ["今天适合独处思考你的感情", "和伴侣分享你内心深处的想法", "给自己一些安静的个人时间"],
                 careerActions: ["今天适合独立完成的工作", "反思你的职业方向是否正确", "在做决定前多收集信息"],
                 growthActions: ["今天适合冥想或深度反思", "问自己：我真正想要的是什么？", "花时间独处，倾听内心"],
                 symbol: "IX", element: "土", rulingPlanet: "太阳", zodiacSign: "狮子座", planets: "太阳", season: "夏末", numerology: "9", meditation: "我在寂静中寻找光明", famousPeople: ["圣雄甘地", "苏珊·桑塔格"], elementMinor: nil),
        TarotCard(id: 10, nameCN: "命运之轮", nameEN: "Wheel of Fortune", cardType: .major, suit: .major, suitRank: nil,
                 keywords: ["转折", "运气", "循环"], energyWeight: 7,
                 uprightMeaning: "迎来人生转机，运势上升，顺应变化，收获意外机遇，因果循环", reversedMeaning: "运势下滑，遭遇挫折，恶性循环，错失机遇，抗拒改变陷入僵局",
                 loveActions: ["对关系中的变化保持开放", "今天适合接受一个关系上的新机会", "思考：最近有什么在转变？"],
                 careerActions: ["今天可能遇到意想不到的机会", "对变化保持灵活和开放", "注意把握好运的时机"],
                 growthActions: ["思考：最近生活发生了什么变化？", "对新的可能性保持开放", "接受生活中的一些不确定性"],
                 symbol: "X", element: "火", rulingPlanet: "木星", zodiacSign: "射手座", planets: "木星", season: "秋初", numerology: "10", meditation: "我拥抱生命的循环", famousPeople: ["奥普拉·温弗瑞", "马云"], elementMinor: nil),
        TarotCard(id: 11, nameCN: "正义", nameEN: "Justice", cardType: .major, suit: .major, suitRank: nil,
                 keywords: ["公平", "因果", "抉择"], energyWeight: 7,
                 uprightMeaning: "得到公正结果，因果报应显现，理性做出抉择，遵守规则，责任对等", reversedMeaning: "遭遇不公，存在偏见，逃避责任，错误判断，因果关系失衡",
                 loveActions: ["今天适合公正地评估你的关系", "说出真相，即使有些困难", "对关系中的问题负起责任"],
                 careerActions: ["今天适合处理需要公正判断的事务", "确保你的决定基于事实而非情绪", "做一个诚实的自我评估"],
                 growthActions: ["问自己：我真的公正吗？", "今天说出真相而不是编造借口", "为一个错误决定承担后果"],
                 symbol: "XI", element: "风", rulingPlanet: "天秤座", zodiacSign: "天秤座", planets: "金星", season: "秋中", numerology: "11", meditation: "我以公正之心行动", famousPeople: ["马丁·路德·金", "罗素"], elementMinor: nil),
        TarotCard(id: 12, nameCN: "倒吊人", nameEN: "The Hanged Man", cardType: .major, suit: .major, suitRank: nil,
                 keywords: ["牺牲", "换视角", "等待"], energyWeight: 3,
                 uprightMeaning: "换角度看待问题，暂时牺牲换取长远收益，耐心等待，放下执念获得顿悟", reversedMeaning: "无谓牺牲，固执钻牛角尖，不愿等待，得不偿失，无法突破思维局限",
                 loveActions: ["今天换个角度看待你们的分歧", "暂时放下争论，给彼此空间", "接受你无法改变的一些事"],
                 careerActions: ["今天适合暂时搁置一个决定", "换一个角度看问题可能有新发现", "有时候暂停前进也是智慧"],
                 growthActions: ["今天尝试从不同角度看问题", "放下一些你一直紧握的东西", "接受有些事无法立刻改变"],
                 symbol: "XII", element: "水", rulingPlanet: "海王星", zodiacSign: "双鱼座", planets: "海王星", season: "冬初", numerology: "12", meditation: "我以暂停换取智慧", famousPeople: ["列夫·托尔斯泰", "乔治·卢卡斯"], elementMinor: nil),
        TarotCard(id: 13, nameCN: "死神", nameEN: "Death", cardType: .major, suit: .major, suitRank: nil,
                 keywords: ["结束", "转型", "新生"], energyWeight: 5,
                 uprightMeaning: "彻底告别旧状态，迎来深度转型，脱胎换骨，结束过往开启新生契机", reversedMeaning: "抗拒改变，停滞不前，旧习难改，拖延结束，陷入僵局无法推进",
                 loveActions: ["放下不再适用的期望", "今天适合做重要的关系决定", "一个关系的结束可能是新的开始"],
                 careerActions: ["今天适合结束一个旧项目", "为新的职业方向做准备", "放下对过去的执着"],
                 growthActions: ["思考：有什么需要结束了？", "今天放下一个旧习惯或思维", "为新的可能性腾出空间"],
                 symbol: "XIII", element: "水", rulingPlanet: "冥王星", zodiacSign: "天蝎座", planets: "冥王星", season: "秋末", numerology: "13", meditation: "我拥抱转化的力量", famousPeople: ["史蒂夫·乔布斯", "大卫·鲍伊"], elementMinor: nil),
        TarotCard(id: 14, nameCN: "节制", nameEN: "Temperance", cardType: .major, suit: .major, suitRank: nil,
                 keywords: ["平衡", "调和", "适度"], energyWeight: 7,
                 uprightMeaning: "身心状态平衡，循序渐进发展，调和矛盾关系，适度节制，稳步向前", reversedMeaning: "状态失衡，过度放纵，缺乏耐心，矛盾激化，急于求成导致失误",
                 loveActions: ["今天在关系中寻找平衡", "调和你们之间的分歧", "对伴侣展现耐心和理解"],
                 careerActions: ["今天适合需要协调性的工作", "平衡工作和生活", "不同任务间找到合适的节奏"],
                 growthActions: ["思考：我在哪些方面需要更多平衡？", "今天做一些调和身心的活动", "寻找工作与休息的平衡"],
                 symbol: "XIV", element: "火", rulingPlanet: "射手座", zodiacSign: "射手座", planets: "木星", season: "初冬", numerology: "14", meditation: "我在极端间找到平衡", famousPeople: ["安格拉·默克尔", "汤姆·汉克斯"], elementMinor: nil),
        TarotCard(id: 15, nameCN: "恶魔", nameEN: "The Devil", cardType: .major, suit: .major, suitRank: nil,
                 keywords: ["欲望", "束缚", "执念"], energyWeight: 3,
                 uprightMeaning: "被欲望/执念束缚，陷入负面循环，物质至上，沉迷享乐，无法自拔", reversedMeaning: "挣脱束缚，摆脱执念，清醒醒悟，告别沉沦状态，重获自由",
                 loveActions: ["检视关系中是否有不健康的模式", "今天看清你被什么束缚", "为改变一个坏习惯迈出第一步"],
                 careerActions: ["注意工作中的不健康模式", "今天识别什么在控制你", "打破一个限制你的思维定式"],
                 growthActions: ["思考：我在哪些方面感到被困住？", "今天认清你的阴影面", "为改变一个束缚你的习惯努力"],
                 symbol: "XV", element: "土", rulingPlanet: "土星", zodiacSign: "摩羯座", planets: "土星", season: "冬末", numerology: "15", meditation: "我挣脱欲望的枷锁", famousPeople: ["夏尔·戴高乐", "金·卡戴珊"], elementMinor: nil),
        TarotCard(id: 16, nameCN: "高塔", nameEN: "The Tower", cardType: .major, suit: .major, suitRank: nil,
                 keywords: ["崩坏", "变革", "觉醒"], energyWeight: 2,
                 uprightMeaning: "突发意外与崩坏，旧有结构彻底崩塌，被迫变革，冲击性觉醒，打破虚假幻象", reversedMeaning: "侥幸避免灾难，抗拒变革，局面摇摇欲坠，隐患未除，缓慢崩塌",
                 loveActions: ["对关系中的突然变化保持开放", "突变可能是重新评估的机会", "今天适合面对一个一直逃避的问题"],
                 careerActions: ["今天可能遇到意外的变化", "把突变当作成长的机会", "快速调整以适应新情况"],
                 growthActions: ["思考：最近有什么被打破？", "突变中隐藏着成长机会", "为重建你的人生做准备"],
                 symbol: "XVI", element: "火", rulingPlanet: "火星", zodiacSign: "白羊座", planets: "火星", season: "春初", numerology: "16", meditation: "我在崩塌中找到重建", famousPeople: ["弗吉尼亚·伍尔夫", "马尔克斯"], elementMinor: nil),
        TarotCard(id: 17, nameCN: "星星", nameEN: "The Star", cardType: .major, suit: .major, suitRank: nil,
                 keywords: ["希望", "疗愈", "灵感"], energyWeight: 9,
                 uprightMeaning: "满怀希望，身心得到疗愈，内心平静安宁，未来可期，灵感不断涌现", reversedMeaning: "失去希望，迷茫失落，信心不足，理想过于遥远，情绪低落消沉",
                 loveActions: ["今天给关系注入希望和新鲜感", "治愈关系中的一些创伤", "对未来保持希望和信心"],
                 careerActions: ["今天适合创意和启发性的工作", "分享你的愿景给人希望", "相信更好的机会即将到来"],
                 growthActions: ["今天做一些滋养灵魂的事", "保持希望，相信明天会更好", "思考：我想为什么注入希望？"],
                 symbol: "XVII", element: "风", rulingPlanet: "天王星", zodiacSign: "水瓶座", planets: "天王星", season: "冬末", numerology: "17", meditation: "我向星空许愿", famousPeople: ["莱昂纳多·迪卡普里奥", "Lady Gaga"], elementMinor: nil),
        TarotCard(id: 18, nameCN: "月亮", nameEN: "The Moon", cardType: .major, suit: .major, suitRank: nil,
                 keywords: ["迷茫", "幻象", "不安"], energyWeight: 4,
                 uprightMeaning: "陷入迷茫困惑，真假难辨，内心不安，潜意识涌动，存在隐藏风险", reversedMeaning: "拨开迷雾，真相逐渐显现，走出迷茫，内心安定，解除疑虑",
                 loveActions: ["注意你对关系的深层感受", "相信你的直觉，但也要验证", "今天适合处理模糊的情感问题"],
                 careerActions: ["今天跟着直觉走，但保持理性", "注意工作中可能的误解", "深入探索一个模糊的机会"],
                 growthActions: ["今天相信你的直觉", "探索你潜意识中的想法", "注意你的梦境和感受"],
                 symbol: "XVIII", element: "水", rulingPlanet: "月亮", zodiacSign: "双鱼座", planets: "月亮", season: "夏中", numerology: "18", meditation: "我在月光下探索潜意识", famousPeople: ["德库拉伯爵", "艾萨克·牛顿"], elementMinor: nil),
        TarotCard(id: 19, nameCN: "太阳", nameEN: "The Sun", cardType: .major, suit: .major, suitRank: nil,
                 keywords: ["成功", "快乐", "活力"], energyWeight: 10,
                 uprightMeaning: "圆满成功，快乐自在，充满生命活力，光明坦荡，好运持续", reversedMeaning: "短暂挫折，乐观过度，活力下降，小有不顺，骄傲自满导致失误",
                 loveActions: ["今天享受关系中的快乐", "和伴侣一起晒太阳或户外活动", "表达你的喜悦和热情"],
                 careerActions: ["今天适合需要清晰思维的工作", "发挥你的活力和创造力", "庆祝一个成功"],
                 growthActions: ["今天做一些让自己快乐的事", "感受阳光般的正能量", "思考：什么让我感到活力充沛？"],
                 symbol: "XIX", element: "火", rulingPlanet: "太阳", zodiacSign: "狮子座", planets: "太阳", season: "仲夏", numerology: "19", meditation: "我拥抱生命的喜悦", famousPeople: ["曼德拉", "斯皮尔伯格"], elementMinor: nil),
        TarotCard(id: 20, nameCN: "审判", nameEN: "Judgement", cardType: .major, suit: .major, suitRank: nil,
                 keywords: ["觉醒", "复盘", "重生"], energyWeight: 8,
                 uprightMeaning: "迎来觉醒与深度复盘，做出重大抉择，重获新生，因果显现，响应人生使命", reversedMeaning: "自我怀疑，逃避复盘，错失成长机会，停滞不前，执迷不悟",
                 loveActions: ["今天回顾你们关系的发展历程", "为一个重要的关系决定觉醒", "评估这段关系是否需要重生"],
                 careerActions: ["今天回顾你的职业历程", "为下一个阶段做准备", "做一个重要的自我评估"],
                 growthActions: ["今天回顾你的成长历程", "思考：我需要觉醒什么？", "为人生的新阶段做准备"],
                 symbol: "XX", element: "火", rulingPlanet: "冥王星", zodiacSign: "天蝎座", planets: "冥王星", season: "秋中", numerology: "20", meditation: "我以觉醒迎接重生", famousPeople: ["米开朗基罗", "乔布斯"], elementMinor: nil),
        TarotCard(id: 21, nameCN: "世界", nameEN: "The World", cardType: .major, suit: .major, suitRank: nil,
                 keywords: ["圆满", "完成", "整合"], energyWeight: 9,
                 uprightMeaning: "目标圆满达成，阶段任务收尾，整合完善，获得最终成功，开启全新阶段", reversedMeaning: "任务未竟，成果残缺整合不足，疲惫不堪，难以进入新的循环",
                 loveActions: ["今天庆祝你们关系的一个里程碑", "整合你们关系中的所有经历", "感谢伴侣与你同行"],
                 careerActions: ["今天可能完成一个重要项目", "整合你的职业成就", "庆祝你完成的一切"],
                 growthActions: ["思考：你完成了什么重要的事？", "整合你的人生经历", "为完成感到满足"],
                 symbol: "XXI", element: "土", rulingPlanet: "土星", zodiacSign: "摩羯座", planets: "土星", season: "冬末", numerology: "21", meditation: "我整合并完成生命的循环", famousPeople: ["萨默塞特·毛姆", "伊万卡·特朗普"], elementMinor: nil),

        // MARK: - 权杖牌 (Wands) 14张 - 火元素
        TarotCard(id: 22, nameCN: "权杖ACE", nameEN: "Ace of Wands", cardType: .minor, suit: .wands, suitRank: 1,
                 keywords: ["新的开始", "灵感", "创造力"], energyWeight: 8,
                 uprightMeaning: "新的开始、新的机遇、燃烧的激情、创造力", reversedMeaning: "新行动失败的可能性比较大、开端不佳、意志力薄弱",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "火"),
        TarotCard(id: 23, nameCN: "权杖2", nameEN: "II of Wands", cardType: .minor, suit: .wands, suitRank: 2,
                 keywords: ["规划", "远见", "决策"], energyWeight: 6,
                 uprightMeaning: "高瞻远瞩、规划未来、在习惯与希望间做选择", reversedMeaning: "犹豫不决、行动受阻、花费太多时间在选择上",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "火"),
        TarotCard(id: 24, nameCN: "权杖3", nameEN: "III of Wands", cardType: .minor, suit: .wands, suitRank: 3,
                 keywords: ["探索", "领导力", "扩展"], energyWeight: 7,
                 uprightMeaning: "探索的好时机、身心灵的契合、领导能力、主导地位", reversedMeaning: "合作不顺、欠缺领导能力、团队不和谐",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "火"),
        TarotCard(id: 25, nameCN: "权杖4", nameEN: "IV of Wands", cardType: .minor, suit: .wands, suitRank: 4,
                 keywords: ["庆祝", "和谐", "稳固"], energyWeight: 7,
                 uprightMeaning: "和平繁荣、关系稳固、学业或事业发展稳定", reversedMeaning: "局势失衡、稳固的基础被打破、人际关系不佳、收成不佳",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "火"),
        TarotCard(id: 26, nameCN: "权杖5", nameEN: "V of Wands", cardType: .minor, suit: .wands, suitRank: 5,
                 keywords: ["竞争", "冲突", "多样化"], energyWeight: 4,
                 uprightMeaning: "竞争、冲突、内心的矛盾、缺乏共识", reversedMeaning: "不公平的竞争、达成共识",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "火"),
        TarotCard(id: 27, nameCN: "权杖6", nameEN: "VI of Wands", cardType: .minor, suit: .wands, suitRank: 6,
                 keywords: ["胜利", "成功", "认可"], energyWeight: 8,
                 uprightMeaning: "获得胜利、成功得到回报、进展顺利、有望水到渠成", reversedMeaning: "短暂的成功、骄傲自满、失去自信",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "火"),
        TarotCard(id: 28, nameCN: "权杖7", nameEN: "VII of Wands", cardType: .minor, suit: .wands, suitRank: 7,
                 keywords: ["防御", "挑战", "坚持"], energyWeight: 5,
                 uprightMeaning: "坚定信念、态度坚定、内芯的权衡与决断、相信自己的观点与能力", reversedMeaning: "对自己的能力产生怀疑、缺乏自信与动力、缺乏意志力",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "火"),
        TarotCard(id: 29, nameCN: "权杖8", nameEN: "VIII of Wands", cardType: .minor, suit: .wands, suitRank: 8,
                 keywords: ["迅速", "行动", "旅行"], energyWeight: 7,
                 uprightMeaning: "目标明确、一鼓作气、进展神速、趁热打铁、旅行", reversedMeaning: "方向错误、行动不一致、急躁冲动、计划延误",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "火"),
        TarotCard(id: 30, nameCN: "权杖9", nameEN: "IX of Wands", cardType: .minor, suit: .wands, suitRank: 9,
                 keywords: ["韧性", "准备", "勇气"], energyWeight: 5,
                 uprightMeaning: "做好准备以应对困难、自我防御、蓄势待发、力量的对立", reversedMeaning: "遭遇逆境、失去自信、士气低落",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "火"),
        TarotCard(id: 31, nameCN: "权杖10", nameEN: "X of Wands", cardType: .minor, suit: .wands, suitRank: 10,
                 keywords: ["负担", "责任", "压力"], energyWeight: 3,
                 uprightMeaning: "责任感、内芯的热忱、过重的负担、过度劳累", reversedMeaning: "难以承受的压力、高估自身的能力、调整自己的步调、逃避责任",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "火"),
        TarotCard(id: 32, nameCN: "权杖侍从", nameEN: "Page of Wands", cardType: .minor, suit: .wands, suitRank: 11,
                 keywords: ["探索", "热情", "新机会"], energyWeight: 6,
                 uprightMeaning: "新计划的开始、尝试新事物、好消息传来", reversedMeaning: "三分钟热度、规划太久导致进展不顺、坏消息传来",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "火"),
        TarotCard(id: 33, nameCN: "权杖骑士", nameEN: "Knight of Wands", cardType: .minor, suit: .wands, suitRank: 12,
                 keywords: ["行动力", "冒险", "热情"], energyWeight: 7,
                 uprightMeaning: "行动力、精力充沛、新的旅程、对现状不满足的改变", reversedMeaning: "有勇无谋、鲁莽、行动延迟、计划不周、急躁",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "火"),
        TarotCard(id: 34, nameCN: "权杖王后", nameEN: "Queen of Wands", cardType: .minor, suit: .wands, suitRank: 13,
                 keywords: ["温暖", "自信", "魅力"], energyWeight: 7,
                 uprightMeaning: "刚柔并济、热情而温和、乐观而活泼", reversedMeaning: "情绪化、信心不足、热情消退、孤独",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "火"),
        TarotCard(id: 35, nameCN: "权杖国王", nameEN: "King of Wands", cardType: .minor, suit: .wands, suitRank: 14,
                 keywords: ["领导力", "愿景", "命令"], energyWeight: 8,
                 uprightMeaning: "行动力强、态度明确、运筹帷幄、领袖魅力", reversedMeaning: "独断专行、严苛、态度傲慢",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "火"),

        // MARK: - 圣杯牌 (Cups) 14张 - 水元素
        TarotCard(id: 36, nameCN: "圣杯ACE", nameEN: "Ace of Cups", cardType: .minor, suit: .cups, suitRank: 1,
                 keywords: ["新感情", "满足", "心灵"], energyWeight: 8,
                 uprightMeaning: "新恋情或新友情、精神愉悦、心灵满足", reversedMeaning: "情感缺失、缺乏交流、虚情假意",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "水"),
        TarotCard(id: 37, nameCN: "圣杯2", nameEN: "II of Cups", cardType: .minor, suit: .cups, suitRank: 2,
                 keywords: [" partnership", "吸引力", "连接"], energyWeight: 7,
                 uprightMeaning: "和谐对等的关系、情侣间的相互喜爱、合作顺利", reversedMeaning: "两性关系趋于极端、情感的割裂、双方不平等、冲突",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "水"),
        TarotCard(id: 38, nameCN: "圣杯3", nameEN: "III of Cups", cardType: .minor, suit: .cups, suitRank: 3,
                 keywords: ["友谊", "社群", "庆祝"], energyWeight: 7,
                 uprightMeaning: "达成合作、努力取得成果", reversedMeaning: "乐极生悲、无法达成共识、团队不和",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "水"),
        TarotCard(id: 39, nameCN: "圣杯4", nameEN: "IV of Cups", cardType: .minor, suit: .cups, suitRank: 4,
                 keywords: ["倦怠", "冷漠", "反思"], energyWeight: 4,
                 uprightMeaning: "身心俱疲、缺乏动力、对事物缺乏兴趣、情绪低潮", reversedMeaning: "新的人际关系、有所行动、脱离低潮期",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "水"),
        TarotCard(id: 40, nameCN: "圣杯5", nameEN: "V of Cups", cardType: .minor, suit: .cups, suitRank: 5,
                 keywords: ["失去", "悲伤", "接受"], energyWeight: 3,
                 uprightMeaning: "过度注意失去的事物、自责、自我怀疑、因孤傲而拒绝外界帮助", reversedMeaning: "走出悲伤、破釜沉舟、东山再起",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "水"),
        TarotCard(id: 41, nameCN: "圣杯6", nameEN: "VI of Cups", cardType: .minor, suit: .cups, suitRank: 6,
                 keywords: ["回忆", "纯真", "怀旧"], energyWeight: 6,
                 uprightMeaning: "思乡、美好的回忆、纯真的情感、简单的快乐、安全感", reversedMeaning: "沉溺于过去、不美好的回忆、不甘受束缚",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "水"),
        TarotCard(id: 42, nameCN: "圣杯7", nameEN: "VII of Cups", cardType: .minor, suit: .cups, suitRank: 7,
                 keywords: ["幻想", "选择", "欲望"], energyWeight: 4,
                 uprightMeaning: "不切实际的幻想、不踏实的人际关系、虚幻的情感、生活混乱", reversedMeaning: "看清现实、对物质的不满足、做出明智的选择",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "水"),
        TarotCard(id: 43, nameCN: "圣杯8", nameEN: "VIII of Cups", cardType: .minor, suit: .cups, suitRank: 8,
                 keywords: ["离开", "放弃", "寻找意义"], energyWeight: 4,
                 uprightMeaning: "离开熟悉的人事物、不沉醉于目前的成果、经考虑后的行动", reversedMeaning: "犹豫不决、失去未来的规划、维持现状",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "水"),
        TarotCard(id: 44, nameCN: "圣杯9", nameEN: "IX of Cups", cardType: .minor, suit: .cups, suitRank: 9,
                 keywords: ["愿望", "满足", "幸福"], energyWeight: 8,
                 uprightMeaning: "愿望极有可能实现、满足现状、物质与精神富足", reversedMeaning: "物质受损失、不懂节制、寻求更高层次的快乐",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "水"),
        TarotCard(id: 45, nameCN: "圣杯10", nameEN: "X of Cups", cardType: .minor, suit: .cups, suitRank: 10,
                 keywords: ["和谐", "家庭", "喜悦"], energyWeight: 9,
                 uprightMeaning: "团队和谐、人际关系融洽、家庭和睦", reversedMeaning: "团队不和、人际关系不和、冲突",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "水"),
        TarotCard(id: 46, nameCN: "圣杯侍从", nameEN: "Page of Cups", cardType: .minor, suit: .cups, suitRank: 11,
                 keywords: ["创意", "好奇", "情感表达"], energyWeight: 5,
                 uprightMeaning: "情感的表达与奉献、积极的消息即将传来、情感的追求但不成熟", reversedMeaning: "情感的追求但错误、感情暧昧、过度执着于情感或问题",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "水"),
        TarotCard(id: 47, nameCN: "圣杯骑士", nameEN: "Knight of Cups", cardType: .minor, suit: .cups, suitRank: 12,
                 keywords: ["浪漫", "想象", "追求"], energyWeight: 6,
                 uprightMeaning: "在等待与行动之间做出决定、新的机会即将到来", reversedMeaning: "用情不专、消极的等待、对于情感的行动错误",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "水"),
        TarotCard(id: 48, nameCN: "圣杯王后", nameEN: "Queen of Cups", cardType: .minor, suit: .cups, suitRank: 13,
                 keywords: ["直觉", "同理心", "情感"], energyWeight: 7,
                 uprightMeaning: "感情丰富而细腻、重视直觉、感性的思考", reversedMeaning: "过度情绪化、用情不专、心灵的孤立",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "水"),
        TarotCard(id: 49, nameCN: "圣杯国王", nameEN: "King of Cups", cardType: .minor, suit: .cups, suitRank: 14,
                 keywords: ["情感掌控", "平衡", "智慧"], energyWeight: 8,
                 uprightMeaning: "创造力、决策力、某方面的专家、有条件的分享或交换", reversedMeaning: "表里不一、行为另有所图、对自我创造力的不信任",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "水"),

        // MARK: - 宝剑牌 (Swords) 14张 - 风元素
        TarotCard(id: 50, nameCN: "宝剑ACE", nameEN: "Ace of Swords", cardType: .minor, suit: .swords, suitRank: 1,
                 keywords: ["突破", "清晰", "新思维"], energyWeight: 8,
                 uprightMeaning: "有进取心和攻击性、敏锐、理性、成功的开始", reversedMeaning: "易引起争端、逞强而招致灾难、偏激专横、不公正的想法",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "风"),
        TarotCard(id: 51, nameCN: "宝剑2", nameEN: "II of Swords", cardType: .minor, suit: .swords, suitRank: 2,
                 keywords: ["选择", "僵局", "考量"], energyWeight: 5,
                 uprightMeaning: "想法的对立、选择的时机、意见不合且暗流汹涌", reversedMeaning: "做出选择但流言与欺诈会浮出水面、犹豫不决导致错失机会",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "风"),
        TarotCard(id: 52, nameCN: "宝剑3", nameEN: "III of Swords", cardType: .minor, suit: .swords, suitRank: 3,
                 keywords: ["心碎", "痛苦", "疗愈"], energyWeight: 3,
                 uprightMeaning: "感情受到伤害、生活中出现麻烦、自怜自哀", reversedMeaning: "心理封闭、情绪不安、逃避、伤害周边的人",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "风"),
        TarotCard(id: 53, nameCN: "宝剑4", nameEN: "IV of Swords", cardType: .minor, suit: .swords, suitRank: 4,
                 keywords: ["休息", "恢复", "暂停"], energyWeight: 4,
                 uprightMeaning: "养精蓄锐、以退为进、放缓行动、留意总结", reversedMeaning: "即刻行动、投入生活、未充分准备却慌忙应对",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "风"),
        TarotCard(id: 54, nameCN: "宝剑5", nameEN: "V of Swords", cardType: .minor, suit: .swords, suitRank: 5,
                 keywords: ["冲突", "失败", "重新开始"], energyWeight: 3,
                 uprightMeaning: "矛盾冲突、不择手段伤害对方、赢得比赛却失去关系", reversedMeaning: "找到应对方法、冲突有解决的可能性、双方愿意放下武器",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "风"),
        TarotCard(id: 55, nameCN: "宝剑6", nameEN: "VI of Swords", cardType: .minor, suit: .swords, suitRank: 6,
                 keywords: ["过渡", "移动", "释放"], energyWeight: 5,
                 uprightMeaning: "伤口迟迟没能痊愈、现在没有很好的对策、未来存在更多的艰难", reversedMeaning: "深陷于困难、鲁莽地解决却忽视背后更大的问题、需要其他人的帮助或救援",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "风"),
        TarotCard(id: 56, nameCN: "宝剑7", nameEN: "VII of Swords", cardType: .minor, suit: .swords, suitRank: 7,
                 keywords: ["策略", "智慧", "隐秘"], energyWeight: 5,
                 uprightMeaning: "疏忽大意、有隐藏很深的敌人、泄密、非常手段或小伎俩无法久用", reversedMeaning: "意想不到的好运、计划不周全、掩耳盗铃",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "风"),
        TarotCard(id: 57, nameCN: "宝剑8", nameEN: "VIII of Swords", cardType: .minor, suit: .swords, suitRank: 8,
                 keywords: ["限制", "困境", "自由"], energyWeight: 3,
                 uprightMeaning: "孤立无助、陷入艰难处境、受困于想法导致行动受阻", reversedMeaning: "摆脱束缚、脱离危机、重新起步",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "风"),
        TarotCard(id: 58, nameCN: "宝剑9", nameEN: "IX of Swords", cardType: .minor, suit: .swords, suitRank: 9,
                 keywords: ["焦虑", "恐惧", "噩梦"], energyWeight: 2,
                 uprightMeaning: "精神上的恐惧、害怕、焦虑、前路不顺的预兆", reversedMeaning: "事情出现转机、逐渐摆脱困境、沉溺于过去、正视现实",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "风"),
        TarotCard(id: 59, nameCN: "宝剑10", nameEN: "X of Swords", cardType: .minor, suit: .swords, suitRank: 10,
                 keywords: ["结束", "痛苦", "新的开始"], energyWeight: 2,
                 uprightMeaning: "进展严重受阻、无路可走、面临绝境、重新归零的机会", reversedMeaning: "绝处逢生、东山再起的希望、物极必反",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "风"),
        TarotCard(id: 60, nameCN: "宝剑侍从", nameEN: "Page of Swords", cardType: .minor, suit: .swords, suitRank: 11,
                 keywords: ["求知", "分析", "真相"], energyWeight: 5,
                 uprightMeaning: "思维发散、洞察力、谨慎的判断", reversedMeaning: "短见、做事虎头蛇尾、对信息不加以过滤分析",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "风"),
        TarotCard(id: 61, nameCN: "宝剑骑士", nameEN: "Knight of Swords", cardType: .minor, suit: .swords, suitRank: 12,
                 keywords: ["行动", "激进", "野心"], energyWeight: 6,
                 uprightMeaning: "勇往直前的行动力、充满激情", reversedMeaning: "计划不周、天马行空、缺乏耐心、做事轻率、自负",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "风"),
        TarotCard(id: 62, nameCN: "宝剑王后", nameEN: "Queen of Swords", cardType: .minor, suit: .swords, suitRank: 13,
                 keywords: ["智慧", "独立", "清晰"], energyWeight: 7,
                 uprightMeaning: "理性、思考敏捷、有距离感、公正不阿", reversedMeaning: "固执、想法偏激、高傲、盛气凌人",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "风"),
        TarotCard(id: 63, nameCN: "宝剑国王", nameEN: "King of Swords", cardType: .minor, suit: .swords, suitRank: 14,
                 keywords: ["权威", "理性", "真相"], energyWeight: 8,
                 uprightMeaning: "公正、权威、领导力、冷静", reversedMeaning: "思想偏颇、强加观念、极端、不择手段",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "风"),

        // MARK: - 星币牌 (Pentacles) 14张 - 土元素
        TarotCard(id: 64, nameCN: "星币ACE", nameEN: "Ace of Pentacles", cardType: .minor, suit: .pentacles, suitRank: 1,
                 keywords: ["机遇", "繁荣", "新开始"], energyWeight: 8,
                 uprightMeaning: "新的机遇、顺利发展、物质回报", reversedMeaning: "金钱上的损失、发展不顺、物质丰富但精神虚空",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "土"),
        TarotCard(id: 65, nameCN: "星币2", nameEN: "II of Pentacles", cardType: .minor, suit: .pentacles, suitRank: 2,
                 keywords: ["平衡", "适应", "优先级"], energyWeight: 5,
                 uprightMeaning: "收支平衡、财富的流通、生活的波动与平衡", reversedMeaning: "用钱过度、难以维持平衡、面临物质的损失",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "土"),
        TarotCard(id: 66, nameCN: "星币3", nameEN: "III of Pentacles", cardType: .minor, suit: .pentacles, suitRank: 3,
                 keywords: ["合作", "技能", "团队"], energyWeight: 6,
                 uprightMeaning: "团队合作、沟通顺畅、工作熟练、关系稳定", reversedMeaning: "分工不明确、人际关系不和、专业技能不足",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "土"),
        TarotCard(id: 67, nameCN: "星币4", nameEN: "IV of Pentacles", cardType: .minor, suit: .pentacles, suitRank: 4,
                 keywords: ["守财", "安全", "控制"], energyWeight: 4,
                 uprightMeaning: "安于现状、吝啬、守财奴、财富停滞、精神匮乏", reversedMeaning: "入不敷出、奢侈无度、挥霍",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "土"),
        TarotCard(id: 68, nameCN: "星币5", nameEN: "V of Pentacles", cardType: .minor, suit: .pentacles, suitRank: 5,
                 keywords: ["困难", "援助", "坚持"], energyWeight: 3,
                 uprightMeaning: "经济危机、同甘共苦、艰难时刻", reversedMeaning: "居住问题、生活混乱、劳燕分飞",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "土"),
        TarotCard(id: 69, nameCN: "星币6", nameEN: "VI of Pentacles", cardType: .minor, suit: .pentacles, suitRank: 6,
                 keywords: ["给予", "分享", "慷慨"], energyWeight: 7,
                 uprightMeaning: "慷慨、给予、礼尚往来、财务稳定且乐观", reversedMeaning: "自私、暗藏心机、负债或在情义上亏欠于人",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "土"),
        TarotCard(id: 70, nameCN: "星币7", nameEN: "VII of Pentacles", cardType: .minor, suit: .pentacles, suitRank: 7,
                 keywords: ["耐心", "投资", "等待"], energyWeight: 5,
                 uprightMeaning: "等待时机成熟、取得阶段性成果、思考计划", reversedMeaning: "事倍功半、投资失利、踟蹰不决",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "土"),
        TarotCard(id: 71, nameCN: "星币8", nameEN: "VIII of Pentacles", cardType: .minor, suit: .pentacles, suitRank: 8,
                 keywords: ["专注", "技能", "工艺"], energyWeight: 6,
                 uprightMeaning: "工作专注、技能娴熟、进取心、做事有条理", reversedMeaning: "精力分散、工作乏味、工作产出不佳",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "土"),
        TarotCard(id: 72, nameCN: "星币9", nameEN: "IX of Pentacles", cardType: .minor, suit: .pentacles, suitRank: 9,
                 keywords: ["富足", "独立", "自足"], energyWeight: 8,
                 uprightMeaning: "事业收获、持续为自己创造有利条件、懂得理财储蓄", reversedMeaning: "失去财富、舍弃金钱追求生活、管理能力欠缺",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "土"),
        TarotCard(id: 73, nameCN: "星币10", nameEN: "X of Pentacles", cardType: .minor, suit: .pentacles, suitRank: 10,
                 keywords: ["财富", "家庭", "传承"], energyWeight: 9,
                 uprightMeaning: "团队和谐、成功的事业伙伴、家族和谐", reversedMeaning: "团队不和、投资合伙暂缓、家庭陷入不和",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "土"),
        TarotCard(id: 74, nameCN: "星币侍从", nameEN: "Page of Pentacles", cardType: .minor, suit: .pentacles, suitRank: 11,
                 keywords: ["学习", "成长", "实践"], energyWeight: 5,
                 uprightMeaning: "善于思考和学习、求知欲旺盛、与知识或者研究工作有关的好消息", reversedMeaning: "知识贫乏、自我认知不足、金钱上面临损失、视野狭窄",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "土"),
        TarotCard(id: 75, nameCN: "星币骑士", nameEN: "Knight of Pentacles", cardType: .minor, suit: .pentacles, suitRank: 12,
                 keywords: ["效率", "稳定", "责任"], energyWeight: 6,
                 uprightMeaning: "讲究效率、责任感赖、稳重、有计划", reversedMeaning: "懈怠、思想保守、发展停滞不前",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "土"),
        TarotCard(id: 76, nameCN: "星币王后", nameEN: "Queen of Pentacles", cardType: .minor, suit: .pentacles, suitRank: 13,
                 keywords: ["安全感", "滋养", "实用"], energyWeight: 7,
                 uprightMeaning: "成熟、繁荣、值得信赖、温暖、安宁", reversedMeaning: "爱慕虚荣、生活浮华、态度恶劣",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "土"),
        TarotCard(id: 77, nameCN: "星币国王", nameEN: "King of Pentacles", cardType: .minor, suit: .pentacles, suitRank: 14,
                 keywords: ["成功", "物质", "稳定"], energyWeight: 8,
                 uprightMeaning: "成功人士、追求物质、善于经营、值得信赖、成熟务实", reversedMeaning: "缺乏经济头脑、缺乏信任、管理不善、失去信赖",
                 loveActions: nil, careerActions: nil, growthActions: nil,
                 symbol: nil, element: nil, rulingPlanet: nil, zodiacSign: nil, planets: nil, season: nil, numerology: nil, meditation: nil, famousPeople: nil, elementMinor: "土")
    ]

    // MARK: - 辅助方法
    static var majorArcanaCards: [TarotCard] {
        allCards.filter { $0.cardType == .major }
    }

    static var minorArcanaCards: [TarotCard] {
        allCards.filter { $0.cardType == .minor }
    }

    static func cards(for suit: TarotSuit) -> [TarotCard] {
        allCards.filter { $0.suit == suit }
    }
}

// MARK: - Zodiac
struct Zodiac: Identifiable, Codable, Equatable {
    let id: Int
    let nameCN: String
    let symbol: String
    let dateRange: String
    let element: String
    let rulingPlanet: String
    let traits: [String]
    let challenges: [String]
    let celebrities: [String]
    let compatibleSigns: [String]
    let incompatibleSigns: [String]
    let luckyColors: [String]
    let luckyNumbers: [Int]
    let luckyDays: [String]
    let bodyParts: [String]
    let gemstone: [String]
    let meditation: String
    let affirmations: [String]

    static let allZodiacs: [Zodiac] = [
        Zodiac(id: 0, nameCN: "白羊座", symbol: "♈", dateRange: "3.21-4.19", element: "火", rulingPlanet: "火星",
               traits: ["勇敢", "充满活力", "直接", "有领导力"], challenges: ["急躁", "缺乏耐心", "自我中心"],
               celebrities: ["Lady Gaga (3.25)", "安吉丽娜·朱莉 (6.4)", "马特·达蒙 (10.8)", "柯克·道格拉斯 (12.9)"],
               compatibleSigns: ["狮子座", "射手座", "双子座"], incompatibleSigns: ["巨蟹座", "摩羯座", "天秤座"],
               luckyColors: ["红色", "鲜橙色"], luckyNumbers: [9, 6, 3], luckyDays: ["星期二"],
               bodyParts: ["头部", "脸", "眼睛"], gemstone: ["红宝石", "钻石"],
               meditation: "我以勇气和热情面对挑战", affirmations: ["我有勇气实现我的目标"]),
        Zodiac(id: 1, nameCN: "金牛座", symbol: "♉", dateRange: "4.20-5.20", element: "土", rulingPlanet: "金星",
               traits: ["稳定", "务实", "有耐心", "忠诚"], challenges: ["固执", "占有欲强", "节奏慢"],
               celebrities: ["维多利亚·贝克汉姆 (4.17)", "阿黛尔 (5.5)", "奥普拉 (1.29)", "莎朗·斯通 (8.10)"],
               compatibleSigns: ["处女座", "摩羯座", "巨蟹座"], incompatibleSigns: ["狮子座", "天蝎座", "水瓶座"],
               luckyColors: ["绿色", "粉色", "淡蓝色"], luckyNumbers: [6, 4, 2], luckyDays: ["星期五"],
               bodyParts: ["颈部", "喉咙", "甲状腺"], gemstone: ["祖母绿", "翡翠"],
               meditation: "我在宁静中创造丰盛", affirmations: ["我值得拥有生活中美好的一切"]),
        Zodiac(id: 2, nameCN: "双子座", symbol: "♊", dateRange: "5.21-6.21", element: "风", rulingPlanet: "水星",
               traits: ["好奇", "多才多艺", "善于沟通", "适应力强"], challenges: ["善变", "容易分心", "肤浅"],
               celebrities: ["玛丽莲·梦露 (6.1)", "布兰妮·斯皮尔斯 (12.2)", "阿尔·帕西诺 (4.25)", "娜塔莉·波特曼 (6.9)"],
               compatibleSigns: ["天秤座", "水瓶座", "射手座"], incompatibleSigns: ["处女座", "双鱼座", "天蝎座"],
               luckyColors: ["黄色", "浅绿色", "银色"], luckyNumbers: [5, 7, 3], luckyDays: ["星期三"],
               bodyParts: ["手臂", "手", "肺部"], gemstone: ["祖母绿", "亚历山大石"],
               meditation: "我以开放的心态拥抱变化", affirmations: ["我善于表达和沟通"]),
        Zodiac(id: 3, nameCN: "巨蟹座", symbol: "♋", dateRange: "6.22-7.22", element: "水", rulingPlanet: "月亮",
               traits: ["温柔", "有同情心", "保护性强", "记忆力强"], challenges: ["情绪化", "敏感", "依赖"],
               celebrities: ["汤姆·克鲁斯 (7.3)", "凯瑟琳·赫本 (5.12)", "张曼玉 (8.31)", "周迅 (10.18)"],
               compatibleSigns: ["天蝎座", "双鱼座", "金牛座"], incompatibleSigns: ["白羊座", "天秤座", "摩羯座"],
               luckyColors: ["白色", "银色", "浅蓝色"], luckyNumbers: [2, 3, 8], luckyDays: ["星期一"],
               bodyParts: ["胸部", "胃", "消化系统"], gemstone: ["月光石", "珍珠", "祖母绿"],
               meditation: "我以温柔和关爱守护我所爱之人", affirmations: ["我被爱包围着"]),
        Zodiac(id: 4, nameCN: "狮子座", symbol: "♌", dateRange: "7.23-8.22", element: "火", rulingPlanet: "太阳",
               traits: ["自信", "慷慨", "有创造力", "戏剧性"], challenges: ["傲慢", "需要关注", "固执"],
               celebrities: ["莱昂纳多·迪卡普里奥 (11.11)", "麦莉·赛勒斯 (11.23)", "乔布斯 (2.24)", "普京 (10.7)"],
               compatibleSigns: ["白羊座", "射手座", "双子座"], incompatibleSigns: ["金牛座", "天蝎座", "水瓶座"],
               luckyColors: ["金色", "橙色", "皇家紫"], luckyNumbers: [1, 4, 10], luckyDays: ["星期日"],
               bodyParts: ["心脏", "背部", "脊柱"], gemstone: ["红宝石", "橄榄石", "猫眼石"],
               meditation: "我以自信和热情照亮世界", affirmations: ["我值得被认可和赞赏"]),
        Zodiac(id: 5, nameCN: "处女座", symbol: "♍", dateRange: "8.23-9.22", element: "土", rulingPlanet: "水星",
               traits: ["分析", "有条理", "勤劳", "谦逊"], challenges: ["挑剔", "焦虑", "过度分析"],
               celebrities: ["碧昂丝 (9.4)", "蒂尔达·斯文顿 (11.5)", "李宗盛 (7.19)", "林青霞 (11.3)"],
               compatibleSigns: ["金牛座", "巨蟹座", "天蝎座"], incompatibleSigns: ["双子座", "射手座", "双鱼座"],
               luckyColors: ["棕色", "米色", "深绿色"], luckyNumbers: [5, 3, 7], luckyDays: ["星期三"],
               bodyParts: ["腹部", "肠道", "手"], gemstone: ["蓝宝石", "缠丝玛瑙", "红玉髓"],
               meditation: "我在秩序中寻求完美", affirmations: ["我接纳自己的不完美"]),
        Zodiac(id: 6, nameCN: "天秤座", symbol: "♎", dateRange: "9.23-10.23", element: "风", rulingPlanet: "金星",
               traits: ["和谐", "有美感", "善于社交", "公平"], challenges: ["犹豫不决", "避免冲突", "表面化"],
               celebrities: ["布拉德·皮特 (12.18)", "王菲 (8.8)", "莫奈 (11.14)", "陈道明 (4.26)"],
               compatibleSigns: ["双子座", "水瓶座", "狮子座"], incompatibleSigns: ["白羊座", "巨蟹座", "摩羯座"],
               luckyColors: ["粉色", "浅蓝色", "淡紫色"], luckyNumbers: [6, 9, 3], luckyDays: ["星期五"],
               bodyParts: ["腰部", "肾脏", "卵巢"], gemstone: ["蛋白石", "粉红电气石", "蓝宝石"],
               meditation: "我在平衡中寻找和谐", affirmations: ["我值得被公平对待"]),
        Zodiac(id: 7, nameCN: "天蝎座", symbol: "♏", dateRange: "10.24-11.22", element: "水", rulingPlanet: "冥王星",
               traits: ["深刻", "洞察力强", "有毅力", " passion"], challenges: ["嫉妒", "隐秘", "极端"],
               celebrities: ["莱昂纳多·迪卡普里奥 (11.11)", "朱莉娅·罗伯茨 (10.28)", "比尔·盖茨 (10.28)", "王思聪 (1.3)"],
               compatibleSigns: ["巨蟹座", "双鱼座", "处女座"], incompatibleSigns: ["狮子座", "天秤座", "水瓶座"],
               luckyColors: ["黑色", "深红色", "紫红色"], luckyNumbers: [8, 2, 11], luckyDays: ["星期二"],
               bodyParts: ["生殖器官", "膀胱", "直肠"], gemstone: ["托帕石", "猫眼石", "红碧玉"],
               meditation: "我以深度和洞察力穿透表象", affirmations: ["我释放过去的伤痛"]),
        Zodiac(id: 8, nameCN: "射手座", symbol: "♐", dateRange: "11.23-12.21", element: "火", rulingPlanet: "木星",
               traits: ["乐观", "爱自由", "直率", "爱冒险"], challenges: ["过度自信", "粗心", "承诺少"],
               celebrities: ["马克·扎克伯格 (5.14)", "泰勒·斯威夫特 (12.13)", "成吉思汗 (9.23)", "刘德华 (9.27)"],
               compatibleSigns: ["白羊座", "狮子座", "天秤座"], incompatibleSigns: ["双子座", "处女座", "双鱼座"],
               luckyColors: ["紫色", "蓝色", "深绿色"], luckyNumbers: [3, 7, 12], luckyDays: ["星期四"],
               bodyParts: ["肝脏", "臀部", "大腿"], gemstone: ["绿松石", "锆石", "紫水晶"],
               meditation: "我在冒险中寻找真理", affirmations: ["我拥抱生命的冒险"]),
        Zodiac(id: 9, nameCN: "摩羯座", symbol: "♑", dateRange: "12.22-1.19", element: "土", rulingPlanet: "土星",
               traits: ["自律", "有野心", "务实", "有耐心"], challenges: ["悲观", " rigid", "压抑情感"],
               celebrities: ["奥黛丽·赫本 (5.4)", "王健林 (1.24)", "周润发 (5.18)", "毛泽东 (12.26)"],
               compatibleSigns: ["金牛座", "处女座", "天蝎座"], incompatibleSigns: ["白羊座", "巨蟹座", "天秤座"],
               luckyColors: ["黑色", "棕色", "灰色"], luckyNumbers: [4, 8, 1], luckyDays: ["星期六"],
               bodyParts: ["膝盖", "骨骼", "皮肤"], gemstone: ["黑曜石", "石榴石", "青金石"],
               meditation: "我以耐心和毅力实现目标", affirmations: ["我通过自律获得成功"]),
        Zodiac(id: 10, nameCN: "水瓶座", symbol: "♒", dateRange: "1.20-2.18", element: "风", rulingPlanet: "天王星",
               traits: ["创新", "人道主义", "独立", "理性"], challenges: ["冷漠", "叛逆", "难以捉摸"],
               celebrities: ["爱因斯坦 (3.14)", "奥巴马 (8.4)", " Lady Gaga (3.25)", "周星驰 (6.22)"],
               compatibleSigns: ["天秤座", "双子座", "射手座"], incompatibleSigns: ["金牛座", "狮子座", "天蝎座"],
               luckyColors: ["蓝色", "霓虹灯色", "银色"], luckyNumbers: [4, 7, 9], luckyDays: ["星期六"],
               bodyParts: ["小腿", "循环系统", "脚踝"], gemstone: ["紫水晶", "石榴石", "黑曜石"],
               meditation: "我以智慧和创新引领未来", affirmations: ["我拥抱我的独特性"]),
        Zodiac(id: 11, nameCN: "双鱼座", symbol: "♓", dateRange: "2.19-3.20", element: "水", rulingPlanet: "海王星",
               traits: ["富有想象力", "同情心", "直觉强", "艺术性"], challenges: ["逃避现实", "优柔寡断", "容易受伤"],
               celebrities: ["爱因斯坦 (3.14)", "辛迪·克劳馥 (12.30)", "赵雅芝 (12.19)", "孙燕姿 (7.23)"],
               compatibleSigns: ["巨蟹座", "天蝎座", "金牛座"], incompatibleSigns: ["双子座", "狮子座", "射手座"],
               luckyColors: ["海蓝色", "淡紫色", "白色"], luckyNumbers: [3, 7, 12], luckyDays: ["星期四"],
               bodyParts: ["脚", "淋巴系统", "免疫系统"], gemstone: ["海蓝宝石", "月光石", "玉"],
               meditation: "我在梦境中寻找答案", affirmations: ["我信任我的直觉"])
    ]

    static func from(date: Date) -> Zodiac {
        let calendar = Calendar.current
        let month = calendar.component(.month, from: date)
        let day = calendar.component(.day, from: date)

        let zodiacIndex: Int
        switch (month, day) {
        case (3, let d) where d >= 21: zodiacIndex = 0
        case (4, let d) where d <= 19: zodiacIndex = 0
        case (4, let d) where d >= 20: zodiacIndex = 1
        case (5, let d) where d <= 20: zodiacIndex = 1
        case (5, let d) where d >= 21: zodiacIndex = 2
        case (6, let d) where d <= 21: zodiacIndex = 2
        case (6, let d) where d >= 22: zodiacIndex = 3
        case (7, let d) where d <= 22: zodiacIndex = 3
        case (7, let d) where d >= 23: zodiacIndex = 4
        case (8, let d) where d <= 22: zodiacIndex = 4
        case (8, let d) where d >= 23: zodiacIndex = 5
        case (9, let d) where d <= 22: zodiacIndex = 5
        case (9, let d) where d >= 23: zodiacIndex = 6
        case (10, let d) where d <= 23: zodiacIndex = 6
        case (10, let d) where d >= 24: zodiacIndex = 7
        case (11, let d) where d <= 22: zodiacIndex = 7
        case (11, let d) where d >= 23: zodiacIndex = 8
        case (12, let d) where d <= 21: zodiacIndex = 8
        case (12, let d) where d >= 22: zodiacIndex = 9
        case (1, let d) where d <= 19: zodiacIndex = 9
        case (1, let d) where d >= 20: zodiacIndex = 10
        case (2, let d) where d <= 18: zodiacIndex = 10
        case (2, let d) where d >= 19: zodiacIndex = 11
        default: zodiacIndex = 0
        }
        return allZodiacs[zodiacIndex]
    }
}

// MARK: - MBTI
struct MBTIType: Identifiable, Codable, Equatable {
    let id: String
    let name: String
    let alias: String
    let group: String
    let traits: [String]
    let strengths: [String]
    let blindspots: [String]
    let cognitiveTendency: String
    let famousPeople: [String]
    let communicationStyle: String
    let decisionMaking: String
    let workStyle: String
    let idealPartner: [String]
    let growth: [String]

    static let allTypes: [MBTIType] = [
        MBTIType(id: "INTJ", name: "建筑师", alias: "建筑师/思想家", group: "NT",
                 traits: ["独立", "战略思维", "理性", "有主见"],
                 strengths: ["善于分析", "有远见", "坚定", "独立思考"],
                 blindspots: ["难以理解他人情感", "过于批判", "冷漠"],
                 cognitiveTendency: "擅长构建系统性框架，用战略眼光解读牌面结构与深层逻辑",
                 famousPeople: ["伊隆·马斯克", "克里斯托弗·诺兰", "尼采", "刘慈欣"],
                 communicationStyle: "直接、简洁、注重逻辑", decisionMaking: "基于数据和逻辑分析",
                 workStyle: "独立工作、需要挑战、喜欢解决复杂问题", idealPartner: ["ENFP", "ENTP"],
                 growth: ["多倾听他人感受", "学会表达赞赏", "接受不完美的自己"]),
        MBTIType(id: "INTP", name: "逻辑学家", alias: "思想家", group: "NT",
                 traits: ["分析", "好奇", "抽象", "创新"],
                 strengths: ["善于分析", "客观", "求知欲强", "创新"],
                 blindspots: ["社交困难", "过于理论化", "拖延"],
                 cognitiveTendency: "偏好探索概念的内在逻辑，解读牌面时关注因果关系与理论结构",
                 famousPeople: ["爱因斯坦", "居里夫人", "达尔文", "霍金"],
                 communicationStyle: "喜欢深入讨论、理论性强", decisionMaking: "基于逻辑和可能性",
                 workStyle: "需要独立空间、弹性工作时间", idealPartner: ["ENTJ", "ENFJ"],
                 growth: ["走出脑海、关注现实", "按时完成任务", "表达感激"]),
        MBTIType(id: "ENTJ", name: "指挥官", alias: "指挥官/辩论家", group: "NT",
                 traits: ["果断", "领导力", "战略", "自信"],
                 strengths: ["善于决策", "有领导力", "高效", "意志坚定"],
                 blindspots: ["傲慢", "缺乏耐心", "强势"],
                 cognitiveTendency: "用目标导向思维解读牌面，追求战略最优解",
                 famousPeople: ["撒切尔夫人", "乔布斯", "奥巴马", "马云"],
                 communicationStyle: "直接、有条理、喜欢主导", decisionMaking: "快速、果断、基于事实",
                 workStyle: "目标导向、喜欢挑战、领导团队", idealPartner: ["INTP", "INFJ"],
                 growth: ["倾听他人意见", "注意语气", "学会休息"]),
        MBTIType(id: "ENTP", name: "辩论家", alias: "辩论家", group: "NT",
                 traits: ["机智", "好奇", "善于辩论", "创新"],
                 strengths: ["善于沟通", "适应力强", "创意多", "善于解决问题"],
                 blindspots: ["争论多", "难以专注", "冷漠"],
                 cognitiveTendency: "以可能性为导向，在牌面中发现连接与新的诠释角度",
                 famousPeople: ["马克·吐温", "本杰明·富兰克林", "托马斯·杰斐逊", "王健林"],
                 communicationStyle: "活泼、善于辩论、喜欢头脑风暴", decisionMaking: "基于可能性和创意",
                 workStyle: "多项目并行、灵活、喜欢新挑战", idealPartner: ["INTJ", "INFJ"],
                 growth: ["专注一件事", "避免过度争论", "关注承诺"]),
        MBTIType(id: "INFJ", name: "提倡者", alias: "提倡者", group: "NF",
                 traits: ["理想主义", "洞察力", "忠诚", "有原则"],
                 strengths: ["善于理解他人", "有远见", "坚定", "富有同理心"],
                 blindspots: ["过于理想化", "忽视自己的需求", "难以接受批评"],
                 cognitiveTendency: "深度共情意象象征，在牌面中寻找个人意义与生命方向",
                 famousPeople: ["马丁·路德·金", "纳尔逊·曼德拉", "JK罗琳", "周迅"],
                 communicationStyle: "深情、有洞察力、注重意义", decisionMaking: "基于价值观和愿景",
                 workStyle: "有意义的工作、安静环境、独处思考", idealPartner: ["ENFP", "ENTP"],
                 growth: ["设定边界", "照顾自己", "接受冲突"]),
        MBTIType(id: "INFP", name: "调停者", alias: "调停者", group: "NF",
                 traits: ["理想主义", "忠诚", "好奇", "利他"],
                 strengths: ["理解力强", "创造力", "坚持价值观", "善于倾听"],
                 blindspots: ["容易幻想", "不切实际", "优柔寡断"],
                 cognitiveTendency: "通过价值观滤镜解读牌面，洞察情感与人格的深层联系",
                 famousPeople: ["莎士比亚", "卡梅隆·迪亚兹", "约翰·列侬", "林黛玉"],
                 communicationStyle: "温柔、富有表现力、注重情感连接", decisionMaking: "基于价值观和个人原则",
                 workStyle: "需要意义、创造性工作、灵活", idealPartner: ["ENFJ", "ESFJ"],
                 growth: ["面对现实", "做决定", "表达需求"]),
        MBTIType(id: "ENFJ", name: "主角", alias: "主角", group: "NF",
                 traits: ["有魅力", "有同理心", "领导力", "热情"],
                 strengths: ["善于激励他人", "有感染力", "负责任", "善于沟通"],
                 blindspots: ["过于理想化", "忽视自己的需求", "难以批评"],
                 cognitiveTendency: "通过人际视角解读牌面，关注关系动态与他人成长",
                 famousPeople: ["马丁·路德·金", "奥普拉", "威尔·史密斯", "马云"],
                 communicationStyle: "热情、有感染力、善于激励", decisionMaking: "基于对他人的影响",
                 workStyle: "需要人际互动、帮助他人、团队合作", idealPartner: ["INFP", "ISFP"],
                 growth: ["说不", "给自己空间", "接受负面反馈"]),
        MBTIType(id: "ENFP", name: "竞选者", alias: "竞选者", group: "NF",
                 traits: ["热情", "创意", "社交", "灵活"],
                 strengths: ["善于激励", "有创意", "适应力强", "热情"],
                 blindspots: ["难以专注", "过于乐观", "冲动"],
                 cognitiveTendency: "在牌面中发现可能性与灵感，关联创意与情感价值",
                 famousPeople: ["罗宾·威廉姆斯", "金·凯瑞", "小S", "阿甘"],
                 communicationStyle: "充满热情、善于启发、善于讲故事的", decisionMaking: "基于可能性和价值观",
                 workStyle: "需要自由、多样性、创造性", idealPartner: ["INFJ", "INTJ"],
                 growth: ["专注和坚持", "控制冲动", "完成项目"]),
        MBTIType(id: "ISTJ", name: "物流师", alias: "物流师", group: "ST",
                 traits: ["可靠", "务实", "有组织", "负责"],
                 strengths: ["可靠", "善于组织", "坚持", "有责任感"],
                 blindspots: ["僵化", "难以适应变化", "过于严厉"],
                 cognitiveTendency: "务实解读牌面信息，关注可执行的历史经验与事实基础",
                 famousPeople: ["乔治·华盛顿", "希特勒", "郭台铭", "刘备"],
                 communicationStyle: "直接、简洁、注重事实", decisionMaking: "基于逻辑和过去的经验",
                 workStyle: "需要结构和秩序、清晰的目标", idealPartner: ["ESFP", "ENFP"],
                 growth: ["接受变化", "灵活思考", "表达情感"]),
        MBTIType(id: "ISFJ", name: "守护者", alias: "守护者", group: "ST",
                 traits: ["忠诚", "勤奋", "体贴", "可靠"],
                 strengths: ["善于照顾他人", "勤奋", "可靠", "有耐心"],
                 blindspots: ["忽视自己需求", "过度批评", "难以说不"],
                 cognitiveTendency: "通过关怀滤镜解读牌面，关注守护与照顾主题的现实映射",
                 famousPeople: ["碧昂丝", "杰克·伦敦", "王菲", "薛之谦"],
                 communicationStyle: "温和、体贴、注重细节", decisionMaking: "基于责任和传统",
                 workStyle: "需要稳定、帮助他人、按部就班", idealPartner: ["ESFP", "ENFP"],
                 growth: ["优先考虑自己", "接受变化", "说不"]),
        MBTIType(id: "ESTJ", name: "总裁", alias: "总裁", group: "ST",
                 traits: ["果断", "有组织", "负责", "务实"],
                 strengths: ["善于管理", "高效", "有责任感", "实际"],
                 blindspots: ["僵硬", "不够灵活", "忽视情感"],
                 cognitiveTendency: "以组织管理视角解读牌面，关注责任与秩序的执行路径",
                 famousPeople: ["希拉里·克林顿", "富兰克林", "柳传志", "董明珠"],
                 communicationStyle: "直接、有条理、喜欢发号施令", decisionMaking: "快速、基于事实",
                 workStyle: "需要结构和秩序、明确目标", idealPartner: ["ISTP", "ISFP"],
                 growth: ["关注他人感受", "接受不同意见", "学会放松"]),
        MBTIType(id: "ESFJ", name: "执政官", alias: "执政官", group: "ST",
                 traits: ["热情", "善于社交", "有责任心", "善良"],
                 strengths: ["善于帮助他人", "受欢迎", "勤劳", "有组织"],
                 blindspots: ["过于在意他人看法", "难以批评", "过于大方"],
                 cognitiveTendency: "在人际互动中解读牌面，关注关系维护与社交支持的建议",
                 famousPeople: ["泰勒·斯威夫特", "丹泽尔·华盛顿", "王健林", "汪涵"],
                 communicationStyle: "热情、友好、注重人际关系", decisionMaking: "基于社会价值观和他人期望",
                 workStyle: "需要团队合作、帮助他人、被认可", idealPartner: ["ISFP", "ISTP"],
                 growth: ["设定界限", "照顾自己需求", "接受批评"]),
        MBTIType(id: "ISTP", name: "鉴赏家", alias: "鉴赏家", group: "SP",
                 traits: ["务实", "灵活", "理性", "善于动手"],
                 strengths: ["善于解决问题", "实际", "适应力强", "冷静"],
                 blindspots: ["冷漠", "难以表达情感", "冲动"],
                 cognitiveTendency: "关注牌面中的逻辑自洽性，用工程思维拆解问题",
                 famousPeople: ["李小龙", "克林顿", "爱迪生", "周杰伦"],
                 communicationStyle: "简洁、直接、注重行动", decisionMaking: "基于逻辑和实际效果",
                 workStyle: "需要动手操作、空间、灵活", idealPartner: ["ESFJ", "ENFJ"],
                 growth: ["表达情感", "考虑他人感受", "保持联系"]),
        MBTIType(id: "ISFP", name: "探险家", alias: "探险家", group: "SP",
                 traits: ["敏感", "艺术性", "灵活", "好奇心强"],
                 strengths: ["有审美", "适应力强", "温柔", "善于观察"],
                 blindspots: ["难以决策", "容易逃避", "过于敏感"],
                 cognitiveTendency: "在感官体验中解读牌面，关注美学与感受的当下呈现",
                 famousPeople: ["莫奈", "王菲", "张国荣", "梁朝伟"],
                 communicationStyle: "温和、艺术、沉默", decisionMaking: "基于个人价值观和感受",
                 workStyle: "需要创造性表达、安静空间", idealPartner: ["ENFJ", "ESFJ"],
                 growth: ["做决定", "面对冲突", "表达自己"]),
        MBTIType(id: "ESTP", name: "企业家", alias: "企业家", group: "SP",
                 traits: ["大胆", "务实", "社交", "活跃"],
                 strengths: ["善于抓住机会", "实际", "有魅力", "适应力强"],
                 blindspots: ["冲动", "缺乏耐心", "肤浅"],
                 cognitiveTendency: "在行动与机遇中解读牌面，关注即时反馈与效果验证",
                 famousPeople: ["丘吉尔", "特朗普", "谢霆锋", "黄晓明"],
                 communicationStyle: "直接、活泼、善于讲故事", decisionMaking: "基于实际效果和即时反馈",
                 workStyle: "需要刺激、多样性、与他人互动", idealPartner: ["ISTJ", "ISFJ"],
                 growth: ["考虑后果", "耐心倾听", "专注长期"]),
        MBTIType(id: "ESFP", name: "表演者", alias: "表演者", group: "SP",
                 traits: ["热情", "社交", "乐观", "有魅力"],
                 strengths: ["有感染力", "适应力强", "实际", "善于表演"],
                 blindspots: ["难以专注", "冲动", "需要关注"],
                 cognitiveTendency: "在舞台表现中解读牌面，关注魅力呈现与情感共鸣",
                 famousPeople: ["玛丽莲·梦露", "罗宾·威廉姆斯", "小S", "王宝强"],
                 communicationStyle: "活泼、有感染力、善于娱乐", decisionMaking: "基于即时感受和实用性",
                 workStyle: "需要舞台、观众、自由", idealPartner: ["ISFJ", "ISTJ"],
                 growth: ["考虑后果", "专注", "接受责任"])
    ]

    static func from(id: String) -> MBTIType? {
        allTypes.first { $0.id == id }
    }
}