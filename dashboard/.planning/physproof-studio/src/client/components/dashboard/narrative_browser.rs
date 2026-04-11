//! Narrative browser component (C-02 from Phase 8 UI-SPEC).
//!
//! Two-pane layout: document list on the left (30%), rendered narrative on
//! the right (70%). Reads `NarrativeDocumentsSignal` from context. Uses
//! `narrative-island.js` via wasm-bindgen for KaTeX math + markdown rendering.
//!
//! Per D-04: NARRATIVE blocks use Lean4 doc comment syntax with markdown.
//! Per D-05: Appears as a Dashboard section, not a separate tab.

use leptos::prelude::*;
use wasm_bindgen::prelude::*;
use crate::client::store::NarrativeDocumentsSignal;
use crate::data::narrative::NarrativeDocument;

// ===// wasm-bindgen extern declarations for narrative-island.js interop

#[wasm_bindgen]
extern "C" {
    /// Render a narrative document with KaTeX math and markdown into a container.
    /// `references` is a JSON string of PaperReference[] array.
    #[wasm_bindgen(js_name = "renderNarrative")]
    fn render_narrative(container_id: &str, text: &str, references: &str);

    /// Clear a narrative container.
    #[wasm_bindgen(js_name = "clearNarrative")]
    fn clear_narrative(container_id: &str);
}

/// Container ID for the narrative rendering target.
const NARRATIVE_CONTAINER_ID: &str = "narrative-render-target";

/// Root Narrative Browser component. Two-pane layout with document list
/// and rendered narrative content.
///
/// Per UI-SPEC C-02: full-width dashboard section below ExperimentalPanel.
/// Default: first document selected.
#[component]
pub fn NarrativeBrowser() -> impl IntoView {
    let narratives = expect_context::<NarrativeDocumentsSignal>().0;
    let selected_index = RwSignal::new(Option::<usize>::Some(0));

    // Effect: when selected document changes, re-render via JS island
    Effect::new(move || {
        let sel = selected_index.get();
        let docs = narratives.get();

        match (sel, docs) {
            (Some(idx), Some(ref doc_list)) if idx < doc_list.len() => {
                let doc = &doc_list[idx];
                let refs_json = serde_json::to_string(&doc.references)
                    .unwrap_or_else(|_| "[]".to_string());
                render_narrative(NARRATIVE_CONTAINER_ID, &doc.narrative_text, &refs_json);
            }
            _ => {
                clear_narrative(NARRATIVE_CONTAINER_ID);
            }
        }
    });

    view! {
        <div class="bg-space-void border border-border-dim rounded-sm overflow-hidden">
            {move || {
                match narratives.get() {
                    None => view! {
                        <div class="flex flex-col items-center justify-center p-8">
                            <h2 class="text-text-muted text-[16px] font-semibold leading-tight">
                                "No proof narratives found"
                            </h2>
                            <p class="text-text-dim text-[13px] font-normal leading-normal mt-4 text-center max-w-[400px]">
                                "Add NARRATIVE blocks to Lean doc comments to create literate proof documents. Use /- NARRATIVE ... -/ syntax."
                            </p>
                        </div>
                    }.into_any(),
                    Some(docs) => {
                        let doc_count = docs.len();
                        let docs_for_list = docs.clone();
                        let docs_for_title = docs.clone();

                        view! {
                            // Section header
                            <div class="flex items-center justify-between px-4 py-3 border-b border-border-dim">
                                <h2 class="text-[16px] font-semibold leading-tight text-text-bright">
                                    "Proof Narratives"
                                </h2>
                                <span class="text-[11px] font-semibold text-text-muted">
                                    {format!("{} documents", doc_count)}
                                </span>
                            </div>

                            // Two-pane layout
                            <div class="flex" style="min-height: 300px; max-height: 500px;">
                                // Left pane: document card list (30%)
                                <div
                                    class="w-[30%] min-w-[200px] border-r border-border-dim overflow-y-auto"
                                    role="navigation"
                                    aria-label="Narrative document list"
                                >
                                    {docs_for_list.into_iter().enumerate().map(|(idx, doc)| {
                                        let title = extract_title(&doc);
                                        let subtitle = extract_module_path(&doc);
                                        let ref_count = doc.references.len();

                                        view! {
                                            <NarrativeCard
                                                idx=idx
                                                title=title
                                                subtitle=subtitle
                                                ref_count=ref_count
                                                selected_index=selected_index
                                            />
                                        }
                                    }).collect::<Vec<_>>()}
                                </div>

                                // Right pane: rendered narrative (70%)
                                <div class="flex-1 overflow-y-auto px-6 py-4">
                                    // Document title above rendered content
                                    {move || {
                                        let sel = selected_index.get();
                                        let docs = docs_for_title.clone();
                                        match sel {
                                            Some(idx) if idx < docs.len() => {
                                                let title = extract_title(&docs[idx]);
                                                Some(view! {
                                                    <h3 class="text-[16px] font-semibold text-text-bright mb-4">
                                                        {title}
                                                    </h3>
                                                })
                                            }
                                            _ => None,
                                        }
                                    }}

                                    // Container for JS island rendering
                                    <div id=NARRATIVE_CONTAINER_ID />
                                </div>
                            </div>
                        }.into_any()
                    }
                }
            }}
        </div>
    }
}

/// A single document card in the narrative list.
#[component]
fn NarrativeCard(
    idx: usize,
    #[prop(into)]
    title: String,
    #[prop(into)]
    subtitle: String,
    ref_count: usize,
    selected_index: RwSignal<Option<usize>>,
) -> impl IntoView {
    let is_selected = move || {
        matches!(selected_index.get(), Some(i) if i == idx)
    };

    view! {
        <div
            class=move || {
                if is_selected() {
                    "px-3 py-2 border-b border-border-dim cursor-pointer bg-space-light border-l-2 border-l-accent-cyan"
                } else {
                    "px-3 py-2 border-b border-border-dim cursor-pointer hover:bg-space-mid transition-colors duration-150"
                }
            }
            on:click=move |_| {
                selected_index.set(Some(idx));
            }
            aria-selected=move || is_selected()
        >
            // Card title (filename-derived)
            <div class="text-[13px] font-normal text-text-primary truncate">
                {title.clone()}
            </div>
            // Card subtitle (module path)
            <div class="text-[11px] font-semibold text-text-dim truncate">
                {subtitle.clone()}
            </div>
            // Reference count
            {if ref_count > 0 {
                Some(view! {
                    <div class="text-[11px] font-normal text-text-muted">
                        {format!("{} references", ref_count)}
                    </div>
                })
            } else {
                None
            }}
        </div>
    }
}

/// Extract a display title from a NarrativeDocument.
/// Uses the title field if non-empty, otherwise derives from filename.
fn extract_title(doc: &NarrativeDocument) -> String {
    if !doc.title.is_empty() {
        doc.title.clone()
    } else {
        // Derive from file path basename (strip .lean extension)
        doc.file.rsplit('/')
            .next()
            .unwrap_or(&doc.file)
            .strip_suffix(".lean")
            .unwrap_or(&doc.file)
            .to_string()
    }
}

/// Extract a module path from a NarrativeDocument file path.
/// Converts "PhysProof/Validation/WBosonTest.lean" to "PhysProof.Validation".
fn extract_module_path(doc: &NarrativeDocument) -> String {
    let path = doc.file.strip_suffix(".lean").unwrap_or(&doc.file);
    let parts: Vec<&str> = path.split('/').collect();
    if parts.len() > 1 {
        parts[..parts.len() - 1].join(".")
    } else {
        String::new()
    }
}
