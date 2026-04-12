//! Parser for `NARRATIVE` and `REFERENCES` blocks in PhysProof Lean4 source files.
//!
//! Extracts literate proof documents from block comments of the form:
//! ```text
//! /- NARRATIVE
//! This file validates the electroweak sector...
//! -/
//! ```
//!
//! And structured paper references from:
//! ```text
//! /- REFERENCES
//! PAPER: Author, "Title", Journal (Year)
//!   url: https://...
//!   doi: 10.xxx/yyy
//!   cited_by: 35
//!   "Summary text"
//! -/
//! ```
//!
//! Each file with a NARRATIVE block produces a `NarrativeDocument` with the
//! prose text and any co-located REFERENCES parsed into `PaperReference` entries.

use serde::{Deserialize, Serialize};
use std::path::Path;

use super::DataError;

/// A structured reference to a published paper or textbook.
///
/// Parsed from `/- REFERENCES ... -/` blocks in Lean source files.
/// Each entry starts with `PAPER:` or `TEXTBOOK:` and carries citation
/// metadata (URL, DOI, cited-by count) plus a one-line summary.
#[derive(Serialize, Deserialize, Debug, Clone)]
pub struct PaperReference {
    /// "PAPER" or "TEXTBOOK"
    pub kind: String,
    pub title: String,
    pub url: String,
    pub doi: String,
    pub cited_by: Option<u32>,
    pub summary: String,
}

/// A literate proof document parsed from NARRATIVE and REFERENCES blocks.
///
/// Contains the prose text from the NARRATIVE block (raw markdown with
/// inline math `$...$` and display math `$$...$$`) and any co-located
/// paper references from the REFERENCES block.
#[derive(Serialize, Deserialize, Debug, Clone)]
pub struct NarrativeDocument {
    /// Source file path relative to project root.
    pub file: String,
    /// Document title derived from filename or module path.
    pub title: String,
    /// Raw prose from the NARRATIVE block (markdown with KaTeX math).
    pub narrative_text: String,
    /// Parsed paper references from the co-located REFERENCES block.
    pub references: Vec<PaperReference>,
}

/// Find the end of a nesting-aware block comment starting after the opening `/-`.
///
/// Returns the byte offset (relative to the input) where the closing `-/` begins,
/// or `None` if the block is never closed. Handles nested `/- ... -/` pairs.
fn find_block_end(content: &str) -> Option<usize> {
    let mut depth: i32 = 1;
    let bytes = content.as_bytes();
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
                return Some(i);
            }
            i += 2;
            continue;
        }
        i += 1;
    }
    None
}

/// Extract the NARRATIVE block content from a Lean file.
///
/// Looks for `/- NARRATIVE` and extracts the content up to the matching `-/`,
/// using nesting-aware depth tracking.
fn extract_narrative_block(content: &str) -> Option<String> {
    let marker = "/- NARRATIVE";
    let start = content.find(marker)?;
    let text_start = start + marker.len();
    find_block_end(&content[text_start..])
        .map(|end| content[text_start..text_start + end].trim().to_string())
}

/// Extract the REFERENCES block content from a Lean file.
///
/// Looks for `/- REFERENCES` and extracts the content up to the matching `-/`.
fn extract_references_block(content: &str) -> Option<String> {
    let marker = "/- REFERENCES";
    let start = content.find(marker)?;
    let text_start = start + marker.len();
    find_block_end(&content[text_start..])
        .map(|end| content[text_start..text_start + end].trim().to_string())
}

/// Parse structured PAPER/TEXTBOOK entries from a REFERENCES block.
///
/// Each entry starts with `PAPER:` or `TEXTBOOK:` on a new line, followed
/// by indented metadata lines (`url:`, `doi:`, `cited_by:`) and a quoted
/// summary string. Unknown fields are ignored (T-08-02).
fn parse_references(block: &str) -> Vec<PaperReference> {
    let mut refs = Vec::new();
    let mut current: Option<PaperReference> = None;

    for line in block.lines() {
        let trimmed = line.trim();

        // New reference entry
        if trimmed.starts_with("PAPER:") || trimmed.starts_with("TEXTBOOK:") {
            // Flush previous
            if let Some(r) = current.take() {
                refs.push(r);
            }
            let (kind, rest) = if let Some(rest) = trimmed.strip_prefix("PAPER:") {
                ("PAPER".to_string(), rest.trim().to_string())
            } else if let Some(rest) = trimmed.strip_prefix("TEXTBOOK:") {
                ("TEXTBOOK".to_string(), rest.trim().to_string())
            } else {
                continue;
            };
            current = Some(PaperReference {
                kind,
                title: rest,
                url: String::new(),
                doi: String::new(),
                cited_by: None,
                summary: String::new(),
            });
            continue;
        }

        // Metadata lines within a reference entry
        if let Some(ref mut r) = current {
            if let Some(val) = trimmed.strip_prefix("url:") {
                r.url = val.trim().to_string();
            } else if let Some(val) = trimmed.strip_prefix("doi:") {
                r.doi = val.trim().to_string();
            } else if let Some(val) = trimmed.strip_prefix("cited_by:") {
                r.cited_by = val.trim().parse::<u32>().ok();
            } else if trimmed.starts_with('"') && trimmed.ends_with('"') && trimmed.len() >= 2 {
                r.summary = trimmed[1..trimmed.len() - 1].to_string();
            }
        }
    }

    // Flush last entry
    if let Some(r) = current.take() {
        refs.push(r);
    }

    refs
}

/// Derive a document title from a file path.
///
/// Extracts the filename without extension (e.g., "WBosonTest" from
/// "PhysProof/Validation/WBosonTest.lean").
fn title_from_path(file_path: &str) -> String {
    Path::new(file_path)
        .file_stem()
        .and_then(|s| s.to_str())
        .unwrap_or("Untitled")
        .to_string()
}

/// Parse all NARRATIVE and REFERENCES blocks from `.lean` files in the project directory.
///
/// Glob scans `{project_dir}/**/*.lean` for files containing NARRATIVE blocks.
/// For each match, also extracts any co-located REFERENCES block. Files without
/// NARRATIVE blocks are skipped.
///
/// Per T-08-04: path validation ensures all scanned files are within project_dir.
#[cfg(feature = "server")]
pub fn parse_narratives(project_dir: &Path) -> Result<Vec<NarrativeDocument>, DataError> {
    let pattern = format!("{}/**/*.lean", project_dir.display());
    let mut documents = Vec::new();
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

        if let Some(narrative_text) = extract_narrative_block(&content) {
            let relative = path
                .strip_prefix(project_dir)
                .unwrap_or(&path)
                .to_string_lossy()
                .to_string();

            let references = extract_references_block(&content)
                .map(|block| parse_references(&block))
                .unwrap_or_default();

            documents.push(NarrativeDocument {
                title: title_from_path(&relative),
                file: relative,
                narrative_text,
                references,
            });
        }
    }

    // Sort by file path for stable ordering
    documents.sort_by(|a, b| a.file.cmp(&b.file));

    Ok(documents)
}

#[cfg(test)]
mod tests {
    use super::*;

    const WBOSON_NARRATIVE: &str = r#"Some preamble text
/- NARRATIVE
This file validates the electroweak sector of the Standard Model by encoding the CMS W
boson mass $m_W = 80.3602 \pm 0.0099$ GeV (2024) and the LEP Z boson mass.
-/

/- REFERENCES
PAPER: CMS Collaboration, "High-precision measurement of the W boson mass", arXiv:2412.13872 (2024)
  url: https://doi.org/10.48550/arXiv.2412.13872
  doi: 10.48550/arXiv.2412.13872
  cited_by: 35
  "CMS W mass: m_W = 80.3602 +- 0.0099 GeV, resolving CDF anomaly"

PAPER: PDG 2024, Workman et al., "Review of Particle Physics", PTEP 2022, 083C01
  url: https://pdg.lbl.gov/
  doi: 10.1093/ptep/ptac097
  cited_by: 8000
  "Z boson mass world average: m_Z = 91.1876 +- 0.0021 GeV from LEP"
-/
"#;

    #[test]
    fn test_extract_narrative_block() {
        let block = extract_narrative_block(WBOSON_NARRATIVE);
        assert!(block.is_some());
        let text = block.unwrap();
        assert!(text.contains("electroweak sector"));
        assert!(text.contains("$m_W = 80.3602"));
    }

    #[test]
    fn test_extract_references_block() {
        let block = extract_references_block(WBOSON_NARRATIVE);
        assert!(block.is_some());
        let text = block.unwrap();
        assert!(text.contains("CMS Collaboration"));
        assert!(text.contains("PDG 2024"));
    }

    #[test]
    fn test_parse_references() {
        let block = extract_references_block(WBOSON_NARRATIVE).unwrap();
        let refs = parse_references(&block);
        assert_eq!(refs.len(), 2);

        assert_eq!(refs[0].kind, "PAPER");
        assert!(refs[0].title.contains("CMS Collaboration"));
        assert_eq!(refs[0].doi, "10.48550/arXiv.2412.13872");
        assert_eq!(refs[0].cited_by, Some(35));
        assert!(refs[0].summary.contains("resolving CDF anomaly"));

        assert_eq!(refs[1].kind, "PAPER");
        assert!(refs[1].title.contains("PDG 2024"));
        assert_eq!(refs[1].cited_by, Some(8000));
    }

    #[test]
    fn test_textbook_reference() {
        let fixture = r#"/- REFERENCES
TEXTBOOK: Taylor, "An Introduction to Error Analysis", 2nd ed. (1997)
  url: https://www.uscibooks.com/taylornb.htm
  doi: 10.1063/1.882103
  cited_by: 6200
  "Standard treatment of measurement uncertainty"
-/"#;
        let block = extract_references_block(fixture).unwrap();
        let refs = parse_references(&block);
        assert_eq!(refs.len(), 1);
        assert_eq!(refs[0].kind, "TEXTBOOK");
        assert!(refs[0].title.contains("Taylor"));
    }

    #[test]
    fn test_nested_narrative() {
        let fixture = r#"/- NARRATIVE
Outer text /- nested comment -/ more outer text.
-/"#;
        let block = extract_narrative_block(fixture);
        assert!(block.is_some());
        let text = block.unwrap();
        assert!(text.contains("Outer text"));
        assert!(text.contains("more outer text"));
    }

    #[test]
    fn test_no_narrative() {
        let content = "-- Just a regular Lean file\ndef foo := 42\n";
        assert!(extract_narrative_block(content).is_none());
    }

    #[test]
    fn test_no_references() {
        let content = "/- NARRATIVE\nSome text.\n-/\n";
        assert!(extract_references_block(content).is_none());
    }

    #[test]
    fn test_title_from_path() {
        assert_eq!(
            title_from_path("PhysProof/Validation/WBosonTest.lean"),
            "WBosonTest"
        );
        assert_eq!(title_from_path("Measurement.lean"), "Measurement");
        assert_eq!(title_from_path(""), "Untitled");
    }
}
