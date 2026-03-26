# Phase 1: Full Codebase Audit - Research

**Researched:** 2026-03-17
**Domain:** Lean4 proof integrity auditing (61 .lean files, 119 open sorrys, 162 done)
**Confidence:** HIGH

## Summary

Phase 1 audits the entire PhysProof codebase for integrity issues: vacuous theorems, sorry'd types/instances, True placeholder axioms, weak conditions masquerading as real axioms, and sorry contagion chains. The audit produces inline `@audit` tags in the source (the source is truth -- no standalone report file) plus extended `@dashboard` fields for dashboard visualization.

The tooling stack is straightforward: a new `audit-scan.sh` shell script that parses `@audit` tags (parallel to the existing `sorry-scan.sh`), manual insertion of tags by reading each file and applying classification rules, and `#print axioms` traces documented inline. No custom `@[env_linter]` is built in this phase -- that is Phase 4 (regression prevention). Phase 1 is a human-driven audit with machine-readable output.

**Primary recommendation:** Walk every .lean file systematically, classify every finding inline with `@audit` tags, extend `@dashboard` blocks with audit metadata, build `audit-scan.sh` to aggregate findings, and extend the dashboard with severity visualization.

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions
- **Severity Classification Criteria:**
  - CRITICAL: Anything actively misleading -- sorry'd types (`def Foo : Type := sorry`), sorry'd Props (`def MyProp : Prop := sorry`), sorry'd instances, poisoned morphisms, `True` structure fields that auto-satisfy axioms, anything that appears proved but isn't
  - HIGH: Vacuous -- proves literally nothing (`exists! E, True`, `exists Phi, True`, `0 < Delta /\ True`)
  - MEDIUM: Wrong/missing sorry documentation (must use full template: STATUS, DIFFICULTY, STRATEGY, REFERENCE, DEPENDENCIES, EFFORT), weak conditions where docs don't explain the weakness
  - WEAK (new category): Technically proves something but weaker than the physics requires (e.g., P_0 >= 0 instead of full forward light cone) -- tracked separately from vacuous
  - LOW: Style issues, documentation polish, well-documented sorrys that just need minor fixes
  - Contagion: Tracked as a separate numeric dimension (how many downstream theorems a sorry affects), NOT mixed into severity
  - Milestone zero-tolerance list: `yang_mills_mass_gap`, `spectral_theorem`, `stones_theorem`, `freeScalarField_isWightman` -- these must NEVER be vacuous regardless of difficulty
- **Legitimate Sorry Policy:**
  - A sorry is legitimate iff: (1) type signature captures real mathematical content AND (2) sorry comment uses the full template from CLAUDE.md
  - sorry'd Types and sorry'd Props are CRITICAL -- both create phantom inhabitants/truth
  - Missing or wrong sorry documentation is MEDIUM severity
  - All 162 "done" sorrys must be re-audited too -- some may have been marked done but prove trivial things
- **Vacuity Definition (Broad Net):**
  - `True` conclusions in existentials (`exists! E, True`, `exists Phi, True`)
  - `True` fields in structures (`covariance : True := trivial`)
  - sorry in Prop definitions (`def ContinuumMassGap : Prop := sorry`)
  - Weak conditions that capture less than the name implies (-> WEAK category)
  - Automated check: run `trivial` / `simp` / `decide` on every theorem -- if it closes, flag for review
  - Trivially-true mathematical facts (e.g., `zeroOperator_selfAdjoint`) are NOT findings unless misleadingly named
- **Report Structure:**
  - Source is truth -- no standalone AUDIT.md report file
  - Inline audit tags: Machine-readable `-- @audit severity:CRITICAL type:vacuous fix:strengthen_predicate` comments at each finding site
  - `@dashboard` block extended with audit fields: `integrity`, `findings`, `contagion`, `auditDate`
  - Axiom traces: Both inline (`-- @audit type:axiom-trace axioms:propext,sorryAx`) near key theorems AND in `@dashboard` block (`axioms` field)
  - New script: `audit-scan.sh` (separate from `sorry-scan.sh`) parses `@audit` tags and aggregates findings
  - Dashboard rendering: Severity badges on graph node cards + distinctive border shapes by severity (spiky=CRITICAL, wavy=HIGH, etc.) + integrity gauge in node inspect frame + expandable finding list

### Claude's Discretion
- Exact `@audit` tag field names and format (must be parseable by audit-scan.sh)
- Border shape design for each severity level
- Integrity score formula (how to compute N/M)
- How to handle findings that span multiple categories
- Automated trivial/simp/decide check implementation details

### Deferred Ideas (OUT OF SCOPE)
None -- discussion stayed within phase scope
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|-----------------|
| AUDIT-01 | Every .lean file analyzed for vacuous theorems (True conclusions, `exists! x, True`, trivially-true existentials) | Pattern catalog below identifies 8 concrete detection patterns; grep-based scan finds ~20 True:= sites across 15 files; audit-scan.sh aggregates findings |
| AUDIT-02 | `#print axioms` run on every milestone theorem and output documented | Lean 4.29.0-rc6 has `collectAxioms` (fixed in 4.23.0); `#print axioms` available; inline `@audit type:axiom-trace` tags document output per theorem |
| AUDIT-03 | Every sorry'd type definition and sorry'd instance identified | Grep-based scan for `def.*: Type := sorry` and `instance.*:= sorry` patterns; programmatic verification via `ConstantInfo` in MetaM; currently 0 sorry'd types found (YMConfigSpace and BoseFockSpace were resolved) |
| AUDIT-04 | Every finding severity-classified (CRITICAL/HIGH/MEDIUM/LOW) with justification | Classification rules from CONTEXT.md plus WEAK category; each `@audit` tag includes `severity:` field with `reason:` |
| AUDIT-05 | Sorry chain analysis traces which "proved" theorems transitively depend on sorry'd lemmas | `#print axioms` shows `sorryAx` for direct chains; `#print sorries` (Mathlib.Util.PrintSorries) traces specific sorry sources; contagion count as separate `@dashboard` field |
</phase_requirements>

## Standard Stack

### Core (Already Available -- No Installation Needed)

| Tool | Source | Purpose | Status |
|------|--------|---------|--------|
| `-- @audit` inline tags | New convention | Machine-readable findings in Lean source | Must define format |
| `@dashboard` metadata blocks | Existing convention | File-level metadata including new audit fields | Must extend |
| `audit-scan.sh` | New script | Parse `@audit` tags, aggregate findings into JSON | Must build |
| `#print axioms` | Lean4 core | Trace axiom dependencies per declaration | Available |
| `#print sorries` | `Mathlib.Util.PrintSorries` | Trace specific sorry sources per declaration | Available (verified) |
| `grep` / shell scanning | Existing tooling | Fast pattern detection for True/sorry patterns | Available |

### Supporting (Reference Only -- Not Run in Phase 1)

| Tool | Purpose | When to Use |
|------|---------|-------------|
| `@[env_linter]` (Batteries) | Custom linter registration framework | Phase 4 (regression prevention) |
| `assert_no_sorry` | Build-time sorry guards | Phase 4 (regression prevention) |
| `lean4checker` | Independent kernel replay | Future validation |
| `Lean.collectAxioms` | Programmatic axiom collection in MetaM | If batch axiom sweep needed beyond #print |

### Alternatives Considered

| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| Shell `audit-scan.sh` | Lean `@[env_linter]` | Linter inspects AST but Phase 1 is audit (classification), not prevention (catching at build time). Shell script is faster to build, sufficient for tag parsing. |
| Inline `@audit` tags | Standalone AUDIT.md | User explicitly decided: source is truth, no separate report file |
| Manual file walk | Automated `#lint` | `#lint` cannot detect vacuous `True` predicates (synTaut only catches `LHS = RHS`). Manual classification is required for semantic issues. |

## Architecture Patterns

### Recommended File Structure for New Artifacts

```
scripts/
  audit-scan.sh              # New: parses @audit tags, outputs JSON
  sorry-scan.sh              # Existing: unchanged
dashboard/
  src/index.js               # Extended: severity badges, border shapes, integrity gauge
PhysProof/**/*.lean           # Extended: @audit tags inline, @dashboard blocks augmented
```

### Pattern 1: `@audit` Tag Format

**What:** Machine-readable inline comments marking each finding.
**When to use:** At every identified integrity issue in a .lean file.
**Format:**

```lean
-- @audit severity:CRITICAL type:vacuous-existential fix:strengthen_predicate
-- @audit severity:HIGH type:true-placeholder fix:replace_with_real_axiom
-- @audit severity:MEDIUM type:missing-sorry-doc fix:add_full_template
-- @audit severity:WEAK type:incomplete-condition fix:upgrade_to_full_lightcone
-- @audit severity:LOW type:style fix:narrow_imports
-- @audit type:axiom-trace axioms:propext,Quot.sound,Classical.choice,sorryAx
```

**Required fields:**
- `severity:` -- CRITICAL | HIGH | MEDIUM | WEAK | LOW (omitted for axiom-trace type)
- `type:` -- Classification category (see type taxonomy below)
- `fix:` -- Suggested fix strategy (short machine-readable token)

**Optional fields:**
- `axioms:` -- Comma-separated list (for axiom-trace type only)
- `contagion:` -- Integer count of downstream affected declarations
- `reason:` -- Human-readable note when classification is non-obvious

**Type taxonomy:**
- `vacuous-existential` -- `exists x, True` or `exists! x, True`
- `vacuous-conjunction` -- `0 < x /\ True`
- `true-placeholder` -- Structure field `foo : True := trivial`
- `true-return-type` -- `def foo : True := by trivial` (wrong return type)
- `sorryd-type` -- `def Foo : Type := sorry`
- `sorryd-prop` -- `def Foo : Prop := sorry`
- `sorryd-instance` -- `instance : Class X := sorry` or fields sorry'd
- `poisoned-morphism` -- sorry'd MonoidHom/GroupHom used in group law
- `missing-sorry-doc` -- sorry without full template
- `incomplete-sorry-doc` -- some template fields missing
- `incomplete-condition` -- weaker than physics requires
- `proved-trivial` -- theorem proved by `trivial` with non-trivial name
- `axiom-trace` -- #print axioms output documentation
- `done-vacuous` -- "done" sorry that proves something trivial

### Pattern 2: Extended `@dashboard` Block Fields

**What:** New fields in the existing `@dashboard` metadata block for each file.
**Format extension:**

```lean
/- @dashboard
id: spectral_thm
label: Spectral Theorem
phase: 1
... existing fields ...
integrity: 85
findings: 2
contagion: 12
auditDate: 2026-03-17
axioms: propext,Quot.sound,Classical.choice,sorryAx
---
```

**New fields:**
- `integrity` -- Integer 0-100. Formula: `round(100 * (1 - weighted_findings / total_declarations))` where weights are CRITICAL=10, HIGH=5, MEDIUM=2, WEAK=1, LOW=0.5
- `findings` -- Integer count of `@audit` tags in this file
- `contagion` -- Integer: total downstream declarations affected by sorrys in this file
- `auditDate` -- ISO date of most recent audit
- `axioms` -- Comma-separated axiom list from `#print axioms` on the file's main theorem(s)

### Pattern 3: audit-scan.sh Output Format

**What:** JSON output paralleling `.sorry-db` structure.
**Output file:** `.audit-db` (new, separate from `.sorry-db`)

```json
{
  "generated": "2026-03-17T...",
  "stats": {
    "total_findings": 45,
    "critical": 3,
    "high": 8,
    "medium": 15,
    "weak": 7,
    "low": 12,
    "files_audited": 61,
    "files_clean": 20,
    "integrity_avg": 72
  },
  "findings": [
    {
      "file": "PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean",
      "line": 429,
      "severity": "HIGH",
      "type": "vacuous-existential",
      "fix": "strengthen_predicate",
      "declaration": "stones_theorem",
      "reason": "exists Phi, True -- uniqueness/characterization is vacuously satisfied"
    }
  ],
  "nodes": [
    { "id": "spectral_thm", "integrity": 85, "findings": 2, "contagion": 12, "auditDate": "2026-03-17" }
  ]
}
```

### Anti-Patterns to Avoid

- **Never create a standalone AUDIT.md report** -- the user explicitly decided source is truth
- **Never auto-fix findings** -- strengthened statements need physics judgment
- **Never mix contagion into severity** -- contagion is a separate numeric dimension
- **Never flag trivially-true mathematical facts as findings** -- `zeroOperator_selfAdjoint` is legitimate

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Sorry counting | New sorry counter | Existing `sorry-scan.sh` + `.sorry-db` | Already groups by parent declaration, tracks 285 entries |
| @dashboard parsing | New parser | Existing parser in `sorry-scan.sh` | `parse_dashboard_block()` already handles all field types, links, body |
| Axiom dependency tracing | Custom traversal | `#print axioms` / `#print sorries` | Built into Lean4/Mathlib, verified working in this toolchain |
| Lean code style linting | Custom style linter | `#lint` (Batteries) | 17+ built-in linters already handle style |
| Comment parsing in Lean files | Custom parser | Existing `extract_code()` in sorry-scan.sh | Handles block/line comment nesting correctly |

## Common Pitfalls

### Pitfall 1: `#print axioms` Blind Spot for Sorry'd Types
**What goes wrong:** `#print axioms my_theorem` shows `sorryAx` only when sorry is in the proof term. A theorem quantifying over elements of a sorry'd type will NOT show `sorryAx` -- the type is phantom and the theorem is vacuously true.
**Why it happens:** `#print axioms` traces axioms in the proof value, not in the types of hypotheses.
**How to avoid:** Separately scan for sorry'd type definitions (`def Foo : Type := sorry`). Currently 0 exist in PhysProof (BoseFockSpace and YMConfigSpace were both resolved to concrete types).
**Warning signs:** A theorem with no `sorryAx` in `#print axioms` but whose conclusion is over an opaque/sorry'd type.

### Pitfall 2: "Done" Sorrys That Prove Trivially True Statements
**What goes wrong:** A sorry was removed (e.g., `ym_euclidean_covariance`), sorry-scan.sh marks it as "done", but the theorem now says `: True := by trivial`. It proves nothing.
**Why it happens:** sorry-scan.sh tracks sorry token presence, not mathematical content. Removing a sorry from a `True`-returning theorem makes it "done" by the scanner's criteria.
**How to avoid:** The audit must re-examine all 162 "done" sorrys. Check if the proved statement has `True` as its type/conclusion. These are Pattern 6 findings (CRITICAL -- actively misleading).
**Warning signs:** Theorem name suggests substantial content (e.g., "ym_euclidean_covariance", "ym_reflection_positive") but type is `True`.

### Pitfall 3: Confusing `synTaut` with Vacuous Detection
**What goes wrong:** Running `#lint` and seeing "No declarations are syntactic tautologies" gives false confidence. `synTaut` detects `e1 = e1` (syntactic identity), NOT vacuous predicates like `exists! E, True`.
**Why it happens:** Different problem domains. Syntactic tautology = identical LHS/RHS. Vacuous = trivially satisfiable predicate.
**How to avoid:** Do not rely on `#lint` for vacuous detection. Manual classification + grep patterns are required in Phase 1.

### Pitfall 4: Overcounting True Placeholders
**What goes wrong:** Some `True` fields in structures are legitimate documented stubs (e.g., `smooth : True := trivial -- TODO: replace once smooth manifold infrastructure exists`). Flagging all of them as CRITICAL is incorrect.
**Why it happens:** `True` placeholder means different things depending on whether it auto-satisfies something claimed to be proved vs. openly acknowledging a gap.
**How to avoid:** Use the severity rubric precisely:
- CRITICAL if the `True` makes something appear proved that isn't (e.g., W6 covariance in WightmanTheory makes any theory satisfy the axiom)
- HIGH if the `True` is in a theorem conclusion (vacuous theorem)
- MEDIUM if it's a documented TODO in a structure field
- Apply WEAK if the field does prove something, just not enough

### Pitfall 5: audit-scan.sh Must Not Break sorry-scan.sh
**What goes wrong:** Adding `@audit` tags to .lean files could interfere with the existing sorry-scan.sh parser if tags are placed inside comment blocks in ways that confuse the comment-depth tracker.
**Why it happens:** `sorry-scan.sh` uses character-level comment depth tracking. `@audit` tags are `-- ` prefixed (line comments), which are correctly handled. But placing them inside `/-  -/` block comments would break the pattern.
**How to avoid:** Always use `-- @audit` (line comment), never place audit tags inside block comments. The `-- ` prefix ensures they're parsed as line comments and ignored by the sorry scanner's code extraction.

### Pitfall 6: Contagion Count Can Be Misleading
**What goes wrong:** A sorry with contagion count 50 sounds dire, but if all 50 downstream declarations are in the same file and would be expected to transitively depend on it, the count inflates the perceived impact.
**Why it happens:** Transitive dependencies in a single file's declaration chain create high counts for "leaf" sorrys that actually block very little new.
**How to avoid:** Document contagion as "cross-file downstream count" (how many declarations in OTHER files depend on this sorry). Single-file chains are less concerning.

## Code Examples

### Example 1: Applying `@audit` Tags to Known Findings

```lean
-- SpectralTheorem.lean (already fixed -- spectral_theorem now has E.Represents)
-- No @audit tag needed here because the vacuous pattern was already resolved.

-- StonesTheorem.lean:427-429
-- @audit severity:HIGH type:vacuous-existential fix:strengthen_predicate
-- reason: exists Phi, True -- the equivalence has no required properties
theorem stones_theorem :
    exists (Phi : { A : UnboundedOperator H // A.IsSelfAdjoint } ≃
           StronglyContUnitaryGroup H), True := by
  sorry

-- MassGapFromOS.lean:168-171
-- @audit severity:CRITICAL type:proved-trivial fix:replace_True_with_real_axiom
-- reason: shows as "proved" in sorry-db but encodes zero mathematical content
theorem ym_euclidean_covariance {G : Type*}
    [TopologicalSpace G] [Group G] [CompactSimpleLieGroup G] :
    True := by
  trivial

-- WightmanAxioms.lean:240
-- @audit severity:CRITICAL type:true-placeholder fix:add_poincare_covariance
-- reason: any WightmanTheory satisfies W6 for free, axiom has no enforcement power
  covariance : True := trivial
```

### Example 2: Extended `@dashboard` Block

```lean
/- @dashboard
id: stones_thm
label: Stone's Theorem
phase: 1
difficulty: very-hard
blocks: free_field
blockedBy: spectral_thm
desc: U(t) = e^{-iHt} ↔ self-adjoint generator
integrity: 40
findings: 3
contagion: 8
auditDate: 2026-03-17
axioms: propext,Quot.sound,Classical.choice,sorryAx
---
```

### Example 3: `#print axioms` Trace as Inline Tag

```lean
-- At end of YangMillsMassGap.lean, after #print axioms output:
-- @audit type:axiom-trace axioms:propext,Quot.sound,Classical.choice,sorryAx
-- yang_mills_existence_and_mass_gap: expected axioms present, sorryAx due to open problem
#print axioms yang_mills_existence_and_mass_gap
```

### Example 4: audit-scan.sh Core Logic (Skeleton)

```bash
#!/bin/bash
# audit-scan.sh -- Parses @audit tags from .lean files, outputs .audit-db
set -euo pipefail

LEAN_DIR="${1:-PhysProof}"
DB_FILE="${2:-.audit-db}"

python3 - "$LEAN_DIR" "$DB_FILE" << 'PYEOF'
import json, re, os, sys, glob
from datetime import datetime

lean_dir = sys.argv[1]
db_file = sys.argv[2]

AUDIT_TAG_RE = re.compile(r'^--\s*@audit\s+(.+)$')
DASHBOARD_RE = re.compile(r'/- @dashboard\s*\n(.*?)-/', re.DOTALL)

findings = []
node_updates = []

for filepath in sorted(glob.glob(os.path.join(lean_dir, '**/*.lean'), recursive=True)):
    with open(filepath) as f:
        lines = f.readlines()

    file_findings = []
    for i, line in enumerate(lines, 1):
        m = AUDIT_TAG_RE.match(line.strip())
        if not m:
            continue
        # Parse key:value pairs
        parts = re.findall(r'(\w+):(\S+)', m.group(1))
        finding = dict(parts)
        finding['file'] = filepath
        finding['line'] = i
        file_findings.append(finding)

    findings.extend(file_findings)

    # Parse @dashboard block for node-level audit fields
    content = ''.join(lines)
    for dm in DASHBOARD_RE.finditer(content):
        block = dm.group(1)
        node_id = None
        node_audit = {}
        for bline in block.split('\n'):
            kv = re.match(r'^(\w+):\s*(.*)', bline)
            if kv:
                k, v = kv.group(1), kv.group(2).strip()
                if k == 'id': node_id = v
                elif k in ('integrity', 'findings', 'contagion'):
                    node_audit[k] = int(v) if v else 0
                elif k == 'auditDate': node_audit[k] = v
                elif k == 'axioms': node_audit[k] = v
        if node_id and node_audit:
            node_audit['id'] = node_id
            node_updates.append(node_audit)

# Aggregate stats
severity_counts = {}
for f in findings:
    sev = f.get('severity', 'unknown')
    severity_counts[sev] = severity_counts.get(sev, 0) + 1

db = {
    'generated': datetime.now().isoformat(),
    'stats': {
        'total_findings': len(findings),
        **{s.lower(): c for s, c in severity_counts.items()},
        'files_audited': len(set(f['file'] for f in findings)),
    },
    'findings': findings,
    'nodes': node_updates,
}

with open(db_file, 'w') as f:
    json.dump(db, f, indent=2)

print(f"Audit database updated: {len(findings)} findings across {db['stats']['files_audited']} files")
PYEOF
```

## Current State of Known Issues

Verified against the actual codebase as of 2026-03-17:

### Previously Identified Issues -- Current Status

| Issue | Session 049 Status | Current Status | Verified |
|-------|-------------------|----------------|----------|
| `spectral_theorem` vacuous (`exists! E, True`) | CRITICAL | **FIXED** -- now `exists! E, E.Represents T hsa` | Line 147, meaningful predicate |
| `stones_theorem` vacuous (`exists Phi, True`) | CRITICAL | **STILL PRESENT** -- still `True` at line 429 | HIGH finding |
| `wightman_to_haagKastler` vacuous | CRITICAL | **FIXED** -- now includes mass gap preservation | Line 376 |
| `sl2c_to_lorentz` poisoned morphism | CRITICAL | **STILL PRESENT** -- sorry'd MonoidHom | PoincareGroup.lean |
| `YMConfigSpace` sorry'd Type | CRITICAL | **FIXED** -- now `GaugeField (EuclideanSpace R (Fin 4))` | Line 102 |
| `BoseFockSpace` sorry'd Type | CRITICAL | **FIXED** -- now `lp (BosonNParticleSpace h) 2` | FockSpace.lean:222 |
| W6 covariance `True` | CRITICAL | **STILL PRESENT** -- `covariance : True := trivial` | WightmanAxioms.lean:240 |
| W3 spectral condition incomplete | WEAK | **STILL PRESENT** -- only P0 >= 0 | WightmanAxioms.lean:219 |
| `hasClassicalLimit` too weak | WEAK | **STILL PRESENT** | WightmanAxioms.lean:342 |
| `yang_mills_lattice_mass_gap` vacuous | HIGH | **STILL PRESENT** -- `0 < Delta /\ True` | YangMillsMassGap.lean:202 |

### Current `True :=` Sites (Verified via Grep)

Found ~20 `True :=` patterns across 15 files. Key sites:

| File | Line | Pattern | Likely Severity |
|------|------|---------|----------------|
| CompactSimple.lean | 98,104,110 | Structure fields `True := by` | MEDIUM (documented stubs) |
| CompactSimple.lean | 688 | `exists tau : DynkinType, True` | HIGH (vacuous existential) |
| Representations.lean | 78 | `smooth : True := trivial` | MEDIUM (documented TODO) |
| StonesTheorem.lean | 429 | `exists (Phi ...), True` | HIGH (vacuous bijection) |
| Connection.lean | 107 | `smooth : True := trivial` | MEDIUM (documented TODO) |
| Curvature.lean | 329 | `True := by` | MEDIUM (documented TODO) |
| GaugeTransformation.lean | 342 | `True := by` | MEDIUM/HIGH (check context) |
| WightmanAxioms.lean | 240 | `covariance : True := trivial` | CRITICAL (auto-satisfies W6) |
| TransferMatrix.lean | 133 | `True := by` | MEDIUM/HIGH (check context) |
| EpsteinGlaser.lean | 165 | `def timeOrderedProduct : True` | CRITICAL (wrong return type) |
| MassGapFromLattice.lean | 138,283 | `True := by` | HIGH (check context) |
| MassGapFromOS.lean | 170,176,186 | `True := by` | CRITICAL (proved-trivial) |
| SpectralGapHierarchy.lean | 116 | `exists (_crystal : Prop), True` | HIGH (vacuous) |
| YangMillsMassGap.lean | 202 | `0 < Delta /\ True` | HIGH (vacuous conjunction) |
| GaussianMeasure.lean | 104 | `True := fun _ => trivial` | MEDIUM (check context) |

### Files Requiring Full Walk

All 61 .lean files must be audited. Priority ordering:

1. **Milestone files first:** YangMillsMassGap.lean, SpectralTheorem.lean, StonesTheorem.lean, WightmanAxioms.lean, FockSpace.lean, ScalarField.lean
2. **Files with known True patterns** (15 files listed above)
3. **Files with high sorry counts** (from .sorry-db)
4. **Remaining files** (many may have only MEDIUM/LOW findings or be clean)

## Workflow for Auditing Each File

For each .lean file:

1. **Read the entire file** -- understand what it defines and proves
2. **Run `#print axioms` mentally** on key declarations -- note which use `sorryAx`
3. **Scan for patterns:**
   - `True` in conclusions/fields/return types
   - sorry without full documentation template
   - Definitions of type `Type` or `Prop` with sorry body
   - Instances with sorry'd fields
   - MonoidHom/GroupHom with sorry that feed into group law
   - Theorems proved by `trivial`/`exact trivial` with non-trivial names
4. **Classify each finding** by severity using the locked criteria
5. **Insert `-- @audit` tag** immediately before the finding
6. **Update `@dashboard` block** with `integrity`, `findings`, `contagion`, `auditDate` fields
7. **Verify the file still builds** after adding tags (comments don't affect compilation)

## Dashboard Extension Points

### Node Rendering (SVG Graph)

Current rendering in `dashboard/src/index.js` (line ~2440-2480):
- Nodes are `<rect>` with `nodeStroke` and `nodeFill` computed from status
- Status icon drawn as `<text>` or special shapes (diamond for audit nodes)
- Bottom-right label shows sorry count or "proven"

**Extensions needed:**
- Add severity badge(s) as small colored dots or icons near the node
- Modify `nodeStroke` logic to include severity-based border styling
- Add integrity score display in the detail panel (line ~2618+)

### Detail Panel Rendering

Current detail panel (line ~2610-2830):
- Header with status icon, label, phase badge
- Status grid (Status, Difficulty, Sorry count)
- Description, blocked-by, unblocks sections
- Sorry list with individual sorry items

**Extensions needed:**
- Add "Integrity" row to status grid showing score 0-100
- Add "Audit Findings" section listing each `@audit` finding
- Color findings by severity (CRITICAL=red, HIGH=amber, MEDIUM=yellow, WEAK=cyan, LOW=gray)
- Show contagion count if > 0

### Data Pipeline

Current: `sorry-scan.sh` -> `.sorry-db` -> `push-dashboard.sh` -> Cloudflare Worker

**Extended:** `audit-scan.sh` -> `.audit-db` -> `push-dashboard.sh` (extended) -> Cloudflare Worker

The dashboard Worker already accepts arbitrary JSON via POST /api/sync. The audit data can be merged into the existing sync payload or sent as a separate field.

### Severity Visual Design (Claude's Discretion)

**Recommended border shapes for graph nodes:**
- CRITICAL: Double-stroke red border (2px inner + 1px outer with gap) -- signals "stop, this is wrong"
- HIGH: Dashed amber border -- signals "not yet right"
- MEDIUM: Thin dotted yellow border -- signals "needs attention"
- WEAK: Subtle cyan border tint -- signals "could be better"
- LOW: No visual change (only visible in detail panel)
- Clean (no findings): Default existing style

**Recommended integrity gauge in detail panel:**
- 0-25: Red bar with "CRITICAL" label
- 26-50: Amber bar with "LOW" label
- 51-75: Yellow bar with "FAIR" label
- 76-90: Green bar with "GOOD" label
- 91-100: Bright green bar with "SOUND" label

### Integrity Score Formula (Claude's Discretion)

```
weighted_issues = (CRITICAL_count * 10) + (HIGH_count * 5) + (MEDIUM_count * 2) + (WEAK_count * 1) + (LOW_count * 0.5)
total_declarations = count of theorems + defs + instances in file
integrity = max(0, round(100 * (1 - weighted_issues / max(total_declarations, 1))))
```

This penalizes CRITICAL issues 20x more than LOW issues. A file with 1 CRITICAL finding among 20 declarations scores `100 * (1 - 10/20) = 50`. A file with 3 LOW findings among 30 declarations scores `100 * (1 - 1.5/30) = 95`.

## Validation Architecture

### Test Framework

| Property | Value |
|----------|-------|
| Framework | `lake build` (Lean4 compiler) + shell script tests |
| Config file | `lakefile.toml` (existing) |
| Quick run command | `lake build PhysProof.Lint` (when lint file exists) |
| Full suite command | `lake build && bash scripts/audit-scan.sh && echo "Audit OK"` |

### Phase Requirements -> Test Map

| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| AUDIT-01 | Every file analyzed for vacuous theorems | manual + script | `bash scripts/audit-scan.sh && jq '.stats.total_findings' .audit-db` | Wave 0: audit-scan.sh |
| AUDIT-02 | #print axioms on milestones documented | manual | `grep -r '@audit type:axiom-trace' PhysProof/ \| wc -l` (should be >= 4) | Wave 0 |
| AUDIT-03 | Sorry'd types/instances identified | manual + script | `grep -rn 'def.*: Type := sorry' PhysProof/ \| wc -l` (should be 0 if all resolved) | Existing |
| AUDIT-04 | Every finding severity-classified | script | `jq '[.findings[] \| select(.severity == null)] \| length' .audit-db` (should be 0) | Wave 0: audit-scan.sh |
| AUDIT-05 | Sorry chain analysis documented | manual | `grep -c '@audit.*contagion:' PhysProof/**/*.lean` (should be > 0 for high-contagion files) | Wave 0 |

### Sampling Rate
- **Per task commit:** `lake build` (ensures tags don't break compilation)
- **Per wave merge:** `bash scripts/audit-scan.sh && jq '.stats' .audit-db`
- **Phase gate:** All 61 files have `auditDate` in their `@dashboard` block

### Wave 0 Gaps
- [ ] `scripts/audit-scan.sh` -- must be created
- [ ] `.audit-db` format specification -- implicitly defined by script output
- [ ] Dashboard severity CSS/SVG additions -- must be added to `dashboard/src/index.js`
- [ ] Makefile `audit` target -- `make audit` to run `audit-scan.sh`

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| `#print axioms` only | `#print sorries` (traces specific sorry sources) | Mathlib 2025 | Shows which sorry, where, what type -- not just "sorryAx present" |
| Raw sorry token counting | `sorry-scan.sh` grouped by parent declaration | PhysProof session 021 | 285 tracked entries with metadata |
| No sorry'd type detection | `#print axioms` blind spot documented | PITFALLS.md | Requires separate scan for `def Foo : Type := sorry` |
| `spectral_theorem: exists! E, True` | `spectral_theorem: exists! E, E.Represents T hsa` | Sessions 050-051 | Key milestone no longer vacuous |

**Deprecated/outdated:**
- LeanDepViz compatibility with Mathlib v4.29.0-rc6 is UNVERIFIED -- defer to Phase 4+

## Open Questions

1. **Cross-file contagion computation**
   - What we know: `#print axioms` traces individual declarations; `#print dependents sorryAx` shows what depends on sorry in current file
   - What's unclear: Efficient cross-file transitive dependency counting for 61 files (manual or automated?)
   - Recommendation: Use `#print axioms` on milestone theorems first (AUDIT-02). Full cross-file graph is nice-to-have but not Phase 1 blocking. Estimate contagion manually for CRITICAL/HIGH findings only.

2. **Automated trivial/simp/decide check**
   - What we know: User wants every theorem tested with `trivial`/`simp`/`decide` -- if it closes, flag for review
   - What's unclear: Running `trivial` on 280+ declarations programmatically requires either a Lean meta-program or extremely slow manual iteration
   - Recommendation: Build a small Lean file (`PhysProof/Audit/TrivialCheck.lean`) that imports all modules and uses `example : <theorem_type> := by trivial` for each suspicious theorem. If it compiles, the theorem is trivially true. Start with the ~20 known `True` sites, not all 280+.

3. **Handling multi-category findings**
   - What we know: Some issues span categories (e.g., `ym_euclidean_covariance` is both CRITICAL/proved-trivial AND shows as "done" in sorry-db which is CRITICAL/done-vacuous)
   - What's unclear: Should one finding have multiple `@audit` tags or one tag with highest severity?
   - Recommendation: One `@audit` tag per finding, use the highest applicable severity. Add `reason:` field for nuance. If genuinely two distinct issues at the same location, use two tags on consecutive lines.

## Sources

### Primary (HIGH confidence)
- PhysProof codebase -- direct file analysis of all 61 .lean files
- `scripts/sorry-scan.sh` -- read and understood the full 487-line scanner
- `dashboard/src/index.js` -- read and understood the 3657-line Worker
- `.lake/packages/batteries/Batteries/Tactic/Lint/Basic.lean` -- `@[env_linter]` framework
- `.lake/packages/batteries/Batteries/Tactic/Lint/Misc.lean` -- `synTaut` linter implementation
- `.lake/packages/mathlib/Mathlib/Util/PrintSorries.lean` -- verified exists
- `.lake/packages/mathlib/Mathlib/Util/AssertNoSorry.lean` -- verified exists
- `lean-toolchain` -- Lean 4.29.0-rc6 (well past collectAxioms bugfix in 4.23.0)

### Secondary (MEDIUM confidence)
- `.planning/research/STACK.md` -- Lean4 audit tools research
- `.planning/research/FEATURES.md` -- 8 issue patterns with code examples
- `.planning/research/PITFALLS.md` -- 14 pitfalls documented
- `.planning/codebase/CONCERNS.md` -- 15 pre-identified integrity issues

### Tertiary (LOW confidence)
- None -- all findings verified against source code

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH -- all tools verified against actual source files in `.lake/packages/`
- Architecture: HIGH -- `@audit` tag format and `audit-scan.sh` follow established patterns (sorry-scan.sh, @dashboard blocks)
- Pitfalls: HIGH -- verified against actual codebase patterns and existing tooling
- Current state of issues: HIGH -- every finding cross-checked against current file contents

**Research date:** 2026-03-17
**Valid until:** 2026-04-17 (stable domain -- Lean toolchain and Mathlib version unlikely to change)
