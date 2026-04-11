//! Leptos CSR application entry point.
//!
//! Provides the reactive store, connects WebSocket for live data updates,
//! fetches initial data via REST, and mounts the IDE-style Layout as root.

#[cfg(feature = "client")]
pub mod client_app {
    use leptos::prelude::*;
    use crate::client::store::{provide_app_store, ProjectState, ProjectStateSignal};
    use crate::client::components::layout::Layout;
    use crate::client::components::welcome::WelcomeScreen;
    use crate::client::ws_client;

    /// Root application component.
    ///
    /// Initializes reactive store signals via `provide_app_store()`,
    /// connects the WebSocket client for live data updates,
    /// fetches initial data from the REST API,
    /// then renders conditionally based on ProjectState:
    /// - NoProject: WelcomeScreen (per D-02)
    /// - Loading: loading overlay with progress text (per Pitfall 7)
    /// - Loaded: full IDE-style panel layout
    #[component]
    pub fn App() -> impl IntoView {
        provide_app_store();

        // Connect WebSocket for live data updates from file watcher
        ws_client::connect_websocket();

        // Fetch initial data from REST API (populates signals before WS delivers)
        ws_client::fetch_initial_data();

        // Check server for current project state on startup
        ws_client::check_project_state();

        let project_state = expect_context::<ProjectStateSignal>().0;

        view! {
            {move || match project_state.get() {
                ProjectState::NoProject => view! { <WelcomeScreen /> }.into_any(),
                ProjectState::Loading { path, progress } => view! {
                    <div style="display: flex; flex-direction: column; align-items: center; \
                                justify-content: center; min-height: 100vh; \
                                background: #11111b; color: #cdd6f4; \
                                font-family: 'Inter', 'SF Pro', -apple-system, sans-serif;">
                        <div style="text-align: center;">
                            <h2 style="font-size: 24px; font-weight: 600; margin: 0 0 16px 0;">
                                "Loading Project"
                            </h2>
                            <p style="font-size: 14px; color: #a6adc8; margin: 0 0 8px 0;">
                                {path}
                            </p>
                            <p style="font-size: 13px; color: #6c7086; margin: 0;">
                                {progress}
                            </p>
                        </div>
                    </div>
                }.into_any(),
                ProjectState::Loaded { .. } => view! { <Layout /> }.into_any(),
            }}
        }
    }

    /// WASM entry point. Called by Trunk after loading the WASM module.
    pub fn main() {
        console_error_panic_hook::set_once();
        _ = console_log::init_with_level(log::Level::Debug);
        leptos::mount::mount_to_body(App);
    }
}
