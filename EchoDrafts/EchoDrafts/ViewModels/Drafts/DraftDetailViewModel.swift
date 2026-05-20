import SwiftUI

@Observable
final class DraftDetailViewModel {
    
    var draft: DraftEntry
    let storage = StorageManager.shared
    
    var showDecisionConfirmation = false
    var showExtendCooldown = false
    var showBreathingExercise = false
    
    var pendingDecision: DraftStatus?
    var calmnessScore: Int = 3
    var reflectionText: String = ""
    
    var breathingScale: CGFloat = 0.6
    var breathingText: String = "Breathe In"
    var breathingRound: Int = 1
    private var breathingTask: Task<Void, Never>?
    
    init(draft: DraftEntry) {
        self.draft = draft
    }
    
    var isSealed: Bool {
        draft.isSealed
    }
    
    var emotion: EmotionTag? {
        storage.emotion(for: draft.originalEmotionId)
    }
    
    var triggers: [TriggerTag]? {
        let ids = draft.triggerTagIds
        guard !ids.isEmpty else { return nil }
        return storage.triggers.filter { ids.contains($0.id) }
    }
    
    var timeRemaining: TimeInterval {
        draft.timeRemaining
    }
    
    var timeRemainingText: String {
        DateHelper.formatTimeRemaining(timeRemaining)
    }
    
    var progress: CGFloat {
        let total = draft.unlockAt.timeIntervalSince(draft.createdAt)
        let elapsed = Date().timeIntervalSince(draft.createdAt)
        return min(1, max(0, CGFloat(elapsed / total)))
    }
    
    var temperatureProgress: CGFloat {
        1.0 - min(1, max(0, CGFloat(timeRemaining / (24 * 3600))))
    }
    
    var temperatureLabel: String {
        let temp = temperatureProgress
        if temp < 0.2 {
            return "Very Hot"
        } else if temp < 0.4 {
            return "Hot"
        } else if temp < 0.6 {
            return "Warm"
        } else if temp < 0.8 {
            return "Cool"
        } else {
            return "Cold"
        }
    }
    
    var temperatureColor: Color {
        let temp = temperatureProgress
        if temp < 0.2 {
            return Color(hex: "FF6B6B")
        } else if temp < 0.4 {
            return Color(hex: "FFA94D")
        } else if temp < 0.6 {
            return Color(hex: "FFD700")
        } else if temp < 0.8 {
            return Color(hex: "4ECDC4")
        } else {
            return Color(hex: "74C0FC")
        }
    }
    
    var decisionTitle: String {
        switch pendingDecision {
        case .abandoned:
            return "No Longer Needed"
        case .reworked:
            return "Rewrite Calmer"
        case .sentOutside:
            return "Sent Outside"
        default:
            return "Confirm"
        }
    }
    
    func extendCooldown(hours: Int) {
        var updated = draft
        updated.unlockAt = updated.unlockAt.addingTimeInterval(TimeInterval(hours * 3600))
        storage.saveDraft(updated)
        draft = updated
        showExtendCooldown = false
        HapticsManager.shared.notification(.success)
    }
    
    func startBreathing() {
        breathingRound = 1
        breathingTask = Task { @MainActor in
            for round in 1...3 {
                breathingRound = round
                
                breathingText = "Breathe In"
                withAnimation(.easeInOut(duration: 4)) {
                    breathingScale = 1.0
                }
                try? await Task.sleep(for: .seconds(4))
                
                if Task.isCancelled { break }
                
                breathingText = "Hold"
                try? await Task.sleep(for: .seconds(4))
                
                if Task.isCancelled { break }
                
                breathingText = "Breathe Out"
                withAnimation(.easeInOut(duration: 4)) {
                    breathingScale = 0.6
                }
                try? await Task.sleep(for: .seconds(4))
                
                if Task.isCancelled { break }
            }
            
            if !Task.isCancelled {
                breathingText = "Well Done"
                try? await Task.sleep(for: .seconds(1))
                showBreathingExercise = false
            }
        }
    }
    
    func stopBreathing() {
        breathingTask?.cancel()
        showBreathingExercise = false
    }
    
    func prepareDecision(_ decision: DraftStatus) {
        pendingDecision = decision
        showDecisionConfirmation = true
        HapticsManager.shared.impact(.medium)
    }
    
    func confirmDecision() {
        guard let decision = pendingDecision else { return }
        
        var updated = draft
        updated.draftStatus = decision
        updated.finalDecisionAt = Date()
        updated.finalReflection = reflectionText
        
        if decision != .reworked {
            updated.calmnessAfterOpen = calmnessScore
        }
        
        storage.saveDraft(updated)
        
        if decision == .reworked {
            createRewriteDraft()
        }
        
        HapticsManager.shared.notification(.success)
        draft = updated
    }
    
    private func createRewriteDraft() {
        let newDraft = DraftEntry(
            recipientId: draft.recipientId,
            recipientSnapshotName: draft.recipientSnapshotName,
            title: draft.title,
            body: draft.body,
            unlockAt: Date().addingTimeInterval(TimeInterval(storage.settings.defaultCooldownHours * 3600)),
            originalEmotionId: draft.originalEmotionId,
            emotionIntensity: max(1, draft.emotionIntensity - 1),
            triggerTagIds: draft.triggerTagIds,
            draftStatus: .opened,
            rewrittenFromDraftId: draft.id
        )
        
        storage.saveDraft(newDraft)
    }
}
