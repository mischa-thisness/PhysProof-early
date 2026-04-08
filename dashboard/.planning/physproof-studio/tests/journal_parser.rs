use std::path::PathBuf;

fn project_root() -> PathBuf {
    std::env::var("PHYSPROOF_ROOT")
        .map(PathBuf::from)
        .unwrap_or_else(|_| PathBuf::from("../../.."))
}

// Test 1: parse_session_journal extracts session_number and date from header
#[test]
fn test_journal_extracts_session_number_and_date() {
    use physproof_studio::data::journal::parse_session_journal;
    let content = r#"# Session 100 — 2026-03-25 (Parallel: 5 agents)

## Goal
Test session goals here.
"#;
    let journal = parse_session_journal(content).expect("should parse");
    assert_eq!(journal.session_number, 100);
    assert_eq!(journal.date, "2026-03-25");
}

// Test 2: parse_session_journal extracts goal text
#[test]
fn test_journal_extracts_goal() {
    use physproof_studio::data::journal::parse_session_journal;
    let content = r#"# Session 001 — 2026-03-12

## Goal
Bootstrap the full PhysProof project skeleton (Phase 0) and prove initial sorry's.

## What I tried
Something else.
"#;
    let journal = parse_session_journal(content).expect("should parse");
    assert!(
        journal.goal.contains("Bootstrap"),
        "goal should contain 'Bootstrap', got: '{}'",
        journal.goal
    );
}

// Test 3: parse_session_journal extracts proved items
#[test]
fn test_journal_extracts_proofs() {
    use physproof_studio::data::journal::parse_session_journal;
    let content = r#"# Session 155 — 2026-04-04 (Parallel: 4 agents) — "Frontier Research"

## Goal
Deploy 4 parallel agents.

## What we proved

### Agent 2: HaagKastler.lean — 3 sorrys PROVED
- **`poincareAction`** — Poincare group action
- **`vacuum_invariant`** — vacuum state invariance
- **`spectralCondition`** — time-translation invariance

### Agent 1: SpectralMeasure.lean
- `stepApprox_convergence` FIXED

## What we advanced but didn't complete
Something else.
"#;
    let journal = parse_session_journal(content).expect("should parse");
    assert!(
        journal.proofs.len() >= 3,
        "should have at least 3 proofs, got {}",
        journal.proofs.len()
    );
}

// Test 4: parse_session_journal extracts sorry status changes
#[test]
fn test_journal_extracts_sorry_changes() {
    use physproof_studio::data::journal::parse_session_journal;
    let content = r#"# Session 001 — 2026-03-12

## Goal
Test.

## Sorry status changes
- `IsClosed.isClosable`: open → done
- `minkowskiMetric_symm`: open → done
- `minkowskiMetric_sq_eq_one`: open → done
- Total: 322 open, 3 done
"#;
    let journal = parse_session_journal(content).expect("should parse");
    assert!(
        journal.sorry_changes.len() >= 3,
        "should have at least 3 sorry changes, got {}",
        journal.sorry_changes.len()
    );
    let first = &journal.sorry_changes[0];
    assert_eq!(first.name, "IsClosed.isClosable");
    assert_eq!(first.from_status, "open");
}

// Test 5: parse_session_journal handles minimal sessions without panicking
#[test]
fn test_journal_handles_minimal_session() {
    use physproof_studio::data::journal::parse_session_journal;
    // Minimal auto-generated session format
    let content = r#"# Session 156 — 2026-04-07

## Goal
(Review agent transcripts and fill in details.)

## What we proved
(Review agent transcripts and fill in details.)

## Sorry status changes
(Review agent transcripts and fill in details.)
"#;
    let journal = parse_session_journal(content).expect("should parse minimal session");
    assert_eq!(journal.session_number, 156);
    assert_eq!(journal.date, "2026-04-07");
    // Placeholder text should be filtered out
    assert!(
        journal.proofs.is_empty(),
        "proofs should be empty for placeholder session, got {:?}",
        journal.proofs
    );
}

// Test 6: parse_all_journals reads all session files and sorts by number
#[cfg(feature = "server")]
#[test]
fn test_journal_parse_all_journals() {
    use physproof_studio::data::journal::parse_all_journals;
    let root = project_root();
    let journal_dir = root.join("JOURNAL");
    let journals = parse_all_journals(&journal_dir).expect("should parse all journals");
    assert!(
        journals.len() > 100,
        "should parse 100+ journals, got {}",
        journals.len()
    );
    // Verify sorted by session_number
    for i in 1..journals.len() {
        assert!(
            journals[i].session_number >= journals[i - 1].session_number,
            "journals should be sorted: {} came after {}",
            journals[i].session_number,
            journals[i - 1].session_number
        );
    }
}

// Test 7: parse_all_journals skips non-session files
#[cfg(feature = "server")]
#[test]
fn test_journal_skips_non_session_files() {
    use physproof_studio::data::journal::parse_all_journals;
    let root = project_root();
    let journal_dir = root.join("JOURNAL");
    let journals = parse_all_journals(&journal_dir).expect("should parse journals");
    // No journal should be named activity.log or formalization-telescope.md
    for j in &journals {
        assert!(
            j.session_number > 0,
            "session_number should be > 0 for all parsed journals"
        );
    }
}

// Test 8: parse_session_journal returns error on malformed markdown
#[test]
fn test_journal_error_on_malformed() {
    use physproof_studio::data::journal::parse_session_journal;
    // No header at all
    let content = "This is not a session journal.";
    let result = parse_session_journal(content);
    assert!(result.is_err(), "should error on malformed markdown");
}
