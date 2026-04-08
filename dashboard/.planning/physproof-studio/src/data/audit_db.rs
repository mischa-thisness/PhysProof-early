//! Parser for PhysProof `.audit-db` JSON files.
//!
//! The `.audit-db` records findings from the 21-dimension integrity audit:
//! true-placeholder fields, false statements, axiom traces, statement bugs,
//! and other issues. Findings have variable structure -- some entries have
//! severity and type, others (like bare axiom-trace entries) have neither.
//! Severity casing is inconsistent ("MEDIUM" vs "high") and must be normalized.

use serde::{Deserialize, Serialize};
use std::collections::HashMap;

/// Top-level structure of the `.audit-db` file.
#[derive(Serialize, Deserialize, Debug, Clone)]
pub struct AuditDb {
    pub generated: String,
    pub stats: AuditStats,
    pub findings: Vec<AuditFinding>,
}

/// Aggregate audit statistics.
#[derive(Serialize, Deserialize, Debug, Clone)]
pub struct AuditStats {
    pub total_findings: u32,
    pub critical: u32,
    pub high: u32,
    pub medium: u32,
    #[serde(default)]
    pub weak: u32,
    #[serde(default)]
    pub low: u32,
    pub files_audited: u32,
    pub files_with_findings: u32,
    pub files_clean: u32,
    #[serde(default)]
    pub integrity_avg: u32,
}

/// A single audit finding. Fields are variably present depending on finding type.
///
/// Some findings (like `axiom-trace`) have no severity or reason. Some findings
/// have no `type` field at all. The `extra` field captures all unrecognized keys.
#[derive(Serialize, Deserialize, Debug, Clone)]
pub struct AuditFinding {
    #[serde(default)]
    pub reason: Option<String>,
    /// Severity level, normalized to lowercase after parsing. None for findings
    /// that don't have a severity (e.g., bare axiom traces).
    #[serde(default)]
    pub severity: Option<String>,
    /// Finding type: "true-placeholder", "false-statement", "axiom-trace",
    /// "statement-bug", etc. None for minimal findings.
    #[serde(default, rename = "type")]
    pub finding_type: Option<String>,
    #[serde(default)]
    pub fix: Option<String>,
    pub file: String,
    pub line: u32,
    pub declaration: String,
    /// Forward-compatible: captures extra fields like `axioms`, `target`, etc.
    #[serde(flatten)]
    pub extra: HashMap<String, serde_json::Value>,
}

/// Parse an `.audit-db` JSON file from the given path.
///
/// Post-processing: normalizes `severity` to lowercase on every finding
/// to handle inconsistent casing in the source file.
#[cfg(not(target_arch = "wasm32"))]
pub fn parse_audit_db(path: &std::path::Path) -> Result<AuditDb, super::DataError> {
    let contents = std::fs::read_to_string(path)?;
    let mut db: AuditDb = serde_json::from_str(&contents)?;

    // Normalize severity casing: "MEDIUM" -> "medium", "HIGH" -> "high"
    for finding in &mut db.findings {
        if let Some(ref sev) = finding.severity {
            finding.severity = Some(sev.to_lowercase());
        }
    }

    Ok(db)
}
