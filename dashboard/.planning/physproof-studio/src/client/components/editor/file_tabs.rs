//! Horizontal tab bar for open files in the editor (per UI-SPEC Editor File Tabs).
//!
//! Shows a tab for each open file with active highlighting, modified indicator (*),
//! and close button. Height: 28px, max tab width 160px with truncation.

use leptos::prelude::*;
use crate::client::store::{EditorActiveFile, EditorOpenFiles};
use super::editor_island;

/// Horizontal tab bar showing all open files.
///
/// Per UI-SPEC: 28px height, active tab with cyan bottom border,
/// modified indicator (*), close button with accessible label.
#[component]
pub fn EditorFileTabs() -> impl IntoView {
    let active_file = expect_context::<EditorActiveFile>().0;
    let open_files = expect_context::<EditorOpenFiles>().0;

    view! {
        <div
            class="h-[28px] bg-space-mid flex items-stretch overflow-x-auto flex-shrink-0"
            style="scrollbar-width: none;"
            role="tablist"
            aria-label="Open files"
        >
            {move || {
                let files = open_files.get();
                files.into_iter().map(|file| {
                    let path = file.path.clone();
                    let modified = file.modified;
                    // Extract filename from path
                    let filename = path.rsplit('/').next().unwrap_or(&path).to_string();
                    let display_name = if modified {
                        format!("{}*", filename)
                    } else {
                        filename.clone()
                    };
                    let is_active = active_file.get().as_deref() == Some(path.as_str());

                    let path_click = path.clone();
                    let path_close = path.clone();
                    let filename_label = filename.clone();

                    let on_tab_click = move |_| {
                        let file_path = path_click.clone();
                        active_file.set(Some(file_path.clone()));
                        // Open file in JS editor
                        let fp = file_path.clone();
                        wasm_bindgen_futures::spawn_local(async move {
                            editor_island::open_file(&fp, "").await;
                        });
                    };

                    let on_close_click = move |ev: web_sys::MouseEvent| {
                        ev.stop_propagation(); // Prevent tab click from firing
                        let closing_path = path_close.clone();
                        open_files.update(|files| {
                            files.retain(|f| f.path != closing_path);
                        });
                        // If closing the active file, activate the next available tab
                        if active_file.get_untracked().as_deref() == Some(closing_path.as_str()) {
                            let remaining = open_files.get_untracked();
                            if let Some(next) = remaining.first() {
                                let next_path = next.path.clone();
                                active_file.set(Some(next_path.clone()));
                                wasm_bindgen_futures::spawn_local(async move {
                                    editor_island::open_file(&next_path, "").await;
                                });
                            } else {
                                active_file.set(None);
                            }
                        }
                    };

                    view! {
                        <div
                            class=if is_active {
                                "flex items-center px-2 py-1 max-w-[160px] cursor-pointer text-text-bright border-b-2 border-accent-cyan flex-shrink-0"
                            } else {
                                "flex items-center px-2 py-1 max-w-[160px] cursor-pointer text-text-muted hover:text-text-primary transition-colors duration-150 flex-shrink-0"
                            }
                            on:click=on_tab_click
                            role="tab"
                            aria-selected=is_active.to_string()
                        >
                            <span class="text-[11px] font-semibold leading-snug truncate">{display_name}</span>
                            <button
                                class="ml-1 text-text-dim hover:text-text-primary flex-shrink-0 w-4 h-4 flex items-center justify-center"
                                on:click=on_close_click
                                aria-label=format!("Close {}", filename_label)
                            >
                                <span class="text-[11px]">"x"</span>
                            </button>
                        </div>
                    }
                }).collect::<Vec<_>>()
            }}
        </div>
    }
}
