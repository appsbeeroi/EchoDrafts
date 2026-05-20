import SwiftUI

struct OnboardingView: View {
    
    @State private var viewModel = OnboardingViewModel()
    @State private var imageScale: CGFloat = 0.8
    @State private var imageOpacity: Double = 0
    @State private var textOpacity: Double = 0
    
    var body: some View {
        ZStack {
            backgroundLayer
            
            VStack(spacing: 0) {
                headerSection
                
                Spacer()
                
                pageContent
                
                Spacer()
                
                bottomSection
            }
            .padding(.horizontal, 24)
        }
        .ignoresSafeArea()
        .onChange(of: viewModel.currentPage) { _, _ in
            animatePageTransition()
        }
        .onAppear {
            animatePageTransition()
        }
    }
    
    private var backgroundLayer: some View {
        Image("bg_drafts_1")
            .resizable()
            .ignoresSafeArea()
            .overlay {
                Color.black.opacity(0.5)
                    .ignoresSafeArea()
            }
    }
    
    private var headerSection: some View {
        HStack {
            progressIndicator
            
            Spacer()
            
            skipButton
        }
        .padding(.top, 60)
    }
    
    private var progressIndicator: some View {
        HStack(spacing: 8) {
            ForEach(0..<viewModel.pages.count, id: \.self) { index in
                Capsule()
                    .fill(index <= viewModel.currentPage ? Color(hex: "FFD700") : Color.white.opacity(0.3))
                    .frame(width: index == viewModel.currentPage ? 24 : 8, height: 8)
                    .animation(.easeInOut(duration: 0.3), value: viewModel.currentPage)
            }
        }
    }
    
    private var skipButton: some View {
        Button {
            viewModel.skipOnboarding()
        } label: {
            Text("Skip")
                .font(.custom("Avenir-Medium", size: 16))
                .foregroundColor(Color.white.opacity(0.7))
        }
        .opacity(viewModel.isLastPage ? 0 : 1)
    }
    
    private var pageContent: some View {
        VStack(spacing: 32) {
            imageSection
            textSection
        }
    }
    
    private var imageSection: some View {
        ZStack {
            if viewModel.pages[viewModel.currentPage].decorVisible {
                decorElements
            }
            
            Image(viewModel.pages[viewModel.currentPage].imageName)
                .resizable()
                .frame(width: 200, height: 200)
                .scaleEffect(imageScale)
                .opacity(imageOpacity)
        }
        .frame(height: 260)
    }
    
    private var decorElements: some View {
        ZStack {
            Image("decor_echo_spark_1")
                .resizable()
                .frame(width: 60, height: 60)
                .offset(x: -100, y: -80)
                .opacity(0.6)
            
            Image("decor_echo_spark_1")
                .resizable()
                .frame(width: 40, height: 40)
                .offset(x: 110, y: -60)
                .opacity(0.4)
            
            Image("decor_echo_spark_1")
                .resizable()
                .frame(width: 50, height: 50)
                .offset(x: 90, y: 90)
                .opacity(0.5)
        }
    }
    
    private var textSection: some View {
        VStack(spacing: 16) {
            Text(viewModel.pages[viewModel.currentPage].title)
                .font(.custom("Avenir-Heavy", size: 28))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color(hex: "FFD700"), Color(hex: "FFA500")],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .multilineTextAlignment(.center)
            
            Text(viewModel.pages[viewModel.currentPage].subtitle)
                .font(.custom("Avenir-Medium", size: 17))
                .foregroundColor(Color.white.opacity(0.8))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .opacity(textOpacity)
        .padding(.horizontal, 16)
    }
    
    private var bottomSection: some View {
        VStack(spacing: 20) {
            navigationButtons
            pageIndicatorDots
        }
        .padding(.bottom, 50)
    }
    
    private var navigationButtons: some View {
        HStack(spacing: 16) {
            if viewModel.currentPage > 0 {
                backButton
            }
            
            nextButton
        }
    }
    
    private var backButton: some View {
        Button {
            viewModel.previousPage()
        } label: {
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white.opacity(0.1))
                    .frame(width: 56, height: 56)
                    .overlay {
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.white.opacity(0.2), lineWidth: 1)
                    }
                
                Image(systemName: "chevron.left")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.white)
            }
        }
    }
    
    private var nextButton: some View {
        Button {
            viewModel.nextPage()
        } label: {
            ZStack {
                Image("button_primary_gold_1")
                    .resizable()
                    .frame(width: 240, height: 56)
                
                HStack(spacing: 8) {
                    Text(viewModel.isLastPage ? "Get Started" : "Continue")
                        .font(.custom("Avenir-Heavy", size: 18))
                    
                    if !viewModel.isLastPage {
                        Image(systemName: "arrow.right")
                            .font(.system(size: 16, weight: .semibold))
                    }
                }
                .foregroundColor(Color(hex: "1A1A2E"))
            }
        }
    }
    
    private var pageIndicatorDots: some View {
        HStack(spacing: 12) {
            ForEach(0..<viewModel.pages.count, id: \.self) { index in
                Circle()
                    .fill(index == viewModel.currentPage ? Color(hex: "FFD700") : Color.white.opacity(0.3))
                    .frame(width: 10, height: 10)
                    .scaleEffect(index == viewModel.currentPage ? 1.2 : 1.0)
                    .animation(.spring(response: 0.3, dampingFraction: 0.7), value: viewModel.currentPage)
            }
        }
    }
    
    private func animatePageTransition() {
        imageScale = 0.8
        imageOpacity = 0
        textOpacity = 0
        
        withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
            imageScale = 1.0
            imageOpacity = 1.0
        }
        
        withAnimation(.easeOut(duration: 0.4).delay(0.2)) {
            textOpacity = 1.0
        }
    }
}

#Preview {
    OnboardingView()
}
