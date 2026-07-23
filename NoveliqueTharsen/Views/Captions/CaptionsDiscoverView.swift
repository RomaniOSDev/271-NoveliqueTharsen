import SwiftUI

struct CaptionsDiscoverView: View {
    @EnvironmentObject private var store: AppStore
    @State private var segment = 0
    @State private var showCaptionEditor = false
    @State private var editingCaption: CaptionEntry?
    @State private var fromDailyPrompt = false
    @State private var showCollectionEditor = false
    @State private var editingCollection: MediaCollection?

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("Section", selection: $segment) {
                    Text("Captions").tag(0)
                    Text("Discover").tag(1)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .onChange(of: segment) { _ in
                    HapticManager.selection()
                }

                if segment == 0 {
                    CaptionsListView(
                        showEditor: $showCaptionEditor,
                        editing: $editingCaption,
                        fromDailyPrompt: $fromDailyPrompt
                    )
                } else {
                    DiscoverGridView(
                        showEditor: $showCollectionEditor,
                        editing: $editingCollection
                    )
                }
            }
            .safeBackground()
            .navigationTitle(segment == 0 ? "Story Captions" : "Media Discoveries")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        if segment == 0 {
                            editingCaption = nil
                            fromDailyPrompt = false
                            showCaptionEditor = true
                        } else {
                            editingCollection = nil
                            showCollectionEditor = true
                        }
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(Color("AppPrimary"))
                    }
                }
            }
            .sheet(isPresented: $showCaptionEditor) {
                CaptionEditorView(
                    entry: editingCaption,
                    initialPrompt: fromDailyPrompt ? store.todaysPrompt : nil,
                    fromDailyPrompt: fromDailyPrompt
                )
            }
            .sheet(isPresented: $showCollectionEditor) {
                CollectionEditorView(collection: editingCollection)
            }
        }
    }
}

struct CaptionsListView: View {
    @EnvironmentObject private var store: AppStore
    @Binding var showEditor: Bool
    @Binding var editing: CaptionEntry?
    @Binding var fromDailyPrompt: Bool

    @State private var searchText = ""
    @State private var shareText: String?

    private var filtered: [CaptionEntry] {
        guard !searchText.isEmpty else { return store.captions }
        let query = searchText.lowercased()
        return store.captions.filter {
            $0.title.lowercased().contains(query) || $0.caption.lowercased().contains(query)
        }
    }

    var body: some View {
        Group {
            if store.captions.isEmpty && searchText.isEmpty {
                VStack(spacing: 16) {
                    dailyPromptCard
                    StoryIllustration(style: .emptyCaptions, size: 120)
                    Text("No captions yet")
                        .font(.system(size: 20, weight: .semibold, design: .rounded))
                        .foregroundColor(Color("AppTextPrimary"))
                    Text("Create captions to pair with your media stories.")
                        .font(.system(size: 14, design: .rounded))
                        .foregroundColor(Color("AppTextSecondary"))
                        .multilineTextAlignment(.center)
                }
                .padding()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if filtered.isEmpty {
                VStack(spacing: 12) {
                    Text("No matches")
                        .font(.system(size: 20, weight: .semibold, design: .rounded))
                        .foregroundColor(Color("AppTextPrimary"))
                    Text("Nothing matches “\(searchText)”.")
                        .font(.system(size: 14, design: .rounded))
                        .foregroundColor(Color("AppTextSecondary"))
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List {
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
                                Text(store.isTodaysPromptCompleted ? "Write Caption" : "Write from Prompt")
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

                    ForEach(filtered) { entry in
                        Button {
                            editing = entry
                            fromDailyPrompt = false
                            showEditor = true
                        } label: {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(entry.title)
                                    .font(.system(size: 17, weight: .semibold, design: .rounded))
                                    .foregroundColor(Color("AppTextPrimary"))
                                Text(entry.caption)
                                    .font(.system(size: 14, design: .rounded))
                                    .foregroundColor(Color("AppTextSecondary"))
                                    .lineLimit(4)
                            }
                            .padding(.vertical, 4)
                        }
                        .listRowBackground(Color("AppSurface").opacity(0.85))
                        .contextMenu {
                            Button {
                                shareText = ShareText.caption(entry)
                            } label: {
                                Label("Share", systemImage: "square.and.arrow.up")
                            }
                            Button(role: .destructive) {
                                store.deleteCaption(entry)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    }
                    .onDelete { offsets in
                        offsets.map { filtered[$0] }.forEach(store.deleteCaption)
                    }
                }
                .scrollContentBackground(.hidden)
                .listStyle(.insetGrouped)
            }
        }
        .searchable(text: $searchText, prompt: "Search captions")
        .sheet(isPresented: Binding(
            get: { shareText != nil },
            set: { if !$0 { shareText = nil } }
        )) {
            if let shareText {
                ShareSheet(items: [shareText])
            }
        }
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

struct CaptionEditorView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    let entry: CaptionEntry?
    var initialPrompt: String? = nil
    var fromDailyPrompt: Bool = false

    @State private var title = ""
    @State private var caption = ""
    @State private var shareText: String?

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

                Section("Tone Templates") {
                    ForEach(CaptionTone.allCases) { tone in
                        Button {
                            applyTone(tone)
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(tone.label)
                                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                                    .foregroundColor(Color("AppTextPrimary"))
                                Text(tone.starter)
                                    .font(.system(size: 13, design: .rounded))
                                    .foregroundColor(Color("AppTextSecondary"))
                                    .lineLimit(2)
                            }
                        }
                    }
                }

                Section("Caption") {
                    TextField("Title", text: $title)
                    TextField("Caption text", text: $caption, axis: .vertical)
                        .lineLimit(5...12)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color("AppBackground"))
            .navigationTitle(entry == nil ? "New Caption" : "Edit Caption")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItemGroup(placement: .confirmationAction) {
                    Button {
                        shareText = ShareText.caption(
                            CaptionEntry(
                                id: entry?.id ?? UUID(),
                                title: title,
                                caption: caption,
                                createdAt: entry?.createdAt ?? Date()
                            )
                        )
                    } label: {
                        Image(systemName: "square.and.arrow.up")
                    }
                    .disabled(
                        title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
                        caption.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                    )
                    Button("Save") { save() }
                        .disabled(
                            title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
                            caption.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                        )
                }
            }
            .onAppear {
                if let entry {
                    title = entry.title
                    caption = entry.caption
                } else if let initialPrompt, caption.isEmpty {
                    caption = initialPrompt
                    if title.isEmpty {
                        title = "Daily Prompt"
                    }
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

    private func applyTone(_ tone: CaptionTone) {
        caption = tone.starter
        if title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            title = tone.label
        }
        HapticManager.selection()
        SoundManager.tap()
    }

    private func save() {
        let t = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let c = caption.trimmingCharacters(in: .whitespacesAndNewlines)
        if var existing = entry {
            existing.title = t
            existing.caption = c
            store.updateCaption(existing)
        } else {
            store.addCaption(CaptionEntry(title: t, caption: c), fromDailyPrompt: fromDailyPrompt)
        }
        dismiss()
    }
}

struct DiscoverGridView: View {
    @EnvironmentObject private var store: AppStore
    @Binding var showEditor: Bool
    @Binding var editing: MediaCollection?

    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(store.collections) { item in
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text(item.emoji)
                                .font(.system(size: 28))
                            Spacer()
                            Button {
                                store.toggleCollectionFavorite(item)
                            } label: {
                                Image(systemName: item.isFavorite ? "star.fill" : "star")
                                    .foregroundColor(item.isFavorite ? Color("AppAccent") : Color("AppTextSecondary"))
                            }
                            .buttonStyle(.plain)
                        }
                        Text(item.title)
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                            .foregroundColor(Color("AppTextPrimary"))
                        Text(item.subtitle)
                            .font(.system(size: 12, design: .rounded))
                            .foregroundColor(Color("AppTextSecondary"))
                            .lineLimit(2)
                        if !item.isPredefined {
                            Text("Custom")
                                .font(.system(size: 11, weight: .medium, design: .rounded))
                                .foregroundColor(Color("AppPrimary"))
                        }
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, minHeight: 130, alignment: .topLeading)
                    .background(Color("AppSurface").opacity(0.9))
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .contentShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .onTapGesture {
                        guard !item.isPredefined else { return }
                        editing = item
                        showEditor = true
                    }
                    .contextMenu {
                        if !item.isPredefined {
                            Button {
                                editing = item
                                showEditor = true
                            } label: {
                                Label("Edit", systemImage: "pencil")
                            }
                            Button(role: .destructive) {
                                store.deleteCollection(item)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                        Button {
                            store.toggleCollectionFavorite(item)
                        } label: {
                            Label(
                                item.isFavorite ? "Unfavorite" : "Favorite",
                                systemImage: item.isFavorite ? "star.slash" : "star"
                            )
                        }
                    }
                }
            }
            .padding(16)
        }
    }
}

struct CollectionEditorView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    let collection: MediaCollection?

    @State private var emoji = "🗂️"
    @State private var title = ""
    @State private var subtitle = ""

    private let emojiChoices = ["🗂️", "🌅", "🏙️", "🌿", "🌙", "👤", "✈️", "🎬", "📸", "✨"]

    private var canSave: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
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
                Section("Details") {
                    TextField("Title", text: $title)
                    TextField("Subtitle", text: $subtitle, axis: .vertical)
                        .lineLimit(2...4)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color("AppBackground"))
            .navigationTitle(collection == nil ? "New Collection" : "Edit Collection")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(!canSave)
                }
            }
            .onAppear {
                if let collection {
                    emoji = collection.emoji
                    title = collection.title
                    subtitle = collection.subtitle
                }
            }
        }
    }

    private func save() {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedSubtitle = subtitle.trimmingCharacters(in: .whitespacesAndNewlines)
        if var existing = collection {
            guard !existing.isPredefined else { return }
            existing.emoji = emoji
            existing.title = trimmedTitle
            existing.subtitle = trimmedSubtitle
            store.updateCollection(existing)
        } else {
            store.addCollection(
                MediaCollection(
                    title: trimmedTitle,
                    subtitle: trimmedSubtitle,
                    emoji: emoji,
                    isPredefined: false
                )
            )
        }
        dismiss()
    }
}
