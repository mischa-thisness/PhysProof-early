//! Parser for PhysProof session journal markdown files (JOURNAL/session-*.md).
//!
//! Each session journal records the goal, proofs achieved, sorry status changes,
//! files modified, and lessons learned. Format evolved over 155+ sessions with
//! both rich multi-agent sessions and minimal auto-generated placeholders.
//!
//! Structs are always available; filesystem functions (`parse_all_journals`)
//! are gated behind `#[cfg(feature = "server")]`.

use regex::Regex;
use serde::{Deserialize, Serialize};
use std::path::Path;

/// Parsed data from a single session journal.
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct SessionJournal {
    pub session_number: u32,
    pub date: String,
    /// Subtitle after date, e.g. "BF Turing completeness goes sorry-free"
    pub title: Option<String>,
    /// Content from ## Goal section
    pub goal: String,
    /// Items from ## What we proved (names/descriptions)
    pub proofs: Vec<String>,
    /// Items from ## What we advanced but didn't complete
    pub advanced: Vec<String>,
    /// From ## Sorry status changes
    pub sorry_changes: Vec<SorryChange>,
    /// From ## Files modified
    pub files_modified: Vec<String>,
    /// Extracted from header if present (e.g. "Parallel: 8 agents")
    pub parallel_agents: Option<u32>,
}

/// A single sorry status transition.
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct SorryChange {
    pub name: String,
    pub from_status: String,
    pub to_status: String,
}

/// Placeholder/auto-generated text patterns to filter out.
const PLACEHOLDER_PATTERNS: &[&str] = &[
    "(Review agent transcripts",
    "(Fill in details",
    "(Pending review",
    "(Auto-generated",
    "(To be completed",
];

/// Check if a line is auto-generated placeholder text.
fn is_placeholder(line: &str) -> bool {
    let trimmed = line.trim();
    PLACEHOLDER_PATTERNS.iter().any(|p| trimmed.starts_with(p))
}

/// Parse a session journal from its raw markdown content.
///
/// Returns `DataError::Format` if the header line cannot be parsed
/// (missing `# Session NNN` pattern).
pub fn parse_session_journal(content: &str) -> Result<SessionJournal, super::DataError> {
    // Parse header: # Session NNN — YYYY-MM-DD [optional (Parallel: N agents)] [optional — "title"]
    let header_re = Regex::new(
        r#"^# Session (\d+)\s*(?:—|--)\s*(\d{4}-\d{2}-\d{2})"#
    ).unwrap();

    let first_line = content.lines().next().unwrap_or("");
    let header_caps = header_re.captures(first_line).ok_or_else(|| {
        super::DataError::Format(format!(
            "missing session header: expected '# Session NNN — YYYY-MM-DD', got: '{}'",
            first_line
        ))
    })?;

    let session_number: u32 = header_caps[1].parse().map_err(|_| {
        super::DataError::Format("invalid session number".to_string())
    })?;
    let date = header_caps[2].to_string();

    // Extract parallel agent count
    let parallel_re = Regex::new(r"\(Parallel:\s*(\d+)\s*agents?\)").unwrap();
    let parallel_agents = parallel_re
        .captures(first_line)
        .and_then(|c| c[1].parse::<u32>().ok());

    // Extract title (after the last — that follows the date/parallel info)
    let title_re = Regex::new(
        r#"(?:—|--)\s*"([^"]+)""#
    ).unwrap();
    let title = title_re
        .captures(first_line)
        .map(|c| c[1].to_string());

    // Split content into sections by ## headings
    let sections = split_sections(content);

    // Extract goal
    let goal = sections
        .get("Goal")
        .or_else(|| sections.get("goal"))
        .map(|s| clean_section_text(s))
        .unwrap_or_default();

    // Extract proofs from "What we proved" section
    let proofs = extract_proofs(
        sections
            .get("What we proved")
            .or_else(|| sections.get("What I proved"))
            .unwrap_or(&String::new()),
    );

    // Extract advanced items
    let advanced = extract_list_items(
        sections
            .get("What we advanced but didn't complete")
            .or_else(|| sections.get("What we advanced but didn't complete"))
            .unwrap_or(&String::new()),
    );

    // Extract sorry status changes
    let sorry_changes = extract_sorry_changes(
        sections
            .get("Sorry status changes")
            .unwrap_or(&String::new()),
    );

    // Extract files modified
    let files_modified = extract_list_items(
        sections
            .get("Files modified")
            .unwrap_or(&String::new()),
    );

    Ok(SessionJournal {
        session_number,
        date,
        title,
        goal,
        proofs,
        advanced,
        sorry_changes,
        files_modified,
        parallel_agents,
    })
}

/// Split markdown content into sections keyed by their ## heading name.
fn split_sections(content: &str) -> std::collections::HashMap<String, String> {
    let mut sections = std::collections::HashMap::new();
    let mut current_heading: Option<String> = None;
    let mut current_body = String::new();

    for line in content.lines() {
        if let Some(heading) = line.strip_prefix("## ") {
            // Save previous section
            if let Some(ref h) = current_heading {
                sections.insert(h.clone(), current_body.clone());
            }
            current_heading = Some(heading.trim().to_string());
            current_body.clear();
        } else if current_heading.is_some() {
            current_body.push_str(line);
            current_body.push('\n');
        }
    }

    // Save last section
    if let Some(h) = current_heading {
        sections.insert(h, current_body);
    }

    sections
}

/// Clean section text: trim whitespace, remove placeholder lines.
fn clean_section_text(text: &str) -> String {
    text.lines()
        .filter(|line| !is_placeholder(line))
        .collect::<Vec<_>>()
        .join("\n")
        .trim()
        .to_string()
}

/// Extract proved items from a "What we proved" section.
///
/// Handles both formats:
/// - `- **`name`** — description` (bold backtick items)
/// - `- `name` — description` (backtick items)
/// - `### Agent N: File.lean` subsection headers (skipped as headings, items within are captured)
fn extract_proofs(section: &str) -> Vec<String> {
    let proof_item_re = Regex::new(
        r"[-*]\s+\*{0,2}`([^`]+)`\*{0,2}\s*(?:—|--)\s*(.*)"
    ).unwrap();

    let mut proofs = Vec::new();

    for line in section.lines() {
        let trimmed = line.trim();
        if is_placeholder(trimmed) || trimmed.is_empty() {
            continue;
        }
        if let Some(caps) = proof_item_re.captures(trimmed) {
            proofs.push(caps[1].to_string());
        }
    }

    proofs
}

/// Extract list items (lines starting with `- `) from a section.
/// Filters out placeholder text and summary lines (like "Total: ...").
fn extract_list_items(section: &str) -> Vec<String> {
    section
        .lines()
        .filter(|line| {
            let trimmed = line.trim();
            trimmed.starts_with("- ")
                && !is_placeholder(trimmed)
                && !trimmed.starts_with("- Total:")
        })
        .map(|line| line.trim().trim_start_matches("- ").to_string())
        .collect()
}

/// Extract sorry status changes from lines like:
/// - `name`: status1 -> **status2** (or status1 → status2)
fn extract_sorry_changes(section: &str) -> Vec<SorryChange> {
    let change_re = Regex::new(
        r"[-*]\s+`([^`]+)`:\s*(\w+)\s*(?:→|->)\s*\*{0,2}(\w+)\*{0,2}"
    ).unwrap();

    section
        .lines()
        .filter(|line| !is_placeholder(line.trim()))
        .filter_map(|line| {
            change_re.captures(line).map(|caps| SorryChange {
                name: caps[1].to_string(),
                from_status: caps[2].to_string(),
                to_status: caps[3].to_string(),
            })
        })
        .collect()
}

/// Parse all session journal files from a directory.
///
/// Globs for `session-*.md` files, parses each, collects successes
/// (skips failures with a warning), and returns sorted by session number.
#[cfg(feature = "server")]
pub fn parse_all_journals(journal_dir: &Path) -> Result<Vec<SessionJournal>, super::DataError> {
    let pattern = journal_dir
        .join("session-*.md")
        .to_string_lossy()
        .to_string();

    let mut journals = Vec::new();

    for entry in glob::glob(&pattern).map_err(|e| {
        super::DataError::Format(format!("invalid glob pattern: {}", e))
    })? {
        match entry {
            Ok(path) => {
                match std::fs::read_to_string(&path) {
                    Ok(content) => {
                        match parse_session_journal(&content) {
                            Ok(journal) => journals.push(journal),
                            Err(e) => {
                                eprintln!(
                                    "warning: failed to parse {}: {}",
                                    path.display(),
                                    e
                                );
                            }
                        }
                    }
                    Err(e) => {
                        eprintln!(
                            "warning: failed to read {}: {}",
                            path.display(),
                            e
                        );
                    }
                }
            }
            Err(e) => {
                eprintln!("warning: glob error: {}", e);
            }
        }
    }

    journals.sort_by_key(|j| j.session_number);
    Ok(journals)
}
