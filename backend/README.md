# IOSCord backend

Rust/Axum service for the OAuth2 authorization-code exchange. It currently exposes:

- `GET /health`
- `POST /oauth/exchange`

Run locally:

```sh
cp .env.example .env
# Set DISCORD_CLIENT_ID and DISCORD_CLIENT_SECRET
cargo run
curl http://127.0.0.1:8080/health
```

The exchange route accepts an authorization code, PKCE verifier and the exact registered redirect URI, then exchanges the code with Discord. The Discord client secret remains server-side.

Before public deployment, use HTTPS, add abuse/rate limiting and operational monitoring, validate deployment configuration, and use a managed secret store. Never commit a real `.env` file.
