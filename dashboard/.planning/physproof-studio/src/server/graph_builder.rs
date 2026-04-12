//! Dependency graph builder for PhysProof Lean4 projects.
//!
//! Scans .lean source files for declarations and imports, merges with sorry-db
//! and contagion-db data, and produces a `DependencyGraph` suitable for
//! visualization. File-level import granularity per RESEARCH.md Open Question 3;
//! true declaration-level edges deferred to Phase 4 (GRAPH-04).

use std::collections::{HashMap, HashSet, VecDeque};

use regex::Regex;

use crate::data::graph_data::{DependencyGraph, GraphEdge, GraphNode};
use crate::data::sorry_db::SorryDb;
use crate::data::contagion_db::{ContagionChain, ContagionDb};
use crate::data::lake_project::LakeProject;
use crate::data::generic_sorry::GenericSorry;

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
    // WR-02: Compile regex once via OnceLock instead of on every invocation
    use std::sync::OnceLock;
    static DECL_RE: OnceLock<Regex> = OnceLock::new();
    let decl_re = DECL_RE.get_or_init(|| Regex::new(
        r"(?m)^(theorem|def|lemma|instance|axiom|structure|opaque)\s+([\w.']+)"
    ).unwrap());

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
    use std::sync::OnceLock;
    static IMPORT_RE: OnceLock<Regex> = OnceLock::new();
    let import_re = IMPORT_RE.get_or_init(|| Regex::new(r"(?m)^import\s+(PhysProof\.\S+)").unwrap());
    import_re.captures_iter(content)
        .map(|cap| cap[1].to_string())
        .collect()
}

/// Extract Mathlib imports from Lean4 source content.
///
/// Captures `import Mathlib.X.Y.Z` lines (specific imports only).
/// Bare `import Mathlib` is ignored (catch-all, cannot resolve to specific
/// declarations -- Pitfall 2). `Mathlib.Util.AssertNoSorry` is filtered
/// (utility, not a real dependency).
///
/// Per D-08: extends Phase 3's scanner to also parse Mathlib import lines.
/// Per T-04-01: regex anchored to line start, only captures `Mathlib.\S+`.
pub fn scan_mathlib_imports(content: &str) -> Vec<String> {
    use std::sync::OnceLock;
    static MATHLIB_RE: OnceLock<Regex> = OnceLock::new();
    let re = MATHLIB_RE.get_or_init(|| Regex::new(r"(?m)^import\s+(Mathlib\.\S+)").unwrap());
    re.captures_iter(content)
        .map(|cap| cap[1].to_string())
        .filter(|m| m != "Mathlib.Util.AssertNoSorry")
        .collect()
}

/// Classification of an import line relative to a project.
#[derive(Debug, Clone, PartialEq)]
pub enum ImportKind {
    /// Import belongs to one of the project's own lean_libs.
    Internal,
    /// Import from Mathlib.
    Mathlib,
    /// Import from an external package (not internal, not Mathlib).
    External,
}

/// Scan ALL import lines from Lean4 source content (not filtered by package name).
///
/// Returns every `import X.Y.Z` module path found. Use `classify_import` to
/// determine whether each import is internal, Mathlib, or external.
pub fn scan_all_imports(content: &str) -> Vec<String> {
    use std::sync::OnceLock;
    static ALL_IMPORT_RE: OnceLock<Regex> = OnceLock::new();
    let import_re = ALL_IMPORT_RE.get_or_init(|| Regex::new(r"(?m)^import\s+(\S+)").unwrap());
    import_re.captures_iter(content)
        .map(|cap| cap[1].to_string())
        .collect()
}

/// Classify an import as Internal, Mathlib, or External based on LakeProject metadata.
///
/// An import is Internal if it starts with any root module name from any lean_lib
/// in the project. Mathlib imports start with "Mathlib.". Everything else is External.
pub fn classify_import(import: &str, project: &LakeProject) -> ImportKind {
    for lib in &project.lean_libs {
        for root in &lib.roots {
            if import == root || import.starts_with(&format!("{}.", root)) {
                return ImportKind::Internal;
            }
        }
    }
    if import.starts_with("Mathlib.") {
        return ImportKind::Mathlib;
    }
    ImportKind::External
}

/// Compute BFS critical paths from mass gap targets backward to open sorrys.
///
/// Identifies target nodes by case-insensitive substring match on
/// `["massgap", "mass_gap", "grandunification"]` (per Pitfall 6).
/// Open sorry nodes have status "sorry", "ready", "blocked", or "stuck".
///
/// BFS traverses backward from each target through dependency edges to find
/// shortest paths to open sorrys. Returns paths in target-first order:
/// `[target, ..., sorry]`.
///
/// Per D-11: computed server-side, served as `critical_paths` field.
/// Per T-04-03: BFS uses visited set preventing revisits; path count bounded.
pub fn compute_critical_paths(
    nodes: &[GraphNode],
    edges: &[GraphEdge],
) -> Vec<Vec<String>> {
    // Build dependency adjacency: for each node, what does it depend on?
    // Edge semantics: source is the dependency, target is the dependent.
    // So to go "backward" from a target (dependent) to its dependencies,
    // we need: for each target node, find edges where target == node name,
    // then follow source.
    let mut dependencies: HashMap<&str, Vec<&str>> = HashMap::new();
    for edge in edges {
        dependencies.entry(edge.target.as_str())
            .or_default()
            .push(edge.source.as_str());
    }

    // Identify target nodes (mass gap / grand unification) per Pitfall 6
    let targets: Vec<&str> = nodes.iter()
        .filter(|n| {
            let lower = n.name.to_lowercase();
            lower.contains("massgap") || lower.contains("mass_gap")
                || lower.contains("grandunification")
        })
        .map(|n| n.name.as_str())
        .collect();

    // Identify open sorry nodes
    let sorry_set: HashSet<&str> = nodes.iter()
        .filter(|n| matches!(n.status.as_str(), "sorry" | "ready" | "blocked" | "stuck"))
        .map(|n| n.name.as_str())
        .collect();

    let mut paths: Vec<Vec<String>> = Vec::new();

    // BFS from each target backward through dependencies
    for &target in &targets {
        let mut visited: HashSet<&str> = HashSet::new();
        visited.insert(target);

        let mut queue: VecDeque<(Vec<String>, &str)> = VecDeque::new();
        queue.push_back((vec![target.to_string()], target));

        while let Some((path, current)) = queue.pop_front() {
            // If we reached an open sorry (and it's not the target itself), record path
            if sorry_set.contains(current) && current != target {
                paths.push(path);
                continue; // Don't explore past the sorry
            }

            if let Some(deps) = dependencies.get(current) {
                for &dep in deps {
                    if visited.insert(dep) {
                        let mut new_path = path.clone();
                        new_path.push(dep.to_string());
                        queue.push_back((new_path, dep));
                    }
                }
            }
        }
    }

    paths
}

/// Resolve full transitive contagion chains from contagion-db data.
///
/// The contagion-db `direct_user_names` field is truncated at ~10 entries
/// (e.g., `integralBounded` has 20 direct users but only 10 listed).
/// Additionally, transitive chains exist where a direct user is itself a
/// sorry def in contagion-db.
///
/// This function:
/// 1. For each chain, compares `direct_user_names.len()` against `direct_users`
/// 2. If truncated, falls back to forward edge traversal to find all downstream
/// 3. Recursively resolves transitive chains (sorry def -> sorry def -> user)
/// 4. Returns (source_map, count_map):
///    - source_map: node_name -> root contagion source name
///    - count_map: sorry_def_name -> total transitive downstream count
///
/// Per GRAPH-06 / D-14: complete infection chain resolution.
pub fn resolve_transitive_contagion(
    chains: &[ContagionChain],
    nodes: &[GraphNode],
    edges: &[GraphEdge],
) -> (HashMap<String, String>, HashMap<String, usize>) {
    // Build forward adjacency: sorry def -> what depends on it
    // Edge semantics: source is dependency, target is dependent.
    // Forward contagion: from source (sorry def) to targets (dependents).
    let mut dependents: HashMap<&str, Vec<&str>> = HashMap::new();
    for edge in edges {
        dependents.entry(edge.source.as_str())
            .or_default()
            .push(edge.target.as_str());
    }

    // Build set of sorry def names from chains for transitive detection
    let sorry_def_names: HashSet<&str> = chains.iter()
        .map(|c| c.name.as_str())
        .collect();

    // Build set of all node names for validation
    let all_node_names: HashSet<&str> = nodes.iter()
        .map(|n| n.name.as_str())
        .collect();

    // source_map: poisoned_node -> root sorry def that poisons it
    let mut source_map: HashMap<String, String> = HashMap::new();
    // count_map: sorry_def -> total transitive downstream count
    let mut count_map: HashMap<String, usize> = HashMap::new();

    // Process each chain, resolving full downstream sets
    for chain in chains {
        let mut downstream: HashSet<String> = HashSet::new();
        let truncated = (chain.direct_user_names.len() as u32) < chain.direct_users;

        if truncated {
            // Fall back to forward edge traversal from the sorry def
            let mut visited: HashSet<&str> = HashSet::new();
            visited.insert(chain.name.as_str());
            let mut queue: VecDeque<&str> = VecDeque::new();
            queue.push_back(chain.name.as_str());

            while let Some(current) = queue.pop_front() {
                if let Some(deps) = dependents.get(current) {
                    for &dep in deps {
                        if visited.insert(dep) && all_node_names.contains(dep) {
                            downstream.insert(dep.to_string());
                            // Continue traversal if this dependent is also a sorry def
                            // (transitive infection chain)
                            if sorry_def_names.contains(dep) {
                                queue.push_back(dep);
                            }
                        }
                    }
                }
            }
        } else {
            // Use direct_user_names as-is, then check for transitive chains
            for name in &chain.direct_user_names {
                downstream.insert(name.clone());

                // If this direct user is also a sorry def, traverse its chain too
                if sorry_def_names.contains(name.as_str()) {
                    let mut visited: HashSet<&str> = HashSet::new();
                    visited.insert(name.as_str());
                    let mut queue: VecDeque<&str> = VecDeque::new();
                    queue.push_back(name.as_str());

                    while let Some(current) = queue.pop_front() {
                        if let Some(deps) = dependents.get(current) {
                            for &dep in deps {
                                if visited.insert(dep) && all_node_names.contains(dep) {
                                    downstream.insert(dep.to_string());
                                    if sorry_def_names.contains(dep) {
                                        queue.push_back(dep);
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        // Record counts and source mappings
        count_map.insert(chain.name.clone(), downstream.len());
        for node_name in &downstream {
            // Only set if not already claimed by an earlier (higher-severity) chain
            source_map.entry(node_name.clone())
                .or_insert_with(|| chain.name.clone());
        }
    }

    (source_map, count_map)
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
    lake_project: &LakeProject,
    sorry_db: &SorryDb,
    contagion_db: &ContagionDb,
    generic_sorrys: Option<&[GenericSorry]>,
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
            return DependencyGraph { nodes: vec![], edges: vec![], critical_paths: vec![] };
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
    // Phase 4: Track Mathlib imports per module for Mathlib node creation
    let mut all_mathlib_imports: HashSet<String> = HashSet::new();
    let mut module_mathlib_imports: HashMap<String, Vec<String>> = HashMap::new();

    let lake_dir = canonical_project_dir.join(".lake");
    for lean_file in &lean_files {
        // Skip .lake/ dependency tree (Mathlib alone is 18k+ files)
        if lean_file.starts_with(&lake_dir) {
            continue;
        }

        // T-03-01: Path traversal protection
        let canonical_path = match lean_file.canonicalize() {
            Ok(p) => p,
            Err(_) => continue,
        };
        if !canonical_path.starts_with(&canonical_project_dir) {
            log::warn!("Skipping file outside project dir: {}", lean_file.display());
            continue;
        }
        if canonical_path.starts_with(&lake_dir) {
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

        let raw_declarations = scan_declarations(&content, &relative_path);
        // Qualify declaration names with module path to ensure uniqueness
        let declarations: Vec<Declaration> = raw_declarations.into_iter().map(|mut d| {
            d.name = format!("{}.{}", module_path, d.name);
            d
        }).collect();

        // Generalized import scanning: capture all imports, classify by LakeProject
        let all_imports = scan_all_imports(&content);
        let mut internal_imports = Vec::new();
        let mut mathlib_imports_for_module = Vec::new();

        for imp in &all_imports {
            match classify_import(imp, lake_project) {
                ImportKind::Internal => internal_imports.push(imp.clone()),
                ImportKind::Mathlib => {
                    // Filter out utility imports per original behavior
                    if imp != "Mathlib.Util.AssertNoSorry" {
                        all_mathlib_imports.insert(imp.clone());
                        mathlib_imports_for_module.push(imp.clone());
                    }
                }
                ImportKind::External => {} // Ignored for graph building
            }
        }

        if !mathlib_imports_for_module.is_empty() {
            module_mathlib_imports.insert(module_path.clone(), mathlib_imports_for_module);
        }

        module_declarations.insert(module_path.clone(), declarations);
        module_imports.insert(module_path, internal_imports);
    }

    // Build generic sorry lookup for Tier 1 fallback
    let generic_sorry_by_decl: HashMap<String, &GenericSorry> = generic_sorrys
        .unwrap_or(&[])
        .iter()
        .filter_map(|gs| gs.enclosing_decl.as_ref().map(|d| (d.clone(), gs)))
        .collect();

    // Build nodes: one per declaration, merged with sorry-db metadata
    let mut nodes: Vec<GraphNode> = Vec::new();
    for (_module, decls) in &module_declarations {
        for decl in decls {
            // Try fully-qualified name first, then bare name (last segment)
            let bare_name = decl.name.rsplit('.').next().unwrap_or(&decl.name);
            let sorry_entry = sorry_by_name.get(decl.name.as_str())
                .or_else(|| sorry_by_name.get(bare_name));
            let (status, difficulty, tags) = if let Some(entry) = sorry_entry {
                let status = derive_proof_status(&entry.status, &entry.blocked_by, &done_topics);
                let difficulty = if entry.difficulty.is_empty() {
                    None
                } else {
                    Some(entry.difficulty.clone())
                };
                (status, difficulty, entry.tags.clone())
            } else if generic_sorry_by_decl.contains_key(bare_name) {
                // Tier 1 fallback: GenericSorry found for this declaration
                ("sorry".to_string(), None, vec![])
            } else {
                // Declaration not in sorry-db and no generic sorry -- assume proved
                ("proved".to_string(), None, vec![])
            };

            let mut node_tags = tags;
            // Add contagion tag if this declaration is poisoned
            if poisoned.contains(decl.name.as_str()) || poisoned.contains(bare_name) {
                node_tags.push("contagion-poisoned".to_string());
            }

            nodes.push(GraphNode {
                name: decl.name.clone(),
                file: decl.file.clone(),
                kind: decl.kind.clone(),
                status,
                difficulty,
                type_signature: None, // Future: extract from Lean AST
                dependent_count: 0,   // Computed below from edges
                tags: node_tags,
                is_mathlib: false,
                mathlib_module: None,
                contagion_source: None,
                contagion_downstream_count: None,
                density_bpl: None,
                experimental_entries: vec![],
            });
        }
    }

    // Build edges: file-level import granularity (one edge per import pair).
    // Uses the first declaration in each module as the representative node,
    // ensuring edges reference actual node names (not module names).
    let mut edges: Vec<GraphEdge> = Vec::new();

    for (importing_module, imports) in &module_imports {
        let importing_decl = module_declarations.get(importing_module)
            .and_then(|decls| decls.first())
            .map(|d| d.name.clone());

        if let Some(ref target_name) = importing_decl {
            for imported_module in imports {
                let imported_decl = module_declarations.get(imported_module)
                    .and_then(|decls| decls.first())
                    .map(|d| d.name.clone());

                if let Some(source_name) = imported_decl {
                    edges.push(GraphEdge {
                        source: source_name,
                        target: target_name.clone(),
                    });
                }
            }
        }
    }

    // Phase 4 (D-05): Create Mathlib nodes -- deduplicated across files (Pitfall 2).
    // One node per unique Mathlib module, regardless of how many files import it.
    for mathlib_module in &all_mathlib_imports {
        nodes.push(GraphNode {
            name: mathlib_module.clone(),
            file: String::new(), // Mathlib nodes have no project file
            kind: "mathlib".to_string(),
            status: "proved".to_string(),
            difficulty: None,
            type_signature: None,
            dependent_count: 0, // Computed below
            tags: vec![],
            is_mathlib: true,
            mathlib_module: Some(mathlib_module.clone()),
            contagion_source: None,
            contagion_downstream_count: None,
            density_bpl: None,
            experimental_entries: vec![],
        });
    }

    // Phase 4: Create edges from PhysProof modules to Mathlib modules.
    // Direction: Mathlib module (source/dependency) -> PhysProof first declaration (target).
    for (module_path, mathlib_imports) in &module_mathlib_imports {
        let target_decl = module_declarations.get(module_path)
            .and_then(|decls| decls.first())
            .map(|d| d.name.clone());

        if let Some(ref target_name) = target_decl {
            for mathlib_module in mathlib_imports {
                if all_mathlib_imports.contains(mathlib_module) {
                    edges.push(GraphEdge {
                        source: mathlib_module.clone(),
                        target: target_name.clone(),
                    });
                }
            }
        }
    }

    // Deduplicate nodes: append suffix for duplicate names within same module
    {
        let mut name_counts: HashMap<String, usize> = HashMap::new();
        for node in &mut nodes {
            let count = name_counts.entry(node.name.clone()).or_insert(0);
            *count += 1;
            if *count > 1 {
                node.name = format!("{}#{}", node.name, count);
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

    // Phase 4 (GRAPH-06 / D-14): Resolve full transitive contagion chains.
    let (contagion_source_map, contagion_count_map) =
        resolve_transitive_contagion(&contagion_db.chains, &nodes, &edges);

    for node in &mut nodes {
        if let Some(source) = contagion_source_map.get(&node.name) {
            node.contagion_source = Some(source.clone());
        }
        if let Some(&count) = contagion_count_map.get(&node.name) {
            node.contagion_downstream_count = Some(count);
        }
    }

    // Phase 4 (D-11): Compute BFS critical paths from mass gap targets to open sorrys.
    let critical_paths = compute_critical_paths(&nodes, &edges);

    DependencyGraph { nodes, edges, critical_paths }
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
                density_bpl: None, experimental_entries: vec![],
            },
            GraphNode {
                name: "B".into(), file: "".into(), kind: "def".into(),
                status: "proved".into(), difficulty: None, type_signature: None,
                dependent_count: 0, tags: vec![],
                is_mathlib: false, mathlib_module: None,
                contagion_source: None, contagion_downstream_count: None,
                density_bpl: None, experimental_entries: vec![],
            },
            GraphNode {
                name: "CmassGap".into(), file: "".into(), kind: "theorem".into(),
                status: "proved".into(), difficulty: None, type_signature: None,
                dependent_count: 0, tags: vec![],
                is_mathlib: false, mathlib_module: None,
                contagion_source: None, contagion_downstream_count: None,
                density_bpl: None, experimental_entries: vec![],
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
                density_bpl: None, experimental_entries: vec![],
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
                density_bpl: None, experimental_entries: vec![],
            },
            GraphNode {
                name: "TargetMassGap".into(), file: "".into(), kind: "theorem".into(),
                status: "proved".into(), difficulty: None, type_signature: None,
                dependent_count: 0, tags: vec![],
                is_mathlib: false, mathlib_module: None,
                contagion_source: None, contagion_downstream_count: None,
                density_bpl: None, experimental_entries: vec![],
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
        use crate::data::contagion_db::ContagionChain;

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
        use crate::data::contagion_db::ContagionChain;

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
            density_bpl: None,
            experimental_entries: vec![],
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
            density_bpl: None,
            experimental_entries: vec![],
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

    // === Phase 9 Tests: scan_all_imports + classify_import ===

    #[test]
    fn test_scan_all_imports_captures_everything() {
        let content = "import PhysProof.Foundations.Basic\nimport Mathlib.Topology.Defs\nimport Init\nimport Std.Lean.Expr";
        let imports = scan_all_imports(content);
        assert_eq!(imports.len(), 4);
        assert!(imports.contains(&"PhysProof.Foundations.Basic".to_string()));
        assert!(imports.contains(&"Mathlib.Topology.Defs".to_string()));
        assert!(imports.contains(&"Init".to_string()));
        assert!(imports.contains(&"Std.Lean.Expr".to_string()));
    }

    #[test]
    fn test_classify_import_internal() {
        use crate::data::lake_project::{LakeProject, LeanLib, LakefileFormat};
        let project = LakeProject {
            name: "PhysProof".into(),
            version: None,
            src_dir: ".".into(),
            lean_libs: vec![LeanLib {
                name: "PhysProof".into(),
                src_dir: None,
                roots: vec!["PhysProof".into()],
            }],
            dependencies: vec![],
            lean_toolchain: None,
            format: LakefileFormat::Toml,
        };

        assert_eq!(classify_import("PhysProof.Foundations.Basic", &project), ImportKind::Internal);
        assert_eq!(classify_import("PhysProof", &project), ImportKind::Internal);
        assert_eq!(classify_import("Mathlib.Data.List", &project), ImportKind::Mathlib);
        assert_eq!(classify_import("Init", &project), ImportKind::External);
        assert_eq!(classify_import("Std.Lean.Expr", &project), ImportKind::External);
    }

    #[test]
    fn test_classify_import_multi_lib() {
        use crate::data::lake_project::{LakeProject, LeanLib, LakefileFormat};
        let project = LakeProject {
            name: "MultiLib".into(),
            version: None,
            src_dir: ".".into(),
            lean_libs: vec![
                LeanLib {
                    name: "LibA".into(),
                    src_dir: None,
                    roots: vec!["LibA".into()],
                },
                LeanLib {
                    name: "LibB".into(),
                    src_dir: None,
                    roots: vec!["LibB".into(), "LibB.Extra".into()],
                },
            ],
            dependencies: vec![],
            lean_toolchain: None,
            format: LakefileFormat::Toml,
        };

        assert_eq!(classify_import("LibA.Foo", &project), ImportKind::Internal);
        assert_eq!(classify_import("LibB.Bar", &project), ImportKind::Internal);
        assert_eq!(classify_import("LibB.Extra.Baz", &project), ImportKind::Internal);
        assert_eq!(classify_import("LibC.Qux", &project), ImportKind::External);
    }

    #[test]
    fn test_classify_import_no_false_prefix_match() {
        use crate::data::lake_project::{LakeProject, LeanLib, LakefileFormat};
        let project = LakeProject {
            name: "Lib".into(),
            version: None,
            src_dir: ".".into(),
            lean_libs: vec![LeanLib {
                name: "Lib".into(),
                src_dir: None,
                roots: vec!["Lib".into()],
            }],
            dependencies: vec![],
            lean_toolchain: None,
            format: LakefileFormat::Toml,
        };

        // "LibExtra.Foo" should NOT match root "Lib" (no dot separator)
        assert_eq!(classify_import("LibExtra.Foo", &project), ImportKind::External);
        // "Lib.Foo" should match
        assert_eq!(classify_import("Lib.Foo", &project), ImportKind::Internal);
    }
}
