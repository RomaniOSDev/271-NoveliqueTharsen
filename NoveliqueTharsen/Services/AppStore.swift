import Foundation
import Combine

final class AppStore: ObservableObject {
    static let shared = AppStore()

    @Published var hasCompletedOnboarding: Bool {
        didSet { UserDefaults.standard.set(hasCompletedOnboarding, forKey: Keys.onboarding) }
    }

    @Published var snippets: [StorySnippet] {
        didSet { persist(snippets, key: Keys.snippets) }
    }

    @Published var captions: [CaptionEntry] {
        didSet { persist(captions, key: Keys.captions) }
    }

    @Published var collections: [MediaCollection] {
        didSet { persist(collections, key: Keys.collections) }
    }

    @Published var stats: AppStats {
        didSet { persist(stats, key: Keys.stats) }
    }

    @Published var soundEnabled: Bool {
        didSet { UserDefaults.standard.set(soundEnabled, forKey: Keys.soundEnabled) }
    }

    @Published var hapticsEnabled: Bool {
        didSet { UserDefaults.standard.set(hapticsEnabled, forKey: Keys.hapticsEnabled) }
    }

    @Published private(set) var completedPromptDayKey: String? {
        didSet { UserDefaults.standard.set(completedPromptDayKey, forKey: Keys.completedPromptDay) }
    }

    private enum Keys {
        static let onboarding = "hasCompletedOnboarding"
        static let snippets = "storySnippets"
        static let captions = "captionEntries"
        static let collections = "mediaCollections"
        static let stats = "appStats"
        static let soundEnabled = "soundEnabled"
        static let hapticsEnabled = "hapticsEnabled"
        static let completedPromptDay = "completedPromptDayKey"
    }

    private init() {
        hasCompletedOnboarding = UserDefaults.standard.bool(forKey: Keys.onboarding)
        snippets = Self.load([StorySnippet].self, key: Keys.snippets) ?? []
        captions = Self.load([CaptionEntry].self, key: Keys.captions) ?? []
        collections = Self.load([MediaCollection].self, key: Keys.collections) ?? Self.defaultCollections()
        stats = Self.load(AppStats.self, key: Keys.stats) ?? .empty
        if UserDefaults.standard.object(forKey: Keys.soundEnabled) == nil {
            soundEnabled = true
        } else {
            soundEnabled = UserDefaults.standard.bool(forKey: Keys.soundEnabled)
        }
        if UserDefaults.standard.object(forKey: Keys.hapticsEnabled) == nil {
            hapticsEnabled = true
        } else {
            hapticsEnabled = UserDefaults.standard.bool(forKey: Keys.hapticsEnabled)
        }
        completedPromptDayKey = UserDefaults.standard.string(forKey: Keys.completedPromptDay)
        refreshStreak()
        recalculateFavourites()
    }

    var todaysPrompt: String {
        DailyPromptCatalog.prompt()
    }

    var isTodaysPromptCompleted: Bool {
        completedPromptDayKey == DailyPromptCatalog.dayKey()
    }

    func completeOnboarding() {
        hasCompletedOnboarding = true
        HapticManager.notification(.success)
        SoundManager.success()
    }

    func addSnippet(_ item: StorySnippet, fromDailyPrompt: Bool = false) {
        snippets.insert(item, at: 0)
        stats.itemsAdded += 1
        if fromDailyPrompt {
            markTodaysPromptCompleted()
        }
        markActivity()
        HapticManager.impact(.light)
        SoundManager.tap()
    }

    func updateSnippet(_ item: StorySnippet) {
        guard let index = snippets.firstIndex(where: { $0.id == item.id }) else { return }
        snippets[index] = item
        recalculateFavourites()
        HapticManager.selection()
        SoundManager.tap()
    }

    func deleteSnippet(_ item: StorySnippet) {
        snippets.removeAll { $0.id == item.id }
        recalculateFavourites()
        HapticManager.notification(.warning)
        SoundManager.warning()
    }

    func toggleSnippetFavorite(_ item: StorySnippet) {
        guard let index = snippets.firstIndex(where: { $0.id == item.id }) else { return }
        snippets[index].isFavorite.toggle()
        recalculateFavourites()
        HapticManager.impact(.medium)
        SoundManager.tap()
    }

    func addCaption(_ item: CaptionEntry, fromDailyPrompt: Bool = false) {
        captions.insert(item, at: 0)
        stats.entriesWritten += 1
        if fromDailyPrompt {
            markTodaysPromptCompleted()
        }
        markActivity()
        HapticManager.impact(.light)
        SoundManager.tap()
    }

    func updateCaption(_ item: CaptionEntry) {
        guard let index = captions.firstIndex(where: { $0.id == item.id }) else { return }
        captions[index] = item
        HapticManager.selection()
        SoundManager.tap()
    }

    func deleteCaption(_ item: CaptionEntry) {
        captions.removeAll { $0.id == item.id }
        HapticManager.notification(.warning)
        SoundManager.warning()
    }

    func addCollection(_ item: MediaCollection) {
        collections.insert(item, at: 0)
        HapticManager.impact(.light)
        SoundManager.tap()
    }

    func updateCollection(_ item: MediaCollection) {
        guard let index = collections.firstIndex(where: { $0.id == item.id }) else { return }
        collections[index] = item
        recalculateFavourites()
        HapticManager.selection()
        SoundManager.tap()
    }

    func deleteCollection(_ item: MediaCollection) {
        guard !item.isPredefined else { return }
        collections.removeAll { $0.id == item.id }
        recalculateFavourites()
        HapticManager.notification(.warning)
        SoundManager.warning()
    }

    func toggleCollectionFavorite(_ item: MediaCollection) {
        guard let index = collections.firstIndex(where: { $0.id == item.id }) else { return }
        collections[index].isFavorite.toggle()
        recalculateFavourites()
        HapticManager.impact(.medium)
        SoundManager.tap()
    }

    func markTodaysPromptCompleted() {
        completedPromptDayKey = DailyPromptCatalog.dayKey()
    }

    func recordFocusSessionCompleted() {
        stats.focusSessionsCompleted += 1
    }

    var achievements: [Achievement] {
        [
            Achievement(
                id: "first_snippet",
                title: "First Snippet",
                detail: "Add your first story snippet",
                emoji: "✨",
                isUnlocked: stats.itemsAdded >= 1,
                progress: min(Double(stats.itemsAdded) / 1.0, 1.0)
            ),
            Achievement(
                id: "storyteller",
                title: "Storyteller",
                detail: "Create 5 story snippets",
                emoji: "📖",
                isUnlocked: stats.itemsAdded >= 5,
                progress: min(Double(stats.itemsAdded) / 5.0, 1.0)
            ),
            Achievement(
                id: "caption_craft",
                title: "Caption Craft",
                detail: "Write 3 captions",
                emoji: "✍️",
                isUnlocked: stats.entriesWritten >= 3,
                progress: min(Double(stats.entriesWritten) / 3.0, 1.0)
            ),
            Achievement(
                id: "wordsmith",
                title: "Wordsmith",
                detail: "Write 10 captions",
                emoji: "🖋️",
                isUnlocked: stats.entriesWritten >= 10,
                progress: min(Double(stats.entriesWritten) / 10.0, 1.0)
            ),
            Achievement(
                id: "collector",
                title: "Collector",
                detail: "Favorite 3 items",
                emoji: "⭐️",
                isUnlocked: stats.favouritesCount >= 3,
                progress: min(Double(stats.favouritesCount) / 3.0, 1.0)
            ),
            Achievement(
                id: "streak_3",
                title: "Warm Streak",
                detail: "Stay active for 3 days",
                emoji: "🔥",
                isUnlocked: stats.streakDays >= 3,
                progress: min(Double(stats.streakDays) / 3.0, 1.0)
            ),
            Achievement(
                id: "streak_7",
                title: "Weekly Flame",
                detail: "Stay active for 7 days",
                emoji: "🌟",
                isUnlocked: stats.streakDays >= 7,
                progress: min(Double(stats.streakDays) / 7.0, 1.0)
            ),
            Achievement(
                id: "focus_3",
                title: "Deep Focus",
                detail: "Finish 3 focus write sessions",
                emoji: "⏱️",
                isUnlocked: stats.focusSessionsCompleted >= 3,
                progress: min(Double(stats.focusSessionsCompleted) / 3.0, 1.0)
            )
        ]
    }

    func resetAll() {
        snippets = []
        captions = []
        collections = Self.defaultCollections()
        stats = .empty
        completedPromptDayKey = nil
        hasCompletedOnboarding = false
        HapticManager.notification(.error)
    }

    private func recalculateFavourites() {
        let snippetFavs = snippets.filter(\.isFavorite).count
        let collectionFavs = collections.filter(\.isFavorite).count
        stats.favouritesCount = snippetFavs + collectionFavs
    }

    private func markActivity() {
        refreshStreak()
    }

    private func refreshStreak() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        if let last = stats.lastActiveDate {
            let lastDay = calendar.startOfDay(for: last)
            let diff = calendar.dateComponents([.day], from: lastDay, to: today).day ?? 0
            if diff == 0 {
                return
            } else if diff == 1 {
                stats.streakDays += 1
            } else {
                stats.streakDays = 1
            }
        } else {
            stats.streakDays = 1
        }
        stats.lastActiveDate = Date()
    }

    private func persist<T: Encodable>(_ value: T, key: String) {
        if let data = try? JSONEncoder().encode(value) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    private static func load<T: Decodable>(_ type: T.Type, key: String) -> T? {
        guard let data = UserDefaults.standard.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }

    private static func defaultCollections() -> [MediaCollection] {
        [
            MediaCollection(title: "Golden Hour", subtitle: "Warm light moments", emoji: "🌅"),
            MediaCollection(title: "City Pulse", subtitle: "Urban story frames", emoji: "🏙️"),
            MediaCollection(title: "Quiet Paths", subtitle: "Calm nature walks", emoji: "🌿"),
            MediaCollection(title: "Night Glow", subtitle: "After-dark scenes", emoji: "🌙"),
            MediaCollection(title: "People & Faces", subtitle: "Portrait narratives", emoji: "👤"),
            MediaCollection(title: "Travel Notes", subtitle: "Journey highlights", emoji: "✈️")
        ]
    }
}
