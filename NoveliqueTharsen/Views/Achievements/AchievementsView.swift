import SwiftUI

struct AchievementsView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    StoryIllustration(style: .achievements, size: 120)
                        .padding(.top, 8)

                    HStack(spacing: 12) {
                        StatChip(title: "Snippets", value: "\(store.stats.itemsAdded)")
                        StatChip(title: "Captions", value: "\(store.stats.entriesWritten)")
                        StatChip(title: "Favorites", value: "\(store.stats.favouritesCount)")
                        StatChip(title: "Streak", value: "\(store.stats.streakDays)d")
                    }
                    .padding(.horizontal, 16)

                    LazyVStack(spacing: 12) {
                        ForEach(store.achievements) { item in
                            HStack(spacing: 14) {
                                Text(item.emoji)
                                    .font(.system(size: 30))
                                    .frame(width: 52, height: 52)
                                    .background(Color("AppSurface"))
                                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                    .opacity(item.isUnlocked ? 1 : 0.45)
                                VStack(alignment: .leading, spacing: 6) {
                                    HStack {
                                        Text(item.title)
                                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                                            .foregroundColor(Color("AppTextPrimary"))
                                        Spacer()
                                        if item.isUnlocked {
                                            Image(systemName: "checkmark.seal.fill")
                                                .foregroundColor(Color("AppAccent"))
                                        }
                                    }
                                    Text(item.detail)
                                        .font(.system(size: 13, design: .rounded))
                                        .foregroundColor(Color("AppTextSecondary"))
                                    ProgressView(value: item.progress)
                                        .tint(Color("AppPrimary"))
                                }
                            }
                            .padding(14)
                            .background(Color("AppSurface").opacity(0.9))
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 24)
                }
            }
            .safeBackground()
            .navigationTitle("Achievements")
        }
    }
}

private struct StatChip: View {
    let title: String
    let value: String

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundColor(Color("AppTextPrimary"))
            Text(title)
                .font(.system(size: 10, weight: .medium, design: .rounded))
                .foregroundColor(Color("AppTextSecondary"))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(Color("AppSurface").opacity(0.9))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}
