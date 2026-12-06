# iOS client

## Generate the Xcode project

Install XcodeGen and generate the project:

```sh
brew install xcodegen
cd ios
xcodegen generate
open IOSCord.xcodeproj
```

Select the IOSCord scheme and configure these launch environment variables:

- `DISCORD_CLIENT_ID`: OAuth2 application client ID from the Discord Developer Portal
- `IOSCORD_BACKEND_URL`: reachable backend base URL, for example `https://api.example.com`

Add this exact redirect URI to the Discord application's OAuth2 redirect list:

```
ioscord://oauth/callback
```

The app requests only `identify` and `guilds` OAuth scopes. It uses authorization code + PKCE, then sends the code and verifier to the Rust backend for exchange. The access token is stored in the iOS Keychain.

## Current limitations

The current UI uses preview guilds, channels and messages. OAuth sign-in does not grant message-reading permissions. Real message access and sending must be implemented through a bot installed in each server with the required permissions. Do not add a user-token login or self-bot behavior.
