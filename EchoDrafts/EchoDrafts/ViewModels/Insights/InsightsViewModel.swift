import SwiftUI

enum InsightsPeriod: String, CaseIterable {
    case week = "7 Days"
    case month = "30 Days"
    case quarter = "90 Days"
    case all = "All Time"
    
    var days: Int {
        switch self {
        case .week: return 7
        case .month: return 30
        case .quarter: return 90
        case .all: return 365 * 10
        }
    }
}

@Observable
final class InsightsViewModel {
    
    var storage = StorageManager.shared
    var selectedPeriod: InsightsPeriod = .month
    
    var draftsInPeriod: [DraftEntry] {
        storage.draftsCreatedInLast(days: selectedPeriod.days)
    }
    
    var completedDrafts: [DraftEntry] {
        draftsInPeriod.filter { $0.finalDecisionAt != nil }
    }
    
    var hasEnoughData: Bool {
        completedDrafts.count >= 3
    }
    
    var totalDrafts: Int {
        draftsInPeriod.count
    }
    
    var completionRate: Int {
        guard totalDrafts > 0 else { return 0 }
        return Int(Double(completedDrafts.count) / Double(totalDrafts) * 100)
    }
    
    var abandonedRate: Int {
        guard completedDrafts.count > 0 else { return 0 }
        let abandoned = completedDrafts.filter { $0.draftStatus == .abandoned }.count
        return Int(Double(abandoned) / Double(completedDrafts.count) * 100)
    }
    
    var reworkedRate: Int {
        guard completedDrafts.count > 0 else { return 0 }
        let reworked = completedDrafts.filter { $0.draftStatus == .reworked }.count
        return Int(Double(reworked) / Double(completedDrafts.count) * 100)
    }
    
    var sentOutsideRate: Int {
        guard completedDrafts.count > 0 else { return 0 }
        let sent = completedDrafts.filter { $0.draftStatus == .sentOutside }.count
        return Int(Double(sent) / Double(completedDrafts.count) * 100)
    }
    
    var averageCooldownHours: Double {
        guard !draftsInPeriod.isEmpty else { return 0 }
        let total = draftsInPeriod.reduce(0.0) { $0 + $1.unlockAt.timeIntervalSince($1.createdAt) }
        return total / Double(draftsInPeriod.count) / 3600
    }
    
    var averageIntensity: Double {
        guard !draftsInPeriod.isEmpty else { return 0 }
        let total = draftsInPeriod.reduce(0) { $0 + $1.emotionIntensity }
        return Double(total) / Double(draftsInPeriod.count)
    }
    
    var averageCalmness: Double {
        let withCalmness = completedDrafts.filter { $0.calmnessAfterOpen != nil }
        guard !withCalmness.isEmpty else { return 0 }
        let total = withCalmness.reduce(0) { $0 + ($1.calmnessAfterOpen ?? 0) }
        return Double(total) / Double(withCalmness.count)
    }
    
    var medianDecisionTime: String {
        let times = completedDrafts.compactMap { draft -> TimeInterval? in
            guard let decisionAt = draft.finalDecisionAt else { return nil }
            return decisionAt.timeIntervalSince(draft.unlockAt)
        }.sorted()
        
        guard !times.isEmpty else { return "N/A" }
        
        let median: TimeInterval
        if times.count % 2 == 0 {
            median = (times[times.count / 2 - 1] + times[times.count / 2]) / 2
        } else {
            median = times[times.count / 2]
        }
        
        let hours = Int(median / 3600)
        if hours < 1 {
            return "< 1 hour"
        } else if hours < 24 {
            return "\(hours) hours"
        } else {
            return "\(hours / 24) days"
        }
    }
    
    var topEmotions: [(emotion: EmotionTag, count: Int, percentage: Int)] {
        var counts: [UUID: Int] = [:]
        for draft in draftsInPeriod {
            if let id = draft.originalEmotionId {
                counts[id, default: 0] += 1
            }
        }
        
        let total = draftsInPeriod.count
        return counts.compactMap { (id, count) in
            guard let emotion = storage.emotion(for: id) else { return nil }
            let percentage = total > 0 ? Int(Double(count) / Double(total) * 100) : 0
            return (emotion, count, percentage)
        }
        .sorted { $0.count > $1.count }
        .prefix(5)
        .map { $0 }
    }
    
    var topTriggers: [(trigger: TriggerTag, count: Int)] {
        var counts: [UUID: Int] = [:]
        for draft in draftsInPeriod {
            for triggerId in draft.triggerTagIds {
                counts[triggerId, default: 0] += 1
            }
        }
        
        return counts.compactMap { (id, count) in
            guard let trigger = storage.triggers.first(where: { $0.id == id }) else { return nil }
            return (trigger, count)
        }
        .sorted { $0.count > $1.count }
        .prefix(5)
        .map { $0 }
    }
    
    var topRecipients: [(name: String, count: Int)] {
        var counts: [String: Int] = [:]
        for draft in draftsInPeriod {
            let name = draft.recipientSnapshotName.isEmpty ? "No Recipient" : draft.recipientSnapshotName
            counts[name, default: 0] += 1
        }
        
        return counts.map { ($0.key, $0.value) }
            .sorted { $0.1 > $1.1 }
            .prefix(5)
            .map { $0 }
    }
    
    var weeklyComparison: WeeklyComparison {
        let thisWeek = storage.draftsCreatedInLast(days: 7)
        let lastWeekStart = Calendar.current.date(byAdding: .day, value: -14, to: Date()) ?? Date()
        let lastWeekEnd = Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        
        let lastWeek = storage.drafts.filter {
            $0.createdAt >= lastWeekStart && $0.createdAt < lastWeekEnd
        }
        
        let thisWeekIntensity = thisWeek.isEmpty ? 0 : Double(thisWeek.reduce(0) { $0 + $1.emotionIntensity }) / Double(thisWeek.count)
        let lastWeekIntensity = lastWeek.isEmpty ? 0 : Double(lastWeek.reduce(0) { $0 + $1.emotionIntensity }) / Double(lastWeek.count)
        
        return WeeklyComparison(
            thisWeekCount: thisWeek.count,
            lastWeekCount: lastWeek.count,
            thisWeekIntensity: thisWeekIntensity,
            lastWeekIntensity: lastWeekIntensity
        )
    }
    
    var dailyData: [DailyDataPoint] {
        let calendar = Calendar.current
        var result: [DailyDataPoint] = []
        
        for dayOffset in (0..<7).reversed() {
            let date = calendar.date(byAdding: .day, value: -dayOffset, to: Date()) ?? Date()
            let dayKey = DateHelper.dayKey(from: date)
            
            let dayDrafts = draftsInPeriod.filter { DateHelper.dayKey(from: $0.createdAt) == dayKey }
            let avgIntensity = dayDrafts.isEmpty ? 0 : Double(dayDrafts.reduce(0) { $0 + $1.emotionIntensity }) / Double(dayDrafts.count)
            
            let formatter = DateFormatter()
            formatter.dateFormat = "EEE"
            
            result.append(DailyDataPoint(
                day: formatter.string(from: date),
                count: dayDrafts.count,
                avgIntensity: avgIntensity
            ))
        }
        
        return result
    }
    
    var outcomeData: [OutcomeDataPoint] {
        let abandoned = completedDrafts.filter { $0.draftStatus == .abandoned }.count
        let reworked = completedDrafts.filter { $0.draftStatus == .reworked }.count
        let sent = completedDrafts.filter { $0.draftStatus == .sentOutside }.count
        
        return [
            OutcomeDataPoint(outcome: "Abandoned", count: abandoned, color: Color(hex: "4ECDC4")),
            OutcomeDataPoint(outcome: "Reworked", count: reworked, color: Color(hex: "FFD700")),
            OutcomeDataPoint(outcome: "Sent", count: sent, color: Color(hex: "FFA94D"))
        ]
    }
}

struct WeeklyComparison {
    let thisWeekCount: Int
    let lastWeekCount: Int
    let thisWeekIntensity: Double
    let lastWeekIntensity: Double
    
    var countDifference: Int {
        thisWeekCount - lastWeekCount
    }
    
    var intensityDifference: Double {
        thisWeekIntensity - lastWeekIntensity
    }
    
    var isHeavierWeek: Bool {
        countDifference >= 3
    }
}

struct DailyDataPoint: Identifiable {
    let id = UUID()
    let day: String
    let count: Int
    let avgIntensity: Double
}

struct OutcomeDataPoint: Identifiable {
    let id = UUID()
    let outcome: String
    let count: Int
    let color: Color
}
