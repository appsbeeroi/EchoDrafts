import Foundation

@Observable
final class StorageManager {
    
    static let shared = StorageManager()
    
    private let draftsKey = "drafts_v1"
    private let recipientsKey = "recipients_v1"
    private let emotionsKey = "emotions_v1"
    private let triggersKey = "triggers_v1"
    private let settingsKey = "settings_v1"
    
    var drafts: [DraftEntry] = []
    var recipients: [RecipientProfile] = []
    var emotions: [EmotionTag] = []
    var triggers: [TriggerTag] = []
    var settings: AppSettings = .default
    
    private init() {
        loadAll()
        seedDataIfNeeded()
    }
    
    private func loadAll() {
        drafts = load(key: draftsKey) ?? []
        recipients = load(key: recipientsKey) ?? []
        emotions = load(key: emotionsKey) ?? []
        triggers = load(key: triggersKey) ?? []
        settings = load(key: settingsKey) ?? .default
    }
    
    private func load<T: Codable>(key: String) -> T? {
        guard let data = UserDefaults.standard.data(forKey: key) else { return nil }
        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            return nil
        }
    }
    
    private func save<T: Codable>(_ value: T, key: String) {
        do {
            let data = try JSONEncoder().encode(value)
            UserDefaults.standard.set(data, forKey: key)
        } catch {}
    }
    
    private func seedDataIfNeeded() {
        let seededKey = "data_seeded_v2"
        guard !UserDefaults.standard.bool(forKey: seededKey) else { return }
        
        drafts = []
        recipients = []
        
        if emotions.isEmpty {
            emotions = EmotionTag.defaultEmotions
            save(emotions, key: emotionsKey)
        }
        
        if triggers.isEmpty {
            triggers = TriggerTag.defaultTriggers
            save(triggers, key: triggersKey)
        }
        
        if drafts.isEmpty {
            createDemoDrafts()
        }
        
        UserDefaults.standard.set(true, forKey: seededKey)
    }
    
    private func createDemoDrafts() {
        let angry = emotions.first { $0.name == "Angry" }
        let frustrated = emotions.first { $0.name == "Frustrated" }
        let hurt = emotions.first { $0.name == "Hurt" }
        let anxious = emotions.first { $0.name == "Anxious" }
        let sad = emotions.first { $0.name == "Sad" }
        let disappointed = emotions.first { $0.name == "Disappointed" }
        let overwhelmed = emotions.first { $0.name == "Overwhelmed" }
        
        let workTrigger = triggers.first { $0.name == "Work conflict" }
        let relationshipTrigger = triggers.first { $0.name == "Relationship issue" }
        let familyTrigger = triggers.first { $0.name == "Family tension" }
        let ignoredTrigger = triggers.first { $0.name == "Feeling ignored" }
        
        var demoDrafts: [DraftEntry] = []
        
        demoDrafts.append(DraftEntry(
            recipientSnapshotName: "Manager",
            title: "",
            body: "I cannot believe you assigned this project to someone else without even discussing it with me first. I have been working on this for weeks and you just handed it over like my effort meant nothing.",
            createdAt: Date().addingTimeInterval(-3600 * 2),
            updatedAt: Date().addingTimeInterval(-3600 * 2),
            unlockAt: Date().addingTimeInterval(3600 * 4),
            originalEmotionId: angry?.id,
            emotionIntensity: 4,
            triggerTagIds: [workTrigger?.id].compactMap { $0 },
            draftStatus: .sealed
        ))
        
        demoDrafts.append(DraftEntry(
            recipientSnapshotName: "Sarah",
            title: "",
            body: "You said you would call me back and it has been three days. I thought we were closer than this. Do you even care about our friendship anymore?",
            createdAt: Date().addingTimeInterval(-3600 * 5),
            updatedAt: Date().addingTimeInterval(-3600 * 5),
            unlockAt: Date().addingTimeInterval(3600 * 8),
            originalEmotionId: hurt?.id,
            emotionIntensity: 3,
            triggerTagIds: [ignoredTrigger?.id].compactMap { $0 },
            draftStatus: .sealed
        ))
        
        demoDrafts.append(DraftEntry(
            recipientSnapshotName: "Team Lead",
            title: "",
            body: "The deadline you set is completely unrealistic. Nobody can finish this quality of work in just two days. It feels like you are setting us up to fail.",
            createdAt: Date().addingTimeInterval(-86400 * 1),
            updatedAt: Date().addingTimeInterval(-86400 * 1),
            unlockAt: Date().addingTimeInterval(-3600 * 2),
            originalEmotionId: overwhelmed?.id,
            emotionIntensity: 5,
            triggerTagIds: [workTrigger?.id].compactMap { $0 },
            draftStatus: .sealed
        ))
        
        demoDrafts.append(DraftEntry(
            recipientSnapshotName: "Partner",
            title: "",
            body: "I feel like you never listen to me when I try to explain how your words affect me. Every time I bring something up you get defensive instead of trying to understand.",
            createdAt: Date().addingTimeInterval(-86400 * 1 - 3600 * 3),
            updatedAt: Date().addingTimeInterval(-86400 * 1 - 3600 * 3),
            unlockAt: Date().addingTimeInterval(-3600 * 6),
            originalEmotionId: frustrated?.id,
            emotionIntensity: 4,
            triggerTagIds: [relationshipTrigger?.id].compactMap { $0 },
            draftStatus: .sealed
        ))
        
        demoDrafts.append(DraftEntry(
            recipientSnapshotName: "Alex",
            title: "",
            body: "Why do you always have to make everything about yourself? Every single time we talk, somehow the conversation always ends up being about your problems and never mine.",
            createdAt: Date().addingTimeInterval(-86400 * 3),
            updatedAt: Date().addingTimeInterval(-86400 * 2),
            unlockAt: Date().addingTimeInterval(-86400 * 2),
            originalEmotionId: frustrated?.id,
            emotionIntensity: 3,
            triggerTagIds: [ignoredTrigger?.id].compactMap { $0 },
            draftStatus: .abandoned,
            openedAt: Date().addingTimeInterval(-86400 * 2),
            finalDecisionAt: Date().addingTimeInterval(-86400 * 2),
            finalReflection: "Realized I was overreacting. We both had a tough week.",
            calmnessAfterOpen: 4
        ))
        
        demoDrafts.append(DraftEntry(
            recipientSnapshotName: "Family Chat",
            title: "",
            body: "I am so tired of being the one who always has to organize everything. Nobody ever helps and then everyone complains about the results. Maybe next time you can all figure it out yourselves.",
            createdAt: Date().addingTimeInterval(-86400 * 5),
            updatedAt: Date().addingTimeInterval(-86400 * 4),
            unlockAt: Date().addingTimeInterval(-86400 * 4),
            originalEmotionId: hurt?.id,
            emotionIntensity: 4,
            triggerTagIds: [familyTrigger?.id].compactMap { $0 },
            draftStatus: .reworked,
            openedAt: Date().addingTimeInterval(-86400 * 4),
            finalDecisionAt: Date().addingTimeInterval(-86400 * 4),
            finalReflection: "Rewrote a calmer version asking for help instead of blaming.",
            calmnessAfterOpen: 3
        ))
        
        demoDrafts.append(DraftEntry(
            recipientSnapshotName: "Boss",
            title: "",
            body: "I cannot keep working these hours without any recognition or compensation. This is exploitation and I am done pretending everything is fine.",
            createdAt: Date().addingTimeInterval(-86400 * 7),
            updatedAt: Date().addingTimeInterval(-86400 * 6),
            unlockAt: Date().addingTimeInterval(-86400 * 6),
            originalEmotionId: angry?.id,
            emotionIntensity: 5,
            triggerTagIds: [workTrigger?.id].compactMap { $0 },
            draftStatus: .abandoned,
            openedAt: Date().addingTimeInterval(-86400 * 6),
            finalDecisionAt: Date().addingTimeInterval(-86400 * 6),
            finalReflection: "After cooling down I scheduled a proper meeting to discuss workload.",
            calmnessAfterOpen: 4
        ))
        
        demoDrafts.append(DraftEntry(
            recipientSnapshotName: "Mom",
            title: "",
            body: "I wish you would stop comparing me to my sister all the time. We are different people and I am tired of feeling like I am never good enough in your eyes.",
            createdAt: Date().addingTimeInterval(-86400 * 10),
            updatedAt: Date().addingTimeInterval(-86400 * 9),
            unlockAt: Date().addingTimeInterval(-86400 * 9),
            originalEmotionId: sad?.id,
            emotionIntensity: 4,
            triggerTagIds: [familyTrigger?.id].compactMap { $0 },
            draftStatus: .sentOutside,
            openedAt: Date().addingTimeInterval(-86400 * 9),
            finalDecisionAt: Date().addingTimeInterval(-86400 * 9),
            finalReflection: "Had a calm conversation about this instead of sending the angry version.",
            calmnessAfterOpen: 3
        ))
        
        demoDrafts.append(DraftEntry(
            recipientSnapshotName: "Colleague",
            title: "",
            body: "Taking credit for my ideas in the meeting was really low. I expected more from someone I thought was a friend.",
            createdAt: Date().addingTimeInterval(-86400 * 12),
            updatedAt: Date().addingTimeInterval(-86400 * 11),
            unlockAt: Date().addingTimeInterval(-86400 * 11),
            originalEmotionId: disappointed?.id,
            emotionIntensity: 3,
            triggerTagIds: [workTrigger?.id].compactMap { $0 },
            draftStatus: .abandoned,
            openedAt: Date().addingTimeInterval(-86400 * 11),
            finalDecisionAt: Date().addingTimeInterval(-86400 * 11),
            finalReflection: "Decided to address this privately and set clearer boundaries.",
            calmnessAfterOpen: 4
        ))
        
        demoDrafts.append(DraftEntry(
            recipientSnapshotName: "Best Friend",
            title: "",
            body: "I cannot believe you told everyone about what I shared with you in confidence. That was supposed to stay between us and now everyone knows.",
            createdAt: Date().addingTimeInterval(-86400 * 14),
            updatedAt: Date().addingTimeInterval(-86400 * 13),
            unlockAt: Date().addingTimeInterval(-86400 * 13),
            originalEmotionId: hurt?.id,
            emotionIntensity: 5,
            triggerTagIds: [relationshipTrigger?.id].compactMap { $0 },
            draftStatus: .reworked,
            openedAt: Date().addingTimeInterval(-86400 * 13),
            finalDecisionAt: Date().addingTimeInterval(-86400 * 13),
            finalReflection: "Expressed my hurt feelings without attacking. We worked through it.",
            calmnessAfterOpen: 3
        ))
        
        demoDrafts.append(DraftEntry(
            recipientSnapshotName: "Partner",
            title: "",
            body: "Sometimes I feel like we are just roommates going through the motions. When was the last time we actually connected?",
            createdAt: Date().addingTimeInterval(-86400 * 4),
            updatedAt: Date().addingTimeInterval(-86400 * 3),
            unlockAt: Date().addingTimeInterval(-86400 * 3),
            originalEmotionId: sad?.id,
            emotionIntensity: 3,
            triggerTagIds: [relationshipTrigger?.id].compactMap { $0 },
            draftStatus: .sentOutside,
            openedAt: Date().addingTimeInterval(-86400 * 3),
            finalDecisionAt: Date().addingTimeInterval(-86400 * 3),
            finalReflection: "Shared my feelings gently and we planned a date night.",
            calmnessAfterOpen: 4
        ))
        
        demoDrafts.append(DraftEntry(
            recipientSnapshotName: "Manager",
            title: "",
            body: "The way you spoke to me in front of the whole team was humiliating. A good leader gives feedback privately.",
            createdAt: Date().addingTimeInterval(-86400 * 2),
            updatedAt: Date().addingTimeInterval(-86400 * 2),
            unlockAt: Date().addingTimeInterval(-86400 * 1),
            originalEmotionId: angry?.id,
            emotionIntensity: 4,
            triggerTagIds: [workTrigger?.id].compactMap { $0 },
            draftStatus: .opened,
            openedAt: Date().addingTimeInterval(-3600 * 12)
        ))
        
        let demoRecipients = [
            RecipientProfile(name: "Manager", relationshipLabel: "Work", colorHex: "FF6B6B"),
            RecipientProfile(name: "Partner", relationshipLabel: "Personal", colorHex: "FFD700"),
            RecipientProfile(name: "Mom", relationshipLabel: "Family", colorHex: "74C0FC"),
            RecipientProfile(name: "Best Friend", relationshipLabel: "Friends", colorHex: "4ECDC4"),
            RecipientProfile(name: "Alex", relationshipLabel: "Friends", colorHex: "B197FC")
        ]
        
        drafts = demoDrafts
        recipients = demoRecipients
        save(drafts, key: draftsKey)
        save(recipients, key: recipientsKey)
    }
    
    func saveDraft(_ draft: DraftEntry) {
        if let index = drafts.firstIndex(where: { $0.id == draft.id }) {
            drafts[index] = draft
        } else {
            drafts.insert(draft, at: 0)
        }
        save(drafts, key: draftsKey)
    }
    
    func deleteDraft(_ draft: DraftEntry) {
        drafts.removeAll { $0.id == draft.id }
        save(drafts, key: draftsKey)
    }
    
    func saveRecipient(_ recipient: RecipientProfile) {
        if let index = recipients.firstIndex(where: { $0.id == recipient.id }) {
            recipients[index] = recipient
        } else {
            recipients.append(recipient)
        }
        save(recipients, key: recipientsKey)
    }
    
    func saveSettings(_ newSettings: AppSettings) {
        settings = newSettings
        save(settings, key: settingsKey)
    }
    
    func emotion(for id: UUID?) -> EmotionTag? {
        guard let id else { return nil }
        return emotions.first { $0.id == id }
    }
    
    var sealedDrafts: [DraftEntry] {
        drafts.filter { $0.isSealed && !$0.isArchived }
    }
    
    var readyToOpenDrafts: [DraftEntry] {
        drafts.filter { $0.isReadyToOpen && !$0.isArchived }
    }
    
    var openedDrafts: [DraftEntry] {
        drafts.filter { $0.draftStatus == .opened && !$0.isArchived }
    }
    
    var activeDrafts: [DraftEntry] {
        drafts.filter { !$0.isArchived && ($0.draftStatus == .sealed || $0.draftStatus == .opened) }
    }
    
    var archivedDrafts: [DraftEntry] {
        drafts.filter { $0.isArchived || $0.draftStatus == .abandoned || $0.draftStatus == .reworked || $0.draftStatus == .sentOutside }
    }
    
    func draftsCreatedInLast(days: Int) -> [DraftEntry] {
        let cutoff = Calendar.current.date(byAdding: .day, value: -days, to: Date()) ?? Date()
        return drafts.filter { $0.createdAt >= cutoff }
    }
    
    var nextToUnlock: DraftEntry? {
        sealedDrafts.min { $0.unlockAt < $1.unlockAt }
    }
}
