import SwiftUI
import StoreKit

struct SettingsView: View {
    @EnvironmentObject private var store: AppStore
    @State private var showResetConfirm = false

    var body: some View {
        NavigationStack {
            List {
                Section("Preferences") {
                    Toggle(isOn: $store.soundEnabled) {
                        Label("Sound", systemImage: "speaker.wave.2.fill")
                    }
                    .tint(Color("AppPrimary"))
                    .foregroundColor(Color("AppTextPrimary"))
                    .listRowBackground(Color("AppSurface").opacity(0.85))
                    .onChange(of: store.soundEnabled) { _ in
                        HapticManager.selection()
                        if store.soundEnabled { SoundManager.tap() }
                    }

                    Toggle(isOn: $store.hapticsEnabled) {
                        Label("Haptic Feedback", systemImage: "hand.tap.fill")
                    }
                    .tint(Color("AppPrimary"))
                    .foregroundColor(Color("AppTextPrimary"))
                    .listRowBackground(Color("AppSurface").opacity(0.85))
                    .onChange(of: store.hapticsEnabled) { enabled in
                        if enabled { HapticManager.selection() }
                    }
                }

                Section("Actions") {
                    Button {
                        requestReview()
                    } label: {
                        Label("Rate Us", systemImage: "star.fill")
                            .foregroundColor(Color("AppTextPrimary"))
                    }
                    .listRowBackground(Color("AppSurface").opacity(0.85))

                    Link(destination: AppLinks.privacy) {
                        Label("Privacy", systemImage: "hand.raised.fill")
                            .foregroundColor(Color("AppTextPrimary"))
                    }
                    .listRowBackground(Color("AppSurface").opacity(0.85))

                    Link(destination: AppLinks.terms) {
                        Label("Terms", systemImage: "doc.text.fill")
                            .foregroundColor(Color("AppTextPrimary"))
                    }
                    .listRowBackground(Color("AppSurface").opacity(0.85))

                    Button(role: .destructive) {
                        showResetConfirm = true
                    } label: {
                        Label("Reset", systemImage: "arrow.counterclockwise")
                    }
                    .listRowBackground(Color("AppSurface").opacity(0.85))
                }
            }
            .scrollContentBackground(.hidden)
            .listStyle(.insetGrouped)
            .safeBackground()
            .navigationTitle("Settings")
            .confirmationDialog("Reset all data and return to onboarding?", isPresented: $showResetConfirm, titleVisibility: .visible) {
                Button("Reset", role: .destructive) {
                    store.resetAll()
                }
                Button("Cancel", role: .cancel) {}
            }
        }
    }

    private func requestReview() {
        HapticManager.impact(.light)
        SoundManager.tap()
        if let scene = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first(where: { $0.activationState == .foregroundActive }) {
            SKStoreReviewController.requestReview(in: scene)
        }
    }
}
