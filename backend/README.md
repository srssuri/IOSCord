# IOSCord backend

Minimal Axum service scaffold. It currently exposes `GET /health`.

Run locally:

```sh
cp .env.example .env
cargo run
curl http://127.0.0.1:8080/health
```

Do not expose permissive CORS or this development server publicly. Before deployment, configure an explicit allowed-origin list, TLS, authentication, rate limiting, structured secret storage, and request validation. No Discord token is needed for the health endpoint.
