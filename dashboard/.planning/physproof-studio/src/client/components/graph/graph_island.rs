//! JS Island wrapper for the d3-dag dependency graph (RESEARCH.md Pattern 1).
//!
//! Leptos owns a container `<div>` via NodeRef. The d3-dag JS engine (graph-island.bundle.js)
//! owns the SVG rendering inside it. Communication flows through 8 exported functions
//! accessible on `window.GraphIsland` (IIFE bundle with globalName).
//!
//! Per Pitfall 4: the graph island is always mounted (CSS visibility toggle in layout.rs)
//! to preserve d3 zoom/pan state across tab switches.

use leptos::prelude::*;
use wasm_bindgen::prelude::*;
use web_sys::HtmlDivElement;
use crate::client::store::{
    SelectedItem, MathlibVisibleSignal, CriticalPathVisibleSignal, ContagionHighlightSignal,
    DensityOverlaySignal, DensityBadgesSignal,
};
use crate::data::graph_data::DependencyGraph;

// ===// wasm-bindgen extern declarations for d3-dag IIFE bridge
// The JS bundle is loaded as `var GraphIsland = (()=>{...})()` via <script> tag.
// Functions are accessible as `window.GraphIsland.functionName`.

#[wasm_bindgen(js_namespace = GraphIsland)]
extern "C" {
    #[wasm_bindgen(js_name = initGraph)]
    fn init_graph(container: &HtmlDivElement);

    #[wasm_bindgen(js_name = updateGraphData)]
    fn update_graph_data(json: &str);

    #[wasm_bindgen(js_name = setHighlightedNodes)]
    pub fn set_highlighted_nodes(names_json: &str);

    #[wasm_bindgen(js_name = selectNode)]
    pub fn select_node(name: &str);

    #[wasm_bindgen(js_name = clearSelection)]
    fn clear_selection();

    #[wasm_bindgen(js_name = fitToView)]
    fn fit_to_view();

    #[wasm_bindgen(js_name = focusNode)]
    pub fn focus_node(name: &str);

    #[wasm_bindgen(js_name = registerCallbacks)]
    fn register_callbacks(
        on_select: &js_sys::Function,
        on_deselect: &js_sys::Function,
        on_double_click: &js_sys::Function,
    );

    // Phase 4: overlay interop functions (Plan 04-02 additions to graph-island.js)

    #[wasm_bindgen(js_name = setCriticalPath)]
    pub fn set_critical_path(visible: bool);

    #[wasm_bindgen(js_name = highlightContagion)]
    pub fn highlight_contagion(source_name: &str);

    #[wasm_bindgen(js_name = setMathlib)]
    pub fn set_mathlib(visible: bool);

    // Phase 8: density overlay interop functions
    #[wasm_bindgen(js_name = setDensityOverlay)]
    pub fn set_density_overlay(active: bool);

    #[wasm_bindgen(js_name = setDensityBadges)]
    pub fn set_density_badges(visible: bool);
}

/// JS Island component wrapping the d3-dag graph renderer.
///
/// Takes `graph_data` signal and renders the interactive dependency graph.
/// Registers callbacks so node clicks update `SelectedItem` in the Leptos store.
/// Container div is always mounted; visibility toggled via CSS in layout.rs (Pitfall 4).
#[component]
pub fn GraphIsland(
    /// Signal carrying the full dependency graph data (None = loading state).
    graph_data: Signal<Option<DependencyGraph>>,
) -> impl IntoView {
    let container_ref = NodeRef::<leptos::html::Div>::new();
    let selected_item = expect_context::<RwSignal<Option<SelectedItem>>>();
    let mathlib_visible = expect_context::<MathlibVisibleSignal>().0;
    let critical_path_visible = expect_context::<CriticalPathVisibleSignal>().0;
    let contagion_highlight = expect_context::<ContagionHighlightSignal>().0;
    let initialized = RwSignal::new(false);

    // Effect: initialize the graph when the container mounts
    Effect::new(move |_| {
        if initialized.get_untracked() {
            return;
        }
        if let Some(el) = container_ref.get() {
            let div: &HtmlDivElement = &el;
            init_graph(div);

            // Register callbacks for node selection (JS -> Rust)
            let on_select = {
                let selected = selected_item;
                Closure::wrap(Box::new(move |name: String| {
                    selected.set(Some(SelectedItem::GraphNode(name)));
                }) as Box<dyn Fn(String)>)
            };

            let on_deselect = {
                let selected = selected_item;
                Closure::wrap(Box::new(move || {
                    // Only clear if currently a graph node selection
                    if matches!(selected.get_untracked(), Some(SelectedItem::GraphNode(_))) {
                        selected.set(None);
                    }
                }) as Box<dyn Fn()>)
            };

            let on_double_click = Closure::wrap(Box::new(move |name: String| {
                focus_node(&name);
            }) as Box<dyn Fn(String)>);

            register_callbacks(
                on_select.as_ref().unchecked_ref(),
                on_deselect.as_ref().unchecked_ref(),
                on_double_click.as_ref().unchecked_ref(),
            );

            // Leak closures to prevent them from being dropped (they must live
            // for the lifetime of the graph, which is the entire app session).
            on_select.forget();
            on_deselect.forget();
            on_double_click.forget();

            initialized.set(true);
        }
    });

    // Effect: update graph data when it changes
    Effect::new(move |_| {
        let data = graph_data.get();
        if !initialized.get_untracked() {
            return;
        }
        if let Some(graph) = data {
            if let Ok(json) = serde_json::to_string(&graph) {
                update_graph_data(&json);
            }
        }
    });

    // Phase 4: sync overlay signals to 2D JS engine

    // Effect: sync critical path visibility
    Effect::new(move |_| {
        let visible = critical_path_visible.get();
        if initialized.get_untracked() {
            set_critical_path(visible);
        }
    });

    // Effect: sync Mathlib visibility
    Effect::new(move |_| {
        let visible = mathlib_visible.get();
        if initialized.get_untracked() {
            set_mathlib(visible);
        }
    });

    // Effect: sync contagion highlight source
    Effect::new(move |_| {
        let source = contagion_highlight.get();
        if initialized.get_untracked() {
            match source {
                Some(name) => highlight_contagion(&name),
                None => highlight_contagion(""), // empty string = clear
            }
        }
    });

    // Re-fit when Graph tab becomes visible (container has zero dims while hidden)
    let active_tab = expect_context::<RwSignal<crate::client::store::TabId>>();
    Effect::new(move |_| {
        let tab = active_tab.get();
        if tab == crate::client::store::TabId::Graph && initialized.get_untracked() {
            // Small delay to let CSS display:flex take effect before measuring
            let window = web_sys::window().unwrap();
            let cb = wasm_bindgen::closure::Closure::<dyn FnMut()>::new(move || {
                fit_to_view();
            });
            let _ = window.set_timeout_with_callback_and_timeout_and_arguments_0(
                cb.as_ref().unchecked_ref(), 50,
            );
            cb.forget();
        }
    });

    // Phase 8: sync density overlay signals to JS engine
    let density_overlay = expect_context::<DensityOverlaySignal>().0;
    let density_badges = expect_context::<DensityBadgesSignal>().0;

    Effect::new(move |_| {
        let active = density_overlay.get();
        if initialized.get_untracked() {
            set_density_overlay(active);
        }
    });

    Effect::new(move |_| {
        let visible = density_badges.get();
        if initialized.get_untracked() {
            set_density_badges(visible);
        }
    });

    view! {
        <div
            node_ref=container_ref
            class="overflow-hidden"
            style="background: #0a0a0f; width: 100%; height: 100%;"
            role="img"
            aria-label="Dependency graph of project declarations"
        />
    }
}
