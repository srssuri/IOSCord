use axum::{routing::get, Json, Router};
use serde::Serialize;
use std::{env, net::SocketAddr};
use tower_http::{cors::CorsLayer, trace::TraceLayer};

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

#[tokio::main]
async fn main() {
    dotenvy::dotenv().ok();
    tracing_subscriber::fmt()
        .with_env_filter("ioscord_backend=info,tower_http=info")
        .init();

    let app = Router::new()
        .route("/health", get(health))
        .layer(CorsLayer::permissive())
        .layer(TraceLayer::new_for_http());

    let host = env::var("HOST").unwrap_or_else(|_| "127.0.0.1".into());
    let port = env::var("PORT").ok().and_then(|v| v.parse().ok()).unwrap_or(8080);
    let address: SocketAddr = format!("{host}:{port}").parse().expect("valid HOST and PORT");

    let listener = tokio::net::TcpListener::bind(address).await.expect("bind backend");
    tracing::info!("IOSCord backend listening on {}", address);
    axum::serve(listener, app).await.expect("serve backend");
}
