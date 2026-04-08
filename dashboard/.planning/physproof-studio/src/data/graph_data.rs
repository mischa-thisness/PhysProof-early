//! Data model for the dependency graph visualization.
//!
//! Provides the core types that flow from server (graph_builder.rs scans .lean
//! files and merges with sorry-db/contagion-db) to client (rendered as 2D DAG
//! or 3D force-directed graph).
//!
//! Per UI-SPEC data model: GraphNode carries 5-state proof status (proved/sorry/
//! ready/blocked/stuck) derived from the sorry-db 3-state model (done/open/stuck).

use serde::{Deserialize, Serialize};

/// The complete dependency graph for a Lean4 project.
///
/// Contains all declaration-level nodes and file-level import edges.
/// Served via `GET /api/graph` and pushed via WebSocket on file changes.
#[derive(Serialize, Deserialize, Debug, Clone)]
pub struct DependencyGraph {
    pub nodes: Vec<GraphNode>,
    pub edges: Vec<GraphEdge>,
}

/// A single declaration in the dependency graph.
///
/// Each node represents a Lean4 declaration (theorem, def, lemma, instance, axiom)
/// with its proof status derived from the sorry-db.
#[derive(Serialize, Deserialize, Debug, Clone)]
pub struct GraphNode {
    /// Fully qualified Lean4 name (e.g., "PhysProof.YangMills.massGap_equivalence").
    pub name: String,
    /// Source file path relative to project root.
    pub file: String,
    /// Declaration kind: "theorem" | "lemma" | "def" | "instance" | "axiom" | "structure" | "opaque".
    pub kind: String,
    /// 5-state proof status: "proved" | "sorry" | "ready" | "blocked" | "stuck".
    pub status: String,
    /// Difficulty rating from sorry-db (if available).
    pub difficulty: Option<String>,
    /// Type signature of the declaration (if extracted).
    pub type_signature: Option<String>,
    /// Number of other nodes that depend on this one (computed from edges).
    pub dependent_count: usize,
    /// Tags from sorry-db (e.g., "mathlib-blocker", "false-statement").
    pub tags: Vec<String>,
}

/// A directed edge in the dependency graph.
///
/// Represents a file-level import dependency: declarations in the target file
/// depend on declarations in the source file. Per RESEARCH.md Open Question 3,
/// these are file-level granularity in Phase 3; true declaration-level edges
/// are deferred to Phase 4 (GRAPH-04).
#[derive(Serialize, Deserialize, Debug, Clone)]
pub struct GraphEdge {
    /// Name of the dependency (declaration being imported/used).
    pub source: String,
    /// Name of the dependent (declaration that imports/uses the source).
    pub target: String,
}
