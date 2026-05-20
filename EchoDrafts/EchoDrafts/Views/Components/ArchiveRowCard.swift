import SwiftUI

struct ArchiveRowCard: View {
    
    let draft: DraftEntry
    let emotion: EmotionTag?
    let onTap: () -> Void
    let onFavorite: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            ZStack {
                cardBackground
                cardContent
            }
        }
        .buttonStyle(ScaleButtonStyle())
    }
    
    private var cardBackground: some View {
        ZStack {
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
                .stroke(statusColor.opacity(0.3), lineWidth: 1)
        }
    }
    
    private var cardContent: some View {
        VStack(spacing: 12) {
            topRow
            bodyPreview
            bottomRow
        }
        .padding(16)
    }
    
    private var topRow: some View {
        HStack(spacing: 12) {
            emotionIcon
            
            VStack(alignment: .leading, spacing: 4) {
                Text(draft.recipientSnapshotName.isEmpty ? "No Recipient" : draft.recipientSnapshotName)
                    .font(.custom("Avenir-Heavy", size: 16))
                    .foregroundColor(.white)
                
                Text(DateHelper.formatRelativeDate(draft.finalDecisionAt ?? draft.createdAt))
                    .font(.custom("Avenir-Medium", size: 12))
                    .foregroundColor(.white.opacity(0.5))
            }
            
            Spacer()
            
            statusBadge
            
            favoriteButton
        }
    }
    
    private var emotionIcon: some View {
        ZStack {
            Circle()
                .fill(Color(hex: emotion?.colorHex ?? "FFD700").opacity(0.2))
                .frame(width: 44, height: 44)
            
            Image(systemName: emotion?.iconName ?? "questionmark")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(Color(hex: emotion?.colorHex ?? "FFD700"))
        }
    }
    
    private var statusBadge: some View {
        Text(statusText)
            .font(.custom("Avenir-Heavy", size: 11))
            .foregroundColor(statusColor)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(
                Capsule()
                    .fill(statusColor.opacity(0.15))
            )
    }
    
    private var favoriteButton: some View {
        Button(action: onFavorite) {
            Image(systemName: draft.favorite ? "star.fill" : "star")
                .font(.system(size: 18))
                .foregroundColor(draft.favorite ? Color(hex: "FFD700") : .white.opacity(0.3))
        }
    }
    
    private var bodyPreview: some View {
        Text(draft.body)
            .font(.custom("Avenir-Medium", size: 14))
            .foregroundColor(.white.opacity(0.7))
            .frame(maxWidth: .infinity, alignment: .leading)
            .fixedSize(horizontal: false, vertical: true)
    }
    
    private var bottomRow: some View {
        HStack {
            if let calmness = draft.calmnessAfterOpen {
                calmnessIndicator(calmness)
            }
            
            Spacer()
            
            if !draft.finalReflection.isEmpty {
                HStack(spacing: 4) {
                    Image(systemName: "text.quote")
                        .font(.system(size: 12))
                    
                    Text("Has reflection")
                        .font(.custom("Avenir-Medium", size: 11))
                }
                .foregroundColor(.white.opacity(0.4))
            }
        }
    }
    
    private func calmnessIndicator(_ score: Int) -> some View {
        HStack(spacing: 4) {
            Text("Calmness:")
                .font(.custom("Avenir-Medium", size: 11))
                .foregroundColor(.white.opacity(0.5))
            
            HStack(spacing: 3) {
                ForEach(1...5, id: \.self) { level in
                    Circle()
                        .fill(level <= score ? Color(hex: "4ECDC4") : Color.white.opacity(0.2))
                        .frame(width: 6, height: 6)
                }
            }
        }
    }
    
    private var statusText: String {
        switch draft.draftStatus {
        case .abandoned: return "Cooled"
        case .reworked: return "Rewritten"
        case .sentOutside: return "Sent"
        default: return "Archived"
        }
    }
    
    private var statusColor: Color {
        switch draft.draftStatus {
        case .abandoned: return Color(hex: "4ECDC4")
        case .reworked: return Color(hex: "FFD700")
        case .sentOutside: return Color(hex: "FFA94D")
        default: return Color.white.opacity(0.6)
        }
    }
}

#Preview {
    ZStack {
        Color(hex: "0D1B2A")
            .ignoresSafeArea()
        
        ArchiveRowCard(
            draft: DraftEntry(
                recipientSnapshotName: "Alex",
                body: "Why do you always have to make everything about yourself? Every single time we talk...",
                draftStatus: .abandoned,
                finalDecisionAt: Date(),
                finalReflection: "Realized I was overreacting",
                calmnessAfterOpen: 4
            ),
            emotion: EmotionTag.defaultEmotions[1],
            onTap: {},
            onFavorite: {}
        )
        .padding()
    }
}
