import SwiftUI

struct FocusTimerView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    @State private var selectedMinutes = 5
    @State private var remainingSeconds = 0
    @State private var isRunning = false
    @State private var hasStarted = false
    @State private var emoji = "⏱️"
    @State private var title = ""
    @State private var bodyText = ""
    @State private var mood: SnippetMood = .none
    @State private var tick = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private let minuteOptions = [5, 10]
    private let emojiChoices = ["⏱️", "📝", "🎬", "🌙", "🌅", "🎭", "💫", "📖"]

    private var canSave: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                if !hasStarted {
                    Section("Duration") {
                        Picker("Minutes", selection: $selectedMinutes) {
                            ForEach(minuteOptions, id: \.self) { minutes in
                                Text("\(minutes) min").tag(minutes)
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                } else {
                    Section("Timer") {
                        Text(timeLabel)
                            .font(.system(size: 36, weight: .bold, design: .rounded))
                            .foregroundColor(remainingSeconds == 0 ? Color("AppAccent") : Color("AppTextPrimary"))
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.vertical, 8)

                        if remainingSeconds > 0 {
                            Button(isRunning ? "Pause" : "Resume") {
                                isRunning.toggle()
                                HapticManager.selection()
                                SoundManager.tap()
                            }
                        } else {
                            Text("Time’s up — save what you wrote.")
                                .font(.system(size: 14, design: .rounded))
                                .foregroundColor(Color("AppTextSecondary"))
                        }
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

                Section("Write") {
                    TextField("Title", text: $title)
                    TextField("What are you writing?", text: $bodyText, axis: .vertical)
                        .lineLimit(6...14)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color("AppBackground"))
            .navigationTitle("Focus Write")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    if hasStarted {
                        Button("Save") { save() }
                            .disabled(!canSave)
                    } else {
                        Button("Start") { start() }
                    }
                }
            }
            .onReceive(tick) { _ in
                guard hasStarted, isRunning, remainingSeconds > 0 else { return }
                remainingSeconds -= 1
                if remainingSeconds == 0 {
                    isRunning = false
                    HapticManager.notification(.success)
                    SoundManager.success()
                }
            }
        }
    }

    private var timeLabel: String {
        let minutes = remainingSeconds / 60
        let seconds = remainingSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    private func start() {
        remainingSeconds = selectedMinutes * 60
        hasStarted = true
        isRunning = true
        HapticManager.impact(.medium)
        SoundManager.tap()
    }

    private func save() {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedBody = bodyText.trimmingCharacters(in: .whitespacesAndNewlines)
        store.addSnippet(
            StorySnippet(emoji: emoji, title: trimmedTitle, description: trimmedBody, mood: mood)
        )
        store.recordFocusSessionCompleted()
        dismiss()
    }
}
