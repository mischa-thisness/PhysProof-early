//! IDE-style resizable panel layout (per D-01, D-02, D-03).
//!
//! Implements the panel structure from UI-SPEC:
//! ```text
//! +------------------------------------------------------------------+
//! | TAB BAR (36px)                                                   |
//! +----------+---------------------------------------+---------------+
//! | SIDEBAR  |           MAIN PANEL                  |  RIGHT PANEL  |
//! | (220px)  |           (flex: 1)                   |  (280px)      |
//! +----------+---------------------------------------+---------------+
//! |              BOTTOM PANEL (180px)                                 |
//! +------------------------------------------------------------------+
//! | STATUS BAR (24px)                                                |
//! +------------------------------------------------------------------+
//! ```
//!
//! Drag dividers between panels with min/max clamping from theme.rs.
//! Panel focus tracking with bright border on the focused panel.

use leptos::prelude::*;
use web_sys::MouseEvent;

use crate::client::store::{FocusedPanel, PanelState, SelectedItem, TabId};
use crate::client::theme;
use crate::client::components::tabs::Tabs;
use crate::client::components::sidebar::Sidebar;
use crate::client::components::status_bar::StatusBar;
use crate::client::components::agent::AgentPanel;
use crate::client::components::editor::{
    EditorIsland, EditorFileTabs, EditorEmptyState, LspStatusBanner,
    InfoViewIsland, FileTree,
};
use crate::client::store::EditorActiveFile;
use crate::client::components::dashboard::Dashboard;
use crate::client::components::dashboard::terminal::BuildTerminal;
use crate::client::components::dashboard::attempt_history::SorryDetail;
use crate::client::components::dashboard::contagion_panel::ContagionDetail;
use crate::client::components::dashboard::audit_panel::AuditDetail;
use crate::client::components::graph::Graph;
use crate::client::components::graph::graph_detail::GraphNodeDetail;

/// Root layout component. Renders the full IDE-style panel structure.
#[component]
pub fn Layout() -> impl IntoView {
    let panel_state = expect_context::<RwSignal<PanelState>>();
    let active_tab = expect_context::<RwSignal<TabId>>();
    let focused_panel = expect_context::<RwSignal<FocusedPanel>>();

    // -- Sidebar drag divider state --
    let sidebar_dragging = RwSignal::new(false);
    let sidebar_drag_start_x = RwSignal::new(0i32);
    let sidebar_drag_start_width = RwSignal::new(0i32);

    // -- Right panel drag divider state --
    let right_dragging = RwSignal::new(false);
    let right_drag_start_x = RwSignal::new(0i32);
    let right_drag_start_width = RwSignal::new(0i32);

    // -- Bottom panel drag divider state --
    let bottom_dragging = RwSignal::new(false);
    let bottom_drag_start_y = RwSignal::new(0i32);
    let bottom_drag_start_height = RwSignal::new(0i32);

    // -- Sidebar divider handlers --
    let on_sidebar_divider_mousedown = move |ev: MouseEvent| {
        ev.prevent_default();
        sidebar_dragging.set(true);
        sidebar_drag_start_x.set(ev.client_x());
        sidebar_drag_start_width.set(panel_state.get().sidebar_width);
        set_body_user_select(false);
    };

    // -- Right panel divider handlers --
    let on_right_divider_mousedown = move |ev: MouseEvent| {
        ev.prevent_default();
        right_dragging.set(true);
        right_drag_start_x.set(ev.client_x());
        right_drag_start_width.set(panel_state.get().right_panel_width);
        set_body_user_select(false);
    };

    // -- Bottom panel divider handlers --
    let on_bottom_divider_mousedown = move |ev: MouseEvent| {
        ev.prevent_default();
        bottom_dragging.set(true);
        bottom_drag_start_y.set(ev.client_y());
        bottom_drag_start_height.set(panel_state.get().bottom_panel_height);
        set_body_user_select(false);
    };

    // -- Global mousemove handler for all dividers --
    let on_mousemove = move |ev: MouseEvent| {
        if sidebar_dragging.get_untracked() {
            let delta = ev.client_x() - sidebar_drag_start_x.get_untracked();
            let new_width = (sidebar_drag_start_width.get_untracked() + delta)
                .max(theme::SIDEBAR_MIN_WIDTH)
                .min(theme::SIDEBAR_MAX_WIDTH);
            panel_state.update(|s| s.sidebar_width = new_width);
        }
        if right_dragging.get_untracked() {
            // Right panel: dragging left increases width, right decreases
            let delta = right_drag_start_x.get_untracked() - ev.client_x();
            let new_width = (right_drag_start_width.get_untracked() + delta)
                .max(theme::RIGHT_PANEL_MIN_WIDTH)
                .min(theme::RIGHT_PANEL_MAX_WIDTH);
            panel_state.update(|s| s.right_panel_width = new_width);
        }
        if bottom_dragging.get_untracked() {
            // Bottom panel: dragging up increases height, down decreases
            let delta = bottom_drag_start_y.get_untracked() - ev.client_y();
            let new_height = (bottom_drag_start_height.get_untracked() + delta)
                .max(theme::BOTTOM_PANEL_MIN_HEIGHT)
                .min(theme::BOTTOM_PANEL_MAX_HEIGHT);
            panel_state.update(|s| s.bottom_panel_height = new_height);
        }
    };

    // -- Global mouseup handler to end all drags --
    let on_mouseup = move |_: MouseEvent| {
        let was_dragging = sidebar_dragging.get_untracked()
            || right_dragging.get_untracked()
            || bottom_dragging.get_untracked();
        sidebar_dragging.set(false);
        right_dragging.set(false);
        bottom_dragging.set(false);
        if was_dragging {
            set_body_user_select(true);
        }
    };

    // -- Computed styles from panel state --
    let sidebar_style = move || {
        let s = panel_state.get();
        if s.sidebar_collapsed {
            "width: 0px; overflow: hidden; transition: width 200ms ease-out;".to_string()
        } else {
            format!("width: {}px; min-width: {}px;", s.sidebar_width, theme::SIDEBAR_MIN_WIDTH)
        }
    };

    let right_style = move || {
        let s = panel_state.get();
        if s.right_collapsed {
            "width: 0px; overflow: hidden; transition: width 200ms ease-out;".to_string()
        } else {
            format!("width: {}px; min-width: {}px;", s.right_panel_width, theme::RIGHT_PANEL_MIN_WIDTH)
        }
    };

    let bottom_style = move || {
        let s = panel_state.get();
        if s.bottom_collapsed {
            "height: 0px; overflow: hidden; transition: height 200ms ease-out;".to_string()
        } else {
            format!("height: {}px; min-height: {}px;", s.bottom_panel_height, theme::BOTTOM_PANEL_MIN_HEIGHT)
        }
    };

    // -- Panel border classes based on focus --
    let panel_border = move |panel: FocusedPanel| {
        move || {
            if focused_panel.get() == panel {
                "border-2 border-border-bright"
            } else {
                "border border-border-dim"
            }
        }
    };

    view! {
        <div
            class="flex flex-col h-screen w-screen bg-space-void font-mono overflow-hidden"
            on:mousemove=on_mousemove
            on:mouseup=on_mouseup
        >
            // Tab bar (36px)
            <Tabs />

            // Middle row: sidebar + main + right
            <div class="flex flex-1 overflow-hidden">
                // Sidebar
                <div
                    class=move || format!("flex-shrink-0 bg-space-dark overflow-hidden {}", panel_border(FocusedPanel::Sidebar)())
                    style=sidebar_style
                    on:mousedown=move |_| focused_panel.set(FocusedPanel::Sidebar)
                    aria-label="Sidebar"
                >
                    <Sidebar />
                </div>

                // Sidebar drag divider
                {move || {
                    let collapsed = panel_state.get().sidebar_collapsed;
                    if collapsed {
                        view! {
                            <div
                                class="w-[24px] flex-shrink-0 flex items-center justify-center cursor-pointer bg-space-dark hover:bg-space-mid transition-colors duration-150"
                                on:click=move |_| panel_state.update(|s| s.sidebar_collapsed = false)
                                aria-label="Expand sidebar"
                            >
                                <span class="text-text-dim text-[11px]">">"</span>
                            </div>
                        }.into_any()
                    } else {
                        view! {
                            <div
                                class="w-[6px] flex-shrink-0 cursor-col-resize flex items-center justify-center group"
                                on:mousedown=on_sidebar_divider_mousedown
                                role="separator"
                                aria-label="Resize sidebar"
                            >
                                <div class="w-[2px] h-full bg-border-dim group-hover:bg-accent-cyan transition-colors duration-150"></div>
                            </div>
                        }.into_any()
                    }
                }}

                // Main panel (flex: 1)
                // Per Pitfall 4: Graph tab uses CSS visibility toggle (not conditional
                // rendering) to preserve d3 zoom/pan state across tab switches.
                // Other tabs use conditional rendering as before.
                <div
                    class=move || format!("flex-1 overflow-hidden bg-space-void flex flex-col {}", panel_border(FocusedPanel::Main)())
                    on:mousedown=move |_| focused_panel.set(FocusedPanel::Main)
                    aria-label="Main content"
                >
                    // Graph tab: always mounted, CSS display toggle for d3 state persistence
                    <div
                        class="flex-1 flex flex-col overflow-hidden"
                        style=move || if active_tab.get() == TabId::Graph { "display: flex;" } else { "display: none;" }
                    >
                        <Graph />
                    </div>

                    // Other tabs: conditionally rendered
                    {move || {
                        match active_tab.get() {
                            TabId::Dashboard => Some(view! { <Dashboard /> }.into_any()),
                            TabId::Editor => Some(view! {
                                <div class="flex flex-col h-full">
                                    // LSP status banner (conditional -- only shows when disconnected/restarting)
                                    <LspStatusBanner />
                                    // Editor file tabs (28px)
                                    <EditorFileTabs />
                                    // Monaco editor or empty state
                                    {move || {
                                        let active_file = expect_context::<EditorActiveFile>().0;
                                        if active_file.get().is_some() {
                                            view! { <EditorIsland /> }.into_any()
                                        } else {
                                            view! { <EditorEmptyState /> }.into_any()
                                        }
                                    }}
                                </div>
                            }.into_any()),
                            TabId::Agent => Some(view! { <AgentPanel /> }.into_any()),
                            TabId::Graph => None,
                        }
                    }}
                </div>

                // Right panel drag divider
                {move || {
                    let collapsed = panel_state.get().right_collapsed;
                    if collapsed {
                        view! {
                            <div
                                class="w-[24px] flex-shrink-0 flex items-center justify-center cursor-pointer bg-space-dark hover:bg-space-mid transition-colors duration-150"
                                on:click=move |_| panel_state.update(|s| s.right_collapsed = false)
                                aria-label="Expand right panel"
                            >
                                <span class="text-text-dim text-[11px]">"<"</span>
                            </div>
                        }.into_any()
                    } else {
                        view! {
                            <div
                                class="w-[6px] flex-shrink-0 cursor-col-resize flex items-center justify-center group"
                                on:mousedown=on_right_divider_mousedown
                                role="separator"
                                aria-label="Resize right panel"
                            >
                                <div class="w-[2px] h-full bg-border-dim group-hover:bg-accent-cyan transition-colors duration-150"></div>
                            </div>
                        }.into_any()
                    }
                }}

                // Right panel
                <div
                    class=move || format!("flex-shrink-0 bg-space-mid overflow-hidden {}", panel_border(FocusedPanel::Right)())
                    style=right_style
                    on:mousedown=move |_| focused_panel.set(FocusedPanel::Right)
                    aria-label="Details panel"
                >
                    <RightPanelContent />
                </div>
            </div>

            // Bottom panel drag divider
            {move || {
                let collapsed = panel_state.get().bottom_collapsed;
                if collapsed {
                    view! {
                        <div
                            class="h-[24px] flex-shrink-0 flex items-center justify-center cursor-pointer bg-space-dark hover:bg-space-mid transition-colors duration-150"
                            on:click=move |_| panel_state.update(|s| s.bottom_collapsed = false)
                            aria-label="Expand bottom panel"
                        >
                            <span class="text-text-dim text-[11px]">"^"</span>
                        </div>
                    }.into_any()
                } else {
                    view! {
                        <div
                            class="h-[6px] flex-shrink-0 cursor-row-resize flex items-center justify-center group"
                            on:mousedown=on_bottom_divider_mousedown
                            role="separator"
                            aria-label="Resize bottom panel"
                        >
                            <div class="h-[2px] w-full bg-border-dim group-hover:bg-accent-cyan transition-colors duration-150"></div>
                        </div>
                    }.into_any()
                }
            }}

            // Bottom panel
            <div
                class=move || format!("flex-shrink-0 bg-space-dark overflow-hidden {}", panel_border(FocusedPanel::Bottom)())
                style=bottom_style
                on:mousedown=move |_| focused_panel.set(FocusedPanel::Bottom)
                aria-label="Terminal panel"
            >
                <BottomPanelContent />
            </div>

            // Status bar (24px)
            <StatusBar />
        </div>
    }
}

/// Right panel content that dynamically renders detail views based on SelectedItem.
///
/// Per D-08: clicking a sorry shows attempt history. Also handles contagion and audit
/// detail views. Falls back to "Select an item to view details" when nothing selected.
/// Per D-01: shows InfoView when Editor tab is active.
#[component]
fn RightPanelContent() -> impl IntoView {
    let selected = expect_context::<RwSignal<Option<SelectedItem>>>();
    let active_tab = expect_context::<RwSignal<TabId>>();

    view! {
        <div class="flex flex-col h-full overflow-auto">
            {move || {
                // When Agent tab is active, show AgentPanel in right panel
                if active_tab.get() == TabId::Agent {
                    return view! { <AgentPanel /> }.into_any();
                }
                // When Editor tab is active, show InfoView in right panel (per D-01)
                if active_tab.get() == TabId::Editor {
                    return view! { <InfoViewIsland /> }.into_any();
                }
                // Otherwise, show selected item details (existing behavior)
                match selected.get() {
                    Some(SelectedItem::Sorry(_)) => {
                        view! { <SorryDetail /> }.into_any()
                    }
                    Some(SelectedItem::Contagion(_)) => {
                        view! { <ContagionDetail /> }.into_any()
                    }
                    Some(SelectedItem::Audit(_)) => {
                        view! { <AuditDetail /> }.into_any()
                    }
                    Some(SelectedItem::GraphNode(ref name)) => {
                        view! { <GraphNodeDetail name=name.clone() /> }.into_any()
                    }
                    Some(SelectedItem::Experiment(_)) => {
<<<<<<< HEAD
                        // Phase 8: experiment detail -- rendered in GraphNodeDetail
=======
                        // Phase 8: Experiment detail panel (future Plan 04)
>>>>>>> worktree-agent-ac29550f
                        view! {
                            <div class="flex flex-col h-full">
                                <div class="p-4">
                                    <h2 class="text-[16px] font-semibold text-text-bright leading-tight">"Experimental Data"</h2>
                                </div>
                                <div class="flex-1 flex items-center justify-center p-4">
<<<<<<< HEAD
                                    <p class="text-text-muted text-[13px] font-normal leading-normal">"Select an experiment to view details"</p>
=======
                                    <p class="text-text-muted text-[13px] font-normal leading-normal">"Select a measurement to view details"</p>
>>>>>>> worktree-agent-ac29550f
                                </div>
                            </div>
                        }.into_any()
                    }
                    None => {
                        view! {
                            <div class="flex flex-col h-full">
                                <div class="p-4">
                                    <h2 class="text-[16px] font-semibold text-text-bright leading-tight">"Details"</h2>
                                </div>
                                <div class="flex-1 flex items-center justify-center p-4">
                                    <p class="text-text-muted text-[13px] font-normal leading-normal">"Select an item to view details"</p>
                                </div>
                            </div>
                        }.into_any()
                    }
                }
            }}
        </div>
    }
}

/// Bottom panel content: Build terminal (D-11, D-12, D-13).
///
/// Replaced the static placeholder with the real BuildTerminal component
/// that renders streaming lake build output with ANSI colors.
#[component]
fn BottomPanelContent() -> impl IntoView {
    view! { <BuildTerminal /> }
}

/// Set or restore `user-select` on the document body during drag operations.
fn set_body_user_select(allow: bool) {
    if let Some(window) = web_sys::window() {
        if let Some(document) = window.document() {
            if let Some(body) = document.body() {
                let style = body.style();
                let _ = style.set_property(
                    "user-select",
                    if allow { "" } else { "none" },
                );
            }
        }
    }
}
