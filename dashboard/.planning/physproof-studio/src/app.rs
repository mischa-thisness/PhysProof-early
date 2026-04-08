//! Leptos CSR application entry point.
//!
//! Provides the reactive store, connects WebSocket for live data updates,
//! fetches initial data via REST, and mounts the IDE-style Layout as root.

#[cfg(feature = "client")]
pub mod client_app {
    use leptos::prelude::*;
    use crate::client::store::provide_app_store;
    use crate::client::components::layout::Layout;
    use crate::client::ws_client;

    /// Root application component.
    ///
    /// Initializes reactive store signals via `provide_app_store()`,
    /// connects the WebSocket client for live data updates,
    /// fetches initial data from the REST API,
    /// then renders the full IDE-style panel layout.
    #[component]
    pub fn App() -> impl IntoView {
        provide_app_store();

        // Connect WebSocket for live data updates from file watcher
        ws_client::connect_websocket();

        // Fetch initial data from REST API (populates signals before WS delivers)
        ws_client::fetch_initial_data();

        view! {
            <Layout />
        }
    }

    /// WASM entry point. Called by Trunk after loading the WASM module.
    pub fn main() {
        console_error_panic_hook::set_once();
        _ = console_log::init_with_level(log::Level::Debug);
        leptos::mount::mount_to_body(App);
    }
}
