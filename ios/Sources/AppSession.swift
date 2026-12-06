import AuthenticationServices
import Foundation

@MainActor
final class AppSession: ObservableObject {
    @Published var isSignedIn = false
    @Published var displayName = "Guest"
    @Published var statusMessage: String?

    func handleCallback(_ url: URL) {
        guard url.scheme == "ioscord", url.host == "oauth" else { return }
        // The authorization-code exchange is deliberately handled by the Rust backend.
        // Never persist or embed a Discord client secret in this app.
        statusMessage = "OAuth callback received. Backend code exchange is not configured yet."
    }

    func signIn() {
        statusMessage = "OAuth sign-in setup required. Configure the Discord client ID and backend first."
    }

    func signOut() {
        isSignedIn = false
        displayName = "Guest"
        statusMessage = nil
    }
}
