import SwiftUI

@Observable
final class TodayViewModel {
    
    var storage = StorageManager.shared
    var showNewDraft = false
    var selectedDraft: DraftEntry?
    var showDraftDetail = false
    
    var greeting: String {
        DateHelper.greeting()
    }
    
    var currentDate: String {
        DateHelper.currentDateFormatted()
    }
    
    var sealedCount: Int {
        storage.sealedDrafts.count
    }
    
    var readyToOpenCount: Int {
        storage.readyToOpenDrafts.count
    }
    
    var cooledWithoutSendingCount: Int {
        storage.draftsCreatedInLast(days: 7)
            .filter { $0.draftStatus == .abandoned }
            .count
    }
    
    var nextToUnlock: DraftEntry? {
        storage.nextToUnlock
    }
    
    var hasData: Bool {
        !storage.drafts.isEmpty
    }
    
    var recentDrafts: [DraftEntry] {
        Array(storage.activeDrafts.prefix(3))
    }
    
    var emotionalPulseData: [(emotion: EmotionTag, count: Int)] {
        let last7Days = storage.draftsCreatedInLast(days: 7)
        var emotionCounts: [UUID: Int] = [:]
        
        for draft in last7Days {
            if let emotionId = draft.originalEmotionId {
                emotionCounts[emotionId, default: 0] += 1
            }
        }
        
        return emotionCounts.compactMap { (id, count) in
            guard let emotion = storage.emotion(for: id) else { return nil }
            return (emotion, count)
        }
        .sorted { $0.count > $1.count }
        .prefix(5)
        .map { $0 }
    }
    
    var averageIntensityLast7Days: Double {
        let drafts = storage.draftsCreatedInLast(days: 7)
        guard !drafts.isEmpty else { return 0 }
        let total = drafts.reduce(0) { $0 + $1.emotionIntensity }
        return Double(total) / Double(drafts.count)
    }
    
    var tips: [String] {
        [
            "Wait before reading again",
            "Compare your original and final tone",
            "Notice patterns in your triggers",
            "Celebrate messages you didn't send"
        ]
    }
    
    var randomTip: String {
        tips.randomElement() ?? tips[0]
    }
    
    func openDraft(_ draft: DraftEntry) {
        selectedDraft = draft
        showDraftDetail = true
        HapticsManager.shared.selection()
    }
    
    func createNewDraft() {
        showNewDraft = true
        HapticsManager.shared.impact(.medium)
    }
}
