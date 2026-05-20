import SwiftUI

struct MainTabView: View {
    
    @State private var selectedTab: TabItem = .today
    
    var body: some View {
        ZStack(alignment: .bottom) {
            tabContent
            
            CustomTabBar(selectedTab: $selectedTab)
                .padding(.horizontal, 16)
                .padding(.bottom, 12)
        }
        .ignoresSafeArea(.keyboard)
    }
    
    private var tabContent: some View {
        ZStack {
            switch selectedTab {
            case .today:
                TodayView()
            case .drafts:
                DraftsView()
            case .archive:
                ArchiveView()
            case .insights:
                InsightsView()
            case .settings:
                SettingsView()
            }
        }
    }
}

#Preview {
    MainTabView()
}
