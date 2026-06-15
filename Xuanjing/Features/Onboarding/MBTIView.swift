import SwiftUI

struct MBTIView: View {
    @Binding var selectedMBTI: String?
    let onContinue: () -> Void
    @State private var showContent = false

    private let mbtiTypes = ["INTJ", "INTP", "ENTJ", "ENTP", "INFJ", "INFP", "ENFJ", "ENFP",
                              "ISTJ", "ISFJ", "ESTJ", "ESFJ", "ISTP", "ISFP", "ESTP", "ESFP"]

    private let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]

    var body: some View {
        ZStack {
            ThemeColors.deepBlack
                .ignoresSafeArea()

            VStack(spacing: Theme.Spacing.xl) {
                Spacer()

                VStack(spacing: Theme.Spacing.sm) {
                    Text("你是什么人格类型？")
                        .font(Theme.Fonts.title)
                        .foregroundColor(ThemeColors.moonlightSilver)

                    Text("选择你的 MBTI 类型")
                        .font(Theme.Fonts.caption)
                        .foregroundColor(ThemeColors.smokeGray)
                }
                .opacity(showContent ? 1 : 0)
                .offset(y: showContent ? 0 : 20)

                // MBTI 网格
                LazyVGrid(columns: columns, spacing: Theme.Spacing.sm) {
                    ForEach(mbtiTypes, id: \.self) { type in
                        MBTIButton(
                            type: type,
                            isSelected: selectedMBTI == type
                        ) {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                                selectedMBTI = type
                            }
                        }
                    }
                }
                .padding(.horizontal, Theme.Spacing.md)
                .opacity(showContent ? 1 : 0)

                // 跳过选项
                Button(action: onContinue) {
                    Text("我不清楚我的 MBTI")
                        .font(Theme.Fonts.caption)
                        .foregroundColor(ThemeColors.smokeGray)
                }
                .opacity(showContent ? 1 : 0)

                Spacer()

                Button(action: onContinue) {
                    Text(selectedMBTI == nil ? "跳过" : "下一步")
                        .font(Theme.Fonts.actionText)
                        .foregroundColor(ThemeColors.deepBlack)
                        .frame(maxWidth: .infinity)
                        .frame(height: Theme.Button.height)
                        .background(ThemeColors.goldGradient)
                        .cornerRadius(Theme.Button.cornerRadius)
                }
                .padding(.horizontal, Theme.Spacing.xl)
                .opacity(showContent ? 1 : 0)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) {
                showContent = true
            }
        }
    }
}

// MARK: - MBTI Button
struct MBTIButton: View {
    let type: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.xs) {
                Text(type)
                    .font(.system(size: 14, weight: .semibold, design: .monospaced))

                if let mbti = MBTIType.from(id: type) {
                    Text(mbti.name)
                        .font(.system(size: 10))
                        .foregroundColor(isSelected ? ThemeColors.deepBlack.opacity(0.7) : ThemeColors.smokeGray)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 60)
            .background(isSelected ? ThemeColors.palaceGold : ThemeColors.nebulaPurple)
            .foregroundColor(isSelected ? ThemeColors.deepBlack : ThemeColors.moonlightSilver)
            .cornerRadius(Theme.CornerRadius.small)
            .overlay(
                RoundedRectangle(cornerRadius: Theme.CornerRadius.small)
                    .stroke(isSelected ? ThemeColors.palaceGold : ThemeColors.goldBorder, lineWidth: isSelected ? 2 : 0.5)
            )
        }
    }
}

#Preview {
    MBTIView(selectedMBTI: .constant(nil)) {}
        .environmentObject(AppState())
}