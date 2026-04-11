//! Graph toolbar with 2D/3D view toggle, Mathlib toggle, and Critical Path toggle (Phase 4).
//!
//! Per UI-SPEC C-01: toolbar sits between the search bar and graph canvas.
//! Toggle buttons use Leptos context signals from store.rs Phase 4 newtypes.
//! ARIA attributes (aria-pressed) and a polite live region announce state changes.
//!
//! Per D-01: 2D is default (structured planning), 3D for exploration/discovery.
//! Per D-07: Mathlib hidden by default.
//! Per D-09: Critical path off by default.

use leptos::prelude::*;
use crate::client::store::{
    GraphViewMode, GraphViewModeSignal, MathlibVisibleSignal, CriticalPathVisibleSignal,
    DensityOverlaySignal, DensityBadgesSignal,
};

/// Inactive toggle button style (Phase 4 toolbar).
const BTN_INACTIVE: &str = "px-3 py-1 rounded-sm text-[11px] font-semibold border border-border-dim bg-space-dark text-text-muted cursor-pointer transition-colors duration-150";

/// Active toggle button style (Phase 4 toolbar).
const BTN_ACTIVE: &str = "px-3 py-1 rounded-sm text-[11px] font-semibold border border-accent-cyan bg-space-light text-text-bright cursor-pointer";

/// Graph toolbar component with 2D/3D, Mathlib, and Critical Path toggles.
///
/// Reads Phase 4 signals from Leptos context. Each toggle button updates
/// its corresponding signal. ARIA attributes convey state to screen readers.
/// A polite live region announces toggle changes.
#[component]
pub fn GraphToolbar() -> impl IntoView {
    let view_mode = expect_context::<GraphViewModeSignal>().0;
    let mathlib_visible = expect_context::<MathlibVisibleSignal>().0;
    let critical_path = expect_context::<CriticalPathVisibleSignal>().0;
    let density_overlay = expect_context::<DensityOverlaySignal>().0;
    let density_badges = expect_context::<DensityBadgesSignal>().0;

    // Live region text for screen reader announcements
    let announcement = RwSignal::new(String::new());

    // 2D/3D toggle handler
    let set_2d = move |_| {
        view_mode.set(GraphViewMode::TwoD);
        announcement.set("2D view enabled".to_string());
    };
    let set_3d = move |_| {
        view_mode.set(GraphViewMode::ThreeD);
        announcement.set("3D view enabled".to_string());
    };

    // Mathlib toggle handler
    let toggle_mathlib = move |_| {
        let current = mathlib_visible.get_untracked();
        mathlib_visible.set(!current);
        if !current {
            announcement.set("Mathlib nodes visible".to_string());
        } else {
            announcement.set("Mathlib nodes hidden".to_string());
        }
    };

    // Critical path toggle handler
    let toggle_critical_path = move |_| {
        let current = critical_path.get_untracked();
        critical_path.set(!current);
        if !current {
            announcement.set("Critical path highlighted".to_string());
        } else {
            announcement.set("Critical path hidden".to_string());
        }
    };

    // Density overlay toggle handler (Phase 8, D-07)
    let toggle_density = move |_| {
        let current = density_overlay.get_untracked();
        density_overlay.set(!current);
        if current {
            // Turning off overlay also hides badges
            density_badges.set(false);
        }
        announcement.set(if !current { "Density overlay enabled".to_string() } else { "Density overlay disabled".to_string() });
    };

    // Density badges sub-toggle handler (Phase 8, D-07)
    let toggle_density_badges = move |_| {
        let current = density_badges.get_untracked();
        density_badges.set(!current);
        announcement.set(if !current { "Density badges visible".to_string() } else { "Density badges hidden".to_string() });
    };

    view! {
        <div class="flex items-center gap-2 px-4 py-2 bg-space-dark border-b border-border-dim h-[36px]">
            // ARIA live region for toggle announcements
            <span class="sr-only" aria-live="polite">{move || announcement.get()}</span>

            // 2D/3D view toggle (left-most)
            <button
                class=move || if view_mode.get() == GraphViewMode::TwoD { BTN_ACTIVE } else { BTN_INACTIVE }
                on:click=set_2d
                aria-pressed=move || if view_mode.get() == GraphViewMode::TwoD { "true" } else { "false" }
                title="Switch to 2D graph view (V)"
            >
                "2D"
            </button>
            <button
                class=move || if view_mode.get() == GraphViewMode::ThreeD { BTN_ACTIVE } else { BTN_INACTIVE }
                on:click=set_3d
                aria-pressed=move || if view_mode.get() == GraphViewMode::ThreeD { "true" } else { "false" }
                title="Switch to 3D graph view (V)"
            >
                "3D"
            </button>

            // Separator
            <div class="w-px h-4 bg-border-dim mx-1"></div>

            // Mathlib toggle
            <button
                class=move || if mathlib_visible.get() { BTN_ACTIVE } else { BTN_INACTIVE }
                on:click=toggle_mathlib
                aria-pressed=move || if mathlib_visible.get() { "true" } else { "false" }
                title="Toggle Mathlib dependency nodes (M)"
            >
                "Mathlib"
            </button>

            // Critical Path toggle
            <button
                class=move || if critical_path.get() { BTN_ACTIVE } else { BTN_INACTIVE }
                on:click=toggle_critical_path
                aria-pressed=move || if critical_path.get() { "true" } else { "false" }
                title="Toggle critical path overlay (P)"
            >
                "Critical Path"
            </button>

            // Density overlay toggle (Phase 8, D-07)
            <button
                class=move || if density_overlay.get() { BTN_ACTIVE } else { BTN_INACTIVE }
                on:click=toggle_density
                aria-pressed=move || if density_overlay.get() { "true" } else { "false" }
                title="Toggle Kolmogorov density overlay (D)"
            >
                "Density"
            </button>

            // Sub-toggle: numeric badges, only visible when density overlay active
            {move || density_overlay.get().then(|| view! {
                <button
                    class=move || if density_badges.get() {
                        "px-2 py-0.5 rounded-sm text-[11px] font-semibold border border-accent-cyan bg-space-light text-text-bright cursor-pointer"
                    } else {
                        "px-2 py-0.5 rounded-sm text-[11px] font-semibold border border-border-dim bg-space-dark text-text-muted cursor-pointer transition-colors duration-150"
                    }
                    on:click=toggle_density_badges
                    aria-pressed=move || if density_badges.get() { "true" } else { "false" }
                    title="Toggle numeric density badges"
                >
                    "123"
                </button>
            })}

            // Right-aligned shortcut hint
            <span class="ml-auto text-[11px] text-text-dim">"? shortcuts: V M P D"</span>
        </div>
    }
}
