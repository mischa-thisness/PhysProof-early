# Phase 2: Proof Dashboard - Research

**Researched:** 2026-04-08
**Domain:** Leptos sortable tables, SVG charting, ANSI terminal rendering, streaming build output, health grading algorithms
**Confidence:** HIGH

## Summary

Phase 2 replaces the `DashboardPlaceholder` component with a full interactive proof management dashboard. The core components are: (1) a sortable/filterable table of 662 sorry entries using `leptos-struct-table` 0.18, which natively supports Leptos 0.8, virtual scrolling, and multi-column sorting; (2) three SVG charts rendered directly in Leptos `view!` macro without JS dependencies; (3) a terminal emulator in the bottom panel using `ansi-to-html` 0.2.2 (verified WASM-compatible) to render `lake build` output streamed via the existing WebSocket; (4) an attempt history timeline in the right panel; (5) A-F health grades per module computed from sorry, contagion, and audit data.

The biggest data architecture decision is that the current WebSocket broadcasts the full `ProjectData` including all 662 sorry entries (1.2MB JSON). Phase 2 needs all entries on the client for the table, so the existing broadcast pattern works -- but the client-side store must be extended to hold `Vec<SorryEntry>` rather than just `SorryStats`. The server already parses all entries; the client `ws_client.rs` currently extracts only `stats`. For build streaming, a new WebSocket message type must be introduced (currently all messages are `ProjectDataMessage`), requiring a discriminated union on the message protocol.

**Primary recommendation:** Use `leptos-struct-table` for the sortable table with virtual scrolling, hand-build SVG chart components in Leptos, use `ansi-to-html` for terminal rendering, and extend the WebSocket protocol with a tagged message envelope to support both data updates and build log streaming.

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions
- **D-01:** Flat sortable table -- one row per sorry, not grouped/kanban/tree. All 662 sorrys in a single scrollable table.
- **D-02:** Primary grouping by module/file path (PhysProof/Analysis/*, PhysProof/QFT/*, etc.). Module path shown as a column, sortable.
- **D-03:** Full data-rich columns: name, file, status (ready/blocked/stuck), difficulty, blocker type, attempt count, last session, last strategy, days since last attempt, blocks count, blocked-by count, contagion depth.
- **D-04:** Table supports sort-by-any-column (click header) and filter chips at top (by status, blocker type, module, difficulty).
- **D-05:** Three charts: sorry burndown (line, sorry count over time), proofs-per-session (bar chart), difficulty calibration (scatter/line, predicted vs actual).
- **D-06:** SVG rendering directly in Leptos -- no JS charting library. Full Rust control, no wasm-bindgen interop needed for charts.
- **D-07:** Charts use the deep space color palette (cyan/magenta/green accents on dark backgrounds per D-08/D-09 from Phase 1).
- **D-08:** Side panel display -- click a sorry in the table, right panel shows full attempt history. Like VS Code's details panel. Reuses the existing right panel from Phase 1's IDE-style layout.
- **D-09:** Vertical timeline with each attempt as a card: session number, strategy description, result (success/fail), difficulty change. Most recent at top.
- **D-10:** Dead-end strategies flagged with red "dead end" badge. Prevents re-attempting known failures. Visually distinct from active strategies.
- **D-11:** Terminal emulator in the bottom panel -- full terminal-style output for `lake build`. ANSI color rendering, auto-scroll, scroll-back. Reuses Phase 1's bottom panel slot.
- **D-12:** Build errors are clickable -- click navigates to file:line in the editor (Phase 5). For now, store the navigation target; actual editor navigation arrives in Phase 5.
- **D-13:** Parse build output to extract error/warning count. Show summary badge on the build tab: "3 errors, 12 warnings" or "Build OK".
- **D-14:** A-F letter grades per module, computed from: sorry count, contagion depth, audit findings, attempt history freshness.
- **D-15:** Health grades shown as colored badges in the sorry table (module column) and in a separate module health summary card.

### Claude's Discretion
- Exact chart axis labels and tick formatting
- Table row height and column widths
- Health grade algorithm weights
- Pagination vs virtual scrolling for 662-row table
- ANSI terminal emulator implementation details
- Filter chip styling and behavior

### Deferred Ideas (OUT OF SCOPE)
None -- discussion stayed within phase scope
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| PROOF-01 | Sorry tracking dashboard with count, ready/blocked/stuck breakdown, per-module status | Sorry table component (leptos-struct-table), SorryEntry data contract verified (662 entries, 35 modules), filter chips for status/module |
| PROOF-02 | Streaming `lake build` output with per-file error reporting | WebSocket protocol extension for build streaming, ansi-to-html for ANSI rendering, lake build output format documented |
| PROOF-03 | Per-sorry attempt history (session, strategy, failure, difficulty recalibrations) | Attempt history panel in right panel, AttemptRecord struct verified (233/662 entries have history), vertical timeline component |
| PROOF-04 | Filter by blocker classification, health grades A-F per module | Filter chip component, health grading algorithm, 35 modules identified with distribution data |
| PROOF-05 | Burndown charts: sorry count over time, proofs-per-session, calibration accuracy | SVG chart components, data sources identified (proof-metrics-db: 54 snapshots, sorry-db attempt_history: 54 sessions) |
| PROOF-06 | Health grading A-F per module from sorry count, contagion, audit, experimental validation | Health algorithm research, input data contracts verified (SorryDb, ContagionDb, AuditDb all available) |
| PROOF-07 | Difficulty calibration history per sorry | AttemptRecord already captures session + result, difficulty field on SorryEntry tracks current value, history reconstructable from attempt_history |
</phase_requirements>

## Project Constraints (from CLAUDE.md)

- **JS/HTML editing:** Never use regex-based string replacement on template literals. Always test-render after edits.
- **Apostrophe escaping:** Use double quotes for strings with apostrophes. NEVER `\u0027` or `&#39;`.
- **Validation before completion:** Before marking any task complete, show validation output (`cargo check` for Rust, smoke test for UI).
- **SVG assets:** Never overwrite hand-crafted SVG files. Check if manually created before writing.

## Standard Stack

### Core

| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| leptos-struct-table | 0.18.0 | Sortable, filterable table with virtual scrolling | Purpose-built for Leptos 0.8, derive macro from structs, built-in virtualization [VERIFIED: crates.io, latest published 2026-02-03] |
| ansi-to-html | 0.2.2 | Convert ANSI escape codes to HTML `<span>` elements | Pure Rust, minimal deps (regex + memchr), verified compiles to wasm32-unknown-unknown [VERIFIED: cargo check --target wasm32-unknown-unknown succeeds] |

### Supporting (already in Cargo.toml from Phase 1)

| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| leptos | 0.8 | Component framework, SVG rendering via `view!` macro | All UI components including SVG charts [VERIFIED: existing Cargo.toml] |
| serde / serde_json | 1.x | JSON deserialization for sorry entries, metrics, contagion chains | Already used for all data parsing [VERIFIED: existing Cargo.toml] |
| chrono | 0.4 | Timestamp parsing for chart axes, "days since last attempt" | Already in Cargo.toml [VERIFIED: existing Cargo.toml] |
| web-sys | 0.3 | DOM manipulation for scroll behavior, terminal auto-scroll | Already in Cargo.toml with relevant features [VERIFIED: existing Cargo.toml] |

### Alternatives Considered

| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| leptos-struct-table | Hand-built `<table>` | No virtual scrolling -- 662 rows all in DOM. Acceptable for this dataset size but sorting/filtering boilerplate is ~300 lines we do not need to write |
| ansi-to-html | Custom ANSI parser | ANSI SGR parsing has dozens of edge cases (256-color, 24-bit color, bold/italic combinations). Do not hand-roll |
| SVG in Leptos | plotters-rs | plotters has WASM backend but generates bitmap canvas, not interactive SVG. D-06 requires native SVG |
| SVG in Leptos | charts-rs | Generates static SVG strings, not reactive. Cannot update on signal change without full re-render |

### Recommendation on Virtual Scrolling (Claude's Discretion)

For 662 rows, virtual scrolling is optional but recommended. Without it, 662 DOM rows with 12 columns = ~8,000 DOM elements, which is manageable but sluggish on sort/filter re-renders in WASM. `leptos-struct-table` provides virtualization for free via its `display_strategy` prop. **Use virtual scrolling.** [ASSUMED -- based on general DOM performance knowledge; 8K elements is borderline]

**Installation (additions to client feature deps in Cargo.toml):**
```toml
leptos-struct-table = { version = "0.18", optional = true }
ansi-to-html = { version = "0.2", optional = true }
```

Both go under `[dependencies]` with `optional = true`, added to the `client` feature list.

## Architecture Patterns

### Recommended Component Structure

```
src/client/components/
  dashboard/
    mod.rs              # Dashboard root component (replaces DashboardPlaceholder)
    sorry_table.rs      # Sortable sorry table with leptos-struct-table
    filter_chips.rs     # Status/blocker/module/difficulty filter chips
    health_badge.rs     # A-F health grade badge component
    health_summary.rs   # Module health summary card
  charts/
    mod.rs              # Chart container (3-chart grid)
    sorry_burndown.rs   # Line chart: sorry count over time
    proofs_per_session.rs # Bar chart: proofs per session
    calibration.rs      # Scatter chart: predicted vs actual difficulty
    svg_utils.rs        # Shared SVG helpers (axes, grid, tooltip)
  terminal/
    mod.rs              # Terminal emulator component
    ansi_renderer.rs    # ANSI-to-HTML conversion + scrollback buffer
    build_parser.rs     # Extract error/warning counts from build output
  attempt_history/
    mod.rs              # Right panel: attempt timeline
    timeline_card.rs    # Single attempt card with dead-end badge
```

### Pattern 1: Extended WebSocket Message Protocol

**What:** The current WebSocket sends only `ProjectDataMessage`. Phase 2 needs to also stream build output lines. Use a tagged message envelope.

**When to use:** Any time the WebSocket needs to carry different message types.

**Server-side (api.rs or new ws_protocol.rs):**
```rust
// Source: architectural decision [ASSUMED -- standard WebSocket pattern]
#[derive(Serialize)]
#[serde(tag = "type")]
pub enum WsMessage {
    #[serde(rename = "data_update")]
    DataUpdate(ProjectData),
    #[serde(rename = "build_line")]
    BuildLine {
        line: String,
        stream: String,  // "stdout" | "stderr"
        timestamp: String,
    },
    #[serde(rename = "build_status")]
    BuildStatus {
        status: String,  // "running" | "success" | "failed"
        errors: u32,
        warnings: u32,
    },
}
```

**Client-side (ws_client.rs):**
```rust
// Source: mirrors server enum [ASSUMED]
#[derive(Deserialize)]
#[serde(tag = "type")]
pub enum WsMessage {
    #[serde(rename = "data_update")]
    DataUpdate(ProjectDataMessage),
    #[serde(rename = "build_line")]
    BuildLine { line: String, stream: String, timestamp: String },
    #[serde(rename = "build_status")]
    BuildStatus { status: String, errors: u32, warnings: u32 },
}
```

### Pattern 2: SVG Chart in Leptos view! Macro

**What:** Render SVG charts directly using Leptos's built-in SVG element support in the `view!` macro.

**When to use:** Any chart component in Phase 2.

```rust
// Source: Leptos view! macro supports SVG elements natively [VERIFIED: Leptos book]
#[component]
pub fn SorryBurndownChart(
    data: Signal<Vec<(String, u32)>>,  // (date, sorry_count)
) -> impl IntoView {
    let width = 600.0_f64;
    let height = 200.0_f64;
    let padding = 40.0_f64;

    let points = move || {
        let data = data.get();
        if data.is_empty() { return String::new(); }
        let max_y = data.iter().map(|(_, v)| *v).max().unwrap_or(1) as f64;
        let x_step = (width - 2.0 * padding) / (data.len().max(1) - 1).max(1) as f64;

        data.iter().enumerate().map(|(i, (_, val))| {
            let x = padding + i as f64 * x_step;
            let y = height - padding - (*val as f64 / max_y) * (height - 2.0 * padding);
            format!("{},{}", x, y)
        }).collect::<Vec<_>>().join(" ")
    };

    view! {
        <svg
            viewBox=format!("0 0 {} {}", width, height)
            class="w-full h-auto"
            xmlns="http://www.w3.org/2000/svg"
        >
            // Grid lines
            <line x1={padding} y1={padding} x2={padding} y2={height - padding}
                stroke="#1e1e30" stroke-width="1" />
            <line x1={padding} y1={height - padding} x2={width - padding} y2={height - padding}
                stroke="#1e1e30" stroke-width="1" />

            // Data line
            <polyline
                points=points
                fill="none"
                stroke="#00d4ff"
                stroke-width="2"
            />
        </svg>
    }
}
```

### Pattern 3: ANSI Terminal Rendering

**What:** Convert build output with ANSI escape codes to styled HTML, display in a scrolling div.

**When to use:** Bottom panel terminal component.

```rust
// Source: ansi-to-html crate API [VERIFIED: docs.rs/ansi-to-html]
use ansi_to_html::Converter;

fn render_ansi_line(line: &str) -> String {
    let converter = Converter::new();
    converter.convert(line).unwrap_or_else(|_| line.to_string())
}
```

The converter output is HTML with `<span style="...">` elements. Use Leptos's `inner_html` directive to inject this into a div. The terminal component maintains a `Vec<String>` ring buffer of rendered lines (cap at ~5000 lines for memory).

### Pattern 4: Store Extension for Full Sorry Data

**What:** Extend the Leptos store to hold full sorry entries (not just stats) for the table.

```rust
// In store.rs -- add these to provide_app_store()
provide_context(RwSignal::new(Vec::<SorryEntry>::new()));      // Full sorry entries for table
provide_context(RwSignal::new(Vec::<ContagionChain>::new()));   // Contagion chains for health/table
provide_context(RwSignal::new(Vec::<AuditFinding>::new()));     // Audit findings for health
provide_context(RwSignal::new(Vec::<MetricsSnapshot>::new()));  // Metrics for charts
provide_context(RwSignal::new(Vec::<SessionJournal>::new()));   // Journals for proofs-per-session
provide_context(RwSignal::new(Vec::<String>::new()));           // Build output lines (raw ANSI)
provide_context(RwSignal::new(Option::<String>::None));         // Selected sorry name
provide_context(RwSignal::new((0u32, 0u32)));                   // Build error/warning counts
```

### Anti-Patterns to Avoid

- **Monolithic store struct:** Do NOT put all data in a single `RwSignal<AppState>`. Every signal update triggers re-render of everything reading it. Per Phase 1 RESEARCH.md anti-pattern guidance, use individual signals via `provide_context`. [VERIFIED: existing store.rs follows this pattern]
- **Full sorry-db on every WS broadcast:** The sorry-db is 1.2MB JSON. Currently the server broadcasts the FULL ProjectData on every DB file change. Phase 2 must keep this for initial load but consider delta updates for subsequent changes. At 5 broadcasts/second max (current rate limiter), 1.2MB * 5 = 6MB/s -- unacceptable. **The current rate limiter (200ms debounce + 5/sec cap) makes this manageable for DB file changes (which happen infrequently -- only when the user runs `make sorry`), but build streaming must use a separate lightweight message type, NOT re-broadcast full ProjectData.**
- **innerHTML without sanitization for ANSI output:** `ansi-to-html` output is trusted (generated from ANSI codes, not user input), but do not use innerHTML for any user-supplied content elsewhere. The build output comes from `lake build` which runs locally, so it is trusted.
- **Re-rendering 662 table rows on every sort:** leptos-struct-table handles this with virtual scrolling + keyed rows. Do NOT hand-build a `<For>` loop over all entries -- use the library.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Sortable table with virtual scrolling | Custom `<table>` with sort logic + scroll windowing | `leptos-struct-table` 0.18 | Sorting, virtualization, column resizing, multi-column sort all built in. 300+ lines of boilerplate eliminated. |
| ANSI escape code to HTML | Custom ANSI parser | `ansi-to-html` 0.2.2 | SGR parameter parsing (256-color, 24-bit, bold/italic/underline combinations, reset sequences) has dozens of edge cases. Library handles them all. |
| SVG chart library | JS charting lib via wasm-bindgen | Hand-built SVG in Leptos `view!` | Per D-06, SVG in Leptos is correct. But do NOT build a general chart library -- build 3 specific chart components with shared axis/grid utilities. |
| WebSocket reconnect with backoff | Custom reconnect logic | Existing `ws_client.rs` reconnect | Already implemented in Phase 1 with exponential backoff. Extend, do not replace. |

**Key insight:** The sorry table is the most complex component. Using `leptos-struct-table` gives sorting, filtering hooks, virtual scrolling, and column configuration for free. The chart components are simpler (3 specific charts, not a general library) and should be hand-built.

## Data Architecture

### Data Sizes (Measured from Real Project)

| File | Size | Entries | Used By |
|------|------|---------|---------|
| .sorry-db | 1,453 KB | 662 entries | Sorry table, burndown chart, health grades |
| .contagion-db | 11 KB | 28 chains | Health grades, contagion depth column |
| .audit-db | 44 KB | 26 findings | Health grades |
| .proof-metrics-db | 11 KB | 54 snapshots | Burndown chart (proved count over time) |
| JOURNAL/ | ~155 files | 155 sessions | Proofs-per-session chart |

[VERIFIED: measured from actual project files on disk]

### What the Client Needs (Full Data)

Phase 1's client only received `SorryStats` (aggregates). Phase 2 needs:

| Data | Currently Sent | Phase 2 Needs | Action |
|------|---------------|---------------|--------|
| Sorry entries | No (stats only) | All 662 entries | Extend `ProjectDataMessage` to include `sorrys: Vec<SorryEntry>` |
| Contagion chains | No (stats only) | All 28 chains | Extend to include `chains: Vec<ContagionChain>` |
| Audit findings | No (stats only) | All 26 findings | Extend to include `findings: Vec<AuditFinding>` |
| Metrics snapshots | Not sent | All 54 entries | Add `metrics: Vec<MetricsSnapshot>` |
| Session journals | Not parsed on client | Parsed summaries | Add `journals: Vec<JournalSummary>` (server parses, sends summaries) |
| Build output | Not sent | Streaming lines | New WS message type |

### Bandwidth Consideration

Initial load: all data sent via REST GET /api/data (already exists). Total ~1.5MB compressed to ~200KB with br compression (tower-http already configured for compression). This is a one-time load.

Subsequent WS updates: only when DB files change (user runs `make sorry` etc.), which is infrequent (minutes apart). The 200ms debounce + 5/sec rate limit prevents flooding. Full re-send of 1.5MB on change is acceptable given infrequency.

Build streaming: separate lightweight messages (one line at a time, ~100-500 bytes each). High frequency during builds (hundreds of lines per second for 2-30 minutes). Must use the lightweight `BuildLine` message type, NOT re-broadcast ProjectData.

## Health Grading Algorithm

### Inputs Per Module

| Input | Source | Metric | Weight (Recommended) |
|-------|--------|--------|---------------------|
| Sorry ratio | SorryDb | open_sorrys / total_sorrys in module | 40% |
| Contagion depth | ContagionDb | max downstream_poisoned for any chain rooted in module | 25% |
| Audit findings | AuditDb | count of findings with severity >= medium in module | 20% |
| Attempt freshness | SorryDb | average days since last attempt across open sorrys | 15% |

### Grade Thresholds (Recommended)

| Grade | Score Range | Meaning |
|-------|-------------|---------|
| A | 90-100 | Excellent: few/no open sorrys, no contagion, no audit findings |
| B | 75-89 | Good: mostly proved, minor issues |
| C | 60-74 | Needs attention: significant open sorrys |
| D | 40-59 | Problematic: many open sorrys, contagion present |
| F | 0-39 | Critical: majority unproved, high contagion, stale attempts |

### Computation

```rust
// Source: algorithmic design [ASSUMED -- weights are Claude's discretion per CONTEXT.md]
fn compute_module_health(
    module_sorrys: &[&SorryEntry],
    contagion_chains: &[&ContagionChain],
    audit_findings: &[&AuditFinding],
) -> (char, u32) {  // (grade_letter, score_0_to_100)
    let total = module_sorrys.len() as f64;
    if total == 0.0 { return ('A', 100); }

    let open = module_sorrys.iter().filter(|s| s.status != "done").count() as f64;
    let sorry_score = ((1.0 - open / total) * 100.0).max(0.0);

    let max_contagion = contagion_chains.iter()
        .map(|c| c.downstream_poisoned)
        .max().unwrap_or(0) as f64;
    let contagion_score = (100.0 - max_contagion * 5.0).max(0.0);  // -5 per poisoned

    let finding_count = audit_findings.iter()
        .filter(|f| f.severity.as_deref().unwrap_or("") != "low")
        .count() as f64;
    let audit_score = (100.0 - finding_count * 15.0).max(0.0);  // -15 per finding

    let avg_days_stale = compute_avg_days_stale(module_sorrys);
    let freshness_score = (100.0 - avg_days_stale * 2.0).max(0.0);  // -2 per day stale

    let weighted = sorry_score * 0.40
        + contagion_score * 0.25
        + audit_score * 0.20
        + freshness_score * 0.15;

    let score = weighted.round() as u32;
    let grade = match score {
        90..=100 => 'A',
        75..=89 => 'B',
        60..=74 => 'C',
        40..=59 => 'D',
        _ => 'F',
    };

    (grade, score)
}
```

### Module Distribution (Real Data)

35 unique modules. Top modules by sorry entry count: [VERIFIED: measured from .sorry-db]
- PhysProof/Physics/QFT: 134 entries
- PhysProof/Analysis/UnboundedOperator: 90 entries
- PhysProof/Algebra/LieGroup: 67 entries
- PhysProof/Foundations/ItFromBit: 49 entries
- PhysProof/Geometry/FiberBundle: 48 entries

## Build Streaming Architecture

### lake build Output Format

`lake build` produces output on stderr with these patterns: [VERIFIED: actual build output captured]

```
[NNN/TOTAL] Replayed Module.Path           -- cached module
[NNN/TOTAL] Built Module.Path              -- freshly built module
warning: Path/File.lean:LINE:COL: warning text
info: Path/File.lean:LINE:COL: info text
error: Path/File.lean:LINE:COL: error text
Build completed successfully (NNN jobs).   -- success summary
```

- Progress lines: `[617/874] Replayed PhysProof.Foundations.ItFromBit.Brainfuck`
- Warnings include `warning:` prefix with file:line:col
- Errors include `error:` prefix with file:line:col
- ANSI color codes present for terminal coloring (bold, colors for warning/error labels)
- Final line: `Build completed successfully (8154 jobs).` or error summary

### Server-Side Build Execution

```rust
// Source: standard tokio process streaming [ASSUMED -- standard pattern]
use tokio::process::Command;
use tokio::io::{AsyncBufReadExt, BufReader};

async fn run_lake_build(
    project_dir: &Path,
    tx: mpsc::Sender<WsMessage>,
) {
    let mut child = Command::new("lake")
        .args(["build"])
        .current_dir(project_dir)
        .stdout(std::process::Stdio::piped())
        .stderr(std::process::Stdio::piped())
        .spawn()
        .expect("failed to spawn lake build");

    // lake build sends progress to stderr
    let stderr = child.stderr.take().unwrap();
    let reader = BufReader::new(stderr);
    let mut lines = reader.lines();

    let mut errors = 0u32;
    let mut warnings = 0u32;

    while let Ok(Some(line)) = lines.next_line().await {
        if line.contains("error:") { errors += 1; }
        if line.contains("warning:") { warnings += 1; }

        let _ = tx.send(WsMessage::BuildLine {
            line: line.clone(),
            stream: "stderr".to_string(),
            timestamp: chrono::Utc::now().to_rfc3339(),
        }).await;
    }

    let status = child.wait().await;
    let _ = tx.send(WsMessage::BuildStatus {
        status: if status.map(|s| s.success()).unwrap_or(false) {
            "success".to_string()
        } else {
            "failed".to_string()
        },
        errors,
        warnings,
    }).await;
}
```

### Clickable Build Errors (D-12)

Build errors contain file:line:col. Parse these and store as navigation targets:

```rust
// Source: regex pattern [ASSUMED -- based on observed lake build output]
#[derive(Clone, Debug, Serialize, Deserialize)]
pub struct BuildErrorLocation {
    pub file: String,
    pub line: u32,
    pub column: u32,
    pub message: String,
    pub severity: String,  // "error" | "warning" | "info"
}

// Regex: "(warning|error|info): (.+\.lean):(\d+):(\d+): (.+)"
```

For Phase 2, clicking a build error stores the `BuildErrorLocation` in a signal. Phase 5 will read this signal to navigate the Monaco editor.

## Common Pitfalls

### Pitfall 1: Full ProjectData on Every Build Line
**What goes wrong:** Broadcasting the full 1.5MB ProjectData on every build output line floods the WebSocket (hundreds of lines/second during builds).
**Why it happens:** Reusing the existing broadcast pattern without differentiating message types.
**How to avoid:** Introduce tagged `WsMessage` enum. Build lines use lightweight `BuildLine` variant (~100 bytes each). ProjectData broadcasts remain separate and infrequent.
**Warning signs:** Browser tab memory growing during builds, WebSocket disconnects.

### Pitfall 2: Monolithic Store Re-renders
**What goes wrong:** Storing all sorry entries in a single `RwSignal<Vec<SorryEntry>>` causes the entire table to re-render when ANY entry changes.
**Why it happens:** Leptos signals trigger all subscribers on any mutation.
**How to avoid:** Use `leptos-struct-table` which handles keyed rows internally. For the selected sorry, use a separate `RwSignal<Option<String>>` (sorry name) rather than cloning the full entry.
**Warning signs:** UI stuttering when switching between sorry entries.

### Pitfall 3: SVG Chart Performance on Signal Updates
**What goes wrong:** Reactive SVG charts re-render the entire SVG on every signal change, causing flicker.
**Why it happens:** Leptos fine-grained reactivity works at the DOM element level, but SVG `<polyline points="...">` is a single attribute -- any data change re-renders the whole polyline.
**How to avoid:** Compute the SVG points string in a `Memo` (derived signal) that only recomputes when the underlying data signal changes. For charts, data changes are infrequent (only on DB file re-parse), so this is a minor concern. Do NOT add transitions/animations to chart re-renders (per UI-SPEC animation budget).
**Warning signs:** Chart flickering on data updates.

### Pitfall 4: innerHTML Security with ANSI Output
**What goes wrong:** Using `inner_html` to inject ANSI-converted HTML could be an XSS vector if the build output contains malicious content.
**Why it happens:** `lake build` output is locally generated and trusted, but the pattern is unsafe in general.
**How to avoid:** Only use `inner_html` for the terminal component, never for user-input fields. Document this trust boundary. The ANSI converter strips non-SGR escape codes.
**Warning signs:** Any use of `inner_html` outside the terminal component.

### Pitfall 5: SorryEntry Deserialization Edge Cases
**What goes wrong:** Some sorry entries have `estimated_lines` as number, others as string. `blocked_by` and `blocks` can be empty arrays or absent.
**Why it happens:** The sorry-db format evolved over 155+ sessions.
**How to avoid:** The existing `sorry_db.rs` already handles these with `#[serde(default)]` and custom deserializers. Phase 2 reuses these structs unchanged -- do NOT define new client-side types. The shared `data` module compiles for both server and WASM (no `std::fs` usage).
**Warning signs:** JSON parse errors on WebSocket messages.

### Pitfall 6: leptos-struct-table Version Mismatch
**What goes wrong:** `leptos-struct-table` version does not match the Leptos version, causing compile errors.
**Why it happens:** The library tracks Leptos releases closely; version 0.18 targets Leptos 0.8.
**How to avoid:** Pin `leptos-struct-table = "0.18"` alongside `leptos = "0.8"`. Verify with `cargo check --features client --target wasm32-unknown-unknown` before proceeding.
**Warning signs:** Trait implementation conflicts mentioning `IntoView` or `Component`.

## Code Examples

### leptos-struct-table Usage for Sorry Table

```rust
// Source: leptos-struct-table docs [VERIFIED: docs.rs/leptos-struct-table/0.18.0]
use leptos::prelude::*;
use leptos_struct_table::*;

#[derive(TableRow, Clone, Debug)]
#[table(sortable)]
pub struct SorryTableRow {
    #[table(key)]
    pub name: String,
    pub file: String,
    pub status: String,
    pub difficulty: String,
    pub attempts: u32,
    pub last_session: String,
    pub blocks_count: u32,
    pub blocked_by_count: u32,
    pub contagion_depth: u32,
    pub module: String,
    pub health_grade: String,
}

// Convert SorryEntry to SorryTableRow with computed fields
impl From<&SorryEntry> for SorryTableRow {
    fn from(entry: &SorryEntry) -> Self {
        SorryTableRow {
            name: entry.name.clone(),
            file: entry.file.clone(),
            status: entry.status.clone(),
            difficulty: entry.difficulty.clone(),
            attempts: entry.attempts,
            last_session: entry.last_attempt.clone().unwrap_or_default(),
            blocks_count: entry.blocks.len() as u32,
            blocked_by_count: entry.blocked_by.len() as u32,
            contagion_depth: 0,  // computed from ContagionDb
            module: extract_module(&entry.file),
            health_grade: String::new(),  // computed from health algorithm
        }
    }
}

fn extract_module(file: &str) -> String {
    let parts: Vec<&str> = file.split('/').collect();
    if parts.len() >= 3 {
        parts[..3].join("/")
    } else {
        file.to_string()
    }
}
```

### Filter Chip Component

```rust
// Source: Leptos component pattern [ASSUMED -- standard pattern]
#[component]
pub fn FilterChip(
    #[prop(into)] label: String,
    #[prop(into)] active: Signal<bool>,
    on_toggle: impl Fn() + 'static,
) -> impl IntoView {
    let class = move || {
        if active.get() {
            "px-3 py-1 rounded-full text-[11px] font-semibold bg-accent-cyan text-space-void cursor-pointer"
        } else {
            "px-3 py-1 rounded-full text-[11px] font-semibold bg-space-light text-text-muted cursor-pointer hover:text-text-primary"
        }
    };

    view! {
        <button class=class on:click=move |_| on_toggle()>
            {label}
        </button>
    }
}
```

### Attempt History Timeline Card

```rust
// Source: Leptos component [ASSUMED -- design pattern from CONTEXT.md D-09, D-10]
#[component]
pub fn AttemptCard(attempt: AttemptRecord) -> impl IntoView {
    let is_success = attempt.result == "success";
    let is_dead_end = !is_success && attempt.reason.contains("dead end");

    let border_class = if is_success {
        "border-l-2 border-status-proved"
    } else if is_dead_end {
        "border-l-2 border-status-blocked"
    } else {
        "border-l-2 border-border-dim"
    };

    view! {
        <div class=format!("p-3 mb-2 bg-space-dark rounded-sm {}", border_class)>
            <div class="flex justify-between items-center mb-1">
                <span class="text-[11px] font-semibold text-text-muted">
                    {format!("Session {}", attempt.session)}
                </span>
                {is_dead_end.then(|| view! {
                    <span class="px-2 py-0.5 rounded text-[10px] font-semibold bg-status-blocked text-text-bright">
                        "DEAD END"
                    </span>
                })}
            </div>
            <p class="text-[13px] text-text-primary leading-normal">
                {attempt.strategy.clone()}
            </p>
            {(!attempt.reason.is_empty()).then(|| view! {
                <p class="text-[11px] text-text-dim mt-1">
                    {attempt.reason.clone()}
                </p>
            })}
        </div>
    }
}
```

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| JS charting libs (D3, Chart.js) via wasm-bindgen | Native SVG in Leptos view! macro | Leptos 0.5+ (2024) | Zero JS dependencies for charts, full Rust type safety |
| `leptos-struct-table` 0.7 (Leptos 0.5) | `leptos-struct-table` 0.18 (Leptos 0.8) | 2026-02-03 | API redesign with derive macros, Leptos 0.8 signals |
| Custom ANSI parser | `ansi-to-html` 0.2 | 2024-11 | Pure Rust, WASM-verified, handles 256/24-bit color |

**Deprecated/outdated:**
- `plotters` WASM backend: Generates canvas bitmaps, not interactive SVG. Not suitable for D-06.
- `leptos_chart`: Appears abandoned, last release 2023. Do not use.

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | 662 DOM rows with 12 columns (~8K elements) would be sluggish without virtual scrolling | Standard Stack | Low -- if wrong, can disable virtualization; leptos-struct-table supports both modes |
| A2 | Health grade weights (40% sorry ratio, 25% contagion, 20% audit, 15% freshness) are reasonable | Health Grading Algorithm | Low -- weights are Claude's discretion per CONTEXT.md; easy to tune via constants |
| A3 | `lake build` always sends progress/errors to stderr | Build Streaming Architecture | Medium -- if some output goes to stdout, need to capture both streams |
| A4 | Build output ANSI codes are limited to SGR (colors/styles) and not cursor movement | Architecture Patterns | Low -- `ansi-to-html` strips non-SGR codes, so worst case is missing formatting |
| A5 | leptos-struct-table 0.18 API uses `#[derive(TableRow)]` with `#[table(sortable)]` | Code Examples | Medium -- API may have changed since docs were fetched; verify with cargo doc |

## Open Questions

1. **Build trigger mechanism**
   - What we know: D-07 from Phase 1 says "auto-regenerate DB files when .lean files change." The watcher detects .lean changes but only logs them (Phase 1 deferred actual triggering).
   - What is unclear: Should Phase 2 implement the `lake build` trigger, or should users trigger builds manually? The build takes 2-30 minutes for full builds.
   - Recommendation: Add a "Build" button in the terminal panel header. Do NOT auto-trigger on file save (too expensive). Auto-trigger is Phase 9 scope.

2. **Journal data for proofs-per-session chart**
   - What we know: Journal parser exists (`journal.rs`) and parses 155+ session files. Server-side parsing works.
   - What is unclear: Should journal data be sent to the client on initial load, or computed server-side into chart-ready format?
   - Recommendation: Compute proofs-per-session server-side and send as a simple `Vec<(u32, u32)>` (session_number, proof_count). Avoids sending 155 parsed journal objects to the client.

3. **Difficulty calibration chart data**
   - What we know: Each sorry has a `difficulty` field and `attempt_history` records whether attempts succeeded or failed.
   - What is unclear: How to define "predicted" vs "actual" difficulty for the scatter chart.
   - Recommendation: "Predicted" = initial difficulty rating. "Actual" = derived from attempt history (sorrys proved in 1 attempt = "easy", 2-3 = "medium", 4+ or stuck = "hard"). Compare initial vs actual.

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|------------|-----------|---------|----------|
| Rust + cargo | All compilation | Yes | rustc checked | -- |
| wasm32-unknown-unknown target | Client WASM | Yes | installed | -- |
| Trunk | WASM build + Tailwind | Yes (via Cargo.toml config) | 4.1 Tailwind | -- |
| lake | Build streaming | Yes | Lean4 toolchain | -- |

No missing dependencies.

## Validation Architecture

### Test Framework

| Property | Value |
|----------|-------|
| Framework | cargo test (native Rust test framework) |
| Config file | Cargo.toml `[dev-dependencies]` (tempfile = "3") |
| Quick run command | `cargo test --features server` |
| Full suite command | `cargo test --features server && cargo check --features client --target wasm32-unknown-unknown` |

### Phase Requirements to Test Map

| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| PROOF-01 | Sorry table renders 662 entries with correct status breakdown | integration | `cargo test --features server sorry_table_data` | No -- Wave 0 |
| PROOF-02 | Build output parsing extracts error/warning counts | unit | `cargo test --features server build_parser` | No -- Wave 0 |
| PROOF-03 | Attempt history correctly ordered by session (most recent first) | unit | `cargo test attempt_history_ordering` | No -- Wave 0 |
| PROOF-04 | Filter chips correctly filter sorry entries by status/blocker | unit | `cargo test --features client filter_logic` | No -- Wave 0 |
| PROOF-05 | Burndown chart data correctly computed from metrics snapshots | unit | `cargo test burndown_data` | No -- Wave 0 |
| PROOF-06 | Health grading produces correct A-F grades for known module data | unit | `cargo test health_grading` | No -- Wave 0 |
| PROOF-07 | Difficulty calibration tracks changes across attempt_history | unit | `cargo test calibration_data` | No -- Wave 0 |

### Sampling Rate
- **Per task commit:** `cargo test --features server && cargo check --features client --target wasm32-unknown-unknown`
- **Per wave merge:** Full test suite
- **Phase gate:** All tests green + visual smoke test of dashboard in browser

### Wave 0 Gaps
- [ ] `tests/dashboard_data.rs` -- covers PROOF-01, PROOF-05, PROOF-06, PROOF-07 (data computation tests)
- [ ] `tests/build_parser.rs` -- covers PROOF-02 (build output parsing)
- [ ] `tests/health_grading.rs` -- covers PROOF-06 (health algorithm with known inputs)
- [ ] WASM compile check for new client components

## Security Domain

### Applicable ASVS Categories

| ASVS Category | Applies | Standard Control |
|---------------|---------|-----------------|
| V2 Authentication | No | Local-only application, no auth |
| V3 Session Management | No | No user sessions |
| V4 Access Control | No | Single-user local application |
| V5 Input Validation | Yes | serde deserialization validates JSON structure; filter inputs are enum-constrained |
| V6 Cryptography | No | No secrets or encryption |

### Known Threat Patterns

| Pattern | STRIDE | Standard Mitigation |
|---------|--------|---------------------|
| innerHTML injection via build output | Tampering | `ansi-to-html` strips non-SGR codes; build output is locally generated (trusted source); innerHTML only used in terminal component |
| WebSocket message spoofing | Spoofing | Local-only server (0.0.0.0:8080); no external network exposure in default Docker config |
| Excessive memory from build log accumulation | Denial of Service | Ring buffer (cap at 5000 lines) for terminal scrollback; old lines evicted |

## Sources

### Primary (HIGH confidence)
- Phase 1 source code: `src/data/sorry_db.rs`, `src/data/contagion_db.rs`, `src/data/audit_db.rs`, `src/data/proof_metrics_db.rs` -- data contract structs
- Phase 1 source code: `src/client/store.rs`, `src/client/ws_client.rs`, `src/client/components/layout.rs` -- existing component architecture
- Phase 1 UI-SPEC: `.planning/phases/01-foundation-data-layer/01-UI-SPEC.md` -- color tokens, typography, layout contract
- Real project data: `.sorry-db` (662 entries, 1.2MB), `.contagion-db` (28 chains), `.audit-db` (26 findings), `.proof-metrics-db` (54 snapshots)
- crates.io: `leptos-struct-table` 0.18.0 (2026-02-03), `ansi-to-html` 0.2.2 (2024-11-29)
- WASM compilation test: `cargo check --target wasm32-unknown-unknown` for `ansi-to-html` succeeded

### Secondary (MEDIUM confidence)
- leptos-struct-table GitHub README: virtual scrolling, sorting modes, derive macro API
- Leptos book: SVG rendering in view! macro
- lake build output format: captured from actual `lake build` execution on PhysProof project

### Tertiary (LOW confidence)
- Health grading algorithm weights: designed based on domain knowledge of PhysProof's sorry/contagion/audit data, not from established standards

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH -- all libraries verified on crates.io, WASM compilation tested
- Architecture: HIGH -- extends existing Phase 1 patterns with clear integration points
- Data contracts: HIGH -- all struct types verified from existing source code, data sizes measured
- Health algorithm: MEDIUM -- weights are reasonable but untested; easy to tune
- Build streaming: MEDIUM -- lake build output format verified but streaming architecture untested

**Research date:** 2026-04-08
**Valid until:** 2026-05-08 (stable domain, 30-day validity)
