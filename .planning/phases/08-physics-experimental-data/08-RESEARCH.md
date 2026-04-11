# Phase 8: Physics & Experimental Data - Research

**Researched:** 2026-04-10
**Domain:** Experimental physics data panels, literate proof rendering, Kolmogorov density metrics
**Confidence:** HIGH

## Summary

Phase 8 adds four distinct features to PhysProof Studio: (1) an experimental data panel showing real physics measurements with PASS/FAIL verification, (2) citation tracking with DOI/arXiv links and uncertainty bars, (3) literate proof document browsing rendered from NARRATIVE blocks in Lean source, and (4) Kolmogorov density metrics (bits-per-declaration) displayed as badges on graph nodes.

The research reveals a critical advantage: the Lean source already contains rich structured data for all four features. There are 25 files with `@experiment` YAML blocks (each containing measurement entries with value, uncertainty, unit, theory_bound, pass/fail, DOI, year, and lab fields), 163 files with `/- NARRATIVE ... -/` blocks (prose descriptions of mathematical content), and 166 files with `/- REFERENCES ... -/` blocks (structured PAPER entries with DOI, URL, cited_by counts). The parsers need to extract this existing data, not invent new annotation formats.

**Primary recommendation:** Build four server-side parsers (experiment block, NARRATIVE block, REFERENCES block, Kolmogorov density via flate2 gzip) that extend the existing `data/mod.rs` pattern, serve them via new REST API endpoints and WebSocket message types following the established `api.rs` and `ws_client.rs` patterns, and render them in two new Dashboard sections plus graph node decorations using existing component patterns (badges from contagion overlay, KaTeX from agent-island.js, detail panel sections from graph_detail.rs).

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions
- **D-01:** Hybrid data architecture. Static JSON files in repo for reference data (PDG particle masses, CODATA constants, LHC cross-sections). Lean source annotations for linking theorems to specific measurements.
- **D-02:** PASS/FAIL verification uses both approaches: automated numeric comparison where theorem implies a bound (check against PDG value), plus manual curation tags for qualitative links (e.g., "this theorem supports confinement, consistent with PDG data").
- **D-03:** Experimental data panel appears in two places: Dashboard section for browsing all data, plus graph detail panel shows per-node experimental links when clicking a theorem node.
- **D-04:** NARRATIVE blocks use Lean4 doc comment syntax: `/-- NARRATIVE ... -/` with markdown inside. Parser extracts blocks between NARRATIVE markers. Standard Lean4 doc comment format.
- **D-05:** Literate proof documents appear as a Dashboard section (not a separate tab). Integrated with proof metrics and experimental data.
- **D-06:** Compression approach is Claude's discretion -- pick the best method for approximating bits-per-declaration.
- **D-07:** Density visualization uses both color gradient (green=elegant to red=verbose on node borders) and numeric badge (bits/line), with numeric badge toggled via toolbar button. Default: color gradient only.
- **D-08:** Each experimental data entry includes DOI and/or arXiv links rendered as clickable external links. Measurement uncertainty shown as error bars or +/-range.

### Claude's Discretion
- Compression algorithm choice for Kolmogorov density (D-06)
- Lean annotation format for linking theorems to measurements (attribute vs doc comment tag)
- NARRATIVE block parsing implementation details
- Uncertainty bar rendering approach (SVG vs CSS)
- Dashboard section layout and ordering (experimental data vs narratives)
- Citation link formatting and grouping

### Deferred Ideas (OUT OF SCOPE)
None -- discussion stayed within phase scope.
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| PHYS-01 | Experimental data panel with PASS/FAIL verification badges linking theorems to real measurements (PDG, CODATA, LHC) | Parser for `@experiment` YAML blocks in Lean source (25 files already have them); ExperimentalData struct with pass/fail; Dashboard section component following sorry_table pattern |
| PHYS-02 | Citation/source tracking with DOI/arXiv links and measurement uncertainty bars | `@experiment` blocks already carry doi, reference, year, lab fields; `/- REFERENCES` blocks carry PAPER entries with DOI/URL/cited_by; render as clickable links; uncertainty as CSS error bars |
| PHYS-03 | Literate proof documents from NARRATIVE blocks with KaTeX math, goal states, citation links | 163 files already have `/- NARRATIVE ... -/` blocks; parse and render with KaTeX (reuse agent-island.js splitMathSegments); citation links from co-located `/- REFERENCES` blocks |
| PHYS-04 | Kolmogorov density metrics (bits-per-declaration after compression) as badges on graph nodes | Server-side gzip compression via flate2 crate; compute compressed_bytes / declaration_count per file; extend GraphNode with density field; render as color gradient on node borders + optional numeric badge |
</phase_requirements>

## Standard Stack

### Core
| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| flate2 | 1.1.9 | Server-side gzip compression for Kolmogorov density | Standard Rust deflate library, pure-Rust miniz_oxide backend, no C dependencies. Used for computing compressed file sizes. [VERIFIED: cargo search] |
| katex (npm) | already installed | KaTeX math rendering in NARRATIVE documents | Already used in agent-island.js. Reuse exact same import. [VERIFIED: codebase grep] |
| d3-scale | already installed | Color gradient scale for density visualization | Already used in graph-island.js for nodeSizeScale. [VERIFIED: codebase grep] |

### Supporting
| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| serde_yaml | not needed | YAML parsing | NOT needed -- the @experiment blocks use a simple line-oriented format that regex can handle, avoiding a new dependency |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| flate2 (gzip) | zstd crate | zstd gives better compression ratios (~15%) but gzip is simpler, already a transitive dep of tower-http, and Kolmogorov density is an approximation anyway -- exact ratio does not matter |
| Custom YAML-like parser | serde_yaml crate | Adding serde_yaml is a new dependency; the @experiment format is simple enough (key: value lines, dash-delimited entries) that a custom parser is cleaner and avoids dep bloat |
| CSS error bars | SVG error bars | CSS is simpler for horizontal bars in a table/list context; SVG is needed only for graph overlays. Recommend CSS for the Dashboard panel, no SVG needed |

**Installation:**
```toml
# Add to Cargo.toml [dependencies] under server-only
flate2 = { version = "1.1", features = ["default"], optional = true }
```

Add `"dep:flate2"` to the `server` feature list.

No new npm packages needed -- KaTeX and d3-scale are already bundled.

## Architecture Patterns

### Recommended Project Structure
```
src/
  data/
    mod.rs                        # Add: experimental_data, narrative, kolmogorov_density
    experimental_data.rs           # NEW: ExperimentalData, ExperimentEntry parser
    narrative.rs                   # NEW: NarrativeDocument, NarrativeBlock parser
    kolmogorov_density.rs          # NEW: DensityMetrics, per-file compression computation
  server/
    api.rs                        # EXTEND: /api/experimental, /api/narratives, /api/density
  client/
    ws_client.rs                  # EXTEND: experimental_update, narrative_update, density_update
    store.rs                      # EXTEND: ExperimentalDataSignal, NarrativesSignal, DensitySignal
    components/
      dashboard/
        experimental_panel.rs      # NEW: browsable experimental data table
        narrative_browser.rs       # NEW: literate proof document viewer
      graph/
        graph_detail.rs            # EXTEND: add experimental data section per-node
  js/
    graph-island.js               # EXTEND: density color gradient + badge rendering
    narrative-island.js            # NEW: KaTeX rendering for NARRATIVE documents (reuse agent-island.js pattern)
data/
  experimental/
    pdg_2024.json                  # NEW: Static PDG reference data (particle masses)
    codata_2018.json               # NEW: Static CODATA reference data (fundamental constants)
```

### Pattern 1: Parser Extension (following existing data/mod.rs pattern)
**What:** Add new parser modules that scan .lean files for @experiment and NARRATIVE blocks
**When to use:** All data extraction from Lean source
**Example:**
```rust
// Source: existing pattern from data/sorry_db.rs + data/contagion_db.rs
pub fn parse_experimental_data(project_dir: &Path) -> Result<ExperimentalData, DataError> {
    let mut entries = Vec::new();
    for lean_file in glob::glob(&format!("{}/**/*.lean", project_dir.display()))? {
        let content = std::fs::read_to_string(&lean_file?)?;
        if let Some(block) = extract_experiment_block(&content) {
            entries.extend(parse_experiment_entries(&block, &lean_file));
        }
    }
    Ok(ExperimentalData { entries, generated: chrono::Utc::now().to_rfc3339() })
}
```
[VERIFIED: codebase pattern from api.rs load_project_data]

### Pattern 2: WebSocket Message Type Extension
**What:** Add new WsMessage variants for experimental/narrative/density updates
**When to use:** Real-time data push when .lean files change
**Example:**
```rust
// Source: existing pattern from ws_client.rs WsMessage enum
#[serde(rename = "experimental_update")]
ExperimentalUpdate {
    data: ExperimentalData,
},
#[serde(rename = "narrative_update")]
NarrativeUpdate {
    data: Vec<NarrativeDocument>,
},
#[serde(rename = "density_update")]
DensityUpdate {
    data: DensityMetrics,
},
```
[VERIFIED: codebase pattern from ws_client.rs]

### Pattern 3: Graph Node Decoration Extension (following contagion badge pattern)
**What:** Add density color gradient to node borders and optional numeric badge
**When to use:** Kolmogorov density visualization on graph nodes
**Example:**
```javascript
// Source: existing pattern from graph-island.js contagion badge (line 1182-1196)
// Density color gradient on node border
var densityScale = scaleLinear()
  .domain([0.3, 0.6, 1.0, 2.0])    // bits per line
  .range(["#22c55e", "#3b82f6", "#eab308", "#ef4444"])
  .clamp(true);

// Apply to node stroke (border)
nodeShape.style("stroke", function(d) {
  if (state.densityOverlayActive && d.density_bpl != null) {
    return densityScale(d.density_bpl);
  }
  return getNodeStroke(d.status).stroke;
});
```
[VERIFIED: codebase pattern from graph-island.js]

### Pattern 4: Dashboard Section Component (following sorry_table pattern)
**What:** New Dashboard sections for experimental data and narrative browsing
**When to use:** All new Dashboard content
**Example:**
```rust
// Source: existing pattern from dashboard components (sorry_table, summary_strip, health_grade)
#[component]
pub fn ExperimentalPanel() -> impl IntoView {
    let experimental_data = expect_context::<ExperimentalDataSignal>().0;
    // ... render table of entries with PASS/FAIL badges
}
```
[VERIFIED: codebase pattern from store.rs signal wrappers]

### Anti-Patterns to Avoid
- **Do NOT add a new tab for experimental data or narratives.** D-05 says Dashboard sections, not tabs. The tab bar stays at 4 tabs (Dashboard, Graph, Editor, Agent). [VERIFIED: CONTEXT.md D-05]
- **Do NOT use innerHTML for NARRATIVE rendering in Leptos.** Use the JS island pattern (like agent-island.js) with wasm-bindgen bridge. Leptos does not safely support innerHTML for rich content. [VERIFIED: codebase pattern]
- **Do NOT parse @experiment blocks with a YAML library.** The format is a simple indented key-value structure inside a Lean block comment. A regex-based line parser is simpler and avoids a dependency. [ASSUMED -- format is simple enough]
- **Do NOT hand-roll KaTeX integration.** Reuse the splitMathSegments and markdownToHtml functions from agent-island.js. [VERIFIED: agent-island.js exports]

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Compression for Kolmogorov density | Custom compression | flate2 crate (gzip) | Gzip is mathematically well-defined, reproducible, and a standard Kolmogorov complexity approximation used in the NCD literature. [CITED: Li & Vitanyi, "The similarity metric", IEEE IT 50(12)] |
| KaTeX math rendering | Custom LaTeX parser | katex npm package (already installed) | Already used in agent-island.js. Has throwOnError: false for graceful degradation. [VERIFIED: codebase] |
| YAML-like block parsing | serde_yaml integration | Simple line-oriented regex parser | The @experiment format uses `key: value` lines with `- name:` entry delimiters. Regex handles this in ~50 lines without a new crate dependency. [VERIFIED: WBosonTest.lean format inspection] |
| Markdown-to-HTML in narratives | Custom renderer | Reuse markdownToHtml from agent-island.js | Already handles code blocks, bold, italic, links, headers with XSS escaping. [VERIFIED: agent-island.js] |
| Color gradient scales | Manual interpolation | d3-scale scaleLinear (already installed) | Already used in graph-island.js for nodeSizeScale. [VERIFIED: graph-island.js] |

**Key insight:** Phase 8 adds zero new npm dependencies and only one new Rust crate (flate2, which is already a transitive dependency of tower-http). Almost everything is extending existing patterns.

## Common Pitfalls

### Pitfall 1: Parsing Lean Block Comments with Nested Comments
**What goes wrong:** Lean4 uses `/- -/` for block comments with nesting support. A naive parser that looks for the first `-/` will truncate @experiment or NARRATIVE blocks that contain `/-` inside.
**Why it happens:** Lean4 block comments nest: `/- outer /- inner -/ still outer -/`. The @experiment and NARRATIVE blocks are block comments themselves.
**How to avoid:** Track nesting depth. Increment on `/- `, decrement on `-/`. The block ends when depth reaches 0. Current Lean source does not nest inside these blocks, but the parser should be robust.
**Warning signs:** Truncated NARRATIVE text, missing closing entries in @experiment blocks.

### Pitfall 2: Rational Number Representation in Measurements
**What goes wrong:** Lean `Measurement` uses rational numbers (`803602 / 10000` for 80.3602) but the @experiment block uses decimal notation (`value: 80.3602`). The parser produces floats; the Lean source uses exact rationals.
**Why it happens:** The @experiment YAML-like block is a documentation format, not Lean code. It uses human-readable decimals.
**How to avoid:** Parse values as f64 from the @experiment block. These are display values only -- the actual formal verification happens in Lean via `norm_num`. The Dashboard panel shows the float with appropriate precision.
**Warning signs:** Precision loss in displayed values. Use f64 and format with the number of significant figures present in the source.

### Pitfall 3: NARRATIVE Blocks with Dollar Signs
**What goes wrong:** NARRATIVE blocks contain inline math using `$...$` notation (e.g., `$m_W = 80.3602$`). But some blocks also contain literal dollar signs in cost references or shell commands.
**Why it happens:** The blocks were written as prose documentation, not as LaTeX documents.
**How to avoid:** Reuse the `splitMathSegments` function from agent-island.js, which already handles code block protection (backtick-fenced regions skip math parsing). Apply the same protection logic. [VERIFIED: agent-island.js lines 51-91]
**Warning signs:** Broken rendering of code blocks inside narratives. Test with WBosonTest.lean NARRATIVE block as the canonical test case.

### Pitfall 4: Large File Compression Performance
**What goes wrong:** Computing gzip compression ratio for all 167 .lean files on every file change blocks the server.
**Why it happens:** Compression is CPU-bound. Re-compressing 104K lines on every `.lean` file change is wasteful.
**How to avoid:** Compute density at server startup, cache results keyed by file path + mtime. On file change, only recompute the changed file. Use tokio::spawn_blocking for compression to avoid blocking the async event loop.
**Warning signs:** API response latency spike after file changes. Log compression duration.

### Pitfall 5: Graph Node Density Data Consistency
**What goes wrong:** The graph node carries a `density_bpl` field but the density computation happens on a different schedule than the graph rebuild. Stale density data appears on nodes.
**Why it happens:** Graph data comes from /api/graph (rebuilds on .lean file change); density comes from /api/density (recomputes on file change). Race condition possible.
**How to avoid:** Include density in the graph builder output. When building the graph from .lean files, compute density at the same time using cached compression results. This ensures graph nodes always carry current density data.
**Warning signs:** Nodes showing wrong density after file edits. Fix by coupling density computation to graph rebuild.

### Pitfall 6: CLAUDE.md JavaScript Editing Rules
**What goes wrong:** Phase 8 extends graph-island.js and creates narrative-island.js. CLAUDE.md has strict JS rules: no regex string replacement on template literals, double quotes for apostrophes, no standalone `// ===...` separators.
**Why it happens:** esbuild post-processing changes escape sequences and strips comments.
**How to avoid:** Follow all CLAUDE.md JavaScript rules strictly. Use `// ===// Description` separator format. Use double quotes. Run `node tests/dashboard-smoke.js` before and after every JS edit. [VERIFIED: CLAUDE.md]
**Warning signs:** Build succeeds but runtime errors from esbuild transformations.

## Code Examples

### Parsing @experiment Blocks from Lean Source
```rust
// Pattern: extract @experiment YAML-like blocks from Lean block comments
// Source: reverse-engineered from PhysProof/Validation/WBosonTest.lean

/// A single experimental measurement entry parsed from @experiment blocks.
#[derive(Serialize, Deserialize, Debug, Clone)]
pub struct ExperimentEntry {
    pub name: String,
    pub display_name: String,
    pub lean_def: String,
    pub value: f64,
    pub uncertainty: f64,
    pub unit: String,
    pub theory_bound: String,
    pub theory_bound_name: String,
    pub pass: bool,
    pub reference: String,
    pub doi: String,
    pub year: u32,
    pub lab: String,
    /// Source file where this experiment was defined.
    pub source_file: String,
}

/// Extract the @experiment block from a Lean file's header comment.
fn extract_experiment_block(content: &str) -> Option<String> {
    // Find /- @experiment marker
    let start_marker = "/- @experiment";
    let start = content.find(start_marker)?;
    // Find closing -/ tracking nesting depth
    let block_start = start + start_marker.len();
    let mut depth = 1;
    let bytes = content[block_start..].as_bytes();
    for i in 0..bytes.len().saturating_sub(1) {
        if bytes[i] == b'/' && bytes[i + 1] == b'-' {
            depth += 1;
        } else if bytes[i] == b'-' && bytes[i + 1] == b'/' {
            depth -= 1;
            if depth == 0 {
                return Some(content[block_start..block_start + i].to_string());
            }
        }
    }
    None
}
```
[VERIFIED: format reverse-engineered from WBosonTest.lean lines 19-46]

### NARRATIVE Block Parser
```rust
// Pattern: extract NARRATIVE prose from Lean block comments
// Source: reverse-engineered from PhysProof/Validation/Measurement.lean

/// A literate proof document parsed from /- NARRATIVE ... -/ blocks.
#[derive(Serialize, Deserialize, Debug, Clone)]
pub struct NarrativeDocument {
    pub file: String,
    pub title: String,         // From the module-level /- @dashboard label field or filename
    pub narrative_text: String, // Raw prose from NARRATIVE block
    pub references: Vec<PaperReference>, // From co-located REFERENCES block
}

#[derive(Serialize, Deserialize, Debug, Clone)]
pub struct PaperReference {
    pub kind: String,       // "PAPER" | "TEXTBOOK"
    pub title: String,
    pub url: String,
    pub doi: String,
    pub cited_by: Option<u32>,
    pub summary: String,
}

fn extract_narrative_block(content: &str) -> Option<String> {
    let marker = "/- NARRATIVE";
    let start = content.find(marker)?;
    let text_start = start + marker.len();
    // Find closing -/ at depth 0 (same nesting logic as experiment block)
    find_block_end(&content[text_start..])
        .map(|end| content[text_start..text_start + end].trim().to_string())
}
```
[VERIFIED: format reverse-engineered from Measurement.lean lines 59-71]

### Kolmogorov Density Computation
```rust
// Pattern: gzip compression ratio as Kolmogorov density approximation
// Source: Li & Vitanyi NCD + flate2 crate API

use flate2::Compression;
use flate2::write::GzEncoder;
use std::io::Write;

/// Kolmogorov density metrics for a single Lean file.
#[derive(Serialize, Deserialize, Debug, Clone)]
pub struct FileDensity {
    pub file: String,
    pub original_bytes: usize,
    pub compressed_bytes: usize,
    pub declaration_count: usize,
    pub line_count: usize,
    /// Bits per declaration: (compressed_bytes * 8) / declaration_count
    pub bits_per_decl: f64,
    /// Bits per line: (compressed_bytes * 8) / line_count
    pub bits_per_line: f64,
    /// Compression ratio: compressed / original (lower = more elegant)
    pub compression_ratio: f64,
}

fn compute_density(content: &str, declaration_count: usize) -> FileDensity {
    let original_bytes = content.len();
    let line_count = content.lines().count();

    let mut encoder = GzEncoder::new(Vec::new(), Compression::default());
    encoder.write_all(content.as_bytes()).unwrap();
    let compressed = encoder.finish().unwrap();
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

    FileDensity {
        file: String::new(), // set by caller
        original_bytes,
        compressed_bytes,
        declaration_count,
        line_count,
        bits_per_decl,
        bits_per_line,
        compression_ratio: compressed_bytes as f64 / original_bytes as f64,
    }
}
```
[VERIFIED: flate2 API from crate docs; NCD concept from training data -- ASSUMED for exact Li & Vitanyi citation]

### Density Badge on Graph Nodes (JS)
```javascript
// Source: existing contagion badge pattern from graph-island.js lines 1182-1196
// Extends node rendering with density color gradient + optional numeric badge

// Color scale: low density = green (elegant), high = red (verbose)
var densityColorScale = scaleLinear()
  .domain([0.3, 0.8, 1.5, 3.0])
  .range(["#22c55e", "#3b82f6", "#eab308", "#ef4444"])
  .clamp(true);

// In renderNodes, after shape creation:
if (state.densityOverlayActive && d.density_bpl != null) {
  // Color gradient on border
  nodeShape.style("stroke", densityColorScale(d.density_bpl))
    .style("stroke-width", "2px");

  // Optional numeric badge (toggled via toolbar)
  if (state.densityBadgesVisible) {
    var badgeG = g.append("g")
      .attr("class", "density-badge")
      .attr("transform", "translate(" + (size / 2 + 2) + "," + (-size / 2 - 2) + ")");
    badgeG.append("rect")
      .attr("x", -12).attr("y", -6)
      .attr("width", 24).attr("height", 12)
      .attr("rx", 2)
      .attr("fill", SURFACE_MID)
      .attr("stroke", densityColorScale(d.density_bpl))
      .attr("stroke-width", 1);
    badgeG.append("text")
      .attr("text-anchor", "middle")
      .attr("dominant-baseline", "central")
      .attr("font-size", "7px")
      .attr("fill", TEXT_PRIMARY)
      .text(d.density_bpl.toFixed(1));
  }
}
```
[VERIFIED: codebase pattern from graph-island.js contagion badge]

### Uncertainty Bar Rendering (CSS)
```html
<!-- Pattern: CSS-based uncertainty bar for experimental data table -->
<!-- Renders value +/- uncertainty with visual bar proportional to relative uncertainty -->
<div class="flex items-center gap-2">
  <span class="text-text-primary text-[13px]">80.3602</span>
  <span class="text-text-muted text-[11px]">+/- 0.0099</span>
  <div class="h-1 bg-border-dim rounded-full relative" style="width: 60px;">
    <!-- Uncertainty bar: width = (2 * uncertainty / value) * bar_width -->
    <div class="h-1 bg-accent-cyan rounded-full absolute"
         style="left: 28px; width: 4px;"></div>
  </div>
  <span class="text-text-dim text-[11px]">GeV</span>
</div>
```
[ASSUMED: CSS pattern, not from a specific source. Verified that design tokens exist in UI-SPEC.]

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| Separate JSON data files for experimental data | Lean source IS the database (Measurement structure carries citations) | PhysProof design from inception | Parsers extract from .lean files, not from separate DB |
| Manual compression tools (CLI gzip) | flate2 Rust crate (programmatic gzip) | Stable | Server computes density at startup + on file change |
| Separate literate programming tools (e.g., Alectryon) | NARRATIVE blocks inside Lean doc comments | PhysProof convention | Parser extracts from same .lean files, no external tool needed |

**Existing infrastructure:**
- 25 files with `@experiment` blocks containing 25+ measurement entries with full citation metadata [VERIFIED: codebase grep]
- 163 files with `/- NARRATIVE ... -/` blocks [VERIFIED: codebase grep]
- 166 files with `/- REFERENCES ... -/` blocks with structured PAPER entries [VERIFIED: codebase grep]
- 167 .lean files totaling 104,207 lines for Kolmogorov density computation [VERIFIED: wc -l]
- `Measurement` Lean structure with `experimentName`, `source`, `doi`, `year`, `value`, `uncertainty`, `dimension` fields [VERIFIED: Measurement.lean]
- `TestablePrediction` typeclass with `theoreticalBound` and `measurement` fields for PASS/FAIL [VERIFIED: TestablePrediction.lean]

## Assumptions Log

> List all claims tagged [ASSUMED] in this research. The planner and discuss-phase use this
> section to identify decisions that need user confirmation before execution.

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | Custom line-oriented parser is sufficient for @experiment blocks (no YAML library needed) | Standard Stack | LOW -- if format grows more complex, can add serde_yaml later |
| A2 | CSS uncertainty bars are sufficient (no SVG needed for Dashboard panel) | Code Examples | LOW -- SVG would just be more work, CSS works fine for horizontal bars |
| A3 | gzip via flate2 is the right compression for Kolmogorov density (vs zstd) | Standard Stack | LOW -- both approximate Kolmogorov complexity; gzip is simpler and already transitively available |
| A4 | Li & Vitanyi NCD paper is the correct citation for gzip-based complexity approximation | Don't Hand-Roll | VERY LOW -- well-known result, exact citation details may vary |

## Open Questions (RESOLVED)

1. **RESOLVED: Density computation granularity: file-level vs declaration-level**
   - What we know: The graph shows declaration-level nodes, but compression works best on file-level text. Per-declaration compression of individual function bodies yields noisy results (too small for meaningful compression).
   - What's unclear: Should density be computed per-file and assigned uniformly to all declarations in that file? Or should individual declaration bodies be compressed?
   - Recommendation: Compute per-file density, assign to all declarations in that file. Display as "file-level" in tooltip. This matches what Kolmogorov complexity means at a meaningful scale. Per-declaration would produce noise.

2. **RESOLVED: Static JSON reference data scope for v1**
   - What we know: D-01 says static JSON for PDG/CODATA/LHC data. The Lean source already has 25+ measurement entries with all needed metadata.
   - What's unclear: Should v1 include a comprehensive PDG JSON file (~hundreds of particles), or just the ~25 measurements already referenced in the Lean source?
   - Recommendation: For v1, generate the static JSON from what the @experiment blocks already reference. A comprehensive PDG dump is v2 work. The Lean file IS the database (per Measurement.lean design philosophy).

3. **RESOLVED: NARRATIVE rendering: inline goal states**
   - What we know: PHYS-03 spec says "embedded goal states". NARRATIVE blocks are prose text, not Lean tactic blocks. Goal states would need to come from the LSP or from pre-computed snapshots.
   - What's unclear: How to get goal states into NARRATIVE documents. The LSP provides goal states for cursor positions, but NARRATIVEs are documentation, not code.
   - Recommendation: For v1, render NARRATIVE blocks as rich markdown with KaTeX math and citation links. Goal state embedding is deferred to when the LSP integration (Phase 5) can provide them. Flag this as a v1 limitation.

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|------------|-----------|---------|----------|
| cargo | Rust compilation | Yes | 1.92.0 | -- |
| trunk | WASM build | Yes | 0.21.14 | -- |
| gzip (system) | Not needed (flate2 is programmatic) | Yes | 1.14 | -- |
| zstd (system) | Not needed (flate2 chosen) | Yes | 1.5.7 | -- |

No missing dependencies. All tools available.

## Validation Architecture

### Test Framework
| Property | Value |
|----------|-------|
| Framework | Rust cargo test (server) + dashboard-smoke.js (browser) |
| Config file | Cargo.toml (already configured) |
| Quick run command | `cargo test --features server --lib` |
| Full suite command | `cargo test --features server && node tests/dashboard-smoke.js` |

### Phase Requirements -> Test Map
| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| PHYS-01 | Experimental data parsed from @experiment blocks with PASS/FAIL | unit | `cargo test --features server experimental_data` | Wave 0 |
| PHYS-02 | Citation links and uncertainty values extracted correctly | unit | `cargo test --features server experimental_data::test_citations` | Wave 0 |
| PHYS-03 | NARRATIVE blocks parsed and rendered with KaTeX | unit + smoke | `cargo test --features server narrative::test_parse && node tests/dashboard-smoke.js` | Wave 0 |
| PHYS-04 | Kolmogorov density computed via gzip compression | unit | `cargo test --features server kolmogorov_density::test_compute` | Wave 0 |

### Sampling Rate
- **Per task commit:** `cargo test --features server --lib`
- **Per wave merge:** Full suite including dashboard-smoke.js
- **Phase gate:** Full suite green before verify

### Wave 0 Gaps
- [ ] `src/data/experimental_data.rs` -- parser tests with WBosonTest.lean as fixture
- [ ] `src/data/narrative.rs` -- parser tests with Measurement.lean as fixture
- [ ] `src/data/kolmogorov_density.rs` -- compression ratio tests with known input
- [ ] Dashboard smoke test extended to verify new sections render

## Security Domain

### Applicable ASVS Categories

| ASVS Category | Applies | Standard Control |
|---------------|---------|-----------------|
| V2 Authentication | No | -- |
| V3 Session Management | No | -- |
| V4 Access Control | No | -- |
| V5 Input Validation | Yes | Parser validates @experiment block structure; rejects malformed entries with log warning (fail-open like existing parsers) |
| V6 Cryptography | No | -- |

### Known Threat Patterns for This Phase

| Pattern | STRIDE | Standard Mitigation |
|---------|--------|---------------------|
| XSS via NARRATIVE rendering | Tampering | Reuse escapeHtml from agent-island.js (T-07-09 pattern); KaTeX throwOnError: false |
| Path traversal in file scanning | Tampering | Existing T-04-01 path validation in reparse_db_file (canonicalize + starts_with check) |
| DoS via large file compression | Denial of Service | Cap file size for compression (skip files > 1MB); cache results; use spawn_blocking |
| Malformed @experiment YAML injection | Tampering | Parser uses explicit field extraction, not eval; unknown fields ignored |

## Project Constraints (from CLAUDE.md)

- **JavaScript editing rules:** Never regex-replace on template literals. Double quotes for apostrophes. `// ===// Description` separators only. Run `node tests/dashboard-smoke.js` before and after every JS edit.
- **SVG assets:** Never overwrite hand-crafted SVG files. Check if manually created before writing.
- **Smoke test mandatory:** `node tests/dashboard-smoke.js` before and after every dashboard edit.
- **No emojis in code** (per general instruction).
- **Lean source is read-only for this phase.** Parsers read .lean files but Phase 8 does NOT modify any .lean files. All changes are in the dashboard codebase.

## Sources

### Primary (HIGH confidence)
- PhysProof/Validation/WBosonTest.lean -- canonical @experiment block format with 2 entries, NARRATIVE block, REFERENCES block
- PhysProof/Validation/Measurement.lean -- Measurement structure definition, NARRATIVE block format
- dashboard/.planning/physproof-studio/src/data/mod.rs -- parser module pattern
- dashboard/.planning/physproof-studio/src/server/api.rs -- REST API + ProjectData pattern
- dashboard/.planning/physproof-studio/src/client/ws_client.rs -- WebSocket message type pattern
- dashboard/.planning/physproof-studio/src/client/store.rs -- signal wrapper pattern
- dashboard/.planning/physproof-studio/js/agent-island.js -- KaTeX rendering, splitMathSegments, markdownToHtml
- dashboard/.planning/physproof-studio/js/graph-island.js -- node badge pattern (contagion badge at line 1182)
- dashboard/.planning/physproof-studio/src/client/components/graph/graph_detail.rs -- detail panel section pattern

### Secondary (MEDIUM confidence)
- cargo search: flate2 1.1.9 confirmed [VERIFIED: cargo search]
- codebase grep: 25 @experiment blocks, 163 NARRATIVE blocks, 166 REFERENCES blocks [VERIFIED]
- file count: 167 .lean files, 104,207 total lines [VERIFIED: find + wc]

### Tertiary (LOW confidence)
- Li & Vitanyi NCD reference for gzip-based Kolmogorov approximation [ASSUMED: well-known result]

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH -- zero new npm deps, one well-known Rust crate (flate2)
- Architecture: HIGH -- all patterns directly extend existing codebase patterns verified by reading source
- Pitfalls: HIGH -- pitfalls identified from actual code inspection (Lean comment nesting, rational vs float, esbuild rules)
- Data format: HIGH -- @experiment and NARRATIVE formats reverse-engineered from 25+ existing files

**Research date:** 2026-04-10
**Valid until:** 2026-05-10 (stable -- data formats are project-internal, no external API changes expected)
