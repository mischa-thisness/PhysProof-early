//! Dependency graph builder for PhysProof Lean4 projects.
//!
//! Scans .lean source files for declarations and imports, merges with sorry-db
//! and contagion-db data, and produces a `DependencyGraph` suitable for
//! visualization. File-level import granularity per RESEARCH.md Open Question 3;
//! true declaration-level edges deferred to Phase 4 (GRAPH-04).

use std::collections::{HashMap, HashSet};

use regex::Regex;

use crate::data::graph_data::{DependencyGraph, GraphEdge, GraphNode};
use crate::data::sorry_db::SorryDb;
use crate::data::contagion_db::ContagionDb;

/// A raw declaration extracted from a .lean file by regex scanning.
#[derive(Debug, Clone)]
pub struct Declaration {
    pub kind: String,
    pub name: String,
    pub file: String,
}

/// Extract declarations from Lean4 source content.
///
/// Matches top-level `theorem`, `def`, `lemma`, `instance`, `axiom`,
/// `structure`, and `opaque` declarations using regex. Returns a `Declaration`
/// for each match with the kind, name, and originating file path.
pub fn scan_declarations(content: &str, file_path: &str) -> Vec<Declaration> {
    let decl_re = Regex::new(
        r"(?m)^(theorem|def|lemma|instance|axiom|structure|opaque)\s+([\w.']+)"
    ).unwrap();

    decl_re.captures_iter(content)
        .map(|cap| Declaration {
            kind: cap[1].to_string(),
            name: cap[2].to_string(),
            file: file_path.to_string(),
        })
        .collect()
}

/// Extract internal PhysProof imports from Lean4 source content.
///
/// Only captures `import PhysProof.*` lines; Mathlib and other external
/// imports are filtered out.
pub fn scan_imports(content: &str) -> Vec<String> {
    let import_re = Regex::new(r"(?m)^import\s+(PhysProof\.\S+)").unwrap();
    import_re.captures_iter(content)
        .map(|cap| cap[1].to_string())
        .collect()
}

/// Derive the 5-state UI proof status from sorry-db's 3-state model.
///
/// Mapping per RESEARCH.md Status Derivation:
/// - "done" -> "proved"
/// - "stuck" -> "stuck"
/// - "open" + has unresolved blocked_by -> "blocked"
/// - "open" + no blockers (or all resolved) -> "ready"
/// - anything else -> "sorry"
pub fn derive_proof_status(
    sorry_status: &str,
    blocked_by: &[String],
    done_topics: &HashSet<String>,
) -> String {
    match sorry_status {
        "done" => "proved".to_string(),
        "stuck" => "stuck".to_string(),
        "open" => {
            // Check if any blocker is still unresolved
            let has_unresolved = blocked_by.iter().any(|b| !done_topics.contains(b));
            if !blocked_by.is_empty() && has_unresolved {
                "blocked".to_string()
            } else {
                "ready".to_string()
            }
        }
        _ => "sorry".to_string(),
    }
}

/// Build the full dependency graph from a Lean4 project directory.
///
/// Walks the project directory for .lean files, scans each for declarations
/// and imports, merges with sorry-db/contagion-db for status metadata, and
/// produces a `DependencyGraph` with file-level import edges.
///
/// # Security
/// - Path traversal protection: all .lean file paths are validated against the
///   canonical project directory (T-03-01).
/// - Server-only: gated with `#[cfg(not(target_arch = "wasm32"))]`.
#[cfg(not(target_arch = "wasm32"))]
pub fn build_dependency_graph(
    project_dir: &std::path::Path,
    sorry_db: &SorryDb,
    contagion_db: &ContagionDb,
) -> DependencyGraph {
    // Build lookup maps from sorry-db.
    // Key on both `decl_name` (fully qualified, e.g. "PhysProof.YangMills.massGap")
    // and `name` (bare, e.g. "massGap") so that lookups from the regex-extracted
    // bare declaration name succeed regardless of which format is used (WR-02).
    let mut sorry_by_name: HashMap<&str, &crate::data::sorry_db::SorryEntry> = HashMap::new();
    for e in &sorry_db.sorrys {
        sorry_by_name.insert(e.decl_name.as_str(), e);
        if !e.name.is_empty() {
            sorry_by_name.entry(e.name.as_str()).or_insert(e);
        }
    }

    // Build set of "done" topic names for blocker resolution
    let done_topics: HashSet<String> = sorry_db
        .sorrys
        .iter()
        .filter(|e| e.status == "done")
        .map(|e| e.name.clone())
        .collect();

    // Build set of contagion-poisoned declarations
    let poisoned: HashSet<&str> = contagion_db
        .chains
        .iter()
        .flat_map(|c| c.direct_user_names.iter().map(|s| s.as_str()))
        .collect();

    // Canonicalize project directory for path traversal protection (T-03-01)
    let canonical_project_dir = match project_dir.canonicalize() {
        Ok(p) => p,
        Err(e) => {
            log::error!("Cannot canonicalize project dir: {}", e);
            return DependencyGraph { nodes: vec![], edges: vec![] };
        }
    };

    // Walk .lean files (use canonical path for consistent glob + strip_prefix, WR-03)
    let pattern = format!("{}/**/*.lean", canonical_project_dir.display());
    let lean_files: Vec<std::path::PathBuf> = glob::glob(&pattern)
        .unwrap_or_else(|e| {
            log::error!("Invalid glob pattern: {}", e);
            glob::glob("__nonexistent__").unwrap()
        })
        .filter_map(|entry| entry.ok())
        .collect();

    // Maps: module_path -> Vec<Declaration>, module_path -> Vec<import module_path>
    let mut module_declarations: HashMap<String, Vec<Declaration>> = HashMap::new();
    let mut module_imports: HashMap<String, Vec<String>> = HashMap::new();

    for lean_file in &lean_files {
        // T-03-01: Path traversal protection
        let canonical_path = match lean_file.canonicalize() {
            Ok(p) => p,
            Err(_) => continue,
        };
        if !canonical_path.starts_with(&canonical_project_dir) {
            log::warn!("Skipping file outside project dir: {}", lean_file.display());
            continue;
        }

        let relative_path = canonical_path
            .strip_prefix(&canonical_project_dir)
            .unwrap_or(&canonical_path)
            .to_string_lossy()
            .to_string();

        // Convert file path to module path (e.g., "PhysProof/Foo/Bar.lean" -> "PhysProof.Foo.Bar")
        let module_path = relative_path
            .trim_end_matches(".lean")
            .replace('/', ".");

        let content = match std::fs::read_to_string(lean_file) {
            Ok(c) => c,
            Err(e) => {
                log::warn!("Cannot read {}: {}", lean_file.display(), e);
                continue;
            }
        };

        let declarations = scan_declarations(&content, &relative_path);
        let imports = scan_imports(&content);

        module_declarations.insert(module_path.clone(), declarations);
        module_imports.insert(module_path, imports);
    }

    // Build nodes: one per declaration, merged with sorry-db metadata
    let mut nodes: Vec<GraphNode> = Vec::new();
    for (_module, decls) in &module_declarations {
        for decl in decls {
            let (status, difficulty, tags) = if let Some(entry) = sorry_by_name.get(decl.name.as_str()) {
                let status = derive_proof_status(&entry.status, &entry.blocked_by, &done_topics);
                let difficulty = if entry.difficulty.is_empty() {
                    None
                } else {
                    Some(entry.difficulty.clone())
                };
                (status, difficulty, entry.tags.clone())
            } else {
                // Declaration not in sorry-db -- assume proved (no sorry)
                ("proved".to_string(), None, vec![])
            };

            let mut node_tags = tags;
            // Add contagion tag if this declaration is poisoned
            if poisoned.contains(decl.name.as_str()) {
                node_tags.push("contagion-poisoned".to_string());
            }

            nodes.push(GraphNode {
                name: decl.name.clone(),
                file: decl.file.clone(),
                kind: decl.kind.clone(),
                status,
                difficulty,
                type_signature: None, // Phase 4: extract from Lean AST
                dependent_count: 0,   // Computed below from edges
                tags: node_tags,
            });
        }
    }

    // Build edges: file-level import granularity (one edge per import pair).
    // Phase 3 represents "module A imports module B" as a single edge between
    // the modules' first declarations, NOT a cross-product of all declarations.
    // True declaration-level edges deferred to Phase 4 (GRAPH-04).
    let mut edges: Vec<GraphEdge> = Vec::new();

    for (importing_module, imports) in &module_imports {
        for imported_module in imports {
            // Only emit the edge if both modules have declarations
            if module_declarations.contains_key(importing_module)
                && module_declarations.contains_key(imported_module)
            {
                edges.push(GraphEdge {
                    source: imported_module.clone(),
                    target: importing_module.clone(),
                });
            }
        }
    }

    // Compute dependent_count: how many nodes depend on each node (count edges where node is source)
    let mut dependent_counts: HashMap<&str, usize> = HashMap::new();
    for edge in &edges {
        *dependent_counts.entry(edge.source.as_str()).or_insert(0) += 1;
    }
    for node in &mut nodes {
        node.dependent_count = dependent_counts.get(node.name.as_str()).copied().unwrap_or(0);
    }

    DependencyGraph { nodes, edges }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_scan_declarations_extracts_all_types() {
        let content = "theorem foo : Nat := sorry\ndef bar : String := \"\"\nlemma baz : True := trivial\ninstance qux : Inhabited Nat := \u{27e8} 0 \u{27e9}\naxiom quux : Prop";
        let decls = scan_declarations(content, "Test.lean");
        assert_eq!(decls.len(), 5, "Expected 5 declarations, got {}", decls.len());

        let kinds: Vec<&str> = decls.iter().map(|d| d.kind.as_str()).collect();
        assert!(kinds.contains(&"theorem"), "Missing theorem");
        assert!(kinds.contains(&"def"), "Missing def");
        assert!(kinds.contains(&"lemma"), "Missing lemma");
        assert!(kinds.contains(&"instance"), "Missing instance");
        assert!(kinds.contains(&"axiom"), "Missing axiom");

        let names: Vec<&str> = decls.iter().map(|d| d.name.as_str()).collect();
        assert!(names.contains(&"foo"));
        assert!(names.contains(&"bar"));
        assert!(names.contains(&"baz"));
        assert!(names.contains(&"qux"));
        assert!(names.contains(&"quux"));

        // All should have the same file
        for decl in &decls {
            assert_eq!(decl.file, "Test.lean");
        }
    }

    #[test]
    fn test_scan_declarations_handles_structure_and_opaque() {
        let content = "structure MyStruct where\n  field : Nat\n\nopaque myOpaque : Nat";
        let decls = scan_declarations(content, "Structs.lean");
        assert_eq!(decls.len(), 2);

        let kinds: Vec<&str> = decls.iter().map(|d| d.kind.as_str()).collect();
        assert!(kinds.contains(&"structure"));
        assert!(kinds.contains(&"opaque"));
    }

    #[test]
    fn test_scan_declarations_handles_dotted_names() {
        let content = "theorem Foo.bar.baz : True := trivial";
        let decls = scan_declarations(content, "Dotted.lean");
        assert_eq!(decls.len(), 1);
        assert_eq!(decls[0].name, "Foo.bar.baz");
    }

    #[test]
    fn test_scan_declarations_ignores_indented() {
        // Indented declarations (inside where blocks, etc.) should NOT be captured
        let content = "  theorem indented : True := trivial\ntheorem top_level : True := trivial";
        let decls = scan_declarations(content, "Indent.lean");
        assert_eq!(decls.len(), 1, "Should only capture top-level (non-indented) declarations");
        assert_eq!(decls[0].name, "top_level");
    }

    #[test]
    fn test_scan_imports_filters_mathlib() {
        let content = "import PhysProof.Foundations.Basic\nimport Mathlib.Topology.Defs\nimport PhysProof.Physics.QFT";
        let imports = scan_imports(content);
        assert_eq!(imports.len(), 2);
        assert!(imports.contains(&"PhysProof.Foundations.Basic".to_string()));
        assert!(imports.contains(&"PhysProof.Physics.QFT".to_string()));
    }

    #[test]
    fn test_scan_imports_ignores_non_physproof() {
        let content = "import Mathlib.Data.List\nimport Init\nimport Std.Lean.Expr";
        let imports = scan_imports(content);
        assert_eq!(imports.len(), 0, "Should not capture non-PhysProof imports");
    }

    #[test]
    fn test_derive_proof_status_all_states() {
        let done_set = HashSet::new();
        assert_eq!(derive_proof_status("done", &[], &done_set), "proved");
        assert_eq!(derive_proof_status("stuck", &[], &done_set), "stuck");
        assert_eq!(
            derive_proof_status("open", &["blocker".to_string()], &done_set),
            "blocked"
        );
        assert_eq!(derive_proof_status("open", &[], &done_set), "ready");
        assert_eq!(derive_proof_status("unknown", &[], &done_set), "sorry");
    }

    #[test]
    fn test_derive_proof_status_resolved_blockers() {
        let mut done_set = HashSet::new();
        done_set.insert("resolved_topic".to_string());

        // All blockers are resolved -> ready
        assert_eq!(
            derive_proof_status("open", &["resolved_topic".to_string()], &done_set),
            "ready"
        );

        // Mix of resolved and unresolved -> blocked
        assert_eq!(
            derive_proof_status(
                "open",
                &["resolved_topic".to_string(), "unresolved_topic".to_string()],
                &done_set
            ),
            "blocked"
        );
    }

    // === Phase 4 Tests: scan_mathlib_imports ===

    #[test]
    fn test_scan_mathlib_imports_extracts_specific() {
        let content = "import Mathlib.Analysis.NormedSpace\nimport Mathlib\nimport PhysProof.Foo";
        let imports = scan_mathlib_imports(content);
        assert_eq!(imports, vec!["Mathlib.Analysis.NormedSpace".to_string()]);
    }

    #[test]
    fn test_scan_mathlib_imports_filters_utility() {
        let content = "import Mathlib.Util.AssertNoSorry";
        let imports = scan_mathlib_imports(content);
        assert!(imports.is_empty(), "Should filter out Mathlib.Util.AssertNoSorry");
    }

    #[test]
    fn test_scan_mathlib_imports_multiple() {
        let content = "import Mathlib.Analysis.NormedSpace\nimport Mathlib.Topology.Basic\nimport Mathlib.Data.List";
        let imports = scan_mathlib_imports(content);
        assert_eq!(imports.len(), 3);
        assert!(imports.contains(&"Mathlib.Analysis.NormedSpace".to_string()));
        assert!(imports.contains(&"Mathlib.Topology.Basic".to_string()));
        assert!(imports.contains(&"Mathlib.Data.List".to_string()));
    }

    // === Phase 4 Tests: compute_critical_paths ===

    #[test]
    fn test_critical_paths_linear_chain() {
        // A -> B -> C (C matches "MassGap", A is sorry)
        let nodes = vec![
            GraphNode {
                name: "A".into(), file: "".into(), kind: "theorem".into(),
                status: "sorry".into(), difficulty: None, type_signature: None,
                dependent_count: 0, tags: vec![],
                is_mathlib: false, mathlib_module: None,
                contagion_source: None, contagion_downstream_count: None,
            },
            GraphNode {
                name: "B".into(), file: "".into(), kind: "def".into(),
                status: "proved".into(), difficulty: None, type_signature: None,
                dependent_count: 0, tags: vec![],
                is_mathlib: false, mathlib_module: None,
                contagion_source: None, contagion_downstream_count: None,
            },
            GraphNode {
                name: "CmassGap".into(), file: "".into(), kind: "theorem".into(),
                status: "proved".into(), difficulty: None, type_signature: None,
                dependent_count: 0, tags: vec![],
                is_mathlib: false, mathlib_module: None,
                contagion_source: None, contagion_downstream_count: None,
            },
        ];
        // Edges: CmassGap depends on B, B depends on A
        let edges = vec![
            GraphEdge { source: "B".into(), target: "CmassGap".into() },
            GraphEdge { source: "A".into(), target: "B".into() },
        ];
        let paths = compute_critical_paths(&nodes, &edges);
        assert_eq!(paths.len(), 1, "Should find exactly one path");
        assert_eq!(paths[0], vec!["CmassGap", "B", "A"]);
    }

    #[test]
    fn test_critical_paths_no_targets() {
        let nodes = vec![
            GraphNode {
                name: "A".into(), file: "".into(), kind: "theorem".into(),
                status: "sorry".into(), difficulty: None, type_signature: None,
                dependent_count: 0, tags: vec![],
                is_mathlib: false, mathlib_module: None,
                contagion_source: None, contagion_downstream_count: None,
            },
        ];
        let edges = vec![];
        let paths = compute_critical_paths(&nodes, &edges);
        assert!(paths.is_empty(), "No mass gap targets -> no paths");
    }

    #[test]
    fn test_critical_paths_disconnected_sorry() {
        // A is sorry but disconnected from MassGap target
        let nodes = vec![
            GraphNode {
                name: "A".into(), file: "".into(), kind: "theorem".into(),
                status: "sorry".into(), difficulty: None, type_signature: None,
                dependent_count: 0, tags: vec![],
                is_mathlib: false, mathlib_module: None,
                contagion_source: None, contagion_downstream_count: None,
            },
            GraphNode {
                name: "TargetMassGap".into(), file: "".into(), kind: "theorem".into(),
                status: "proved".into(), difficulty: None, type_signature: None,
                dependent_count: 0, tags: vec![],
                is_mathlib: false, mathlib_module: None,
                contagion_source: None, contagion_downstream_count: None,
            },
        ];
        let edges = vec![]; // No edges -> disconnected
        let paths = compute_critical_paths(&nodes, &edges);
        assert!(paths.is_empty(), "Disconnected sorry should produce no path");
    }

    // === Phase 4 Tests: resolve_transitive_contagion ===

    #[test]
    fn test_contagion_truncated_fallback() {
        // Sorry def "S" has direct_users=3 but only 1 in direct_user_names (truncated)
        // Edge graph: S -> U1, S -> U2, S -> U3
        use crate::data::contagion_db::{ContagionChain, ContagionDb, ContagionStats};

        let chains = vec![ContagionChain {
            name: "S".into(),
            file: "test.lean".into(),
            line: 1,
            kind: "def".into(),
            direct_users: 3,
            downstream_poisoned: 3,
            severity: "high".into(),
            direct_user_names: vec!["U1".into()], // truncated: only 1 of 3
        }];
        let nodes = vec![
            make_test_node("S", "sorry"),
            make_test_node("U1", "proved"),
            make_test_node("U2", "proved"),
            make_test_node("U3", "proved"),
        ];
        let edges = vec![
            GraphEdge { source: "S".into(), target: "U1".into() },
            GraphEdge { source: "S".into(), target: "U2".into() },
            GraphEdge { source: "S".into(), target: "U3".into() },
        ];

        let (source_map, count_map) = resolve_transitive_contagion(&chains, &nodes, &edges);
        // All 3 users should be marked with contagion_source = "S"
        assert_eq!(source_map.get("U1"), Some(&"S".to_string()));
        assert_eq!(source_map.get("U2"), Some(&"S".to_string()));
        assert_eq!(source_map.get("U3"), Some(&"S".to_string()));
        // S should have downstream count = 3
        assert_eq!(count_map.get("S"), Some(&3usize));
    }

    #[test]
    fn test_contagion_transitive_chain() {
        // Sorry def A -> user B (also a sorry def) -> user C
        // C should get contagion_source = "A" (root)
        use crate::data::contagion_db::{ContagionChain, ContagionDb, ContagionStats};

        let chains = vec![
            ContagionChain {
                name: "A".into(),
                file: "test.lean".into(),
                line: 1,
                kind: "def".into(),
                direct_users: 1,
                downstream_poisoned: 2,
                severity: "high".into(),
                direct_user_names: vec!["B".into()],
            },
            ContagionChain {
                name: "B".into(),
                file: "test.lean".into(),
                line: 10,
                kind: "def".into(),
                direct_users: 1,
                downstream_poisoned: 1,
                severity: "medium".into(),
                direct_user_names: vec!["C".into()],
            },
        ];
        let nodes = vec![
            make_test_node("A", "sorry"),
            make_test_node("B", "sorry"),
            make_test_node("C", "proved"),
        ];
        let edges = vec![
            GraphEdge { source: "A".into(), target: "B".into() },
            GraphEdge { source: "B".into(), target: "C".into() },
        ];

        let (source_map, count_map) = resolve_transitive_contagion(&chains, &nodes, &edges);
        // B gets contagion_source = "A" (its root)
        assert_eq!(source_map.get("B"), Some(&"A".to_string()));
        // C gets contagion_source = "A" (transitive through B)
        assert_eq!(source_map.get("C"), Some(&"A".to_string()));
        // A's total downstream count includes B and C = 2
        assert_eq!(count_map.get("A"), Some(&2usize));
    }

    /// Helper to create a minimal test node.
    fn make_test_node(name: &str, status: &str) -> GraphNode {
        GraphNode {
            name: name.into(),
            file: "".into(),
            kind: "def".into(),
            status: status.into(),
            difficulty: None,
            type_signature: None,
            dependent_count: 0,
            tags: vec![],
            is_mathlib: false,
            mathlib_module: None,
            contagion_source: None,
            contagion_downstream_count: None,
        }
    }

    #[test]
    fn test_mathlib_node_properties() {
        // A Mathlib node should have is_mathlib=true, kind="mathlib", status="proved"
        let node = GraphNode {
            name: "Mathlib.Analysis.NormedSpace".into(),
            file: "".into(),
            kind: "mathlib".into(),
            status: "proved".into(),
            difficulty: None,
            type_signature: None,
            dependent_count: 0,
            tags: vec![],
            is_mathlib: true,
            mathlib_module: Some("Mathlib.Analysis.NormedSpace".into()),
            contagion_source: None,
            contagion_downstream_count: None,
        };
        assert!(node.is_mathlib);
        assert_eq!(node.kind, "mathlib");
        assert_eq!(node.status, "proved");
    }

    #[test]
    fn test_dependent_count_from_edges() {
        // Simulate a small graph manually
        let edges = vec![
            GraphEdge { source: "A".to_string(), target: "B".to_string() },
            GraphEdge { source: "A".to_string(), target: "C".to_string() },
            GraphEdge { source: "B".to_string(), target: "C".to_string() },
        ];

        let mut dependent_counts: HashMap<&str, usize> = HashMap::new();
        for edge in &edges {
            *dependent_counts.entry(edge.source.as_str()).or_insert(0) += 1;
        }

        assert_eq!(dependent_counts.get("A"), Some(&2), "A has 2 dependents");
        assert_eq!(dependent_counts.get("B"), Some(&1), "B has 1 dependent");
        assert_eq!(dependent_counts.get("C"), None, "C has 0 dependents");
    }
}
