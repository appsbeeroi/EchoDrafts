import Foundation

struct TriggerTag: Codable, Identifiable {
    let id: UUID
    var name: String
    var category: String
    var isDefault: Bool
    
    init(
        id: UUID = UUID(),
        name: String,
        category: String = "general",
        isDefault: Bool = false
    ) {
        self.id = id
        self.name = name
        self.category = category
        self.isDefault = isDefault
    }
    
    static var defaultTriggers: [TriggerTag] {
        [
            TriggerTag(name: "Work conflict", category: "work", isDefault: true),
            TriggerTag(name: "Deadline pressure", category: "work", isDefault: true),
            TriggerTag(name: "Unfair treatment", category: "work", isDefault: true),
            TriggerTag(name: "Relationship issue", category: "personal", isDefault: true),
            TriggerTag(name: "Family tension", category: "family", isDefault: true),
            TriggerTag(name: "Miscommunication", category: "general", isDefault: true),
            TriggerTag(name: "Feeling ignored", category: "personal", isDefault: true),
            TriggerTag(name: "Money stress", category: "personal", isDefault: true)
        ]
    }
}
