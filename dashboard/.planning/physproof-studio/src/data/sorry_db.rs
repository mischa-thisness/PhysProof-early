//! Parser for PhysProof `.sorry-db` JSON files.
//!
//! The `.sorry-db` tracks every `sorry` in the Lean4 codebase: its location,
//! status (open/done/stuck), difficulty rating, proof strategies, and full
//! attempt history across sessions. Typically 1.5MB with 650+ entries.

use serde::{Deserialize, Deserializer, Serialize};
use std::collections::HashMap;

/// Top-level structure of the `.sorry-db` file.
#[derive(Serialize, Deserialize, Debug, Clone)]
pub struct SorryDb {
    pub generated: String,
    pub stats: SorryStats,
    pub sorrys: Vec<SorryEntry>,
}

/// Aggregate statistics across all sorry entries.
#[derive(Serialize, Deserialize, Debug, Clone)]
pub struct SorryStats {
    pub total: u32,
    pub total_sorry_tokens: u32,
    pub done: u32,
    pub vacuous: u32,
    pub ready: u32,
    pub blocked: u32,
    pub stuck: u32,
    pub in_progress: u32,
    #[serde(default)]
    pub phases: HashMap<String, PhaseStats>,
}

/// Per-phase breakdown of sorry counts.
#[derive(Serialize, Deserialize, Debug, Clone)]
pub struct PhaseStats {
    pub open: u32,
    pub done: u32,
    pub open_tokens: u32,
    pub done_tokens: u32,
}

/// A single sorry entry with full metadata and attempt history.
#[derive(Serialize, Deserialize, Debug, Clone)]
pub struct SorryEntry {
    pub file: String,
    pub line: u32,
    pub name: String,
    pub kind: String,
    pub decl_name: String,
    /// "done" | "open" | "stuck"
    pub status: String,
    /// "trivial" | "easy" | "medium" | "hard" | "research"
    pub difficulty: String,
    pub sorry_count: u32,
    pub description: String,
    pub strategy: String,
    pub reference: String,
    /// Can be a number (0, 50) or a range string ("200-400").
    #[serde(deserialize_with = "deserialize_estimated_lines")]
    pub estimated_lines: String,
    #[serde(default)]
    pub blocked_by: Vec<String>,
    #[serde(default)]
    pub blocks: Vec<String>,
    pub attempts: u32,
    #[serde(default)]
    pub last_attempt: Option<String>,
    #[serde(default)]
    pub last_attempt_notes: Option<String>,
    #[serde(default)]
    pub tags: Vec<String>,
    #[serde(default)]
    pub attempt_history: Vec<AttemptRecord>,
    /// Forward-compatible: captures fields added in future schema versions.
    #[serde(flatten)]
    pub extra: HashMap<String, serde_json::Value>,
}

/// A record of a single proof attempt within a session.
#[derive(Serialize, Deserialize, Debug, Clone)]
pub struct AttemptRecord {
    pub session: u32,
    pub strategy: String,
    /// "success" | "fail"
    pub result: String,
    #[serde(default)]
    pub reason: String,
    #[serde(default)]
    pub timestamp: Option<String>,
    #[serde(default)]
    pub source: Option<String>,
}

/// Custom deserializer for `estimated_lines` which can be either a JSON number
/// (e.g., `0`, `50`) or a JSON string (e.g., `"200-400"`).
fn deserialize_estimated_lines<'de, D>(deserializer: D) -> Result<String, D::Error>
where
    D: Deserializer<'de>,
{
    let value: serde_json::Value = serde_json::Value::deserialize(deserializer)?;
    match value {
        serde_json::Value::Number(n) => Ok(n.to_string()),
        serde_json::Value::String(s) => Ok(s),
        _ => Ok(String::new()),
    }
}

/// Parse a `.sorry-db` JSON file from the given path.
///
/// Returns `DataError::Io` if the file cannot be read, or `DataError::Parse`
/// if the JSON is malformed or doesn't match the expected schema.
#[cfg(not(target_arch = "wasm32"))]
pub fn parse_sorry_db(path: &std::path::Path) -> Result<SorryDb, super::DataError> {
    let contents = std::fs::read_to_string(path)?;
    let db: SorryDb = serde_json::from_str(&contents)?;
    Ok(db)
}
