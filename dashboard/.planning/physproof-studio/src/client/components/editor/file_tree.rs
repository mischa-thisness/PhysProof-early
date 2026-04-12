//! Dynamic file tree component fetched from GET /api/files.
//!
//! Renders the real project structure from the server. Files are clickable
//! to open in the Monaco editor. Directories expand/collapse.

use leptos::prelude::*;
use serde::Deserialize;
use wasm_bindgen::JsCast;
use crate::client::store::{EditorActiveFile, EditorOpenFiles, OpenFile, TabId};
use super::editor_island;

/// JSON shape from GET /api/files.
#[derive(Deserialize, Debug, Clone)]
pub struct ApiFileNode {
    pub name: String,
    pub path: String,
    #[serde(rename = "type")]
    pub node_type: String,
    #[serde(default)]
    pub children: Option<Vec<ApiFileNode>>,
}

/// Fetch file tree from server.
async fn fetch_file_tree() -> Result<Vec<ApiFileNode>, String> {
    let window = web_sys::window().ok_or("no window")?;
    let resp = wasm_bindgen_futures::JsFuture::from(
        window.fetch_with_str("/api/files"),
    ).await.map_err(|e| format!("fetch error: {:?}", e))?;

    let resp: web_sys::Response = resp.dyn_into()
        .map_err(|_| "not a Response")?;

    if !resp.ok() {
        return Err(format!("HTTP {}", resp.status()));
    }

    let text = wasm_bindgen_futures::JsFuture::from(
        resp.text().map_err(|e| format!("{:?}", e))?,
    ).await.map_err(|e| format!("{:?}", e))?;

    let json = text.as_string().ok_or("not a string")?;
    serde_json::from_str(&json).map_err(|e| format!("parse error: {}", e))
}

/// Fetch file content from GET /api/file?path=...
async fn fetch_file_content(path: &str) -> Result<String, String> {
    let window = web_sys::window().ok_or("no window")?;
    let encoded = js_sys::encode_uri_component(path);
    let url = format!("/api/file?path={}", String::from(encoded));
    let resp = wasm_bindgen_futures::JsFuture::from(
        window.fetch_with_str(&url),
    ).await.map_err(|e| format!("fetch error: {:?}", e))?;

    let resp: web_sys::Response = resp.dyn_into()
        .map_err(|_| "not a Response")?;

    if !resp.ok() {
        return Err(format!("HTTP {}", resp.status()));
    }

    let text = wasm_bindgen_futures::JsFuture::from(
        resp.text().map_err(|e| format!("{:?}", e))?,
    ).await.map_err(|e| format!("{:?}", e))?;

    text.as_string().ok_or("not a string".to_string())
}

/// Root file tree component.
#[component]
pub fn FileTree() -> impl IntoView {
    let tree_data = RwSignal::<Option<Vec<ApiFileNode>>>::new(None);

    wasm_bindgen_futures::spawn_local(async move {
        match fetch_file_tree().await {
            Ok(entries) => tree_data.set(Some(entries)),
            Err(e) => log::error!("Failed to load file tree: {}", e),
        }
    });

    view! {
        <div class="flex flex-col h-full overflow-y-auto" role="tree" aria-label="Project files">
            <div class="text-[11px] font-semibold leading-snug text-text-dim pl-4 py-2">
                "PROJECT FILES"
            </div>
            <div class="flex-1">
                {move || match tree_data.get() {
                    None => view! {
                        <div class="text-text-muted text-[11px] pl-4 py-2">"Loading..."</div>
                    }.into_any(),
                    Some(entries) if entries.is_empty() => view! {
                        <div class="text-text-muted text-[11px] pl-4 py-2">"No files found"</div>
                    }.into_any(),
                    Some(entries) => view! {
                        <div>
                            {entries.into_iter().map(|node| {
                                view! { <TreeNode node=node depth=0 /> }
                            }).collect::<Vec<_>>()}
                        </div>
                    }.into_any(),
                }}
            </div>
        </div>
    }
}

/// A single tree node — creates its own expand signal locally.
#[component]
fn TreeNode(node: ApiFileNode, depth: usize) -> impl IntoView {
    let padding_left = 16 + depth * 16;

    if node.node_type == "directory" {
        let expanded = RwSignal::new(depth == 0); // top-level expanded
        let children = node.children.unwrap_or_default();
        let name = node.name;

        view! {
            <div>
                <div
                    class="flex items-center h-[28px] cursor-pointer text-text-muted hover:bg-space-light transition-colors duration-150"
                    style=format!("padding-left: {}px;", padding_left)
                    on:click=move |_| expanded.update(|v| *v = !*v)
                >
                    <span class="text-[11px] mr-1 w-3 flex-shrink-0 text-center">
                        {move || if expanded.get() { "\u{25BE}" } else { "\u{25B8}" }}
                    </span>
                    <span class="text-[13px] font-semibold leading-normal truncate">{name}</span>
                </div>
                <Show when=move || expanded.get()>
                    <div>
                        {children.clone().into_iter().map(|child| {
                            view! { <TreeNode node=child depth=depth+1 /> }
                        }).collect::<Vec<_>>()}
                    </div>
                </Show>
            </div>
        }.into_any()
    } else {
        let active_file = expect_context::<EditorActiveFile>().0;
        let open_files = expect_context::<EditorOpenFiles>().0;
        let active_tab = expect_context::<RwSignal<TabId>>();
        let name = node.name.clone();
        let path = node.path.clone();
        let path_click = path.clone();
        let name_click = name.clone();
        let path_class = path.clone();

        let on_click = move |_| {
            let file_path = path_click.clone();
            let file_name = name_click.clone();

            // Switch to Editor tab
            active_tab.set(TabId::Editor);
            active_file.set(Some(file_path.clone()));

            open_files.update(|files| {
                if !files.iter().any(|f| f.path == file_path) {
                    files.push(OpenFile { path: file_path.clone(), modified: false });
                }
            });

            let fp = file_path.clone();
            wasm_bindgen_futures::spawn_local(async move {
                match fetch_file_content(&fp).await {
                    Ok(content) => { editor_island::open_file(&fp, &content).await; }
                    Err(e) => {
                        log::error!("Failed to load {}: {}", fp, e);
                        editor_island::open_file(&fp, &format!("-- Error loading file: {}", e)).await;
                    }
                }
            });
            let _ = file_name;
        };

        view! {
            <div
                class=move || {
                    if active_file.get().as_deref() == Some(&path_class) {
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
}
