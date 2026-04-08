//! Navigation sidebar (per UI-SPEC Sidebar section).
//!
//! Background: space-dark. Title: "PhysProof Studio" in Display size.
//! Project path below title. Divider. File tree placeholder in remaining space.

use leptos::prelude::*;

/// Sidebar component with title, project path, and file tree placeholder.
#[component]
pub fn Sidebar() -> impl IntoView {
    view! {
        <div class="flex flex-col h-full p-4">
            // Title: Display typography (28px semibold)
            <h1 class="text-[28px] font-semibold leading-none text-text-bright">
                "PhysProof Studio"
            </h1>

            // Project path (hardcoded for Phase 1)
            <p class="text-[11px] font-semibold leading-snug text-text-dim mt-2 overflow-hidden text-ellipsis whitespace-nowrap">
                "/repo"
            </p>

            // Divider
            <div class="h-px bg-border-dim my-4"></div>

            // File tree placeholder (centered vertically in remaining space)
            <div class="flex-1 flex items-center justify-center">
                <span class="text-text-muted text-[11px] font-semibold leading-snug">
                    "File tree will appear here"
                </span>
            </div>
        </div>
    }
}
