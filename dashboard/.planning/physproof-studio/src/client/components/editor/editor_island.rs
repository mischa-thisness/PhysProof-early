//! JS Island wrapper for the lean4monaco editor (Plan 05-02 Pattern).
//!
//! Leptos owns a container `<div>` via NodeRef. The lean4monaco JS engine
//! (editor-island.bundle.js) owns the Monaco editor rendering inside it.
//! Communication flows through 7 exported functions accessible on
//! `window.EditorIsland` (IIFE bundle with globalName).
//!
//! CRITICAL: `initEditor` takes only 2 arguments (editorContainer, wsUrl).
//! The JS `initEditor` function looks up the InfoView container internally
//! via `document.getElementById("infoview-container")`. This avoids passing
//! a NodeRef across the Leptos layout boundary (InfoViewIsland lives in the
//! right panel, EditorIsland lives in the main panel).

use leptos::prelude::*;
use wasm_bindgen::prelude::*;
use web_sys::HtmlDivElement;
use crate::client::store::{
    EditorActiveFile, EditorOpenFiles, EditorLspStatus,
    EditorCursorLine, EditorCursorColumn, EditorNavigationTarget,
};

// ===// wasm-bindgen extern declarations for lean4monaco IIFE bridge
// The JS bundle is loaded as `var EditorIsland = (()=>{...})()` via <script> tag.
// Functions are accessible as `window.EditorIsland.functionName`.

#[wasm_bindgen(js_namespace = EditorIsland)]
extern "C" {
    #[wasm_bindgen(js_name = initEditor)]
    async fn init_editor(editor_container: &HtmlDivElement, ws_url: &str);

    #[wasm_bindgen(js_name = openFile)]
    pub async fn open_file(path: &str, content: &str);

    #[wasm_bindgen(js_name = getContent)]
    fn get_content() -> String;

    #[wasm_bindgen(js_name = setCursorPosition)]
    fn set_cursor_position(line: u32, column: u32);

    #[wasm_bindgen(js_name = dispose)]
    fn dispose_editor();

    #[wasm_bindgen(js_name = registerCallbacks)]
    fn register_editor_callbacks(
        on_content_change: &js_sys::Function,
        on_cursor_change: &js_sys::Function,
        on_save: &js_sys::Function,
        on_diagnostics: &js_sys::Function,
    );

    #[wasm_bindgen(js_name = getEditorInstance)]
    fn get_editor_instance() -> JsValue;

    // Phase 6: Tactic search bridge functions
    #[wasm_bindgen(js_name = runTacticSearch)]
    pub async fn run_tactic_search(tactic_type: &str) -> JsValue;

    #[wasm_bindgen(js_name = cancelTacticSearch)]
    pub fn cancel_tactic_search();

    #[wasm_bindgen(js_name = previewTacticSuggestion)]
    pub async fn preview_tactic_suggestion(suggestion_text: &str) -> JsValue;

    #[wasm_bindgen(js_name = applyTacticSuggestion)]
    pub fn apply_tactic_suggestion(suggestion_text: &str);

    // Phase 6: Verification bridge functions
    #[wasm_bindgen(js_name = runVerificationCheck)]
    pub async fn run_verification_check(check_type: &str, statement_name: &str) -> JsValue;

    #[wasm_bindgen(js_name = getStatementAtCursor)]
    pub fn get_statement_at_cursor() -> String;

    // Phase 6: VS Code deep-link gutter bridge functions
    #[wasm_bindgen(js_name = getDeclarationLines)]
    pub fn get_declaration_lines() -> String;

    #[wasm_bindgen(js_name = addGutterDecorations)]
    pub fn add_gutter_decorations(lines_json: &str);

    #[wasm_bindgen(js_name = setupGutterClickHandler)]
    pub fn setup_gutter_click_handler(project_root: &str);

    #[wasm_bindgen(js_name = refreshGutterDecorations)]
    pub fn refresh_gutter_decorations();
}

/// JS Island component wrapping the lean4monaco editor renderer.
///
/// Initializes the Monaco editor with lean4monaco LSP integration,
/// registers callbacks for content changes, cursor movement, and save events.
/// Watches `EditorNavigationTarget` for cross-navigation from graph/sorry table.
#[component]
pub fn EditorIsland() -> impl IntoView {
    let editor_ref = NodeRef::<leptos::html::Div>::new();
    let active_file = expect_context::<EditorActiveFile>().0;
    let open_files = expect_context::<EditorOpenFiles>().0;
    let lsp_status = expect_context::<EditorLspStatus>().0;
    let cursor_line = expect_context::<EditorCursorLine>().0;
    let cursor_col = expect_context::<EditorCursorColumn>().0;
    let nav_target = expect_context::<EditorNavigationTarget>().0;
    let initialized = RwSignal::new(false);

    // Effect: initialize the editor when the container mounts
    Effect::new(move |_| {
        if initialized.get_untracked() {
            return;
        }
        if let Some(el) = editor_ref.get() {
            let div: &HtmlDivElement = &el;
            // WSS URL for LSP proxy (matching Plan 01 route /ws/lsp)
            let ws_url = "ws://localhost:8080/ws/lsp";

            // Spawn async initialization
            let div_clone = div.clone();
            wasm_bindgen_futures::spawn_local(async move {
                init_editor(&div_clone, ws_url).await;
            });

            // Register callbacks for Monaco events (JS -> Rust)
            let on_content_change = {
                let open_files = open_files;
                let active_file = active_file;
                Closure::wrap(Box::new(move |_content: String| {
                    // Mark active file as modified
                    if let Some(active_path) = active_file.get_untracked() {
                        open_files.update(|files| {
                            if let Some(f) = files.iter_mut().find(|f| f.path == active_path) {
                                f.modified = true;
                            }
                        });
                    }
                }) as Box<dyn Fn(String)>)
            };

            let on_cursor_change = {
                let cursor_line = cursor_line;
                let cursor_col = cursor_col;
                Closure::wrap(Box::new(move |line: u32, col: u32| {
                    cursor_line.set(line);
                    cursor_col.set(col);
                }) as Box<dyn Fn(u32, u32)>)
            };

            let on_save = {
                let open_files = open_files;
                Closure::wrap(Box::new(move |path: String, _content: String| {
                    // Mark file as no longer modified after auto-save
                    open_files.update(|files| {
                        if let Some(f) = files.iter_mut().find(|f| f.path == path) {
                            f.modified = false;
                        }
                    });
                }) as Box<dyn Fn(String, String)>)
            };

            let on_diagnostics = Closure::wrap(Box::new(move |_diagnostics: JsValue| {
                // Future use -- log diagnostics for now
                web_sys::console::log_1(&"Editor diagnostics received".into());
            }) as Box<dyn Fn(JsValue)>);

            register_editor_callbacks(
                on_content_change.as_ref().unchecked_ref(),
                on_cursor_change.as_ref().unchecked_ref(),
                on_save.as_ref().unchecked_ref(),
                on_diagnostics.as_ref().unchecked_ref(),
            );

            // Leak closures to prevent them from being dropped (they must live
            // for the lifetime of the editor, which is the entire app session).
            on_content_change.forget();
            on_cursor_change.forget();
            on_save.forget();
            on_diagnostics.forget();

            initialized.set(true);

            // Enable VS Code deep-link gutter icons (Phase 6 EDIT-06)
            setup_gutter_click_handler("/repo");
        }
    });

    // Effect: watch EditorNavigationTarget for cross-navigation (D-02)
    // When graph/sorry table sets a target, open the file and jump to the line.
    Effect::new(move |_| {
        let target = nav_target.get();
        if let Some((path, line)) = target {
            // Open the file and set cursor position
            let path_clone = path.clone();
            wasm_bindgen_futures::spawn_local(async move {
                // Open file with empty content (LSP will load it)
                open_file(&path_clone, "").await;
            });
            set_cursor_position(line, 0);
            // Reset navigation target to None
            nav_target.set(None);
        }
    });

    view! {
        <div
            node_ref=editor_ref
            class="flex-1 overflow-hidden"
            style="min-height: 0;"
        />
    }
}
