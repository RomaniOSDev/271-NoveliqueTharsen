import SwiftUI

struct SnippetsView: View {
    @EnvironmentObject private var store: AppStore
    @State private var showEditor = false
    @State private var editing: StorySnippet?
    @State private var fromDailyPrompt = false
    @State private var showFavoritesOnly = false
    @State private var moodFilter: SnippetMood? = nil
    @State private var searchText = ""
    @State private var showFocus = false
    @State private var shareText: String?

    private var filtered: [StorySnippet] {
        store.snippets.filter { item in
            if showFavoritesOnly && !item.isFavorite { return false }
            if let moodFilter, item.mood != moodFilter { return false }
            if searchText.isEmpty { return true }
            let query = searchText.lowercased()
            return item.title.lowercased().contains(query)
                || item.description.lowercased().contains(query)
                || item.mood.label.lowercased().contains(query)
                || item.emoji.contains(query)
        }
    }

    private var groupedByMood: [(mood: SnippetMood, items: [StorySnippet])] {
        let moods = SnippetMood.allCases.filter { mood in
            filtered.contains { $0.mood == mood }
        }
        return moods.map { mood in
            (mood, filtered.filter { $0.mood == mood })
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if store.snippets.isEmpty && searchText.isEmpty && !showFavoritesOnly && moodFilter == nil {
                    emptyState(title: "No snippets yet", detail: "Tap + to craft your first story snippet.")
                } else if filtered.isEmpty {
                    emptyState(
                        title: "No matches",
                        detail: searchText.isEmpty
                            ? "Try another filter."
                            : "Nothing matches “\(searchText)”."
                    )
                } else {
                    List {
                        dailyPromptSection

                        ForEach(groupedByMood, id: \.mood) { group in
                            Section {
                                ForEach(group.items) { item in
                                    snippetRow(item)
                                }
                                .onDelete { offsets in
                                    offsets.map { group.items[$0] }.forEach(store.deleteSnippet)
                                }
                            } header: {
                                Text("\(group.mood.emoji) \(group.mood.label)")
                            }
                        }
                    }
                    .scrollContentBackground(.hidden)
                    .listStyle(.insetGrouped)
                }
            }
            .safeBackground()
            .navigationTitle("Story Snippets")
            .searchable(text: $searchText, prompt: "Search snippets")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Menu {
                        Button {
                            showFavoritesOnly.toggle()
                            HapticManager.selection()
                        } label: {
                            Label(
                                showFavoritesOnly ? "Show All" : "Favorites Only",
                                systemImage: showFavoritesOnly ? "heart.slash" : "heart"
                            )
                        }
                        Divider()
                        Button {
                            moodFilter = nil
                            HapticManager.selection()
                        } label: {
                            Label("All Moods", systemImage: moodFilter == nil ? "checkmark" : "circle")
                        }
                        ForEach(SnippetMood.allCases.filter { $0 != .none }) { mood in
                            Button {
                                moodFilter = mood
                                HapticManager.selection()
                            } label: {
                                Label(
                                    "\(mood.emoji) \(mood.label)",
                                    systemImage: moodFilter == mood ? "checkmark" : "circle"
                                )
                            }
                        }
                    } label: {
                        Image(systemName: showFavoritesOnly || moodFilter != nil ? "line.3.horizontal.decrease.circle.fill" : "line.3.horizontal.decrease.circle")
                            .foregroundColor(Color("AppPrimary"))
                    }
                }
                ToolbarItemGroup(placement: .navigationBarTrailing) {
                    Button {
                        showFocus = true
                    } label: {
                        Image(systemName: "timer")
                            .foregroundColor(Color("AppPrimary"))
                    }
                    Button {
                        editing = nil
                        fromDailyPrompt = false
                        showEditor = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(Color("AppPrimary"))
                    }
                }
            }
            .sheet(isPresented: $showEditor) {
                SnippetEditorView(
                    snippet: editing,
                    initialPrompt: fromDailyPrompt ? store.todaysPrompt : nil,
                    fromDailyPrompt: fromDailyPrompt
                )
            }
            .sheet(isPresented: $showFocus) {
                FocusTimerView()
            }
            .sheet(isPresented: Binding(
                get: { shareText != nil },
                set: { if !$0 { shareText = nil } }
            )) {
                if let shareText {
                    ShareSheet(items: [shareText])
                }
            }
        }
    }

    @ViewBuilder
    private var dailyPromptSection: some View {
        Section {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("Daily Prompt")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundColor(Color("AppTextSecondary"))
                    Spacer()
                    if store.isTodaysPromptCompleted {
                        Label("Done", systemImage: "checkmark.circle.fill")
                            .font(.system(size: 12, weight: .semibold, design: .rounded))
                            .foregroundColor(Color("AppAccent"))
                    }
                }
                Text(store.todaysPrompt)
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundColor(Color("AppTextPrimary"))
                Button {
                    editing = nil
                    fromDailyPrompt = true
                    showEditor = true
                    HapticManager.selection()
                    SoundManager.tap()
                } label: {
                    Text(store.isTodaysPromptCompleted ? "Write Another" : "Write from Prompt")
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(Color("AppPrimary"))
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .buttonStyle(.plain)
            }
            .padding(.vertical, 4)
        }
        .listRowBackground(Color("AppSurface").opacity(0.85))
    }

    private func snippetRow(_ item: StorySnippet) -> some View {
        Button {
            editing = item
            fromDailyPrompt = false
            showEditor = true
        } label: {
            HStack(alignment: .top, spacing: 14) {
                Text(item.emoji)
                    .font(.system(size: 32))
                    .frame(width: 48, height: 48)
                    .background(Color("AppSurface"))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.title)
                        .font(.system(size: 17, weight: .semibold, design: .rounded))
                        .foregroundColor(Color("AppTextPrimary"))
                    Text(item.description)
                        .font(.system(size: 14, design: .rounded))
                        .foregroundColor(Color("AppTextSecondary"))
                        .lineLimit(3)
                    if item.mood != .none {
                        Text("\(item.mood.emoji) \(item.mood.label)")
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                            .foregroundColor(Color("AppAccent"))
                    }
                }
                Spacer(minLength: 8)
                Button {
                    store.toggleSnippetFavorite(item)
                } label: {
                    Image(systemName: item.isFavorite ? "heart.fill" : "heart")
                        .foregroundColor(item.isFavorite ? Color("AppAccent") : Color("AppTextSecondary"))
                }
                .buttonStyle(.plain)
            }
            .padding(.vertical, 4)
        }
        .listRowBackground(Color("AppSurface").opacity(0.85))
        .contextMenu {
            Button {
                shareText = ShareText.snippet(item)
            } label: {
                Label("Share", systemImage: "square.and.arrow.up")
            }
            Button {
                store.toggleSnippetFavorite(item)
            } label: {
                Label(item.isFavorite ? "Unfavorite" : "Favorite", systemImage: item.isFavorite ? "heart.slash" : "heart")
            }
            Button(role: .destructive) {
                store.deleteSnippet(item)
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
    }

    private func emptyState(title: String, detail: String) -> some View {
        VStack(spacing: 16) {
            dailyPromptCard
            StoryIllustration(style: .emptySnippets, size: 120)
            Text(title)
                .font(.system(size: 20, weight: .semibold, design: .rounded))
                .foregroundColor(Color("AppTextPrimary"))
            Text(detail)
                .font(.system(size: 14, design: .rounded))
                .foregroundColor(Color("AppTextSecondary"))
                .multilineTextAlignment(.center)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var dailyPromptCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Daily Prompt")
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundColor(Color("AppTextSecondary"))
            Text(store.todaysPrompt)
                .font(.system(size: 16, weight: .medium, design: .rounded))
                .foregroundColor(Color("AppTextPrimary"))
            Button {
                editing = nil
                fromDailyPrompt = true
                showEditor = true
            } label: {
                Text("Write from Prompt")
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(Color("AppPrimary"))
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
        }
        .padding(16)
        .background(Color("AppSurface").opacity(0.9))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

struct SnippetEditorView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    let snippet: StorySnippet?
    var initialPrompt: String? = nil
    var fromDailyPrompt: Bool = false

    @State private var emoji: String = "📝"
    @State private var title: String = ""
    @State private var description: String = ""
    @State private var mood: SnippetMood = .none
    @State private var shareText: String?

    private let emojiChoices = ["📝", "🎬", "📸", "🌙", "🌅", "🎭", "💫", "📖", "🎨", "🔮"]

    var body: some View {
        NavigationStack {
            Form {
                if let initialPrompt {
                    Section("Prompt") {
                        Text(initialPrompt)
                            .font(.system(size: 14, design: .rounded))
                            .foregroundColor(Color("AppTextSecondary"))
                    }
                }
                Section("Emoji") {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(emojiChoices, id: \.self) { choice in
                                Button {
                                    emoji = choice
                                    HapticManager.selection()
                                } label: {
                                    Text(choice)
                                        .font(.system(size: 28))
                                        .padding(8)
                                        .background(emoji == choice ? Color("AppPrimary").opacity(0.3) : Color.clear)
                                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                Section("Mood") {
                    Picker("Mood", selection: $mood) {
                        ForEach(SnippetMood.allCases) { item in
                            Text("\(item.emoji) \(item.label)").tag(item)
                        }
                    }
                }
                Section("Details") {
                    TextField("Title", text: $title)
                    TextField("Description", text: $description, axis: .vertical)
                        .lineLimit(4...8)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color("AppBackground"))
            .navigationTitle(snippet == nil ? "New Snippet" : "Edit Snippet")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItemGroup(placement: .confirmationAction) {
                    if snippet != nil || !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        Button {
                            shareText = ShareText.snippet(
                                StorySnippet(
                                    id: snippet?.id ?? UUID(),
                                    emoji: emoji,
                                    title: title,
                                    description: description,
                                    mood: mood,
                                    isFavorite: snippet?.isFavorite ?? false,
                                    createdAt: snippet?.createdAt ?? Date()
                                )
                            )
                        } label: {
                            Image(systemName: "square.and.arrow.up")
                        }
                        .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                    Button("Save") { save() }
                        .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .onAppear {
                if let snippet {
                    emoji = snippet.emoji
                    title = snippet.title
                    description = snippet.description
                    mood = snippet.mood
                } else if let initialPrompt, description.isEmpty {
                    description = initialPrompt
                }
            }
            .sheet(isPresented: Binding(
                get: { shareText != nil },
                set: { if !$0 { shareText = nil } }
            )) {
                if let shareText {
                    ShareSheet(items: [shareText])
                }
            }
        }
    }

    private func save() {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedDesc = description.trimmingCharacters(in: .whitespacesAndNewlines)
        if var existing = snippet {
            existing.emoji = emoji
            existing.title = trimmedTitle
            existing.description = trimmedDesc
            existing.mood = mood
            store.updateSnippet(existing)
        } else {
            store.addSnippet(
                StorySnippet(emoji: emoji, title: trimmedTitle, description: trimmedDesc, mood: mood),
                fromDailyPrompt: fromDailyPrompt
            )
        }
        dismiss()
    }
}
