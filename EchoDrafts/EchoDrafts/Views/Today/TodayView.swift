import SwiftUI

struct TodayView: View {
    
    @State private var viewModel = TodayViewModel()
    
    var body: some View {
        ZStack {
            backgroundLayer
            
            VStack(spacing: 0) {
                headerSection
                
                ScrollView {
                    VStack(spacing: 20) {
                        newDraftButton
                        
                        if viewModel.hasData {
                            statsSection
                            nextToUnlockSection
                            emotionalPulseSection
                            tipSection
                        } else {
                            emptyStateSection
                        }
                        
                        Spacer()
                            .frame(height: 120)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                }
                .scrollIndicators(.hidden)
            }
        }
        .sheet(isPresented: $viewModel.showNewDraft) {
            NewDraftView()
        }
    }
    
    private var backgroundLayer: some View {
        Image("bg_today_1")
            .resizable()
            .ignoresSafeArea()
            .overlay {
                Color.black.opacity(0.5)
                    .ignoresSafeArea()
            }
    }
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(viewModel.greeting)
                .font(.custom("Avenir-Medium", size: 16))
                .foregroundColor(.white.opacity(0.7))
            
            Text(viewModel.currentDate)
                .font(.custom("Avenir-Heavy", size: 24))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color(hex: "FFD700"), Color(hex: "FFA500")],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
        .padding(.top, 60)
        .padding(.bottom, 12)
    }
    
    private var newDraftButton: some View {
        Button {
            viewModel.createNewDraft()
        } label: {
            ZStack {
                Image("button_primary_gold_1")
                    .resizable()
                    .frame(width: 280, height: 56)
                
                HStack(spacing: 12) {
                    Image(systemName: "square.and.pencil")
                        .font(.system(size: 20, weight: .semibold))
                    
                    Text("New Draft")
                        .font(.custom("Avenir-Heavy", size: 18))
                }
                .foregroundColor(Color(hex: "1A1A2E"))
            }
        }
        .buttonStyle(ScaleButtonStyle())
    }
    
    private var statsSection: some View {
        HStack(spacing: 12) {
            StatCard(
                title: "Sealed",
                value: "\(viewModel.sealedCount)",
                icon: "lock.fill",
                color: Color(hex: "FFD700")
            )
            
            StatCard(
                title: "Ready",
                value: "\(viewModel.readyToOpenCount)",
                icon: "lock.open.fill",
                color: Color(hex: "4ECDC4")
            )
            
            StatCard(
                title: "Cooled",
                value: "\(viewModel.cooledWithoutSendingCount)",
                icon: "snow",
                color: Color(hex: "74C0FC")
            )
        }
    }
    
    private var nextToUnlockSection: some View {
        Group {
            if let draft = viewModel.nextToUnlock {
                VStack(alignment: .leading, spacing: 12) {
                    sectionHeader(title: "Next to Unlock", icon: "clock.badge")
                    
                    SealedDraftCard(
                        draft: draft,
                        emotion: viewModel.storage.emotion(for: draft.originalEmotionId),
                        onTap: { viewModel.openDraft(draft) }
                    )
                }
            }
        }
    }
    
    private var emotionalPulseSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader(title: "This Week", icon: "chart.line.uptrend.xyaxis")
            
            EmotionPulseCard(
                data: viewModel.emotionalPulseData,
                averageIntensity: viewModel.averageIntensityLast7Days
            )
        }
    }
    
    private var tipSection: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(hex: "FFD700").opacity(0.1))
                .overlay {
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color(hex: "FFD700").opacity(0.3), lineWidth: 1)
                }
            
            HStack(spacing: 12) {
                Image("decor_echo_spark_1")
                    .resizable()
                    .frame(width: 32, height: 32)
                
                Text(viewModel.randomTip)
                    .font(.custom("Avenir-Medium", size: 14))
                    .foregroundColor(.white.opacity(0.9))
                
                Spacer()
            }
            .padding(16)
        }
    }
    
    private var emptyStateSection: some View {
        VStack(spacing: 24) {
            Spacer()
                .frame(height: 40)
            
            ZStack {
                Image("empty_today_1")
                    .resizable()
                    .frame(width: 200, height: 200)
                    .opacity(0.3)
                
                Image("mascot_echo_1")
                    .resizable()
                    .frame(width: 140, height: 140)
            }
            
            VStack(spacing: 12) {
                Text("Write Here First")
                    .font(.custom("Avenir-Heavy", size: 24))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color(hex: "FFD700"), Color(hex: "FFA500")],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                
                Text("Instead of sending that message right now, capture it here. Give yourself time to cool down and reflect.")
                    .font(.custom("Avenir-Medium", size: 15))
                    .foregroundColor(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 20)
            }
            
            HStack(spacing: 8) {
                Image(systemName: "lock.shield.fill")
                    .font(.system(size: 14))
                    .foregroundColor(Color(hex: "4ECDC4"))
                
                Text("100% Private. Stored only on your device.")
                    .font(.custom("Avenir-Medium", size: 13))
                    .foregroundColor(.white.opacity(0.5))
            }
        }
    }
    
    private func sectionHeader(title: String, icon: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(Color(hex: "FFD700"))
            
            Text(title)
                .font(.custom("Avenir-Heavy", size: 16))
                .foregroundColor(.white)
            
            Spacer()
        }
    }
}

#Preview {
    TodayView()
}
