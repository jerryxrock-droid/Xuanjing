import SwiftUI

struct BirthdayView: View {
    @Binding var selectedDate: Date
    let onContinue: () -> Void
    @State private var showContent = false

    private var zodiac: Zodiac {
        Zodiac.from(date: selectedDate)
    }

    var body: some View {
        ZStack {
            ThemeColors.deepBlack
                .ignoresSafeArea()

            VStack(spacing: Theme.Spacing.xl) {
                Spacer()

                VStack(spacing: Theme.Spacing.sm) {
                    Text("你出生在哪天？")
                        .font(Theme.Fonts.title)
                        .foregroundColor(ThemeColors.moonlightSilver)

                    Text("选择你的生日日期")
                        .font(Theme.Fonts.caption)
                        .foregroundColor(ThemeColors.smokeGray)
                }
                .opacity(showContent ? 1 : 0)
                .offset(y: showContent ? 0 : 20)

                // 星座显示
                VStack(spacing: Theme.Spacing.md) {
                    Text(zodiac.symbol)
                        .font(.system(size: 60))
                        .foregroundColor(ThemeColors.palaceGold)

                    Text(zodiac.nameCN)
                        .font(Theme.Fonts.headline)
                        .foregroundColor(ThemeColors.palaceGold)
                }
                .opacity(showContent ? 1 : 0)
                .scaleEffect(showContent ? 1 : 0.8)

                // 日期选择器
                DatePicker(
                    "生日",
                    selection: $selectedDate,
                    in: ...Date(),
                    displayedComponents: .date
                )
                .datePickerStyle(.wheel)
                .labelsHidden()
                .colorScheme(.dark)
                .opacity(showContent ? 1 : 0)

                Spacer()

                Button(action: onContinue) {
                    Text("下一步")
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

#Preview {
    BirthdayView(selectedDate: .constant(Date())) {}
        .environmentObject(AppState())
}