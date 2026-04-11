//! Reactive application state using Leptos 0.8 signals.
//!
//! Uses individual `RwSignal`s via `provide_context` for fine-grained reactivity.
//! Per RESEARCH.md anti-pattern guidance: do NOT use a monolithic RwSignal.
//! Per D-05: no URL routing -- tab state is signal-driven.

use leptos::prelude::*;

/// Identifies which tab is active in the main workspace.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum TabId {
    Dashboard,
    Graph,
    Editor,
    Agent,
}

impl TabId {
    /// All tab variants in display order.
    pub const ALL: [TabId; 4] = [
        TabId::Dashboard,
        TabId::Graph,
        TabId::Editor,
        TabId::Agent,
    ];

    /// Display label for the tab bar.
    pub fn label(&self) -> &'static str {
        match self {
            TabId::Dashboard => "Dashboard",
            TabId::Graph => "Graph",
            TabId::Editor => "Editor",
            TabId::Agent => "Agent",
        }
    }

    /// Index in the ALL array (for keyboard navigation).
    pub fn index(&self) -> usize {
        match self {
            TabId::Dashboard => 0,
            TabId::Graph => 1,
            TabId::Editor => 2,
            TabId::Agent => 3,
        }
    }
}

/// UI state for the resizable panel layout.
#[derive(Debug, Clone)]
pub struct PanelState {
    pub sidebar_width: i32,
    pub right_panel_width: i32,
    pub bottom_panel_height: i32,
    pub sidebar_collapsed: bool,
    pub right_collapsed: bool,
    pub bottom_collapsed: bool,
    pub active_preset: String,
}

impl Default for PanelState {
    fn default() -> Self {
        Self {
            sidebar_width: crate::client::theme::SIDEBAR_DEFAULT_WIDTH,
            right_panel_width: crate::client::theme::RIGHT_PANEL_DEFAULT_WIDTH,
            bottom_panel_height: crate::client::theme::BOTTOM_PANEL_DEFAULT_HEIGHT,
            sidebar_collapsed: false,
            right_collapsed: false,
            bottom_collapsed: false,
            active_preset: "overview".to_string(),
        }
    }
}

/// WebSocket connection status to the Axum server.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum ConnectionStatus {
    Connected,
    Reconnecting,
    Disconnected,
}

/// Which panel currently has focus (receives keyboard events, bright border).
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum FocusedPanel {
    Sidebar,
    Main,
    Right,
    Bottom,
}

/// Which item is selected in the dashboard (sorry table, contagion list, audit finding, or graph node).
/// Per D-08: clicking a sorry shows attempt history in the right panel.
/// Per D-10: clicking a graph node shows dependency detail in the right panel.
#[derive(Debug, Clone, PartialEq)]
pub enum SelectedItem {
    Sorry(usize),           // index into SorryDb.sorrys
    Contagion(usize),       // index into ContagionDb.chains
    Audit(usize),           // index into AuditDb.findings
    GraphNode(String),      // fully qualified declaration name
    Experiment(usize),      // index into ExperimentalData.entries (Phase 8)
}

/// Build status from lake build streaming. Per D-13.
#[derive(Debug, Clone)]
pub struct BuildStatus {
    pub status: String,   // "running" | "success" | "failed"
    pub errors: u32,
    pub warnings: u32,
}

/// Phase 3 graph filter signal wrappers (newtype disambiguation for Leptos context).
/// Same pattern as Phase 2's filter_chips.rs StatusFilter/DifficultyFilter/etc.
#[derive(Debug, Clone)]
pub struct GraphSearchQuery(pub RwSignal<String>);

#[derive(Debug, Clone)]
pub struct GraphStatusFilter(pub RwSignal<Option<String>>);

#[derive(Debug, Clone)]
pub struct GraphTypeFilter(pub RwSignal<Option<String>>);

#[derive(Debug, Clone)]
pub struct GraphModuleFilter(pub RwSignal<Option<String>>);

/// Graph view mode: 2D (d3-dag Sugiyama) or 3D (3d-force-graph).
/// Per D-01: 2D is default; 3D for exploration/discovery.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum GraphViewMode {
    TwoD,
    ThreeD,
}

/// Phase 4 graph view and overlay signal wrappers (newtype disambiguation for Leptos context).
/// Each wraps a single RwSignal for fine-grained reactivity per RESEARCH.md anti-pattern guidance.

/// Which renderer is active: 2D d3-dag or 3D force-directed.
#[derive(Debug, Clone)]
pub struct GraphViewModeSignal(pub RwSignal<GraphViewMode>);

/// Whether Mathlib dependency nodes are visible in the graph.
/// Per D-07: hidden by default.
#[derive(Debug, Clone)]
pub struct MathlibVisibleSignal(pub RwSignal<bool>);

/// Whether critical path overlay is active (BFS paths from sorrys to mass gap targets).
/// Per D-09: off by default.
#[derive(Debug, Clone)]
pub struct CriticalPathVisibleSignal(pub RwSignal<bool>);

/// Currently highlighted contagion source node (None = no active contagion highlight).
/// Per D-13: click a sorry'd def to highlight its infection chain.
#[derive(Debug, Clone)]
pub struct ContagionHighlightSignal(pub RwSignal<Option<String>>);

/// Whether fly-through camera mode is active in 3D view.
/// Per D-03: hold Shift for WASD fly-through.
#[derive(Debug, Clone)]
pub struct FlyThroughActiveSignal(pub RwSignal<bool>);

// ===// Phase 5: Editor types and signal wrappers

/// Represents an open file in the editor tab bar.
#[derive(Debug, Clone)]
pub struct OpenFile {
    pub path: String,
    pub modified: bool,
}

/// LSP connection status (distinct from WebSocket ConnectionStatus).
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum LspStatus {
    Connecting,
    Connected,
    Disconnected,
    Restarting,
    Failed,
}

/// Newtype signal wrappers for Phase 5 editor state (same pattern as Phase 3/4 graph signals).
#[derive(Debug, Clone)]
pub struct EditorActiveFile(pub RwSignal<Option<String>>);

#[derive(Debug, Clone)]
pub struct EditorOpenFiles(pub RwSignal<Vec<OpenFile>>);

#[derive(Debug, Clone)]
pub struct EditorLspStatus(pub RwSignal<LspStatus>);

#[derive(Debug, Clone)]
pub struct EditorCursorLine(pub RwSignal<u32>);

#[derive(Debug, Clone)]
pub struct EditorCursorColumn(pub RwSignal<u32>);

#[derive(Debug, Clone)]
pub struct EditorNavigationTarget(pub RwSignal<Option<(String, u32)>>);

// ===// Phase 6: Tactic discovery types and signal wrappers

/// A single tactic suggestion from exact?/apply?/rw?.
#[derive(Debug, Clone)]
pub struct TacticSuggestion {
    pub text: String,
    pub source_line: u32,
}

/// Newtype signal wrappers for Phase 6 tactic search state.
#[derive(Debug, Clone)]
pub struct TacticSearchResults(pub RwSignal<Vec<TacticSuggestion>>);

#[derive(Debug, Clone)]
pub struct TacticSearchLoading(pub RwSignal<bool>);

#[derive(Debug, Clone)]
pub struct TacticSearchActive(pub RwSignal<Option<String>>);

#[derive(Debug, Clone)]
pub struct TacticPreviewIndex(pub RwSignal<Option<usize>>);

/// Goal state text captured from previewing a tactic suggestion (per D-02).
#[derive(Debug, Clone)]
pub struct TacticPreviewGoalState(pub RwSignal<Option<String>>);

// ===// Phase 7: Agent state signals

/// Agent connection/activity status signal.
#[derive(Debug, Clone)]
pub struct AgentStatusSignal(pub RwSignal<crate::data::agent_types::AgentStatus>);

/// All chat messages in current session.
#[derive(Debug, Clone)]
pub struct ChatMessagesSignal(pub RwSignal<Vec<crate::data::agent_types::ChatMessage>>);

/// Current Agent SDK session ID.
#[derive(Debug, Clone)]
pub struct AgentSessionId(pub RwSignal<Option<String>>);

/// Sorry name currently targeted for proof.
#[derive(Debug, Clone)]
pub struct AgentTargetSorry(pub RwSignal<Option<String>>);

/// Max retry attempts (D-07 default: 3).
#[derive(Debug, Clone)]
pub struct AgentRetryLimit(pub RwSignal<u32>);

/// Current retry count within a proof attempt.
#[derive(Debug, Clone)]
pub struct AgentCurrentRetry(pub RwSignal<u32>);

/// Sub-lemma decomposition tree for active proof attempt.
#[derive(Debug, Clone)]
pub struct AgentDecomposition(pub RwSignal<Option<crate::data::agent_types::DecompositionNode>>);

/// Which sub-tab is active in the agent panel (Chat or InfoView).
#[derive(Debug, Clone)]
pub struct AgentSubTabSignal(pub RwSignal<crate::data::agent_types::AgentSubTab>);

/// Name of the tool the agent is currently using.
#[derive(Debug, Clone)]
pub struct AgentToolName(pub RwSignal<Option<String>>);

/// File path the agent currently has locked for editing.
#[derive(Debug, Clone)]
pub struct AgentFileLocked(pub RwSignal<Option<String>>);

// ===// Phase 9: Project state and feature tier signals

/// Application-level project state for welcome screen -> loading -> main app transitions.
/// Per D-02: replaces instant dashboard render with project-aware state machine.
/// Per Pitfall 7 from RESEARCH.md: includes Loading state to prevent UI flicker.
#[derive(Debug, Clone, PartialEq)]
pub enum ProjectState {
    /// No project configured -- show welcome screen
    NoProject,
    /// Project selected, scanning in progress
    Loading { path: String, progress: String },
    /// Project loaded and ready -- show main dashboard
    Loaded { name: String, path: String },
}

#[derive(Debug, Clone)]
pub struct ProjectStateSignal(pub RwSignal<ProjectState>);

/// Feature tier for the current project (per D-06 degradation matrix).
#[derive(Debug, Clone)]
pub struct FeatureTierSignal(pub RwSignal<Option<crate::data::lake_project::FeatureTier>>);

/// LakeProject metadata for the current project.
#[derive(Debug, Clone)]
pub struct LakeProjectSignal(pub RwSignal<Option<crate::data::lake_project::LakeProject>>);

// ===// Phase 8: Experimental data, narrative, and density signal wrappers

/// Parsed experimental data from @experiment blocks in .lean files.
#[derive(Debug, Clone)]
pub struct ExperimentalDataSignal(pub RwSignal<Option<crate::data::experimental_data::ExperimentalData>>);

/// Parsed narrative documents from NARRATIVE/REFERENCES blocks in .lean files.
#[derive(Debug, Clone)]
pub struct NarrativeDocumentsSignal(pub RwSignal<Option<Vec<crate::data::narrative::NarrativeDocument>>>);

/// Kolmogorov density metrics computed via gzip compression per-file.
#[derive(Debug, Clone)]
pub struct DensityMetricsSignal(pub RwSignal<Option<crate::data::kolmogorov_density::DensityMetrics>>);

/// Whether the density color gradient overlay is active on graph nodes.
/// Per D-07: off by default.
#[derive(Debug, Clone)]
pub struct DensityOverlaySignal(pub RwSignal<bool>);

/// Whether numeric density badges (bits/line) are visible on graph nodes.
/// Per D-07: off by default, only available when density overlay is active.
#[derive(Debug, Clone)]
pub struct DensityBadgesSignal(pub RwSignal<bool>);

// ===// Phase 6: Statement verification types and signal wrappers

/// Result of a single verification check.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum CheckResult {
    Pass,
    Fail(String),
    Inconclusive(String),
    Running,
    NotStarted,
}

/// Scorecard for all 4 verification checks.
#[derive(Debug, Clone)]
pub struct VerificationScorecard {
    pub vacuity: CheckResult,
    pub circularity: CheckResult,
    pub type_constraint: CheckResult,
    pub counterexample: CheckResult,
}

impl Default for VerificationScorecard {
    fn default() -> Self {
        Self {
            vacuity: CheckResult::NotStarted,
            circularity: CheckResult::NotStarted,
            type_constraint: CheckResult::NotStarted,
            counterexample: CheckResult::NotStarted,
        }
    }
}

/// Newtype signal wrappers for Phase 6 verification state.
#[derive(Debug, Clone)]
pub struct VerificationResults(pub RwSignal<Option<VerificationScorecard>>);

#[derive(Debug, Clone)]
pub struct VerificationLoading(pub RwSignal<bool>);

#[derive(Debug, Clone)]
pub struct VerificationTarget(pub RwSignal<Option<String>>);

/// Provide all application state signals via Leptos context.
///
/// Call once at the root of the component tree (in `App`).
/// Components read signals with `use_context::<RwSignal<T>>()`.
pub fn provide_app_store() {
    // UI state
    provide_context(RwSignal::new(TabId::Dashboard));
    provide_context(RwSignal::new(PanelState::default()));
    provide_context(RwSignal::new(ConnectionStatus::Disconnected));
    provide_context(RwSignal::new(FocusedPanel::Main));

    // Data state -- legacy stats signals (backward compat with status bar)
    provide_context(RwSignal::new(Option::<crate::data::sorry_db::SorryStats>::None));
    provide_context(RwSignal::new(Option::<crate::data::contagion_db::ContagionStats>::None));
    provide_context(RwSignal::new(0u32)); // files_parsed count
    provide_context(RwSignal::new(String::new())); // last_updated timestamp

    // Full DB data for Phase 2 dashboard components
    provide_context(RwSignal::new(Option::<crate::data::sorry_db::SorryDb>::None));
    provide_context(RwSignal::new(Option::<crate::data::contagion_db::ContagionDb>::None));
    provide_context(RwSignal::new(Option::<crate::data::audit_db::AuditDb>::None));
    provide_context(RwSignal::new(Option::<crate::data::proof_metrics_db::ProofMetrics>::None));

    // UI state for Phase 2 dashboard
    provide_context(RwSignal::new(Option::<SelectedItem>::None));
    provide_context(RwSignal::new(Vec::<String>::new()));          // Build output lines (raw ANSI)
    provide_context(RwSignal::new(Option::<BuildStatus>::None));   // Build error/warning counts

    // Phase 3: Graph data and filter state
    provide_context(RwSignal::new(Option::<crate::data::graph_data::DependencyGraph>::None));
    provide_context(GraphSearchQuery(RwSignal::new(String::new())));
    provide_context(GraphStatusFilter(RwSignal::new(None)));
    provide_context(GraphTypeFilter(RwSignal::new(None)));
    provide_context(GraphModuleFilter(RwSignal::new(None)));

    // Phase 4: Graph view mode and overlay signals
    provide_context(GraphViewModeSignal(RwSignal::new(GraphViewMode::TwoD)));
    provide_context(MathlibVisibleSignal(RwSignal::new(false)));
    provide_context(CriticalPathVisibleSignal(RwSignal::new(false)));
    provide_context(ContagionHighlightSignal(RwSignal::new(None)));
    provide_context(FlyThroughActiveSignal(RwSignal::new(false)));

    // Phase 5: Editor state signals
    provide_context(EditorActiveFile(RwSignal::new(None)));
    provide_context(EditorOpenFiles(RwSignal::new(vec![])));
    provide_context(EditorLspStatus(RwSignal::new(LspStatus::Connecting)));
    provide_context(EditorCursorLine(RwSignal::new(1)));
    provide_context(EditorCursorColumn(RwSignal::new(1)));
    provide_context(EditorNavigationTarget(RwSignal::new(None)));

    // Phase 6: Tactic search state
    provide_context(TacticSearchResults(RwSignal::new(vec![])));
    provide_context(TacticSearchLoading(RwSignal::new(false)));
    provide_context(TacticSearchActive(RwSignal::new(None)));
    provide_context(TacticPreviewIndex(RwSignal::new(None)));
    provide_context(TacticPreviewGoalState(RwSignal::new(None)));

    // Phase 6: Verification state
    provide_context(VerificationResults(RwSignal::new(None)));
    provide_context(VerificationLoading(RwSignal::new(false)));
    provide_context(VerificationTarget(RwSignal::new(None)));

    // Phase 7: Agent signals
    provide_context(AgentStatusSignal(RwSignal::new(crate::data::agent_types::AgentStatus::Idle)));
    provide_context(ChatMessagesSignal(RwSignal::new(vec![])));
    provide_context(AgentSessionId(RwSignal::new(None)));
    provide_context(AgentTargetSorry(RwSignal::new(None)));
    provide_context(AgentRetryLimit(RwSignal::new(3)));  // D-07 default
    provide_context(AgentCurrentRetry(RwSignal::new(0)));
    provide_context(AgentDecomposition(RwSignal::new(None)));
    provide_context(AgentSubTabSignal(RwSignal::new(crate::data::agent_types::AgentSubTab::Chat)));
    provide_context(AgentToolName(RwSignal::new(None)));
    provide_context(AgentFileLocked(RwSignal::new(None)));

    // Phase 8: Experimental data, narrative, and density signals
    provide_context(ExperimentalDataSignal(RwSignal::new(None)));
    provide_context(NarrativeDocumentsSignal(RwSignal::new(None)));
    provide_context(DensityMetricsSignal(RwSignal::new(None)));
    provide_context(DensityOverlaySignal(RwSignal::new(false)));
    provide_context(DensityBadgesSignal(RwSignal::new(false)));

    // Phase 9: Project state
    provide_context(ProjectStateSignal(RwSignal::new(ProjectState::NoProject)));
    provide_context(FeatureTierSignal(RwSignal::new(None)));
    provide_context(LakeProjectSignal(RwSignal::new(None)));
}
