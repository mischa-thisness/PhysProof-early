//! Parser for PhysProof `.contagion-db` JSON files.
//!
//! The `.contagion-db` tracks sorry "contagion" -- definitions that use `sorry`
//! in their body, poisoning every downstream declaration that depends on their
//! value. Chains are ranked by severity (critical/high/medium/low) based on
//! how many downstream declarations are affected.

use serde::{Deserialize, Serialize};

/// Top-level structure of the `.contagion-db` file.
#[derive(Serialize, Deserialize, Debug, Clone)]
pub struct ContagionDb {
    pub generated: String,
    pub stats: ContagionStats,
    pub chains: Vec<ContagionChain>,
    /// Milestone-level contagion tracking.
    #[serde(default)]
    pub milestones: Vec<serde_json::Value>,
}

/// Aggregate contagion statistics.
#[derive(Serialize, Deserialize, Debug, Clone)]
pub struct ContagionStats {
    pub sorry_definitions: u32,
    pub total_downstream_poisoned: u32,
    pub critical: u32,
    pub high: u32,
    pub medium: u32,
    pub low: u32,
}

/// A single contagion chain rooted at a sorry'd definition.
#[derive(Serialize, Deserialize, Debug, Clone)]
pub struct ContagionChain {
    pub name: String,
    pub file: String,
    pub line: u32,
    pub kind: String,
    pub direct_users: u32,
    pub downstream_poisoned: u32,
    /// "critical" | "high" | "medium" | "low"
    pub severity: String,
    #[serde(default)]
    pub direct_user_names: Vec<String>,
}

/// Parse a `.contagion-db` JSON file from the given path.
#[cfg(not(target_arch = "wasm32"))]
pub fn parse_contagion_db(path: &std::path::Path) -> Result<ContagionDb, super::DataError> {
    let contents = std::fs::read_to_string(path)?;
    let db: ContagionDb = serde_json::from_str(&contents)?;
    Ok(db)
}
