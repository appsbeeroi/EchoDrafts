import SwiftUI
internal import Combine

struct DraftRowCard: View {
    
    let draft: DraftEntry
    let emotion: EmotionTag?
    let segment: DraftSegment
    let onTap: () -> Void
    let onArchive: () -> Void
    let onDelete: () -> Void
    
    @State private var timeRemaining: TimeInterval
    @State private var offset: CGFloat = 0
    @State private var showActions = false
    
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    init(draft: DraftEntry, emotion: EmotionTag?, segment: DraftSegment, onTap: @escaping () -> Void, onArchive: @escaping () -> Void, onDelete: @escaping () -> Void) {
        self.draft = draft
        self.emotion = emotion
        self.segment = segment
        self.onTap = onTap
        self.onArchive = onArchive
        self.onDelete = onDelete
        self._timeRemaining = State(initialValue: draft.timeRemaining)
    }
    
    var body: some View {
        ZStack(alignment: .trailing) {
            actionButtons
            
            cardContent
                .offset(x: offset)
                .gesture(swipeGesture)
        }
        .onReceive(timer) { _ in
            timeRemaining = draft.timeRemaining
        }
    }
    
    private var cardContent: some View {
        Button(action: onTap) {
            ZStack {
                cardBackground
                
                HStack(spacing: 14) {
                    emotionIcon
                    
                    VStack(alignment: .leading, spacing: 6) {
                        recipientText
                        
                        if segment == .opened {
                            previewText
                        } else {
                            timerText
                        }
                    }
                    
                    Spacer()
                    
                    rightContent
                }
                .padding(16)
            }
        }
        .buttonStyle(ScaleButtonStyle())
    }
    
    private var cardBackground: some View {
        ZStack {
            if segment == .ready {
                Image("card_sealed_frame_1")
                    .resizable()
                    .opacity(0.3)
            }
            
            RoundedRectangle(cornerRadius: 18)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(hex: "1A1A2E").opacity(0.9),
                            Color(hex: "1A1A2E").opacity(0.7)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            RoundedRectangle(cornerRadius: 18)
                .stroke(
                    segment == .ready
                    ? Color(hex: "FFD700").opacity(0.4)
                    : Color.white.opacity(0.1),
                    lineWidth: 1
                )
            
            if segment == .ready {
                RoundedRectangle(cornerRadius: 18)
                    .stroke(Color(hex: "FFD700").opacity(0.3), lineWidth: 2)
                    .blur(radius: 4)
            }
        }
    }
    
    private var emotionIcon: some View {
        ZStack {
            Circle()
                .fill(Color(hex: emotion?.colorHex ?? "FFD700").opacity(0.2))
                .frame(width: 48, height: 48)
            
            Image(systemName: emotion?.iconName ?? "questionmark")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(Color(hex: emotion?.colorHex ?? "FFD700"))
        }
    }
    
    private var recipientText: some View {
        Text(draft.recipientSnapshotName.isEmpty ? "No Recipient" : draft.recipientSnapshotName)
            .font(.custom("Avenir-Heavy", size: 16))
            .foregroundColor(.white)
    }
    
    private var previewText: some View {
        Text(draft.displayTitle)
            .font(.custom("Avenir-Medium", size: 14))
            .foregroundColor(.white.opacity(0.6))
    }
    
    private var timerText: some View {
        HStack(spacing: 6) {
            Image(systemName: segment == .ready ? "lock.open.fill" : "clock.fill")
                .font(.system(size: 12))
            
            Text(segment == .ready ? "Ready to open" : DateHelper.formatTimeRemaining(timeRemaining))
                .font(.custom("Avenir-Medium", size: 13))
        }
        .foregroundColor(segment == .ready ? Color(hex: "FFD700") : .white.opacity(0.5))
    }
    
    private var rightContent: some View {
        VStack(alignment: .trailing, spacing: 6) {
            intensityDots
            
            Text(DateHelper.formatRelativeDate(draft.createdAt))
                .font(.custom("Avenir-Medium", size: 11))
                .foregroundColor(.white.opacity(0.4))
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
                    .frame(width: 6, height: 6)
            }
        }
    }
    
    private var actionButtons: some View {
        HStack(spacing: 0) {
            Button {
                withAnimation { offset = 0 }
                onArchive()
            } label: {
                Image(systemName: "archivebox.fill")
                    .font(.system(size: 20))
                    .foregroundColor(.white)
                    .frame(width: 70, height: 80)
                    .background(Color(hex: "4ECDC4"))
            }
            
            Button {
                withAnimation { offset = 0 }
                onDelete()
            } label: {
                Image(systemName: "trash.fill")
                    .font(.system(size: 20))
                    .foregroundColor(.white)
                    .frame(width: 70, height: 80)
                    .background(Color(hex: "FF6B6B"))
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .opacity(showActions ? 1 : 0)
    }
    
    private var swipeGesture: some Gesture {
        DragGesture()
            .onChanged { value in
                if value.translation.width < 0 {
                    offset = max(value.translation.width, -140)
                    showActions = true
                } else if offset < 0 {
                    offset = min(0, offset + value.translation.width)
                }
            }
            .onEnded { value in
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    if value.translation.width < -70 {
                        offset = -140
                    } else {
                        offset = 0
                        showActions = false
                    }
                }
            }
    }
}

#Preview {
    ZStack {
        Color(hex: "0D1B2A")
            .ignoresSafeArea()
        
        VStack(spacing: 12) {
            DraftRowCard(
                draft: DraftEntry(
                    recipientSnapshotName: "Manager",
                    body: "I cannot believe you assigned this project...",
                    unlockAt: Date().addingTimeInterval(3600),
                    emotionIntensity: 4
                ),
                emotion: EmotionTag.defaultEmotions[0],
                segment: .sealed,
                onTap: {},
                onArchive: {},
                onDelete: {}
            )
            
            DraftRowCard(
                draft: DraftEntry(
                    recipientSnapshotName: "Alex",
                    body: "Why do you always have to make everything about yourself?",
                    unlockAt: Date().addingTimeInterval(-3600),
                    emotionIntensity: 3,
                    draftStatus: .sealed
                ),
                emotion: EmotionTag.defaultEmotions[1],
                segment: .ready,
                onTap: {},
                onArchive: {},
                onDelete: {}
            )
        }
        .padding()
    }
}
