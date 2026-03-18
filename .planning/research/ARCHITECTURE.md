# Architecture Patterns: Lean4 Proof Integrity Auditing

**Domain:** Proof integrity auditing for a Lean4 + Mathlib library
**Researched:** 2026-03-17

## Recommended Architecture

The audit system has three layers: Lean-side checks (run during `lake build`), external scripts (run as CI/make targets), and dashboard integration (push results to physproof.thisness.us).

```
Layer 3: Dashboard + Reporting
  .sorry-db (extended) --> push-dashboard.sh --> physproof.thisness.us
  audit-report.json    --> dashboard API

Layer 2: External Scripts (CI / make targets)
  sorry-scan.sh (existing)     -- counts sorrys, groups by declaration
  axiom-sweep.sh (new)         -- batch #print axioms via lean command
  lean4checker (new)           -- kernel replay verification
  audit-report.py (new)        -- aggregate findings into structured report

Layer 1: Lean-side Checks (run during lake build)
  PhysProof/Lint/VacuousProof.lean   -- @[env_linter] for vacuous theorems
  PhysProof/Lint/SorryDef.lean       -- @[env_linter] for sorry'd definitions
  PhysProof/Lint/AxiomAudit.lean     -- custom command for axiom sweep
  assert_no_sorry guards             -- in individual .lean files
```

### Component Boundaries

| Component | Responsibility | Communicates With |
|-----------|---------------|-------------------|
| `PhysProof/Lint/*.lean` | Custom linters and audit commands, run inside Lean elaborator | Lean kernel (via MetaM), `#lint` framework |
| `assert_no_sorry` guards | Per-file guards on proved theorems | Build system (errors fail `lake build`) |
| `scripts/sorry-scan.sh` | Existing sorry scanner, feeds `.sorry-db` | `.sorry-db`, dashboard |
| `scripts/axiom-sweep.sh` | Batch axiom dependency checking | `lean` CLI, `.sorry-db` |
| `.sorry-db` (extended) | Central database of sorry status + audit findings | sorry-scan, audit scripts, dashboard |
| `push-dashboard.sh` | Sync audit data to dashboard | Cloudflare Worker API |
| `lean4checker` | Independent kernel replay | `.olean` files, CI |

### Data Flow

```
lake build
  |
  +--> Lean elaborator loads files
  |     |
  |     +--> @[env_linter] VacuousProof runs --> warnings on vacuous theorems
  |     +--> @[env_linter] SorryDef runs --> warnings on sorry'd definitions
  |     +--> assert_no_sorry guards --> errors if sorry leaked into "proved" code
  |
  +--> sorry-scan.sh (post-build)
  |     |
  |     +--> scans .lean files for sorry tokens
  |     +--> reads @dashboard blocks
  |     +--> writes .sorry-db
  |
  +--> axiom-sweep.sh (post-build, optional)
  |     |
  |     +--> runs lean on AxiomSweep.lean (batch collectAxioms)
  |     +--> parses output, enriches .sorry-db with axiom data
  |
  +--> lean4checker (CI only)
        |
        +--> replays all .olean environments
        +--> reports any kernel-level issues

make end (session end)
  |
  +--> push-dashboard.sh
        |
        +--> syncs .sorry-db (now including audit data) to dashboard
```

## Patterns to Follow

### Pattern 1: `@[env_linter]` for AST-Level Checks

**What:** Register custom linters using Batteries' `@[env_linter]` attribute. Each linter is a function `Name -> MetaM (Option MessageData)` that returns `none` for passing declarations and a message for failing ones.

**When:** Any check that needs to inspect Lean's internal `Expr`, types, or values.

**Example:**
```lean
import Batteries.Tactic.Lint.Basic

open Lean Meta in
@[env_linter] def sorryInDef : Linter where
  noErrorsFound := "No sorry'd definitions found."
  errorsFound := "SORRY IN DEFINITION (not theorem). These are CRITICAL."
  test declName := do
    if ← isAutoDecl declName then return none
    let info ← getConstInfo declName
    match info with
    | .defnInfo v =>
      if v.value.hasSorry then
        return m!"definition has sorry in its value -- can poison types downstream"
    | _ => return none
```

### Pattern 2: `assert_no_sorry` as Build Guard

**What:** Place `assert_no_sorry <name>` after any theorem that is considered proved. This makes `lake build` fail if sorry leaks in.

**When:** After resolving a sorry, add the guard immediately. Prevents regression.

**Example:**
```lean
import Mathlib.Util.AssertNoSorry

theorem hasGap_iff_gapDetect ... := by
  exact ...

-- Guard: this theorem must stay sorry-free
assert_no_sorry hasGap_iff_gapDetect
```

### Pattern 3: Batch Processing via Custom Command

**What:** Define a custom Lean command (using `elab`) that iterates over all declarations in a namespace and performs analysis.

**When:** Need whole-project analysis that `@[env_linter]` cannot do (it only checks individual declarations).

**Example:**
```lean
elab "#axiom_sweep" ns:ident : command => do
  let env ← getEnv
  let nsName := ns.getId
  for (name, _) in env.constants.map₂ do
    if name.getRoot == nsName || name.getPrefix == nsName then
      let axioms ← Lean.collectAxioms name
      -- Process axiom list...
```

### Pattern 4: Enrich `.sorry-db` Rather Than Creating Parallel Systems

**What:** Extend the existing `.sorry-db` JSON schema to include audit findings rather than creating a separate audit database.

**When:** Always. The dashboard already reads `.sorry-db`. Adding fields is cheaper than adding pipelines.

**Schema extension:**
```json
{
  "sorrys": [{
    "file": "...",
    "name": "...",
    "kind": "def",
    "status": "open",
    "audit_severity": "CRITICAL",
    "audit_category": "sorry-in-definition",
    "axiom_deps": ["sorryAx", "propext", "Classical.choice"],
    "sorry_chain_depth": 3,
    "downstream_dependents": 7,
    "is_vacuous": false
  }]
}
```

## Anti-Patterns to Avoid

### Anti-Pattern 1: Shell-Script AST Analysis

**What:** Using regex/grep in shell scripts to detect patterns like vacuous theorems.

**Why bad:** Cannot reliably parse Lean4 syntax. Misses macro-expanded code. Cannot inspect types or values. The existing `sorry-scan.sh` does the best it can with regex, but it cannot detect vacuous predicates, sorry contamination chains, or type-level sorrys.

**Instead:** Use `@[env_linter]` for anything requiring AST inspection. Keep shell scripts for text-level operations (counting, formatting, dashboard sync).

### Anti-Pattern 2: Separate Audit Database

**What:** Creating a new JSON file, SQLite database, or other storage for audit findings.

**Why bad:** Duplicates data, requires synchronization, dashboard would need two data sources.

**Instead:** Extend `.sorry-db` with new fields. The sorry-scan pipeline already handles this file.

### Anti-Pattern 3: One Giant Audit File

**What:** A single `.lean` file that imports everything and runs all checks.

**Why bad:** Extremely slow to compile. Changes to any upstream file invalidate the entire thing. `import Mathlib` already causes significant compilation overhead.

**Instead:** One audit file per functional area (one per Track, or one per Phase). Each imports only what it needs.

### Anti-Pattern 4: Amending Sorry Status Without Verification

**What:** Manually marking sorrys as "done" in `.sorry-db` without `assert_no_sorry` guards.

**Why bad:** Sorry can reappear if upstream changes break a proof. Without build-time guards, regression is silent.

**Instead:** Every sorry marked "done" should have a corresponding `assert_no_sorry` in the source file.

## File Organization

```
PhysProof/
  Lint/
    VacuousProof.lean       -- @[env_linter] for vacuous theorem detection
    SorryDef.lean           -- @[env_linter] for sorry'd definitions/instances
    AxiomSweep.lean         -- #axiom_sweep custom command
    AuditGuards.lean        -- Collects assert_no_sorry for "done" theorems

scripts/
  sorry-scan.sh             -- (existing) Extended with audit fields
  axiom-sweep.sh            -- (new) Wrapper to run AxiomSweep.lean batch
  audit-report.py           -- (new) Generate structured audit report from .sorry-db
```

## Scalability Considerations

| Concern | At 35 files (current) | At 100 files | At 500+ files |
|---------|----------------------|--------------|---------------|
| `#lint` speed | Seconds | Minutes | Use `#lint*` (fast only) for CI, full `#lint` nightly |
| Axiom sweep | Seconds | 30 seconds | Cache results per-file, only resweep changed files |
| `lean4checker` | Minutes | 5 minutes | Run in parallel (default mode), CI only |
| `.sorry-db` size | 50KB | 200KB | Still manageable as flat JSON |
| Custom linters | Negligible overhead | Negligible | `@[env_linter]` is per-declaration, scales linearly |

## Sources

- Batteries linter framework source code (`Batteries/Tactic/Lint/Basic.lean`)
- Mathlib linter implementations (`Mathlib/Tactic/Linter/`)
- PhysProof existing infrastructure (`scripts/sorry-scan.sh`, `.sorry-db`, `push-dashboard.sh`)
- [Lean4 Metaprogramming Book](https://leanprover-community.github.io/lean4-metaprogramming-book/)
