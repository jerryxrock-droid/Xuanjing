import SwiftUI

struct TodayView: View {
    @EnvironmentObject var appState: AppState
    @State private var showContent = false

    @State private var selectedZodiac: Zodiac?
    @State private var selectedMBTI: MBTIType?
    @State private var showZodiacPicker = false
    @State private var showMBTIPicker = false

    private var displayZodiac: Zodiac {
        selectedZodiac ?? appState.userProfile?.zodiac ?? Zodiac.allZodiacs[0]
    }

    private var displayMBTI: MBTIType? {
        selectedMBTI ?? appState.userProfile?.mbti
    }

    var body: some View {
        NavigationStack {
            ZStack {
                ThemeColors.deepBlack
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: Theme.Spacing.lg) {
                        // 顶部身份栏
                        IdentityBar(
                            zodiac: displayZodiac,
                            mbti: displayMBTI,
                            onZodiacTap: { showZodiacPicker = true },
                            onMBTITap: { showMBTIPicker = true }
                        )

                        // 日期显示
                        DateDisplay()

                        // 今日幸运
                        LuckySection(zodiac: displayZodiac)

                        // 今日 affirm
                        AffirmationSection(zodiac: displayZodiac)

                        // 今日冥想
                        MeditationSection(zodiac: displayZodiac)

                        // 今日成长课题
                        GrowthSection(zodiac: displayZodiac, mbti: displayMBTI)

                        Spacer(minLength: Theme.Spacing.xxl)
                    }
                    .padding(.top, Theme.Spacing.md)
                }
            }
            .navigationTitle("")
            .navigationBarHidden(true)
            .sheet(isPresented: $showZodiacPicker) {
                ZodiacPickerSheet(selectedZodiac: $selectedZodiac)
            }
            .sheet(isPresented: $showMBTIPicker) {
                MBTIPickerSheet(selectedMBTI: $selectedMBTI)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) {
                showContent = true
            }
        }
        .onChange(of: selectedZodiac) { newValue in
            appState.updateTemporaryZodiac(newValue)
        }
        .onChange(of: selectedMBTI) { newValue in
            appState.updateTemporaryMBTI(newValue)
        }
    }
}

// MARK: - Identity Bar
struct IdentityBar: View {
    let zodiac: Zodiac
    let mbti: MBTIType?
    let onZodiacTap: () -> Void
    let onMBTITap: () -> Void

    var body: some View {
        HStack {
            Button(action: onZodiacTap) {
                HStack(spacing: Theme.Spacing.xs) {
                    Text(zodiac.symbol)
                        .font(.system(size: 20))

                    Text(zodiac.nameCN)
                        .font(Theme.Fonts.caption)
                        .foregroundColor(ThemeColors.moonlightSilver)

                    Image(systemName: "chevron.down")
                        .font(.system(size: 10))
                        .foregroundColor(ThemeColors.smokeGray)
                }
            }

            Spacer()

            if let mbti = mbti {
                Button(action: onMBTITap) {
                    HStack(spacing: Theme.Spacing.xs) {
                        Text(mbti.id)
                            .font(Theme.Fonts.caption)
                            .foregroundColor(ThemeColors.palaceGold)

                        Image(systemName: "chevron.down")
                            .font(.system(size: 10))
                            .foregroundColor(ThemeColors.smokeGray)
                    }
                    .padding(.horizontal, Theme.Spacing.sm)
                    .padding(.vertical, Theme.Spacing.xs)
                    .background(ThemeColors.nebulaPurple)
                    .cornerRadius(Theme.CornerRadius.small)
                }
            }
        }
        .padding(.horizontal, Theme.Spacing.md)
    }
}

// MARK: - Date Display
struct DateDisplay: View {
    var body: some View {
        Text("今日 · \(formattedDate())")
            .font(Theme.Fonts.caption)
            .foregroundColor(ThemeColors.smokeGray)
    }

    private func formattedDate() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "M月d日"
        return formatter.string(from: Date())
    }
}

// MARK: - Section Header (reused from EncyclopediaView)
struct SectionHeader: View {
    let title: String
    let systemImage: String

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: systemImage)
                .font(.system(size: 14))
                .foregroundColor(ThemeColors.palaceGold)

            Text(title)
                .font(Theme.Fonts.caption)
                .foregroundColor(ThemeColors.palaceGold)
        }
    }
}

// MARK: - Lucky Section (reuses LuckyItem from EncyclopediaView)
struct LuckySection: View {
    let zodiac: Zodiac

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            SectionHeader(title: "今日幸运", systemImage: "sparkles")

            HStack(spacing: Theme.Spacing.lg) {
                LuckyItem(
                    icon: "paintpalette.fill",
                    label: "幸运色",
                    items: zodiac.luckyColors.joined(separator: "、")
                )

                LuckyItem(
                    icon: "number",
                    label: "幸运数",
                    items: zodiac.luckyNumbers.map { String($0) }.joined(separator: "、")
                )
            }

            HStack(spacing: Theme.Spacing.lg) {
                LuckyItem(
                    icon: "calendar",
                    label: "幸运日",
                    items: zodiac.luckyDays.joined(separator: "、")
                )

                LuckyItem(
                    icon: "diamond.fill",
                    label: "幸运石",
                    items: zodiac.gemstone.joined(separator: "、")
                )
            }
        }
        .padding(Theme.Spacing.md)
        .background(ThemeColors.nebulaPurple)
        .cornerRadius(Theme.CornerRadius.large)
        .padding(.horizontal, Theme.Spacing.md)
    }
}

// MARK: - Affirmation Section
struct AffirmationSection: View {
    let zodiac: Zodiac

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            SectionHeader(title: "今日 affirm", systemImage: "heart.fill")

            Text("「\(zodiac.affirmations.first ?? "")」")
                .font(.system(size: 15, design: .serif))
                .italic()
                .foregroundColor(ThemeColors.moonlightSilver)
        }
        .padding(Theme.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(ThemeColors.nebulaPurple)
        .cornerRadius(Theme.CornerRadius.large)
        .padding(.horizontal, Theme.Spacing.md)
    }
}

// MARK: - Meditation Section
struct MeditationSection: View {
    let zodiac: Zodiac

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            SectionHeader(title: "今日冥想", systemImage: "brain.head.profile")

            Text("「\(zodiac.meditation)」")
                .font(.system(size: 15, design: .serif))
                .italic()
                .foregroundColor(ThemeColors.moonlightSilver)
        }
        .padding(Theme.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(ThemeColors.nebulaPurple)
        .cornerRadius(Theme.CornerRadius.large)
        .padding(.horizontal, Theme.Spacing.md)
    }
}

// MARK: - Growth Section
struct GrowthSection: View {
    let zodiac: Zodiac
    let mbti: MBTIType?

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            SectionHeader(title: "今日成长课题", systemImage: "arrow.up.circle.fill")

            FlowLayout(spacing: Theme.Spacing.sm) {
                ForEach(zodiac.challenges.prefix(3), id: \.self) { challenge in
                    Text(challenge)
                        .font(Theme.Fonts.caption)
                        .foregroundColor(ThemeColors.alertRed)
                        .padding(.horizontal, Theme.Spacing.md)
                        .padding(.vertical, Theme.Spacing.xs)
                        .background(ThemeColors.alertRed.opacity(0.15))
                        .cornerRadius(Theme.CornerRadius.capsule)
                }

                // MBTI 成长建议
                if let mbti = mbti {
                    ForEach(mbti.growth.prefix(2), id: \.self) { growth in
                        Text(growth)
                            .font(Theme.Fonts.caption)
                            .foregroundColor(ThemeColors.energyGreen)
                            .padding(.horizontal, Theme.Spacing.md)
                            .padding(.vertical, Theme.Spacing.xs)
                            .background(ThemeColors.energyGreen.opacity(0.15))
                            .cornerRadius(Theme.CornerRadius.capsule)
                    }
                }
            }
        }
        .padding(Theme.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(ThemeColors.nebulaPurple)
        .cornerRadius(Theme.CornerRadius.large)
        .padding(.horizontal, Theme.Spacing.md)
    }
}

// MARK: - Zodiac Picker Sheet
struct ZodiacPickerSheet: View {
    @Binding var selectedZodiac: Zodiac?
    @Environment(\.dismiss) var dismiss

    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                ThemeColors.deepBlack
                    .ignoresSafeArea()

                ScrollView {
                    LazyVGrid(columns: columns, spacing: Theme.Spacing.md) {
                        ForEach(Zodiac.allZodiacs) { zodiac in
                            Button(action: {
                                selectedZodiac = zodiac
                                dismiss()
                            }) {
                                VStack(spacing: Theme.Spacing.sm) {
                                    Text(zodiac.symbol)
                                        .font(.system(size: 36))

                                    Text(zodiac.nameCN)
                                        .font(Theme.Fonts.caption)
                                        .foregroundColor(ThemeColors.moonlightSilver)

                                    Text(zodiac.dateRange)
                                        .font(.system(size: 10))
                                        .foregroundColor(ThemeColors.smokeGray)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(Theme.Spacing.md)
                                .background(
                                    RoundedRectangle(cornerRadius: Theme.CornerRadius.medium)
                                        .stroke(
                                            selectedZodiac?.id == zodiac.id ? ThemeColors.palaceGold : ThemeColors.smokeGray.opacity(0.3),
                                            lineWidth: selectedZodiac?.id == zodiac.id ? 2 : 1
                                        )
                                )
                            }
                        }
                    }
                    .padding(Theme.Spacing.md)
                }
            }
            .navigationTitle("选择星座")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(ThemeColors.deepBlack, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        dismiss()
                    }
                    .foregroundColor(ThemeColors.smokeGray)
                }
            }
        }
    }
}

// MARK: - MBTI Picker Sheet
struct MBTIPickerSheet: View {
    @Binding var selectedMBTI: MBTIType?
    @Environment(\.dismiss) var dismiss

    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                ThemeColors.deepBlack
                    .ignoresSafeArea()

                ScrollView {
                    LazyVGrid(columns: columns, spacing: Theme.Spacing.sm) {
                        ForEach(MBTIType.allTypes) { mbti in
                            Button(action: {
                                selectedMBTI = mbti
                                dismiss()
                            }) {
                                Text(mbti.id)
                                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                                    .foregroundColor(
                                        selectedMBTI?.id == mbti.id ? ThemeColors.deepBlack : ThemeColors.moonlightSilver
                                    )
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, Theme.Spacing.sm)
                                    .background(
                                        selectedMBTI?.id == mbti.id ? ThemeColors.palaceGold : ThemeColors.nebulaPurple
                                    )
                                    .cornerRadius(Theme.CornerRadius.small)
                            }
                        }
                    }
                    .padding(Theme.Spacing.md)
                }
            }
            .navigationTitle("选择MBTI")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(ThemeColors.deepBlack, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        dismiss()
                    }
                    .foregroundColor(ThemeColors.smokeGray)
                }
            }
        }
    }
}

#Preview {
    TodayView()
        .environmentObject(AppState())
}