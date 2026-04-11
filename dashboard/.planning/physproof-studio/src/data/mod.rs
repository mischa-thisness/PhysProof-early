pub mod agent_types;
pub mod sorry_db;
pub mod contagion_db;
pub mod audit_db;
pub mod proof_metrics_db;
pub mod graph_data;
pub mod journal;
pub mod schema;
pub mod experimental_data;
pub mod narrative;
pub mod kolmogorov_density;
pub mod lake_project;
pub mod generic_sorry;

/// Location of a build error/warning, parsed from lake build output.
///
/// Per D-12: stored as navigation targets for Phase 5 editor integration.
/// Shared between server (build.rs parses these) and client (terminal.rs
/// stores them on click).
#[derive(Clone, Debug, serde::Serialize, serde::Deserialize)]
pub struct BuildErrorLocation {
    pub file: String,
    pub line: u32,
    pub column: u32,
    pub message: String,
    /// "error" | "warning" | "info"
    pub severity: String,
}

#[derive(Debug)]
pub enum DataError {
    Io(std::io::Error),
    Parse(serde_json::Error),
    Format(String),
}

impl From<std::io::Error> for DataError {
    fn from(e: std::io::Error) -> Self {
        DataError::Io(e)
    }
}

impl From<serde_json::Error> for DataError {
    fn from(e: serde_json::Error) -> Self {
        DataError::Parse(e)
    }
}

impl std::fmt::Display for DataError {
    fn fmt(&self, f: &mut std::fmt::Formatter) -> std::fmt::Result {
        match self {
            DataError::Io(e) => write!(f, "IO error: {}", e),
            DataError::Parse(e) => write!(f, "Parse error: {}", e),
            DataError::Format(msg) => write!(f, "Format error: {}", msg),
        }
    }
}

impl std::error::Error for DataError {}
