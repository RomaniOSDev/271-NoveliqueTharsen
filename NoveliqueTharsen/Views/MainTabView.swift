import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            SnippetsView()
                .tabItem {
                    Label("Snippets", systemImage: "text.bubble.fill")
                }
                .tag(0)

            CaptionsDiscoverView()
                .tabItem {
                    Label("Captions", systemImage: "square.grid.2x2.fill")
                }
                .tag(1)

            StatisticsView()
                .tabItem {
                    Label("Stats", systemImage: "chart.bar.fill")
                }
                .tag(2)

            AchievementsView()
                .tabItem {
                    Label("Achievements", systemImage: "trophy.fill")
                }
                .tag(3)

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
                .tag(4)
        }
        .tint(Color("AppPrimary"))
        .onChange(of: selectedTab) { _ in
            HapticManager.selection()
            SoundManager.tap()
        }
        .onAppear {
            configureTabBar()
        }
    }

    private func configureTabBar() {
        let appearance = UITabBarAppearance()
        appearance.configureWithTransparentBackground()
        let bg = UIColor(named: "AppBackground") ?? UIColor(red: 0.2, green: 0.231, blue: 0.392, alpha: 1)
        appearance.backgroundColor = bg.withAlphaComponent(0.92)
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }
}
