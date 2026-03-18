# Phase 4: Regression Prevention - Research

**Researched:** 2026-03-18
**Domain:** Lean4 metaprogramming (env_linter, assert_no_sorry), Python scripting, build pipeline integration
**Confidence:** HIGH

## Summary

Phase 4 adds three layers of regression prevention: (1) a Lean-native env_linter that catches vacuous patterns at build time, (2) `assert_no_sorry` guards on all 191 resolved declarations, and (3) a `make end` pipeline step that warns on new `True` conclusions.

The technical foundation is well-established. Batteries/Mathlib provide a mature `@[env_linter]` framework with clear API: define a `Linter` structure with a `test : Name -> MetaM (Option MessageData)` function, register it with `@[env_linter]`, and it becomes available via `#lint`. The `assert_no_sorry` command from `Mathlib.Util.AssertNoSorry` is already available in the project -- it checks whether `sorryAx` appears in the collected axioms of a declaration and throws an error if so. The `make end` pipeline in `end-session.sh` has numbered steps and is straightforward to extend.

**Primary recommendation:** Use `@[env_linter]` for the vacuous declaration linter (inspects declaration Expr types) with `#lint only vacuousDecl` at the end of a dedicated PhysProof/LintCheck.lean file to enforce during `lake build`. Generate `assert_no_sorry` guards with a Python script that reads `.sorry-db` and inserts inline guards into each .lean file. Add vacuous diff checking as a new step in `end-session.sh`.

<user_constraints>

## User Constraints (from CONTEXT.md)

### Locked Decisions
- **Separate PhysProof/Linter.lean file:** Dedicated file imported in root PhysProof.lean. Standard Mathlib pattern for custom linters.
- **Match detect-vacuous.py patterns:** Same 3 patterns -- True conclusions, exists/exists! with True body, True structure fields. Lean-native coverage of what the Python script catches.
- **Automatic during build:** Linter registered so `lake build` fails if vacuous patterns are detected.
- **Inline assert_no_sorry in each .lean file:** Guards placed next to each theorem they protect, not in a separate test file.
- **Script-generated from .sorry-db:** Parse .sorry-db for status:done entries, generate assert_no_sorry lines. One-time generation script, can be re-run.
- **Coverage: all 191+ resolved theorems** in .sorry-db with status:done.
- **Run detect-vacuous.py with diff in make end:** Compare vacuous count before/after session. Warning only, not blocking.
- **No pre-commit hook:** Keep the check in make end only.
- **Integrate into end-session.sh pipeline:** Add as new step after sorry scan, before git commit.
- **make end auto-generates new guards:** When make end detects new done entries, auto-insert assert_no_sorry inline.
- **make guard-check target:** Compares .sorry-db done entries against assert_no_sorry in source.

### Claude's Discretion
- Exact Lean4 env_linter API usage (how to register, how to inspect declaration types)
- How to detect True in conclusion vs True in hypothesis (only conclusions matter)
- assert_no_sorry insertion script implementation details (Python or bash, parsing .sorry-db)
- Where in end-session.sh to insert the vacuous diff check (before or after sorry scan)
- How to handle assert_no_sorry for declarations in noncomputable sections
- Error message formatting for the env_linter

### Deferred Ideas (OUT OF SCOPE)
None -- discussion stayed within phase scope

</user_constraints>

<phase_requirements>

## Phase Requirements

| ID | Description | Research Support |
|----|-------------|-----------------|
| PREV-01 | Custom `@[env_linter]` integrated with `#lint` catches new vacuous proofs | env_linter API fully documented below with working patterns from Mathlib/Batteries; Expr inspection via `forallTelescope` + `isConstOf` |
| PREV-02 | `assert_no_sorry` guards protect all 191+ resolved theorems against sorry regression | `Mathlib.Util.AssertNoSorry` already available; 191 done entries across 51 files in .sorry-db; Python script reads DB and generates inline guards |
| PREV-03 | CI gate prevents new True conclusions or sorry'd type definitions from being committed | `detect-vacuous.py` already supports `--json` and `--summary` for diff comparison; `end-session.sh` has numbered pipeline steps for insertion |

</phase_requirements>

## Standard Stack

### Core
| Library/Tool | Version | Purpose | Why Standard |
|-------------|---------|---------|--------------|
| `Batteries.Tactic.Lint.Basic` | (bundled with Lean 4.29.0-rc6) | `@[env_linter]` attribute and `Linter` structure | Standard linter framework used by all Lean4 projects |
| `Mathlib.Util.AssertNoSorry` | (bundled with Mathlib v4.29.0-rc6) | `assert_no_sorry` command | Already available via `import Mathlib.Init`; checks `sorryAx` in axioms |
| `detect-vacuous.py` | (in-repo) | Python vacuous scanner | Already implements all 3 detection patterns with JSON output |
| `end-session.sh` | (in-repo) | Session end pipeline | Existing 7-step pipeline; new step adds vacuous diff check |

### Supporting
| Library/Tool | Version | Purpose | When to Use |
|-------------|---------|---------|-------------|
| `Lean.Meta` (forallTelescope, getConstInfo, isProp) | Lean 4.29.0 | Expr introspection in env_linter | In the vacuous linter to inspect declaration conclusions |
| `Lean.Util.CollectAxioms` | Lean 4.29.0 | Axiom collection | Already used by assert_no_sorry internally |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| `@[env_linter]` + `#lint` at end of file | Lean.Linter (command linter via `addLinter`) | Command linters operate on syntax, not Expr types; env_linter is the right tool for inspecting declaration types |
| Inline `assert_no_sorry` per file | Centralized guard file | User decision: inline is more visible and co-located with code |
| `detect-vacuous.py` diff in make end | Lean-only linting at build time | Python script is faster for CI-style diff checking; Lean linter is for build-time enforcement |

## Architecture Patterns

### Recommended Project Structure
```
PhysProof/
  Linter.lean              # NEW: @[env_linter] definitions
PhysProof.lean             # Root import: add `import PhysProof.Linter`
scripts/
  generate-guards.py       # NEW: reads .sorry-db, generates assert_no_sorry lines
  end-session.sh           # MODIFIED: add vacuous diff step
Makefile                   # MODIFIED: add `make lint`, `make guard-check`
```

### Pattern 1: env_linter for Vacuous Declarations

**What:** An `@[env_linter]` that inspects every declaration's type for vacuous patterns (True conclusion, exists with True body, True structure fields).

**When to use:** Automatically during `lake build` when `#lint only vacuousDecl` is included at the end of the root import file or a dedicated lint-check file.

**Key API (from Batteries/Mathlib source):**

```lean
-- Source: .lake/packages/batteries/Batteries/Tactic/Lint/Basic.lean
-- The Linter structure:
structure Linter where
  test : Name → MetaM (Option MessageData)     -- None = pass, Some msg = fail
  noErrorsFound : MessageData
  errorsFound : MessageData
  isFast := true

-- Register with:
@[env_linter] public meta def myLinter : Linter where ...

-- Run with:
#lint only myLinter         -- current file declarations
#lint only myLinter in all  -- all declarations in environment
```

**Expr inspection pattern (from Batteries linters):**

```lean
-- Source: .lake/packages/batteries/Batteries/Tactic/Lint/Misc.lean lines 225-230
-- Pattern: forallTelescope to get conclusion, then inspect
test declName := do
  if ← isAutoDecl declName then return none
  forallTelescope (← getConstInfo declName).type fun _ ty => do
    -- ty is now the conclusion after stripping all forall binders
    -- Check if conclusion is literally True:
    if ty.isConstOf ``True then
      return m!"declaration has conclusion `True` — this proves nothing"
    return none
```

**Detecting True in existentials:**

```lean
-- To check ∃ x, True or ∃! x, True:
-- After getting conclusion ty, check if it's an application of Exists/ExistsUnique
-- with a lambda body that reduces to True
if let some (_, body) := ty.app2? ``Exists then
  -- body is the predicate (a lambda)
  if let .lam _ _ b _ := body then
    if b.isConstOf ``True then
      return m!"existential with True body — witness exists trivially"
```

**Detecting True structure fields:**

```lean
-- For structures, check field types
if isStructure (← getEnv) declName then
  let info := (getStructureInfo? (← getEnv) declName).get!
  for fieldName in info.fieldNames do
    let fieldType ← inferType (← mkConstWithLevelParams (declName ++ fieldName))
    -- forallTelescope on fieldType to get the conclusion type of the projection
    forallTelescopeReducing fieldType fun _ ty => do
      if ty.isConstOf ``True then
        return m!"structure field '{fieldName}' has type `True` — placeholder axiom"
```

### Pattern 2: assert_no_sorry Guard Placement

**What:** `assert_no_sorry` commands placed inline in each .lean file to prevent sorry regression.

**When to use:** For every declaration with status "done" in .sorry-db. Placed near the bottom of the file, after all declarations, near existing `#check` and `#print axioms` lines.

**Example (from Mathlib source):**

```lean
-- Source: .lake/packages/mathlib/Mathlib/Util/AssertNoSorry.lean
-- Usage is a single line per declaration:
assert_no_sorry declaration_name

-- For namespaced declarations:
assert_no_sorry PhysProof.spectrum_real
assert_no_sorry PhysProof.UnboundedOperator.IsGroundState
```

**Key facts about assert_no_sorry:**
- It calls `Lean.collectAxioms` on the declaration name
- It checks if `sorryAx` is in the collected axioms
- If yes, it throws an error: `"{name} contains sorry"`
- This error FAILS `lake build` -- exactly what we want
- Works on `theorem`, `def`, `lemma`, `instance`, `opaque` -- any declaration
- For `structure`: check the structure name itself (it won't have sorry if properly defined)
- Works in `noncomputable` sections -- `noncomputable` is orthogonal to sorry
- Must be in a `meta section` or the file must `import Mathlib.Util.AssertNoSorry`

**Placement in file:**

```lean
-- ... all declarations above ...

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
-- ============================================================
assert_no_sorry spectrum_real
assert_no_sorry resolvent_identity
assert_no_sorry residualSpectrum_empty_of_isSelfAdjoint
-- ... etc ...
```

### Pattern 3: make end Vacuous Diff

**What:** A pipeline step in `end-session.sh` that captures vacuous declaration count before and after the session, warning if it increased.

**Insertion point:** After step 1 (sorry scan), before step 2 (update CLAUDE.md). This is because the sorry scan updates `.sorry-db` which we need for accurate before/after comparison.

**Implementation pattern:**

```bash
# Capture BEFORE count (before sorry scan updates things)
BEFORE_VACUOUS=$(python3 scripts/detect-vacuous.py --summary 2>/dev/null | grep -oP '\d+' | head -1 || echo 0)

# ... sorry scan runs ...

# Capture AFTER count
AFTER_VACUOUS=$(python3 scripts/detect-vacuous.py --summary 2>/dev/null | grep -oP '\d+' | head -1 || echo 0)

# Compare
if [ "$AFTER_VACUOUS" -gt "$BEFORE_VACUOUS" ]; then
    echo "  WARNING: New vacuous declarations detected ($BEFORE_VACUOUS -> $AFTER_VACUOUS)"
    python3 scripts/detect-vacuous.py 2>/dev/null | head -20
fi
```

### Anti-Patterns to Avoid
- **Don't put `#lint` in every .lean file:** This would re-lint on every file compilation, massively slowing builds. Put it only in one place (root or dedicated lint file).
- **Don't use `@[nolint]` to suppress the linter on existing vacuous declarations:** Instead, fix the declarations or mark them explicitly as known exceptions.
- **Don't put assert_no_sorry in a separate test file:** User decision is inline placement for visibility.
- **Don't run detect-vacuous.py as a pre-commit hook:** User decision is make end only.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Sorry detection in declarations | Custom axiom traversal | `Mathlib.Util.AssertNoSorry` | Already handles all edge cases (universes, constants, recursion) |
| Linter framework | Custom declaration hook | `@[env_linter]` from Batteries | Battle-tested, supports `@[nolint]` opt-out, integrates with `#lint` |
| Vacuous pattern detection (Python) | New detection script | `detect-vacuous.py` | Already detects all 3 pattern types with JSON output, --update-db |
| Expr type introspection | Manual Expr matching | `forallTelescope`, `isConstOf`, `app2?` | Standard Lean4 MetaM API; handles binders and universes correctly |

**Key insight:** The heavy lifting is already done. `assert_no_sorry` exists, `@[env_linter]` exists, `detect-vacuous.py` exists. This phase is integration and wiring, not invention.

## Common Pitfalls

### Pitfall 1: env_linter Must Be meta and public
**What goes wrong:** `@[env_linter]` attribute requires the declaration to be both `public` and `meta`. Without these, you get: `invalid attribute 'env_linter', declaration must be marked as 'public' and 'meta'`.
**Why it happens:** Linters must be accessible from `#lint` at the meta level.
**How to avoid:** Wrap the linter in `public meta section` (as all Batteries/Mathlib linters do).
**Warning signs:** Error message at declaration site mentioning `public` or `meta`.

### Pitfall 2: #lint Placement Affects Build Performance
**What goes wrong:** Putting `#lint` in multiple files causes redundant linting, slowing `lake build` significantly.
**Why it happens:** `#lint` scans all declarations in the current module's scope (which includes all imports).
**How to avoid:** Put `#lint only vacuousDecl` in exactly ONE file -- either PhysProof.lean (root) or a dedicated PhysProof/LintCheck.lean file. Use `#lint only vacuousDecl` (not `#lint`) to run only our custom linter, not all default linters.
**Warning signs:** Build times increasing dramatically after adding linter.

### Pitfall 3: assert_no_sorry for Structures
**What goes wrong:** `assert_no_sorry SomeStructure` may pass even if structure fields are sorry'd, because the structure type itself doesn't contain sorry -- it's the instances or uses that do.
**Why it happens:** A structure definition creates a type constructor, not a proof. The sorry is in the field implementations, not the type.
**How to avoid:** For structures marked "done" in .sorry-db, the structure is genuinely defined (not sorry'd type). `assert_no_sorry` on the constructor `SomeStructure.mk` catches sorry'd constructors. For individual field sorry's, they'd appear as separate .sorry-db entries. The guard generation script should use the `decl_name` from .sorry-db directly, which may be the structure name, constructor, or field.
**Warning signs:** Guard passes but sorry still exists in structure field.

### Pitfall 4: Import Order for Linter File
**What goes wrong:** If `PhysProof/Linter.lean` imports `Mathlib.Tactic.Linter.Lint` (for `@[env_linter]`), it must be imported BEFORE the declarations it lints.
**Why it happens:** The linter needs to be registered before `#lint` can find it.
**How to avoid:** Import `PhysProof.Linter` early in `PhysProof.lean` (near the top) or use `Batteries.Tactic.Lint.Basic` which is already transitively available through Mathlib.
**Warning signs:** `#lint only vacuousDecl` says "not a linter: vacuousDecl".

### Pitfall 5: False Positives on Legitimate True Conclusions
**What goes wrong:** Some declarations legitimately have `True` as a conclusion or in the type (e.g., `True ∧ SomeProposition` after simplification, or helper lemmas about `True`).
**Why it happens:** The linter cannot distinguish intentional `True` from placeholder `True`.
**How to avoid:** Use `@[nolint vacuousDecl]` to opt out specific declarations. The linter should skip declarations in `Mathlib.*` namespaces (only lint `PhysProof.*`). Currently 3 medium-severity vacuous findings remain -- these should either be fixed or annotated with `@[nolint]`.
**Warning signs:** Build fails on a declaration that genuinely should have `True`.

### Pitfall 6: Guard Generation Idempotency
**What goes wrong:** Running the guard generation script twice inserts duplicate `assert_no_sorry` lines.
**Why it happens:** Script doesn't check for existing guards before inserting.
**How to avoid:** The generation script must: (1) parse existing `assert_no_sorry` lines in the file, (2) compute which new guards are needed, (3) only insert missing ones. Pattern: search for `assert_no_sorry decl_name` in the file before inserting.
**Warning signs:** Duplicate `assert_no_sorry` lines in files after re-running the script.

### Pitfall 7: Vacuous Diff Timing in end-session.sh
**What goes wrong:** The "before" vacuous count is captured after sorry scan already modified files, giving wrong diff.
**Why it happens:** Sorry scan runs first and may change file contents that affect vacuous detection.
**How to avoid:** Capture the BEFORE vacuous count as the very first step, before any file modifications. Or better: save the previous count from .sorry-db metadata and compare against current scan.
**Warning signs:** Vacuous diff always shows zero changes even when new vacuous declarations were added.

## Code Examples

### Complete env_linter Structure

```lean
-- Source: pattern derived from Batteries/Mathlib linter infrastructure
-- File: PhysProof/Linter.lean

import Mathlib.Tactic.Linter.Lint

/-! # PhysProof Vacuous Declaration Linter

Catches declarations with vacuous conclusions:
- Conclusion is literally `True`
- Existential with True body: `exists x, True` or `exists! x, True`
- Structure field typed as `True`
-/

public meta section

open Lean Meta in
namespace PhysProof.Linter

/-- Check if an expression is `True` after head reduction. -/
private def isTrueExpr (e : Expr) : MetaM Bool := do
  let e ← whnf e
  return e.isConstOf ``True

/-- Check if a declaration has a vacuous conclusion. -/
private def checkVacuousConclusion (declName : Name) : MetaM (Option MessageData) := do
  -- Only check PhysProof declarations
  unless declName.getRoot == `PhysProof do return none
  -- Skip auto-generated declarations
  if ← Batteries.Tactic.Lint.isAutoDecl declName then return none
  let info ← getConstInfo declName
  -- Only check Props (theorems/lemmas)
  unless ← isProp info.type do
    -- But also check structure fields
    if isStructure (← getEnv) declName then
      -- Check structure fields for True type
      let structInfo := (getStructureInfo? (← getEnv) declName).get!
      for fieldName in structInfo.fieldNames do
        let fullName := declName ++ fieldName
        if let some fieldInfo := (← getEnv).find? fullName then
          let fieldConclusion ← forallTelescopeReducing fieldInfo.type fun _ ty => do
            isTrueExpr ty
          if fieldConclusion then
            return m!"structure field '{fieldName}' has type `True` — \
              this is a placeholder axiom with no mathematical content"
    return none
  -- For theorems/lemmas: check the conclusion
  forallTelescopeReducing info.type fun _ ty => do
    -- Check: conclusion is literally True
    if ← isTrueExpr ty then
      return m!"declaration has conclusion `True` — this proves nothing. \
        Use a real mathematical statement or mark as `sorry`."
    -- Check: ∃ x, True  or  ∃! x, True
    if let some (_, pred) := ty.app2? ``Exists then
      if let .lam _ _ body _ := pred then
        if ← isTrueExpr body then
          return m!"existential with `True` body — witness exists trivially. \
            Strengthen the existential body to a real property."
    if let some (_, pred) := ty.app2? ``ExistsUnique then
      if let .lam _ _ body _ := pred then
        if ← isTrueExpr body then
          return m!"unique-existential with `True` body — uniqueness is vacuous. \
            Strengthen the body to a real property."
    return none

@[env_linter] public def vacuousDecl : Batteries.Tactic.Lint.Linter where
  test := checkVacuousConclusion
  noErrorsFound := "No vacuous declarations found in PhysProof."
  errorsFound := "VACUOUS DECLARATIONS FOUND. These declarations have conclusions \
    with no mathematical content."

end PhysProof.Linter
```

### assert_no_sorry Guard Generation (Python)

```python
#!/usr/bin/env python3
"""generate-guards.py -- Generate assert_no_sorry guards from .sorry-db."""
import json
import os
import re

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SORRY_DB = os.path.join(PROJECT_DIR, ".sorry-db")

GUARD_HEADER = "-- Sorry regression guards (auto-generated from .sorry-db)"
GUARD_PATTERN = re.compile(r"^assert_no_sorry\s+(\S+)")

def get_done_entries():
    with open(SORRY_DB) as f:
        db = json.load(f)
    return [e for e in db.get("sorrys", []) if e.get("status") == "done"]

def get_existing_guards(filepath):
    """Return set of declaration names already guarded in the file."""
    guards = set()
    try:
        with open(filepath) as f:
            for line in f:
                m = GUARD_PATTERN.match(line.strip())
                if m:
                    guards.add(m.group(1))
    except OSError:
        pass
    return guards

def insert_guards(filepath, decl_names):
    """Insert assert_no_sorry lines for missing guards. Idempotent."""
    existing = get_existing_guards(filepath)
    new_guards = [n for n in decl_names if n not in existing]
    if not new_guards:
        return 0

    with open(filepath) as f:
        content = f.read()

    # Build guard block
    guard_lines = [f"assert_no_sorry {name}" for name in sorted(new_guards)]
    guard_block = "\n".join(guard_lines) + "\n"

    if GUARD_HEADER in content:
        # Append after existing header
        idx = content.index(GUARD_HEADER) + len(GUARD_HEADER)
        # Find end of line
        nl = content.index("\n", idx)
        content = content[:nl+1] + guard_block + content[nl+1:]
    else:
        # Add at end of file
        content = content.rstrip() + "\n\n" + GUARD_HEADER + "\n" + guard_block

    with open(filepath, "w") as f:
        f.write(content)
    return len(new_guards)
```

### end-session.sh Vacuous Diff Step

```bash
# Insert as step 1b, after sorry scan (step 1), before CLAUDE.md update (step 2)
echo "-> [1b/7] Checking vacuous declarations..."
BEFORE_VACUOUS_FILE="/tmp/physproof-vacuous-before-$$"
# Use stored count from previous session end (if available)
BEFORE_VACUOUS=$(python3 -c "
import json
try:
    with open('.sorry-db') as f:
        print(json.load(f).get('stats',{}).get('vacuous', 0))
except: print(0)
" 2>/dev/null || echo 0)
BEFORE_VACUOUS="${BEFORE_VACUOUS//[!0-9]/}"; BEFORE_VACUOUS="${BEFORE_VACUOUS:-0}"

AFTER_VACUOUS=$(python3 scripts/detect-vacuous.py --json 2>/dev/null | python3 -c "
import json, sys
print(json.load(sys.stdin).get('total', 0))
" 2>/dev/null || echo 0)
AFTER_VACUOUS="${AFTER_VACUOUS//[!0-9]/}"; AFTER_VACUOUS="${AFTER_VACUOUS:-0}"

if [ "$AFTER_VACUOUS" -gt "$BEFORE_VACUOUS" ]; then
    echo "  WARNING: New vacuous declarations detected ($BEFORE_VACUOUS -> $AFTER_VACUOUS)"
    python3 scripts/detect-vacuous.py 2>/dev/null | grep -E "CRITICAL|HIGH" | head -10 | sed 's/^/    /'
else
    echo "  Vacuous: $AFTER_VACUOUS (no increase)"
fi
```

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| Python-only vacuous detection (`detect-vacuous.py`) | Lean-native env_linter + Python for CI diff | Phase 4 (now) | Build-time enforcement, not just script checks |
| Manual sorry tracking | `assert_no_sorry` inline guards | Phase 4 (now) | Compilation failure on regression, not just DB check |
| No session-end vacuous check | `make end` vacuous diff step | Phase 4 (now) | Session-level awareness of new vacuous patterns |

**What already exists and should NOT be replaced:**
- `detect-vacuous.py`: Keep for `make end` pipeline (faster than Lean for diff checking)
- `.sorry-db`: Keep as source of truth for done/open status
- `end-session.sh`: Extend, don't rewrite

## Validation Architecture

### Test Framework
| Property | Value |
|----------|-------|
| Framework | `lake build` (Lean4 compilation) + Python scripts |
| Config file | `lakefile.toml` |
| Quick run command | `lake build PhysProof.Linter` |
| Full suite command | `lake build && make guard-check && python3 scripts/detect-vacuous.py --summary` |

### Phase Requirements to Test Map
| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| PREV-01 | env_linter catches vacuous proofs | build-time | `lake build` (with `#lint only vacuousDecl` in root) | Wave 0: PhysProof/Linter.lean |
| PREV-02 | assert_no_sorry guards on all done entries | build-time | `lake build` (guards fail build if sorry reappears) | Wave 0: generated into each .lean file |
| PREV-03 | make end warns on new vacuous declarations | integration | `make end` (observe output for vacuous diff step) | Wave 0: end-session.sh modification |

### Sampling Rate
- **Per task commit:** `lake build PhysProof.Linter && make guard-check`
- **Per wave merge:** `lake build && python3 scripts/detect-vacuous.py --summary`
- **Phase gate:** Full `lake build` passes with linter + all guards; `make guard-check` shows 0 missing

### Wave 0 Gaps
- [ ] `PhysProof/Linter.lean` -- new file, the env_linter implementation
- [ ] `scripts/generate-guards.py` -- new script to generate assert_no_sorry from .sorry-db
- [ ] `make lint` target -- new Makefile target for explicit linting
- [ ] `make guard-check` target -- new Makefile target for guard coverage check

## Open Questions

1. **Existing 3 medium-severity vacuous findings**
   - What we know: `smooth` field in Representations.lean (True), `smooth` field in Connection.lean (True), `hierarchy_meets_undecidability` in SpectralGapHierarchy.lean (partial True conjunct)
   - What's unclear: Should the linter flag these (causing build failure) or should they have `@[nolint vacuousDecl]`?
   - Recommendation: Add `@[nolint vacuousDecl]` to these 3 since they are known medium-severity issues from previous phases and fixing them is out of scope for this phase. Document them as known exceptions.

2. **#lint placement: root file vs dedicated lint-check file**
   - What we know: `#lint only vacuousDecl` must go in exactly one place. Putting it in PhysProof.lean (root) means every `lake build` runs it. Putting it in a separate PhysProof/LintCheck.lean means it only runs when that file is built.
   - What's unclear: Whether the root file approach adds noticeable build time.
   - Recommendation: Put it in PhysProof.lean (root) since the user wants "automatic during build". The `isFast := true` setting and `#lint only` (single linter) keeps it fast. If build time becomes an issue, move to a dedicated file.

3. **assert_no_sorry for 'structure' kind entries in .sorry-db**
   - What we know: 7 "done" entries have kind "structure". `assert_no_sorry StructureName` checks the type constructor's axioms. For a properly defined structure (no sorry in fields), this will pass.
   - What's unclear: Whether `assert_no_sorry` meaningfully guards structure integrity or is vacuous for structures.
   - Recommendation: Include guards for structures -- if someone replaces a structure definition with `sorry`, `assert_no_sorry` will catch it because the sorry'd definition would depend on `sorryAx`.

## Sources

### Primary (HIGH confidence)
- `.lake/packages/batteries/Batteries/Tactic/Lint/Basic.lean` -- `Linter` structure definition, `@[env_linter]` attribute registration, `@[nolint]` mechanism
- `.lake/packages/batteries/Batteries/Tactic/Lint/Misc.lean` -- Working examples of env_linters: `synTaut`, `defLemma`, `checkType`, `unusedArguments` (all use `forallTelescope` pattern)
- `.lake/packages/batteries/Batteries/Tactic/Lint/Frontend.lean` -- `#lint` command implementation, `formatLinterResults` (confirms `logError` on failure = build fails)
- `.lake/packages/mathlib/Mathlib/Util/AssertNoSorry.lean` -- `assert_no_sorry` command (28 lines, simple: collectAxioms + check sorryAx)
- `.lake/packages/mathlib/Mathlib/Tactic/Linter/Lint.lean` -- Mathlib env_linter examples: `structureInType`, `deprecatedNoSince`
- `scripts/detect-vacuous.py` -- Existing Python vacuous scanner (550 lines, 3 pattern types, JSON output)
- `scripts/end-session.sh` -- Existing session pipeline (7 numbered steps)
- `.sorry-db` -- 191 done entries across 51 files (68 theorems, 92 defs, 19 instances, 7 structures, 3 opaques, 2 lemmas)

### Secondary (MEDIUM confidence)
- Mathlib linter patterns (`HashCommandLinter`, `FlexibleLinter`) -- demonstrate command-based vs env-based linter distinction

### Tertiary (LOW confidence)
- None -- all findings verified against source code

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH -- all tools verified in source code; `@[env_linter]` and `assert_no_sorry` are stable Lean4 infrastructure
- Architecture: HIGH -- patterns directly from Batteries/Mathlib source; `forallTelescope` + `isConstOf` is the standard approach
- Pitfalls: HIGH -- identified from reading actual linter implementations and understanding the two linter paradigms
- Integration: HIGH -- `end-session.sh` and `detect-vacuous.py` source code read in full

**Research date:** 2026-03-18
**Valid until:** 2026-04-18 (stable Lean4 infrastructure, unlikely to change)
