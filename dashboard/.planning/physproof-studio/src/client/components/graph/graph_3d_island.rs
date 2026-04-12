//! JS Island wrapper for the 3d-force-graph dependency visualization (Phase 4).
//!
//! Parallel to `graph_island.rs` (2D d3-dag wrapper). Leptos owns a container `<div>`
//! via NodeRef. The 3d-force-graph JS engine (graph-3d-island.bundle.js) owns the
//! WebGL rendering inside it. Communication flows through 12 exported functions
//! accessible on `window.GraphIsland3D` (IIFE bundle with globalName).
//!
//! Per D-02: same JS Island pattern as Phase 3's d3-dag. Separate JS file, same
//! wasm-bindgen interop contract.
//! Per Pitfall 4: the 3D island is always mounted (CSS display toggle) to preserve
//! Three.js scene state across view switches.

use leptos::prelude::*;
use wasm_bindgen::prelude::*;
use web_sys::HtmlDivElement;
use crate::client::store::{
    SelectedItem, MathlibVisibleSignal, CriticalPathVisibleSignal,
    ContagionHighlightSignal, FlyThroughActiveSignal,
    GraphViewMode, GraphViewModeSignal, TabId,
};
use crate::data::graph_data::DependencyGraph;

// ===// wasm-bindgen extern declarations for 3d-force-graph IIFE bridge
// The JS bundle is loaded as `var GraphIsland3D = (()=>{...})()` via <script> tag.
// Functions are accessible as `window.GraphIsland3D.functionName`.
// 12 functions matching the UI-SPEC JS interop contract (Plan 04-02 output).

#[wasm_bindgen(js_namespace = GraphIsland3D)]
extern "C" {
    #[wasm_bindgen(js_name = init3DGraph)]
    fn init_3d_graph(container: &HtmlDivElement, graph_data: &str);

    #[wasm_bindgen(js_name = update3DGraphData)]
    fn update_3d_graph_data(json_str: &str);

    #[wasm_bindgen(js_name = set3DHighlightedNodes)]
    pub fn set_3d_highlighted_nodes(names_json: &str);

    #[wasm_bindgen(js_name = select3DNode)]
    pub fn select_3d_node(name: &str);

    #[wasm_bindgen(js_name = clear3DSelection)]
    pub fn clear_3d_selection();

    #[wasm_bindgen(js_name = fit3DToView)]
    pub fn fit_3d_to_view();

    #[wasm_bindgen(js_name = focus3DNode)]
    pub fn focus_3d_node(name: &str);

    #[wasm_bindgen(js_name = set3DMathlib)]
    pub fn set_3d_mathlib(visible: bool);

    #[wasm_bindgen(js_name = set3DCriticalPath)]
    pub fn set_3d_critical_path(visible: bool);

    #[wasm_bindgen(js_name = highlight3DContagion)]
    pub fn highlight_3d_contagion(source_name: &str);

    #[wasm_bindgen(js_name = set3DFlyThrough)]
    pub fn set_3d_fly_through(active: bool);

    #[wasm_bindgen(js_name = resize3DGraph)]
    pub fn resize_3d_graph();

    #[wasm_bindgen(js_name = register3DCallbacks)]
    fn register_3d_callbacks(
        on_select: &js_sys::Function,
        on_deselect: &js_sys::Function,
        on_double_click: &js_sys::Function,
    );
}

/// JS Island component wrapping the 3d-force-graph renderer (Phase 4).
///
/// Takes `graph_data` signal and renders the interactive 3D dependency graph.
/// Registers callbacks so node clicks update `SelectedItem` in the Leptos store.
/// Container div is always mounted; visibility toggled via CSS display in mod.rs.
///
/// Syncs Phase 4 overlay signals (Mathlib, critical path, contagion, fly-through)
/// to the JS engine via reactive Effects.
#[component]
pub fn GraphIsland3D(
    /// Signal carrying the full dependency graph data (None = loading state).
    graph_data: Signal<Option<DependencyGraph>>,
) -> impl IntoView {
    let container_ref = NodeRef::<leptos::html::Div>::new();
    let selected_item = expect_context::<RwSignal<Option<SelectedItem>>>();
    let mathlib_visible = expect_context::<MathlibVisibleSignal>().0;
    let critical_path_visible = expect_context::<CriticalPathVisibleSignal>().0;
    let contagion_highlight = expect_context::<ContagionHighlightSignal>().0;
    let fly_through_active = expect_context::<FlyThroughActiveSignal>().0;
    let view_mode = expect_context::<GraphViewModeSignal>().0;
    let active_tab = expect_context::<RwSignal<TabId>>();
    let initialized = RwSignal::new(false);

    // Effect: initialize the 3D graph when it first becomes visible (not on mount,
    // because the container has zero dimensions while display:none).
    Effect::new(move |_| {
        if initialized.get_untracked() {
            return;
        }
        // Only init when 3D view is active (container has real dimensions)
        if view_mode.get() != GraphViewMode::ThreeD {
            return;
        }
        let Some(el) = container_ref.get() else { return };
        let Some(graph) = graph_data.get() else { return };

        let div: &HtmlDivElement = &el;
        let json = serde_json::to_string(&graph).unwrap_or_default();
        init_3d_graph(div, &json);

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
            focus_3d_node(&name);
        }) as Box<dyn Fn(String)>);

        register_3d_callbacks(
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
    });

    // Effect: update 3D graph data when it changes
    Effect::new(move |_| {
        let data = graph_data.get();
        if !initialized.get_untracked() {
            return;
        }
        if let Some(graph) = data {
            if let Ok(json) = serde_json::to_string(&graph) {
                update_3d_graph_data(&json);
            }
        }
    });

    // Effect: sync Mathlib visibility to 3D JS engine
    Effect::new(move |_| {
        let visible = mathlib_visible.get();
        if initialized.get_untracked() {
            set_3d_mathlib(visible);
        }
    });

    // Effect: sync critical path visibility to 3D JS engine
    Effect::new(move |_| {
        let visible = critical_path_visible.get();
        if initialized.get_untracked() {
            set_3d_critical_path(visible);
        }
    });

    // Effect: sync contagion highlight source to 3D JS engine
    Effect::new(move |_| {
        let source = contagion_highlight.get();
        if initialized.get_untracked() {
            match source {
                Some(name) => highlight_3d_contagion(&name),
                None => highlight_3d_contagion(""), // empty string = clear
            }
        }
    });

    // Effect: sync fly-through mode to 3D JS engine
    Effect::new(move |_| {
        let active = fly_through_active.get();
        if initialized.get_untracked() {
            set_3d_fly_through(active);
        }
    });

    // Effect: resize 3D graph when view switches to 3D or Graph tab becomes active.
    // The container has zero dimensions while hidden (display:none), so the Three.js
    // renderer needs explicit resize when it becomes visible.
    Effect::new(move |_| {
        let mode = view_mode.get();
        let tab = active_tab.get();
        if mode == GraphViewMode::ThreeD && tab == TabId::Graph && initialized.get_untracked() {
            // Small delay to let CSS display:block take effect before measuring
            let window = web_sys::window().unwrap();
            let cb = wasm_bindgen::closure::Closure::<dyn FnMut()>::new(move || {
                resize_3d_graph();
            });
            let _ = window.set_timeout_with_callback_and_timeout_and_arguments_0(
                cb.as_ref().unchecked_ref(), 50,
            );
            cb.forget();
        }
    });

    view! {
        <div
            node_ref=container_ref
            class="relative flex-1 overflow-hidden"
            style="background: #0a0a0f; min-height: 0;"
            role="img"
            aria-label="3D dependency graph of project declarations"
        />
    }
}
