#[cfg(feature = "client")]
pub mod client_app {
    use leptos::prelude::*;

    #[component]
    pub fn App() -> impl IntoView {
        view! {
            <div class="flex items-center justify-center min-h-screen bg-space-void">
                <h1 class="text-[28px] font-semibold text-text-bright">
                    "PhysProof Studio"
                </h1>
            </div>
        }
    }

    pub fn main() {
        console_error_panic_hook::set_once();
        _ = console_log::init_with_level(log::Level::Debug);
        leptos::mount::mount_to_body(App);
    }
}
