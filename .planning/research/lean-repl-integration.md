# Pantograph Integration Plan

**Source:** https://github.com/leanprover/Pantograph
**Evaluated:** 2026-03-29
**Status:** Planned
**Replaces:** lean-repl (leanprover-community/repl) — Pantograph is strictly superior for all our use cases
**Also integrates:** Loogle (type-pattern search), LeanSearch (natural language search)

## What Pantograph Is

A **machine-to-machine** interaction system for Lean 4, maintained by the leanprover org. Designed explicitly for automated proof search — not human editing. Provides three interfaces:

- **REPL** — JSON over stdin/stdout, one command per line
- **FFI library** — direct Lean monad calls (no JSON overhead)
- **Tomograph** — file processing with syntax/elaboration data

Three conceptual views of a proof:
1. **Presentation view** — polished written proofs (what's in our `.lean` files)
2. **Search view** — exploration trajectory with branching/backtracking (what Pantograph enables)
3. **Kernel view** — proofs as metavariable sets

"Compatibility for search is the main reason for creating Pantograph."

### Full Command Reference

**Environment Inspection:**
| Command | Parameters | Returns | Purpose |
|---------|-----------|---------|---------|
| `env.catalog` | `{}` | `{symbols: ["aName", "tName", ...]}` (prefixed: a=axiom, d=def, t=theorem, i=inductive) | List all ~90K Mathlib symbols |
| `env.inspect` | `{name, value?, dependency?, source?}` | `{type, module?, typeDependency?, valueDependency?, sourceUri?, inductInfo?, ...}` | Full introspection of any symbol |
| `env.module_read` | `{module: "Init.Data.Nat"}` | `{imports, constNames, extraConstNames}` | List all constants in a module |
| `env.describe` | `{}` | `{imports, modules}` | What's loaded in current env |
| `env.save` / `env.load` | `{path: "file.olean"}` | `{}` | Persist/restore full environment |

**Expression Operations:**
| Command | Parameters | Returns | Purpose |
|---------|-----------|---------|---------|
| `expr.echo` | `{expr, type?, levels?}` | `{expr: {pp?, sexp?}, type: {pp?, sexp?}}` | Type-check an expression, get pretty-printed + AST form |

**Goal Management (Proof Search Core):**
| Command | Parameters | Returns | Purpose |
|---------|-----------|---------|---------|
| `goal.start` | `{expr: "∀ n m, n + m = m + n"}` or `{copyFrom: "Nat.add_comm"}` | `{stateId: 0, root: "_uniq.1234"}` | Initiate proof search |
| `goal.tactic` | `{stateId, goalId}` + ONE of 7 modes (see below) | `{nextStateId?, goals?}` or `{tacticErrors?}` or `{parseError?}` | Execute tactics, assign terms, branch |
| `goal.continue` | `{target, branch}` or `{target, goals: [...]}` | `{nextStateId, goals}` | Resume dormant goals, continue from branch |
| `goal.remove` | `{stateIds: [0, 2, 5]}` | `{}` | GC states (memory management) |
| `goal.print` | `{stateId, rootExpr?, parentExpr?, goals?, extraMVars?}` | `{root?, parent?, goals, extraMVars}` | Inspect proof-under-construction |
| `goal.save` / `goal.load` | `{id, path}` / `{path}` | `{}` / `{id}` | Serialize/deserialize goal states independently |

**7 Tactic Modes for `goal.tactic`:**
| Mode | Field | Example | What it does |
|------|-------|---------|-------------|
| Tactic | `"tactic"` | `"intro n m"` | Execute a tactic string |
| Assign | `"expr"` | `"Nat.add_comm n m"` | Assign a proof term directly |
| Have | `"have"` + `"binderName"` | `{have: "Nat", binderName: "h"}` | `have h : Nat` — creates branch goal |
| Let | `"let"` + `"binderName"` | `{let: "Nat", binderName: "x"}` | `let x : Nat` |
| Calc | `"calc"` | `"_ = m + n"` | One calc step |
| Conv | `"conv"` | `true`/`false` | Enter/exit conversion mode |
| Draft | `"draft"` | `"And.intro sorry sorry"` | Draft with sorry holes → each becomes a new goal |

**Frontend Processing:**
| Command | Parameters | Returns | Purpose |
|---------|-----------|---------|---------|
| `frontend.process` | `{fileName?, file?, invocations, sorrys, typeErrorsAsGoals, newConstants}` | `{units: [{boundary, messages, invocations?, goals?, newConstants?}]}` | Process entire file: extract all tactics, sorrys as goals, type errors as goals |

**Session Management:**
| Command | Parameters | Returns | Purpose |
|---------|-----------|---------|---------|
| `reset` | `{}` | — | Clear all cached states |
| `stat` | `{}` | `{nGoals: N}` | Memory pressure indicator |
| `options.set` | `{automaticMode?, timeout?, printExprAST?, ...}` | `{}` | Configure behavior |

### External Lemma Discovery: Loogle + LeanSearch

Pantograph has `env.inspect` (look up a known symbol) and `env.catalog` (list everything), but **no search** — if you don't know the lemma name, Pantograph can't help find it. Two external search tools fill this gap:

**Loogle** (https://loogle.lean-lang.org/) — Type-pattern search
- Maintained by: Lean FRO
- Query syntax: constant names, name substrings, subexpression patterns, conclusion patterns
- API: `GET https://loogle.lean-lang.org/json?q=IsSelfAdjoint,+spectrum`
- Returns: `{count, hits: [{name, type, module, doc}]}`
- Best for: "I see the goal type, find the matching lemma"
- Example: `IsSelfAdjoint, |- spectrum _ ⊆ _` → 46 hits including `IsSelfAdjoint.spectrum_nonempty`

**LeanSearch** (https://leansearch.net/) — Natural language search
- Maintained by: AI4M Team at BICMR@PKU
- Query: natural language description of what you want
- API: `POST https://leansearch.net/search` with `{query: ["description"], num_results: N}`
- Returns: `[{result: {name, type, value, signature, module, informal_description}, distance}]`
- Best for: "I know what I want in English, find the Lean name"
- Example: "spectrum of self-adjoint operator is real" → `IsSelfAdjoint.mem_spectrum_eq_re` (distance: 0.22)

**Three-tier lemma discovery strategy:**
```
1. Loogle first     — fast, structural, zero false positives (type pattern match)
2. LeanSearch next  — broader, natural language, some noise (semantic embedding)
3. exact?/apply?    — slowest but most precise (full type unification via Pantograph)
```

Each tier catches what the previous misses. Together they cover: known patterns (Loogle), conceptual matches (LeanSearch), and exact type fits (Pantograph tactics).

### Why Pantograph Over lean-repl

| Capability | lean-repl | Pantograph |
|-----------|-----------|------------|
| Goal management | Linear proofState IDs | Full tree: start, branch, backtrack, save/load independently |
| Tree search | Not designed for it | **Native** — synthesis failures → navigable goals |
| Environment inspection | None | `env.catalog` (90K symbols), `env.inspect` (full introspection), `env.module_read` |
| Tactic modes | 1 (tactic string) | **7** (tactic, assign, have, let, calc, conv, draft) |
| State persistence | Pickle whole env | Save/load goals and environments **independently** |
| File processing | `allTactics` | `frontend.process` — tactics + sorrys + type errors + new constants |
| FFI | None | Direct Lean monad calls — "tremendous speed up" |
| Maintainer | Community | **leanprover org** (official, 1,060 commits) |
| Philosophy | General interactive | "Compatibility for search is the main reason" |

## Core Thesis

Without Pantograph, the dashboard is a **scoreboard** — sorrys go from red to green. With Pantograph, the dashboard becomes a **window into mathematical reasoning** — observers see the agent think, explore, fail, pivot, and discover. Pantograph turns invisible cognition into visible intelligence.

## Integration Architecture

```
┌─ Pantograph Process ─────────────────────────────────────┐
│  export LEAN_PATH=$(lake env printenv LEAN_PATH)         │
│  pantograph-repl PhysProof.Module.Name                   │
│  stdin: JSON commands (one per line)                     │
│  stdout: JSON responses (goals, envs, states, symbols)   │
└────────┬─────────────────────────────────────────────────┘
         │
    ┌────┴────────────────────┐
    │                         │
    ▼                         ▼
scripts/                   sub-agents
    │                         │
    ├─ pantograph-invoke.sh   # thin wrapper: LEAN_PATH, startup, error handling
    ├─ pantograph-scan.py     # frontend.process: extract sorry goal states → sorry-db
    ├─ pantograph-inspect.py  # env.inspect: resolve symbol types/deps for agents
    ├─ pantograph-search.py   # tree search harness: branching tactic exploration
    ├─ pantograph-emit.sh     # tactic attempt → structured dashboard emission
    ├─ pantograph-pickle.sh   # goal.save/goal.load: checkpoint partial proofs
    ├─ pantograph-index.py    # frontend.process invocations → tactic recommendation index
    ├─ pantograph-trace.py    # post-hoc: build proof search trees from attempt logs
    └─ lemma-search.py        # multi-source lemma discovery (Loogle + LeanSearch + exact?)

┌─ External Search APIs ───────────────────────────────────┐
│                                                          │
│  Loogle (type-pattern)                                   │
│    GET loogle.lean-lang.org/json?q={pattern}             │
│    Returns: {name, type, module, doc}                    │
│    Use: goal type known → find matching lemma            │
│                                                          │
│  LeanSearch (natural language)                           │
│    POST leansearch.net/search                            │
│    Body: {query: ["description"], num_results: N}        │
│    Returns: {name, type, value, module, distance}        │
│    Use: concept known → find Lean name                   │
│                                                          │
└──────────────────────────────────────────────────────────┘
```

## Data Flow: Full Session Lifecycle

```
═══════════════════════════════════════════════════════════════
  make session (START)
═══════════════════════════════════════════════════════════════

  [existing] lake build → BUILD_STATUS
       │
  [existing] sorry-scan.sh → .sorry-db (regex-based, fast)
       │
  [NEW] pantograph-scan.py → .sorry-db ENRICHED
       │   Runs: frontend.process on each .lean file with sorrys
       │   Extracts: goal states, positions, invocations, new constants
       │   Writes: goal_state field per sorry in .sorry-db
       │   Writes: .tactic-invocations.json (all tactic chains from proved code)
       │   Emits: emit.sh build "Pantograph: 124 goals extracted, 437 tactic chains indexed"
       │
  [existing] integrity checks (14 dimensions, parallel)
       │
  [NEW] pantograph-index.py → .tactic-index.json
       │   Reads: .tactic-invocations.json
       │   Builds: goal_pattern → [tactic, frequency, file, usedConstants]
       │   Clusters: shared tactic sequences → proof patterns
       │   Writes: .tactic-index.json, .proof-patterns.json
       │
  [NEW] pantograph-inspect.py → .sorry-db ENRICHED (symbol resolution)
       │   For each open sorry: env.inspect on key hypotheses
       │   Resolves: which Mathlib modules provide needed lemmas
       │   Writes: sorry-db.suggested_imports[], sorry-db.key_symbols[]
       │
  [existing] assign-targets.py → top targets (now with richer data)
       │   Scoring now includes: goal complexity, tactic index hits, pattern matches
       │
  [existing] write .session-briefing.md
       │   NEW sections: goal states for top targets, tactic suggestions, pattern matches
       │
  [existing] push-dashboard.sh → Cloudflare KV
       │   NOW includes: goal_state per sorry, tactic index stats, proof patterns
       │
  [existing] emit.sh session_start

═══════════════════════════════════════════════════════════════
  DURING SESSION (agent proof work)
═══════════════════════════════════════════════════════════════

  Agent reads sorry target from .sorry-db (with goal_state, suggestions)
       │
  [NEW] Agent starts Pantograph: pantograph-repl PhysProof.Module
       │   options.set {automaticMode: true, timeout: 30000}
       │   goal.start {copyFrom: "target_theorem_name"}
       │
  [NEW] pantograph-search.py (tree search with multi-source lemma discovery)
       │   0. LEMMA DISCOVERY (before tactic battery):
       │      a. Extract type pattern from goal → query Loogle
       │         GET loogle.lean-lang.org/json?q={pattern} → top 5 candidates
       │      b. Generate natural language from goal → query LeanSearch
       │         POST leansearch.net/search → top 5 candidates (by distance)
       │      c. Deduplicate candidates, try each via goal.tactic {expr: "candidate_name"}
       │      d. Emit: discovery "target" "[Loogle] found: Name (pattern: X, Y)"
       │      e. Emit: discovery "target" "[LeanSearch] found: Name (NL: '...', dist: 0.22)"
       │   1. Check .tactic-index.json for similar goals → try recommended tactics first
       │   2. Try tactic battery: exact?, apply?, simp, norm_num, ring, omega, aesop
       │   3. For each tactic: goal.tactic {stateId, goalId, tactic: "..."}
       │   4. On success: record {tactic, goalBefore, goalAfter, elapsed, source}
       │   5. On failure: record {tactic, goalBefore, error, elapsed, source}
       │   6. Branch via "have"/"draft" modes for complex goals
       │   7. Backtrack via goal.continue when branches fail
       │   8. Track full search tree: {stateId, parentStateId, tactic, result, source, children[]}
       │   (source = "loogle" | "leansearch" | "tactic_index" | "battery" | "manual")
       │
  [NEW] Real-time emissions (during search):
       │   emit.sh goal_state "target" "⊢ ∀ T, T.IsSelfAdjoint → σ(T) ⊆ ℝ"
       │   emit.sh tactic_progress "target" "intro T hsa → ⊢ σ(T) ⊆ ℝ (2/5 goals)"
       │   emit.sh eureka "target" "Goal collapsed 89→12 chars via rw [spectrum_eq]"
       │   emit.sh discovery "target" "[Loogle] IsSelfAdjoint, |- spectrum _ ⊆ _ → 46 hits, using: spectrum_nonempty"
       │   emit.sh discovery "target" "[LeanSearch] 'spectrum self-adjoint is real' → mem_spectrum_eq_re (dist: 0.22)"
       │   emit.sh discovery "target" "[env.inspect] Dense.eq_of_inner_left in Mathlib.Analysis.InnerProductSpace.Dual"
       │   emit.sh pivot "target" "simp approach failed (no progress on 3 goals). Branching via have h : Continuous f"
       │   emit.sh pattern "target" "Matches pattern #7 (orthogonal complement trick) — applying"
       │
  [NEW] On partial completion (≥1 subgoal closed but not all):
       │   goal.save {id: stateId, path: ".proof-checkpoints/target_name.olean"}
       │   env.save {path: ".proof-checkpoints/target_name.env.olean"}
       │   Update .sorry-db: checkpoint field, subgoals_closed/subgoals_total
       │   emit.sh stuck "target" "3/5 subgoals closed. Pickled. Remaining: ⊢ Continuous (fun x => ...)"
       │
  [NEW] On full proof completion:
       │   goal.print {stateId, rootExpr: true} → get completed proof term
       │   Agent writes proof into .lean file (replacing sorry)
       │   lake build PhysProof.Module.Name → verify
       │   emit.sh proved "target" "42s, 7 tactics, 3 dead ends. Key: exact hsa.real_of_mem"
       │   Store in .sorry-db: proof_trace (full search tree), proof_term, elapsed, tactics_tried
       │
  Agent commits in worktree (parallel sessions) or main (solo sessions)

═══════════════════════════════════════════════════════════════
  make end (CLOSE-OUT)
═══════════════════════════════════════════════════════════════

  [existing] Phase A: sorry-scan.sh → .sorry-db updated (detects new done entries)
       │
  [NEW] Phase A.5: pantograph-trace.py → .proof-traces.json
       │   Reads: sorry-db proof_trace fields from this session
       │   Builds: search tree JSON for each proved sorry
       │   Detects: eureka moments (goal size collapse > 50%)
       │   Detects: new proof patterns (shared tactic sequences)
       │   Updates: .proof-patterns.json with new discoveries
       │   Generates: journal sections (## Tactic traces, ## Proof metrics)
       │
  [existing] Phase A: integrity checks (vacuous, sig-drift, contagion, etc.)
       │
  [NEW] Phase A.6: pantograph-calibrate.py
       │   Reads: proof traces (tactics_tried, elapsed, dead_ends per sorry)
       │   Computes: measured difficulty per sorry
       │   Compares: rated vs measured difficulty
       │   Updates: .sorry-db difficulty field for touched sorrys
       │   Writes: calibration_drift to journal
       │
  [existing] Phase B: guards, CLAUDE.md update, journal validation, SVG
       │   Journal validation NOW checks for ## Tactic traces, ## Proof metrics sections
       │
  [existing] Phase C: cleanup (worktrees, branches)
       │   NOW also: prune .proof-checkpoints/ older than 5 sessions
       │
  [existing] Phase D: commit + push
       │   NOW includes: .tactic-index.json, .proof-patterns.json, .proof-traces.json
       │
  [existing] Phase E: sync + emit
       │   push-dashboard.sh NOW syncs:
       │     - enriched .sorry-db (goal states, proof traces, checkpoints)
       │     - .proof-patterns.json (for pattern edge rendering)
       │     - .tactic-index.json stats (for intelligence panel)
       │     - proof search tree SVGs (for journal entries)
       │   emit.sh session_end (auto-generated from journal, now includes proof metrics)
```

## Dashboard Features

### Graph View (`/`) — Enhanced Node Detail Panel

When clicking a sorry node, the detail panel gains new sections after the existing ones:

**1. Goal State Display** (new section after "Open Sorrys")
```html
<div class="detail-section detail-goal-state">
  <h4>Goal State</h4>
  <pre class="lean-goal">⊢ ∀ (T : UnboundedOperator H), T.IsSelfAdjoint → spectrum T ⊆ Set.univ</pre>
  <div class="goal-meta">
    <span class="goal-vars">3 hypotheses</span>
    <span class="goal-complexity">89 chars</span>
  </div>
</div>
```
- Data source: `sorry_db.sorrys[].goal_state` (populated by `pantograph-scan.py`)
- Rendered in monospace with Lean syntax highlighting
- Shows hypothesis count and goal complexity

**2. Proof Search Tree** (new section, only for proved sorrys with traces)
```html
<div class="detail-section detail-proof-tree">
  <h4>Proof Search</h4>
  <div class="proof-tree" data-sorry="target_name">
    <!-- Collapsible tree: root goal → tactic branches → subgoals → leaves -->
    <!-- Green: successful path. Red: dead ends. Yellow: pivots -->
  </div>
  <div class="proof-tree-meta">
    <span>7 tactics tried</span>
    <span>3 dead ends</span>
    <span>42s elapsed</span>
    <span class="elegance">Elegance: 0.13</span>
  </div>
</div>
```
- Data source: `sorry_db.sorrys[].proof_trace` (search tree JSON from `pantograph-search.py`)
- Collapsible D3 tree: click to expand/collapse branches
- Color coded: green (success path), red (dead ends), amber (pivots)
- Shows tactic name + abbreviated goal at each node

**3. Strategy Evolution** (new section, only for multi-session sorrys)
```html
<div class="detail-section detail-strategy-evolution">
  <h4>Strategy Evolution</h4>
  <div class="strategy-timeline">
    <!-- Horizontal timeline: session markers with approach + outcome -->
    <!-- Pickle checkpoints shown as save icons -->
  </div>
</div>
```
- Data source: `sorry_db.sorrys[].attempt_history[]` + `sorry_db.sorrys[].checkpoint`
- Horizontal timeline showing each session's approach and outcome
- Pickle checkpoint markers (resumable save points)
- Links to journal entries for each session

**4. Tactic Suggestions** (new section, for open sorrys)
```html
<div class="detail-section detail-tactic-suggestions">
  <h4>Suggested Tactics</h4>
  <div class="tactic-list">
    <div class="tactic-suggestion">
      <code>simp [spectrum_eq, Set.subset_def]</code>
      <span class="tactic-confidence">78% match</span>
      <span class="tactic-source">from hermiteFunction_orthonormal (session 108)</span>
    </div>
  </div>
</div>
```
- Data source: `.tactic-index.json` matched against this sorry's `goal_state`
- Shows recommended tactics ranked by pattern similarity
- Links to source sorry where the tactic succeeded

**5. Lemma Discovery Log** (new section, for sorrys with search traces)
```html
<div class="detail-section detail-discoveries">
  <h4>Lemma Discovery</h4>
  <div class="discovery-log">
    <div class="discovery-entry discovery-loogle">
      <span class="discovery-source">Loogle</span>
      <code class="discovery-query">IsSelfAdjoint, |- spectrum _ ⊆ _</code>
      <span class="discovery-arrow">→</span>
      <code class="discovery-result">IsSelfAdjoint.spectrum_nonempty</code>
      <span class="discovery-used">used</span>
    </div>
    <div class="discovery-entry discovery-leansearch">
      <span class="discovery-source">LeanSearch</span>
      <code class="discovery-query">"spectrum of self-adjoint is real"</code>
      <span class="discovery-arrow">→</span>
      <code class="discovery-result">mem_spectrum_eq_re</code>
      <span class="discovery-distance">dist: 0.22</span>
      <span class="discovery-used used">key lemma</span>
    </div>
  </div>
</div>
```
- Data source: `sorry_db.sorrys[].discoveries[]` (from `pantograph-search.py`)
- Shows query + result + whether it was actually used in the proof
- Color-coded by source: blue for Loogle, purple for LeanSearch, green for env.inspect

**6. Symbol Dependencies** (new section, from env.inspect)
```html
<div class="detail-section detail-symbols">
  <h4>Key Symbols</h4>
  <div class="symbol-list">
    <div class="symbol-entry">
      <code>Dense.eq_of_inner_left</code>
      <span class="symbol-module">Mathlib.Analysis.InnerProductSpace.Dual</span>
      <span class="symbol-type">theorem</span>
    </div>
  </div>
</div>
```
- Data source: `sorry_db.sorrys[].key_symbols[]` (from `pantograph-inspect.py`)
- Shows Mathlib lemmas that env.inspect identified as relevant
- Links to Mathlib docs

### Graph View (`/`) — New Edge Type: Proof Patterns

**Pattern edges** — dashed purple lines connecting nodes solved by the same tactic pattern.
- Data source: `.proof-patterns.json` (detected by `pantograph-trace.py`)
- Toggleable via checkbox in graph controls (default: off to avoid clutter)
- On hover: shows pattern name and shared tactic sequence
- Cluster visibility: when enabled, proof technique families become visible

Implementation:
```javascript
// In buildGraphNodes():
if (appData.proofPatterns) {
  appData.proofPatterns.forEach(pattern => {
    pattern.nodes.forEach((a, i) => {
      pattern.nodes.slice(i+1).forEach(b => {
        EDGES.push({from: a, to: b, pattern: true, patternName: pattern.name});
      });
    });
  });
}
// Render as dashed purple lines, toggled by #pattern-edges-cb
```

### Live Feed (`/live`) — New Event Types

Register in `TYPE_COLORS`, `TYPE_LABELS`, `ICONS`:

| Type | Icon | Color | Rendering |
|------|------|-------|-----------|
| `goal_state` | `?` | `var(--cyan)` | Monospace block with Lean goal text, expandable |
| `tactic_progress` | `>` | `var(--text2)` | Inline: tactic name → truncated goal, expandable full goal |
| `eureka` | `!` | `#FFD700` (gold) | **Highlighted card** with before/after goal, size collapse ratio |
| `pattern` (enhanced) | `~` | `var(--ev-pattern)` | Links to other nodes sharing the technique, pattern name |
| `env_discovery` | `@` | `var(--ev-discovery)` | Symbol name + module + type from env.inspect |
| `loogle_hit` | `L` | `var(--ev-discovery)` | Type pattern query + top hit name + module |
| `leansearch_hit` | `S` | `var(--ev-discovery)` | Natural language query + result name + distance score |

**Eureka card rendering** (special treatment):
```html
<div class="event ev-eureka">
  <div class="eureka-card">
    <div class="eureka-header">Goal collapsed 89 → 12 chars</div>
    <div class="eureka-before"><pre>⊢ ∀ (T : UnboundedOperator H), T.IsSelfAdjoint → ...</pre></div>
    <div class="eureka-arrow">↓ rw [spectrum_eq]</div>
    <div class="eureka-after"><pre>⊢ λ ∈ ℝ</pre></div>
  </div>
</div>
```

### Live Feed (`/live`) — Journal Entries with Proof Trees

Session journal entries gain inline proof search tree SVGs:
- `session.svg` already renders in `.journal-svg`
- NEW: proof trace trees render as collapsible sections within journal markdown
- Each proved sorry gets a mini proof tree inline

### Data Page (`/data`) — Proof Intelligence Panel

New section `#data-intelligence` after existing sections:

**1. Proof Elegance Table**
```html
<table class="elegance-table">
  <tr><th>Sorry</th><th>Statement</th><th>Proof</th><th>Ratio</th><th>Tactics</th><th>Dead Ends</th><th>Time</th></tr>
  <!-- Rows sorted by elegance ratio (low = elegant) -->
</table>
```
- Data source: proof traces from sorry-db
- Sortable columns
- Highlights: most elegant (green), most grinding (amber)

**2. Difficulty Calibration Scatter**
- X-axis: rated difficulty (trivial → very hard, numeric)
- Y-axis: measured difficulty (tactics tried * branching factor)
- Each dot = a sorry touched this session
- Diagonal line = perfect calibration
- Shows drift direction: over-estimating vs under-estimating

**3. Tactic Frequency Chart**
- Bar chart: which tactics close the most sorrys
- Data source: `.tactic-index.json` aggregated
- Top 15 tactics by success count

**4. Lemma Discovery Attribution**
- Stacked bar chart: per sorry, how many lemmas came from each source
- Pie chart: overall attribution (Loogle vs LeanSearch vs exact? vs tactic_index vs manual)
- Tracks over time: is the agent relying more on search tools or less?
- Data source: `sorry_db.sorrys[].discoveries[]` aggregated

**5. Proof Pattern Catalog**
- Cards for each discovered pattern from `.proof-patterns.json`
- Shows: pattern name, description, applicable goal signatures, node count, example
- Click: highlights pattern nodes in graph view

### Universe Metrics Extension

POST to `/api/universe-metrics` with new Pantograph fields:
```json
{
  "kolmogorov": { ... },
  "pantograph": {
    "total_goals_extracted": 124,
    "goals_with_tactic_suggestions": 87,
    "proof_patterns_discovered": 12,
    "avg_search_depth": 4.2,
    "avg_branching_factor": 2.8,
    "tactic_index_coverage": 0.83,
    "checkpoints_active": 7,
    "elegance_distribution": { "elegant": 42, "moderate": 180, "grinding": 78 },
    "lemma_discovery": {
      "loogle_queries": 87,
      "loogle_hits_used": 23,
      "leansearch_queries": 87,
      "leansearch_hits_used": 31,
      "exact_apply_successes": 42,
      "proofs_attributed": { "loogle": 8, "leansearch": 14, "tactic_index": 19, "battery": 38, "manual": 45 }
    }
  }
}
```
Rendered in node detail panel Kolmogorov section (extended).

## Session Journal Integration

### New Required Section: `## Tactic traces`

Auto-generated by `pantograph-trace.py` during `make end`:

```markdown
## Tactic traces

### `spectrum_real` (42s, 7 tactics, 3 dead ends, elegance 0.13)

**Lemma discovery:**
| Source | Query | Result | Used? |
|--------|-------|--------|-------|
| Loogle | `IsSelfAdjoint, |- spectrum _ ⊆ _` | `IsSelfAdjoint.spectrum_nonempty` (46 hits) | no (wrong direction) |
| LeanSearch | "spectrum of self-adjoint operator is real" | `IsSelfAdjoint.mem_spectrum_eq_re` (dist: 0.22) | **yes** (key insight) |

**Tactic trace:**
| Step | Tactic | Source | Goal (after) | Result |
|------|--------|--------|-------------|--------|
| 1 | `intro T hsa` | battery | `⊢ σ(T) ⊆ ℝ` | narrowed |
| 2 | `simp [spectrum]` | battery | no change | dead end |
| 3 | `rw [Set.subset_def]` | tactic_index | `⊢ ∀ x ∈ σ(T), x ∈ ℝ` | opened it up |
| 4 | `intro λ hλ` | battery | `⊢ λ ∈ ℝ` | narrowed |
| 5 | `exact hsa.real_of_mem hλ` | leansearch | **QED** | **proved** |

**Decision point:** At step 3, both `rw [Set.subset_def]` and `ext` were viable.
Agent chose `rw` because it preserves `σ(T)` structure for subsequent steps.

**Eureka:** Step 3 collapsed goal from 89 → 34 chars.

**Pattern match:** Similar to `adjoint_spectrum_real` (session 105) — both use
Set.subset_def to unwrap spectrum containment, then pointwise membership.

**Attribution:** Key closing lemma (`mem_spectrum_eq_re`) found via LeanSearch, not manual exploration.
```

### New Required Section: `## Proof metrics`

Auto-generated by `pantograph-calibrate.py` during `make end`:

```markdown
## Proof metrics (Pantograph-measured)

| Sorry | Statement | Proof | Elegance | Tactics | Dead ends | Time | Rated | Measured |
|-------|-----------|-------|----------|---------|-----------|------|-------|----------|
| spectrum_real | 89 ch | 12 ch | 0.13 | 5 | 2 | 42s | MEDIUM | EASY |
| fock_vacuum | 45 ch | 340 ch | 7.6 | 23 | 8 | 5m | HARD | HARD |
| stones_thm | 200 ch | 2.1K ch | 10.5 | 41 | 15 | 22m | V.HARD | V.HARD |

**Calibration:** 1/3 over-estimated, 0/3 under-estimated. Drift: slightly conservative.

**Lemma discovery stats:**
| Source | Queries | Hits used | Proofs attributed |
|--------|---------|-----------|-------------------|
| Loogle | 8 | 3 | 1 (spectrum_real step 3 via tactic_index match) |
| LeanSearch | 8 | 5 | 2 (spectrum_real closing, fock_vacuum key lemma) |
| exact?/apply? | 12 | 4 | 1 (stones_thm subgoal) |

**New patterns discovered:** 1 (orthogonal complement → spectrum containment)

**Checkpoints saved:** 2 (stones_thm subgoal 3/5, fock_creation_adjoint subgoal 2/4)
```

### Enhanced Section: `## What was strange or interesting`

Pantograph auto-detects candidates:
- Eureka moments (goal collapse > 50%)
- Unexpected difficulty (rated EASY, measured HARD or vice versa)
- Pattern matches across distant modules
- env.inspect discoveries (Mathlib lemma nobody knew about)
- Draft mode producing surprisingly short proof terms

## `make session` Pipeline Changes

```diff
  # Step 2: Sorry scan
  sorry-scan.sh → .sorry-db
+ pantograph-scan.py → .sorry-db (add goal_state, invocations)
+   # Uses: frontend.process on files with open sorrys
+   # Writes: goal_state field per sorry
+   # Writes: .tactic-invocations.json (all tactic chains from proved code)

  # Step 3-8: Parallel checks + data gathering
  [existing 14 integrity checks]
+ pantograph-index.py → .tactic-index.json, .proof-patterns.json
+   # Reads: .tactic-invocations.json from scan
+   # Builds: goal_pattern → tactic recommendation index
+   # Clusters: shared sequences → proof patterns
+   # Runs in parallel with integrity wave 1

+ pantograph-inspect.py → .sorry-db (symbol resolution)
+   # For top 20 open sorrys: env.inspect key hypotheses
+   # Writes: suggested_imports[], key_symbols[] per sorry
+   # Runs in parallel with integrity wave 1

  # Step 9-10: Briefing
  [existing briefing assembly]
+ NEW briefing sections:
+   ## Goal states (top 9 targets with actual Lean goals)
+   ## Tactic suggestions (per target, from .tactic-index.json)
+   ## Proof patterns (matching patterns for current targets)
+   ## Pantograph stats (goals extracted, index coverage, checkpoints)

  # Post-briefing: Dashboard sync
  push-dashboard.sh
+   NOW includes: goal_state per sorry, proof patterns, tactic index stats
+ emit.sh build "Pantograph: N goals extracted, M tactic chains indexed, P patterns"
```

## `make end` Pipeline Changes

```diff
  # Phase A: Scan + integrity
  sorry-scan.sh → .sorry-db updated
+ pantograph-trace.py → .proof-traces.json
+   # Reads: proof_trace fields from this session's sorry-db entries
+   # Builds: search tree JSON for each proved sorry
+   # Detects: eureka moments (goal size collapse > 50%)
+   # Detects: new proof patterns (shared tactic sequences)
+   # Updates: .proof-patterns.json
+   # Generates: ## Tactic traces section for journal
+   # Generates: ## Proof metrics section for journal
+   # Runs in parallel with other Phase A checks

+ pantograph-calibrate.py
+   # Reads: proof traces (tactics_tried, elapsed, dead_ends)
+   # Computes: measured difficulty per sorry
+   # Compares: rated vs measured
+   # Updates: .sorry-db difficulty + calibration_drift
+   # Runs in parallel with other Phase A checks

  # Phase B: Documentation
  [existing: guards, CLAUDE.md, journal validation, SVG]
+ Journal validation NOW checks for:
+   - ## Tactic traces (required if Pantograph was used)
+   - ## Proof metrics (required if Pantograph was used)

  # Phase C: Cleanup
  [existing: worktrees, branches]
+ Prune .proof-checkpoints/ older than 5 sessions
+ Prune .tactic-invocations.json (regenerated each session)

  # Phase D: Commit
  git add [existing files]
+ git add .tactic-index.json .proof-patterns.json .proof-traces.json

  # Phase E: Sync + emit
  push-dashboard.sh
+   NOW syncs: enriched sorry-db, proof patterns, tactic index, search tree data
+ emit.sh session_end NOW includes: proof metrics summary, patterns discovered, eureka count
```

## `make parallel` Changes

```diff
  # Target assignment
  assign-targets.py
+   NOW uses: goal complexity from sorry-db, tactic index match count, pattern matches
+   Scoring: impact * 10 + tactic_suggestions * 3 - difficulty * 3 - attempts * 2

  # Sub-agent prompt template additions:
+ PANTOGRAPH SETUP (after bash scripts/setup-worktree.sh):
+   export LEAN_PATH=$(lake env printenv LEAN_PATH)
+   # Start Pantograph for your module:
+   # pantograph-repl PhysProof.Module.Name
+
+ TACTIC INDEX: .tactic-index.json is copied to worktree
+   Query it before manual proof work:
+   python3 scripts/pantograph-search.py --sorry target_name --index .tactic-index.json
+
+ PROOF CHECKPOINTS: Check .proof-checkpoints/ for resumable states
+   If your target has a checkpoint:
+   pantograph-repl PhysProof.Module.Name
+   goal.load {"path": ".proof-checkpoints/target_name.olean"}
+   # Continue from where the last session left off
+
+ EMISSIONS: Use pantograph-emit.sh for structured events
+   ./scripts/pantograph-emit.sh goal_state "target" "⊢ goal text"
+   ./scripts/pantograph-emit.sh tactic_progress "target" "tactic → result"
+   ./scripts/pantograph-emit.sh eureka "target" "before|after|tactic"
```

## Implementation Phases

### Phase A: Bootstrap (1 session)
1. Clone Pantograph or add as Lake dependency
2. Build: `lake build` → produces `.lake/build/bin/pantograph-repl`
3. Verify: `echo 'env.describe {}' | pantograph-repl Init` → JSON response
4. Write `scripts/pantograph-invoke.sh` — sets LEAN_PATH, handles startup/errors, validates JSON
5. Test with PhysProof module: `pantograph-repl PhysProof.Physics.Classical.Lagrangian`
6. Test `frontend.process` on a file with known sorrys
7. Test `goal.start` + `goal.tactic` on a simple sorry
8. Test `env.inspect` on a Mathlib symbol

### Phase B: Sorry-DB Goal Extraction + Tactic Index (1-2 sessions)
1. Write `scripts/pantograph-scan.py`:
   - Iterates `.lean` files with open sorrys
   - Runs `frontend.process {fileName, sorrys: true, invocations: true, newConstants: true}`
   - Extracts goal states → sorry-db `goal_state` field
   - Extracts tactic invocations → `.tactic-invocations.json`
2. Write `scripts/pantograph-index.py`:
   - Reads `.tactic-invocations.json`
   - Builds goal_pattern → tactic recommendation index
   - Detects proof patterns (shared tactic sequences)
   - Writes `.tactic-index.json`, `.proof-patterns.json`
3. Write `scripts/pantograph-inspect.py`:
   - For top 20 open sorrys: `env.inspect` on key hypothesis symbols
   - Resolves which Mathlib modules provide needed lemmas
   - Writes `suggested_imports[]`, `key_symbols[]` per sorry
4. Integrate into `make session` (after sorry-scan.sh, parallel with integrity)
5. Verify: `make scan` now populates goal states; `make session` includes Pantograph sections in briefing

### Phase C: Dashboard Intelligence (1-2 sessions)
1. **Node detail panel**: Add goal state display, tactic suggestions, symbol dependencies
2. **New event types**: Register `goal_state`, `tactic_progress`, `eureka`, `env_discovery` in Worker
3. **Eureka card rendering**: Highlighted before/after cards on `/live`
4. **Pattern edges**: Dashed purple lines on graph, toggleable checkbox
5. **Proof intelligence panel**: Elegance table, calibration scatter, tactic frequency, pattern catalog on `/data`
6. Update `push-dashboard.sh` to sync enriched sorry-db, patterns, tactic index
7. Smoke test: update `tests/dashboard-smoke.js` for new DOM elements
8. Write `scripts/pantograph-emit.sh` — wraps emit.sh with structured goal state formatting

### Phase D: Tree Search Harness + Lemma Discovery (1-2 sessions)
1. Write `scripts/lemma-search.py` (multi-source lemma discovery):
   - `search_loogle(pattern: str) -> list[Hit]`:
     - Extracts type pattern from Lean goal state (strip quantifiers, keep key types)
     - `GET https://loogle.lean-lang.org/json?q={pattern}` → parse hits
     - Returns top 5 by relevance
   - `search_leansearch(description: str) -> list[Hit]`:
     - Converts goal state to natural language description (heuristic: strip Lean syntax, keep math words)
     - `POST https://leansearch.net/search` with `{query: [description], num_results: 5}`
     - Returns top 5 by distance
   - `discover_lemmas(goal_state: str) -> list[Candidate]`:
     - Runs Loogle first (fast, precise)
     - Runs LeanSearch in parallel (broader, semantic)
     - Deduplicates by name
     - Tags each with source: `"loogle"` | `"leansearch"`
     - Returns ranked candidates
   - Rate limiting: cache results per goal pattern (same goal → same results), respect API limits
2. Write `scripts/pantograph-search.py` (tree search with integrated discovery):
   - Loads a sorry via `goal.start {copyFrom: "target_name"}`
   - **Step 0: Lemma discovery** — calls `lemma-search.py` on goal state
     - For each candidate: `goal.tactic {stateId, goalId, expr: "candidate_name"}`
     - If any closes the goal immediately → done (emit `proved` with source attribution)
   - **Step 1: Tactic index** — checks `.tactic-index.json` for similar goals
   - **Step 2: Tactic battery** — exact?, apply?, simp, norm_num, ring, omega, aesop
   - For each: `goal.tactic {stateId, goalId, tactic: "..."}` → record result with `source` tag
   - Uses `have`/`draft` modes for complex branching
   - Backtracks via `goal.continue` when branches fail
   - Tracks full search tree: `{stateId, parentStateId, tactic, result, source, children[]}`
   - `source` is one of: `"loogle"`, `"leansearch"`, `"tactic_index"`, `"battery"`, `"manual"`
   - Reports: search tree JSON, proof term (if found), metrics, discovery attribution
3. Store results in sorry-db:
   - `proof_trace`: full search tree with source attribution
   - `attempts[]`: summary with lemma discovery hits
   - `discoveries[]`: `{source, query, result_name, used: bool}` — which searches found what
4. Integrate into sub-agent workflow: agent runs `pantograph-search.py` before manual work
5. Write `scripts/pantograph-trace.py` (post-hoc):
   - Builds proof search tree visualizations from traces
   - Detects eureka moments, new patterns
   - **Tracks discovery source attribution**: which proofs were found via Loogle vs LeanSearch vs tactic index vs manual
   - Generates journal sections including discovery stats

### Phase E: Proof State Pickling + Cross-Session Resume (1 session)
1. Write `scripts/pantograph-pickle.sh`:
   - `goal.save {id: stateId, path: ".proof-checkpoints/target.olean"}`
   - `env.save {path: ".proof-checkpoints/target.env.olean"}`
   - Convention: agents pickle when ≥1 subgoal closed but not all
2. Add `checkpoint` + `subgoals_closed` + `subgoals_total` fields to sorry-db
3. Write resume logic:
   - `env.load {path: ".proof-checkpoints/target.env.olean"}`
   - `goal.load {path: ".proof-checkpoints/target.olean"}` → returns stateId
   - Agent continues from checkpoint
4. Integrate into `make parallel` sub-agent prompt: check for checkpoints before starting fresh
5. Add `strategy_evolution[]` field: `{session, approach, result, subgoals_closed, checkpoint?}`
6. Verify: pickle in session N, resume and complete in session N+1

### Phase F: Calibration + Learning Pipeline (1 session)
1. Write `scripts/pantograph-calibrate.py`:
   - Reads proof traces: tactics_tried, elapsed, dead_ends, branching_factor
   - Computes measured difficulty per sorry (empirical, not human guess)
   - Compares rated vs measured → calibration_drift metric
   - Updates sorry-db difficulty field
2. Integrate into `make end` Phase A (parallel with other checks)
3. Add calibration data to journal `## Proof metrics` section
4. Add calibration scatter to dashboard `/data` intelligence panel
5. Feed calibration back into `assign-targets.py` scoring

### Phase G: Full Pipeline Integration + Polish (1 session)
1. End-to-end test: `make session` → parallel agents with Pantograph → `make end`
2. Verify all data flows: scan → sorry-db → dashboard → journal
3. Verify proof trees render on dashboard node detail + journal entries
4. Verify pattern edges toggle works on graph
5. Verify eureka cards render on live feed
6. Performance tuning: Pantograph startup time, LEAN_PATH caching, batch scans
7. Update CLAUDE.md with Pantograph sections (commands, workflow, sub-agent prompt)
8. Update Makefile: `make pantograph-scan`, `make pantograph-index`, `make pantograph-search`

## Dependencies & Risks

| Risk | Mitigation |
|------|-----------|
| Pantograph doesn't support our Lean/Mathlib version | Pin to matching lean-toolchain; Pantograph tracks Lean releases closely |
| Slow startup (loading Mathlib oleans via LEAN_PATH) | Keep process alive across commands; batch file scans; cache LEAN_PATH |
| `frontend.process` unstable with multiple sorrys per file | Fall back to `draft` tactic mode; process one sorry at a time |
| Stack overflow on large catalogs | `ulimit -s unlimited` in `pantograph-invoke.sh` |
| Goal state pickle format changes between Lean versions | Only use within/between consecutive sessions; regenerate on toolchain bump |
| Tactic index grows stale | Regenerate during every `make session` (idempotent) |
| Dashboard visual clutter | Pattern edges off by default; proof trees collapsed; eureka cards rare by nature |
| Large sorry-db with traces | Cap `proof_trace` to last 3 sessions per sorry; archive old traces |

## Success Metrics

### Agent Intelligence Exhibition (primary)
- Proof search trees rendered for ≥80% of proved sorrys on dashboard
- ≥3 eureka moments auto-detected per parallel session
- ≥2 proof patterns discovered and visualized in graph per 10 sessions
- Strategy evolution visible for ≥5 multi-session sorrys
- Calibration scatter plot shows measurable improvement over 10 sessions
- Live feed shows structured goal states (not just narrative text) for all proof attempts
- Session journals contain complete tactic traces with decision points annotated

### Infrastructure
- sorry-db has `goal_state` for ≥95% of open sorrys
- Tactic index covers ≥80% of proved declarations
- Sub-agents find correct closing tactic via search harness ≥20% of the time
- At least 1 sorry completed via proof state resume across sessions
- Pantograph scan adds < 2 minutes to `make session` pipeline
- Pantograph trace adds < 1 minute to `make end` pipeline

## Not In Scope

- Replacing `lake build` for verification (Pantograph is for exploration, build remains truth)
- IDE integration (we're CLI-only)
- Modifying Pantograph itself (consume as-is)
- Real-time tactic streaming to dashboard (batch per-sorry, not per-keystroke)
- FFI integration (start with REPL interface; FFI is a future optimization)
- Training ML models on proof data (data collected is ML-ready, but training is out of scope)
