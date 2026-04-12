//! Graph tab components: JS Island wrappers, search/filter bar, toolbar, and node detail panel.
//!
//! The Graph tab provides an interactive dependency visualization with 2D (d3-dag) and
//! 3D (3d-force-graph) renderers, toggled via toolbar. Components:
//! - `Graph` -- root component, fetches data from `/api/graph`, composes search + toolbar + island
//! - `GraphIsland` -- JS Island wrapper for d3-dag 2D renderer (wasm-bindgen bridge)
//! - `GraphIsland3D` -- JS Island wrapper for 3d-force-graph 3D renderer (Phase 4)
//! - `GraphToolbar` -- 2D/3D, Mathlib, and Critical Path toggle buttons (Phase 4)
//! - `GraphSearchBar` -- text search with 150ms debounce + filter chips
//! - `GraphNodeDetail` -- right panel detail view for selected graph nodes

pub mod graph_island;
pub mod graph_3d_island;
pub mod graph_toolbar;
pub mod search_bar;
pub mod graph_detail;

use leptos::prelude::*;
use wasm_bindgen::prelude::*;
use wasm_bindgen_futures::JsFuture;
use crate::data::graph_data::DependencyGraph;
use crate::client::store::{
    GraphViewMode, GraphViewModeSignal, MathlibVisibleSignal,
    CriticalPathVisibleSignal, DensityOverlaySignal, DensityBadgesSignal, TabId,
};

use graph_island::GraphIsland;
use graph_3d_island::GraphIsland3D;
use graph_toolbar::GraphToolbar;
use search_bar::GraphSearchBar;

/// Root component for the Graph tab.
///
/// Fetches dependency graph data from `/api/graph` on mount, stores it in the
/// context signal, and renders SearchBar + Toolbar + Island(s) in a flex column layout.
///
/// Per D-12: shows loading state until data arrives, then renders all nodes
/// fit-to-viewport for immediate health overview.
///
/// Phase 4: Toolbar between search bar and canvas. Both 2D and 3D islands are
/// always mounted (CSS display toggle preserves d3 zoom state and Three.js scene).
/// Keyboard shortcuts V/M/P toggle view mode, Mathlib, and critical path.
#[component]
pub fn Graph() -> impl IntoView {
    let graph_data = expect_context::<RwSignal<Option<DependencyGraph>>>();
    let loading = RwSignal::new(true);
    let error = RwSignal::new(Option::<String>::None);

    // Phase 4 signals for view switching and overlays
    let view_mode = expect_context::<GraphViewModeSignal>().0;
    let mathlib_visible = expect_context::<MathlibVisibleSignal>().0;
    let critical_path = expect_context::<CriticalPathVisibleSignal>().0;
    let active_tab = expect_context::<RwSignal<TabId>>();
    // Phase 8: density overlay signals
    let density_overlay = expect_context::<DensityOverlaySignal>().0;
    let density_badges = expect_context::<DensityBadgesSignal>().0;

    // Fetch graph data from /api/graph on mount
    Effect::new(move |_| {
        wasm_bindgen_futures::spawn_local(async move {
            match fetch_graph_data().await {
                Ok(data) => {
                    graph_data.set(Some(data));
                    loading.set(false);
                }
                Err(e) => {
                    error.set(Some(format!("Failed to load dependency graph: {}", e)));
                    loading.set(false);
                }
            }
        });
    });

    // Derive signal for GraphIsland
    let graph_signal = Signal::derive(move || graph_data.get());

    // Keyboard event handler for graph shortcuts (V, M, P)
    // Only fires when graph tab is active and no text input is focused.
    let on_keydown = move |ev: web_sys::KeyboardEvent| {
        // Only handle when graph tab is active
        if active_tab.get_untracked() != TabId::Graph {
            return;
        }
        // Skip when a text input is focused (don't capture typing)
        if let Some(target) = ev.target() {
            if let Ok(el) = target.dyn_into::<web_sys::HtmlElement>() {
                let tag = el.tag_name().to_uppercase();
                if tag == "INPUT" || tag == "TEXTAREA" || tag == "SELECT" {
                    return;
                }
            }
        }
        match ev.key().as_str() {
            "v" | "V" => {
                let current = view_mode.get_untracked();
                match current {
                    GraphViewMode::TwoD => view_mode.set(GraphViewMode::ThreeD),
                    GraphViewMode::ThreeD => view_mode.set(GraphViewMode::TwoD),
                }
            }
            "m" | "M" => {
                let current = mathlib_visible.get_untracked();
                mathlib_visible.set(!current);
            }
            "p" | "P" => {
                let current = critical_path.get_untracked();
                critical_path.set(!current);
            }
            "d" | "D" => {
                let current = density_overlay.get_untracked();
                density_overlay.set(!current);
                if current {
                    // Turning off overlay also hides badges
                    density_badges.set(false);
                }
            }
            _ => {}
        }
    };

    view! {
        <div
            class="flex flex-col h-full"
            on:keydown=on_keydown
            tabindex="-1"
        >
            <GraphSearchBar />
            <GraphToolbar />
            {move || {
                if loading.get() {
                    view! {
                        <div class="flex-1 flex items-center justify-center">
                            <p class="text-text-muted text-[13px] font-normal leading-normal">
                                "Loading graph..."
                            </p>
                        </div>
                    }.into_any()
                } else if let Some(err) = error.get() {
                    view! {
                        <div class="flex-1 flex items-center justify-center">
                            <p class="text-text-muted text-[13px] font-normal leading-normal">
                                {err}
                            </p>
                        </div>
                    }.into_any()
                } else {
                    // Both islands always mounted (CSS display toggle preserves state).
                    // Per Phase 3 tab switching pattern: hidden via display:none, not
                    // conditional rendering, to keep d3 zoom state and Three.js scene.
                    view! {
                        <div class="flex-1 relative" style="min-height: 0;">
                            <div
                                class="absolute inset-0"
                                style:display=move || if view_mode.get() == GraphViewMode::TwoD { "block" } else { "none" }
                            >
                                <GraphIsland graph_data=graph_signal />
                            </div>
                            <div
                                class="absolute inset-0"
                                style:display=move || if view_mode.get() == GraphViewMode::ThreeD { "block" } else { "none" }
                            >
                                <GraphIsland3D graph_data=graph_signal />
                            </div>
                        </div>
                    }.into_any()
                }
            }}
        </div>
    }
}

/// Fetch dependency graph data from the server REST endpoint.
///
/// Uses the same pattern as `ws_client.rs` initial fetch: web_sys::Request +
/// wasm_bindgen_futures::JsFuture for the fetch call.
async fn fetch_graph_data() -> Result<DependencyGraph, String> {
    let window = web_sys::window().ok_or("No window")?;

    // Build request
    let opts = web_sys::RequestInit::new();
    opts.set_method("GET");
    opts.set_mode(web_sys::RequestMode::SameOrigin);

    let request = web_sys::Request::new_with_str_and_init("/api/graph", &opts)
        .map_err(|e| format!("{:?}", e))?;

    request.headers().set("Accept", "application/json")
        .map_err(|e| format!("{:?}", e))?;

    // Execute fetch
    let resp_value = JsFuture::from(window.fetch_with_request(&request))
        .await
        .map_err(|e| format!("{:?}", e))?;

    let resp: web_sys::Response = resp_value.dyn_into()
        .map_err(|_| "Response conversion failed".to_string())?;

    if !resp.ok() {
        return Err(format!("HTTP {}", resp.status()));
    }

    // Parse JSON body
    let json = JsFuture::from(resp.text().map_err(|e| format!("{:?}", e))?)
        .await
        .map_err(|e| format!("{:?}", e))?;

    let text = json.as_string().ok_or("Response not a string")?;
    let graph: DependencyGraph = serde_json::from_str(&text)
        .map_err(|e| format!("Parse error: {}", e))?;

    Ok(graph)
}
