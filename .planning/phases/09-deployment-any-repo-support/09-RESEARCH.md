# Phase 09: Deployment & Any-Repo Support - Research

**Researched:** 2026-04-11
**Domain:** Lean4 project auto-discovery, Docker optimization, production deployment, generic sorry scanning
**Confidence:** HIGH

## Summary

Phase 9 transforms PhysProof Studio from a single-project tool into a generic Lean4 observatory. The core technical challenges are: (1) parsing both `lakefile.lean` and `lakefile.toml` formats to extract package metadata, source directories, and dependencies; (2) building sorry tracking and dependency graphs for arbitrary Lean4 repos without PhysProof-specific DB files; (3) optimizing Docker startup to hit the 60-second cold-start target with Mathlib olean caching; and (4) implementing a welcome screen with repo picker using Leptos + web-sys localStorage.

The existing codebase is well-prepared -- `ProjectData` already wraps every DB field in `Option`, the graph builder already creates empty fallbacks, and `scan_declarations`/`scan_imports` functions work via regex on raw `.lean` files. The main work is: generalizing the import scanner from `PhysProof`-hardcoded to dynamic package names, adding a lakefile parser, creating a generic sorry scanner independent of `.sorry-db`, adding a config/settings API for project switching, and implementing the welcome screen component.

**Primary recommendation:** Build a `LakeProject` struct that parses either lakefile format, provides source directory/package name/dependencies, and feeds into generalized versions of the existing graph builder and sorry scanner. Keep all enriched-metadata features (attempt history, contagion, audit) gated on `Option::is_some()` checks that already exist.

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions
- D-01: Graceful degradation + feature tier hints (never crash on missing data). Studio never crashes on missing data -- parsers return empty results for absent `.sorry-db`, `.contagion-db`, `.audit-db`, `@experiment` blocks. Panels that require enriched metadata show empty states with subtle hints about what features unlock with metadata files. No blocking errors, no feature gates -- just progressive enhancement.
- D-02: Repo Onboarding UX -- First-run wizard. When no repo is configured, Studio shows a welcome screen with "Open Repository", recent repos list, and "Try PhysProof Demo" shortcut. `PROJECT_DIR` env var remains as headless/CI override.
- D-03: PhysProof Reference Loading -- Git clone on demand. "Try PhysProof Demo" clones PhysProof repo on first click. No snapshot bundled in Docker image. Clone target: named Docker volume or `~/.physproof-studio/demo/`.
- D-04: Production Hardening -- Startup speed priority. (1) Pre-pull Mathlib oleans into named Docker volume, parallel service startup, lazy LSP init. Target: 60s cold start. (2) Image size: multi-stage builds, strip debug symbols, target <500MB studio image. (3) CI/CD: GitHub Actions for build + test + GHCR push.

### Claude's Discretion
- D-05: Lakefile Auto-Discovery -- how to detect and parse lakefile structure. This research provides the recommendation.
- D-06: Feature Degradation Matrix -- exact matrix of which features work at each tier. This research defines the tiers.

### Deferred Ideas (OUT OF SCOPE)
None -- this is the final phase.
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| INFRA-02 | Support any Lean4 git repository: auto-discovers lakefile structure, builds dependency graph, surfaces sorry tracking | Lakefile parsing (TOML + Lean), generic sorry scanner, generalized import scanner |
| INFRA-05 | Ships with PhysProof as pre-loaded reference project at scale (500+ declarations, 111 sorrys, 541 proofs) | Git clone on demand, `lake exe cache get` for oleans, feature tier detection |
</phase_requirements>

## Standard Stack

### Core (already in Cargo.toml)
| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| toml (Rust crate) | 0.8 | Parse lakefile.toml | De facto TOML parser for Rust; serde-compatible [VERIFIED: existing Cargo.toml uses serde] |
| regex | 1 | Parse lakefile.lean declarations, sorry scanning | Already in Cargo.toml [VERIFIED: Cargo.toml] |
| glob | 0.3 | Walk .lean files in project directories | Already in Cargo.toml [VERIFIED: Cargo.toml] |
| web-sys (Storage) | 0.3 | localStorage for recent repos and settings | Storage feature already enabled in Cargo.toml [VERIFIED: Cargo.toml line 39] |
| serde / serde_json | 1 | Serialize/deserialize project config, lakefile data | Already in Cargo.toml [VERIFIED: Cargo.toml] |

### New Dependencies
| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| toml | 0.8 | Parse `lakefile.toml` TOML format | Server feature only; lakefile discovery |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| Hand-written TOML parser | toml crate | toml crate is maintained by the Rust ecosystem, handles edge cases; hand-roll is bug-prone |
| leptos-use (storage) | Direct web-sys Storage | web-sys Storage is already a dependency; leptos-use would add ~30 features we don't need for 2 localStorage calls |
| Bundled PhysProof snapshot | Git clone on demand | Clone requires network but always delivers latest; bundling adds ~500MB to image and goes stale |

**Installation (addition to Cargo.toml):**
```toml
toml = { version = "0.8", optional = true }
```
Add to `server` feature gate.

## Architecture Patterns

### Recommended Project Structure Changes
```
src/
  data/
    lake_project.rs       # NEW: lakefile.toml + lakefile.lean parser
    generic_sorry.rs      # NEW: sorry scanner for repos without .sorry-db
  server/
    project_manager.rs    # NEW: multi-repo management, project switching
    graph_builder.rs      # MODIFIED: generalized import scanner
    api.rs                # MODIFIED: new endpoints for project config
  client/
    components/
      welcome/
        mod.rs            # NEW: welcome screen module
        welcome_screen.rs # NEW: repo picker + demo button
        recent_repos.rs   # NEW: recent repos list from localStorage
```

### Pattern 1: LakeProject Configuration Struct
**What:** A unified struct representing any Lean4 project's metadata, parsed from either lakefile format.
**When to use:** Every time Studio loads or switches a project.
**Example:**
```rust
// Source: Lake documentation + lakefile.toml format spec
#[derive(Serialize, Deserialize, Debug, Clone)]
pub struct LakeProject {
    pub name: String,
    pub version: Option<String>,
    pub src_dir: String,             // default: "." (package root)
    pub lean_libs: Vec<LeanLib>,
    pub dependencies: Vec<LakeDep>,
    pub lean_toolchain: Option<String>,
    pub format: LakefileFormat,      // Toml or Lean
}

#[derive(Serialize, Deserialize, Debug, Clone)]
pub struct LeanLib {
    pub name: String,
    pub src_dir: Option<String>,     // overrides package srcDir
    pub roots: Vec<String>,          // root modules; default: [name]
}

#[derive(Serialize, Deserialize, Debug, Clone)]
pub struct LakeDep {
    pub name: String,
    pub source: DepSource,           // Git { url, rev } | Path { path }
}

pub enum LakefileFormat { Toml, Lean }
```

### Pattern 2: Feature Tier Detection
**What:** On project load, probe for existence of metadata files and compute feature tier.
**When to use:** After project directory is resolved, before rendering UI.
**Example:**
```rust
pub struct FeatureTier {
    pub level: u8,                    // 1-4
    pub has_sorry_db: bool,
    pub has_contagion_db: bool,
    pub has_audit_db: bool,
    pub has_experimental: bool,
    pub available_features: Vec<String>,
    pub upgrade_hints: Vec<String>,
}

pub fn detect_feature_tier(project_dir: &Path) -> FeatureTier {
    let has_sorry_db = project_dir.join(".sorry-db").exists();
    let has_contagion_db = project_dir.join(".contagion-db").exists();
    let has_audit_db = project_dir.join(".audit-db").exists();
    // ... compute tier
}
```

### Pattern 3: Generic Sorry Scanner
**What:** Scan .lean files directly for `sorry` tokens and extract declaration context.
**When to use:** Any Lean4 repo without `.sorry-db` (Tier 1).
**Example:**
```rust
/// A sorry found by scanning source files (no .sorry-db needed).
pub struct GenericSorry {
    pub file: String,
    pub line: u32,
    pub enclosing_decl: Option<String>,  // nearest theorem/def/lemma
    pub enclosing_kind: Option<String>,
    pub in_proof_block: bool,            // inside `by` ... block
}

/// Scan a .lean file for sorry tokens with declaration context.
pub fn scan_sorrys(content: &str, file_path: &str) -> Vec<GenericSorry> {
    // Strategy: two-pass scan
    // Pass 1: Build declaration map (line -> decl_name, kind)
    // Pass 2: Find `sorry` tokens, attribute to nearest enclosing decl
    // Key regex: r"\bsorry\b" (word boundary to avoid "sorry" in strings/comments)
    // Must filter: skip sorry in comments (-- sorry, /- sorry -/)
    // Must filter: skip sorry in string literals
}
```

### Pattern 4: Generalized Import Scanner
**What:** Extend existing `scan_imports` to handle any package name, not just `PhysProof`.
**When to use:** Building dependency graph for arbitrary repos.
**Example:**
```rust
/// Scan ALL imports from a .lean file (not just PhysProof-prefixed).
/// Filter external vs internal based on the project's lean_lib names.
pub fn scan_all_imports(content: &str) -> Vec<ImportEntry> {
    let import_re = Regex::new(r"(?m)^import\s+(\S+)").unwrap();
    import_re.captures_iter(content)
        .map(|cap| {
            let module = cap[1].to_string();
            let is_mathlib = module.starts_with("Mathlib.");
            ImportEntry { module, is_mathlib }
        })
        .collect()
}

/// Classify imports as internal or external based on LakeProject metadata.
pub fn classify_import(import: &str, project: &LakeProject) -> ImportKind {
    for lib in &project.lean_libs {
        // Check if import starts with any known lib root
        for root in &lib.roots {
            if import.starts_with(root) { return ImportKind::Internal; }
        }
    }
    if import.starts_with("Mathlib.") { return ImportKind::Mathlib; }
    ImportKind::External
}
```

### Pattern 5: Welcome Screen with localStorage
**What:** Leptos component using web-sys Storage directly for recent repos.
**When to use:** First-run or when no project is configured.
**Example:**
```rust
// web-sys Storage is already enabled in Cargo.toml features
fn get_recent_repos() -> Vec<RecentRepo> {
    let window = web_sys::window().unwrap();
    let storage = window.local_storage().unwrap().unwrap();
    let json = storage.get_item("physproof_studio_recent_repos").unwrap();
    json.map(|s| serde_json::from_str(&s).unwrap_or_default())
        .unwrap_or_default()
}
```

### Anti-Patterns to Avoid
- **Hardcoded package names in scanners:** The current `scan_imports` function hardcodes `PhysProof` as the internal package prefix. This must be parameterized by the `LakeProject.lean_libs` roots.
- **Blocking on missing DB files:** Never `unwrap()` or `expect()` on DB file reads. The existing `Option` pattern in `ProjectData` is correct -- extend it to the welcome/onboarding flow.
- **Eager LSP initialization:** Don't start the Lean4 LSP process until the user opens a file in the editor. LSP startup is slow (10-30s) and memory-heavy (4-14GB).
- **Monolithic re-parse on project switch:** When switching projects, invalidate all cached data, re-run lakefile discovery, re-scan files. Don't try to diff -- just reset.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| TOML parsing | Custom lakefile.toml parser | `toml` crate with serde | Handles quoting, arrays of tables, nested sections -- all needed for lakefile.toml's `[[require]]` and `[[lean_lib]]` syntax |
| File watching | Custom inotify/poll loop | `notify` crate (already in deps) | Cross-platform, debounced, handles rename/move edge cases |
| Docker image build | Shell scripts with manual layer management | Multi-stage Dockerfile with BuildKit cache mounts | Layer caching, cache-mount for cargo registry, reproducible builds |
| Git cloning for demo | Shell out to `git` directly | `std::process::Command("git")` with proper error handling | Need timeout, progress reporting, and cleanup on failure -- but still use the `git` CLI, not libgit2 (too heavy) |
| Sorry comment filtering | Simple line-by-line check | State machine tracking comment depth | Lean4 has nested block comments `/- /- -/ -/` -- a naive regex won't handle depth correctly |

**Key insight:** The existing codebase already solves 80% of the problem -- the graph builder, sorry DB parser, and data pipeline all use `Option` wrapping. Phase 9's main contribution is the lakefile parser and the orchestration layer that connects everything for arbitrary repos.

## Feature Degradation Matrix (D-06)

| Feature | Tier 1 (any Lean4) | Tier 2 (+.sorry-db) | Tier 3 (+.contagion-db +.audit-db) | Tier 4 (PhysProof-enriched) |
|---------|-------------------|---------------------|-------------------------------------|----------------------------|
| File tree | Full | Full | Full | Full |
| Editor + LSP | Full | Full | Full | Full |
| Dependency graph | Import-based DAG | + sorry-status coloring | + contagion overlay | + critical paths to mass gap |
| Sorry count | Regex scan count | + per-sorry metadata | + blocker classification | + experiment links |
| Sorry table | File + line + decl | + difficulty, strategy | + blocked_by, contagion | + attempt history |
| Burndown charts | N/A | Over time from DB | Full | Full |
| Health grades | N/A | Basic (sorry count) | Full (composite score) | Full |
| Attempt history | N/A | Full | Full | Full |
| Contagion chains | N/A | N/A | Full | Full |
| Audit findings | N/A | N/A | Full | Full |
| Experimental data | N/A | N/A | N/A | Full |
| Narratives | N/A | N/A | N/A | Full |
| Kolmogorov density | N/A | N/A | N/A | Full |

**Empty state hints pattern:** For N/A features, show a muted card with text like "Add a .sorry-db file to unlock attempt history, difficulty ratings, and burndown charts." Include a help link to PhysProof's sorry-db documentation.

## Lakefile Auto-Discovery (D-05 Recommendation)

**Detection order:**
1. Check for `lakefile.toml` in project root (preferred -- fully parseable with `toml` crate)
2. Check for `lakefile.lean` in project root (fallback -- regex-based extraction)
3. Check for `lean-toolchain` file (minimal -- confirms this is a Lean project)
4. None found: show error "No lakefile found. Is this a Lean4 project?"

**lakefile.toml parsing (HIGH confidence):**
The TOML format is fully declarative and maps directly to serde structs. [CITED: https://lean-lang.org/doc/reference/latest/Build-Tools-and-Distribution/Lake/]

Key fields to extract:
- `name` (required) -- package name
- `[[lean_lib]]` sections -- each with `name`, optional `srcDir`, optional `roots`
- `[[require]]` sections -- dependencies with `name`, `git`/`path`/`scope`, `rev`
- Top-level `srcDir` -- default source directory (defaults to package root ".")
- `defaultTargets` -- which libs/exes build by default

```toml
# Example: PhysProof's lakefile.toml
name = "PhysProof"
version = "0.1.0"
defaultTargets = ["PhysProof"]

[[require]]
name = "mathlib"
scope = "leanprover-community"
rev = "v4.30.0-rc1"

[[lean_lib]]
name = "PhysProof"
```

**lakefile.lean parsing (MEDIUM confidence):**
The Lean format is programmatic -- arbitrary Lean code can appear. Full parsing requires the Lean compiler. Use regex extraction for the common declarative subset:

```rust
// Extract package name
let pkg_re = Regex::new(r#"(?m)^package\s+[«]?(\w+)[»]?"#).unwrap();

// Extract lean_lib targets
let lib_re = Regex::new(r#"(?m)^(?:@\[.*\]\s*)?lean_lib\s+[«]?(\w+)[»]?"#).unwrap();

// Extract require dependencies
let req_re = Regex::new(
    r#"(?m)^require\s+(\w+)\s+from\s+git\s+"([^"]+)"(?:\s+@\s+"([^"]+)")?"#
).unwrap();

// Extract srcDir
let src_re = Regex::new(r#"(?m)srcDir\s*:=\s*"([^"]+)""#).unwrap();
```

Limitation: This won't handle `meta if` conditionals or `run_io` dynamic config. For those rare cases, fall back to scanning the file tree for `.lean` files. [CITED: https://lean-lang.org/doc/reference/latest/Build-Tools-and-Distribution/Lake/]

**lean-toolchain parsing:**
Single-line file containing toolchain identifier (e.g., `leanprover/lean4:v4.30.0-rc1`). [VERIFIED: PhysProof's lean-toolchain file]

```rust
pub fn parse_lean_toolchain(content: &str) -> Option<String> {
    let trimmed = content.trim();
    if !trimmed.is_empty() { Some(trimmed.to_string()) } else { None }
}
```

## Docker Optimization

### Mathlib Olean Caching Strategy
**The key command:** `lake exe cache get` downloads pre-compiled Mathlib oleans from the community cache. These must match the exact Lean toolchain version. [CITED: https://github.com/leanprover-community/mathlib4]

**Docker volume strategy:**
```yaml
volumes:
  mathlib-cache:       # Persists across container restarts
  demo-repo:           # PhysProof clone for demo mode
```

Mount the `.lake` directory (where oleans live) to the named volume:
```yaml
lean4:
  volumes:
    - ${PROJECT_DIR:-.}:/repo:ro
    - mathlib-cache:/repo/.lake   # Persist oleans
```

**Startup sequence for 60s target:**
1. Studio container starts immediately (Rust binary, ~2s) [ASSUMED]
2. Lean4 container starts, elan selects toolchain (~5s)
3. If mathlib-cache volume has matching oleans, skip download
4. If cache miss, `lake exe cache get` runs (~30-120s depending on network) [ASSUMED]
5. LSP is NOT started until user opens a file (lazy init per D-04)

**Cold start breakdown (with cached oleans):**
- Studio binary startup: ~2s [ASSUMED]
- Lean4 container + elan: ~5s [ASSUMED]
- File scanning + data parse: ~3s for 650 files [ASSUMED]
- Agent sidecar: ~3s (Node.js startup) [ASSUMED]
- Total: ~13s (well under 60s target)

**Cold start without cached oleans:**
- Everything above + `lake exe cache get`: ~60-180s depending on Mathlib version size and network speed
- This exceeds the 60s target -- the welcome screen should show progress and explain what's happening

### Multi-Stage Build Optimization
The existing Dockerfile.studio already uses multi-stage builds. Enhancements: [CITED: https://docs.docker.com/build/cache/optimize/]

```dockerfile
# Stage 1: Builder with BuildKit cache mounts
FROM rust:1.86-bookworm AS builder
RUN rustup target add wasm32-unknown-unknown
RUN cargo install trunk

WORKDIR /build
COPY Cargo.toml Cargo.lock* ./
RUN mkdir -p src && echo "fn main() {}" > src/main.rs && echo "" > src/lib.rs

# Cache cargo registry and target dir across builds
RUN --mount=type=cache,target=/usr/local/cargo/registry \
    --mount=type=cache,target=/usr/local/cargo/git \
    --mount=type=cache,target=/build/target \
    cargo fetch --features server

COPY src/ src/
COPY index.html tailwind.css Trunk.toml ./

# Build with cache mounts
RUN --mount=type=cache,target=/usr/local/cargo/registry \
    --mount=type=cache,target=/usr/local/cargo/git \
    --mount=type=cache,target=/build/target \
    cargo build --release --features server && \
    cp target/release/physproof-studio /usr/local/bin/

RUN trunk build --release

# Stage 2: Minimal runtime
FROM debian:bookworm-slim AS runtime
RUN apt-get update && apt-get install -y --no-install-recommends curl git && \
    rm -rf /var/lib/apt/lists/*
COPY --from=builder /usr/local/bin/physproof-studio /usr/local/bin/
COPY --from=builder /build/dist/ /app/dist/
WORKDIR /app
EXPOSE 8080
CMD ["physproof-studio"]
```

Key additions to existing Dockerfile:
1. BuildKit `--mount=type=cache` for cargo registry, git, and target directories
2. `git` in runtime image (needed for D-03 PhysProof clone on demand)
3. Copy binary from cache mount (target/ is ephemeral in cache mounts)

### Lean4 Container Version Update
The existing Dockerfile.lean4 hardcodes `v4.29.0-rc6` but the project is on `v4.30.0-rc1`. This must be parameterized:

```dockerfile
ARG LEAN_VERSION=v4.30.0-rc1
RUN elan toolchain install leanprover/lean4:${LEAN_VERSION}
```

### Image Size Targets
| Image | Current Estimate | Target | Strategy |
|-------|-----------------|--------|----------|
| Studio | ~200MB | <500MB | Multi-stage, bookworm-slim base, stripped binary |
| Lean4 | ~500MB | ~500MB | Ubuntu 24.04 minimal + elan + toolchain |
| Agent | ~150MB | <200MB | node:22-slim + production deps only |

The studio image should stay well under 500MB since the Rust binary is ~20-40MB and the WASM dist is ~5-10MB. [ASSUMED]

## GitHub Actions CI/CD Pipeline

**Workflow structure:** [CITED: https://docs.github.com/en/actions/publishing-packages/publishing-docker-images]

```yaml
name: CI/CD
on:
  push:
    branches: [main]
    tags: ['v*']
  pull_request:
    branches: [main]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: dtolnay/rust-toolchain@stable
        with:
          targets: wasm32-unknown-unknown
      - uses: actions/cache@v4
        with:
          path: |
            ~/.cargo/registry
            ~/.cargo/git
            target
          key: ${{ runner.os }}-cargo-${{ hashFiles('**/Cargo.lock') }}
      - run: cargo test --features server
      - uses: actions/setup-node@v4
        with: { node-version: 22 }
      - run: cd js && npm ci && npx vitest run

  docker:
    needs: test
    if: github.event_name == 'push'
    runs-on: ubuntu-latest
    permissions:
      packages: write
    steps:
      - uses: actions/checkout@v4
      - uses: docker/login-action@v3
        with:
          registry: ghcr.io
          username: ${{ github.actor }}
          password: ${{ secrets.GITHUB_TOKEN }}
      - uses: docker/setup-buildx-action@v3
      - uses: docker/build-push-action@v6
        with:
          context: .
          file: docker/Dockerfile.studio
          push: true
          tags: ghcr.io/${{ github.repository }}/studio:${{ github.sha }}
          cache-from: type=gha
          cache-to: type=gha,mode=max
```

## Common Pitfalls

### Pitfall 1: Hardcoded PhysProof Package Name in Scanners
**What goes wrong:** The existing `scan_imports` function uses `r"(?m)^import\s+(PhysProof\.\S+)"` which only matches PhysProof imports. Any other Lean4 repo's internal imports are silently dropped.
**Why it happens:** Written for a single-project use case.
**How to avoid:** Parameterize the import scanner with the project's `lean_lib` root names from `LakeProject`. Use `scan_all_imports` (Pattern 4 above), then classify via `LakeProject` metadata.
**Warning signs:** Dependency graph shows zero edges for non-PhysProof repos.

### Pitfall 2: Sorry in Comments and Strings
**What goes wrong:** Naive `\bsorry\b` regex matches `sorry` in comments (`-- sorry about this`) and string literals (`"sorry message"`).
**Why it happens:** Lean4 has single-line comments (`--`), nested block comments (`/- ... -/`), and string literals.
**How to avoid:** Build a simple state machine: track whether current position is inside a comment (with nesting depth for block comments) or string literal. Only count `sorry` tokens in code context.
**Warning signs:** Sorry count is inflated compared to `lake build` warning count.

### Pitfall 3: lakefile.lean Dynamic Configuration
**What goes wrong:** Some projects use `meta if`, `run_io`, or `get_config?` in lakefile.lean. Regex extraction misses these computed values.
**Why it happens:** lakefile.lean is arbitrary Lean code, not just declarative config.
**How to avoid:** Handle gracefully -- if regex extraction finds no `lean_lib` declarations, fall back to scanning the directory tree for `.lean` files and inferring the root module from directory structure. Log a warning.
**Warning signs:** `LakeProject.lean_libs` is empty after parsing lakefile.lean.

### Pitfall 4: Mathlib Olean Version Mismatch
**What goes wrong:** Cached oleans were built with Lean v4.29 but the project uses v4.30. `lake build` silently rebuilds everything from scratch (hours of compilation).
**Why it happens:** The cached volume persists across container restarts. When the project updates its `lean-toolchain`, the cache becomes stale.
**How to avoid:** On startup, compare `lean-toolchain` version with a marker file in the cache volume. If mismatched, run `lake exe cache get` to download fresh oleans. Store a `.cache-version` sentinel file.
**Warning signs:** `lake build` takes hours instead of seconds; container OOMs at 12GB limit.

### Pitfall 5: Docker Named Volume Ownership
**What goes wrong:** The studio container runs as root but the lean4 container runs as user `lean` (UID 1000). Volumes mounted by both have permission conflicts.
**Why it happens:** Named volumes inherit ownership from the first container that mounts them.
**How to avoid:** Either run both containers as the same user, or use `chown` in the entrypoint script of the lean4 container.
**Warning signs:** `lake exe cache get` fails with EACCES on the cache volume.

### Pitfall 6: Project Directory Bind Mount Read-Only Conflict
**What goes wrong:** The lean4 container mounts `/repo:ro` but `lake exe cache get` and `lake build` need to write to `/repo/.lake/`.
**Why it happens:** The existing docker-compose.yml mounts PROJECT_DIR as read-only for lean4.
**How to avoid:** Either mount as `:rw` for lean4, or overlay the `.lake` directory with a named volume so writes go to the volume, not the bind mount.
**Warning signs:** `lake exe cache get` fails with read-only filesystem errors.

### Pitfall 7: Welcome Screen State Race
**What goes wrong:** On first load, the welcome screen renders. User clicks "Open Repository". Server receives path and starts scanning. Meanwhile, the welcome screen is still displayed. UI flickers between welcome and dashboard.
**Why it happens:** Async project loading with no intermediate state.
**How to avoid:** Add a `ProjectState` enum: `NoProject | Loading { path, progress } | Loaded { project }`. Show a loading screen with progress during scanning.
**Warning signs:** Brief flash of welcome screen after project is configured.

## Code Examples

### Lakefile TOML Parser
```rust
// Source: toml crate serde integration + Lake docs
use serde::Deserialize;

#[derive(Deserialize, Debug)]
struct LakefileToml {
    name: String,
    #[serde(default)]
    version: Option<String>,
    #[serde(rename = "srcDir", default = "default_src_dir")]
    src_dir: String,
    #[serde(rename = "defaultTargets", default)]
    default_targets: Vec<String>,
    #[serde(rename = "lean_lib", default)]
    lean_libs: Vec<LeanLibToml>,
    #[serde(rename = "require", default)]
    requires: Vec<RequireToml>,
}

fn default_src_dir() -> String { ".".to_string() }

#[derive(Deserialize, Debug)]
struct LeanLibToml {
    name: String,
    #[serde(rename = "srcDir")]
    src_dir: Option<String>,
    #[serde(default)]
    roots: Vec<String>,
}

#[derive(Deserialize, Debug)]
struct RequireToml {
    name: String,
    #[serde(default)]
    scope: Option<String>,
    #[serde(default)]
    git: Option<String>,
    #[serde(default)]
    path: Option<String>,
    #[serde(default)]
    rev: Option<String>,
}

pub fn parse_lakefile_toml(content: &str) -> Result<LakeProject, Box<dyn std::error::Error>> {
    let toml: LakefileToml = toml::from_str(content)?;
    Ok(LakeProject {
        name: toml.name,
        version: toml.version,
        src_dir: toml.src_dir,
        lean_libs: toml.lean_libs.into_iter().map(|l| LeanLib {
            name: l.name.clone(),
            src_dir: l.src_dir,
            roots: if l.roots.is_empty() { vec![l.name] } else { l.roots },
        }).collect(),
        dependencies: toml.requires.into_iter().map(|r| LakeDep {
            name: r.name,
            source: if let Some(path) = r.path {
                DepSource::Path { path }
            } else {
                DepSource::Git {
                    url: r.git.unwrap_or_default(),
                    rev: r.rev.unwrap_or_default(),
                    scope: r.scope,
                }
            },
        }).collect(),
        lean_toolchain: None, // parsed separately
        format: LakefileFormat::Toml,
    })
}
```

### Generic Sorry Scanner
```rust
// Source: Lean4 sorry tactic documentation + PhysProof sorry patterns
use regex::Regex;

pub fn scan_sorrys_in_file(content: &str, file_path: &str) -> Vec<GenericSorry> {
    let sorry_re = Regex::new(r"\bsorry\b").unwrap();
    let decl_re = Regex::new(
        r"(?m)^(theorem|def|lemma|instance|axiom|structure|opaque)\s+([\w.']+)"
    ).unwrap();

    // Build declaration map: line_number -> (kind, name)
    let mut decl_at_line: Vec<(usize, String, String)> = Vec::new();
    for cap in decl_re.captures_iter(content) {
        let line = content[..cap.get(0).unwrap().start()]
            .chars().filter(|&c| c == '\n').count() + 1;
        decl_at_line.push((line, cap[1].to_string(), cap[2].to_string()));
    }

    // Track comment state for filtering
    let mut results = Vec::new();
    let lines: Vec<&str> = content.lines().collect();

    let mut in_block_comment = 0i32;  // nesting depth

    for (line_idx, line) in lines.iter().enumerate() {
        let line_num = line_idx + 1;

        // Track block comment nesting
        // (simplified -- real impl needs char-by-char for nested /- ... -/)
        for window in line.as_bytes().windows(2) {
            if window == b"/-" { in_block_comment += 1; }
            if window == b"-/" && in_block_comment > 0 { in_block_comment -= 1; }
        }

        if in_block_comment > 0 { continue; }

        // Skip line comments
        let code_part = if let Some(idx) = line.find("--") {
            &line[..idx]
        } else {
            line
        };

        // Find sorry tokens in code
        for mat in sorry_re.find_iter(code_part) {
            // Find enclosing declaration
            let enclosing = decl_at_line.iter()
                .rev()
                .find(|(dl, _, _)| *dl <= line_num);

            results.push(GenericSorry {
                file: file_path.to_string(),
                line: line_num as u32,
                enclosing_decl: enclosing.map(|(_, _, n)| n.clone()),
                enclosing_kind: enclosing.map(|(_, k, _)| k.clone()),
                in_proof_block: code_part[..mat.start()].contains("by")
                    || lines[..line_idx].iter().rev()
                        .take(20)
                        .any(|l| l.trim().ends_with("by") || l.trim() == "by"),
            });
        }
    }

    results
}
```

### Project Manager API
```rust
// Source: existing api.rs pattern extended for project switching
// New endpoints for Phase 9

/// POST /api/project/open -- switch to a different project directory
/// Body: { "path": "/path/to/lean4/project" }
async fn open_project(
    State(state): State<AppState>,
    Json(req): Json<OpenProjectRequest>,
) -> Result<Json<ProjectInfo>, (StatusCode, Json<serde_json::Value>)> {
    let path = PathBuf::from(&req.path);

    // Validate: is this a Lean4 project?
    let lake_project = discover_lake_project(&path)
        .map_err(|e| (StatusCode::BAD_REQUEST, Json(json!({"error": e.to_string()}))))?;

    // Detect feature tier
    let tier = detect_feature_tier(&path);

    // Re-scan project data
    let project_data = load_project_data(&path);

    // Update shared state
    {
        let mut data = state.project_data.write().await;
        *data = project_data;
    }

    // Broadcast project change via WebSocket
    // ...

    Ok(Json(ProjectInfo { lake_project, tier }))
}

/// GET /api/project/info -- current project metadata
async fn project_info(State(state): State<AppState>) -> Json<Option<ProjectInfo>> {
    // ...
}
```

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| `lakefile.lean` only | Both `lakefile.lean` and `lakefile.toml` | Lean4 v4.3+ (2024) | Must support both formats; TOML is now preferred for new projects [CITED: Lake docs] |
| Manual `lean-toolchain` with nightly refs | Resolved refs (`owner/repo:version`) | Elan recent versions | Toolchain strings like `leanprover/lean4:v4.30.0-rc1` are canonical [CITED: https://github.com/leanprover/elan] |
| `lake exe cache get` with no version check | `lake exe cache get` with toolchain matching | Always | Oleans must match exact toolchain version or they're silently rebuilt [CITED: mathlib4 wiki] |
| `warn.sorry` default false | `warn.sorry` default true (Lean 4.22+) | 2025 | Lean now warns by default on sorry usage [CITED: Lean 4.22 release notes] |
| Docker Compose v2 | Docker Compose v2 (merged into Docker CLI) | 2023 | `docker compose` (no hyphen) is the standard command [VERIFIED: Docker docs] |

**Deprecated/outdated:**
- `docker-compose` (hyphenated): Use `docker compose` instead. The standalone docker-compose binary is deprecated.
- Lean4 `lake` as separate repo: Lake is now merged into the lean4 monorepo. The `leanprover/lake` GitHub repo is archived.

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | Studio binary startup time ~2s | Docker Optimization | If slower, overall cold start increases but still likely under 60s |
| A2 | Lean4 container + elan startup ~5s | Docker Optimization | Could be 10-15s with cold elan; affects cold start target |
| A3 | File scanning + data parse ~3s for 650 files | Docker Optimization | For very large repos could be 10s+; unlikely to break 60s target |
| A4 | Agent sidecar ~3s startup | Docker Optimization | Node.js cold start is typically 1-5s; low risk |
| A5 | Studio image stays under 500MB | Docker Optimization | Rust release binary is typically 20-40MB; WASM+assets ~10MB; bookworm-slim base ~80MB; total should be ~150MB |
| A6 | `lake exe cache get` takes 30-120s on cache miss | Docker Optimization | Depends on Mathlib version size and network; could be 5+ minutes for slow connections |

## Open Questions

1. **Cache volume mount strategy for `.lake` directory**
   - What we know: Lean4 needs read-write access to `.lake/` for oleans, but the project repo mount is `:ro` in current docker-compose.yml
   - What's unclear: Whether overlaying `.lake/` with a named volume on a `:ro` bind mount works correctly in Docker, or if the entire bind mount needs to be `:rw`
   - Recommendation: Test with `:rw` first (simpler), then optimize to overlay volume if needed for security

2. **PhysProof demo clone size and time**
   - What we know: Full PhysProof repo is ~50MB+ with history; `git clone --depth 1` reduces to ~10-20MB
   - What's unclear: Exact clone time on various network speeds; whether Mathlib oleans are needed for demo mode (they are, for LSP)
   - Recommendation: Use `git clone --depth 1` for the demo; show progress bar during clone; don't attempt LSP until clone + `lake exe cache get` complete

3. **lakefile.lean prevalence vs lakefile.toml**
   - What we know: Newer projects tend to use TOML (PhysProof uses TOML); older and more complex projects use Lean format
   - What's unclear: What percentage of Lean4 projects on Reservoir use each format
   - Recommendation: Support both; prioritize TOML parsing (easier, more reliable) and use regex for Lean format with graceful fallback

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|------------|-----------|---------|----------|
| Rust + Cargo | Studio build | Yes | 1.92.0 | -- |
| wasm32-unknown-unknown | WASM build | Yes | installed | -- |
| Trunk | WASM build pipeline | Yes | 0.21.14 | -- |
| Node.js + npm | Agent sidecar, vitest | Yes | v25.8.1 / 11.12.0 | -- |
| vitest | JS tests | Yes | 4.1.4 | -- |
| Docker | Container builds | No | -- | Build/test locally without containers; Docker required for deployment |
| gh CLI | GHCR push | Yes | 2.88.1 | -- |

**Missing dependencies with no fallback:**
- Docker: Not installed on dev machine. Container builds and docker-compose testing must happen in CI or a separate environment. Plan files that create Dockerfiles can be written and tested for syntax, but actual container builds cannot be verified locally.

**Missing dependencies with fallback:**
- None.

## Validation Architecture

### Test Framework
| Property | Value |
|----------|-------|
| Framework (Rust) | cargo test (built-in) |
| Framework (JS) | vitest 4.1.4 |
| Config file (Rust) | Cargo.toml `[dev-dependencies]` |
| Config file (JS) | `js/vitest.config.mjs` |
| Quick run command (Rust) | `cargo test --features server` |
| Quick run command (JS) | `cd js && npx vitest run` |
| Full suite command | `cargo test --features server && cd js && npx vitest run` |

### Phase Requirements to Test Map
| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| INFRA-02a | lakefile.toml parsed correctly | unit | `cargo test --features server lake_project` | Wave 0 |
| INFRA-02b | lakefile.lean parsed with regex | unit | `cargo test --features server lake_project` | Wave 0 |
| INFRA-02c | Generic sorry scanner finds sorrys | unit | `cargo test --features server generic_sorry` | Wave 0 |
| INFRA-02d | Import scanner works for any package | unit | `cargo test --features server graph_builder` | Wave 0 |
| INFRA-02e | Feature tier detection correct | unit | `cargo test --features server project_manager` | Wave 0 |
| INFRA-05a | PhysProof clone triggers correctly | integration | `cargo test --features server demo_clone` | Wave 0 |
| INFRA-05b | Welcome screen renders | manual | Human verification | -- |
| D-04a | Docker builds succeed | integration | `docker compose build` | CI only (no Docker locally) |
| D-04b | Studio starts under 60s | integration | `time docker compose up -d && curl --retry 30 localhost:8080/health` | CI only |

### Sampling Rate
- **Per task commit:** `cargo test --features server`
- **Per wave merge:** `cargo test --features server && cd js && npx vitest run`
- **Phase gate:** Full suite green before `/gsd-verify-work`

### Wave 0 Gaps
- [ ] `tests/lake_project.rs` -- covers INFRA-02a, INFRA-02b (lakefile parsing)
- [ ] `tests/generic_sorry.rs` -- covers INFRA-02c (sorry scanning without .sorry-db)
- [ ] Test fixtures: sample lakefile.toml and lakefile.lean files for various project layouts
- [ ] Test fixtures: sample .lean files with sorry tokens in comments, strings, and code

## Security Domain

### Applicable ASVS Categories

| ASVS Category | Applies | Standard Control |
|---------------|---------|-----------------|
| V2 Authentication | No | Single-user self-hosted tool |
| V3 Session Management | No | No sessions (stateless REST + WS) |
| V4 Access Control | Partial | Path traversal prevention on project_dir |
| V5 Input Validation | Yes | Validate project paths, lakefile content |
| V6 Cryptography | No | No secrets handled by application |

### Known Threat Patterns for This Phase

| Pattern | STRIDE | Standard Mitigation |
|---------|--------|---------------------|
| Path traversal via project path | Tampering | Canonicalize path, validate it exists and contains lakefile [VERIFIED: existing graph_builder.rs has canonicalize + starts_with check] |
| Malicious lakefile.toml injection | Tampering | Parse with toml crate (safe serde), don't execute lakefile content |
| Git clone to arbitrary URL | Spoofing | Only allow clone from hardcoded PhysProof URL for demo mode; user-specified repos are local paths only |
| DoS via huge repository | Denial of Service | Existing MAX_GRAPH_NODES (5000) and MAX_GRAPH_EDGES (20000) limits [VERIFIED: api.rs] |

## Sources

### Primary (HIGH confidence)
- [Lake documentation](https://lean-lang.org/doc/reference/latest/Build-Tools-and-Distribution/Lake/) -- lakefile.toml and lakefile.lean format, lean_lib/lean_exe options, srcDir, roots, module-to-file mapping
- [PhysProof codebase](dashboard/.planning/physproof-studio/) -- Cargo.toml, Dockerfiles, graph_builder.rs, api.rs, sorry_db.rs, store.rs
- [Docker multi-stage build docs](https://docs.docker.com/build/cache/optimize/) -- BuildKit cache mounts
- [GitHub Actions publishing Docker images](https://docs.github.com/en/actions/publishing-packages/publishing-docker-images) -- GHCR workflow

### Secondary (MEDIUM confidence)
- [mathlib4 wiki](https://github.com/leanprover-community/mathlib4/wiki/Using-mathlib4-as-a-dependency) -- lakefile.toml mathlib dependency format
- [elan documentation](https://github.com/leanprover/elan) -- lean-toolchain format, toolchain resolution
- [leptos-use storage](https://leptos-use.rs/storage/use_local_storage.html) -- localStorage reactive API
- [Lean4 v4.22 release notes](https://lean-lang.org/doc/reference/4.22.0-rc3/releases/v4.22.0/) -- warn.sorry option

### Tertiary (LOW confidence)
- Docker cold start time estimates -- based on general Docker and Rust binary experience, not benchmarked for this specific application

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH -- existing Cargo.toml + one new crate (toml), well-understood ecosystem
- Architecture: HIGH -- extends existing patterns (Option wrapping, regex scanning, REST API), not greenfield
- Lakefile parsing: HIGH for TOML (serde mapping), MEDIUM for lakefile.lean (regex limitations)
- Docker optimization: MEDIUM -- strategies are well-known but cold start times are estimates
- Pitfalls: HIGH -- derived from direct codebase analysis and Lean4 ecosystem experience

**Research date:** 2026-04-11
**Valid until:** 2026-05-11 (stable domain; Lake format unlikely to change within 30 days)
