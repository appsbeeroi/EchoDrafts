import SwiftUI

enum TabItem: Int, CaseIterable {
    case today = 0
    case drafts = 1
    case archive = 2
    case insights = 3
    case settings = 4
    
    var title: String {
        switch self {
        case .today: return "Today"
        case .drafts: return "Drafts"
        case .archive: return "Archive"
        case .insights: return "Insights"
        case .settings: return "Settings"
        }
    }
    
    var icon: String {
        switch self {
        case .today: return "house"
        case .drafts: return "lock.doc"
        case .archive: return "archivebox"
        case .insights: return "chart.bar"
        case .settings: return "gearshape"
        }
    }
    
    var selectedIcon: String {
        switch self {
        case .today: return "house.fill"
        case .drafts: return "lock.doc.fill"
        case .archive: return "archivebox.fill"
        case .insights: return "chart.bar.fill"
        case .settings: return "gearshape.fill"
        }
    }
}

struct CustomTabBar: View {
    
    @Binding var selectedTab: TabItem
    @Namespace private var animation
    
    var body: some View {
        HStack(spacing: 0) {
            ForEach(TabItem.allCases, id: \.rawValue) { tab in
                tabButton(for: tab)
            }
        }
        .padding(.horizontal, 8)
        .padding(.top, 14)
        .padding(.bottom, 16)
        .background(tabBarBackground)
    }
    
    private func tabButton(for tab: TabItem) -> some View {
        Button {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                selectedTab = tab
            }
        } label: {
            VStack(spacing: 6) {
                ZStack {
                    if selectedTab == tab {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color(hex: "FFD700").opacity(0.3),
                                        Color(hex: "FFA500").opacity(0.1)
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .frame(width: 52, height: 36)
                            .matchedGeometryEffect(id: "tabBackground", in: animation)
                            .shadow(color: Color(hex: "FFD700").opacity(0.4), radius: 8, x: 0, y: 2)
                    }
                    
                    Image(systemName: selectedTab == tab ? tab.selectedIcon : tab.icon)
                        .font(.system(size: 20, weight: selectedTab == tab ? .semibold : .regular))
                        .foregroundStyle(
                            selectedTab == tab
                            ? LinearGradient(
                                colors: [Color(hex: "FFD700"), Color(hex: "FFA500")],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                            : LinearGradient(
                                colors: [Color.white.opacity(0.5), Color.white.opacity(0.5)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .scaleEffect(selectedTab == tab ? 1.1 : 1.0)
                }
                .frame(height: 36)
                
                Text(tab.title)
                    .font(.custom("Avenir-Medium", size: 11))
                    .foregroundColor(selectedTab == tab ? Color(hex: "FFD700") : Color.white.opacity(0.5))
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(TabButtonStyle())
    }
    
    private var tabBarBackground: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 32)
                .fill(Color(hex: "0D1B2A").opacity(0.95))
            
            RoundedRectangle(cornerRadius: 32)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.08),
                            Color.white.opacity(0.02)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            
            RoundedRectangle(cornerRadius: 32)
                .stroke(
                    LinearGradient(
                        colors: [
                            Color(hex: "FFD700").opacity(0.3),
                            Color.white.opacity(0.1),
                            Color(hex: "FFD700").opacity(0.1)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        }
        .shadow(color: Color.black.opacity(0.5), radius: 20, x: 0, y: -5)
    }
}

struct TabButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.92 : 1.0)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}

#Preview {
    ZStack {
        Color(hex: "0D1B2A")
            .ignoresSafeArea()
        
        VStack {
            Spacer()
            CustomTabBar(selectedTab: .constant(.today))
        }
    }
}
