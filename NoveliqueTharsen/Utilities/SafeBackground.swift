import SwiftUI

struct SafeBackground: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background {
                ZStack {
                    Color("AppBackground")
                    GeometryReader { geo in
                        Image("bg_main")
                            .resizable()
                            .scaledToFill()
                            .frame(width: geo.size.width, height: geo.size.height)
                            .clipped()
                    }
                }
                .ignoresSafeArea()
            }
    }
}

extension View {
    func safeBackground() -> some View {
        modifier(SafeBackground())
    }
}
