import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject private var store: AppStore
    @State private var page = 0

    private let pages: [(title: String, subtitle: String, style: StoryIllustrationStyle)] = [
        ("Welcome to MediaStory", "Discover how to transform your media into engaging narratives.", .welcome),
        ("Create Narratives", "Select images and add text to build compelling storylines.", .create),
        ("Start Your Journey", "Begin by choosing your first images to narrate.", .journey)
    ]

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $page) {
                ForEach(0..<pages.count, id: \.self) { index in
                    VStack(spacing: 24) {
                        Spacer()
                        StoryIllustration(style: pages[index].style, size: 200)
                        Text(pages[index].title)
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundColor(Color("AppTextPrimary"))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 24)
                        Text(pages[index].subtitle)
                            .font(.system(size: 16, weight: .regular, design: .rounded))
                            .foregroundColor(Color("AppTextSecondary"))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                        Spacer()
                    }
                    .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))

            Button(action: advance) {
                Text(page == pages.count - 1 ? "Get Started" : "Continue")
                    .font(.system(size: 17, weight: .semibold, design: .rounded))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color("AppPrimary"))
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 36)
        }
        .safeBackground()
    }

    private func advance() {
        HapticManager.impact(.light)
        SoundManager.tap()
        if page < pages.count - 1 {
            withAnimation { page += 1 }
        } else {
            store.completeOnboarding()
        }
    }
}
