import Foundation

struct RecipientProfile: Codable, Identifiable {
    let id: UUID
    var name: String
    var relationshipLabel: String
    var colorHex: String
    var note: String
    var isPinned: Bool
    var createdAt: Date
    var updatedAt: Date
    var lastUsedAt: Date?
    
    init(
        id: UUID = UUID(),
        name: String,
        relationshipLabel: String = "",
        colorHex: String = "FFD700",
        note: String = "",
        isPinned: Bool = false,
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        lastUsedAt: Date? = nil
    ) {
        self.id = id
        self.name = name
        self.relationshipLabel = relationshipLabel
        self.colorHex = colorHex
        self.note = note
        self.isPinned = isPinned
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.lastUsedAt = lastUsedAt
    }
}
