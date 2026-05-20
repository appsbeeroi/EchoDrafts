import SwiftUI
internal import Combine

struct SealedDraftCard: View {
    
    let draft: DraftEntry
    let emotion: EmotionTag?
    let onTap: () -> Void
    
    @State private var timeRemaining: TimeInterval
    
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    init(draft: DraftEntry, emotion: EmotionTag?, onTap: @escaping () -> Void) {
        self.draft = draft
        self.emotion = emotion
        self.onTap = onTap
        self._timeRemaining = State(initialValue: draft.timeRemaining)
    }
    
    var body: some View {
        Button(action: onTap) {
            ZStack {
                cardBackground
                cardContent
            }
            .frame(height: 120)
        }
        .buttonStyle(ScaleButtonStyle())
        .onReceive(timer) { _ in
            timeRemaining = draft.timeRemaining
        }
    }
    
    private var cardBackground: some View {
        ZStack {
            Image("card_sealed_frame_1")
                .resizable()
            
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(hex: "1A1A2E").opacity(0.6))
            
            if draft.isReadyToOpen {
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color(hex: "FFD700").opacity(0.6), lineWidth: 2)
                    .shadow(color: Color(hex: "FFD700").opacity(0.4), radius: 8)
            }
        }
    }
    
    private var cardContent: some View {
        HStack(spacing: 16) {
            lockIcon
            
            VStack(alignment: .leading, spacing: 8) {
                recipientRow
                timerRow
            }
            
            Spacer()
            
            emotionBadge
        }
        .padding(16)
    }
    
    private var lockIcon: some View {
        ZStack {
            Circle()
                .fill(
                    draft.isReadyToOpen
                    ? Color(hex: "FFD700").opacity(0.2)
                    : Color.white.opacity(0.1)
                )
                .frame(width: 48, height: 48)
            
            Image(systemName: draft.isReadyToOpen ? "lock.open.fill" : "lock.fill")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(
                    draft.isReadyToOpen
                    ? Color(hex: "FFD700")
                    : Color.white.opacity(0.6)
                )
        }
    }
    
    private var recipientRow: some View {
        Text(draft.recipientSnapshotName.isEmpty ? "No Recipient" : draft.recipientSnapshotName)
            .font(.custom("Avenir-Heavy", size: 17))
            .foregroundColor(.white)
    }
    
    private var timerRow: some View {
        HStack(spacing: 6) {
            Image(systemName: "clock.fill")
                .font(.system(size: 12))
                .foregroundColor(
                    draft.isReadyToOpen
                    ? Color(hex: "FFD700")
                    : Color.white.opacity(0.5)
                )
            
            Text(draft.isReadyToOpen ? "Ready to open" : DateHelper.formatTimeRemaining(timeRemaining))
                .font(.custom("Avenir-Medium", size: 14))
                .foregroundColor(
                    draft.isReadyToOpen
                    ? Color(hex: "FFD700")
                    : Color.white.opacity(0.6)
                )
        }
    }
    
    private var emotionBadge: some View {
        Group {
            if let emotion {
                VStack(spacing: 4) {
                    ZStack {
                        Circle()
                            .fill(Color(hex: emotion.colorHex).opacity(0.2))
                            .frame(width: 40, height: 40)
                        
                        Image(systemName: emotion.iconName)
                            .font(.system(size: 18))
                            .foregroundColor(Color(hex: emotion.colorHex))
                    }
                    
                    intensityDots
                }
            }
        }
    }
    
    private var intensityDots: some View {
        HStack(spacing: 3) {
            ForEach(1...5, id: \.self) { level in
                Circle()
                    .fill(
                        level <= draft.emotionIntensity
                        ? Color(hex: emotion?.colorHex ?? "FFD700")
                        : Color.white.opacity(0.2)
                    )
                    .frame(width: 5, height: 5)
            }
        }
    }
}

struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}

#Preview {
    ZStack {
        Color(hex: "0D1B2A")
            .ignoresSafeArea()
        
        SealedDraftCard(
            draft: DraftEntry(
                recipientSnapshotName: "Manager",
                unlockAt: Date().addingTimeInterval(3600),
                emotionIntensity: 4
            ),
            emotion: EmotionTag.defaultEmotions[0],
            onTap: {}
        )
        .padding()
    }
}
