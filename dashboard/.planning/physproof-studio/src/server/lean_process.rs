//! Lean4 LSP process lifecycle management with memory watchdog.
//!
//! Manages a single shared Lean4 LSP process (`lean --server`) that serves all
//! connected editor clients. The process is spawned on the first client connection
//! and persists until server shutdown or memory threshold breach.
//!
//! Per D-04: single shared process across all WebSocket connections.
//! Per D-05: memory watchdog monitors VmRSS every 30s, restarts at 8GB.
//! Per T-05-05: watchdog prevents Docker OOM kills.

use std::path::{Path, PathBuf};
use std::sync::Arc;
use std::time::Duration;

use tokio::io::AsyncWriteExt;
use tokio::process::{Child, ChildStdin, ChildStdout};
use tokio::sync::Mutex;

use crate::server::ws::{WsBroadcaster, WsMessage};

/// Memory threshold for Lean4 process restart (8GB in bytes).
const MEMORY_THRESHOLD_BYTES: u64 = 8 * 1024 * 1024 * 1024;

/// Interval between memory checks (30 seconds).
const WATCHDOG_INTERVAL_SECS: u64 = 30;

/// Lean4 LSP process state.
///
/// Holds the child process handle, its stdin/stdout for LSP communication,
/// and a reference count tracking active WebSocket connections.
pub struct LeanProcess {
    child: Option<Child>,
    pub stdin: Option<ChildStdin>,
    pub stdout: Option<ChildStdout>,
    pid: Option<u32>,
    ref_count: u32,
    project_root: PathBuf,
}

impl LeanProcess {
    /// Create a new empty (unspawned) process holder.
    fn new(project_root: PathBuf) -> Self {
        LeanProcess {
            child: None,
            stdin: None,
            stdout: None,
            pid: None,
            ref_count: 0,
            project_root,
        }
    }

    /// Spawn the Lean4 LSP server process.
    ///
    /// Runs `lean --server` with stdin/stdout/stderr piped for LSP communication.
    /// Sets the working directory to the project root so Lean4 can find lakefile.toml.
    async fn spawn(&mut self) -> Result<(), Box<dyn std::error::Error + Send + Sync>> {
        log::info!(
            "Spawning Lean4 LSP process in {}",
            self.project_root.display()
        );

        let mut cmd = tokio::process::Command::new("lean");
        cmd.arg("--server")
            .current_dir(&self.project_root)
            .stdin(std::process::Stdio::piped())
            .stdout(std::process::Stdio::piped())
            .stderr(std::process::Stdio::piped());

        // Set LEAN_PATH if .lake/packages exists (for Mathlib oleans)
        let lake_packages = self.project_root.join(".lake").join("packages");
        if lake_packages.exists() {
            if let Some(lean_path) = build_lean_path(&lake_packages) {
                cmd.env("LEAN_PATH", &lean_path);
                log::info!("Set LEAN_PATH={}", lean_path);
            }
        }

        let mut child = cmd.spawn()?;

        self.pid = child.id();
        self.stdin = child.stdin.take();
        self.stdout = child.stdout.take();
        self.child = Some(child);

        log::info!(
            "Lean4 LSP process spawned with PID {}",
            self.pid.unwrap_or(0)
        );

        Ok(())
    }

    /// Kill the Lean4 process if it is running.
    async fn kill(&mut self) {
        if let Some(ref mut child) = self.child {
            let _ = child.kill().await;
            let _ = child.wait().await;
            log::info!("Lean4 process killed (PID {})", self.pid.unwrap_or(0));
        }
        self.child = None;
        self.stdin = None;
        self.stdout = None;
        self.pid = None;
    }
}

/// Build LEAN_PATH from the .lake/packages directory.
///
/// Scans for subdirectories containing `lib` folders (compiled oleans).
fn build_lean_path(packages_dir: &Path) -> Option<String> {
    let mut paths = Vec::new();
    if let Ok(entries) = std::fs::read_dir(packages_dir) {
        for entry in entries.flatten() {
            let lib_dir = entry.path().join("lib");
            if lib_dir.is_dir() {
                paths.push(lib_dir.to_string_lossy().to_string());
            }
        }
    }
    if paths.is_empty() {
        None
    } else {
        Some(paths.join(":"))
    }
}

/// Global Lean4 process instance.
///
/// Uses `tokio::sync::OnceCell` to ensure exactly one process is spawned
/// across all WebSocket connections (D-04: single shared process).
static LEAN_PROCESS: tokio::sync::OnceCell<Arc<Mutex<LeanProcess>>> =
    tokio::sync::OnceCell::const_new();

/// Get or spawn the shared Lean4 LSP process.
///
/// On first call, spawns `lean --server` in the project directory.
/// On subsequent calls, returns the existing process handle and increments
/// the reference count.
///
/// # Errors
///
/// Returns an error if the Lean4 process fails to spawn (e.g., `lean` binary
/// not found, project directory does not exist).
pub async fn get_or_spawn_lean_process(
    project_root: &Path,
) -> Result<Arc<Mutex<LeanProcess>>, Box<dyn std::error::Error + Send + Sync>> {
    let root = project_root.to_path_buf();

    let process = LEAN_PROCESS
        .get_or_try_init(|| async {
            let mut proc = LeanProcess::new(root);
            proc.spawn().await?;
            Ok::<_, Box<dyn std::error::Error + Send + Sync>>(Arc::new(Mutex::new(proc)))
        })
        .await?;

    // Increment reference count
    {
        let mut guard = process.lock().await;
        guard.ref_count += 1;
        log::debug!(
            "Lean4 process ref_count incremented to {}",
            guard.ref_count
        );
    }

    Ok(process.clone())
}

/// Decrement the reference count for the shared Lean4 process.
///
/// When a WebSocket client disconnects, call this to track the number of
/// active connections. The process is kept alive even when ref_count reaches 0
/// (respawning is expensive; idle memory is negligible).
pub async fn decrement_ref_count(process: &Arc<Mutex<LeanProcess>>) {
    let mut guard = process.lock().await;
    guard.ref_count = guard.ref_count.saturating_sub(1);
    log::debug!(
        "Lean4 process ref_count decremented to {}",
        guard.ref_count
    );
    // Intentionally keep the process alive when ref_count reaches 0.
    // Respawning Lean4 is expensive (lakefile.toml evaluation, .olean loading).
}

/// Memory watchdog for the Lean4 LSP process.
///
/// Runs as a tokio background task spawned at server startup. Every 30 seconds,
/// checks the process RSS via /proc/{pid}/status. If RSS exceeds 8GB:
///
/// 1. Logs a warning
/// 2. Sends LSP `shutdown` JSON-RPC request via stdin
/// 3. Waits 5 seconds for graceful shutdown
/// 4. Kills the process
/// 5. Broadcasts `LspRestarting` to all WebSocket clients
/// 6. Respawns the process
/// 7. Broadcasts `LspConnected` when ready
///
/// Per D-05, T-05-05: prevents Docker OOM kills during long proof sessions.
pub async fn memory_watchdog(
    process: Arc<Mutex<LeanProcess>>,
    broadcaster: Arc<WsBroadcaster>,
) {
    log::info!(
        "Memory watchdog started (threshold: {}GB, interval: {}s)",
        MEMORY_THRESHOLD_BYTES / (1024 * 1024 * 1024),
        WATCHDOG_INTERVAL_SECS
    );

    loop {
        tokio::time::sleep(Duration::from_secs(WATCHDOG_INTERVAL_SECS)).await;

        let pid = {
            let guard = process.lock().await;
            match guard.pid {
                Some(pid) => pid,
                None => {
                    log::debug!("Watchdog: no Lean4 process running, skipping check");
                    continue;
                }
            }
        };

        match get_process_rss(pid) {
            Ok(rss_bytes) => {
                let rss_mb = rss_bytes / (1024 * 1024);
                log::debug!("Lean4 RSS: {}MB (PID {})", rss_mb, pid);

                if rss_bytes > MEMORY_THRESHOLD_BYTES {
                    log::warn!(
                        "Lean4 RSS {}MB exceeds {}GB threshold, restarting",
                        rss_mb,
                        MEMORY_THRESHOLD_BYTES / (1024 * 1024 * 1024)
                    );

                    // Step 1: Send LSP shutdown request
                    {
                        let mut guard = process.lock().await;
                        if let Some(ref mut stdin) = guard.stdin {
                            let shutdown_msg =
                                r#"{"jsonrpc":"2.0","id":999,"method":"shutdown"}"#;
                            let framed = format!(
                                "Content-Length: {}\r\n\r\n{}",
                                shutdown_msg.len(),
                                shutdown_msg
                            );
                            let _ = stdin.write_all(framed.as_bytes()).await;
                            let _ = stdin.flush().await;
                        }
                    }

                    // Step 2: Wait for graceful shutdown
                    tokio::time::sleep(Duration::from_secs(5)).await;

                    // Step 3: Kill the process
                    {
                        let mut guard = process.lock().await;
                        guard.kill().await;
                    }

                    // Step 4: Notify clients
                    broadcast_lsp_message(&broadcaster, &WsMessage::LspRestarting).await;

                    // Step 5: Respawn
                    {
                        let mut guard = process.lock().await;
                        match guard.spawn().await {
                            Ok(()) => {
                                log::info!("Lean4 process respawned after memory threshold restart");
                            }
                            Err(e) => {
                                log::error!("Failed to respawn Lean4 process: {}", e);
                                continue;
                            }
                        }
                    }

                    // Step 6: Notify clients of reconnect
                    broadcast_lsp_message(&broadcaster, &WsMessage::LspConnected).await;
                }
            }
            Err(e) => {
                log::debug!(
                    "Watchdog: failed to read RSS for PID {}: {}",
                    pid,
                    e
                );
            }
        }
    }
}

/// Read the RSS (Resident Set Size) of a process from /proc/{pid}/status.
///
/// Parses the `VmRSS:` line which reports RSS in kB, converts to bytes.
///
/// # Errors
///
/// Returns an error if the /proc file cannot be read (process exited)
/// or the VmRSS line is not found.
fn get_process_rss(pid: u32) -> std::io::Result<u64> {
    let status_path = format!("/proc/{}/status", pid);
    let contents = std::fs::read_to_string(&status_path)?;

    for line in contents.lines() {
        if let Some(rest) = line.strip_prefix("VmRSS:") {
            let trimmed = rest.trim();
            // Format: "123456 kB"
            let kb_str = trimmed
                .split_whitespace()
                .next()
                .ok_or_else(|| {
                    std::io::Error::new(
                        std::io::ErrorKind::InvalidData,
                        "VmRSS line has no value",
                    )
                })?;
            let kb: u64 = kb_str.parse().map_err(|e| {
                std::io::Error::new(
                    std::io::ErrorKind::InvalidData,
                    format!("Failed to parse VmRSS value '{}': {}", kb_str, e),
                )
            })?;
            return Ok(kb * 1024); // Convert kB to bytes
        }
    }

    Err(std::io::Error::new(
        std::io::ErrorKind::NotFound,
        format!("VmRSS not found in {}", status_path),
    ))
}

/// Gracefully shut down the Lean4 LSP process.
///
/// Sends an LSP `shutdown` JSON-RPC request, waits 2 seconds for graceful
/// termination, then kills the process if still running.
pub async fn shutdown_process(process: &Arc<Mutex<LeanProcess>>) {
    let mut guard = process.lock().await;

    // Send LSP shutdown request
    if let Some(ref mut stdin) = guard.stdin {
        let shutdown_msg = r#"{"jsonrpc":"2.0","id":998,"method":"shutdown"}"#;
        let framed = format!(
            "Content-Length: {}\r\n\r\n{}",
            shutdown_msg.len(),
            shutdown_msg
        );
        let _ = stdin.write_all(framed.as_bytes()).await;
        let _ = stdin.flush().await;
    }

    // Wait 2 seconds for graceful shutdown
    drop(guard);
    tokio::time::sleep(Duration::from_secs(2)).await;

    // Kill if still running
    let mut guard = process.lock().await;
    guard.kill().await;
}

/// Broadcast an LSP status message to all WebSocket clients.
async fn broadcast_lsp_message(broadcaster: &WsBroadcaster, msg: &WsMessage) {
    if let Ok(json) = serde_json::to_string(msg) {
        broadcaster.broadcast(&json).await;
    }
}
