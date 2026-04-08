#[cfg(feature = "server")]
mod server_main {
    use axum::{routing::get, Json, Router};
    use tower_http::services::ServeDir;

    async fn health() -> Json<serde_json::Value> {
        Json(serde_json::json!({"status": "ok"}))
    }

    pub async fn run() {
        let app = Router::new()
            .route("/health", get(health))
            .fallback_service(ServeDir::new("./dist"));

        let listener = tokio::net::TcpListener::bind("0.0.0.0:8080")
            .await
            .expect("Failed to bind to 0.0.0.0:8080");

        println!("PhysProof Studio listening on 0.0.0.0:8080");

        axum::serve(listener, app)
            .await
            .expect("Server error");
    }
}

#[cfg(feature = "server")]
#[tokio::main]
async fn main() {
    server_main::run().await;
}

#[cfg(not(feature = "server"))]
fn main() {
    // Client entry point is in app.rs via wasm-bindgen
    // This main() exists only to satisfy cargo check without features
}
