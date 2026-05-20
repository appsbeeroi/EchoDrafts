import SwiftUI

@Observable
final class NewDraftViewModel {
    
    var recipientName: String = ""
    var title: String = ""
    var body: String = ""
    var selectedEmotionId: UUID?
    var emotionIntensity: Int = 3
    var selectedTriggerIds: Set<UUID> = []
    var cooldownHours: Int = 3
    var customCooldown: Bool = false
    var customCooldownValue: String = ""
    
    var showRecipientPicker = false
    var showCustomCooldown = false
    
    let storage = StorageManager.shared
    
    let cooldownPresets = [1, 3, 12, 24, 72, 168]
    
    var emotions: [EmotionTag] {
        storage.emotions
    }
    
    var triggers: [TriggerTag] {
        storage.triggers
    }
    
    var recipients: [RecipientProfile] {
        storage.recipients
    }
    
    var selectedEmotion: EmotionTag? {
        emotions.first { $0.id == selectedEmotionId }
    }
    
    var bodyCharacterCount: Int {
        body.count
    }
    
    var isBodyValid: Bool {
        !body.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && body.count <= 5000
    }
    
    var isTitleValid: Bool {
        title.count <= 100
    }
    
    var canSave: Bool {
        isBodyValid && isTitleValid && selectedEmotionId != nil
    }
    
    var cooldownDisplayText: String {
        let hours = effectiveCooldownHours
        if hours >= 168 {
            return "\(hours / 24) days"
        } else if hours >= 24 {
            let days = hours / 24
            let remainingHours = hours % 24
            if remainingHours == 0 {
                return "\(days)d"
            }
            return "\(days)d \(remainingHours)h"
        } else {
            return "\(hours)h"
        }
    }
    
    var effectiveCooldownHours: Int {
        if customCooldown, let custom = Int(customCooldownValue), custom > 0 {
            return custom
        }
        return cooldownHours
    }
    
    func cooldownLabel(hours: Int) -> String {
        switch hours {
        case 1: return "1h"
        case 3: return "3h"
        case 12: return "12h"
        case 24: return "1d"
        case 72: return "3d"
        case 168: return "7d"
        default: return "\(hours)h"
        }
    }
    
    func toggleTrigger(_ id: UUID) {
        if selectedTriggerIds.contains(id) {
            selectedTriggerIds.remove(id)
        } else {
            selectedTriggerIds.insert(id)
        }
        HapticsManager.shared.selection()
    }
    
    func selectEmotion(_ id: UUID) {
        selectedEmotionId = id
        HapticsManager.shared.selection()
    }
    
    func selectCooldown(_ hours: Int) {
        cooldownHours = hours
        customCooldown = false
        HapticsManager.shared.selection()
    }
    
    func selectRecipient(_ recipient: RecipientProfile) {
        recipientName = recipient.name
        showRecipientPicker = false
        HapticsManager.shared.selection()
    }
    
    func saveDraft() -> Bool {
        guard canSave else { return false }
        
        let unlockDate = Date().addingTimeInterval(TimeInterval(effectiveCooldownHours * 3600))
        
        let draft = DraftEntry(
            recipientSnapshotName: recipientName,
            title: title,
            body: body,
            unlockAt: unlockDate,
            originalEmotionId: selectedEmotionId,
            emotionIntensity: emotionIntensity,
            triggerTagIds: Array(selectedTriggerIds),
            draftStatus: .sealed
        )
        
        storage.saveDraft(draft)
        HapticsManager.shared.notification(.success)
        
        return true
    }
}
