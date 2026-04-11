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
    /// BFS-computed paths from open sorrys to mass gap targets.
    /// Each inner Vec is a path: [target, ..., sorry] (target-first order).
    /// Computed server-side per D-11; served via /api/graph for client overlay.
    #[serde(default)]
    pub critical_paths: Vec<Vec<String>>,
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
    /// Whether this node represents a Mathlib module (external dependency).
    /// Per D-05: direct imports only, visually muted in renderers.
    #[serde(default)]
    pub is_mathlib: bool,
    /// Full Mathlib module path (e.g., "Mathlib.Analysis.NormedSpace").
    /// Only set for Mathlib nodes (is_mathlib=true). Per D-06.
    #[serde(default)]
    pub mathlib_module: Option<String>,
    /// Name of the sorry'd definition that transitively poisons this node.
    /// Per D-14 / GRAPH-06: resolved via full transitive infection chains.
    #[serde(default)]
    pub contagion_source: Option<String>,
    /// How many downstream nodes this sorry'd def transitively poisons.
    /// Only set on sorry'd defs that are contagion roots. Per D-14.
    #[serde(default)]
    pub contagion_downstream_count: Option<usize>,
    /// Kolmogorov density in bits per line (file-level, assigned to all decls in file).
    /// Per PHYS-04 / D-07: computed via gzip compression, displayed as color gradient.
    #[serde(default)]
    pub density_bpl: Option<f64>,
    /// Indices into ExperimentalData entries for this node's source file.
    /// Per PHYS-01 / D-03: links graph nodes to experimental measurements.
    #[serde(default)]
    pub experimental_entries: Vec<usize>,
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
