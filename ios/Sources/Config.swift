import Foundation

enum AppConfig {
    // Replace with the public OAuth2 client ID from your Discord Developer Portal app.
    static let discordClientID = ProcessInfo.processInfo.environment["DISCORD_CLIENT_ID"] ?? "YOUR_DISCORD_CLIENT_ID"
    static let redirectURI = URL(string: "ioscord://oauth/callback")!
    static let backendURL = URL(string: ProcessInfo.processInfo.environment["IOSCORD_BACKEND_URL"] ?? "http://localhost:8080")!
}
