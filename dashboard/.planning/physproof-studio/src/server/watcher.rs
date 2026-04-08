//! File watcher with debouncing for PhysProof DB and .lean files.
//!
//! Uses `notify` 8.2 + `notify-debouncer-full` 0.7 (per RESEARCH.md: Don't Hand-Roll).
//! Watches project root (non-recursive) for DB files and `PhysProof/` recursively
//! for .lean files. Events are debounced with a 200ms window and sent via
//! `tokio::sync::mpsc` channel.

use notify::RecursiveMode;
use notify_debouncer_full::{new_debouncer, DebounceEventResult, DebouncedEvent};
use std::path::{Path, PathBuf};
use std::time::Duration;
use tokio::sync::mpsc;

/// Classifies what kind of file changed, driving the server's response.
#[derive(Debug, Clone)]
pub enum FileChangeEvent {
    /// A DB file (.sorry-db, .contagion-db, .audit-db, .proof-metrics-db) changed.
    /// Re-parse immediately.
    DbFileChanged(PathBuf),
    /// A .lean file was modified -- trigger DB regeneration signal (D-07).
    LeanFileChanged(String),
    /// A .lean file was created.
    LeanFileCreated(String),
    /// A .lean file was deleted.
    LeanFileDeleted(String),
}

/// Known DB file names that trigger immediate re-parse.
const DB_FILENAMES: &[&str] = &[".sorry-db", ".contagion-db", ".audit-db", ".proof-metrics-db"];

/// Start the file watcher in a background thread.
///
/// Watches:
/// - `project_dir` (non-recursive) for DB file changes
/// - `project_dir/PhysProof/` (recursive) for .lean file changes
///
/// Events are debounced with a 200ms window per RESEARCH.md recommendation,
/// then sent via the provided `mpsc::Sender`. The watcher runs in a
/// `tokio::task::spawn_blocking` thread (per RESEARCH.md anti-pattern:
/// don't use tokio::fs for sync file watching).
///
/// The returned `notify_debouncer_full::Debouncer` must be kept alive --
/// dropping it stops the watcher.
pub async fn start_file_watcher(
    project_dir: PathBuf,
    tx: mpsc::Sender<FileChangeEvent>,
) -> Result<notify_debouncer_full::Debouncer<notify::RecommendedWatcher, notify_debouncer_full::NoCache>, Box<dyn std::error::Error + Send + Sync>>
{
    let (debounce_tx, debounce_rx) = std::sync::mpsc::channel();

    let mut debouncer = new_debouncer(
        Duration::from_millis(200),
        None,
        move |result: DebounceEventResult| {
            if let Ok(events) = result {
                let _ = debounce_tx.send(events);
            }
        },
    )?;

    // Watch project root (non-recursive) for DB files
    debouncer
        .watch(&project_dir, RecursiveMode::NonRecursive)?;
    log::info!("Watching {} for DB file changes", project_dir.display());

    // Watch PhysProof/ subdirectory (recursive) for .lean files
    let lean_dir = project_dir.join("PhysProof");
    if lean_dir.exists() {
        debouncer
            .watch(&lean_dir, RecursiveMode::Recursive)?;
        log::info!("Watching {} for .lean file changes", lean_dir.display());
    } else {
        log::warn!(
            "PhysProof/ directory not found at {} -- .lean file watching disabled",
            lean_dir.display()
        );
    }

    // Bridge sync notify events to async tokio channel
    let project_dir_clone = project_dir.clone();
    tokio::task::spawn_blocking(move || {
        while let Ok(events) = debounce_rx.recv() {
            for event in events {
                if let Some(change) = classify_change(&event, &project_dir_clone) {
                    if tx.blocking_send(change).is_err() {
                        log::debug!("File watcher channel closed, stopping");
                        return;
                    }
                }
            }
        }
    });

    Ok(debouncer)
}

/// Classify a debounced file event into a `FileChangeEvent`.
///
/// Returns `None` for irrelevant events (non-DB, non-.lean files).
/// Per T-04-01: validates all paths start with the project directory prefix.
///
/// `DebouncedEvent` wraps a `notify::Event` (with `kind` and `paths` fields)
/// plus a `time` field for when the event was debounced.
pub fn classify_change(
    debounced: &DebouncedEvent,
    project_dir: &Path,
) -> Option<FileChangeEvent> {
    use notify::EventKind;

    let event = &debounced.event;

    // Only process Create, Modify, Remove events
    let is_create = matches!(event.kind, EventKind::Create(_));
    let is_modify = matches!(event.kind, EventKind::Modify(_));
    let is_remove = matches!(event.kind, EventKind::Remove(_));

    if !is_create && !is_modify && !is_remove {
        return None;
    }

    for path in &event.paths {
        // T-04-01: Reject events for paths outside project directory
        if !path.starts_with(project_dir) {
            log::warn!(
                "Rejected event for path outside project dir: {}",
                path.display()
            );
            continue;
        }

        let filename = path.file_name()?.to_str()?;

        // Check if it's a DB file
        if DB_FILENAMES.contains(&filename) {
            return Some(FileChangeEvent::DbFileChanged(path.clone()));
        }

        // Check if it's a .lean file
        if filename.ends_with(".lean") {
            let path_str = path.to_string_lossy().to_string();
            if is_create {
                return Some(FileChangeEvent::LeanFileCreated(path_str));
            } else if is_remove {
                return Some(FileChangeEvent::LeanFileDeleted(path_str));
            } else {
                return Some(FileChangeEvent::LeanFileChanged(path_str));
            }
        }
    }

    None
}

#[cfg(test)]
mod tests {
    use super::*;
    use notify::event::{CreateKind, ModifyKind, RemoveKind};
    use notify::{Event, EventKind};
    use std::path::PathBuf;
    use std::time::Instant;

    /// Create a DebouncedEvent wrapping a notify::Event.
    fn make_event(kind: EventKind, paths: Vec<PathBuf>) -> DebouncedEvent {
        DebouncedEvent {
            event: Event {
                kind,
                paths,
                attrs: Default::default(),
            },
            time: Instant::now(),
        }
    }

    #[test]
    fn test_classify_sorry_db_change() {
        let project_dir = PathBuf::from("/home/user/project");
        let event = make_event(
            EventKind::Modify(ModifyKind::Data(
                notify::event::DataChange::Content,
            )),
            vec![PathBuf::from("/home/user/project/.sorry-db")],
        );
        let result = classify_change(&event, &project_dir);
        assert!(matches!(result, Some(FileChangeEvent::DbFileChanged(_))));
    }

    #[test]
    fn test_classify_contagion_db_change() {
        let project_dir = PathBuf::from("/home/user/project");
        let event = make_event(
            EventKind::Modify(ModifyKind::Data(
                notify::event::DataChange::Content,
            )),
            vec![PathBuf::from("/home/user/project/.contagion-db")],
        );
        let result = classify_change(&event, &project_dir);
        assert!(matches!(result, Some(FileChangeEvent::DbFileChanged(_))));
    }

    #[test]
    fn test_classify_lean_file_modify() {
        let project_dir = PathBuf::from("/home/user/project");
        let event = make_event(
            EventKind::Modify(ModifyKind::Data(
                notify::event::DataChange::Content,
            )),
            vec![PathBuf::from(
                "/home/user/project/PhysProof/Analysis/Foo.lean",
            )],
        );
        let result = classify_change(&event, &project_dir);
        assert!(matches!(result, Some(FileChangeEvent::LeanFileChanged(_))));
    }

    #[test]
    fn test_classify_lean_file_create() {
        let project_dir = PathBuf::from("/home/user/project");
        let event = make_event(
            EventKind::Create(CreateKind::File),
            vec![PathBuf::from(
                "/home/user/project/PhysProof/New.lean",
            )],
        );
        let result = classify_change(&event, &project_dir);
        assert!(matches!(
            result,
            Some(FileChangeEvent::LeanFileCreated(_))
        ));
    }

    #[test]
    fn test_classify_lean_file_delete() {
        let project_dir = PathBuf::from("/home/user/project");
        let event = make_event(
            EventKind::Remove(RemoveKind::File),
            vec![PathBuf::from(
                "/home/user/project/PhysProof/Old.lean",
            )],
        );
        let result = classify_change(&event, &project_dir);
        assert!(matches!(
            result,
            Some(FileChangeEvent::LeanFileDeleted(_))
        ));
    }

    #[test]
    fn test_classify_ignores_non_db_non_lean() {
        let project_dir = PathBuf::from("/home/user/project");
        let event = make_event(
            EventKind::Modify(ModifyKind::Data(
                notify::event::DataChange::Content,
            )),
            vec![PathBuf::from("/home/user/project/README.md")],
        );
        let result = classify_change(&event, &project_dir);
        assert!(result.is_none());
    }

    #[test]
    fn test_classify_rejects_outside_project_dir() {
        let project_dir = PathBuf::from("/home/user/project");
        let event = make_event(
            EventKind::Modify(ModifyKind::Data(
                notify::event::DataChange::Content,
            )),
            vec![PathBuf::from("/home/user/other/.sorry-db")],
        );
        let result = classify_change(&event, &project_dir);
        assert!(result.is_none());
    }
}
