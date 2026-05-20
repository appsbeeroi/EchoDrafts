import SwiftUI

enum DraftSegment: String, CaseIterable {
    case sealed = "Sealed"
    case ready = "Ready"
    case opened = "Opened"
}

enum DraftSortOption: String, CaseIterable {
    case newest = "Newest"
    case unlockSoon = "Unlock Soon"
    case intensity = "Intensity"
    case recipient = "Recipient"
}

@Observable
final class DraftsViewModel {
    
    var storage = StorageManager.shared
    var selectedSegment: DraftSegment = .sealed
    var searchText: String = ""
    var sortOption: DraftSortOption = .newest
    var showSortPicker = false
    
    var selectedDraft: DraftEntry?
    var showDraftDetail = false
    var showDeleteConfirmation = false
    var draftToDelete: DraftEntry?
    
    var sealedCount: Int {
        storage.sealedDrafts.count
    }
    
    var readyCount: Int {
        storage.readyToOpenDrafts.count
    }
    
    var openedCount: Int {
        storage.openedDrafts.count
    }
    
    var filteredDrafts: [DraftEntry] {
        let baseDrafts: [DraftEntry]
        
        switch selectedSegment {
        case .sealed:
            baseDrafts = storage.sealedDrafts
        case .ready:
            baseDrafts = storage.readyToOpenDrafts
        case .opened:
            baseDrafts = storage.openedDrafts
        }
        
        var result = baseDrafts
        
        if !searchText.isEmpty {
            let query = searchText.lowercased()
            result = result.filter { draft in
                draft.recipientSnapshotName.lowercased().contains(query) ||
                draft.title.lowercased().contains(query) ||
                (selectedSegment != .sealed && draft.body.lowercased().contains(query))
            }
        }
        
        switch sortOption {
        case .newest:
            result.sort { $0.createdAt > $1.createdAt }
        case .unlockSoon:
            result.sort { $0.unlockAt < $1.unlockAt }
        case .intensity:
            result.sort { $0.emotionIntensity > $1.emotionIntensity }
        case .recipient:
            result.sort { $0.recipientSnapshotName < $1.recipientSnapshotName }
        }
        
        return result
    }
    
    var isEmpty: Bool {
        filteredDrafts.isEmpty
    }
    
    var emptyMessage: String {
        if !searchText.isEmpty {
            return "No drafts match your search"
        }
        
        switch selectedSegment {
        case .sealed:
            return "No sealed drafts"
        case .ready:
            return "No drafts ready to open"
        case .opened:
            return "No opened drafts"
        }
    }
    
    func selectDraft(_ draft: DraftEntry) {
        selectedDraft = draft
        showDraftDetail = true
        HapticsManager.shared.selection()
    }
    
    func archiveDraft(_ draft: DraftEntry) {
        var updated = draft
        updated.isArchived = true
        storage.saveDraft(updated)
        HapticsManager.shared.notification(.success)
    }
    
    func confirmDelete(_ draft: DraftEntry) {
        draftToDelete = draft
        showDeleteConfirmation = true
    }
    
    func deleteDraft() {
        guard let draft = draftToDelete else { return }
        storage.deleteDraft(draft)
        draftToDelete = nil
        HapticsManager.shared.notification(.warning)
    }
    
    func openDraft(_ draft: DraftEntry) {
        var updated = draft
        updated.draftStatus = .opened
        updated.openedAt = Date()
        storage.saveDraft(updated)
        
        selectedDraft = updated
        showDraftDetail = true
        HapticsManager.shared.notification(.success)
    }
    
    func emotion(for draft: DraftEntry) -> EmotionTag? {
        storage.emotion(for: draft.originalEmotionId)
    }
}
