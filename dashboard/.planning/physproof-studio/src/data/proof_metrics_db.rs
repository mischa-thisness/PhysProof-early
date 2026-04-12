//! Parser for PhysProof `.proof-metrics-db` JSON files.
//!
//! The `.proof-metrics-db` is a JSON array of timestamped snapshots. Early
//! entries use `"?"` as a placeholder for unknown values (before the metrics
//! system was fully operational). The custom deserializer maps `"?"` to `None`.

use serde::{Deserialize, Serialize};

/// Wrapper for the proof metrics array.
#[derive(Serialize, Deserialize, Debug, Clone)]
pub struct ProofMetrics {
    pub entries: Vec<MetricsSnapshot>,
}

/// A single timestamped metrics snapshot.
#[derive(Serialize, Deserialize, Debug, Clone)]
pub struct MetricsSnapshot {
    pub timestamp: String,
    #[serde(deserialize_with = "deserialize_optional_string_or_question")]
    pub proved: Option<String>,
    #[serde(deserialize_with = "deserialize_optional_string_or_question")]
    pub avg_depth: Option<String>,
    #[serde(deserialize_with = "deserialize_optional_string_or_question")]
    pub max_depth: Option<String>,
    #[serde(deserialize_with = "deserialize_optional_string_or_question")]
    pub max_name: Option<String>,
    #[serde(deserialize_with = "deserialize_optional_string_or_question")]
    pub noncomputable_defs: Option<String>,
}

/// Custom deserializer that maps `"?"` and `null` to `None` and any other string to `Some(s)`.
///
/// This handles the proof-metrics-db format where early entries (before the
/// metrics system was fully operational) use `"?"` as a placeholder.
fn deserialize_optional_string_or_question<'de, D>(
    deserializer: D,
) -> Result<Option<String>, D::Error>
where
    D: serde::Deserializer<'de>,
{
    let opt: Option<String> = Option::deserialize(deserializer)?;
    match opt {
        None => Ok(None),
        Some(s) if s == "?" => Ok(None),
        Some(s) => Ok(Some(s)),
    }
}

/// Parse a `.proof-metrics-db` JSON file from the given path.
///
/// The file is a JSON array at the top level (not an object), so we
/// deserialize as `Vec<MetricsSnapshot>` and wrap in `ProofMetrics`.
#[cfg(not(target_arch = "wasm32"))]
pub fn parse_proof_metrics(path: &std::path::Path) -> Result<ProofMetrics, super::DataError> {
    let contents = std::fs::read_to_string(path)?;
    let entries: Vec<MetricsSnapshot> = serde_json::from_str(&contents)?;
    Ok(ProofMetrics { entries })
}
