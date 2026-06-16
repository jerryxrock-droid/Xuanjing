import SwiftUI

struct CardRevealView: View {
    let cards: [TarotCard]
    let onComplete: (DailyReading) -> Void
    let overrideZodiac: Zodiac?
    let overrideMBTI: MBTIType?

    @State private var revealedCards: [Bool] = [false, false, false]
    @State private var allRevealed = false
    @State private var rotation: Double = 0

    private var tarotGenerator: TarotReadingGenerator? {
        guard let profile = UserDefaultsManager.shared.userProfile else { return nil }
        let zodiac = overrideZodiac ?? profile.zodiac
        let mbti = overrideMBTI ?? profile.mbti
        let positions: [DailyReading.CardPosition] = [.past, .present, .future]
        return TarotReadingGenerator(
            cards: cards,
            positions: positions,
            zodiac: zodiac,
            mbti: mbti,
            birthday: profile.birthday,
            date: Date()
        )
    }

    var body: some View {
        VStack(spacing: Theme.Spacing.xl) {
            Spacer()

            // 开牌动画区域
            HStack(spacing: Theme.Spacing.lg) {
                ForEach(0..<3, id: \.self) { index in
                    CardRevealItem(
                        card: cards[index],
                        isRevealed: revealedCards[index]
                    )
                }
            }

            Spacer()

            // 查看指引按钮
            if allRevealed {
                Button(action: completeReading) {
                    Text("查看完整指引")
                        .font(Theme.Fonts.actionText)
                        .foregroundColor(ThemeColors.deepBlack)
                        .frame(maxWidth: .infinity)
                        .frame(height: Theme.Button.height)
                        .background(ThemeColors.goldGradient)
                        .cornerRadius(Theme.Button.cornerRadius)
                }
                .padding(.horizontal, Theme.Spacing.xl)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .padding(.top, Theme.Spacing.xxl)
        .onAppear {
            revealCardsSequentially()
        }
    }

    private func revealCardsSequentially() {
        for i in 0..<3 {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.5) {
                withAnimation(.easeOut(duration: 0.3)) {
                    revealedCards[i] = true
                }

                // 触觉反馈
                let generator = UIImpactFeedbackGenerator(style: .medium)
                generator.impactOccurred()

                if i == 2 {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        allRevealed = true
                    }
                }
            }
        }
    }

    private func completeReading() {
        guard let gen = tarotGenerator else { return }
        let reading = gen.generateReading()
        onComplete(reading)
    }
}

// MARK: - Card Reveal Item
struct CardRevealItem: View {
    let card: TarotCard
    let isRevealed: Bool

    var body: some View {
        ZStack {
            if isRevealed {
                // 正面 - 显示塔罗牌图像
                VStack(spacing: Theme.Spacing.sm) {
                    Image("tarot_\(card.id)")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: Theme.Card.width, height: Theme.Card.height)
                        .cornerRadius(Theme.CornerRadius.small)

                    Text(card.nameCN)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(ThemeColors.moonlightSilver)
                }
                .frame(width: Theme.Card.width + 20, height: Theme.Card.height + 30)
            } else {
                // 背面
                RoundedRectangle(cornerRadius: Theme.CornerRadius.medium)
                    .fill(ThemeColors.nebulaPurple)
                    .frame(width: Theme.Card.width + 20, height: Theme.Card.height + 30)
                    .overlay(
                        ZStack {
                            RoundedRectangle(cornerRadius: Theme.CornerRadius.medium)
                                .stroke(ThemeColors.palaceGold.opacity(0.3), lineWidth: 1)

                            Circle()
                                .stroke(ThemeColors.palaceGold.opacity(0.2), lineWidth: 1)
                                .frame(width: 60, height: 60)
                        }
                        .padding(Theme.Spacing.sm)
                    )
            }
        }
        .rotation3DEffect(
            .degrees(isRevealed ? 0 : 180),
            axis: (x: 0, y: 1, z: 0)
        )
        .animation(.easeInOut(duration: 0.5), value: isRevealed)
    }
}

#Preview {
    CardRevealView(cards: Array(TarotCard.allCards.prefix(3)), onComplete: { _ in }, overrideZodiac: nil, overrideMBTI: nil)
        .background(ThemeColors.deepBlack)
}