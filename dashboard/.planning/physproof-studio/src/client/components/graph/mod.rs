//! Graph tab components: JS Island wrapper, search/filter bar, and node detail panel.
//!
//! The Graph tab replaces `GraphPlaceholder` from Phase 1 with a real interactive
//! d3-dag dependency visualization. Components:
//! - `Graph` -- root component, fetches data from `/api/graph`, composes search + island
//! - `GraphIsland` -- JS Island wrapper for d3-dag (wasm-bindgen bridge)
//! - `GraphSearchBar` -- text search with 150ms debounce + filter chips
//! - `GraphNodeDetail` -- right panel detail view for selected graph nodes

pub mod graph_island;
pub mod search_bar;
pub mod graph_detail;

use leptos::prelude::*;
use wasm_bindgen::prelude::*;
use wasm_bindgen_futures::JsFuture;
use crate::data::graph_data::DependencyGraph;

use graph_island::GraphIsland;
use search_bar::GraphSearchBar;

/// Root component for the Graph tab.
///
/// Fetches dependency graph data from `/api/graph` on mount, stores it in the
/// context signal, and renders SearchBar + GraphIsland in a flex column layout.
///
/// Per D-12: shows loading state until data arrives, then renders all nodes
/// fit-to-viewport for immediate health overview.
#[component]
pub fn Graph() -> impl IntoView {
    let graph_data = expect_context::<RwSignal<Option<DependencyGraph>>>();
    let loading = RwSignal::new(true);
    let error = RwSignal::new(Option::<String>::None);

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

    view! {
        <div class="flex flex-col h-full">
            <GraphSearchBar />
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
                    view! {
                        <GraphIsland graph_data=graph_signal />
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
