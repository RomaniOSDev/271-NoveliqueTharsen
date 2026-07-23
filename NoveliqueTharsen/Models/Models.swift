import Foundation

enum SnippetMood: String, Codable, CaseIterable, Identifiable {
    case none
    case calm
    case energetic
    case nostalgic
    case mysterious
    case joyful
    case melancholic

    var id: String { rawValue }

    var label: String {
        switch self {
        case .none: return "None"
        case .calm: return "Calm"
        case .energetic: return "Energetic"
        case .nostalgic: return "Nostalgic"
        case .mysterious: return "Mysterious"
        case .joyful: return "Joyful"
        case .melancholic: return "Melancholic"
        }
    }

    var emoji: String {
        switch self {
        case .none: return "⚪️"
        case .calm: return "🌿"
        case .energetic: return "⚡️"
        case .nostalgic: return "🕰️"
        case .mysterious: return "🌑"
        case .joyful: return "☀️"
        case .melancholic: return "🌧️"
        }
    }
}

struct StorySnippet: Identifiable, Codable, Equatable {
    var id: UUID
    var emoji: String
    var title: String
    var description: String
    var mood: SnippetMood
    var isFavorite: Bool
    var createdAt: Date

    init(
        id: UUID = UUID(),
        emoji: String,
        title: String,
        description: String,
        mood: SnippetMood = .none,
        isFavorite: Bool = false,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.emoji = emoji
        self.title = title
        self.description = description
        self.mood = mood
        self.isFavorite = isFavorite
        self.createdAt = createdAt
    }

    enum CodingKeys: String, CodingKey {
        case id, emoji, title, description, mood, isFavorite, createdAt
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        emoji = try container.decode(String.self, forKey: .emoji)
        title = try container.decode(String.self, forKey: .title)
        description = try container.decode(String.self, forKey: .description)
        mood = try container.decodeIfPresent(SnippetMood.self, forKey: .mood) ?? .none
        isFavorite = try container.decode(Bool.self, forKey: .isFavorite)
        createdAt = try container.decode(Date.self, forKey: .createdAt)
    }
}

struct CaptionEntry: Identifiable, Codable, Equatable {
    var id: UUID
    var title: String
    var caption: String
    var createdAt: Date

    init(id: UUID = UUID(), title: String, caption: String, createdAt: Date = Date()) {
        self.id = id
        self.title = title
        self.caption = caption
        self.createdAt = createdAt
    }
}

struct MediaCollection: Identifiable, Codable, Equatable {
    var id: UUID
    var title: String
    var subtitle: String
    var emoji: String
    var isFavorite: Bool
    var isPredefined: Bool

    init(
        id: UUID = UUID(),
        title: String,
        subtitle: String,
        emoji: String,
        isFavorite: Bool = false,
        isPredefined: Bool = true
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.emoji = emoji
        self.isFavorite = isFavorite
        self.isPredefined = isPredefined
    }
}

struct Achievement: Identifiable {
    let id: String
    let title: String
    let detail: String
    let emoji: String
    let isUnlocked: Bool
    let progress: Double
}

struct AppStats: Codable, Equatable {
    var itemsAdded: Int
    var entriesWritten: Int
    var favouritesCount: Int
    var streakDays: Int
    var lastActiveDate: Date?
    var focusSessionsCompleted: Int

    static let empty = AppStats(
        itemsAdded: 0,
        entriesWritten: 0,
        favouritesCount: 0,
        streakDays: 0,
        lastActiveDate: nil,
        focusSessionsCompleted: 0
    )

    enum CodingKeys: String, CodingKey {
        case itemsAdded, entriesWritten, favouritesCount, streakDays, lastActiveDate, focusSessionsCompleted
    }

    init(
        itemsAdded: Int,
        entriesWritten: Int,
        favouritesCount: Int,
        streakDays: Int,
        lastActiveDate: Date?,
        focusSessionsCompleted: Int
    ) {
        self.itemsAdded = itemsAdded
        self.entriesWritten = entriesWritten
        self.favouritesCount = favouritesCount
        self.streakDays = streakDays
        self.lastActiveDate = lastActiveDate
        self.focusSessionsCompleted = focusSessionsCompleted
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        itemsAdded = try container.decode(Int.self, forKey: .itemsAdded)
        entriesWritten = try container.decode(Int.self, forKey: .entriesWritten)
        favouritesCount = try container.decode(Int.self, forKey: .favouritesCount)
        streakDays = try container.decode(Int.self, forKey: .streakDays)
        lastActiveDate = try container.decodeIfPresent(Date.self, forKey: .lastActiveDate)
        focusSessionsCompleted = try container.decodeIfPresent(Int.self, forKey: .focusSessionsCompleted) ?? 0
    }
}

enum CaptionTone: String, CaseIterable, Identifiable {
    case warm
    case cinematic
    case witty

    var id: String { rawValue }

    var label: String {
        switch self {
        case .warm: return "Warm"
        case .cinematic: return "Cinematic"
        case .witty: return "Witty"
        }
    }

    var starter: String {
        switch self {
        case .warm:
            return "Soft light, softer words — here’s what stayed with me today:"
        case .cinematic:
            return "Wide shot. Quiet cut. A moment worth holding:"
        case .witty:
            return "Plot twist: this was supposed to be ordinary. It wasn’t."
        }
    }
}

enum DailyPromptCatalog {
    static let prompts: [String] = [
        "Describe a place that feels like a beginning.",
        "Write about light falling on something ordinary.",
        "Capture a sound that changed the mood of a room.",
        "Tell a story in three short lines.",
        "What did silence look like today?",
        "Frame a memory as if it were a film still.",
        "Write the caption you’d put under a rain-soaked window.",
        "Describe a face without naming any features.",
        "What color dominated your day — and why?",
        "Write about a door you almost opened.",
        "Narrate a walk as a sequence of small discoveries.",
        "Describe warmth without mentioning temperature.",
        "Write the first sentence of a travel note you’ll never publish.",
        "Capture the energy of a crowded street in one paragraph.",
        "What object on your desk could start a story?",
        "Write about waiting — and what the waiting was for.",
        "Describe dusk as a character entering the scene.",
        "Tell a micro-story that ends on a question.",
        "Write about a scent that pulls you backward in time.",
        "Frame today’s highlight like a chapter title.",
        "Describe motion: a train, a bike, a glance.",
        "Write the softest version of a bold feeling.",
        "Capture a conversation you only overheard in pieces.",
        "What would tonight’s sky say in a caption?",
        "Describe a quiet triumph no one else noticed.",
        "Write about a map with one unmarked place.",
        "Turn a routine into a short ritual scene.",
        "Describe the space between two people who almost speak.",
        "Write a caption for a photograph that doesn’t exist yet.",
        "End with an image that lingers after the words stop."
    ]

    static func prompt(for date: Date = Date()) -> String {
        let day = Calendar.current.ordinality(of: .day, in: .year, for: date) ?? 1
        return prompts[(day - 1) % prompts.count]
    }

    static func dayKey(for date: Date = Date()) -> String {
        let formatter = DateFormatter()
        formatter.calendar = Calendar.current
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }
}
