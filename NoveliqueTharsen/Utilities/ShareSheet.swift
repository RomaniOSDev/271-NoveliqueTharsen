import SwiftUI
import UIKit

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

enum ShareText {
    static func snippet(_ item: StorySnippet) -> String {
        var lines = ["\(item.emoji) \(item.title)"]
        if item.mood != .none {
            lines.append("Mood: \(item.mood.label)")
        }
        if !item.description.isEmpty {
            lines.append(item.description)
        }
        return lines.joined(separator: "\n")
    }

    static func caption(_ entry: CaptionEntry) -> String {
        "\(entry.title)\n\n\(entry.caption)"
    }
}
