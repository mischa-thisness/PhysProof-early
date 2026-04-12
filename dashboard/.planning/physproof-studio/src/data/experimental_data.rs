//! Parser for `@experiment` blocks in PhysProof Lean4 source files.
//!
//! Extracts experimental measurement entries from block comments of the form:
//! ```text
//! /- @experiment
//! - name: w_boson_mass_cms
//!   display_name: "W boson mass (CMS 2024)"
//!   value: 80.3602
//!   ...
//! -/
//! ```
//!
//! Each entry produces an `ExperimentEntry` with measurement value, uncertainty,
//! PASS/FAIL status, citation metadata (DOI, lab, year), and source file path.
//! The parser uses nesting-depth-aware block comment extraction per RESEARCH.md
//! Pitfall 1 (Lean4 block comments nest).

use serde::{Deserialize, Serialize};
use std::path::Path;

use super::DataError;

/// A single experimental measurement entry parsed from an `@experiment` block.
///
/// Contains the measured value with uncertainty, PASS/FAIL verification status,
/// and full citation metadata (DOI, lab, year). Values are f64 display values
/// (not the exact rationals used in Lean proofs) per RESEARCH.md Pitfall 2.
#[derive(Serialize, Deserialize, Debug, Clone)]
pub struct ExperimentEntry {
    pub name: String,
    pub display_name: String,
    pub lean_def: String,
    pub value: f64,
    pub uncertainty: f64,
    pub unit: String,
    pub theory_bound: String,
    pub theory_bound_name: String,
    pub pass: bool,
    pub reference: String,
    pub doi: String,
    pub year: u32,
    pub lab: String,
    /// Source file where this experiment was defined (relative to project root).
    pub source_file: String,
}

/// Aggregated experimental data from all `@experiment` blocks in the project.
#[derive(Serialize, Deserialize, Debug, Clone)]
pub struct ExperimentalData {
    pub entries: Vec<ExperimentEntry>,
    pub pass_count: usize,
    pub fail_count: usize,
    pub total_count: usize,
    pub generated: String,
}

/// Extract the `@experiment` block content from a Lean file.
///
/// Finds `/- @experiment` and tracks nesting depth (Lean4 block comments nest:
/// `/- outer /- inner -/ still outer -/`). Returns the content between the
/// opening marker and the depth-0 closing `-/`.
fn extract_experiment_block(content: &str) -> Option<String> {
    let start_marker = "/- @experiment";
    let start = content.find(start_marker)?;
    let block_start = start + start_marker.len();
    let mut depth: i32 = 1;
    let bytes = content[block_start..].as_bytes();
    let len = bytes.len();
    let mut i = 0;
    while i < len.saturating_sub(1) {
        if bytes[i] == b'/' && bytes[i + 1] == b'-' {
            depth += 1;
            i += 2;
            continue;
        } else if bytes[i] == b'-' && bytes[i + 1] == b'/' {
            depth -= 1;
            if depth == 0 {
                return Some(content[block_start..block_start + i].to_string());
            }
            i += 2;
            continue;
        }
        i += 1;
    }
    None
}

/// Parse individual experiment entries from an `@experiment` block.
///
/// Entries are delimited by `- name:` lines. Within each entry, key-value
/// pairs are extracted from `key: value` lines. Unknown keys are ignored
/// (T-08-01: tamper-resistant by explicit field extraction).
fn parse_experiment_entries(block: &str, source_file: &str) -> Vec<ExperimentEntry> {
    let mut entries = Vec::new();
    let mut current_fields: Option<std::collections::HashMap<String, String>> = None;

    for line in block.lines() {
        let trimmed = line.trim();

        // Entry delimiter: `- name: value`
        if trimmed.starts_with("- name:") {
            // Flush previous entry
            if let Some(fields) = current_fields.take() {
                if let Some(entry) = build_entry(&fields, source_file) {
                    entries.push(entry);
                }
            }
            let mut fields = std::collections::HashMap::new();
            if let Some(val) = trimmed.strip_prefix("- name:") {
                fields.insert("name".to_string(), val.trim().to_string());
            }
            current_fields = Some(fields);
            continue;
        }

        // Key-value pairs within an entry
        if let Some(ref mut fields) = current_fields {
            if let Some((key, val)) = parse_kv_line(trimmed) {
                fields.insert(key, val);
            }
        }
    }

    // Flush last entry
    if let Some(fields) = current_fields.take() {
        if let Some(entry) = build_entry(&fields, source_file) {
            entries.push(entry);
        }
    }

    entries
}

/// Parse a single `key: value` line, stripping surrounding quotes from values.
fn parse_kv_line(line: &str) -> Option<(String, String)> {
    let colon_pos = line.find(':')?;
    let key = line[..colon_pos].trim().to_string();
    let val = line[colon_pos + 1..].trim().to_string();
    // Strip surrounding double quotes
    let val = if val.starts_with('"') && val.ends_with('"') && val.len() >= 2 {
        val[1..val.len() - 1].to_string()
    } else {
        val
    };
    if key.is_empty() {
        return None;
    }
    Some((key, val))
}

/// Build an `ExperimentEntry` from parsed key-value fields.
///
/// Returns `None` if the required `name` field is missing. All other fields
/// default to empty/zero if not present. Malformed numeric values default to 0.
fn build_entry(
    fields: &std::collections::HashMap<String, String>,
    source_file: &str,
) -> Option<ExperimentEntry> {
    let name = fields.get("name")?.clone();
    if name.is_empty() {
        return None;
    }

    Some(ExperimentEntry {
        name,
        display_name: fields.get("display_name").cloned().unwrap_or_default(),
        lean_def: fields.get("lean_def").cloned().unwrap_or_default(),
        value: fields
            .get("value")
            .and_then(|v| v.parse::<f64>().ok())
            .unwrap_or(0.0),
        uncertainty: fields
            .get("uncertainty")
            .and_then(|v| v.parse::<f64>().ok())
            .unwrap_or(0.0),
        unit: fields.get("unit").cloned().unwrap_or_default(),
        theory_bound: fields.get("theory_bound").cloned().unwrap_or_default(),
        theory_bound_name: fields.get("theory_bound_name").cloned().unwrap_or_default(),
        pass: fields
            .get("pass")
            .map(|v| v.trim() == "true")
            .unwrap_or(false),
        reference: fields.get("reference").cloned().unwrap_or_default(),
        doi: fields.get("doi").cloned().unwrap_or_default(),
        year: fields
            .get("year")
            .and_then(|v| v.parse::<u32>().ok())
            .unwrap_or(0),
        lab: fields.get("lab").cloned().unwrap_or_default(),
        source_file: source_file.to_string(),
    })
}

/// Parse all `@experiment` blocks from `.lean` files in the project directory.
///
/// Glob scans `{project_dir}/**/*.lean` for files containing `/- @experiment`,
/// extracts each block with nesting-aware parsing, and collects all entries
/// into an `ExperimentalData` result.
///
/// Per T-08-04: path validation ensures all scanned files are within project_dir.
#[cfg(feature = "server")]
pub fn parse_experimental_data(project_dir: &Path) -> Result<ExperimentalData, DataError> {
    let pattern = format!("{}/**/*.lean", project_dir.display());
    let mut entries = Vec::new();
    let lake_dir = project_dir.join(".lake");

    for path_result in glob::glob(&pattern).map_err(|e| DataError::Format(e.to_string()))? {
        let path = path_result.map_err(|e| DataError::Io(e.into_error()))?;

        // T-08-04: Validate path is within project directory
        if !path.starts_with(project_dir) {
            continue;
        }

        // Skip .lake/ dependency tree
        if path.starts_with(&lake_dir) {
            continue;
        }

        let content = match std::fs::read_to_string(&path) {
            Ok(c) => c,
            Err(e) => {
                log::warn!("Failed to read {}: {}", path.display(), e);
                continue;
            }
        };

        if let Some(block) = extract_experiment_block(&content) {
            let relative = path
                .strip_prefix(project_dir)
                .unwrap_or(&path)
                .to_string_lossy()
                .to_string();
            let parsed = parse_experiment_entries(&block, &relative);
            entries.extend(parsed);
        }
    }

    let pass_count = entries.iter().filter(|e| e.pass).count();
    let fail_count = entries.iter().filter(|e| !e.pass).count();
    let total_count = entries.len();

    Ok(ExperimentalData {
        entries,
        pass_count,
        fail_count,
        total_count,
        generated: chrono::Utc::now().to_rfc3339(),
    })
}

#[cfg(test)]
mod tests {
    use super::*;

    const WBOSON_FIXTURE: &str = r#"/- @experiment
- name: w_boson_mass_cms
  display_name: "W boson mass (CMS 2024)"
  lean_def: w_boson_mass_cms
  value: 80.3602
  uncertainty: 0.0099
  unit: "GeV"
  theory_bound: "[80.2, 80.5]"
  theory_bound_name: "SM prediction"
  pass: true
  reference: "CMS Collaboration, arXiv:2412.13872 (2024), submitted to Nature"
  doi: "10.48550/arXiv.2412.13872"
  year: 2024
  lab: "CERN CMS"
- name: z_boson_mass_pdg
  display_name: "Z boson mass (PDG 2024)"
  lean_def: z_boson_mass_pdg
  value: 91.1876
  uncertainty: 0.0021
  unit: "GeV"
  theory_bound: "[91.0, 91.3]"
  theory_bound_name: "LEP precision"
  pass: true
  reference: "PDG 2024, Workman et al. (PTEP 2022, 083C01)"
  doi: "10.1093/ptep/ptac097"
  year: 2024
  lab: "LEP/PDG"
-/
"#;

    #[test]
    fn test_extract_experiment_block() {
        let block = extract_experiment_block(WBOSON_FIXTURE);
        assert!(block.is_some());
        let block = block.unwrap();
        assert!(block.contains("w_boson_mass_cms"));
        assert!(block.contains("z_boson_mass_pdg"));
    }

    #[test]
    fn test_parse_two_entries() {
        let block = extract_experiment_block(WBOSON_FIXTURE).unwrap();
        let entries = parse_experiment_entries(&block, "PhysProof/Validation/WBosonTest.lean");
        assert_eq!(entries.len(), 2);

        let w = &entries[0];
        assert_eq!(w.name, "w_boson_mass_cms");
        assert_eq!(w.display_name, "W boson mass (CMS 2024)");
        assert!((w.value - 80.3602).abs() < 1e-6);
        assert!((w.uncertainty - 0.0099).abs() < 1e-6);
        assert_eq!(w.unit, "GeV");
        assert!(w.pass);
        assert_eq!(w.year, 2024);
        assert_eq!(w.lab, "CERN CMS");
        assert_eq!(w.doi, "10.48550/arXiv.2412.13872");
        assert_eq!(
            w.source_file,
            "PhysProof/Validation/WBosonTest.lean"
        );

        let z = &entries[1];
        assert_eq!(z.name, "z_boson_mass_pdg");
        assert!((z.value - 91.1876).abs() < 1e-6);
        assert!(z.pass);
    }

    #[test]
    fn test_pass_false() {
        let fixture = r#"/- @experiment
- name: failing_test
  value: 1.0
  pass: false
-/
"#;
        let block = extract_experiment_block(fixture).unwrap();
        let entries = parse_experiment_entries(&block, "test.lean");
        assert_eq!(entries.len(), 1);
        assert!(!entries[0].pass);
    }

    #[test]
    fn test_nested_comment() {
        let fixture = r#"/- @experiment
/- This is a nested comment -/
- name: nested_test
  value: 42.0
  pass: true
-/
"#;
        let block = extract_experiment_block(fixture).unwrap();
        let entries = parse_experiment_entries(&block, "test.lean");
        assert_eq!(entries.len(), 1);
        assert_eq!(entries[0].name, "nested_test");
    }

    #[test]
    fn test_no_experiment_block() {
        let content = "-- Just a regular Lean file\ndef foo := 42\n";
        assert!(extract_experiment_block(content).is_none());
    }

    #[test]
    fn test_malformed_entry_skipped() {
        let fixture = r#"/- @experiment
- name:
  value: not_a_number
-/
"#;
        let block = extract_experiment_block(fixture).unwrap();
        let entries = parse_experiment_entries(&block, "test.lean");
        // Empty name is skipped
        assert_eq!(entries.len(), 0);
    }
}
