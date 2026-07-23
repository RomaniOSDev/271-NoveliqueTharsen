import AudioToolbox
import Foundation

enum SoundManager {
    static func tap() {
        guard AppStore.shared.soundEnabled else { return }
        AudioServicesPlaySystemSound(1104)
    }

    static func success() {
        guard AppStore.shared.soundEnabled else { return }
        AudioServicesPlaySystemSound(1025)
    }

    static func warning() {
        guard AppStore.shared.soundEnabled else { return }
        AudioServicesPlaySystemSound(1053)
    }
}
