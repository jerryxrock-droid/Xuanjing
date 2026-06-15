import SwiftUI

struct EncyclopediaView: View {
    @State private var selectedTab = 0

    var body: some View {
        NavigationStack {
            ZStack {
                ThemeColors.deepBlack
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    Picker("百科", selection: $selectedTab) {
                        Text("星座").tag(0)
                        Text("MBTI").tag(1)
                        Text("意象牌").tag(2)
                    }
                    .pickerStyle(.segmented)
                    .padding(Theme.Spacing.md)

                    TabView(selection: $selectedTab) {
                        ZodiacListView().tag(0)
                        MBTIListView().tag(1)
                        TarotListView().tag(2)
                    }
                    .tabViewStyle(.page(indexDisplayMode: .never))
                }
            }
            .navigationTitle("百科")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(ThemeColors.deepBlack, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .tint(ThemeColors.palaceGold)
    }
}

// MARK: - Zodiac List View
struct ZodiacListView: View {
    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible())
    ]

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: Theme.Spacing.md) {
                ForEach(Zodiac.allZodiacs) { zodiac in
                    NavigationLink(destination: ZodiacDetailView(zodiac: zodiac)) {
                        ZodiacCard(zodiac: zodiac)
                    }
                }
            }
            .padding(Theme.Spacing.md)
        }
    }
}

struct ZodiacCard: View {
    let zodiac: Zodiac

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Text(zodiac.symbol)
                .font(.system(size: 40))

            Text(zodiac.nameCN)
                .font(Theme.Fonts.headline)
                .foregroundColor(ThemeColors.moonlightSilver)

            Text(zodiac.dateRange)
                .font(Theme.Fonts.caption)
                .foregroundColor(ThemeColors.smokeGray)

            Text(zodiac.element)
                .font(.system(size: 10))
                .foregroundColor(ThemeColors.palaceGold)
                .padding(.horizontal, Theme.Spacing.sm)
                .padding(.vertical, Theme.Spacing.xs)
                .background(ThemeColors.nebulaPurple)
                .cornerRadius(Theme.CornerRadius.small)
        }
        .padding(Theme.Spacing.md)
        .frame(maxWidth: .infinity)
        .background(ThemeColors.nebulaPurple)
        .cornerRadius(Theme.CornerRadius.large)
    }
}

// MARK: - Zodiac Detail View
struct ZodiacDetailView: View {
    let zodiac: Zodiac

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                // 头部
                VStack(spacing: Theme.Spacing.md) {
                    Text(zodiac.symbol)
                        .font(.system(size: 60))
                        .foregroundColor(ThemeColors.palaceGold)

                    Text(zodiac.nameCN)
                        .font(Theme.Fonts.largeTitle)
                        .foregroundColor(ThemeColors.palaceGold)

                    Text(zodiac.dateRange)
                        .font(Theme.Fonts.body)
                        .foregroundColor(ThemeColors.smokeGray)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, Theme.Spacing.lg)

                // 基础信息
                InfoSection(title: "基础信息") {
                    InfoRow(label: "元素", value: zodiac.element)
                    InfoRow(label: "守护星", value: zodiac.rulingPlanet)
                }

                // 正面特质
                InfoSection(title: "性格特质") {
                    FlowLayout(spacing: Theme.Spacing.sm) {
                        ForEach(zodiac.traits, id: \.self) { trait in
                            Text(trait)
                                .font(Theme.Fonts.caption)
                                .foregroundColor(ThemeColors.moonlightSilver)
                                .padding(.horizontal, Theme.Spacing.md)
                                .padding(.vertical, Theme.Spacing.sm)
                                .background(ThemeColors.nebulaPurple)
                                .cornerRadius(Theme.CornerRadius.capsule)
                        }
                    }
                }

                // 挑战特质
                InfoSection(title: "成长挑战") {
                    FlowLayout(spacing: Theme.Spacing.sm) {
                        ForEach(zodiac.challenges, id: \.self) { challenge in
                            Text(challenge)
                                .font(Theme.Fonts.caption)
                                .foregroundColor(ThemeColors.alertRed)
                                .padding(.horizontal, Theme.Spacing.md)
                                .padding(.vertical, Theme.Spacing.sm)
                                .background(ThemeColors.alertRed.opacity(0.15))
                                .cornerRadius(Theme.CornerRadius.capsule)
                        }
                    }
                }

                // 幸运相关
                InfoSection(title: "幸运资讯") {
                    HStack(spacing: Theme.Spacing.md) {
                        LuckyItem(icon: "paintpalette.fill", label: "幸运色", items: zodiac.luckyColors.joined(separator: "、"))
                        LuckyItem(icon: "number", label: "幸运数", items: zodiac.luckyNumbers.map { String($0) }.joined(separator: "、"))
                    }
                    HStack(spacing: Theme.Spacing.md) {
                        LuckyItem(icon: "calendar", label: "幸运日", items: zodiac.luckyDays.joined(separator: "、"))
                        LuckyItem(icon: "diamond.fill", label: "幸运石", items: zodiac.gemstone.joined(separator: "、"))
                    }
                }

                // 相配星座
                InfoSection(title: "相配星座") {
                    HStack(spacing: Theme.Spacing.sm) {
                        ForEach(zodiac.compatibleSigns, id: \.self) { sign in
                            Text(sign)
                                .font(Theme.Fonts.caption)
                                .foregroundColor(ThemeColors.energyGreen)
                                .padding(.horizontal, Theme.Spacing.md)
                                .padding(.vertical, Theme.Spacing.sm)
                                .background(ThemeColors.energyGreen.opacity(0.15))
                                .cornerRadius(Theme.CornerRadius.capsule)
                        }
                    }
                }

                // 相克星座
                if !zodiac.incompatibleSigns.isEmpty {
                    InfoSection(title: "相克星座") {
                        HStack(spacing: Theme.Spacing.sm) {
                            ForEach(zodiac.incompatibleSigns, id: \.self) { sign in
                                Text(sign)
                                    .font(Theme.Fonts.caption)
                                    .foregroundColor(ThemeColors.alertRed)
                                    .padding(.horizontal, Theme.Spacing.md)
                                    .padding(.vertical, Theme.Spacing.sm)
                                    .background(ThemeColors.alertRed.opacity(0.15))
                                    .cornerRadius(Theme.CornerRadius.capsule)
                            }
                        }
                    }
                }

                // 代表名人
                if !zodiac.celebrities.isEmpty {
                    InfoSection(title: "代表名人") {
                        FlowLayout(spacing: Theme.Spacing.sm) {
                            ForEach(zodiac.celebrities, id: \.self) { celebrity in
                                Text(celebrity)
                                    .font(Theme.Fonts.caption)
                                    .foregroundColor(ThemeColors.moonlightSilver)
                                    .padding(.horizontal, Theme.Spacing.md)
                                    .padding(.vertical, Theme.Spacing.sm)
                                    .background(ThemeColors.nebulaPurple)
                                    .cornerRadius(Theme.CornerRadius.capsule)
                            }
                        }
                    }
                }

                // 冥想语
                if !zodiac.meditation.isEmpty {
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        Text("冥想语")
                            .font(Theme.Fonts.caption)
                            .foregroundColor(ThemeColors.smokeGray)

                        Text("「\(zodiac.meditation)」")
                            .font(.system(size: 14, design: .serif))
                            .italic()
                            .foregroundColor(ThemeColors.palaceGold)
                    }
                    .padding(Theme.Spacing.md)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(ThemeColors.nebulaPurple)
                    .cornerRadius(Theme.CornerRadius.large)
                }

                Spacer(minLength: Theme.Spacing.xxl)
            }
            .padding(Theme.Spacing.md)
        }
        .background(ThemeColors.deepBlack)
        .navigationTitle(zodiac.nameCN)
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - MBTI List View
struct MBTIListView: View {
    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: Theme.Spacing.sm) {
                ForEach(MBTIType.allTypes) { mbti in
                    NavigationLink(destination: MBTIDetailView(mbti: mbti)) {
                        MBTICard(mbti: mbti)
                    }
                }
            }
            .padding(Theme.Spacing.md)
        }
    }
}

struct MBTICard: View {
    let mbti: MBTIType

    var groupColor: Color {
        switch mbti.group {
        case "NT": return Color.purple
        case "NF": return Color.blue
        case "ST": return Color.green
        case "SP": return Color.orange
        default: return ThemeColors.palaceGold
        }
    }

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            Image(mbti.id)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(height: 60)

            Text(mbti.id)
                .font(.system(size: 12, weight: .bold, design: .monospaced))
                .foregroundColor(ThemeColors.palaceGold)

            Text(mbti.name)
                .font(.system(size: 9))
                .foregroundColor(ThemeColors.moonlightSilver)
        }
        .padding(Theme.Spacing.sm)
        .frame(maxWidth: .infinity)
        .background(ThemeColors.nebulaPurple)
        .cornerRadius(Theme.CornerRadius.small)
        .overlay(
            RoundedRectangle(cornerRadius: Theme.CornerRadius.small)
                .stroke(groupColor.opacity(0.3), lineWidth: 1)
        )
    }
}

// MARK: - MBTI Detail View
struct MBTIDetailView: View {
    let mbti: MBTIType

    var groupColor: Color {
        switch mbti.group {
        case "NT": return Color.purple
        case "NF": return Color.blue
        case "ST": return Color.green
        case "SP": return Color.orange
        default: return ThemeColors.palaceGold
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                // 头部
                VStack(spacing: Theme.Spacing.md) {
                    Image(mbti.id)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(height: 120)

                    Text(mbti.id)
                        .font(.system(size: 32, weight: .bold, design: .monospaced))
                        .foregroundColor(ThemeColors.palaceGold)

                    Text(mbti.name)
                        .font(Theme.Fonts.title)
                        .foregroundColor(ThemeColors.moonlightSilver)

                    Text(mbti.alias)
                        .font(Theme.Fonts.body)
                        .foregroundColor(ThemeColors.smokeGray)

                    Text("分组: \(mbti.group)")
                        .font(Theme.Fonts.caption)
                        .foregroundColor(groupColor)
                        .padding(.horizontal, Theme.Spacing.md)
                        .padding(.vertical, Theme.Spacing.xs)
                        .background(groupColor.opacity(0.2))
                        .cornerRadius(Theme.CornerRadius.capsule)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, Theme.Spacing.lg)

                // 沟通风格
                InfoSection(title: "沟通风格") {
                    Text(mbti.communicationStyle)
                        .font(Theme.Fonts.body)
                        .foregroundColor(ThemeColors.moonlightSilver)
                }

                // 决策方式
                InfoSection(title: "决策方式") {
                    Text(mbti.decisionMaking)
                        .font(Theme.Fonts.body)
                        .foregroundColor(ThemeColors.moonlightSilver)
                }

                // 工作风格
                InfoSection(title: "工作风格") {
                    Text(mbti.workStyle)
                        .font(Theme.Fonts.body)
                        .foregroundColor(ThemeColors.moonlightSilver)
                }

                // 理想伴侣
                if !mbti.idealPartner.isEmpty {
                    InfoSection(title: "理想伴侣") {
                        HStack(spacing: Theme.Spacing.sm) {
                            ForEach(mbti.idealPartner, id: \.self) { partner in
                                Text(partner)
                                    .font(Theme.Fonts.caption)
                                    .foregroundColor(ThemeColors.palaceGold)
                                    .padding(.horizontal, Theme.Spacing.md)
                                    .padding(.vertical, Theme.Spacing.sm)
                                    .background(ThemeColors.nebulaPurple)
                                    .cornerRadius(Theme.CornerRadius.capsule)
                            }
                        }
                    }
                }

                // 特质
                InfoSection(title: "核心特质") {
                    FlowLayout(spacing: Theme.Spacing.sm) {
                        ForEach(mbti.traits, id: \.self) { trait in
                            Text(trait)
                                .font(Theme.Fonts.caption)
                                .foregroundColor(ThemeColors.moonlightSilver)
                                .padding(.horizontal, Theme.Spacing.md)
                                .padding(.vertical, Theme.Spacing.sm)
                                .background(ThemeColors.nebulaPurple)
                                .cornerRadius(Theme.CornerRadius.capsule)
                        }
                    }
                }

                // 优势
                InfoSection(title: "优势") {
                    FlowLayout(spacing: Theme.Spacing.sm) {
                        ForEach(mbti.strengths, id: \.self) { strength in
                            Text(strength)
                                .font(Theme.Fonts.caption)
                                .foregroundColor(ThemeColors.energyGreen)
                                .padding(.horizontal, Theme.Spacing.md)
                                .padding(.vertical, Theme.Spacing.sm)
                                .background(ThemeColors.energyGreen.opacity(0.15))
                                .cornerRadius(Theme.CornerRadius.capsule)
                        }
                    }
                }

                // 盲点
                InfoSection(title: "盲点") {
                    FlowLayout(spacing: Theme.Spacing.sm) {
                        ForEach(mbti.blindspots, id: \.self) { blindspot in
                            Text(blindspot)
                                .font(Theme.Fonts.caption)
                                .foregroundColor(ThemeColors.alertRed)
                                .padding(.horizontal, Theme.Spacing.md)
                                .padding(.vertical, Theme.Spacing.sm)
                                .background(ThemeColors.alertRed.opacity(0.15))
                                .cornerRadius(Theme.CornerRadius.capsule)
                        }
                    }
                }

                // 成长建议
                if !mbti.growth.isEmpty {
                    InfoSection(title: "成长建议") {
                        FlowLayout(spacing: Theme.Spacing.sm) {
                            ForEach(mbti.growth, id: \.self) { tip in
                                Text(tip)
                                    .font(Theme.Fonts.caption)
                                    .foregroundColor(ThemeColors.palaceGold)
                                    .padding(.horizontal, Theme.Spacing.md)
                                    .padding(.vertical, Theme.Spacing.sm)
                                    .background(ThemeColors.palaceGold.opacity(0.15))
                                    .cornerRadius(Theme.CornerRadius.capsule)
                            }
                        }
                    }
                }

                // 认知倾向
                InfoSection(title: "在探索中的认知倾向") {
                    Text(mbti.cognitiveTendency)
                        .font(Theme.Fonts.body)
                        .foregroundColor(ThemeColors.moonlightSilver)
                }

                // 代表名人
                if !mbti.famousPeople.isEmpty {
                    InfoSection(title: "代表名人") {
                        FlowLayout(spacing: Theme.Spacing.sm) {
                            ForEach(mbti.famousPeople, id: \.self) { person in
                                Text(person)
                                    .font(Theme.Fonts.caption)
                                    .foregroundColor(ThemeColors.moonlightSilver)
                                    .padding(.horizontal, Theme.Spacing.md)
                                    .padding(.vertical, Theme.Spacing.sm)
                                    .background(ThemeColors.nebulaPurple)
                                    .cornerRadius(Theme.CornerRadius.capsule)
                            }
                        }
                    }
                }

                Spacer(minLength: Theme.Spacing.xxl)
            }
            .padding(Theme.Spacing.md)
        }
        .background(ThemeColors.deepBlack)
        .navigationTitle(mbti.id)
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Tarot List View
struct TarotListView: View {
    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: Theme.Spacing.md) {
                ForEach(TarotCard.majorArcanaCards) { card in
                    NavigationLink(destination: TarotDetailView(card: card)) {
                        TarotCardListItem(card: card)
                    }
                }
            }
            .padding(Theme.Spacing.md)
        }
    }
}

struct TarotCardListItem: View {
    let card: TarotCard

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            ZStack {
                RoundedRectangle(cornerRadius: Theme.CornerRadius.small)
                    .fill(ThemeColors.nebulaPurple)
                    .frame(width: 70, height: 100)

                Image("tarot_\(card.id)")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 60, height: 90)
            }

            Text(card.nameCN)
                .font(.system(size: 11))
                .foregroundColor(ThemeColors.moonlightSilver)

            Text(card.nameEN)
                .font(.system(size: 9))
                .foregroundColor(ThemeColors.smokeGray)
        }
    }
}

// MARK: - Tarot Detail View
struct TarotDetailView: View {
    let card: TarotCard

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                // 头部
                VStack(spacing: Theme.Spacing.md) {
                    ZStack {
                        RoundedRectangle(cornerRadius: Theme.CornerRadius.medium)
                            .fill(ThemeColors.nebulaPurple)
                            .frame(width: 120, height: 180)

                        Image("tarot_\(card.id)")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 110, height: 170)
                            .cornerRadius(Theme.CornerRadius.small)
                    }

                    Text(card.nameCN)
                        .font(Theme.Fonts.largeTitle)
                        .foregroundColor(ThemeColors.palaceGold)

                    Text(card.nameEN)
                        .font(.system(size: 14, weight: .light, design: .serif))
                        .italic()
                        .foregroundColor(ThemeColors.smokeGray)

                    // 关键词
                    FlowLayout(spacing: Theme.Spacing.sm) {
                        ForEach(card.keywords, id: \.self) { keyword in
                            Text(keyword)
                                .font(Theme.Fonts.caption)
                                .foregroundColor(ThemeColors.moonlightSilver)
                                .padding(.horizontal, Theme.Spacing.md)
                                .padding(.vertical, Theme.Spacing.sm)
                                .background(ThemeColors.nebulaPurple)
                                .cornerRadius(Theme.CornerRadius.capsule)
                        }
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, Theme.Spacing.lg)

                // 基础信息
                InfoSection(title: "基础信息") {
                    HStack(spacing: Theme.Spacing.lg) {
                        InfoRow(label: "元素", value: card.element ?? card.elementMinor ?? "")
                        InfoRow(label: "守护星", value: card.rulingPlanet ?? "")
                    }
                    HStack(spacing: Theme.Spacing.lg) {
                        InfoRow(label: "关联星座", value: card.zodiacSign ?? "")
                        InfoRow(label: "季节", value: card.season ?? "")
                    }
                    HStack(spacing: Theme.Spacing.lg) {
                        InfoRow(label: "行星", value: card.planets ?? "")
                        InfoRow(label: "数字", value: card.numerology ?? "")
                    }
                }

                // 正位含义
                InfoSection(title: "正位含义") {
                    Text(card.uprightMeaning)
                        .font(Theme.Fonts.body)
                        .foregroundColor(ThemeColors.moonlightSilver)
                }

                // 逆位含义
                InfoSection(title: "逆位含义") {
                    Text(card.reversedMeaning)
                        .font(Theme.Fonts.body)
                        .foregroundColor(ThemeColors.alertRed)
                }

                // 冥想语
                if let meditation = card.meditation, !meditation.isEmpty {
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        Text("冥想语")
                            .font(Theme.Fonts.caption)
                            .foregroundColor(ThemeColors.smokeGray)

                        Text("「\(meditation)」")
                            .font(.system(size: 14, design: .serif))
                            .italic()
                            .foregroundColor(ThemeColors.palaceGold)
                    }
                    .padding(Theme.Spacing.md)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(ThemeColors.nebulaPurple)
                    .cornerRadius(Theme.CornerRadius.large)
                }

                // 行动建议
                InfoSection(title: "今日行动建议") {
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        ActionSuggestionRow(icon: "heart.fill", label: "情感", actions: card.loveActions ?? [])
                        ActionSuggestionRow(icon: "star.fill", label: "事业", actions: card.careerActions ?? [])
                        ActionSuggestionRow(icon: "arrow.up.circle.fill", label: "成长", actions: card.growthActions ?? [])
                    }
                }

                // 能量权重
                HStack {
                    Text("能量权重:")
                        .font(Theme.Fonts.caption)
                        .foregroundColor(ThemeColors.smokeGray)

                    ForEach(0..<card.energyWeight, id: \.self) { _ in
                        Image(systemName: "star.fill")
                            .font(.system(size: 10))
                            .foregroundColor(ThemeColors.palaceGold)
                    }
                    ForEach(0..<(10 - card.energyWeight), id: \.self) { _ in
                        Image(systemName: "star")
                            .font(.system(size: 10))
                            .foregroundColor(ThemeColors.smokeGray)
                    }
                }
                .padding(Theme.Spacing.md)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(ThemeColors.nebulaPurple)
                .cornerRadius(Theme.CornerRadius.large)

                // 代表名人
                if let famousPeople = card.famousPeople, !famousPeople.isEmpty {
                    InfoSection(title: "代表名人") {
                        FlowLayout(spacing: Theme.Spacing.sm) {
                            ForEach(famousPeople, id: \.self) { person in
                                Text(person)
                                    .font(Theme.Fonts.caption)
                                    .foregroundColor(ThemeColors.moonlightSilver)
                                    .padding(.horizontal, Theme.Spacing.md)
                                    .padding(.vertical, Theme.Spacing.sm)
                                    .background(ThemeColors.nebulaPurple)
                                    .cornerRadius(Theme.CornerRadius.capsule)
                            }
                        }
                    }
                }

                Spacer(minLength: Theme.Spacing.xxl)
            }
            .padding(Theme.Spacing.md)
        }
        .background(ThemeColors.deepBlack)
        .navigationTitle(card.nameCN)
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Helper Views
struct InfoSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text(title)
                .font(Theme.Fonts.caption)
                .foregroundColor(ThemeColors.smokeGray)

            content
        }
        .padding(Theme.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(ThemeColors.nebulaPurple)
        .cornerRadius(Theme.CornerRadius.large)
    }
}

struct InfoRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .font(Theme.Fonts.caption)
                .foregroundColor(ThemeColors.smokeGray)

            Spacer()

            Text(value)
                .font(Theme.Fonts.body)
                .foregroundColor(ThemeColors.moonlightSilver)
        }
    }
}

struct LuckyItem: View {
    let icon: String
    let label: String
    let items: String

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            HStack(spacing: Theme.Spacing.xs) {
                Image(systemName: icon)
                    .font(.system(size: 12))
                    .foregroundColor(ThemeColors.palaceGold)
                Text(label)
                    .font(.system(size: 10))
                    .foregroundColor(ThemeColors.smokeGray)
            }
            Text(items)
                .font(Theme.Fonts.caption)
                .foregroundColor(ThemeColors.moonlightSilver)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct ActionSuggestionRow: View {
    let icon: String
    let label: String
    let actions: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            HStack(spacing: Theme.Spacing.xs) {
                Image(systemName: icon)
                    .font(.system(size: 12))
                    .foregroundColor(ThemeColors.palaceGold)
                Text(label)
                    .font(Theme.Fonts.caption)
                    .foregroundColor(ThemeColors.palaceGold)
            }

            ForEach(actions, id: \.self) { action in
                Text("• \(action)")
                    .font(.system(size: 13))
                    .foregroundColor(ThemeColors.moonlightSilver)
            }
        }
        .padding(.vertical, Theme.Spacing.xs)
    }
}

// MARK: - Flow Layout
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(in: proposal.width ?? 0, subviews: subviews, spacing: spacing)
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(in: bounds.width, subviews: subviews, spacing: spacing)
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX + result.positions[index].x,
                                      y: bounds.minY + result.positions[index].y),
                          proposal: .unspecified)
        }
    }

    struct FlowResult {
        var size: CGSize = .zero
        var positions: [CGPoint] = []

        init(in maxWidth: CGFloat, subviews: Subviews, spacing: CGFloat) {
            var x: CGFloat = 0
            var y: CGFloat = 0
            var rowHeight: CGFloat = 0

            for subview in subviews {
                let size = subview.sizeThatFits(.unspecified)
                if x + size.width > maxWidth && x > 0 {
                    x = 0
                    y += rowHeight + spacing
                    rowHeight = 0
                }
                positions.append(CGPoint(x: x, y: y))
                rowHeight = max(rowHeight, size.height)
                x += size.width + spacing
            }

            self.size = CGSize(width: maxWidth, height: y + rowHeight)
        }
    }
}

#Preview {
    EncyclopediaView()
}