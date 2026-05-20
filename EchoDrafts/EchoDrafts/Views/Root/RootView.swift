import SwiftUI

struct RootView: View {
    
    @State private var viewModel = RootViewModel()
    
    var body: some View {
        ZStack {
            if viewModel.hasSeenOnboarding {
                MainTabView()
            } else {
                OnboardingView()
            }
        }
        .animation(.easeInOut(duration: 0.4), value: viewModel.hasSeenOnboarding)
    }
}

#Preview {
    RootView()
}
