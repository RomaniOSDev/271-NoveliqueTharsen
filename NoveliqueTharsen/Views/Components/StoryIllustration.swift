import SwiftUI

enum StoryIllustrationStyle {
    case welcome
    case create
    case journey
    case emptySnippets
    case emptyCaptions
    case achievements
}

struct StoryIllustration: View {
    let style: StoryIllustrationStyle
    var size: CGFloat = 180

    var body: some View {
        ZStack {
            Circle()
                .fill(Color("AppSurface").opacity(0.95))
                .frame(width: size, height: size)

            Circle()
                .stroke(Color("AppPrimary").opacity(0.35), lineWidth: 2)
                .frame(width: size * 0.82, height: size * 0.82)

            content
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private var content: some View {
        switch style {
        case .welcome:
            Image(systemName: "book.fill")
                .font(.system(size: size * 0.32, weight: .semibold))
                .foregroundStyle(Color("AppPrimary"))
                .symbolRenderingMode(.hierarchical)
        case .create:
            Image(systemName: "photo.on.rectangle.angled")
                .font(.system(size: size * 0.3, weight: .semibold))
                .foregroundStyle(Color("AppAccent"))
                .symbolRenderingMode(.hierarchical)
        case .journey:
            Image(systemName: "sparkles")
                .font(.system(size: size * 0.34, weight: .semibold))
                .foregroundStyle(Color("AppPrimary"))
                .symbolRenderingMode(.hierarchical)
        case .emptySnippets:
            Image(systemName: "text.bubble.fill")
                .font(.system(size: size * 0.3, weight: .semibold))
                .foregroundStyle(Color("AppPrimary"))
                .symbolRenderingMode(.hierarchical)
        case .emptyCaptions:
            Image(systemName: "quote.bubble.fill")
                .font(.system(size: size * 0.3, weight: .semibold))
                .foregroundStyle(Color("AppAccent"))
                .symbolRenderingMode(.hierarchical)
        case .achievements:
            Image(systemName: "trophy.fill")
                .font(.system(size: size * 0.3, weight: .semibold))
                .foregroundStyle(Color("AppPrimary"))
                .symbolRenderingMode(.hierarchical)
        }
    }
}
