import Foundation

struct DraftEntry: Codable, Identifiable {
    let id: UUID
    var recipientId: UUID?
    var recipientSnapshotName: String
    var title: String
    var body: String
    var createdAt: Date
    var updatedAt: Date
    var unlockAt: Date
    var originalEmotionId: UUID?
    var emotionIntensity: Int
    var triggerTagIds: [UUID]
    var draftStatus: DraftStatus
    var openedAt: Date?
    var finalDecisionAt: Date?
    var finalReflection: String
    var calmnessAfterOpen: Int?
    var wasEditedAfterUnlock: Bool
    var rewrittenFromDraftId: UUID?
    var favorite: Bool
    var isArchived: Bool
    
    init(
        id: UUID = UUID(),
        recipientId: UUID? = nil,
        recipientSnapshotName: String = "",
        title: String = "",
        body: String = "",
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        unlockAt: Date = Date(),
        originalEmotionId: UUID? = nil,
        emotionIntensity: Int = 3,
        triggerTagIds: [UUID] = [],
        draftStatus: DraftStatus = .sealed,
        openedAt: Date? = nil,
        finalDecisionAt: Date? = nil,
        finalReflection: String = "",
        calmnessAfterOpen: Int? = nil,
        wasEditedAfterUnlock: Bool = false,
        rewrittenFromDraftId: UUID? = nil,
        favorite: Bool = false,
        isArchived: Bool = false
    ) {
        self.id = id
        self.recipientId = recipientId
        self.recipientSnapshotName = recipientSnapshotName
        self.title = title
        self.body = body
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.unlockAt = unlockAt
        self.originalEmotionId = originalEmotionId
        self.emotionIntensity = emotionIntensity
        self.triggerTagIds = triggerTagIds
        self.draftStatus = draftStatus
        self.openedAt = openedAt
        self.finalDecisionAt = finalDecisionAt
        self.finalReflection = finalReflection
        self.calmnessAfterOpen = calmnessAfterOpen
        self.wasEditedAfterUnlock = wasEditedAfterUnlock
        self.rewrittenFromDraftId = rewrittenFromDraftId
        self.favorite = favorite
        self.isArchived = isArchived
    }
    
    var isSealed: Bool {
        draftStatus == .sealed && Date() < unlockAt
    }
    
    var isReadyToOpen: Bool {
        draftStatus == .sealed && Date() >= unlockAt
    }
    
    var timeRemaining: TimeInterval {
        max(0, unlockAt.timeIntervalSince(Date()))
    }
    
    var displayTitle: String {
        if !title.isEmpty {
            return title
        }
        let firstLine = body.components(separatedBy: .newlines).first ?? ""
        return String(firstLine.prefix(50))
    }
}

enum DraftStatus: String, Codable {
    case sealed
    case opened
    case reworked
    case abandoned
    case sentOutside
    case archived
}
