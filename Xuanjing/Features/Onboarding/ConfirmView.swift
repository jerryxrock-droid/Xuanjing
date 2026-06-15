import SwiftUI

struct ConfirmView: View {
    let zodiac: Zodiac
    let mbti: MBTIType?
    let onStart: () -> Void
    @State private var showContent = false

    var body: some View {
        ZStack {
            ThemeColors.deepBlack
                .ignoresSafeArea()

            VStack(spacing: Theme.Spacing.xxl) {
                Spacer()

                                              VStack(spacing: Theme.Spacing.lg) {
                    // 星座符号
                    Text(zodiac.symbol)
                        .font(.system(size: 80))
                        .foregroundColor(ThemeColors.palaceGold)
                        .opacity(showContent ? 1 : 0)
                        .scaleEffect(showContent ? 1 : 0.5)

                    // 身份文字
                    VStack(spacing: Theme.Spacing.sm) {
                        Text("你是")
                            .font(Theme.Fonts.body)
                            .foregroundColor(ThemeColors.smokeGray)

                        HStack(spacing: Theme.Spacing.md) {
                            Text(zodiac.nameCN)
                                .font(Theme.Fonts.largeTitle)
                                .foregroundColor(ThemeColors.palaceGold)

                            if let mbti = mbti {
                                Text("·")
                                    .foregroundColor(ThemeColors.smokeGray)

                                Text(mbti.id)
                                    .font(Theme.Fonts.largeTitle)
                                    .foregroundColor(ThemeColors.palaceGold)
                            } else {
                                Text("·")
                                    .foregroundColor(ThemeColors.smokeGray)

                                Text("探索中")
                                    .font(Theme.Fonts.title)
                                    .foregroundColor(ThemeColors.smokeGray)
                            }
                        }
                    }
                    .opacity(showContent ? 1 : 0)
                    .offset(y: showContent ? 0 : 30)
                }

                Spacer()

                Button(action: onStart) {
                    Text("开始我的第一次探索")
                        .font(Theme.Fonts.actionText)
                        .foregroundColor(ThemeColors.deepBlack)
                        .frame(maxWidth: .infinity)
                        .frame(height: Theme.Button.height)
                        .background(ThemeColors.goldGradient)
                        .cornerRadius(Theme.Button.cornerRadius)
                }
                .padding(.horizontal, Theme.Spacing.xl)
                .opacity(showContent ? 1 : 0)
                .padding(.bottom, Theme.Spacing.xxl)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.8).delay(0.2)) {
                showContent = true
            }
        }
    }
}

#Preview {
    ConfirmView(
        zodiac: Zodiac.allZodiacs[0],
        mbti: MBTIType.allTypes[0]
    ) {}
}