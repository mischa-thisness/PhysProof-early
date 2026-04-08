//! SQLite persistence for PhysProof Studio state.
//!
//! Studio uses a dual storage model (D-13):
//! - JSON files: PhysProof-compatible data (reads existing .sorry-db etc.)
//! - SQLite: Studio-specific state (preferences, cached graphs, session history)
//!
//! The SQLite database lives in the project directory alongside the Lean project
//! as `.physproof-studio.db` (D-14).

use rusqlite::{params, Connection, Result};
use std::path::Path;

/// Studio-specific SQLite database wrapper.
pub struct StudioDb {
    conn: Connection,
}

/// Panel layout configuration for the IDE-style interface.
#[derive(Debug, Clone, PartialEq)]
pub struct PanelLayout {
    pub preset: String,
    pub sidebar_width: i32,
    pub right_panel_width: i32,
    pub bottom_panel_height: i32,
    pub sidebar_collapsed: bool,
    pub right_collapsed: bool,
    pub bottom_collapsed: bool,
}

impl Default for PanelLayout {
    fn default() -> Self {
        PanelLayout {
            preset: "overview".to_string(),
            sidebar_width: 220,
            right_panel_width: 280,
            bottom_panel_height: 180,
            sidebar_collapsed: false,
            right_collapsed: false,
            bottom_collapsed: false,
        }
    }
}

impl StudioDb {
    /// Open (or create) the Studio database in the given project directory.
    ///
    /// Creates `.physproof-studio.db` in `project_dir` per decision D-14.
    pub fn open(project_dir: &Path) -> Result<Self> {
        let db_path = project_dir.join(".physproof-studio.db");
        let conn = Connection::open(db_path)?;
        let db = StudioDb { conn };
        db.init_db()?;
        Ok(db)
    }

    /// Create all required tables if they don't already exist.
    pub fn init_db(&self) -> Result<()> {
        self.conn.execute_batch(
            "CREATE TABLE IF NOT EXISTS preferences (
                key TEXT PRIMARY KEY,
                value TEXT NOT NULL,
                updated_at TEXT NOT NULL DEFAULT (datetime('now'))
            );

            CREATE TABLE IF NOT EXISTS panel_layout (
                id INTEGER PRIMARY KEY DEFAULT 1,
                preset TEXT NOT NULL DEFAULT 'overview',
                sidebar_width INTEGER NOT NULL DEFAULT 220,
                right_panel_width INTEGER NOT NULL DEFAULT 280,
                bottom_panel_height INTEGER NOT NULL DEFAULT 180,
                sidebar_collapsed INTEGER NOT NULL DEFAULT 0,
                right_collapsed INTEGER NOT NULL DEFAULT 0,
                bottom_collapsed INTEGER NOT NULL DEFAULT 0,
                updated_at TEXT NOT NULL DEFAULT (datetime('now'))
            );

            CREATE TABLE IF NOT EXISTS session_history (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                session_number INTEGER NOT NULL,
                started_at TEXT NOT NULL,
                ended_at TEXT,
                sorrys_proved INTEGER DEFAULT 0,
                sorrys_attempted INTEGER DEFAULT 0,
                notes TEXT
            );

            CREATE TABLE IF NOT EXISTS cached_graph (
                id INTEGER PRIMARY KEY DEFAULT 1,
                graph_json TEXT,
                generated_at TEXT,
                source_hash TEXT
            );"
        )
    }

    /// Get a preference value by key.
    pub fn get_preference(&self, key: &str) -> Result<Option<String>> {
        let mut stmt = self.conn.prepare(
            "SELECT value FROM preferences WHERE key = ?1"
        )?;
        let mut rows = stmt.query(params![key])?;
        match rows.next()? {
            Some(row) => Ok(Some(row.get(0)?)),
            None => Ok(None),
        }
    }

    /// Set a preference value, creating or updating as needed.
    pub fn set_preference(&self, key: &str, value: &str) -> Result<()> {
        self.conn.execute(
            "INSERT INTO preferences (key, value, updated_at)
             VALUES (?1, ?2, datetime('now'))
             ON CONFLICT(key) DO UPDATE SET value = ?2, updated_at = datetime('now')",
            params![key, value],
        )?;
        Ok(())
    }

    /// Get the current panel layout, or defaults if none saved.
    pub fn get_panel_layout(&self) -> Result<PanelLayout> {
        let mut stmt = self.conn.prepare(
            "SELECT preset, sidebar_width, right_panel_width, bottom_panel_height,
                    sidebar_collapsed, right_collapsed, bottom_collapsed
             FROM panel_layout WHERE id = 1"
        )?;
        let mut rows = stmt.query([])?;
        match rows.next()? {
            Some(row) => Ok(PanelLayout {
                preset: row.get(0)?,
                sidebar_width: row.get(1)?,
                right_panel_width: row.get(2)?,
                bottom_panel_height: row.get(3)?,
                sidebar_collapsed: row.get::<_, i32>(4)? != 0,
                right_collapsed: row.get::<_, i32>(5)? != 0,
                bottom_collapsed: row.get::<_, i32>(6)? != 0,
            }),
            None => Ok(PanelLayout::default()),
        }
    }

    /// Save the panel layout (upserts the single row).
    pub fn save_panel_layout(&self, layout: &PanelLayout) -> Result<()> {
        self.conn.execute(
            "INSERT INTO panel_layout (id, preset, sidebar_width, right_panel_width,
                bottom_panel_height, sidebar_collapsed, right_collapsed, bottom_collapsed,
                updated_at)
             VALUES (1, ?1, ?2, ?3, ?4, ?5, ?6, ?7, datetime('now'))
             ON CONFLICT(id) DO UPDATE SET
                preset = ?1, sidebar_width = ?2, right_panel_width = ?3,
                bottom_panel_height = ?4, sidebar_collapsed = ?5,
                right_collapsed = ?6, bottom_collapsed = ?7,
                updated_at = datetime('now')",
            params![
                layout.preset,
                layout.sidebar_width,
                layout.right_panel_width,
                layout.bottom_panel_height,
                layout.sidebar_collapsed as i32,
                layout.right_collapsed as i32,
                layout.bottom_collapsed as i32,
            ],
        )?;
        Ok(())
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn temp_db() -> (tempfile::TempDir, StudioDb) {
        let dir = tempfile::tempdir().expect("create temp dir");
        let db = StudioDb::open(dir.path()).expect("open db");
        (dir, db)
    }

    #[test]
    fn test_sqlite_open_and_init() {
        let (dir, _db) = temp_db();
        let db_file = dir.path().join(".physproof-studio.db");
        assert!(db_file.exists(), "database file should be created");
    }

    #[test]
    fn test_sqlite_preference_roundtrip() {
        let (_dir, db) = temp_db();
        // Initially no preference
        assert_eq!(db.get_preference("theme").unwrap(), None);
        // Set and retrieve
        db.set_preference("theme", "dark-space").unwrap();
        assert_eq!(
            db.get_preference("theme").unwrap(),
            Some("dark-space".to_string())
        );
        // Update existing
        db.set_preference("theme", "light").unwrap();
        assert_eq!(
            db.get_preference("theme").unwrap(),
            Some("light".to_string())
        );
    }

    #[test]
    fn test_sqlite_panel_layout_defaults() {
        let (_dir, db) = temp_db();
        let layout = db.get_panel_layout().unwrap();
        assert_eq!(layout, PanelLayout::default());
        assert_eq!(layout.preset, "overview");
        assert_eq!(layout.sidebar_width, 220);
        assert!(!layout.sidebar_collapsed);
    }

    #[test]
    fn test_sqlite_panel_layout_roundtrip() {
        let (_dir, db) = temp_db();
        let custom = PanelLayout {
            preset: "graph-focus".to_string(),
            sidebar_width: 300,
            right_panel_width: 350,
            bottom_panel_height: 200,
            sidebar_collapsed: true,
            right_collapsed: false,
            bottom_collapsed: true,
        };
        db.save_panel_layout(&custom).unwrap();
        let loaded = db.get_panel_layout().unwrap();
        assert_eq!(loaded, custom);
        assert_eq!(loaded.preset, "graph-focus");
        assert_eq!(loaded.sidebar_width, 300);
        assert!(loaded.sidebar_collapsed);
        assert!(loaded.bottom_collapsed);
    }
}
