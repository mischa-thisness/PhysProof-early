//! Generic sorry scanner for any Lean4 project.
//!
//! Scans `.lean` source files for `sorry` tokens using a comment/string-aware
//! state machine. Works without `.sorry-db` -- suitable for Tier 1 repos.

use regex::Regex;
use serde::{Deserialize, Serialize};

/// A sorry found by scanning source files (no .sorry-db needed).
#[derive(Serialize, Deserialize, Debug, Clone)]
pub struct GenericSorry {
    pub file: String,
    pub line: u32,
    pub enclosing_decl: Option<String>,
    pub enclosing_kind: Option<String>,
    pub in_proof_block: bool,
}

/// Internal representation of a declaration found in a Lean4 source file.
#[derive(Debug)]
struct DeclInfo {
    name: String,
    kind: String,
    line: u32,
}

/// Maximum file size to scan (1MB). Files larger than this are skipped (T-09-03).
const MAX_FILE_SIZE: usize = 1_048_576;

/// Maximum number of files to scan per project (T-09-03).
#[allow(dead_code)]
const MAX_FILES: usize = 5000;

/// Scan a single Lean4 file for sorry tokens with declaration context.
///
/// Uses a two-pass approach:
/// - Pass 1: Build declaration map (line -> decl_name, kind)
/// - Pass 2: Find `sorry` tokens with comment/string-aware state machine
///
/// Handles:
/// - Line comments (`-- ...`)
/// - Nested block comments (`/- /- ... -/ -/`)
/// - String literals (`"..."`)
/// - Word boundary detection (no false positives on "sorry_helper")
pub fn scan_sorrys_in_file(content: &str, file_path: &str) -> Vec<GenericSorry> {
    if content.len() > MAX_FILE_SIZE {
        return vec![];
    }

    // Pass 1: Build declaration map
    let decls = build_declaration_map(content);

    // Pass 2: Find sorry tokens
    let sorry_positions = find_sorry_tokens(content);

    // Attribute each sorry to nearest enclosing declaration
    sorry_positions.into_iter().map(|sorry_line| {
        let (enclosing_decl, enclosing_kind) = find_enclosing_decl(&decls, sorry_line);
        let in_proof_block = check_in_proof_block(content, &decls, sorry_line);

        GenericSorry {
            file: file_path.to_string(),
            line: sorry_line,
            enclosing_decl,
            enclosing_kind,
            in_proof_block,
        }
    }).collect()
}

/// Build a map of declarations from the source content.
fn build_declaration_map(content: &str) -> Vec<DeclInfo> {
    // WR-02: Compile regex once via OnceLock instead of on every invocation
    use std::sync::OnceLock;
    static DECL_RE: OnceLock<Regex> = OnceLock::new();
    let decl_re = DECL_RE.get_or_init(|| Regex::new(
        r"(?m)^(theorem|def|lemma|instance|axiom|structure|opaque)\s+([\w.']+)"
    ).unwrap());

    let mut decls = Vec::new();
    for cap in decl_re.captures_iter(content) {
        let full_match = cap.get(0).unwrap();
        let line = content[..full_match.start()].matches('\n').count() as u32 + 1;
        decls.push(DeclInfo {
            kind: cap[1].to_string(),
            name: cap[2].to_string(),
            line,
        });
    }
    decls
}

/// Find all sorry token positions (line numbers) with comment/string-aware state machine.
fn find_sorry_tokens(content: &str) -> Vec<u32> {
    let mut results = Vec::new();
    let chars: Vec<char> = content.chars().collect();
    let len = chars.len();
    let mut i = 0;
    let mut line: u32 = 1;
    let mut block_comment_depth: usize = 0;
    let mut in_string = false;
    let mut in_line_comment = false;

    while i < len {
        let ch = chars[i];

        // Track newlines
        if ch == '\n' {
            line += 1;
            in_line_comment = false;
            i += 1;
            continue;
        }

        // Skip characters inside line comments
        if in_line_comment {
            i += 1;
            continue;
        }

        // Handle block comment open: /-
        if !in_string && block_comment_depth == 0 && ch == '-' && i + 1 < len && chars[i + 1] == '-' {
            in_line_comment = true;
            i += 2;
            continue;
        }

        // Handle block comment open: /-
        if !in_string && ch == '/' && i + 1 < len && chars[i + 1] == '-' {
            block_comment_depth += 1;
            i += 2;
            continue;
        }

        // Handle block comment close: -/
        if !in_string && block_comment_depth > 0 && ch == '-' && i + 1 < len && chars[i + 1] == '/' {
            block_comment_depth -= 1;
            i += 2;
            continue;
        }

        // Skip inside block comments
        if block_comment_depth > 0 {
            i += 1;
            continue;
        }

        // Handle string literals
        if ch == '"' && !in_string {
            in_string = true;
            i += 1;
            continue;
        }
        if ch == '"' && in_string {
            // WR-03: Count consecutive preceding backslashes. An odd count means
            // the quote is escaped (e.g. \"); even count means it is not (e.g. \\").
            let mut backslash_count = 0;
            let mut j = i;
            while j > 0 && chars[j - 1] == '\\' {
                backslash_count += 1;
                j -= 1;
            }
            if backslash_count % 2 != 0 {
                // Quote is escaped, stay in string
                i += 1;
                continue;
            }
            in_string = false;
            i += 1;
            continue;
        }
        if in_string {
            i += 1;
            continue;
        }

        // Check for "sorry" token with word boundaries
        if ch == 's' && i + 4 < len
            && chars[i + 1] == 'o'
            && chars[i + 2] == 'r'
            && chars[i + 3] == 'r'
            && chars[i + 4] == 'y'
        {
            // Check word boundary before
            let word_before = if i > 0 {
                chars[i - 1].is_alphanumeric() || chars[i - 1] == '_' || chars[i - 1] == '.'
            } else {
                false
            };

            // Check word boundary after
            let word_after = if i + 5 < len {
                chars[i + 5].is_alphanumeric() || chars[i + 5] == '_' || chars[i + 5] == '.'
            } else {
                false
            };

            if !word_before && !word_after {
                results.push(line);
                i += 5;
                continue;
            }
        }

        i += 1;
    }

    results
}

/// Find the enclosing declaration for a sorry at a given line.
fn find_enclosing_decl(decls: &[DeclInfo], sorry_line: u32) -> (Option<String>, Option<String>) {
    // Find the nearest declaration that precedes the sorry line
    let mut best: Option<&DeclInfo> = None;
    for decl in decls {
        if decl.line <= sorry_line {
            match best {
                None => best = Some(decl),
                Some(prev) if decl.line > prev.line => best = Some(decl),
                _ => {}
            }
        }
    }
    match best {
        Some(decl) => (Some(decl.name.clone()), Some(decl.kind.clone())),
        None => (None, None),
    }
}

/// Check if a sorry at a given line is inside a `by` proof block.
fn check_in_proof_block(content: &str, decls: &[DeclInfo], sorry_line: u32) -> bool {
    // WR-01: Compile regex once via OnceLock instead of on every loop iteration
    use std::sync::OnceLock;
    static BY_RE: OnceLock<Regex> = OnceLock::new();
    let by_re = BY_RE.get_or_init(|| Regex::new(r"\bby\b").unwrap());

    // Find the enclosing declaration's line
    let decl_line = decls.iter()
        .filter(|d| d.line <= sorry_line)
        .max_by_key(|d| d.line)
        .map(|d| d.line);

    let Some(decl_line) = decl_line else {
        return false;
    };

    // Check if "by" appears between the declaration line and the sorry line
    let lines: Vec<&str> = content.lines().collect();
    let start = (decl_line as usize).saturating_sub(1);
    let end = (sorry_line as usize).min(lines.len());

    for line_idx in start..end {
        if let Some(line_content) = lines.get(line_idx) {
            // Look for standalone "by" keyword (not inside identifiers)
            if by_re.is_match(line_content) {
                return true;
            }
        }
    }
    false
}

/// Scan all .lean files in a project for sorry tokens.
///
/// Uses the LakeProject's lean_libs to determine which directories to scan.
/// Limits to MAX_FILES files for DoS protection (T-09-03).
#[cfg(feature = "server")]
pub fn scan_project_sorrys(
    project_dir: &std::path::Path,
    lake_project: &super::lake_project::LakeProject,
) -> Vec<GenericSorry> {
    let mut all_sorrys = Vec::new();
    let mut file_count = 0;

    // Determine source directories to scan
    let src_dirs: Vec<String> = if lake_project.lean_libs.is_empty() {
        vec![lake_project.src_dir.clone()]
    } else {
        lake_project.lean_libs.iter().map(|lib| {
            lib.src_dir.clone().unwrap_or_else(|| lake_project.src_dir.clone())
        }).collect()
    };

    let lake_dir = project_dir.join(".lake");
    for src_dir in &src_dirs {
        let scan_dir = if src_dir == "." {
            project_dir.to_path_buf()
        } else {
            project_dir.join(src_dir)
        };
        let pattern = format!("{}/**/*.lean", scan_dir.display());
        let files = match glob::glob(&pattern) {
            Ok(paths) => paths,
            Err(_) => continue,
        };

        for entry in files {
            if file_count >= MAX_FILES { break; }
            if let Ok(path) = entry {
                if path.starts_with(&lake_dir) { continue; }
                if let Ok(content) = std::fs::read_to_string(&path) {
                    let rel_path = path.strip_prefix(project_dir)
                        .unwrap_or(&path)
                        .to_string_lossy()
                        .to_string();
                    let sorrys = scan_sorrys_in_file(&content, &rel_path);
                    all_sorrys.extend(sorrys);
                    file_count += 1;
                }
            }
        }
    }

    all_sorrys
}

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_scan_sorrys_in_theorem_proof() {
        let content = "theorem foo : Nat = Nat := by\n  sorry";
        let sorrys = scan_sorrys_in_file(content, "Test.lean");
        assert_eq!(sorrys.len(), 1);
        assert_eq!(sorrys[0].line, 2);
        assert_eq!(sorrys[0].file, "Test.lean");
    }

    #[test]
    fn test_scan_sorrys_skips_line_comment() {
        let content = "-- sorry about this\ntheorem foo : True := trivial";
        let sorrys = scan_sorrys_in_file(content, "Test.lean");
        assert_eq!(sorrys.len(), 0, "Should not find sorry in line comment");
    }

    #[test]
    fn test_scan_sorrys_skips_block_comment() {
        let content = "/- sorry -/\ntheorem foo : True := trivial";
        let sorrys = scan_sorrys_in_file(content, "Test.lean");
        assert_eq!(sorrys.len(), 0, "Should not find sorry in block comment");
    }

    #[test]
    fn test_scan_sorrys_skips_nested_block_comment() {
        let content = "/- /- sorry -/ -/\ntheorem foo : True := trivial";
        let sorrys = scan_sorrys_in_file(content, "Test.lean");
        assert_eq!(sorrys.len(), 0, "Should not find sorry in nested block comment");
    }

    #[test]
    fn test_scan_sorrys_skips_string_literal() {
        let content = "def msg := \"sorry message\"\ntheorem foo : True := trivial";
        let sorrys = scan_sorrys_in_file(content, "Test.lean");
        assert_eq!(sorrys.len(), 0, "Should not find sorry in string literal");
    }

    #[test]
    fn test_scan_sorrys_attributes_to_enclosing_decl() {
        let content = "theorem myTheorem : Nat = Nat := by\n  sorry";
        let sorrys = scan_sorrys_in_file(content, "Test.lean");
        assert_eq!(sorrys.len(), 1);
        assert_eq!(sorrys[0].enclosing_decl, Some("myTheorem".to_string()));
        assert_eq!(sorrys[0].enclosing_kind, Some("theorem".to_string()));
    }

    #[test]
    fn test_scan_sorrys_in_proof_block() {
        let content = "theorem myTheorem : Nat = Nat := by\n  sorry";
        let sorrys = scan_sorrys_in_file(content, "Test.lean");
        assert_eq!(sorrys.len(), 1);
        assert!(sorrys[0].in_proof_block, "sorry after 'by' should be in proof block");
    }

    #[test]
    fn test_scan_sorrys_not_in_proof_block() {
        let content = "def myDef : Nat := sorry";
        let sorrys = scan_sorrys_in_file(content, "Test.lean");
        assert_eq!(sorrys.len(), 1);
        assert!(!sorrys[0].in_proof_block, "sorry in term-mode def should not be in proof block");
    }

    #[test]
    fn test_scan_sorrys_word_boundary() {
        // "sorry_helper" should not match
        let content = "def sorry_helper := 42\ndef foo := sorry";
        let sorrys = scan_sorrys_in_file(content, "Test.lean");
        assert_eq!(sorrys.len(), 1, "Should only find standalone sorry, not sorry_helper");
        assert_eq!(sorrys[0].line, 2);
    }

    #[test]
    fn test_scan_sorrys_multiple_in_file() {
        let content = "theorem a : True := by\n  sorry\n\ntheorem b : True := by\n  sorry";
        let sorrys = scan_sorrys_in_file(content, "Test.lean");
        assert_eq!(sorrys.len(), 2);
        assert_eq!(sorrys[0].enclosing_decl, Some("a".to_string()));
        assert_eq!(sorrys[1].enclosing_decl, Some("b".to_string()));
    }

    #[test]
    fn test_scan_sorrys_no_decl() {
        // sorry at top level with no declaration
        let content = "sorry";
        let sorrys = scan_sorrys_in_file(content, "Test.lean");
        assert_eq!(sorrys.len(), 1);
        assert_eq!(sorrys[0].enclosing_decl, None);
        assert_eq!(sorrys[0].enclosing_kind, None);
    }

    #[test]
    fn test_scan_sorrys_skips_large_file() {
        let content = "sorry".to_string() + &" ".repeat(MAX_FILE_SIZE + 1);
        let sorrys = scan_sorrys_in_file(&content, "Large.lean");
        assert_eq!(sorrys.len(), 0, "Should skip files larger than MAX_FILE_SIZE");
    }

    #[test]
    fn test_scan_sorrys_block_comment_then_real_sorry() {
        // Block comment with sorry, followed by a real sorry
        let content = "/- sorry -/\ntheorem foo : True := by\n  sorry";
        let sorrys = scan_sorrys_in_file(content, "Test.lean");
        assert_eq!(sorrys.len(), 1, "Should find only the real sorry, not the one in block comment");
        assert_eq!(sorrys[0].line, 3);
    }

    #[test]
    fn test_scan_sorrys_string_then_real_sorry() {
        let content = "def msg := \"sorry\"\ndef foo : Nat := sorry";
        let sorrys = scan_sorrys_in_file(content, "Test.lean");
        assert_eq!(sorrys.len(), 1);
        assert_eq!(sorrys[0].line, 2);
        assert_eq!(sorrys[0].enclosing_decl, Some("foo".to_string()));
    }
}
