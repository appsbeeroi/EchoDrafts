import SwiftUI

enum ArchiveSegment: String, CaseIterable {
    case all = "All"
    case reworked = "Reworked"
    case abandoned = "Abandoned"
    case sentOutside = "Sent"
}

enum ArchiveSortOption: String, CaseIterable {
    case newest = "Newest"
    case oldest = "Oldest"
    case intensity = "Intensity"
    case recipient = "Recipient"
}

@Observable
final class ArchiveViewModel {
    
    var storage = StorageManager.shared
    var selectedSegment: ArchiveSegment = .all
    var searchText: String = ""
    var selectedPeriod: ArchivePeriod = .allTime
    var sortOption: ArchiveSortOption = .newest
    var selectedEmotionFilter: UUID?
    var showEmotionFilter = false
    var showPatterns = false
    
    var selectedDraft: DraftEntry?
    var showDraftDetail = false
    
    var filteredDrafts: [DraftEntry] {
        var result = storage.archivedDrafts
        
        switch selectedSegment {
        case .all:
            break
        case .reworked:
            result = result.filter { $0.draftStatus == .reworked }
        case .abandoned:
            result = result.filter { $0.draftStatus == .abandoned }
        case .sentOutside:
            result = result.filter { $0.draftStatus == .sentOutside }
        }
        
        switch selectedPeriod {
        case .thisWeek:
            let weekAgo = Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date()
            result = result.filter { $0.finalDecisionAt ?? $0.createdAt >= weekAgo }
        case .thisMonth:
            let monthAgo = Calendar.current.date(byAdding: .month, value: -1, to: Date()) ?? Date()
            result = result.filter { $0.finalDecisionAt ?? $0.createdAt >= monthAgo }
        case .allTime:
            break
        }
        
        if let emotionId = selectedEmotionFilter {
            result = result.filter { $0.originalEmotionId == emotionId }
        }
        
        if !searchText.isEmpty {
            let query = searchText.lowercased()
            result = result.filter {
                $0.recipientSnapshotName.lowercased().contains(query) ||
                $0.body.lowercased().contains(query) ||
                $0.finalReflection.lowercased().contains(query)
            }
        }
        
        switch sortOption {
        case .newest:
            result.sort { ($0.finalDecisionAt ?? $0.createdAt) > ($1.finalDecisionAt ?? $1.createdAt) }
        case .oldest:
            result.sort { ($0.finalDecisionAt ?? $0.createdAt) < ($1.finalDecisionAt ?? $1.createdAt) }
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
    
    var hasData: Bool {
        !storage.archivedDrafts.isEmpty
    }
    
    func countFor(_ segment: ArchiveSegment) -> Int {
        switch segment {
        case .all:
            return storage.archivedDrafts.count
        case .reworked:
            return storage.archivedDrafts.filter { $0.draftStatus == .reworked }.count
        case .abandoned:
            return storage.archivedDrafts.filter { $0.draftStatus == .abandoned }.count
        case .sentOutside:
            return storage.archivedDrafts.filter { $0.draftStatus == .sentOutside }.count
        }
    }
    
    var monthlySummary: MonthlySummary {
        let monthAgo = Calendar.current.date(byAdding: .month, value: -1, to: Date()) ?? Date()
        let monthDrafts = storage.archivedDrafts.filter { $0.finalDecisionAt ?? $0.createdAt >= monthAgo }
        
        return MonthlySummary(
            total: monthDrafts.count,
            abandoned: monthDrafts.filter { $0.draftStatus == .abandoned }.count,
            reworked: monthDrafts.filter { $0.draftStatus == .reworked }.count,
            sentOutside: monthDrafts.filter { $0.draftStatus == .sentOutside }.count
        )
    }
    
    var topRecipients: [(name: String, count: Int)] {
        var counts: [String: Int] = [:]
        for draft in storage.archivedDrafts {
            let name = draft.recipientSnapshotName.isEmpty ? "No Recipient" : draft.recipientSnapshotName
            counts[name, default: 0] += 1
        }
        return counts.map { ($0.key, $0.value) }
            .sorted { $0.1 > $1.1 }
            .prefix(5)
            .map { $0 }
    }
    
    var topEmotions: [(emotion: EmotionTag, count: Int)] {
        var counts: [UUID: Int] = [:]
        for draft in storage.archivedDrafts {
            if let id = draft.originalEmotionId {
                counts[id, default: 0] += 1
            }
        }
        return counts.compactMap { (id, count) in
            guard let emotion = storage.emotion(for: id) else { return nil }
            return (emotion, count)
        }
        .sorted { $0.1 > $1.1 }
        .prefix(5)
        .map { $0 }
    }
    
    var averageCalmnessImprovement: Double? {
        let draftsWithCalmness = storage.archivedDrafts.filter { $0.calmnessAfterOpen != nil }
        guard draftsWithCalmness.count >= 3 else { return nil }
        
        var totalImprovement: Double = 0
        for draft in draftsWithCalmness {
            let initialIntensity = draft.emotionIntensity
            let finalCalmness = draft.calmnessAfterOpen ?? 3
            let improvement = Double(finalCalmness) - Double(6 - initialIntensity)
            totalImprovement += improvement
        }
        
        return totalImprovement / Double(draftsWithCalmness.count)
    }
    
    var streakDays: Int {
        let sortedDates = storage.archivedDrafts
            .compactMap { $0.finalDecisionAt }
            .sorted(by: >)
        
        guard !sortedDates.isEmpty else { return 0 }
        
        let calendar = Calendar.current
        var streak = 0
        var currentDate = Date()
        
        for date in sortedDates {
            if calendar.isDate(date, inSameDayAs: currentDate) {
                streak += 1
                currentDate = calendar.date(byAdding: .day, value: -1, to: currentDate) ?? currentDate
            } else if date < calendar.startOfDay(for: currentDate) {
                break
            }
        }
        
        return streak
    }
    
    var usedEmotions: [EmotionTag] {
        let usedIds = Set(storage.archivedDrafts.compactMap { $0.originalEmotionId })
        return storage.emotions.filter { usedIds.contains($0.id) }
    }
    
    func emotion(for draft: DraftEntry) -> EmotionTag? {
        storage.emotion(for: draft.originalEmotionId)
    }
    
    func selectDraft(_ draft: DraftEntry) {
        selectedDraft = draft
        showDraftDetail = true
        HapticsManager.shared.selection()
    }
    
    func toggleFavorite(_ draft: DraftEntry) {
        var updated = draft
        updated.favorite = !updated.favorite
        storage.saveDraft(updated)
        HapticsManager.shared.selection()
    }
    
    func clearEmotionFilter() {
        selectedEmotionFilter = nil
        HapticsManager.shared.selection()
    }
    
    func selectEmotionFilter(_ id: UUID) {
        selectedEmotionFilter = id
        showEmotionFilter = false
        HapticsManager.shared.selection()
    }
}

struct MonthlySummary {
    let total: Int
    let abandoned: Int
    let reworked: Int
    let sentOutside: Int
    
    var cooledRate: Int {
        guard total > 0 else { return 0 }
        return Int(Double(abandoned) / Double(total) * 100)
    }
}

enum ArchivePeriod: String, CaseIterable {
    case thisWeek = "This Week"
    case thisMonth = "This Month"
    case allTime = "All Time"
}
