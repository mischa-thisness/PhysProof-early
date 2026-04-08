//! Leptos CSR application entry point.
//!
//! Provides the reactive store and mounts the IDE-style Layout as root.

#[cfg(feature = "client")]
pub mod client_app {
    use leptos::prelude::*;
    use crate::client::store::provide_app_store;
    use crate::client::components::layout::Layout;

    /// Root application component.
    ///
    /// Initializes reactive store signals via `provide_app_store()`,
    /// then renders the full IDE-style panel layout.
    #[component]
    pub fn App() -> impl IntoView {
        provide_app_store();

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
