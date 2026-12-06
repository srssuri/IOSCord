import Foundation

struct Guild: Identifiable, Hashable {
    let id: String
    let name: String
    let shortName: String
    let tintHex: String
}

struct ChatChannel: Identifiable, Hashable {
    let id: String
    let name: String
    let topic: String
}

struct ChatMessage: Identifiable, Hashable {
    let id: String
    let author: String
    let initials: String
    let content: String
    let timestamp: String
    let isBot: Bool
}

enum PreviewData {
    static let guilds = [
        Guild(id: "g1", name: "IOSCord Lab", shortName: "IL", tintHex: "5865F2"),
        Guild(id: "g2", name: "Rust Community", shortName: "RC", tintHex: "D97757"),
        Guild(id: "g3", name: "Design Space", shortName: "DS", tintHex: "8B5CF6")
    ]

    static let channels = [
        ChatChannel(id: "c1", name: "general", topic: "The place for everything"),
        ChatChannel(id: "c2", name: "ios-development", topic: "SwiftUI, UIKit and Apple platforms"),
        ChatChannel(id: "c3", name: "rust", topic: "Fearless concurrency")
    ]

    static let messages = [
        ChatMessage(id: "m1", author: "Mira", initials: "M", content: "Welcome to the IOSCord preview. This is sample content, not live Discord data.", timestamp: "10:42", isBot: false),
        ChatMessage(id: "m2", author: "BuildBot", initials: "B", content: "The SwiftUI shell is online. Connect an authorized backend to load real channels.", timestamp: "10:43", isBot: true),
        ChatMessage(id: "m3", author: "Alex", initials: "A", content: "Keeping the interface native and fast on iPhone.", timestamp: "10:45", isBot: false)
    ]
}
