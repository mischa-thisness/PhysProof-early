//! Shared agent types for PhysProof Studio.
//!
//! Defines all types used by both server (Axum proxy) and client (Leptos UI)
//! for agent communication. Matches the UI-SPEC data types section and
//! RESEARCH.md Pattern 3 exactly.
//!
//! Per D-08: SorryDossier includes full context injection fields --
//! attempt history, failed strategies, dependency chain, contagion,
//! blocker classification, and tags.

use serde::{Deserialize, Serialize};

/// Agent connection/activity status.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Serialize, Deserialize)]
pub enum AgentStatus {
    Idle,
    Connecting,
    Thinking,
    UsingTool,
    Complete,
    Error,
}

/// Which sub-tab is active in the right panel agent mode.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum AgentSubTab {
    Chat,
    InfoView,
}

/// Chat message sender role.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Serialize, Deserialize)]
pub enum ChatRole {
    User,
    Agent,
    System,
    ToolCall,
    ToolResult,
}

/// A single chat message in the agent panel.
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct ChatMessage {
    pub id: String,
    pub role: ChatRole,
    pub content: String,
    pub timestamp: String,
    pub sorry_name: Option<String>,
    pub tool_name: Option<String>,
    pub tool_input: Option<String>,
    pub tool_output: Option<String>,
}

/// A node in the sub-lemma decomposition tree.
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct DecompositionNode {
    pub name: String,
    pub status: DecompositionStatus,
    pub children: Vec<DecompositionNode>,
}

/// Status of a sub-lemma in the decomposition tree.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Serialize, Deserialize)]
pub enum DecompositionStatus {
    Open,
    InProgress,
    Proved,
    Failed,
}

/// Request to start a proof attempt. Sent from browser to Axum server.
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct ProveRequest {
    pub sorry_name: String,
    pub max_retries: Option<u32>,
}

/// Request to explain a theorem. Sent from browser to Axum server.
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct ExplainRequest {
    pub sorry_name: String,
}

/// Request to decompose a sorry into sub-lemmas.
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct DecomposeRequest {
    pub sorry_name: String,
}

/// Sorry dossier assembled from sorry-db and contagion-db.
/// Full automatic context injection per D-08.
///
/// Fields mirror the TypeScript `SorryDossier` interface in the agent sidecar
/// (docker/agent-sidecar/tools/sorry-dossier.ts) and the RESEARCH.md format
/// (lines 422-459).
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct SorryDossier {
    pub name: String,
    pub file: String,
    pub line: u32,
    pub kind: String,
    pub status: String,
    pub difficulty: String,
    pub blocker_classification: Option<String>,
    pub description: String,
    pub strategy: String,
    pub sorry_count: u32,
    pub estimated_lines: String,
    pub blocked_by: Vec<String>,
    pub blocks: Vec<String>,
    pub contagion_severity: Option<String>,
    pub downstream_poisoned: u32,
    pub attempt_history: Vec<DossierAttempt>,
    pub known_dead_ends: Vec<String>,
    pub tags: Vec<String>,
}

/// A single attempt in the sorry dossier.
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct DossierAttempt {
    pub session: u32,
    pub strategy: String,
    pub result: String,
    pub reason: String,
}
