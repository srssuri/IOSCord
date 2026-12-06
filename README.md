# IOSCord

IOSCord is an experimental native iOS Discord companion built with SwiftUI and a Rust service layer.

> **API boundary:** IOSCord uses documented Discord OAuth2 and bot APIs. It does not automate normal user accounts, use self-bots, scrape private endpoints, or ask users to paste account tokens. OAuth scopes `identify guilds` authorize identity and guild listing only. Reading and sending messages requires a bot installed in the relevant server with the necessary permissions.

## Repository layout

- `ios/` — SwiftUI iOS client
- `backend/` — Rust/Axum OAuth exchange service
- `docs/` — setup and API notes

## Current status

The initial scaffold includes a Discord-inspired SwiftUI navigation shell, preview guilds/channels/messages, OAuth2 authorization-code flow with PKCE, Keychain token storage, and a Rust backend exchange endpoint. This is an early development build, not a complete Discord client: live guild/channel/message synchronization is not implemented yet.

## Requirements

- Xcode 16 or newer
- iOS 17+
- Rust stable
- XcodeGen

## iOS project

```sh
brew install xcodegen
cd ios
xcodegen generate
open IOSCord.xcodeproj
```

Set `DISCORD_CLIENT_ID` and `IOSCORD_BACKEND_URL` in the Xcode scheme environment. Register `ioscord://oauth/callback` as the redirect URI in your Discord Developer Portal application.

For a physical iPhone, `IOSCORD_BACKEND_URL` must point to a reachable HTTPS backend. `localhost` only works when the backend is running on the same device (or with an appropriate simulator/network setup).

## Backend

```sh
cd backend
cp .env.example .env
# Set DISCORD_CLIENT_ID and DISCORD_CLIENT_SECRET in .env
cargo run
```

The service exposes `GET /health` and `POST /oauth/exchange`. Keep the client secret on the server. Use HTTPS in deployment and add authentication, request rate limiting, strict origin/network controls, monitoring, and secret management before exposing it publicly.

## Next milestone

Install the Discord application bot in a test server, then implement permission-checked bot-backed guild/channel/message endpoints and Gateway event handling. Do not use user tokens or automate a normal Discord user account.
