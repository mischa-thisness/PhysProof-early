//! Kolmogorov density metrics via gzip compression approximation.
//!
//! Computes per-file information density for Lean4 source files using gzip
//! (flate2) compression as a Kolmogorov complexity approximation. Each file
//! produces a `FileDensity` with bits-per-declaration and bits-per-line metrics.
//!
//! The compression ratio approximates how much redundant (boilerplate, repetitive)
//! content a file contains vs. genuine information. Lower bits-per-line indicates
//! more information-dense (elegant) code.
//!
//! Reference: Li & Vitanyi, "The similarity metric", IEEE Trans. IT 50(12), 2004.

use serde::{Deserialize, Serialize};
use std::path::Path;

use super::DataError;

/// Kolmogorov density metrics for a single Lean4 source file.
///
/// Computed by gzip-compressing the file content and measuring the ratio
/// of compressed to original size. The `bits_per_decl` and `bits_per_line`
/// metrics normalize by declaration count and line count respectively.
#[derive(Serialize, Deserialize, Debug, Clone)]
pub struct FileDensity {
    /// File path relative to project root.
    pub file: String,
    /// Original file size in bytes.
    pub original_bytes: usize,
    /// Gzip-compressed size in bytes.
    pub compressed_bytes: usize,
    /// Number of top-level declarations (theorem, def, lemma, etc.).
    pub declaration_count: usize,
    /// Number of lines in the file.
    pub line_count: usize,
    /// Bits per declaration: `(compressed_bytes * 8) / declaration_count`.
    /// 0.0 if no declarations.
    pub bits_per_decl: f64,
    /// Bits per line: `(compressed_bytes * 8) / line_count`.
    /// 0.0 if no lines.
    pub bits_per_line: f64,
    /// Compression ratio: `compressed_bytes / original_bytes`.
    /// Lower = more information-dense (elegant). 0.0 if empty file.
    pub compression_ratio: f64,
}

/// Aggregated density metrics across all Lean4 files in the project.
#[derive(Serialize, Deserialize, Debug, Clone)]
pub struct DensityMetrics {
    pub files: Vec<FileDensity>,
    pub total_original_bytes: usize,
    pub total_compressed_bytes: usize,
    pub generated: String,
}

/// Maximum file size for compression (1MB). Files larger than this are
/// skipped to prevent DoS (T-08-03).
const MAX_FILE_SIZE: usize = 1_024 * 1_024;

/// Count top-level declarations in Lean4 source content.
///
/// Matches lines starting with `theorem`, `lemma`, `def`, `instance`,
/// `axiom`, `structure`, or `opaque` followed by whitespace.
fn count_declarations(content: &str) -> usize {
    let decl_re = regex::Regex::new(
        r"(?m)^(theorem|lemma|def|instance|axiom|structure|opaque)\s"
    ).unwrap();
    decl_re.find_iter(content).count()
}

/// Compute density metrics for a single file's content.
///
/// Uses `flate2::write::GzEncoder` at default compression level.
/// Per RESEARCH.md: gzip is a standard Kolmogorov complexity approximation.
#[cfg(feature = "server")]
fn compute_file_density(content: &str, file_path: &str) -> FileDensity {
    use flate2::write::GzEncoder;
    use flate2::Compression;
    use std::io::Write;

    let original_bytes = content.len();
    let line_count = content.lines().count();
    let declaration_count = count_declarations(content);

    let mut encoder = GzEncoder::new(Vec::new(), Compression::default());
    let _ = encoder.write_all(content.as_bytes());
    let compressed = encoder.finish().unwrap_or_default();
    let compressed_bytes = compressed.len();

    let bits_per_decl = if declaration_count > 0 {
        (compressed_bytes as f64 * 8.0) / declaration_count as f64
    } else {
        0.0
    };

    let bits_per_line = if line_count > 0 {
        (compressed_bytes as f64 * 8.0) / line_count as f64
    } else {
        0.0
    };

    let compression_ratio = if original_bytes > 0 {
        compressed_bytes as f64 / original_bytes as f64
    } else {
        0.0
    };

    FileDensity {
        file: file_path.to_string(),
        original_bytes,
        compressed_bytes,
        declaration_count,
        line_count,
        bits_per_decl,
        bits_per_line,
        compression_ratio,
    }
}

/// Compute Kolmogorov density metrics for all `.lean` files in the project directory.
///
/// Glob scans `{project_dir}/**/*.lean`, skipping files larger than 1MB (T-08-03).
/// For each file: reads content, counts declarations and lines, compresses with
/// gzip, and computes density metrics.
///
/// Per T-08-04: path validation ensures all scanned files are within project_dir.
#[cfg(feature = "server")]
pub fn compute_density_metrics(project_dir: &Path) -> Result<DensityMetrics, DataError> {
    let pattern = format!("{}/**/*.lean", project_dir.display());
    let mut files = Vec::new();
    let mut total_original: usize = 0;
    let mut total_compressed: usize = 0;
    let lake_dir = project_dir.join(".lake");

    for path_result in glob::glob(&pattern).map_err(|e| DataError::Format(e.to_string()))? {
        let path = path_result.map_err(|e| DataError::Io(e.into_error()))?;

        // T-08-04: Validate path is within project directory
        if !path.starts_with(project_dir) {
            continue;
        }

        // Skip .lake/ dependency tree (Mathlib alone is 18k+ files)
        if path.starts_with(&lake_dir) {
            continue;
        }

        // T-08-03: Skip files larger than 1MB
        let metadata = match std::fs::metadata(&path) {
            Ok(m) => m,
            Err(e) => {
                log::warn!("Failed to stat {}: {}", path.display(), e);
                continue;
            }
        };
        if metadata.len() as usize > MAX_FILE_SIZE {
            log::info!(
                "Skipping {} for density: {} bytes > {} limit",
                path.display(),
                metadata.len(),
                MAX_FILE_SIZE
            );
            continue;
        }

        let content = match std::fs::read_to_string(&path) {
            Ok(c) => c,
            Err(e) => {
                log::warn!("Failed to read {}: {}", path.display(), e);
                continue;
            }
        };

        let relative = path
            .strip_prefix(project_dir)
            .unwrap_or(&path)
            .to_string_lossy()
            .to_string();

        let density = compute_file_density(&content, &relative);
        total_original += density.original_bytes;
        total_compressed += density.compressed_bytes;
        files.push(density);
    }

    Ok(DensityMetrics {
        files,
        total_original_bytes: total_original,
        total_compressed_bytes: total_compressed,
        generated: chrono::Utc::now().to_rfc3339(),
    })
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_count_declarations() {
        let content = r#"
theorem foo : True := trivial
def bar := 42
lemma baz : True := trivial
instance qux : Inhabited Nat := inferInstance
axiom my_axiom : True
structure MyStruct where
  field : Nat
opaque my_opaque : Nat := 42
-- Not a declaration:
-- theorem commented_out : True := trivial
"#;
        assert_eq!(count_declarations(content), 7);
    }

    #[test]
    fn test_count_no_declarations() {
        let content = "-- Just comments\n-- No declarations\n";
        assert_eq!(count_declarations(content), 0);
    }

    #[cfg(not(target_arch = "wasm32"))]
    #[test]
    fn test_compute_file_density() {
        let content = "theorem foo : True := trivial\n".repeat(100);
        let density = compute_file_density(&content, "test.lean");

        assert_eq!(density.declaration_count, 100);
        assert_eq!(density.line_count, 100);
        assert!(density.original_bytes > 0);
        assert!(density.compressed_bytes > 0);
        // Repetitive content should compress well
        assert!(density.compression_ratio < 0.5);
        assert!(density.bits_per_decl > 0.0);
        assert!(density.bits_per_line > 0.0);
    }

    #[cfg(not(target_arch = "wasm32"))]
    #[test]
    fn test_empty_file_density() {
        let density = compute_file_density("", "empty.lean");
        assert_eq!(density.original_bytes, 0);
        assert_eq!(density.declaration_count, 0);
        assert_eq!(density.line_count, 0);
        assert_eq!(density.bits_per_decl, 0.0);
        assert_eq!(density.bits_per_line, 0.0);
        assert_eq!(density.compression_ratio, 0.0);
    }

    #[cfg(not(target_arch = "wasm32"))]
    #[test]
    fn test_unique_vs_repetitive_content() {
        // Unique content should have higher compression ratio than repetitive
        let repetitive = "theorem foo : True := trivial\n".repeat(50);
        let unique: String = (0..50)
            .map(|i| format!("theorem theorem_{} : True := trivial\n", i))
            .collect();

        let rep_density = compute_file_density(&repetitive, "rep.lean");
        let uniq_density = compute_file_density(&unique, "uniq.lean");

        // Repetitive content compresses better (lower ratio)
        assert!(rep_density.compression_ratio < uniq_density.compression_ratio);
    }
}
