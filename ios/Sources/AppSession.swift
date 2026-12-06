import AuthenticationServices
import CryptoKit
import Combine
import Foundation
import Security
import UIKit

@MainActor
final class AppSession: NSObject, ObservableObject, ASWebAuthenticationPresentationContextProviding {
    @Published var isSignedIn = false
    @Published var displayName = "Guest"
    @Published var statusMessage: String?

    private var webAuthSession: ASWebAuthenticationSession?
    private var pendingVerifier: String?
    private var pendingState: String?

    func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .first(where: \.isKeyWindow) ?? UIWindow()
    }

    func signIn() {
        guard AppConfig.discordClientID != "YOUR_DISCORD_CLIENT_ID" else {
            statusMessage = "Add your Discord OAuth client ID to the Xcode scheme first."
            return
        }

        do {
            let verifier = try Self.randomURLSafeString()
            let state = try Self.randomURLSafeString()
            pendingVerifier = verifier
            pendingState = state

            let challenge = Data(SHA256.hash(data: Data(verifier.utf8)))
                .base64URLEncodedString()
            var components = URLComponents(string: "https://discord.com/oauth2/authorize")!
            components.queryItems = [
                URLQueryItem(name: "client_id", value: AppConfig.discordClientID),
                URLQueryItem(name: "response_type", value: "code"),
                URLQueryItem(name: "redirect_uri", value: AppConfig.redirectURI.absoluteString),
                URLQueryItem(name: "scope", value: "identify guilds"),
                URLQueryItem(name: "state", value: state),
                URLQueryItem(name: "code_challenge", value: challenge),
                URLQueryItem(name: "code_challenge_method", value: "S256")
            ]
            guard let authURL = components.url else {
                statusMessage = "Could not create the Discord authorization URL."
                return
            }

            let auth = ASWebAuthenticationSession(url: authURL, callbackURLScheme: "ioscord") { [weak self] callback, error in
                guard let self else { return }
                Task { @MainActor in
                    if let error {
                        self.statusMessage = "Sign-in cancelled or failed: \(error.localizedDescription)"
                        return
                    }
                    guard let callback,
                          let query = URLComponents(url: callback, resolvingAgainstBaseURL: false)?.queryItems,
                          let code = query.first(where: { $0.name == "code" })?.value,
                          let returnedState = query.first(where: { $0.name == "state" })?.value,
                          returnedState == self.pendingState,
                          let verifier = self.pendingVerifier else {
                        self.statusMessage = "OAuth state validation failed. Please try again."
                        return
                    }
                    await self.exchange(code: code, verifier: verifier)
                }
            }
            auth.presentationContextProvider = self
            auth.prefersEphemeralWebBrowserSession = true
            webAuthSession = auth
            if !auth.start() {
                statusMessage = "Could not start the sign-in session."
            }
        } catch {
            statusMessage = error.localizedDescription
        }
    }

    private func exchange(code: String, verifier: String) async {
        defer {
            pendingVerifier = nil
            pendingState = nil
            webAuthSession = nil
        }

        do {
            var request = URLRequest(url: AppConfig.backendURL.appendingPathComponent("oauth/exchange"))
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = try JSONSerialization.data(withJSONObject: [
                "code": code,
                "code_verifier": verifier,
                "redirect_uri": AppConfig.redirectURI.absoluteString
            ])

            let (data, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
                statusMessage = "Backend OAuth exchange failed. Check the backend URL and server logs."
                return
            }
            let token = try JSONDecoder().decode(OAuthTokenResponse.self, from: data)
            try KeychainStore.save(token.accessToken, for: "discord.oauth.access-token")
            isSignedIn = true
            displayName = "Connected"
            statusMessage = "Discord authorization succeeded. Live message access still requires a bot installed in the server."
        } catch {
            statusMessage = "Could not complete sign-in: \(error.localizedDescription)"
        }
    }

    func signOut() {
        try? KeychainStore.delete("discord.oauth.access-token")
        isSignedIn = false
        displayName = "Guest"
        statusMessage = nil
    }

    private static func randomURLSafeString() throws -> String {
        var bytes = [UInt8](repeating: 0, count: 32)
        let status = SecRandomCopyBytes(kSecRandomDefault, bytes.count, &bytes)
        guard status == errSecSuccess else { throw NSError(domain: NSOSStatusErrorDomain, code: Int(status)) }
        return Data(bytes).base64URLEncodedString()
    }
}

private struct OAuthTokenResponse: Decodable {
    let accessToken: String
    enum CodingKeys: String, CodingKey { case accessToken = "access_token" }
}

private extension Data {
    func base64URLEncodedString() -> String {
        base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }
}
