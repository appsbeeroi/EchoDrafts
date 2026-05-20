import SwiftUI

struct ArchiveDetailView: View {
    
    @Environment(\.dismiss) private var dismiss
    let draft: DraftEntry
    let storage = StorageManager.shared
    
    @State private var showShareSheet = false
    
    var body: some View {
        ZStack {
            backgroundLayer
            
            VStack(spacing: 0) {
                headerSection
                
                ScrollView {
                    VStack(spacing: 20) {
                        statusCard
                        messageSection
                        metadataSection
                        
                        if !draft.finalReflection.isEmpty {
                            reflectionSection
                        }
                        
                        if let rewrittenId = draft.rewrittenFromDraftId, let original = findDraft(rewrittenId) {
                            linkedDraftSection(original: original, isOriginal: true)
                        }
                        
                        if let rewritten = findRewrittenDraft() {
                            linkedDraftSection(original: rewritten, isOriginal: false)
                        }
                        
                        timelineSection
                        
                        shareButton
                        
                        Spacer()
                            .frame(height: 60)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                }
                .scrollIndicators(.hidden)
            }
        }
        .sheet(isPresented: $showShareSheet) {
            ShareSheet(items: [exportText])
        }
    }
    
    private var backgroundLayer: some View {
        Image("bg_archive_1")
            .resizable()
            .ignoresSafeArea()
            .overlay {
                Color.black.opacity(0.5)
                    .ignoresSafeArea()
            }
    }
    
    private var headerSection: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 40, height: 40)
                    .background(Color.white.opacity(0.1))
                    .clipShape(Circle())
            }
            
            Spacer()
            
            Text("Archive Entry")
                .font(.custom("Avenir-Heavy", size: 18))
                .foregroundColor(.white)
            
            Spacer()
            
            Color.clear
                .frame(width: 40, height: 40)
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
        .padding(.bottom, 16)
    }
    
    private var statusCard: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(statusColor.opacity(0.1))
            
            RoundedRectangle(cornerRadius: 20)
                .stroke(statusColor.opacity(0.3), lineWidth: 1)
            
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(statusColor.opacity(0.2))
                        .frame(width: 56, height: 56)
                    
                    Image(systemName: statusIcon)
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundColor(statusColor)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(statusTitle)
                        .font(.custom("Avenir-Heavy", size: 18))
                        .foregroundColor(statusColor)
                    
                    Text(statusSubtitle)
                        .font(.custom("Avenir-Medium", size: 13))
                        .foregroundColor(.white.opacity(0.6))
                }
                
                Spacer()
                
                if let calmness = draft.calmnessAfterOpen {
                    VStack(spacing: 4) {
                        Text("\(calmness)")
                            .font(.custom("Avenir-Heavy", size: 24))
                            .foregroundColor(Color(hex: "4ECDC4"))
                        
                        Text("Calmness")
                            .font(.custom("Avenir-Medium", size: 11))
                            .foregroundColor(.white.opacity(0.5))
                    }
                }
            }
            .padding(16)
        }
    }
    
    private var messageSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader("Original Message")
            
            VStack(alignment: .leading, spacing: 12) {
                if !draft.title.isEmpty {
                    Text(draft.title)
                        .font(.custom("Avenir-Heavy", size: 18))
                        .foregroundColor(.white)
                }
                
                Text(draft.body)
                    .font(.custom("Avenir-Medium", size: 15))
                    .foregroundColor(.white.opacity(0.9))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white.opacity(0.05))
                    .overlay {
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.white.opacity(0.1), lineWidth: 1)
                    }
            )
        }
    }
    
    private var metadataSection: some View {
        VStack(spacing: 12) {
            metadataRow(icon: "person.fill", title: "To", value: draft.recipientSnapshotName.isEmpty ? "No Recipient" : draft.recipientSnapshotName)
            
            if let emotion = emotion {
                metadataRow(icon: emotion.iconName, title: "Feeling", value: emotion.name, color: Color(hex: emotion.colorHex))
            }
            
            metadataRow(icon: "flame.fill", title: "Intensity", value: "\(draft.emotionIntensity)/5")
            
            metadataRow(icon: "clock.fill", title: "Cooldown", value: cooldownDuration)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.05))
                .overlay {
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                }
        )
    }
    
    private var reflectionSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader("Your Reflection")
            
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "text.quote")
                    .font(.system(size: 20))
                    .foregroundColor(Color(hex: "FFD700"))
                
                Text(draft.finalReflection)
                    .font(.custom("Avenir-Medium", size: 15))
                    .foregroundColor(.white.opacity(0.9))
                    .italic()
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(hex: "FFD700").opacity(0.08))
                    .overlay {
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color(hex: "FFD700").opacity(0.2), lineWidth: 1)
                    }
            )
        }
    }
    
    private func linkedDraftSection(original: DraftEntry, isOriginal: Bool) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader(isOriginal ? "Original Draft" : "Rewritten Version")
            
            Button {
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: isOriginal ? "doc.text" : "pencil.line")
                        .font(.system(size: 20))
                        .foregroundColor(Color(hex: "FFD700"))
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text(original.recipientSnapshotName.isEmpty ? "No Recipient" : original.recipientSnapshotName)
                            .font(.custom("Avenir-Heavy", size: 15))
                            .foregroundColor(.white)
                        
                        Text(DateHelper.formatRelativeDate(original.createdAt))
                            .font(.custom("Avenir-Medium", size: 12))
                            .foregroundColor(.white.opacity(0.5))
                    }
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.3))
                }
                .padding(14)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color.white.opacity(0.05))
                        .overlay {
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(Color.white.opacity(0.1), lineWidth: 1)
                        }
                )
            }
        }
    }
    
    private var timelineSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader("Timeline")
            
            VStack(spacing: 0) {
                timelineItem(date: draft.createdAt, title: "Created", icon: "pencil", isFirst: true)
                timelineItem(date: draft.unlockAt, title: "Unlocked", icon: "lock.open")
                
                if let openedAt = draft.openedAt {
                    timelineItem(date: openedAt, title: "Opened", icon: "eye")
                }
                
                if let decisionAt = draft.finalDecisionAt {
                    timelineItem(date: decisionAt, title: statusTitle, icon: statusIcon, isLast: true)
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white.opacity(0.05))
                    .overlay {
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.white.opacity(0.1), lineWidth: 1)
                    }
            )
        }
    }
    
    private func timelineItem(date: Date, title: String, icon: String, isFirst: Bool = false, isLast: Bool = false) -> some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(spacing: 0) {
                if !isFirst {
                    Rectangle()
                        .fill(Color.white.opacity(0.2))
                        .frame(width: 2, height: 12)
                }
                
                ZStack {
                    Circle()
                        .fill(Color(hex: "FFD700").opacity(0.2))
                        .frame(width: 32, height: 32)
                    
                    Image(systemName: icon)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(Color(hex: "FFD700"))
                }
                
                if !isLast {
                    Rectangle()
                        .fill(Color.white.opacity(0.2))
                        .frame(width: 2, height: 12)
                }
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.custom("Avenir-Heavy", size: 14))
                    .foregroundColor(.white)
                
                Text(formatDate(date))
                    .font(.custom("Avenir-Medium", size: 12))
                    .foregroundColor(.white.opacity(0.5))
            }
            .padding(.top, isFirst ? 0 : 8)
            
            Spacer()
        }
    }
    
    private var shareButton: some View {
        Button {
            showShareSheet = true
            HapticsManager.shared.impact(.medium)
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "square.and.arrow.up")
                    .font(.system(size: 16, weight: .semibold))
                
                Text("Export as Text")
                    .font(.custom("Avenir-Heavy", size: 16))
            }
            .foregroundColor(.white.opacity(0.8))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white.opacity(0.1))
                    .overlay {
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.white.opacity(0.2), lineWidth: 1)
                    }
            )
        }
    }
    
    private func sectionHeader(_ title: String) -> some View {
        Text(title)
            .font(.custom("Avenir-Heavy", size: 14))
            .foregroundColor(.white.opacity(0.6))
    }
    
    private func metadataRow(icon: String, title: String, value: String, color: Color = .white) -> some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(color.opacity(0.7))
                .frame(width: 24)
            
            Text(title)
                .font(.custom("Avenir-Medium", size: 14))
                .foregroundColor(.white.opacity(0.6))
            
            Spacer()
            
            Text(value)
                .font(.custom("Avenir-Heavy", size: 14))
                .foregroundColor(color)
        }
    }
    
    private var emotion: EmotionTag? {
        storage.emotion(for: draft.originalEmotionId)
    }
    
    private var statusColor: Color {
        switch draft.draftStatus {
        case .abandoned: return Color(hex: "4ECDC4")
        case .reworked: return Color(hex: "FFD700")
        case .sentOutside: return Color(hex: "FFA94D")
        default: return Color.white.opacity(0.6)
        }
    }
    
    private var statusIcon: String {
        switch draft.draftStatus {
        case .abandoned: return "checkmark.circle.fill"
        case .reworked: return "pencil.circle.fill"
        case .sentOutside: return "paperplane.circle.fill"
        default: return "archivebox.fill"
        }
    }
    
    private var statusTitle: String {
        switch draft.draftStatus {
        case .abandoned: return "Cooled Down"
        case .reworked: return "Rewritten"
        case .sentOutside: return "Sent Outside"
        default: return "Archived"
        }
    }
    
    private var statusSubtitle: String {
        switch draft.draftStatus {
        case .abandoned: return "You decided this message wasn't needed"
        case .reworked: return "You created a calmer version"
        case .sentOutside: return "You sent something similar elsewhere"
        default: return "Stored for your records"
        }
    }
    
    private var cooldownDuration: String {
        let duration = draft.unlockAt.timeIntervalSince(draft.createdAt)
        let hours = Int(duration / 3600)
        if hours >= 24 {
            return "\(hours / 24) days"
        }
        return "\(hours) hours"
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d, h:mm a"
        return formatter.string(from: date)
    }
    
    private func findDraft(_ id: UUID) -> DraftEntry? {
        storage.drafts.first { $0.id == id }
    }
    
    private func findRewrittenDraft() -> DraftEntry? {
        storage.drafts.first { $0.rewrittenFromDraftId == draft.id }
    }
    
    private var exportText: String {
        var text = "Echo Draft - \(statusTitle)\n"
        text += "Date: \(formatDate(draft.createdAt))\n"
        text += "To: \(draft.recipientSnapshotName.isEmpty ? "No Recipient" : draft.recipientSnapshotName)\n\n"
        text += "Message:\n\(draft.body)\n"
        
        if !draft.finalReflection.isEmpty {
            text += "\nReflection:\n\(draft.finalReflection)"
        }
        
        return text
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

#Preview {
    ArchiveDetailView(
        draft: DraftEntry(
            recipientSnapshotName: "Alex",
            body: "Why do you always have to make everything about yourself?",
            draftStatus: .abandoned,
            finalDecisionAt: Date(),
            finalReflection: "Realized I was overreacting. We both had a tough week.",
            calmnessAfterOpen: 4
        )
    )
}
