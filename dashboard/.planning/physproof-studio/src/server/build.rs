//! Server-side lake build execution and streaming.
//!
//! Spawns `lake build` as a child process, streams stdout/stderr lines
//! via WebSocket `BuildLine` messages, and parses error/warning locations
//! for clickable navigation (D-12, Phase 5).
//!
//! Trust boundary: Only executes `lake build` with hardcoded arguments (T-02-10).
//! No user-supplied command arguments. Runs in the validated project_dir.

use std::path::Path;
use tokio::io::{AsyncBufReadExt, BufReader};
use tokio::process::Command;

use crate::server::ws::{self, WsBroadcaster};

/// Location of a build error/warning, parsed from lake build output.
///
/// Per D-12: stored as navigation targets for Phase 5 editor integration.
/// Clickable error lines in the terminal will use these to jump to the
/// corresponding file:line:col in the editor.
#[derive(Clone, Debug, serde::Serialize, serde::Deserialize)]
pub struct BuildErrorLocation {
    pub file: String,
    pub line: u32,
    pub column: u32,
    pub message: String,
    /// "error" | "warning" | "info"
    pub severity: String,
}

/// Run `lake build` in the project directory and stream output via the broadcaster.
///
/// Per RESEARCH.md: lake build sends progress to stderr. Lines matching
/// `(error|warning|info): (.+\.lean):(\d+):(\d+): (.+)` are parsed as
/// `BuildErrorLocation` entries.
///
/// Sends `WsMessage::BuildLine` for each output line and `WsMessage::BuildStatus`
/// when the build completes.
///
/// Per T-02-10: Only executes `lake build` with hardcoded command; no user-supplied
/// arguments. The project_dir is validated upstream in the API handler.
pub async fn run_lake_build(
    project_dir: &Path,
    broadcaster: &WsBroadcaster,
) -> Vec<BuildErrorLocation> {
    // Send initial "running" status
    ws::broadcast_build_status(broadcaster, "running", 0, 0).await;

    let mut child = match Command::new("lake")
        .args(["build"])
        .current_dir(project_dir)
        .stdout(std::process::Stdio::piped())
        .stderr(std::process::Stdio::piped())
        .spawn()
    {
        Ok(child) => child,
        Err(e) => {
            log::error!("Failed to spawn lake build: {}", e);
            ws::broadcast_build_status(broadcaster, "failed", 1, 0).await;
            ws::broadcast_build_line(
                broadcaster,
                format!("Failed to spawn lake build: {}", e),
                "stderr",
            )
            .await;
            return Vec::new();
        }
    };

    let stderr = child.stderr.take().unwrap();
    let stderr_reader = BufReader::new(stderr);
    let mut stderr_lines = stderr_reader.lines();

    let mut errors = 0u32;
    let mut warnings = 0u32;
    let mut error_locations = Vec::new();

    // Regex for parsing error locations: "file.lean:line:col: severity: message"
    // lake build format: "PhysProof/Foo.lean:42:8: error: unknown identifier"
    let error_re = regex::Regex::new(
        r"(.+\.lean):(\d+):(\d+):\s*(warning|error|info):\s*(.+)",
    )
    .unwrap();

    // Stream stderr (lake build sends progress and errors here)
    while let Ok(Some(line)) = stderr_lines.next_line().await {
        // Count errors and warnings
        if line.contains("error:") {
            errors += 1;
        }
        if line.contains("warning:") {
            warnings += 1;
        }

        // Parse error locations per D-12
        if let Some(caps) = error_re.captures(&line) {
            error_locations.push(BuildErrorLocation {
                file: caps[1].to_string(),
                line: caps[2].parse().unwrap_or(0),
                column: caps[3].parse().unwrap_or(0),
                severity: caps[4].to_string(),
                message: caps[5].to_string(),
            });
        }

        // Stream the line to connected clients
        ws::broadcast_build_line(broadcaster, line, "stderr").await;
    }

    // Also read stdout (lake build may send some output there)
    if let Some(stdout) = child.stdout.take() {
        let stdout_reader = BufReader::new(stdout);
        let mut stdout_lines = stdout_reader.lines();
        while let Ok(Some(line)) = stdout_lines.next_line().await {
            ws::broadcast_build_line(broadcaster, line, "stdout").await;
        }
    }

    // Wait for the process to exit
    let status = child.wait().await;
    let status_str = if status.map(|s| s.success()).unwrap_or(false) {
        "success"
    } else {
        "failed"
    };

    // Send final build status
    ws::broadcast_build_status(broadcaster, status_str, errors, warnings).await;

    log::info!(
        "lake build {}: {} errors, {} warnings, {} locations parsed",
        status_str,
        errors,
        warnings,
        error_locations.len()
    );

    error_locations
}
