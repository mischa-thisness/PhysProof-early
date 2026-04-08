use std::path::PathBuf;

fn project_root() -> PathBuf {
    std::env::var("PHYSPROOF_ROOT")
        .map(PathBuf::from)
        .unwrap_or_else(|_| PathBuf::from("../../.."))
}

// Test 1: parse_sorry_db reads real .sorry-db and returns SorryDb with stats.total > 0
#[test]
fn test_sorry_db_parses_real_file() {
    use physproof_studio::data::sorry_db::parse_sorry_db;
    let root = project_root();
    let path = root.join(".sorry-db");
    let db = parse_sorry_db(&path).expect("should parse real .sorry-db");
    assert!(db.stats.total > 0, "stats.total should be > 0, got {}", db.stats.total);
    assert!(!db.sorrys.is_empty(), "sorrys should not be empty");
    assert!(db.stats.done > 500, "stats.done should be > 500, got {}", db.stats.done);
}

// Test 2: parse_sorry_db correctly deserializes attempt_history nested arrays
#[test]
fn test_sorry_db_attempt_history() {
    use physproof_studio::data::sorry_db::parse_sorry_db;
    let root = project_root();
    let path = root.join(".sorry-db");
    let db = parse_sorry_db(&path).expect("should parse real .sorry-db");
    // Find an entry that has attempt_history
    let entry_with_history = db.sorrys.iter().find(|s| !s.attempt_history.is_empty());
    assert!(
        entry_with_history.is_some(),
        "at least one entry should have attempt_history"
    );
    let entry = entry_with_history.unwrap();
    let attempt = &entry.attempt_history[0];
    assert!(attempt.session > 0, "attempt session should be > 0");
    assert!(!attempt.strategy.is_empty(), "attempt strategy should not be empty");
}

// Test 3: parse_contagion_db reads real .contagion-db
#[test]
fn test_contagion_db_parses_real_file() {
    use physproof_studio::data::contagion_db::parse_contagion_db;
    let root = project_root();
    let path = root.join(".contagion-db");
    let db = parse_contagion_db(&path).expect("should parse real .contagion-db");
    assert!(
        db.stats.sorry_definitions > 0,
        "stats.sorry_definitions should be > 0, got {}",
        db.stats.sorry_definitions
    );
    assert!(!db.chains.is_empty(), "chains should not be empty");
}

// Test 4: parse_audit_db normalizes severity to lowercase
#[test]
fn test_audit_db_normalizes_severity() {
    use physproof_studio::data::audit_db::parse_audit_db;
    let root = project_root();
    let path = root.join(".audit-db");
    let db = parse_audit_db(&path).expect("should parse real .audit-db");
    assert!(db.stats.total_findings > 0, "should have findings");
    // Verify no uppercase severity values remain
    for finding in &db.findings {
        if let Some(ref sev) = finding.severity {
            assert_eq!(
                sev, &sev.to_lowercase(),
                "severity should be lowercase, got '{}' for declaration '{}'",
                sev, finding.declaration
            );
        }
    }
}

// Test 5: parse_proof_metrics entries[0].proved is None (was "?" in file)
#[test]
fn test_proof_metrics_question_mark_as_none() {
    use physproof_studio::data::proof_metrics_db::parse_proof_metrics;
    let root = project_root();
    let path = root.join(".proof-metrics-db");
    let metrics = parse_proof_metrics(&path).expect("should parse real .proof-metrics-db");
    assert!(!metrics.entries.is_empty(), "entries should not be empty");
    // First entry has "?" which should deserialize as None
    assert!(
        metrics.entries[0].proved.is_none(),
        "entries[0].proved should be None (was '?' in file), got {:?}",
        metrics.entries[0].proved
    );
}

// Test 6: parse_proof_metrics entries with real values have proved as Some
#[test]
fn test_proof_metrics_real_values_as_some() {
    use physproof_studio::data::proof_metrics_db::parse_proof_metrics;
    let root = project_root();
    let path = root.join(".proof-metrics-db");
    let metrics = parse_proof_metrics(&path).expect("should parse real .proof-metrics-db");
    // Find an entry that has a real proved value (not None)
    let entry_with_proved = metrics.entries.iter().find(|e| e.proved.is_some());
    assert!(
        entry_with_proved.is_some(),
        "at least one entry should have a real proved value"
    );
    let entry = entry_with_proved.unwrap();
    // The proved value should be a numeric string
    let proved_str = entry.proved.as_ref().unwrap();
    assert!(
        proved_str.parse::<u32>().is_ok(),
        "proved should be a numeric string, got '{}'",
        proved_str
    );
}

// Test 7: All parsers return DataError on missing file path
#[test]
fn test_all_parsers_error_on_missing_file() {
    use physproof_studio::data::sorry_db::parse_sorry_db;
    use physproof_studio::data::contagion_db::parse_contagion_db;
    use physproof_studio::data::audit_db::parse_audit_db;
    use physproof_studio::data::proof_metrics_db::parse_proof_metrics;

    let missing = PathBuf::from("/nonexistent/path/to/file.json");
    assert!(parse_sorry_db(&missing).is_err(), "sorry_db should error on missing file");
    assert!(parse_contagion_db(&missing).is_err(), "contagion_db should error on missing file");
    assert!(parse_audit_db(&missing).is_err(), "audit_db should error on missing file");
    assert!(parse_proof_metrics(&missing).is_err(), "proof_metrics should error on missing file");
}

// Test 8: All parsers return DataError on malformed JSON
#[test]
fn test_all_parsers_error_on_malformed_json() {
    use physproof_studio::data::sorry_db::parse_sorry_db;
    use physproof_studio::data::contagion_db::parse_contagion_db;
    use physproof_studio::data::audit_db::parse_audit_db;
    use physproof_studio::data::proof_metrics_db::parse_proof_metrics;
    use std::io::Write;

    // Create a temp file with malformed JSON
    let dir = tempfile::tempdir().expect("create temp dir");
    let bad_file = dir.path().join("bad.json");
    {
        let mut f = std::fs::File::create(&bad_file).unwrap();
        f.write_all(b"{\"broken").unwrap();
    }

    assert!(parse_sorry_db(&bad_file).is_err(), "sorry_db should error on malformed JSON");
    assert!(parse_contagion_db(&bad_file).is_err(), "contagion_db should error on malformed JSON");
    assert!(parse_audit_db(&bad_file).is_err(), "audit_db should error on malformed JSON");
    assert!(parse_proof_metrics(&bad_file).is_err(), "proof_metrics should error on malformed JSON");
}
