import Foundation

struct AppSettings: Codable {
    var defaultCooldownHours: Int
    var allowQuickTemplates: Bool
    var requireReflectionOnDecision: Bool
    var hapticsEnabled: Bool
    var accentColorName: String
    var lockPreviewMode: LockPreviewMode
    var analyticsWindowDays: Int
    
    init(
        defaultCooldownHours: Int = 3,
        allowQuickTemplates: Bool = true,
        requireReflectionOnDecision: Bool = false,
        hapticsEnabled: Bool = true,
        accentColorName: String = "gold",
        lockPreviewMode: LockPreviewMode = .showRecipientOnly,
        analyticsWindowDays: Int = 30
    ) {
        self.defaultCooldownHours = defaultCooldownHours
        self.allowQuickTemplates = allowQuickTemplates
        self.requireReflectionOnDecision = requireReflectionOnDecision
        self.hapticsEnabled = hapticsEnabled
        self.accentColorName = accentColorName
        self.lockPreviewMode = lockPreviewMode
        self.analyticsWindowDays = analyticsWindowDays
    }
    
    static var `default`: AppSettings {
        AppSettings()
    }
}

enum LockPreviewMode: String, Codable {
    case hideAll
    case showRecipientOnly
    case showEmotionOnly
}
