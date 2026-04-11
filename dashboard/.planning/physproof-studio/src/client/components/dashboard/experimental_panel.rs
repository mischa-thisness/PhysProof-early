//! Experimental data panel component (C-01 from Phase 8 UI-SPEC).
//!
//! Displays all experimental measurements parsed from `@experiment` blocks
//! in Lean source files. Shows PASS/FAIL badges, measurement values with
//! uncertainty, DOI/arXiv citation links, and visual uncertainty bars.
//!
//! Reads `ExperimentalDataSignal` from context (provided by Plan 01 store.rs).
//! Row selection updates `SelectedItem::Experiment(usize)`.

use leptos::prelude::*;
use crate::client::store::{ExperimentalDataSignal, SelectedItem};
use crate::data::experimental_data::ExperimentEntry;

/// Sort column identifiers for the experimental data table.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
enum ExpSortColumn {
    Status,
    Name,
    Value,
    Unit,
    TheoryBound,
    Source,
    Citation,
}

/// Sort direction with a three-state cycle: ascending -> descending -> default.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
enum ExpSortDirection {
    Ascending,
    Descending,
    Default,
}

impl ExpSortDirection {
    fn next(self) -> Self {
        match self {
            Self::Default => Self::Ascending,
            Self::Ascending => Self::Descending,
            Self::Descending => Self::Default,
        }
    }

    fn arrow(self) -> &'static str {
        match self {
            Self::Ascending => " \u{2191}",
            Self::Descending => " \u{2193}",
            Self::Default => "",
        }
    }
}

/// Root Experimental Data panel. Composes section header, summary stats,
/// and measurement table with sorting, badges, and citation links.
///
/// Per UI-SPEC C-01: full-width dashboard section below ChartGrid.
/// Default sort: FAIL first, then PASS, then PENDING (per I-01).
#[component]
pub fn ExperimentalPanel() -> impl IntoView {
    let experimental = expect_context::<ExperimentalDataSignal>().0;
    let selected_item = expect_context::<RwSignal<Option<SelectedItem>>>();

    let sort_column = RwSignal::new(ExpSortColumn::Status);
    let sort_direction = RwSignal::new(ExpSortDirection::Default);

    let on_header_click = move |col: ExpSortColumn| {
        move |_: web_sys::MouseEvent| {
            if sort_column.get() == col {
                sort_direction.set(sort_direction.get().next());
            } else {
                sort_column.set(col);
                sort_direction.set(ExpSortDirection::Ascending);
            }
        }
    };

    // Compute sorted indices into the entries array
    let sorted_indices = Memo::new(move |_| {
        let Some(data) = experimental.get() else {
            return Vec::new();
        };

        let mut indices: Vec<usize> = (0..data.entries.len()).collect();

        let col = sort_column.get();
        let dir = sort_direction.get();

        // Default sort: FAIL first, then PASS, then PENDING
        if dir == ExpSortDirection::Default {
            indices.sort_by(|&a, &b| {
                let ea = &data.entries[a];
                let eb = &data.entries[b];
                pass_order(ea).cmp(&pass_order(eb))
            });
        } else {
            indices.sort_by(|&a, &b| {
                let ea = &data.entries[a];
                let eb = &data.entries[b];
                let cmp = match col {
                    ExpSortColumn::Status => pass_order(ea).cmp(&pass_order(eb)),
                    ExpSortColumn::Name => ea.display_name.to_lowercase().cmp(&eb.display_name.to_lowercase()),
                    ExpSortColumn::Value => ea.value.partial_cmp(&eb.value).unwrap_or(std::cmp::Ordering::Equal),
                    ExpSortColumn::Unit => ea.unit.to_lowercase().cmp(&eb.unit.to_lowercase()),
                    ExpSortColumn::TheoryBound => ea.theory_bound_name.to_lowercase().cmp(&eb.theory_bound_name.to_lowercase()),
                    ExpSortColumn::Source => {
                        let sa = format!("{} {}", ea.lab, ea.year);
                        let sb = format!("{} {}", eb.lab, eb.year);
                        sa.cmp(&sb)
                    }
                    ExpSortColumn::Citation => ea.doi.cmp(&eb.doi),
                };
                match dir {
                    ExpSortDirection::Ascending => cmp,
                    ExpSortDirection::Descending => cmp.reverse(),
                    ExpSortDirection::Default => std::cmp::Ordering::Equal,
                }
            });
        }

        indices
    });

    view! {
        <div class="bg-space-void border border-border-dim rounded-sm overflow-hidden">
            {move || {
                match experimental.get() {
                    None => view! {
                        <div class="flex flex-col items-center justify-center p-8">
                            <h2 class="text-text-muted text-[16px] font-semibold leading-tight">
                                "No experimental data found"
                            </h2>
                            <p class="text-text-dim text-[13px] font-normal leading-normal mt-4 text-center max-w-[400px]">
                                "Add @experiment blocks to Lean source files to link theorems to real measurements. See PhysProof/Validation/WBosonTest.lean for format."
                            </p>
                        </div>
                    }.into_any(),
                    Some(data) => {
                        let data_for_rows = data.clone();
                        let pass_count = data.pass_count;
                        let fail_count = data.fail_count;
                        let total_count = data.total_count;

                        view! {
                            // Section header
                            <div class="flex items-center justify-between px-4 py-3 border-b border-border-dim">
                                <h2 class="text-[16px] font-semibold leading-tight text-text-bright">
                                    "Experimental Data"
                                </h2>
                                <span class="text-[11px] font-semibold text-text-dim">
                                    "PDG 2024 / CODATA 2018"
                                </span>
                            </div>

                            // Summary strip with 3 stat cards
                            <div class="flex gap-4 px-4 py-3" aria-live="polite">
                                <div class="flex-1 bg-space-dark border border-border-dim rounded-sm px-3 py-2">
                                    <div class="text-[16px] font-semibold text-status-proved">
                                        {pass_count.to_string()}
                                    </div>
                                    <div class="text-[11px] font-semibold text-text-muted">
                                        "Verified"
                                    </div>
                                </div>
                                <div class="flex-1 bg-space-dark border border-border-dim rounded-sm px-3 py-2">
                                    <div class="text-[16px] font-semibold text-status-blocked">
                                        {fail_count.to_string()}
                                    </div>
                                    <div class="text-[11px] font-semibold text-text-muted">
                                        "Discrepant"
                                    </div>
                                </div>
                                <div class="flex-1 bg-space-dark border border-border-dim rounded-sm px-3 py-2">
                                    <div class="text-[16px] font-semibold text-text-bright">
                                        {total_count.to_string()}
                                    </div>
                                    <div class="text-[11px] font-semibold text-text-muted">
                                        "Measurements"
                                    </div>
                                </div>
                            </div>

                            // Table container
                            <div class="overflow-hidden" role="table">
                                // Header row
                                <div class="bg-space-dark flex min-w-[700px]" role="row">
                                    <ExpHeaderCell
                                        label="Status" width="8%"
                                        column=ExpSortColumn::Status
                                        current_col=sort_column current_dir=sort_direction
                                        on_click=on_header_click(ExpSortColumn::Status)
                                    />
                                    <ExpHeaderCell
                                        label="Name" width="22%"
                                        column=ExpSortColumn::Name
                                        current_col=sort_column current_dir=sort_direction
                                        on_click=on_header_click(ExpSortColumn::Name)
                                    />
                                    <ExpHeaderCell
                                        label="Value" width="15%"
                                        column=ExpSortColumn::Value
                                        current_col=sort_column current_dir=sort_direction
                                        on_click=on_header_click(ExpSortColumn::Value)
                                    />
                                    <ExpHeaderCell
                                        label="Unit" width="8%"
                                        column=ExpSortColumn::Unit
                                        current_col=sort_column current_dir=sort_direction
                                        on_click=on_header_click(ExpSortColumn::Unit)
                                    />
                                    <ExpHeaderCell
                                        label="Theory Bound" width="15%"
                                        column=ExpSortColumn::TheoryBound
                                        current_col=sort_column current_dir=sort_direction
                                        on_click=on_header_click(ExpSortColumn::TheoryBound)
                                    />
                                    <ExpHeaderCell
                                        label="Source" width="12%"
                                        column=ExpSortColumn::Source
                                        current_col=sort_column current_dir=sort_direction
                                        on_click=on_header_click(ExpSortColumn::Source)
                                    />
                                    <ExpHeaderCell
                                        label="Citation" width="12%"
                                        column=ExpSortColumn::Citation
                                        current_col=sort_column current_dir=sort_direction
                                        on_click=on_header_click(ExpSortColumn::Citation)
                                    />
                                    <div
                                        class="flex-shrink-0 px-4 py-2 text-[11px] font-semibold leading-snug text-text-muted"
                                        style="width: 8%"
                                        role="columnheader"
                                    >
                                        "Uncertainty"
                                    </div>
                                </div>

                                // Table body (scrollable)
                                <div class="overflow-y-auto max-h-[320px]">
                                    {move || {
                                        let indices = sorted_indices.get();
                                        if indices.is_empty() {
                                            view! {
                                                <div class="flex items-center justify-center p-8">
                                                    <p class="text-text-muted text-[13px] font-normal leading-normal">
                                                        "No measurements available"
                                                    </p>
                                                </div>
                                            }.into_any()
                                        } else {
                                            view! {
                                                <div class="min-w-[700px]">
                                                    {indices.into_iter().map(|idx| {
                                                        let entry = data_for_rows.entries[idx].clone();
                                                        view! {
                                                            <ExperimentRow
                                                                entry=entry
                                                                idx=idx
                                                                selected_item=selected_item
                                                            />
                                                        }
                                                    }).collect::<Vec<_>>()}
                                                </div>
                                            }.into_any()
                                        }
                                    }}
                                </div>
                            </div>
                        }.into_any()
                    }
                }
            }}
        </div>
    }
}

/// A single row in the experimental data table.
/// Takes the selected_item signal directly so closures capture only Copy types.
#[component]
fn ExperimentRow(
    entry: ExperimentEntry,
    idx: usize,
    selected_item: RwSignal<Option<SelectedItem>>,
) -> impl IntoView {
    let is_selected = move || {
        matches!(selected_item.get(), Some(SelectedItem::Experiment(i)) if i == idx)
    };
    let on_click = move |_: web_sys::MouseEvent| {
        selected_item.set(Some(SelectedItem::Experiment(idx)));
    };
    // Format value with uncertainty
    let value_str = format!("{}", entry.value);
    let uncertainty_str = format!("+/- {}", entry.uncertainty);

    // Compute uncertainty bar width: (2 * uncertainty / value) * 60, min 2px
    let bar_width = if entry.value > 0.0 && entry.uncertainty > 0.0 {
        let w = (2.0 * entry.uncertainty / entry.value) * 60.0;
        if w < 2.0 { 2.0 } else { w.min(60.0) }
    } else {
        0.0
    };
    let bar_style = format!("width: {}px;", bar_width);

    // Citation display
    let doi = entry.doi.clone();
    let doi_display = if !doi.is_empty() {
        format!("doi:{}", doi)
    } else {
        String::new()
    };
    let doi_href = if !doi.is_empty() {
        format!("https://doi.org/{}", doi)
    } else {
        String::new()
    };

    // Check if reference is arXiv
    let reference = entry.reference.clone();
    let is_arxiv = reference.contains("arxiv") || reference.contains("arXiv");
    let arxiv_display = if is_arxiv {
        // Extract arXiv ID from reference string
        let id = reference.split("arxiv.org/abs/")
            .nth(1)
            .or_else(|| reference.split("arXiv:")
                .nth(1))
            .unwrap_or(&reference);
        format!("arXiv:{}", id)
    } else {
        String::new()
    };
    let arxiv_href = if is_arxiv {
        let id = reference.split("arxiv.org/abs/")
            .nth(1)
            .or_else(|| reference.split("arXiv:")
                .nth(1))
            .unwrap_or(&reference);
        format!("https://arxiv.org/abs/{}", id)
    } else {
        String::new()
    };

    // Source display
    let source_str = format!("{} {}", entry.lab, entry.year);

    // Badge
    let (badge_text, badge_text_class, badge_bg) = if entry.pass {
        ("PASS", "text-status-proved", "background-color: rgba(34, 197, 94, 0.1);")
    } else {
        ("FAIL", "text-status-blocked", "background-color: rgba(239, 68, 68, 0.1);")
    };

    view! {
        <div
            class=move || {
                if is_selected() {
                    "flex px-4 py-2 border-t border-border-dim bg-space-light border-l-2 border-l-accent-cyan cursor-pointer"
                } else {
                    "flex px-4 py-2 border-t border-border-dim hover:bg-space-mid transition-colors duration-150 cursor-pointer"
                }
            }
            on:click=on_click
            role="row"
            aria-selected=move || is_selected()
        >
            // Status (8%)
            <div class="w-[8%] flex-shrink-0" role="cell">
                <span
                    class=format!("px-2 py-0.5 rounded-sm text-[11px] font-semibold leading-snug inline-block {}", badge_text_class)
                    style=badge_bg
                >
                    {badge_text}
                </span>
            </div>

            // Name (22%)
            <div class="w-[22%] flex-shrink-0 truncate text-[13px] font-normal leading-normal text-text-primary" role="cell">
                {entry.display_name.clone()}
            </div>

            // Value (15%)
            <div class="w-[15%] flex-shrink-0" role="cell">
                <span class="text-[13px] font-normal text-text-primary">{value_str}</span>
                <span class="text-[11px] font-normal text-text-muted ml-1">{uncertainty_str}</span>
            </div>

            // Unit (8%)
            <div class="w-[8%] flex-shrink-0 text-[11px] font-normal text-text-dim" role="cell">
                {entry.unit.clone()}
            </div>

            // Theory Bound (15%)
            <div class="w-[15%] flex-shrink-0 truncate text-[13px] font-normal text-text-muted font-mono" role="cell">
                {entry.theory_bound_name.clone()}
            </div>

            // Source (12%)
            <div class="w-[12%] flex-shrink-0 truncate text-[13px] font-normal text-text-muted" role="cell">
                {source_str}
            </div>

            // Citation (12%)
            <div class="w-[12%] flex-shrink-0" role="cell">
                {if !doi_display.is_empty() {
                    Some(view! {
                        <a
                            href=doi_href.clone()
                            target="_blank"
                            rel="noopener noreferrer"
                            class="text-[13px] text-accent-cyan hover:underline"
                            aria-label=format!("Open {} in new tab", doi_display)
                        >
                            {doi_display.clone()}
                        </a>
                    })
                } else {
                    None
                }}
                {if !arxiv_display.is_empty() {
                    Some(view! {
                        <a
                            href=arxiv_href.clone()
                            target="_blank"
                            rel="noopener noreferrer"
                            class="text-[13px] text-accent-cyan hover:underline ml-1"
                            aria-label=format!("Open {} in new tab", arxiv_display)
                        >
                            {arxiv_display.clone()}
                        </a>
                    })
                } else {
                    None
                }}
            </div>

            // Uncertainty bar (8%)
            <div class="w-[8%] flex-shrink-0 flex items-center" role="cell">
                <div class="h-1 bg-border-dim rounded-full relative" style="width: 60px;">
                    {if bar_width > 0.0 {
                        Some(view! {
                            <div
                                class="h-1 bg-accent-cyan rounded-full absolute"
                                style=bar_style
                            />
                        })
                    } else {
                        None
                    }}
                </div>
            </div>
        </div>
    }
}

/// A sortable column header cell for the experimental table.
#[component]
fn ExpHeaderCell(
    #[prop(into)]
    label: String,
    #[prop(into)]
    width: String,
    column: ExpSortColumn,
    current_col: RwSignal<ExpSortColumn>,
    current_dir: RwSignal<ExpSortDirection>,
    on_click: impl Fn(web_sys::MouseEvent) + 'static,
) -> impl IntoView {
    let is_active = move || current_col.get() == column;
    let dir = move || {
        if is_active() {
            current_dir.get()
        } else {
            ExpSortDirection::Default
        }
    };

    let aria_sort = move || match dir() {
        ExpSortDirection::Ascending => "ascending",
        ExpSortDirection::Descending => "descending",
        ExpSortDirection::Default => "none",
    };

    view! {
        <div
            class=move || {
                let color = if is_active() { "text-text-bright" } else { "text-text-muted" };
                format!(
                    "flex-shrink-0 px-4 py-2 text-[11px] font-semibold leading-snug cursor-pointer select-none {}",
                    color
                )
            }
            style=format!("width: {}", width)
            on:click=on_click
            role="columnheader"
            aria-sort=aria_sort
        >
            {label.clone()}
            {move || dir().arrow()}
        </div>
    }
}

/// Numeric order for pass/fail sorting (FAIL first, PASS second).
fn pass_order(entry: &ExperimentEntry) -> u8 {
    if entry.pass { 1 } else { 0 }
}
