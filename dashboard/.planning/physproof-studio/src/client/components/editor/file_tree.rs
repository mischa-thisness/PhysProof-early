//! Recursive file tree component for the editor sidebar (per UI-SPEC File Tree).
//!
//! Renders a hierarchical project structure with expand/collapse directories,
//! file selection highlighting, and keyboard navigation. Currently uses a
//! hardcoded tree structure representing the PhysProof project; dynamic loading
//! from the server API is a future enhancement.

use leptos::prelude::*;
use crate::client::store::{EditorActiveFile, EditorOpenFiles, OpenFile};
use super::editor_island;

/// Represents a node in the file tree.
#[derive(Debug, Clone)]
pub enum FileTreeEntry {
    File {
        name: String,
        path: String,
    },
    Directory {
        name: String,
        path: String,
        children: Vec<FileTreeEntry>,
        expanded: RwSignal<bool>,
    },
}

/// Build the hardcoded PhysProof project tree structure.
///
/// This will be replaced by dynamic loading from the server API in a future phase.
fn build_project_tree() -> Vec<FileTreeEntry> {
    vec![
        FileTreeEntry::Directory {
            name: "PhysProof".to_string(),
            path: "/project".to_string(),
            expanded: RwSignal::new(true),
            children: vec![
                FileTreeEntry::Directory {
                    name: "Lib".to_string(),
                    path: "/project/Lib".to_string(),
                    expanded: RwSignal::new(true),
                    children: vec![
                        FileTreeEntry::File {
                            name: "Spectral.lean".to_string(),
                            path: "/project/Lib/Spectral.lean".to_string(),
                        },
                        FileTreeEntry::File {
                            name: "PVMIntegration.lean".to_string(),
                            path: "/project/Lib/PVMIntegration.lean".to_string(),
                        },
                        FileTreeEntry::File {
                            name: "GapCorrectness.lean".to_string(),
                            path: "/project/Lib/GapCorrectness.lean".to_string(),
                        },
                        FileTreeEntry::File {
                            name: "ConstructorTheory.lean".to_string(),
                            path: "/project/Lib/ConstructorTheory.lean".to_string(),
                        },
                        FileTreeEntry::File {
                            name: "BekensteinBound.lean".to_string(),
                            path: "/project/Lib/BekensteinBound.lean".to_string(),
                        },
                        FileTreeEntry::File {
                            name: "ComputableAnalysis.lean".to_string(),
                            path: "/project/Lib/ComputableAnalysis.lean".to_string(),
                        },
                    ],
                },
                FileTreeEntry::File {
                    name: "lakefile.lean".to_string(),
                    path: "/project/lakefile.lean".to_string(),
                },
            ],
        },
    ]
}

/// Root file tree component for the editor sidebar.
///
/// Renders the section header and recursive tree structure.
/// Per UI-SPEC: 28px item height, chevron toggles, selected file highlighting,
/// 16px indentation per nesting level.
#[component]
pub fn FileTree() -> impl IntoView {
    let tree = build_project_tree();

    view! {
        <div class="flex flex-col h-full overflow-y-auto" role="tree" aria-label="Project files">
            // Section header
            <div class="text-[11px] font-semibold leading-snug text-text-dim pl-4 py-2">
                "PROJECT FILES"
            </div>
            // Tree items
            <div class="flex-1">
                {tree.into_iter().map(|entry| {
                    view! { <FileTreeItem entry=entry depth=0 /> }
                }).collect::<Vec<_>>()}
            </div>
        </div>
    }
}

/// Recursive tree item component for files and directories.
///
/// Directories render a chevron toggle and recursively render children.
/// Files are clickable to open in the editor.
#[component]
fn FileTreeItem(
    /// The file tree entry to render.
    entry: FileTreeEntry,
    /// Current nesting depth (0 = root level).
    depth: usize,
) -> impl IntoView {
    let active_file = expect_context::<EditorActiveFile>().0;
    let open_files = expect_context::<EditorOpenFiles>().0;
    let padding_left = 16 + depth * 16;

    match entry {
        FileTreeEntry::File { name, path } => {
            let path_click = path.clone();
            let name_click = name.clone();
            let path_class = path.clone();

            let on_click = move |_| {
                let file_path = path_click.clone();
                let file_name = name_click.clone();

                // Set as active file
                active_file.set(Some(file_path.clone()));

                // Add to open files if not already there
                open_files.update(|files| {
                    if !files.iter().any(|f| f.path == file_path) {
                        files.push(OpenFile {
                            path: file_path.clone(),
                            modified: false,
                        });
                    }
                });

                // Open file in JS editor
                let fp = file_path.clone();
                wasm_bindgen_futures::spawn_local(async move {
                    editor_island::open_file(&fp, "").await;
                });
                let _ = file_name; // used for future tab label
            };

            view! {
                <div
                    class=move || {
                        let is_active = active_file.get().as_deref() == Some(&path_class);
                        if is_active {
                            "flex items-center h-[28px] cursor-pointer bg-space-light text-text-bright hover:bg-space-light transition-colors duration-150"
                        } else {
                            "flex items-center h-[28px] cursor-pointer text-text-primary hover:bg-space-light transition-colors duration-150"
                        }
                    }
                    style=format!("padding-left: {}px;", padding_left)
                    on:click=on_click
                    role="treeitem"
                    tabindex="0"
                >
                    <span class="text-[13px] font-normal leading-normal truncate">{name}</span>
                </div>
            }.into_any()
        }
        FileTreeEntry::Directory { name, path: _, children, expanded } => {
            let on_toggle = move |_| {
                expanded.update(|v| *v = !*v);
            };

            view! {
                <div role="treeitem" aria-expanded=move || expanded.get().to_string()>
                    <div
                        class="flex items-center h-[28px] cursor-pointer text-text-muted hover:bg-space-light transition-colors duration-150"
                        style=format!("padding-left: {}px;", padding_left)
                        on:click=on_toggle
                    >
                        // Chevron: right-pointing when collapsed, down-pointing when expanded
                        <span class="text-[11px] mr-1 w-3 flex-shrink-0 text-center">
                            {move || if expanded.get() { "\u{25BE}" } else { "\u{25B8}" }}
                        </span>
                        <span class="text-[13px] font-semibold leading-normal truncate">{name}</span>
                    </div>
                    // Children (only rendered when expanded)
                    {move || {
                        if expanded.get() {
                            let items = children.clone();
                            let next_depth = depth + 1;
                            Some(view! {
                                <div role="group">
                                    {items.into_iter().map(|child| {
                                        view! { <FileTreeItem entry=child depth=next_depth /> }
                                    }).collect::<Vec<_>>()}
                                </div>
                            })
                        } else {
                            None
                        }
                    }}
                </div>
            }.into_any()
        }
    }
}
