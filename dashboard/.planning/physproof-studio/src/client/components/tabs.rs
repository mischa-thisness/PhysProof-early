//! Tabbed workspace switcher (per D-04, D-05).
//!
//! Renders a horizontal row of 4 tab buttons. Active tab is signal-driven
//! (no URL routing per D-05). Supports keyboard navigation with arrow keys.

use leptos::prelude::*;
use crate::client::store::TabId;

/// Tab bar component: 36px horizontal row with 4 tab buttons.
///
/// Reads `RwSignal<TabId>` from context. Clicking a tab or pressing
/// Enter/Space activates it. Left/Right arrow keys navigate between tabs.
#[component]
pub fn Tabs() -> impl IntoView {
    let active_tab = expect_context::<RwSignal<TabId>>();

    view! {
        <div
            class="h-[36px] bg-space-mid flex items-end border-b border-border-dim"
            role="tablist"
            aria-label="Workspace tabs"
        >
            {TabId::ALL.into_iter().map(|tab| {
                let is_active = move || active_tab.get() == tab;

                let on_click = move |_| {
                    active_tab.set(tab);
                };

                let on_keydown = move |ev: web_sys::KeyboardEvent| {
                    match ev.key().as_str() {
                        "Enter" | " " => {
                            ev.prevent_default();
                            active_tab.set(tab);
                        }
                        "ArrowRight" => {
                            ev.prevent_default();
                            let next_idx = (tab.index() + 1) % TabId::ALL.len();
                            active_tab.set(TabId::ALL[next_idx]);
                        }
                        "ArrowLeft" => {
                            ev.prevent_default();
                            let prev_idx = if tab.index() == 0 {
                                TabId::ALL.len() - 1
                            } else {
                                tab.index() - 1
                            };
                            active_tab.set(TabId::ALL[prev_idx]);
                        }
                        _ => {}
                    }
                };

                view! {
                    <button
                        class=move || {
                            if is_active() {
                                "px-4 py-2 text-[11px] font-semibold leading-snug text-text-bright border-b-2 border-accent-cyan transition-colors duration-150 bg-transparent cursor-pointer outline-none"
                            } else {
                                "px-4 py-2 text-[11px] font-semibold leading-snug text-text-muted hover:text-text-primary transition-colors duration-150 bg-transparent cursor-pointer outline-none border-b-2 border-transparent"
                            }
                        }
                        role="tab"
                        tabindex=move || if is_active() { "0" } else { "-1" }
                        aria-selected=move || if is_active() { "true" } else { "false" }
                        on:click=on_click
                        on:keydown=on_keydown
                    >
                        {tab.label()}
                    </button>
                }
            }).collect::<Vec<_>>()}
        </div>
    }
}
