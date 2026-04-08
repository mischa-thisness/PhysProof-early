pub mod sorry_db;
pub mod contagion_db;
pub mod audit_db;
pub mod proof_metrics_db;
pub mod journal;
pub mod schema;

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
