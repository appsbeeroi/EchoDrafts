import SwiftUI

struct LaunchScreenView: View {
    
    @State private var viewModel = LaunchScreenViewModel()
    
    var body: some View {
        ZStack {
            backgroundLayer
            
            if viewModel.isLoading {
                contentLayer
            } else {
                RootView()
            }
        }
        .ignoresSafeArea()
        .onAppear {
            viewModel.startLoading()
        }
    }
    
    private var backgroundLayer: some View {
        Image("bg_today_1")
            .resizable()
            .ignoresSafeArea()
            .overlay {
                Color.black.opacity(0.3)
                    .ignoresSafeArea()
            }
    }
    
    private var contentLayer: some View {
        VStack(spacing: 0) {
            Spacer()
            
            mascotSection
            
            Spacer()
                .frame(height: 40)
            
            titleSection
            
            Spacer()
                .frame(height: 12)
            
            subtitleSection
            
            Spacer()
            
            loaderSection
            
            Spacer()
                .frame(height: 60)
        }
    }
    
    private var mascotSection: some View {
        ZStack {
            echoWavesView
            
            Image("mascot_echo_1")
                .resizable()
                .frame(width: 180, height: 180)
                .scaleEffect(viewModel.mascotScale)
                .opacity(viewModel.mascotOpacity)
        }
    }
    
    private var echoWavesView: some View {
        ZStack {
            ForEach(0..<3, id: \.self) { index in
                Circle()
                    .stroke(
                        LinearGradient(
                            colors: [
                                Color(hex: "FFD700").opacity(0.4),
                                Color(hex: "FFD700").opacity(0.0)
                            ],
                            startPoint: .center,
                            endPoint: .trailing
                        ),
                        lineWidth: 2
                    )
                    .frame(
                        width: viewModel.waveSize(for: index),
                        height: viewModel.waveSize(for: index)
                    )
                    .opacity(viewModel.waveOpacity(for: index))
                    .scaleEffect(viewModel.waveScale(for: index))
            }
        }
    }
    
    private var titleSection: some View {
        Text("Echo Drafts")
            .font(.custom("Avenir-Heavy", size: 36))
            .foregroundStyle(
                LinearGradient(
                    colors: [
                        Color(hex: "FFD700"),
                        Color(hex: "FFA500")
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .opacity(viewModel.titleOpacity)
            .offset(y: viewModel.titleOffset)
    }
    
    private var subtitleSection: some View {
        Text("Your words. Your pace.")
            .font(.custom("Avenir-Medium", size: 16))
            .foregroundColor(Color.white.opacity(0.7))
            .opacity(viewModel.subtitleOpacity)
    }
    
    private var loaderSection: some View {
        HStack(spacing: 8) {
            ForEach(0..<3, id: \.self) { index in
                Circle()
                    .fill(Color(hex: "FFD700"))
                    .frame(width: 10, height: 10)
                    .scaleEffect(viewModel.dotScale(for: index))
                    .opacity(viewModel.dotOpacity(for: index))
            }
        }
        .opacity(viewModel.loaderOpacity)
    }
}

#Preview {
    LaunchScreenView()
}
