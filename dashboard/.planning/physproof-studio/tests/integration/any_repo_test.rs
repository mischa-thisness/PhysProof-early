//! Integration tests for any-repo discovery pipeline.
//!
//! Validates the complete flow: discover lakefile -> scan sorrys -> build graph
//! for test fixtures using tempdir. Covers both TOML and Lean format projects,
//! feature tier detection, generic sorry scanning, import classification, and
//! the full dependency graph pipeline.
//!
//! Per INFRA-02: any Lean4 repo works. Per INFRA-05: PhysProof reference detection.

use std::fs;
use std::path::Path;
use tempfile::TempDir;

use physproof_studio::data::lake_project::{
    discover_lake_project, detect_feature_tier, LakefileFormat,
};
use physproof_studio::data::generic_sorry::scan_sorrys_in_file;
use physproof_studio::server::graph_builder::{
    scan_all_imports, classify_import, ImportKind, build_dependency_graph,
};

// ---------------------------------------------------------------------------
// Fixture helpers
// ---------------------------------------------------------------------------

/// Fixture A: Minimal TOML project with one sorry.
fn create_fixture_toml(dir: &Path) {
    fs::write(dir.join("lakefile.toml"), r#"
name = "MyProject"

[[lean_lib]]
name = "MyProject"
"#).unwrap();
    fs::write(dir.join("lean-toolchain"), "leanprover/lean4:v4.30.0-rc1\n").unwrap();
    fs::create_dir_all(dir.join("MyProject")).unwrap();
    fs::write(dir.join("MyProject/Basic.lean"), "import MyProject.Util\ntheorem foo : True := sorry\n").unwrap();
    fs::write(dir.join("MyProject/Util.lean"), "def helper : Nat := 42\n").unwrap();
}

/// Fixture B: Lean-format lakefile with Mathlib dependency.
fn create_fixture_lean(dir: &Path) {
    fs::write(dir.join("lakefile.lean"), r#"import Lake
open Lake DSL

package mylib

lean_lib mylib

require mathlib from git
  "https://github.com/leanprover-community/mathlib4" @ "v4.30.0-rc1"
"#).unwrap();
    fs::write(dir.join("lean-toolchain"), "leanprover/lean4:v4.30.0-rc1\n").unwrap();
    fs::create_dir_all(dir.join("mylib")).unwrap();
    fs::write(dir.join("mylib/Main.lean"), "import Mathlib.Data.Nat.Basic\nlemma bar : 1 + 1 = 2 := by norm_num\n").unwrap();
}

/// Fixture C: Enriched project (tier 3) -- Fixture A plus metadata files.
fn create_fixture_enriched(dir: &Path) {
    create_fixture_toml(dir);
    fs::write(dir.join(".sorry-db"), r#"{"generated":"2026-04-11","stats":{"total":1,"total_sorry_tokens":1,"done":0,"vacuous":0,"ready":1,"blocked":0,"stuck":0,"in_progress":0},"sorrys":[]}"#).unwrap();
    fs::write(dir.join(".contagion-db"), r#"{"generated":"2026-04-11","stats":{"sorry_definitions":0,"total_downstream_poisoned":0,"critical":0,"high":0,"medium":0,"low":0},"chains":[]}"#).unwrap();
    fs::write(dir.join(".audit-db"), r#"{"generated":"2026-04-11","dimensions":[]}"#).unwrap();
}

// ---------------------------------------------------------------------------
// Discovery tests
// ---------------------------------------------------------------------------

#[test]
fn test_discover_toml_project() {
    let dir = TempDir::new().unwrap();
    create_fixture_toml(dir.path());

    let project = discover_lake_project(dir.path()).unwrap();
    assert_eq!(project.name, "MyProject");
    assert_eq!(project.format, LakefileFormat::Toml);
    assert_eq!(project.lean_libs.len(), 1);
    assert_eq!(project.lean_libs[0].name, "MyProject");
    assert_eq!(project.lean_toolchain, Some("leanprover/lean4:v4.30.0-rc1".to_string()));
}

#[test]
fn test_discover_lean_project() {
    let dir = TempDir::new().unwrap();
    create_fixture_lean(dir.path());

    let project = discover_lake_project(dir.path()).unwrap();
    assert_eq!(project.name, "mylib");
    assert_eq!(project.format, LakefileFormat::Lean);
    assert_eq!(project.dependencies.len(), 1);
    assert_eq!(project.dependencies[0].name, "mathlib");
}

#[test]
fn test_discover_no_lakefile() {
    let dir = TempDir::new().unwrap();
    let result = discover_lake_project(dir.path());
    assert!(result.is_err());
    let err_msg = format!("{}", result.unwrap_err());
    assert!(err_msg.contains("No lakefile found"));
}

// ---------------------------------------------------------------------------
// Feature tier tests
// ---------------------------------------------------------------------------

#[test]
fn test_feature_tier_bare() {
    let dir = TempDir::new().unwrap();
    create_fixture_toml(dir.path());

    let tier = detect_feature_tier(dir.path());
    assert_eq!(tier.level, 1);
    assert!(!tier.has_sorry_db);
    assert!(!tier.upgrade_hints.is_empty(), "Tier 1 should have upgrade hints");
    assert!(tier.upgrade_hints.iter().any(|h| h.contains(".sorry-db")));
}

#[test]
fn test_feature_tier_enriched() {
    let dir = TempDir::new().unwrap();
    create_fixture_enriched(dir.path());

    let tier = detect_feature_tier(dir.path());
    assert_eq!(tier.level, 3);
    assert!(tier.has_sorry_db);
    assert!(tier.has_contagion_db);
    assert!(tier.has_audit_db);
    assert!(tier.available_features.contains(&"contagion_chains".to_string()));
    assert!(tier.available_features.contains(&"audit_findings".to_string()));
}

// ---------------------------------------------------------------------------
// Generic sorry scanner tests
// ---------------------------------------------------------------------------

#[test]
fn test_generic_sorry_scanner() {
    let content = "import MyProject.Util\ntheorem foo : True := sorry\n";
    let sorrys = scan_sorrys_in_file(content, "MyProject/Basic.lean");

    assert_eq!(sorrys.len(), 1);
    assert_eq!(sorrys[0].file, "MyProject/Basic.lean");
    assert_eq!(sorrys[0].enclosing_decl, Some("foo".to_string()));
    assert_eq!(sorrys[0].enclosing_kind, Some("theorem".to_string()));
}

// ---------------------------------------------------------------------------
// Import scanner + classification tests
// ---------------------------------------------------------------------------

#[test]
fn test_generalized_import_scanner() {
    let content = "import MyProject.Util\ntheorem foo : True := sorry\n";
    let imports = scan_all_imports(content);
    assert_eq!(imports.len(), 1);
    assert_eq!(imports[0], "MyProject.Util");
}

#[test]
fn test_import_classification_internal() {
    let dir = TempDir::new().unwrap();
    create_fixture_toml(dir.path());
    let project = discover_lake_project(dir.path()).unwrap();

    let kind = classify_import("MyProject.Util", &project);
    assert_eq!(kind, ImportKind::Internal);
}

#[test]
fn test_mathlib_import_classification() {
    let dir = TempDir::new().unwrap();
    create_fixture_lean(dir.path());
    let project = discover_lake_project(dir.path()).unwrap();

    let kind = classify_import("Mathlib.Data.Nat.Basic", &project);
    assert_eq!(kind, ImportKind::Mathlib);
}

#[test]
fn test_external_import_classification() {
    let dir = TempDir::new().unwrap();
    create_fixture_toml(dir.path());
    let project = discover_lake_project(dir.path()).unwrap();

    let kind = classify_import("SomeOther.Module", &project);
    assert_eq!(kind, ImportKind::External);
}

// ---------------------------------------------------------------------------
// Full graph pipeline test
// ---------------------------------------------------------------------------

#[test]
fn test_full_graph_pipeline() {
    let dir = TempDir::new().unwrap();
    create_fixture_toml(dir.path());
    let project = discover_lake_project(dir.path()).unwrap();

    // Use empty sorry-db and contagion-db (generic sorry fallback)
    let sorry_db = physproof_studio::data::sorry_db::SorryDb {
        generated: String::new(),
        stats: physproof_studio::data::sorry_db::SorryStats {
            total: 0, total_sorry_tokens: 0, done: 0, vacuous: 0,
            ready: 0, blocked: 0, stuck: 0, in_progress: 0,
            phases: Default::default(),
        },
        sorrys: vec![],
    };
    let contagion_db = physproof_studio::data::contagion_db::ContagionDb {
        generated: String::new(),
        stats: physproof_studio::data::contagion_db::ContagionStats {
            sorry_definitions: 0, total_downstream_poisoned: 0,
            critical: 0, high: 0, medium: 0, low: 0,
        },
        chains: vec![],
        milestones: vec![],
    };

    // Scan sorrys generically to provide fallback data
    let generic_sorrys = physproof_studio::data::generic_sorry::scan_project_sorrys(
        dir.path(), &project,
    );
    assert!(!generic_sorrys.is_empty(), "Should find at least 1 sorry in fixture A");

    // Build full dependency graph with generic sorry fallback
    let graph = build_dependency_graph(
        dir.path(),
        &project,
        &sorry_db,
        &contagion_db,
        Some(&generic_sorrys),
    );

    // Verify graph has nodes
    assert!(!graph.nodes.is_empty(), "Graph should have declaration nodes");

    // Check that foo theorem is present with sorry status
    let foo_node = graph.nodes.iter().find(|n| n.name == "foo");
    assert!(foo_node.is_some(), "Should find 'foo' theorem node");
    let foo = foo_node.unwrap();
    assert_eq!(foo.status, "sorry", "foo has an unproved sorry");

    // Check that helper def is present
    let helper_node = graph.nodes.iter().find(|n| n.name == "helper");
    assert!(helper_node.is_some(), "Should find 'helper' def node");

    // Check that edges exist (Basic imports Util)
    assert!(!graph.edges.is_empty(), "Graph should have import edges");
}
