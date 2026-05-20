import SwiftUI

@Observable
final class SettingsViewModel {
    
    var storage = StorageManager.shared
    
    var showPrivacyPolicy = false
    var showTermsOfService = false
    var showAboutApp = false
    var showShareSheet = false
    var showExportSheet = false
    var showClearDataAlert = false
    var showClearDataConfirm = false
    
    var hapticsEnabled: Bool {
        get { storage.settings.hapticsEnabled }
        set {
            var settings = storage.settings
            settings.hapticsEnabled = newValue
            storage.saveSettings(settings)
            if newValue {
                HapticsManager.shared.selection()
            }
        }
    }
    
    var quickTemplatesEnabled: Bool {
        get { storage.settings.allowQuickTemplates }
        set {
            var settings = storage.settings
            settings.allowQuickTemplates = newValue
            storage.saveSettings(settings)
            HapticsManager.shared.selection()
        }
    }
    
    var requireReflection: Bool {
        get { storage.settings.requireReflectionOnDecision }
        set {
            var settings = storage.settings
            settings.requireReflectionOnDecision = newValue
            storage.saveSettings(settings)
            HapticsManager.shared.selection()
        }
    }
    
    var defaultCooldownHours: Int {
        get { storage.settings.defaultCooldownHours }
        set {
            var settings = storage.settings
            settings.defaultCooldownHours = newValue
            storage.saveSettings(settings)
            HapticsManager.shared.selection()
        }
    }
    
    let cooldownOptions = [1, 3, 6, 12, 24, 48, 72]
    
    var totalDrafts: Int {
        storage.drafts.count
    }
    
    var totalRecipients: Int {
        storage.recipients.count
    }
    
    var exportData: String {
        let data = ExportData(
            drafts: storage.drafts,
            recipients: storage.recipients,
            emotions: storage.emotions,
            triggers: storage.triggers,
            settings: storage.settings
        )
        
        guard let jsonData = try? JSONEncoder().encode(data),
              let jsonString = String(data: jsonData, encoding: .utf8) else {
            return "{}"
        }
        
        return jsonString
    }
    
    func clearAllData() {
        UserDefaults.standard.removeObject(forKey: "drafts_v1")
        UserDefaults.standard.removeObject(forKey: "recipients_v1")
        UserDefaults.standard.removeObject(forKey: "emotions_v1")
        UserDefaults.standard.removeObject(forKey: "triggers_v1")
        UserDefaults.standard.removeObject(forKey: "settings_v1")
        UserDefaults.standard.removeObject(forKey: "data_seeded_v1")
        
        HapticsManager.shared.notification(.warning)
    }
    
    func shareApp() {
        showShareSheet = true
        HapticsManager.shared.impact(.medium)
    }
}

struct ExportData: Codable {
    let drafts: [DraftEntry]
    let recipients: [RecipientProfile]
    let emotions: [EmotionTag]
    let triggers: [TriggerTag]
    let settings: AppSettings
}
