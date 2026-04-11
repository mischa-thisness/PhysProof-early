//! Sortable, filterable sorry table component (C-02 from UI-SPEC).
//!
//! Per D-01: flat sortable table, one row per sorry, all entries in a single
//! scrollable table. Reads SorryDb from context and filter signals from
//! FilterChips. Supports sort-by-any-column (click header cycles asc/desc/default)
//! and row selection via SelectedItem.

use leptos::prelude::*;
use crate::data::sorry_db::{SorryDb, SorryEntry};
use crate::client::store::{
    SelectedItem, TabId,
    AgentTargetSorry, AgentSubTabSignal, ChatMessagesSignal,
};
use crate::data::agent_types::{AgentSubTab, ChatMessage, ChatRole};
use crate::client::components::dashboard::filter_chips::{
    StatusFilter, DifficultyFilter, ModuleFilter, BlockerFilter,
};

/// Sort column identifiers matching the table columns.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum SortColumn {
    Name,
    File,
    Status,
    Difficulty,
    Attempts,
    Strategy,
    Module,
    Blocker,
    Blocks,
    BlockedBy,
    ContagionDepth,
}

/// Sort direction with a three-state cycle: ascending -> descending -> default.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum SortDirection {
    Ascending,
    Descending,
    Default,
}

impl SortDirection {
    /// Cycle to the next direction.
    fn next(self) -> Self {
        match self {
            Self::Default => Self::Ascending,
            Self::Ascending => Self::Descending,
            Self::Descending => Self::Default,
        }
    }

    /// Unicode arrow indicator for active sort.
    fn arrow(self) -> &'static str {
        match self {
            Self::Ascending => " \u{2191}",
            Self::Descending => " \u{2193}",
            Self::Default => "",
        }
    }
}

/// The main sorry table component. Reads full SorryDb from context,
/// applies filter and sort state, renders a scrollable table with
/// status/difficulty badges and row selection.
///
/// Per UI-SPEC C-02: columns are name (30%), file (20%), status (12%),
/// difficulty (12%), attempts (8%), strategy (18%). Extended columns
/// (module, blocker, blocks, blocked-by, contagion depth) scroll horizontally.
#[component]
pub fn SorryTable() -> impl IntoView {
    let sorry_db = expect_context::<RwSignal<Option<SorryDb>>>();
    let selected_item = expect_context::<RwSignal<Option<SelectedItem>>>();
    let active_tab = expect_context::<RwSignal<TabId>>();
    let agent_target = expect_context::<AgentTargetSorry>().0;
    let agent_sub_tab = expect_context::<AgentSubTabSignal>().0;
    let messages_signal = expect_context::<ChatMessagesSignal>().0;

    // Filter signals from FilterChips (may not be provided if FilterChips is above us).
    let status_filter = use_context::<StatusFilter>()
        .map(|f| f.0)
        .unwrap_or_else(|| RwSignal::new(None));
    let difficulty_filter = use_context::<DifficultyFilter>()
        .map(|f| f.0)
        .unwrap_or_else(|| RwSignal::new(None));
    let module_filter = use_context::<ModuleFilter>()
        .map(|f| f.0)
        .unwrap_or_else(|| RwSignal::new(None));
    let blocker_filter = use_context::<BlockerFilter>()
        .map(|f| f.0)
        .unwrap_or_else(|| RwSignal::new(None));

    // Sort state: column + direction.
    let sort_column = RwSignal::new(SortColumn::Status);
    let sort_direction = RwSignal::new(SortDirection::Default);

    // Click handler for column headers: cycle direction, or reset if new column.
    let on_header_click = move |col: SortColumn| {
        move |_: web_sys::MouseEvent| {
            if sort_column.get() == col {
                sort_direction.set(sort_direction.get().next());
            } else {
                sort_column.set(col);
                sort_direction.set(SortDirection::Ascending);
            }
        }
    };

    // Compute filtered + sorted sorry entries as indices into the original Vec.
    let filtered_sorted = Memo::new(move |_| {
        let Some(db) = sorry_db.get() else {
            return Vec::new();
        };

        let sf = status_filter.get();
        let df = difficulty_filter.get();
        let mf = module_filter.get();
        let bf = blocker_filter.get();

        let mut indices: Vec<usize> = (0..db.sorrys.len())
            .filter(|&i| {
                let entry = &db.sorrys[i];

                // Status filter: match entry status, or "ready"/"blocked" derived
                if let Some(ref s) = sf {
                    let entry_status = effective_status(entry);
                    if entry_status != s.as_str() {
                        return false;
                    }
                }

                // Difficulty filter
                if let Some(ref d) = df {
                    if entry.difficulty.to_lowercase() != d.as_str() {
                        return false;
                    }
                }

                // Module filter: check if file path starts with module prefix
                if let Some(ref m) = mf {
                    if !entry.file.starts_with(m.as_str()) {
                        return false;
                    }
                }

                // Blocker filter: check if any tag matches
                if let Some(ref b) = bf {
                    let has_tag = entry.tags.iter().any(|t| t.to_lowercase() == b.as_str());
                    if !has_tag {
                        return false;
                    }
                }

                true
            })
            .collect();

        // Apply sort
        let col = sort_column.get();
        let dir = sort_direction.get();

        if dir != SortDirection::Default {
            indices.sort_by(|&a, &b| {
                let ea = &db.sorrys[a];
                let eb = &db.sorrys[b];
                let cmp = match col {
                    SortColumn::Name => ea.name.to_lowercase().cmp(&eb.name.to_lowercase()),
                    SortColumn::File => ea.file.to_lowercase().cmp(&eb.file.to_lowercase()),
                    SortColumn::Status => status_order(ea).cmp(&status_order(eb)),
                    SortColumn::Difficulty => difficulty_order(ea).cmp(&difficulty_order(eb)),
                    SortColumn::Attempts => ea.attempts.cmp(&eb.attempts),
                    SortColumn::Strategy => ea.strategy.to_lowercase().cmp(&eb.strategy.to_lowercase()),
                    SortColumn::Module => ea.file.to_lowercase().cmp(&eb.file.to_lowercase()),
                    SortColumn::Blocker => {
                        let ta = ea.tags.first().map(|s| s.as_str()).unwrap_or("");
                        let tb = eb.tags.first().map(|s| s.as_str()).unwrap_or("");
                        ta.cmp(tb)
                    }
                    SortColumn::Blocks => ea.blocks.len().cmp(&eb.blocks.len()),
                    SortColumn::BlockedBy => ea.blocked_by.len().cmp(&eb.blocked_by.len()),
                    SortColumn::ContagionDepth => {
                        // Contagion depth is not directly in SorryEntry; use blocks count as proxy
                        ea.blocks.len().cmp(&eb.blocks.len())
                    }
                };
                match dir {
                    SortDirection::Ascending => cmp,
                    SortDirection::Descending => cmp.reverse(),
                    SortDirection::Default => std::cmp::Ordering::Equal,
                }
            });
        }

        indices
    });

    view! {
        <div class="bg-space-void border border-border-dim rounded-sm overflow-hidden flex flex-col h-full">
            {move || {
                let db_opt = sorry_db.get();
                match db_opt {
                    None => view! {
                        <div class="flex flex-col items-center justify-center h-full p-4">
                            <h2 class="text-text-muted text-[16px] font-semibold leading-tight">
                                "No sorry database found"
                            </h2>
                            <p class="text-text-dim text-[13px] font-normal leading-normal mt-4 text-center max-w-[280px]">
                                "Run the sorry scanner to generate .sorry-db in your project root."
                            </p>
                        </div>
                    }.into_any(),
                    Some(db) => {
                        let db_for_rows = db.clone();
                        view! {
                            // Table header
                            <div class="bg-space-dark flex-shrink-0 overflow-x-auto" role="table">
                                <div class="flex min-w-[800px]" role="row">
                                    <HeaderCell
                                        label="Name" width="30%" column=SortColumn::Name
                                        current_col=sort_column current_dir=sort_direction
                                        on_click=on_header_click(SortColumn::Name)
                                    />
                                    <HeaderCell
                                        label="File" width="20%" column=SortColumn::File
                                        current_col=sort_column current_dir=sort_direction
                                        on_click=on_header_click(SortColumn::File)
                                    />
                                    <HeaderCell
                                        label="Status" width="12%" column=SortColumn::Status
                                        current_col=sort_column current_dir=sort_direction
                                        on_click=on_header_click(SortColumn::Status)
                                    />
                                    <HeaderCell
                                        label="Difficulty" width="12%" column=SortColumn::Difficulty
                                        current_col=sort_column current_dir=sort_direction
                                        on_click=on_header_click(SortColumn::Difficulty)
                                    />
                                    <HeaderCell
                                        label="Attempts" width="8%" column=SortColumn::Attempts
                                        current_col=sort_column current_dir=sort_direction
                                        on_click=on_header_click(SortColumn::Attempts)
                                    />
                                    <HeaderCell
                                        label="Strategy" width="18%" column=SortColumn::Strategy
                                        current_col=sort_column current_dir=sort_direction
                                        on_click=on_header_click(SortColumn::Strategy)
                                    />
                                </div>
                            </div>

                            // Table body (scrollable)
                            <div class="flex-1 overflow-y-auto overflow-x-auto">
                                {move || {
                                    let indices = filtered_sorted.get();
                                    if indices.is_empty() {
                                        view! {
                                            <div class="flex items-center justify-center p-8">
                                                <p class="text-text-muted text-[13px] font-normal leading-normal">
                                                    "No entries match the current filters"
                                                </p>
                                            </div>
                                        }.into_any()
                                    } else {
                                        view! {
                                            <div class="min-w-[800px]">
                                                {indices.into_iter().map(|idx| {
                                                    let entry = db_for_rows.sorrys[idx].clone();
                                                    let idx_click = idx;
                                                    let is_selected = move || {
                                                        matches!(selected_item.get(), Some(SelectedItem::Sorry(i)) if i == idx_click)
                                                    };
                                                    // Entry Point B: show gear icon for open/stuck sorrys
                                                    let entry_status = effective_status(&entry).to_string();
                                                    let show_agent_icon = entry_status == "open"
                                                        || entry_status == "stuck"
                                                        || entry_status == "ready";
                                                    let agent_sorry_name = entry.name.clone();
                                                    view! {
                                                        <div
                                                            class=move || {
                                                                if is_selected() {
                                                                    "flex px-4 py-2 border-t border-border-dim bg-space-light border-l-2 border-l-accent-cyan cursor-pointer"
                                                                } else {
                                                                    "flex px-4 py-2 border-t border-border-dim hover:bg-space-mid transition-colors duration-150 cursor-pointer"
                                                                }
                                                            }
                                                            on:click=move |_| {
                                                                selected_item.set(Some(SelectedItem::Sorry(idx_click)));
                                                            }
                                                            role="row"
                                                            aria-selected=move || is_selected()
                                                        >
                                                            // Name (28%)
                                                            <div class="w-[28%] flex-shrink-0 truncate text-[13px] font-normal leading-normal text-text-primary" role="cell">
                                                                {entry.name.clone()}
                                                            </div>
                                                            // File (20%)
                                                            <div class="w-[20%] flex-shrink-0 truncate text-[13px] font-normal leading-normal text-text-muted" role="cell">
                                                                {file_basename(&entry.file)}
                                                            </div>
                                                            // Status (12%)
                                                            <div class="w-[12%] flex-shrink-0" role="cell">
                                                                <StatusBadge status=effective_status(&entry).to_string() />
                                                            </div>
                                                            // Difficulty (12%)
                                                            <div class="w-[12%] flex-shrink-0" role="cell">
                                                                <DifficultyBadge difficulty=entry.difficulty.clone() />
                                                            </div>
                                                            // Attempts (8%)
                                                            <div class="w-[8%] flex-shrink-0 text-right text-[13px] font-normal leading-normal text-text-primary" role="cell">
                                                                {entry.attempts.to_string()}
                                                            </div>
                                                            // Strategy (16%)
                                                            <div class="w-[16%] flex-shrink-0 truncate text-[13px] font-normal leading-normal text-text-dim" role="cell">
                                                                {entry.strategy.clone()}
                                                            </div>
                                                            // Agent action (4%) -- gear icon for Entry Point B
                                                            <div class="w-[4%] flex-shrink-0 flex items-center justify-center" role="cell">
                                                                {if show_agent_icon {
                                                                    let click_name = agent_sorry_name.clone();
                                                                    Some(view! {
                                                                        <button
                                                                            class="text-[13px] text-text-dim hover:text-text-muted transition-colors duration-150 bg-transparent border-none cursor-pointer outline-none p-0"
                                                                            aria-label=format!("Start AI agent proof attempt for {}", click_name)
                                                                            title="Attempt proof with AI agent"
                                                                            on:click=move |ev: web_sys::MouseEvent| {
                                                                                ev.stop_propagation();
                                                                                let name = click_name.clone();
                                                                                // a. Switch to Agent tab
                                                                                active_tab.set(TabId::Agent);
                                                                                // b. Set AgentTargetSorry
                                                                                agent_target.set(Some(name.clone()));
                                                                                // c. Set AgentSubTabSignal to Chat
                                                                                agent_sub_tab.set(AgentSubTab::Chat);
                                                                                // d. Create a User ChatMessage with /prove
                                                                                let id = format!("msg-{}", js_sys::Date::now() as u64);
                                                                                let timestamp = {
                                                                                    let date = js_sys::Date::new_0();
                                                                                    format!("{:02}:{:02}", date.get_hours(), date.get_minutes())
                                                                                };
                                                                                let user_msg = ChatMessage {
                                                                                    id,
                                                                                    role: ChatRole::User,
                                                                                    content: format!("/prove {}", name),
                                                                                    timestamp,
                                                                                    sorry_name: Some(name),
                                                                                    tool_name: None,
                                                                                    tool_input: None,
                                                                                    tool_output: None,
                                                                                };
                                                                                // e. POST to /api/agent/prove handled by WS
                                                                                messages_signal.update(|msgs| msgs.push(user_msg));
                                                                            }
                                                                        >
                                                                            "\u{2699}"
                                                                        </button>
                                                                    })
                                                                } else {
                                                                    None
                                                                }}
                                                            </div>
                                                        </div>
                                                    }
                                                }).collect::<Vec<_>>()}
                                            </div>
                                        }.into_any()
                                    }
                                }}
                            </div>
                        }.into_any()
                    }
                }
            }}
        </div>
    }
}

/// A sortable column header cell.
///
/// Per UI-SPEC I-01: click cycles ascending -> descending -> default.
/// Active sort column: `text-text-bright` + Unicode arrow.
/// Inactive: `text-text-muted`, no arrow.
#[component]
fn HeaderCell(
    /// Column label text.
    #[prop(into)]
    label: String,
    /// CSS width (e.g., "30%").
    #[prop(into)]
    width: String,
    /// Which column this header represents.
    column: SortColumn,
    /// Current sort column signal.
    current_col: RwSignal<SortColumn>,
    /// Current sort direction signal.
    current_dir: RwSignal<SortDirection>,
    /// Click handler.
    on_click: impl Fn(web_sys::MouseEvent) + 'static,
) -> impl IntoView {
    let is_active = move || current_col.get() == column;
    let dir = move || {
        if is_active() {
            current_dir.get()
        } else {
            SortDirection::Default
        }
    };

    let aria_sort = move || match dir() {
        SortDirection::Ascending => "ascending",
        SortDirection::Descending => "descending",
        SortDirection::Default => "none",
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

/// Status badge with colored background per UI-SPEC C-02.
///
/// done: green, open: gray, ready: blue, stuck: yellow, blocked: red.
#[component]
fn StatusBadge(
    #[prop(into)]
    status: String,
) -> impl IntoView {
    let (text_class, bg_style) = match status.as_str() {
        "done" => ("text-status-proved", "background-color: rgba(34, 197, 94, 0.1);"),
        "ready" => ("text-status-ready", "background-color: rgba(59, 130, 246, 0.1);"),
        "stuck" => ("text-status-stuck", "background-color: rgba(234, 179, 8, 0.1);"),
        "blocked" => ("text-status-blocked", "background-color: rgba(239, 68, 68, 0.1);"),
        _ => ("text-status-sorry", "background-color: rgba(107, 114, 128, 0.1);"),
    };
    let display = capitalize_first(&status);

    view! {
        <span
            class=format!("px-2 py-0.5 rounded-sm text-[11px] font-semibold leading-snug inline-block {}", text_class)
            style=bg_style
        >
            {display}
        </span>
    }
}

/// Difficulty badge with text color only (no background) per UI-SPEC C-02.
///
/// trivial: green, easy: blue, medium: primary, hard: yellow, research: cyan.
#[component]
fn DifficultyBadge(
    #[prop(into)]
    difficulty: String,
) -> impl IntoView {
    let color_class = match difficulty.to_lowercase().as_str() {
        "trivial" => "text-status-proved",
        "easy" => "text-status-ready",
        "medium" => "text-text-primary",
        "hard" => "text-status-stuck",
        "research" => "text-accent-cyan",
        _ => "text-text-muted",
    };
    let display = capitalize_first(&difficulty);

    view! {
        <span class=format!("text-[11px] font-semibold leading-snug {}", color_class)>
            {display}
        </span>
    }
}

/// Determine the effective status of a sorry entry.
/// Status in .sorry-db is "done" | "open" | "stuck". We derive "ready" and "blocked"
/// from entry metadata: "ready" if open + not blocked_by anything, "blocked" if open +
/// has blocked_by entries.
fn effective_status(entry: &SorryEntry) -> &str {
    match entry.status.as_str() {
        "done" => "done",
        "stuck" => "stuck",
        "open" => {
            if !entry.blocked_by.is_empty() {
                "blocked"
            } else {
                // Check if entry has a "ready" tag or is unblocked
                "ready"
            }
        }
        other => other,
    }
}

/// Numeric order for status sorting (open/ready first, done last).
fn status_order(entry: &SorryEntry) -> u8 {
    match effective_status(entry) {
        "ready" => 0,
        "stuck" => 1,
        "blocked" => 2,
        "open" => 3,
        "done" => 4,
        _ => 5,
    }
}

/// Numeric order for difficulty sorting (research/hard first, trivial last).
fn difficulty_order(entry: &SorryEntry) -> u8 {
    match entry.difficulty.to_lowercase().as_str() {
        "research" => 0,
        "hard" => 1,
        "medium" => 2,
        "easy" => 3,
        "trivial" => 4,
        _ => 5,
    }
}

/// Extract the basename from a file path.
fn file_basename(path: &str) -> String {
    path.rsplit('/').next().unwrap_or(path).to_string()
}

/// Capitalize the first character of a string.
fn capitalize_first(s: &str) -> String {
    let mut chars = s.chars();
    match chars.next() {
        None => String::new(),
        Some(c) => c.to_uppercase().collect::<String>() + chars.as_str(),
    }
}
