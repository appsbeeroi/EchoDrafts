import Foundation

struct EmotionTag: Codable, Identifiable {
    let id: UUID
    var name: String
    var iconName: String
    var toneGroup: String
    var colorHex: String
    var isDefault: Bool
    var sortOrder: Int
    
    init(
        id: UUID = UUID(),
        name: String,
        iconName: String,
        toneGroup: String = "neutral",
        colorHex: String = "FFD700",
        isDefault: Bool = false,
        sortOrder: Int = 0
    ) {
        self.id = id
        self.name = name
        self.iconName = iconName
        self.toneGroup = toneGroup
        self.colorHex = colorHex
        self.isDefault = isDefault
        self.sortOrder = sortOrder
    }
    
    static var defaultEmotions: [EmotionTag] {
        [
            EmotionTag(name: "Angry", iconName: "flame.fill", toneGroup: "negative", colorHex: "FF6B6B", isDefault: true, sortOrder: 0),
            EmotionTag(name: "Frustrated", iconName: "exclamationmark.triangle.fill", toneGroup: "negative", colorHex: "FFA94D", isDefault: true, sortOrder: 1),
            EmotionTag(name: "Sad", iconName: "cloud.rain.fill", toneGroup: "negative", colorHex: "74C0FC", isDefault: true, sortOrder: 2),
            EmotionTag(name: "Anxious", iconName: "wind", toneGroup: "negative", colorHex: "B197FC", isDefault: true, sortOrder: 3),
            EmotionTag(name: "Hurt", iconName: "heart.slash.fill", toneGroup: "negative", colorHex: "F783AC", isDefault: true, sortOrder: 4),
            EmotionTag(name: "Disappointed", iconName: "arrow.down.heart.fill", toneGroup: "negative", colorHex: "868E96", isDefault: true, sortOrder: 5),
            EmotionTag(name: "Overwhelmed", iconName: "waveform.path.ecg", toneGroup: "negative", colorHex: "FF8787", isDefault: true, sortOrder: 6),
            EmotionTag(name: "Confused", iconName: "questionmark.circle.fill", toneGroup: "neutral", colorHex: "FFE066", isDefault: true, sortOrder: 7)
        ]
    }
}
