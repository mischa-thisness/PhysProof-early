//! Placeholder page components (stub for Task 1 compilation -- populated in Task 2).

use leptos::prelude::*;

#[component]
pub fn DashboardPlaceholder() -> impl IntoView {
    view! { <div class="flex items-center justify-center h-full"><span class="text-text-muted">"Dashboard"</span></div> }
}

#[component]
pub fn GraphPlaceholder() -> impl IntoView {
    view! { <div class="flex items-center justify-center h-full"><span class="text-text-muted">"Graph"</span></div> }
}

#[component]
pub fn EditorPlaceholder() -> impl IntoView {
    view! { <div class="flex items-center justify-center h-full"><span class="text-text-muted">"Editor"</span></div> }
}

#[component]
pub fn AgentPlaceholder() -> impl IntoView {
    view! { <div class="flex items-center justify-center h-full"><span class="text-text-muted">"Agent"</span></div> }
}
