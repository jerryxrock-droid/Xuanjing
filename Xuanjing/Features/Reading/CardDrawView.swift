import SwiftUI

// MARK: - Card Draw Mode
enum CardDrawMode {
    case reading
    case timing
}

struct CardDrawView: View {
    let mode: CardDrawMode
    @Binding var selectedCards: [TarotCard]
    let onComplete: () -> Void

    @State private var shuffledCards: [TarotCard] = []
    @State private var showCards = false
    @State private var selectedCardIds: Set<Int> = []

    private let selectionCount = 3
    private let positions: [DailyReading.CardPosition] = [.past, .present, .future]

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            // 标题
            VStack(spacing: Theme.Spacing.xs) {
                Text("选择你的牌")
                    .font(Theme.Fonts.title)
                    .foregroundColor(ThemeColors.moonlightSilver)

                Text("从22张大阿尔卡纳中选择\(selectionCount)张")
                    .font(Theme.Fonts.caption)
                    .foregroundColor(ThemeColors.smokeGray)
            }
            .opacity(showCards ? 1 : 0)

            // 牌面展示 - 滚动视图显示打乱后的22张牌
            ScrollView {
                LazyVGrid(columns: [
                    GridItem(.adaptive(minimum: 80, maximum: 100), spacing: Theme.Spacing.sm)
                ], spacing: Theme.Spacing.sm) {
                    ForEach(shuffledCards) { card in
                        TarotCardBack(
                            card: card,
                            isSelected: selectedCardIds.contains(card.id),
                            isDisabled: selectedCardIds.count >= selectionCount && !selectedCardIds.contains(card.id)
                        ) {
                            toggleSelection(cardId: card.id, card: card)
                        }
                        .opacity(showCards ? 1 : 0)
                    }
                }
                .padding(.horizontal, Theme.Spacing.md)
            }

            // 已选提示 - 显示选中牌的缩略图
            HStack(spacing: Theme.Spacing.md) {
                ForEach(0..<selectionCount, id: \.self) { index in
                    if index < selectedCards.count {
                        VStack(spacing: Theme.Spacing.xs) {
                            // 显示选中牌的图像
                            Image("tarot_\(selectedCards[index].id)")
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: 50, height: 80)
                                .cornerRadius(4)

                            Text(selectedCards[index].nameCN)
                                .font(.system(size: 10))
                                .foregroundColor(ThemeColors.palaceGold)

                            if mode == .reading {
                                Text(positions[index].rawValue)
                                    .font(.system(size: 8))
                                    .foregroundColor(ThemeColors.smokeGray)
                            }
                        }
                    } else {
                        VStack(spacing: Theme.Spacing.xs) {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(ThemeColors.nebulaPurple)
                                .frame(width: 50, height: 80)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 4)
                                        .stroke(ThemeColors.smokeGray.opacity(0.3), lineWidth: 1)
                                )

                            if mode == .reading {
                                Text(positions[index].rawValue)
                                    .font(.system(size: 8))
                                    .foregroundColor(ThemeColors.smokeGray)
                            }
                        }
                    }
                }
            }
            .opacity(showCards ? 1 : 0)

            Spacer()

            // 完成按钮
            Button(action: onComplete) {
                ZStack {
                    if selectedCards.count == selectionCount {
                        ThemeColors.goldGradient
                    } else {
                        ThemeColors.nebulaPurple
                    }

                    Text(buttonTitle)
                        .font(Theme.Fonts.actionText)
                        .foregroundColor(selectedCards.count == selectionCount ? ThemeColors.deepBlack : ThemeColors.smokeGray)
                }
                .frame(maxWidth: .infinity)
                .frame(height: Theme.Button.height)
                .cornerRadius(Theme.Button.cornerRadius)
            }
            .padding(.horizontal, Theme.Spacing.xl)
            .disabled(selectedCards.count != selectionCount)
            .opacity(showCards ? 1 : 0)
        }
        .padding(.top, Theme.Spacing.xxl)
        .onAppear {
            // 打乱22张牌的顺序
            shuffledCards = TarotCard.majorArcanaCards.shuffled()
            withAnimation(.easeOut(duration: 0.6)) {
                showCards = true
            }
        }
    }

    private var buttonTitle: String {
        switch mode {
        case .reading:
            return "查看今日指引"
        case .timing:
            return "确认选牌"
        }
    }

    private func toggleSelection(cardId: Int, card: TarotCard) {
        if selectedCardIds.contains(cardId) {
            selectedCardIds.remove(cardId)
            selectedCards.removeAll { $0.id == cardId }
        } else if selectedCards.count < selectionCount {
            selectedCardIds.insert(cardId)
            selectedCards.append(card)
        }
    }
}

// MARK: - Tarot Card Back
struct TarotCardBack: View {
    let card: TarotCard
    let isSelected: Bool
    let isDisabled: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                RoundedRectangle(cornerRadius: Theme.CornerRadius.small)
                    .fill(ThemeColors.nebulaPurple)
                    .frame(width: Theme.Card.width, height: Theme.Card.height)

                // 显示牌背面统一图案
                Image("tarot_card_back")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: Theme.Card.width - 4, height: Theme.Card.height - 4)
                    .cornerRadius(Theme.CornerRadius.small)
                    .opacity(isDisabled ? 0.3 : 1)
            }
            .overlay(
                RoundedRectangle(cornerRadius: Theme.CornerRadius.small)
                    .stroke(isSelected ? ThemeColors.palaceGold : ThemeColors.goldBorder, lineWidth: isSelected ? 2 : 0.5)
            )
            .shadow(color: isSelected ? ThemeColors.goldGlow : Color.clear, radius: 10)
            .offset(y: isSelected ? -12 : 0)
            .animation(.spring(response: 0.4, dampingFraction: 0.6), value: isSelected)
            .opacity(isDisabled ? 0.3 : 1)
        }
        .disabled(isDisabled)
    }
}

#Preview {
    CardDrawView(mode: .reading, selectedCards: .constant([])) {}
        .background(ThemeColors.deepBlack)
}