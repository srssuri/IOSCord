# IOSCord

IOSCord is an experimental native iOS Discord companion built with SwiftUI and a Rust service layer.

> **API boundary:** IOSCord is designed around Discord's documented OAuth2 and bot APIs. It does not automate normal user accounts, use self-bots, scrape private endpoints, or ask users to paste account tokens. Reading and sending messages requires a bot installed in the relevant server with the necessary permissions. The app UI can still be explored with preview data before a backend is configured.

## Repository layout

- `ios/` — SwiftUI iOS client
- `backend/` — Rust/Axum API gateway; secrets stay on the server
- `docs/` — setup and API notes

## Current status

The first scaffold provides a Discord-inspired three-column navigation model adapted for iPhone, an OAuth sign-in entry point, a channel/message view with preview data, and a Rust health endpoint. It is an early development scaffold, not yet a production-ready Discord client.

## Requirements

- Xcode 16 or newer
- iOS 17+
- Rust stable (1.80+ recommended)
- XcodeGen (optional, to generate the Xcode project)

## iOS project

Install XcodeGen, then run:

```sh
cd ios
xcodegen generate
open IOSCord.xcodeproj
```

Set `DISCORD_CLIENT_ID` in the Xcode scheme environment or replace the development placeholder in `Config.swift`. Register the redirect URI `ioscord://oauth/callback` in your Discord Developer Portal application.

## Backend

```sh
cd backend
cp .env.example .env
cargo run
```

Configure `DISCORD_CLIENT_ID`, `DISCORD_CLIENT_SECRET`, and `DISCORD_BOT_TOKEN` on the server. Never put the bot token or client secret in the iOS app. The backend currently exposes a health endpoint and a guarded configuration surface; Discord resource proxy endpoints are intentionally not enabled until the bot is installed and permissions are configured.

## Security

- OAuth authorization uses state and PKCE.
- Secrets belong in server environment variables or a secret manager.
- Do not use user tokens or automate a normal Discord user account.
- Request only the permissions and OAuth scopes actually needed.
