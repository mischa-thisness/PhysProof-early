//! Integration tests for the file watcher.
//!
//! Tests that:
//! 1. Modifying a .sorry-db file generates a DbFileChanged event
//! 2. Non-DB files (e.g., .txt) do not generate events
//! 3. Lean file changes generate appropriate events

#[cfg(feature = "server")]
mod watcher_tests {
    use physproof_studio::server::watcher::{classify_change, FileChangeEvent};
    use notify::event::{DataChange, ModifyKind};
    use notify::{Event, EventKind};
    use notify_debouncer_full::DebouncedEvent;
    use std::path::PathBuf;
    use std::time::Instant;

    fn make_modify_event(paths: Vec<PathBuf>) -> DebouncedEvent {
        DebouncedEvent {
            event: Event {
                kind: EventKind::Modify(ModifyKind::Data(DataChange::Content)),
                paths,
                attrs: Default::default(),
            },
            time: Instant::now(),
        }
    }

    #[test]
    fn test_classify_sorry_db_change() {
        let project_dir = PathBuf::from("/tmp/test-project");
        let event = make_modify_event(vec![
            PathBuf::from("/tmp/test-project/.sorry-db"),
        ]);
        let result = classify_change(&event, &project_dir);
        assert!(
            matches!(result, Some(FileChangeEvent::DbFileChanged(_))),
            "Expected DbFileChanged for .sorry-db"
        );
    }

    #[test]
    fn test_classify_audit_db_change() {
        let project_dir = PathBuf::from("/tmp/test-project");
        let event = make_modify_event(vec![
            PathBuf::from("/tmp/test-project/.audit-db"),
        ]);
        let result = classify_change(&event, &project_dir);
        assert!(
            matches!(result, Some(FileChangeEvent::DbFileChanged(_))),
            "Expected DbFileChanged for .audit-db"
        );
    }

    #[test]
    fn test_classify_ignores_txt_file() {
        let project_dir = PathBuf::from("/tmp/test-project");
        let event = make_modify_event(vec![
            PathBuf::from("/tmp/test-project/notes.txt"),
        ]);
        let result = classify_change(&event, &project_dir);
        assert!(result.is_none(), "Should ignore .txt files");
    }

    #[test]
    fn test_classify_lean_modify() {
        let project_dir = PathBuf::from("/tmp/test-project");
        let event = make_modify_event(vec![
            PathBuf::from("/tmp/test-project/PhysProof/Foo.lean"),
        ]);
        let result = classify_change(&event, &project_dir);
        assert!(
            matches!(result, Some(FileChangeEvent::LeanFileChanged(_))),
            "Expected LeanFileChanged for .lean modify"
        );
    }

    #[test]
    fn test_classify_rejects_outside_project() {
        let project_dir = PathBuf::from("/tmp/test-project");
        let event = make_modify_event(vec![
            PathBuf::from("/tmp/other-project/.sorry-db"),
        ]);
        let result = classify_change(&event, &project_dir);
        assert!(result.is_none(), "Should reject paths outside project dir");
    }

    #[tokio::test]
    async fn test_watcher_detects_db_change() {
        use physproof_studio::server::watcher::start_file_watcher;
        use tokio::sync::mpsc;
        use std::io::Write;

        // Create temp directory with a mock .sorry-db
        let dir = tempfile::tempdir().expect("create temp dir");
        let sorry_path = dir.path().join(".sorry-db");
        std::fs::write(&sorry_path, r#"{"generated":"test","stats":{"total":0,"total_sorry_tokens":0,"done":0,"vacuous":0,"ready":0,"blocked":0,"stuck":0,"in_progress":0},"sorrys":[]}"#)
            .expect("write initial .sorry-db");

        // Start watcher
        let (tx, mut rx) = mpsc::channel(32);
        let _debouncer = start_file_watcher(dir.path().to_path_buf(), tx)
            .await
            .expect("start watcher");

        // Small delay for watcher to initialize
        tokio::time::sleep(std::time::Duration::from_millis(300)).await;

        // Modify the .sorry-db file
        {
            let mut file = std::fs::OpenOptions::new()
                .write(true)
                .truncate(true)
                .open(&sorry_path)
                .expect("open .sorry-db for write");
            write!(file, r#"{{"generated":"updated","stats":{{"total":1,"total_sorry_tokens":1,"done":0,"vacuous":0,"ready":1,"blocked":0,"stuck":0,"in_progress":0}},"sorrys":[]}}"#)
                .expect("write updated .sorry-db");
        }

        // Wait for event (with timeout)
        let result = tokio::time::timeout(
            std::time::Duration::from_secs(3),
            rx.recv(),
        )
        .await;

        match result {
            Ok(Some(FileChangeEvent::DbFileChanged(path))) => {
                assert!(
                    path.to_string_lossy().contains(".sorry-db"),
                    "Expected .sorry-db in path, got: {}",
                    path.display()
                );
            }
            Ok(Some(other)) => {
                panic!("Expected DbFileChanged, got: {:?}", other);
            }
            Ok(None) => {
                panic!("Channel closed without receiving event");
            }
            Err(_) => {
                panic!("Timed out waiting for file change event (3s)");
            }
        }
    }
}
