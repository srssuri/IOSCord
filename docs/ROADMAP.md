# Roadmap

## Phase 1 — foundation
- [x] SwiftUI app shell and Discord-inspired navigation
- [x] Preview guilds, channels and messages
- [x] Rust/Axum health endpoint
- [x] Document safe API boundaries
- [ ] Generate and build the Xcode project on macOS

## Phase 2 — authorized connectivity
- [ ] Register Discord application and OAuth redirect URI
- [ ] Implement state + PKCE authorization flow
- [ ] Exchange authorization code on the Rust backend
- [ ] Install the application bot in a test server
- [ ] Add permission-checked guild/channel endpoints
- [ ] Load real bot-visible channel data in SwiftUI

## Phase 3 — messaging
- [ ] Send messages through the bot API
- [ ] Receive events through the documented Gateway
- [ ] Add pagination, rate-limit handling and reconnect logic
- [ ] Add attachments and embeds

## Phase 4 — polish
- [ ] Accessibility and Dynamic Type
- [ ] Offline/error states
- [ ] Unit and integration tests
- [ ] Voice support research (only if supported by documented APIs and permissions)
