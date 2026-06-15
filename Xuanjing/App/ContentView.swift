import SwiftUI

struct ContentView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        ZStack {
            ThemeColors.deepBlack
                .ignoresSafeArea()

            if appState.showOnboarding {
                OnboardingView()
            } else {
                MainTabView()
            }
        }
    }
}

// MARK: - Main Tab View
struct MainTabView: View {
    var body: some View {
        TabView {
            TodayView()
                .tabItem {
                    Label("今日", systemImage: "sun.max.fill")
                }

            ReadingFlowView()
                .tabItem {
                    Label("选牌", systemImage: "square.fill")
                }

            HistoryView()
                .tabItem {
                    Label("历史", systemImage: "clock.fill")
                }

            EncyclopediaView()
                .tabItem {
                    Label("百科", systemImage: "book.fill")
                }
        }
        .tint(ThemeColors.palaceGold)
    }
}

#Preview {
    ContentView()
        .environmentObject(AppState())
}