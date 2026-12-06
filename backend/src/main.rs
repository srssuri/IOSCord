use axum::{
    extract::State,
    http::StatusCode,
    response::IntoResponse,
    routing::{get, post},
    Json, Router,
};
use serde::{Deserialize, Serialize};
use std::{env, net::SocketAddr, sync::Arc};
use tower_http::trace::TraceLayer;

#[derive(Clone)]
struct AppState {
    http: reqwest::Client,
}

#[derive(Serialize)]
struct Health {
    status: &'static str,
    service: &'static str,
    discord_configured: bool,
}

async fn health() -> Json<Health> {
    let configured = env::var("DISCORD_BOT_TOKEN")
        .map(|value| !value.trim().is_empty() && value != "replace-me")
        .unwrap_or(false);

    Json(Health {
        status: "ok",
        service: "ioscord-backend",
        discord_configured: configured,
    })
}

#[derive(Deserialize)]
struct OAuthExchangeRequest {
    code: String,
    code_verifier: String,
    redirect_uri: String,
}

#[derive(Deserialize)]
struct DiscordToken {
    access_token: String,
    token_type: String,
    expires_in: u64,
    scope: String,
}

#[derive(Serialize)]
struct OAuthExchangeResponse {
    access_token: String,
    token_type: String,
    expires_in: u64,
    scope: String,
}

async fn oauth_exchange(
    State(state): State<Arc<AppState>>,
    Json(payload): Json<OAuthExchangeRequest>,
) -> Result<Json<OAuthExchangeResponse>, (StatusCode, String)> {
    let client_id = env::var("DISCORD_CLIENT_ID")
        .map_err(|_| (StatusCode::SERVICE_UNAVAILABLE, "Discord OAuth is not configured".into()))?;
    let client_secret = env::var("DISCORD_CLIENT_SECRET")
        .map_err(|_| (StatusCode::SERVICE_UNAVAILABLE, "Discord OAuth is not configured".into()))?;

    if payload.code.is_empty() || payload.code_verifier.len() < 43 || payload.code_verifier.len() > 128 {
        return Err((StatusCode::BAD_REQUEST, "Invalid authorization code or PKCE verifier".into()));
    }
    if !payload.redirect_uri.starts_with("ioscord://oauth/callback") {
        return Err((StatusCode::BAD_REQUEST, "Redirect URI is not allowed".into()));
    }

    let response = state.http
        .post("https://discord.com/api/v10/oauth2/token")
        .form(&[
            ("client_id", client_id.as_str()),
            ("client_secret", client_secret.as_str()),
            ("grant_type", "authorization_code"),
            ("code", payload.code.as_str()),
            ("redirect_uri", payload.redirect_uri.as_str()),
            ("code_verifier", payload.code_verifier.as_str()),
        ])
        .send()
        .await
        .map_err(|_| (StatusCode::BAD_GATEWAY, "Could not reach Discord OAuth".into()))?;

    if !response.status().is_success() {
        tracing::warn!("Discord OAuth token exchange rejected the request");
        return Err((StatusCode::UNAUTHORIZED, "Discord rejected the OAuth exchange".into()));
    }

    let token: DiscordToken = response.json().await
        .map_err(|_| (StatusCode::BAD_GATEWAY, "Invalid response from Discord OAuth".into()))?;

    Ok(Json(OAuthExchangeResponse {
        access_token: token.access_token,
        token_type: token.token_type,
        expires_in: token.expires_in,
        scope: token.scope,
    }))
}

#[tokio::main]
async fn main() {
    dotenvy::dotenv().ok();
    tracing_subscriber::fmt()
        .with_env_filter("ioscord_backend=info,tower_http=info")
        .init();

    let state = Arc::new(AppState { http: reqwest::Client::new() });
    let app = Router::new()
        .route("/health", get(health))
        .route("/oauth/exchange", post(oauth_exchange))
        .with_state(state)
        .layer(TraceLayer::new_for_http());

    let host = env::var("HOST").unwrap_or_else(|_| "127.0.0.1".into());
    let port = env::var("PORT").ok().and_then(|v| v.parse().ok()).unwrap_or(8080);
    let address: SocketAddr = format!("{host}:{port}").parse().expect("valid HOST and PORT");

    let listener = tokio::net::TcpListener::bind(address).await.expect("bind backend");
    tracing::info!("IOSCord backend listening on {}", address);
    axum::serve(listener, app).await.expect("serve backend");
}
