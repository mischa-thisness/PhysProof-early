//! Lakefile parser for any Lean4 project.
//!
//! Supports both `lakefile.toml` (preferred, fully parseable via serde) and
//! `lakefile.lean` (regex-based extraction of common declarative patterns).
//! Also detects feature tier (1-4) based on presence of metadata files.

use serde::{Deserialize, Serialize};
use regex::Regex;

use super::DataError;

// ---------------------------------------------------------------------------
// Core types
// ---------------------------------------------------------------------------

/// Unified representation of a Lean4 project parsed from either lakefile format.
#[derive(Serialize, Deserialize, Debug, Clone)]
pub struct LakeProject {
    pub name: String,
    pub version: Option<String>,
    /// Default source directory (defaults to ".").
    pub src_dir: String,
    pub lean_libs: Vec<LeanLib>,
    pub dependencies: Vec<LakeDep>,
    pub lean_toolchain: Option<String>,
    pub format: LakefileFormat,
}

/// A Lean library target within a Lake project.
#[derive(Serialize, Deserialize, Debug, Clone)]
pub struct LeanLib {
    pub name: String,
    /// Overrides the package-level src_dir for this library.
    pub src_dir: Option<String>,
    /// Root modules; defaults to `[name]` per Lake conventions.
    pub roots: Vec<String>,
}

/// A dependency declared in the lakefile.
#[derive(Serialize, Deserialize, Debug, Clone)]
pub struct LakeDep {
    pub name: String,
    pub source: DepSource,
}

/// Source location for a Lake dependency.
#[derive(Serialize, Deserialize, Debug, Clone)]
pub enum DepSource {
    Git { url: String, rev: String, scope: Option<String> },
    Path { path: String },
}

/// Which lakefile format was detected.
#[derive(Serialize, Deserialize, Debug, Clone, PartialEq)]
pub enum LakefileFormat {
    Toml,
    Lean,
}

/// Feature tier classification for a Lean4 project.
#[derive(Serialize, Deserialize, Debug, Clone)]
pub struct FeatureTier {
    /// Tier level 1-4.
    pub level: u8,
    pub has_sorry_db: bool,
    pub has_contagion_db: bool,
    pub has_audit_db: bool,
    pub has_experimental: bool,
    /// Features available at this tier.
    pub available_features: Vec<String>,
    /// Hints for upgrading to the next tier.
    pub upgrade_hints: Vec<String>,
}

// ---------------------------------------------------------------------------
// TOML intermediate types (for serde deserialization)
// ---------------------------------------------------------------------------

#[cfg(feature = "server")]
#[derive(Deserialize, Debug)]
struct LakefileToml {
    name: Option<String>,
    version: Option<String>,
    #[serde(rename = "srcDir")]
    src_dir: Option<String>,
    #[serde(rename = "defaultTargets")]
    #[allow(dead_code)]
    default_targets: Option<Vec<String>>,
    #[serde(rename = "lean_lib", default)]
    lean_libs: Vec<LeanLibToml>,
    #[serde(rename = "require", default)]
    requires: Vec<RequireToml>,
}

#[cfg(feature = "server")]
#[derive(Deserialize, Debug)]
struct LeanLibToml {
    name: Option<String>,
    #[serde(rename = "srcDir")]
    src_dir: Option<String>,
    roots: Option<Vec<String>>,
}

#[cfg(feature = "server")]
#[derive(Deserialize, Debug)]
struct RequireToml {
    name: Option<String>,
    git: Option<String>,
    path: Option<String>,
    rev: Option<String>,
    scope: Option<String>,
}

// ---------------------------------------------------------------------------
// Parsers
// ---------------------------------------------------------------------------

/// Parse a `lakefile.toml` file content into a `LakeProject`.
#[cfg(feature = "server")]
pub fn parse_lakefile_toml(content: &str) -> Result<LakeProject, DataError> {
    let parsed: LakefileToml = toml::from_str(content)
        .map_err(|e| DataError::Format(format!("TOML parse error: {}", e)))?;

    let name = parsed.name
        .ok_or_else(|| DataError::Format("Missing 'name' field in lakefile.toml".into()))?;

    let src_dir = parsed.src_dir.unwrap_or_else(|| ".".to_string());

    let lean_libs: Vec<LeanLib> = parsed.lean_libs.into_iter().map(|lib| {
        let lib_name = lib.name.unwrap_or_else(|| name.clone());
        let roots = lib.roots.unwrap_or_else(|| vec![lib_name.clone()]);
        LeanLib {
            name: lib_name,
            src_dir: lib.src_dir,
            roots,
        }
    }).collect();

    let dependencies: Vec<LakeDep> = parsed.requires.into_iter().filter_map(|req| {
        let dep_name = req.name?;
        let source = if let Some(git_url) = req.git {
            DepSource::Git {
                url: git_url,
                rev: req.rev.unwrap_or_default(),
                scope: req.scope,
            }
        } else if let Some(path) = req.path {
            DepSource::Path { path }
        } else {
            // Scope-only dependency (e.g., Mathlib from leanprover-community)
            DepSource::Git {
                url: String::new(),
                rev: req.rev.unwrap_or_default(),
                scope: req.scope,
            }
        };
        Some(LakeDep { name: dep_name, source })
    }).collect();

    Ok(LakeProject {
        name,
        version: parsed.version,
        src_dir,
        lean_libs,
        dependencies,
        lean_toolchain: None,
        format: LakefileFormat::Toml,
    })
}

/// Parse a `lakefile.lean` file content into a `LakeProject` via regex extraction.
///
/// This is a best-effort parser for the common declarative subset of lakefile.lean.
/// Dynamic config (`meta if`, `run_io`) will not be captured.
#[cfg(feature = "server")]
pub fn parse_lakefile_lean(content: &str) -> Result<LakeProject, DataError> {
    // WR-05: Support guillemet-wrapped names (e.g. «My-Package») by alternating
    // between a guillemet-wrapped capture and a plain \w+ capture.
    let pkg_re = Regex::new(r#"(?m)^package\s+(?:«([^»]+)»|(\w+))"#).unwrap();
    let lib_re = Regex::new(r#"(?m)^(?:@\[.*\]\s*)?lean_lib\s+(?:«([^»]+)»|(\w+))"#).unwrap();
    let req_re = Regex::new(
        r#"(?m)^require\s+(\w+)\s+from\s+git\s+"([^"]+)"(?:\s+@\s+"([^"]+)")?"#
    ).unwrap();
    let src_re = Regex::new(r#"(?m)srcDir\s*:=\s*"([^"]+)""#).unwrap();

    let name = pkg_re.captures(content)
        .and_then(|cap| cap.get(1).or_else(|| cap.get(2)))
        .map(|m| m.as_str().to_string())
        .ok_or_else(|| DataError::Format("No package declaration found in lakefile.lean".into()))?;

    let src_dir = src_re.captures(content)
        .and_then(|cap| cap.get(1))
        .map(|m| m.as_str().to_string())
        .unwrap_or_else(|| ".".to_string());

    let lean_libs: Vec<LeanLib> = lib_re.captures_iter(content)
        .map(|cap| {
            let lib_name = cap.get(1).or_else(|| cap.get(2))
                .map(|m| m.as_str().to_string())
                .unwrap_or_default();
            LeanLib {
                roots: vec![lib_name.clone()],
                name: lib_name,
                src_dir: None,
            }
        })
        .collect();

    let dependencies: Vec<LakeDep> = req_re.captures_iter(content)
        .map(|cap| {
            LakeDep {
                name: cap[1].to_string(),
                source: DepSource::Git {
                    url: cap[2].to_string(),
                    rev: cap.get(3).map(|m| m.as_str().to_string()).unwrap_or_default(),
                    scope: None,
                },
            }
        })
        .collect();

    if lean_libs.is_empty() {
        log::warn!("No lean_lib declarations found in lakefile.lean -- project may use dynamic config");
    }

    Ok(LakeProject {
        name,
        version: None,
        src_dir,
        lean_libs,
        dependencies,
        lean_toolchain: None,
        format: LakefileFormat::Lean,
    })
}

/// Parse a `lean-toolchain` file content to extract the version string.
pub fn parse_lean_toolchain(content: &str) -> Option<String> {
    let trimmed = content.trim();
    if !trimmed.is_empty() {
        Some(trimmed.to_string())
    } else {
        None
    }
}

/// Auto-discover and parse a Lean4 project from a directory.
///
/// Prefers `lakefile.toml` over `lakefile.lean`. Also reads `lean-toolchain`
/// if present. Returns error if neither lakefile format is found.
#[cfg(feature = "server")]
pub fn discover_lake_project(project_dir: &std::path::Path) -> Result<LakeProject, DataError> {
    let toml_path = project_dir.join("lakefile.toml");
    let lean_path = project_dir.join("lakefile.lean");
    let toolchain_path = project_dir.join("lean-toolchain");

    let mut project = if toml_path.exists() {
        let content = std::fs::read_to_string(&toml_path)?;
        parse_lakefile_toml(&content)?
    } else if lean_path.exists() {
        let content = std::fs::read_to_string(&lean_path)?;
        parse_lakefile_lean(&content)?
    } else {
        return Err(DataError::Format(
            "No lakefile found. Is this a Lean4 project?".into()
        ));
    };

    // Read lean-toolchain if present
    if toolchain_path.exists() {
        if let Ok(content) = std::fs::read_to_string(&toolchain_path) {
            project.lean_toolchain = parse_lean_toolchain(&content);
        }
    }

    Ok(project)
}

/// Detect the feature tier of a Lean4 project based on metadata file presence.
///
/// Tier 1: Bare Lean4 project (just lakefile + .lean files)
/// Tier 2: Has .sorry-db (attempt history, difficulty ratings)
/// Tier 3: Has .sorry-db + .contagion-db + .audit-db (full integrity tracking)
/// Tier 4: All of the above + @experiment blocks in .lean files
#[cfg(feature = "server")]
pub fn detect_feature_tier(project_dir: &std::path::Path) -> FeatureTier {
    let has_sorry_db = project_dir.join(".sorry-db").exists();
    let has_contagion_db = project_dir.join(".contagion-db").exists();
    let has_audit_db = project_dir.join(".audit-db").exists();

    // Quick scan for @experiment blocks in .lean files
    let has_experimental = has_experimental_blocks(project_dir);

    let level = if has_sorry_db && has_contagion_db && has_audit_db && has_experimental {
        4
    } else if has_sorry_db && has_contagion_db && has_audit_db {
        3
    } else if has_sorry_db {
        2
    } else {
        1
    };

    let mut available_features = vec![
        "file_tree".to_string(),
        "editor".to_string(),
        "dependency_graph".to_string(),
        "sorry_count".to_string(),
        "sorry_table".to_string(),
    ];

    if has_sorry_db {
        available_features.extend([
            "burndown_charts".to_string(),
            "health_grades".to_string(),
            "attempt_history".to_string(),
        ]);
    }
    if has_contagion_db {
        available_features.push("contagion_chains".to_string());
    }
    if has_audit_db {
        available_features.push("audit_findings".to_string());
    }
    if has_experimental {
        available_features.extend([
            "experimental_data".to_string(),
            "narratives".to_string(),
            "kolmogorov_density".to_string(),
        ]);
    }

    let mut upgrade_hints = Vec::new();
    if !has_sorry_db {
        upgrade_hints.push(
            "Add a .sorry-db file to unlock attempt history, difficulty ratings, and burndown charts".to_string()
        );
    }
    if has_sorry_db && !has_contagion_db {
        upgrade_hints.push(
            "Add a .contagion-db file to unlock transitive sorry poisoning tracking".to_string()
        );
    }
    if has_sorry_db && !has_audit_db {
        upgrade_hints.push(
            "Add an .audit-db file to unlock integrity audit findings and health grades".to_string()
        );
    }
    if has_sorry_db && has_contagion_db && has_audit_db && !has_experimental {
        upgrade_hints.push(
            "Add @experiment blocks in .lean files to unlock experimental data verification".to_string()
        );
    }

    FeatureTier {
        level,
        has_sorry_db,
        has_contagion_db,
        has_audit_db,
        has_experimental,
        available_features,
        upgrade_hints,
    }
}

/// Quick scan for @experiment blocks in .lean files (limited to first 5000 files).
/// Skips .lake/ directory to avoid scanning all of Mathlib (18k+ files).
#[cfg(feature = "server")]
fn has_experimental_blocks(project_dir: &std::path::Path) -> bool {
    let pattern = format!("{}/**/*.lean", project_dir.display());
    let files = match glob::glob(&pattern) {
        Ok(paths) => paths,
        Err(_) => return false,
    };

    let lake_dir = project_dir.join(".lake");
    for (i, entry) in files.enumerate() {
        if i >= 5000 { break; } // DoS protection (T-09-03)
        if let Ok(path) = entry {
            if path.starts_with(&lake_dir) { continue; }
            if let Ok(content) = std::fs::read_to_string(&path) {
                if content.contains("@[experiment") {
                    return true;
                }
            }
        }
    }
    false
}

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

#[cfg(test)]
mod tests {
    use super::*;

    // --- parse_lakefile_toml tests ---

    #[test]
    fn test_parse_lakefile_toml_physproof_style() {
        let toml = r#"
name = "PhysProof"
version = "0.1.0"
defaultTargets = ["PhysProof"]

[[require]]
name = "mathlib"
scope = "leanprover-community"
rev = "v4.30.0-rc1"

[[lean_lib]]
name = "PhysProof"
"#;
        let project = parse_lakefile_toml(toml).unwrap();
        assert_eq!(project.name, "PhysProof");
        assert_eq!(project.version, Some("0.1.0".to_string()));
        assert_eq!(project.lean_libs.len(), 1);
        assert_eq!(project.lean_libs[0].name, "PhysProof");
        assert_eq!(project.lean_libs[0].roots, vec!["PhysProof"]);
        assert_eq!(project.dependencies.len(), 1);
        assert_eq!(project.dependencies[0].name, "mathlib");
        assert_eq!(project.format, LakefileFormat::Toml);
    }

    #[test]
    fn test_parse_lakefile_toml_missing_optional_fields() {
        let toml = r#"
name = "MinimalProject"

[[lean_lib]]
name = "MinimalProject"
"#;
        let project = parse_lakefile_toml(toml).unwrap();
        assert_eq!(project.name, "MinimalProject");
        assert_eq!(project.version, None);
        assert_eq!(project.src_dir, ".");
        assert_eq!(project.lean_toolchain, None);
    }

    #[test]
    fn test_parse_lakefile_toml_multiple_libs_and_deps() {
        let toml = r#"
name = "MultiLib"
version = "0.2.0"

[[lean_lib]]
name = "LibA"
roots = ["LibA"]

[[lean_lib]]
name = "LibB"
srcDir = "src"
roots = ["LibB", "LibB.Extra"]

[[require]]
name = "mathlib"
scope = "leanprover-community"
rev = "v4.30.0-rc1"

[[require]]
name = "aesop"
git = "https://github.com/leanprover-community/aesop"
rev = "v4.30.0-rc1"
"#;
        let project = parse_lakefile_toml(toml).unwrap();
        assert_eq!(project.lean_libs.len(), 2);
        assert_eq!(project.lean_libs[0].name, "LibA");
        assert_eq!(project.lean_libs[1].name, "LibB");
        assert_eq!(project.lean_libs[1].src_dir, Some("src".to_string()));
        assert_eq!(project.lean_libs[1].roots, vec!["LibB", "LibB.Extra"]);
        assert_eq!(project.dependencies.len(), 2);
        assert_eq!(project.dependencies[0].name, "mathlib");
        assert_eq!(project.dependencies[1].name, "aesop");
    }

    // --- parse_lakefile_lean tests ---

    #[test]
    fn test_parse_lakefile_lean_extracts_basic() {
        let lean = r#"
import Lake
open Lake DSL

package PhysProof where
  leanOptions := #[
    { name := `autoImplicit, value := .ofBool false }
  ]

lean_lib PhysProof

require mathlib from git
  "https://github.com/leanprover-community/mathlib4" @ "v4.30.0-rc1"
"#;
        let project = parse_lakefile_lean(lean).unwrap();
        assert_eq!(project.name, "PhysProof");
        assert_eq!(project.lean_libs.len(), 1);
        assert_eq!(project.lean_libs[0].name, "PhysProof");
        assert_eq!(project.dependencies.len(), 1);
        assert_eq!(project.dependencies[0].name, "mathlib");
        if let DepSource::Git { url, rev, .. } = &project.dependencies[0].source {
            assert!(url.contains("mathlib4"));
            assert_eq!(rev, "v4.30.0-rc1");
        } else {
            panic!("Expected Git dependency");
        }
        assert_eq!(project.format, LakefileFormat::Lean);
    }

    #[test]
    fn test_parse_lakefile_lean_empty_libs_for_dynamic() {
        // Dynamically constructed lakefile that regex cannot parse
        let lean = r#"
import Lake
open Lake DSL

package DynamicProject

-- lean_lib targets are generated dynamically
meta if get_config? enableFoo |>.getD false then
  lean_lib Foo
"#;
        let project = parse_lakefile_lean(lean).unwrap();
        assert_eq!(project.name, "DynamicProject");
        // The indented lean_lib should NOT be captured (regex requires line start)
        assert_eq!(project.lean_libs.len(), 0);
    }

    // --- discover_lake_project tests ---

    #[test]
    fn test_discover_lake_project_prefers_toml() {
        let dir = tempfile::tempdir().unwrap();
        std::fs::write(dir.path().join("lakefile.toml"), r#"
name = "FromToml"

[[lean_lib]]
name = "FromToml"
"#).unwrap();
        std::fs::write(dir.path().join("lakefile.lean"), r#"
import Lake
open Lake DSL
package FromLean
lean_lib FromLean
"#).unwrap();

        let project = discover_lake_project(dir.path()).unwrap();
        assert_eq!(project.name, "FromToml");
        assert_eq!(project.format, LakefileFormat::Toml);
    }

    #[test]
    fn test_discover_lake_project_error_no_lakefile() {
        let dir = tempfile::tempdir().unwrap();
        let result = discover_lake_project(dir.path());
        assert!(result.is_err());
        let err_msg = format!("{}", result.unwrap_err());
        assert!(err_msg.contains("No lakefile found"));
    }

    // --- parse_lean_toolchain tests ---

    #[test]
    fn test_parse_lean_toolchain_extracts_version() {
        let content = "leanprover/lean4:v4.30.0-rc1\n";
        let version = parse_lean_toolchain(content);
        assert_eq!(version, Some("leanprover/lean4:v4.30.0-rc1".to_string()));
    }

    #[test]
    fn test_parse_lean_toolchain_empty() {
        assert_eq!(parse_lean_toolchain(""), None);
        assert_eq!(parse_lean_toolchain("  \n  "), None);
    }

    // --- detect_feature_tier tests ---

    #[test]
    fn test_detect_feature_tier_bare_project() {
        let dir = tempfile::tempdir().unwrap();
        let tier = detect_feature_tier(dir.path());
        assert_eq!(tier.level, 1);
        assert!(!tier.has_sorry_db);
        assert!(!tier.has_contagion_db);
        assert!(!tier.has_audit_db);
        assert!(!tier.has_experimental);
        assert!(tier.upgrade_hints.iter().any(|h| h.contains(".sorry-db")));
    }

    #[test]
    fn test_detect_feature_tier_with_sorry_db() {
        let dir = tempfile::tempdir().unwrap();
        std::fs::write(dir.path().join(".sorry-db"), "{}").unwrap();
        let tier = detect_feature_tier(dir.path());
        assert_eq!(tier.level, 2);
        assert!(tier.has_sorry_db);
        assert!(!tier.has_contagion_db);
        assert!(tier.available_features.contains(&"burndown_charts".to_string()));
        assert!(tier.upgrade_hints.iter().any(|h| h.contains(".contagion-db")));
    }

    #[test]
    fn test_detect_feature_tier_full_dbs() {
        let dir = tempfile::tempdir().unwrap();
        std::fs::write(dir.path().join(".sorry-db"), "{}").unwrap();
        std::fs::write(dir.path().join(".contagion-db"), "{}").unwrap();
        std::fs::write(dir.path().join(".audit-db"), "{}").unwrap();
        let tier = detect_feature_tier(dir.path());
        assert_eq!(tier.level, 3);
        assert!(tier.has_sorry_db);
        assert!(tier.has_contagion_db);
        assert!(tier.has_audit_db);
        assert!(tier.available_features.contains(&"contagion_chains".to_string()));
        assert!(tier.available_features.contains(&"audit_findings".to_string()));
    }

    #[test]
    fn test_detect_feature_tier_with_experimental() {
        let dir = tempfile::tempdir().unwrap();
        std::fs::write(dir.path().join(".sorry-db"), "{}").unwrap();
        std::fs::write(dir.path().join(".contagion-db"), "{}").unwrap();
        std::fs::write(dir.path().join(".audit-db"), "{}").unwrap();
        // Create a .lean file with @experiment block
        std::fs::create_dir_all(dir.path().join("Src")).unwrap();
        std::fs::write(
            dir.path().join("Src/Test.lean"),
            "@[experiment \"test\"] def foo := 42"
        ).unwrap();
        let tier = detect_feature_tier(dir.path());
        assert_eq!(tier.level, 4);
        assert!(tier.has_experimental);
        assert!(tier.available_features.contains(&"experimental_data".to_string()));
        assert!(tier.upgrade_hints.is_empty());
    }

    #[test]
    fn test_detect_feature_tier_upgrade_hints_per_missing_tier() {
        // Tier 1: should hint about .sorry-db
        let dir1 = tempfile::tempdir().unwrap();
        let tier1 = detect_feature_tier(dir1.path());
        assert!(tier1.upgrade_hints.len() >= 1);
        assert!(tier1.upgrade_hints[0].contains(".sorry-db"));

        // Tier 2: should hint about .contagion-db and .audit-db
        let dir2 = tempfile::tempdir().unwrap();
        std::fs::write(dir2.path().join(".sorry-db"), "{}").unwrap();
        let tier2 = detect_feature_tier(dir2.path());
        assert!(tier2.upgrade_hints.iter().any(|h| h.contains(".contagion-db")));
        assert!(tier2.upgrade_hints.iter().any(|h| h.contains(".audit-db")));
    }

    // --- discover_lake_project with toolchain ---

    #[test]
    fn test_discover_lake_project_reads_toolchain() {
        let dir = tempfile::tempdir().unwrap();
        std::fs::write(dir.path().join("lakefile.toml"), r#"
name = "WithToolchain"

[[lean_lib]]
name = "WithToolchain"
"#).unwrap();
        std::fs::write(dir.path().join("lean-toolchain"), "leanprover/lean4:v4.30.0-rc1\n").unwrap();

        let project = discover_lake_project(dir.path()).unwrap();
        assert_eq!(project.lean_toolchain, Some("leanprover/lean4:v4.30.0-rc1".to_string()));
    }
}
