# Testing Patterns

**Analysis Date:** 2026-04-03

## Test Framework

**Primary:** Lean4 type checker (every file must `lake build` cleanly)
- Config: `lakefile.toml`
- Lean version: `leanprover/lean4:v4.29.0-rc6` (from `lean-toolchain`)
- Mathlib: `v4.29.0-rc6`

**Assertion Library:** `Mathlib.Util.AssertNoSorry` for regression guards

**Dashboard Tests:** Puppeteer + Node.js for browser-based smoke tests

**Run Commands:**
```bash
lake build                                  # Build entire project (THE test suite)
lake build PhysProof.Analysis.UnboundedOperator.Basic  # Build single module
lake env lean PhysProof/Path/To/File.lean   # Check single file without deps
make build                                  # Build + error analysis via lean-oracle.sh
make check F=Analysis.UnboundedOperator.Basic  # Build single module with diagnostics
make integrity                              # Run ALL 20 standalone integrity checks
make lint                                   # Run all Mathlib env_linters
node tests/dashboard-smoke.js               # Dashboard DOM + screenshot tests
bash tests/data-pipeline-smoke.sh           # API endpoint tests
```

## Test Philosophy

There is no separate test runner (no Jest, no pytest for Lean code). Testing is deeply integrated into the build system and integrity tooling:

1. **Compilation IS the test.** If `lake build` succeeds with 0 errors, every type signature is verified, every proof is checked, and every definition is well-formed.

2. **`assert_no_sorry` guards** prevent regression: once a theorem is proved, a build-time assertion ensures it stays proved.

3. **21-dimension integrity system** catches structural problems invisible to compilation: vacuous proofs, axiom contagion, signature drift, tautological proofs, etc.

4. **Inline `#check` and `#eval`** verify types and compute concrete results at build time.

## Test File Organization

**Location:**
- No separate test directory for Lean code; tests are inline
- Dashboard tests: `tests/dashboard-smoke.js`, `tests/data-pipeline-smoke.sh`
- Integrity scripts: `scripts/` (Python and Bash)

**Naming:**
- Integrity scripts: descriptive names with tool suffix: `detect-vacuous.py`, `axiom-contagion.py`, `signature-registry.py`
- Dashboard tests: `dashboard-smoke.js`, `data-pipeline-smoke.sh`

**Structure:**
```
tests/
├── dashboard-smoke.js           # Puppeteer headless browser test
├── data-pipeline-smoke.sh       # curl-based API endpoint tests
├── package.json                 # Puppeteer dependency
└── dashboard-screenshot.png     # Generated screenshot artifact

scripts/
├── detect-vacuous.py            # Check 2: vacuous declarations
├── axiom-contagion.py           # Check 4: sorry'd definition propagation
├── validate-deps.py             # Check 5: dependency graph integrity
├── signature-registry.py        # Check 6: type signature drift
├── sorry-doc-audit.py           # Check 7: sorry documentation coverage
├── csimp-scan.sh                # Check 8: compiler trust boundaries
├── run-lint.sh                  # Check 9: all env_linters
├── check-imports.sh             # Check 10: import hygiene
├── axiom-audit.sh               # Check 11: kernel-level sorry detection
├── envcheck.sh                  # Check 12: environment replay via lean4checker
├── proof-metrics.sh             # Check 13: proof term complexity tracking
├── noncomputable-audit.py       # Check 14: noncomputable classification by layer
├── structure-field-audit.py     # Check 15: True placeholder fields in structures
├── tautology-audit.py           # Check 16: tautological proofs inflating done count
├── instance-sorry-audit.py      # Check 17: sorry'd typeclass instances
├── vacuous-axiom-audit.py       # Check 18: bare Prop fields in structures
├── citation-lint.sh             # Check 19: REFERENCE documentation coverage
├── dashboard-yaml-lint.sh       # Check 20: @dashboard YAML validation
├── proof-chain-lint.py          # Check 21: proof chain DAG vs sorry-db consistency
├── audit-scan.sh                # Check 1: @audit tag parsing
├── sorry-scan.sh                # Sorry database update
└── generate-guards.py           # assert_no_sorry guard generation
```

## 21-Dimension Integrity System

The core "testing" in PhysProof is a 21-dimensional integrity audit run via `make integrity` (20 standalone) plus axiom trace (session-only). Each check targets a specific class of integrity failure.

### Check 1: Audit Scan
- **Script:** `scripts/audit-scan.sh`
- **What it catches:** Parses `-- @audit` tags from `.lean` files, computes integrity scores per file
- **Output:** `.audit-db` (JSON)
- **Run:** `make audit`

### Check 2: Vacuous Declarations
- **Script:** `scripts/detect-vacuous.py` + `PhysProof/Linter.lean` (compile-time)
- **What it catches:** `True` conclusions, `exists x, True`, `True` structure fields
- **Severity:** high (conclusion True), critical (exists! True), medium (field True)
- **Run:** `make vacuous` or `make vacuous UPDATE=1` to tag `.sorry-db`

### Check 3: Axiom Trace (session-only)
- **Embedded in** `scripts/start-session.sh`
- **What it catches:** `#print axioms` on 5 milestone theorems, flags unexpected axioms
- **Not standalone** -- runs only during `make session`

### Check 4: Axiom Contagion
- **Script:** `scripts/axiom-contagion.py`
- **What it catches:** Sorry'd `def`/`instance`/`abbrev` bodies whose values propagate downstream
- **Output:** `.contagion-db` (JSON) with poison graph and milestone reachability
- **Milestones tracked:** `yang_mills_existence_and_mass_gap`, `free_scalar_has_mass_gap`, `spectral_theorem`, `stones_theorem`, `it_from_bit`, `lattice_to_wightman`, `ym_wightman_from_os`, `spectral_gap_hierarchy`
- **Run:** `make contagion`
- **Key insight:** A sorry in a THEOREM proof is honest. A sorry in a DEFINITION body is dangerous -- downstream code inherits invisible axiom dependency.

### Check 5: Dependency Graph Validation
- **Script:** `scripts/validate-deps.py`
- **What it catches:** Dangling refs (with Levenshtein typo suggestions), circular deps (DFS cycle detection), transitively blocked sorrys marked "ready", asymmetric blocks
- **Run:** `make deps` or `make deps --fix` to auto-fix asymmetric blocks

### Check 6: Signature Drift
- **Script:** `scripts/signature-registry.py`
- **What it catches:** Type signatures weakened across sessions
- **Detection patterns:**
  - `true_injection` (CRITICAL): `True` appeared where it was not before
  - `trivial_injection` (HIGH): `trivial` appeared in signature
  - `exists_weakened` (HIGH): existential body shortened
  - `condition_removed` (MEDIUM): signature lost >50% length
  - `forall_removed` (MEDIUM): universal quantifiers dropped
- **Output:** `.signature-registry` (snapshot for comparison)
- **Run:** `make sig-drift`

### Check 7: Sorry Documentation
- **Script:** `scripts/sorry-doc-audit.py`
- **What it catches:** Missing `SORRY STATUS:` blocks, missing `DIFFICULTY:` fields, noncomputable declarations in ItFromBit files
- **Required fields:** `SORRY STATUS`, `DIFFICULTY`
- **Recommended fields:** `STRATEGY`, `REFERENCE`
- **Run:** `make sorry-docs`

### Check 8: Compiler Trust Scan
- **Script:** `scripts/csimp-scan.sh`
- **What it catches:** `@[csimp]`, `@[implemented_by]`, `@[extern]` declarations that can smuggle axioms via `native_decide` (lean4#7463)
- **Run:** `make csimp`
- **Current status:** 0 compiler-trust declarations, ~71 `native_decide` uses

### Check 9: All Env Linters
- **Script:** `scripts/run-lint.sh`
- **What it runs:** `#lint in PhysProof` invoking ALL registered `@[env_linter]` checks:
  - simpNF, simpVarHead, simpComm (simp lemma health)
  - unusedArguments (skips sorry'd decls)
  - dupNamespace, checkUnivs (naming/universe hygiene)
  - defLemma, synTaut (declaration correctness)
  - unusedHavesSuffices, impossibleInstance, docBlame
  - structureInType, deprecatedNoSince, tacticDocs
  - vacuousDecl (PhysProof custom)
- **Run:** `make lint`

### Check 10: Import Hygiene
- **Script:** `scripts/check-imports.sh`
- **What it catches:** `import Mathlib` (nuclear imports that should be narrowed), >8 imports per file, duplicate imports
- **Run:** `make imports`

### Check 11: Full Axiom Audit
- **Script:** `scripts/axiom-audit.sh`
- **What it does:** Runs Lean metaprogram checking `Expr.hasSorry` on ALL PhysProof declaration proof terms
- **Why better than grep:** Checks elaborated kernel proof terms, not source text
- **Cross-references with `.sorry-db`** to detect false-done entries (DB says done, kernel says sorry)
- **Run:** `make axioms`

### Check 12: Environment Replay
- **Script:** `scripts/envcheck.sh`
- **What it does:** Replays all `.olean` files through lean4checker (fresh kernel)
- **What it catches:** Environment hacking via metaprogramming
- **Auto-installs:** lean4checker from source matching project toolchain
- **Run:** `make envcheck`

### Check 13: Proof Metrics
- **Script:** `scripts/proof-metrics.sh`
- **What it tracks:** Proof term depth/complexity via `Expr.approxDepth`
- **Output:** `.proof-metrics-db` for cross-session trend analysis
- **Useful for:** Detecting abnormally small proofs (possible weakening), proof bloat, regression
- **Run:** `make proof-metrics`

### Check 14: Noncomputable Audit
- **Script:** `scripts/noncomputable-audit.py`
- **Classification by layer:**
  - Layer 1 (Computation): `Foundations/ItFromBit/` -- MUST have 0 noncomputable
  - Layer 2 (Information Bridge): `AlgorithmicInfo/`, `ConstructorTheory/`, etc. -- SHOULD prefer constructive
  - Layer 3 (Physics): everything else -- expected noncomputable
- **Reason classification:** `analysis`, `transitive`, `classical_choice`, `unnecessary_alias`, `sorry_dep`
- **Exit code:** Nonzero if Layer 1 violations
- **Run:** `make noncomputable`

### Check 15: Structure Field Audit
- **Script:** `scripts/structure-field-audit.py`
- **What it catches:** `True` placeholder fields in structures: `smooth : True := trivial`, `is_horizontal : True := trivial`
- **Why dangerous:** Invisible to sorry scanning AND vacuous declaration detection. Silently weakens every theorem using the structure.
- **Severity:** critical (smoothness/defining properties), high (inequalities/conservation), medium (generic)
- **Tracks "tainted done":** Cross-references `.sorry-db` for done proofs in files with True-field structures
- **Run:** `make struct-fields`

### Check 16: Tautology Audit
- **Script:** `scripts/tautology-audit.py`
- **Detection patterns:**
  1. `definitional_rfl`: `def x := val; theorem : x = val := rfl`
  2. `tautology`: conclusion restates hypotheses
  3. `placeholder_dep`: proof closes True placeholder with `trivial`
  4. `trivial_existence`: `exists x, x = f(y)` proved by `⟨f(y), rfl⟩`
- **Detects false-done:** Cross-references with `.sorry-db`
- **Run:** `make tautologies`

### Check 17: Instance Sorry Audit
- **Script:** `scripts/instance-sorry-audit.py`
- **What it catches:** Sorry'd typeclass instances where Lean's resolution silently brings in unproved axioms
- **Different from axiom-contagion:** This tracks sorry'd INSTANCE FIELDS propagating via typeclass resolution
- **Severity:** critical (3+ sorry'd fields, fundamental typeclasses), high (1-2 sorry'd fields)
- **Contagion example:**
  ```
  BosonNParticleSpace.instInnerProductSpace (inner := sorry)
    ↓ [silent typeclass resolution]
  BoseFockSpace instances → creation/annihilation operators → freeScalarField → mass gap
  ```
- **Run:** `make instance-sorrys`

### Check 18: Vacuous Axiom Audit
- **Script:** `scripts/vacuous-axiom-audit.py`
- **What it catches:** Structures/classes with bare `Prop` fields (no mathematical content)
- **Why dangerous:** Can be instantiated with `True` for every field. Invisible to all other 17 checks.
- **Severity:** critical (ALL fields bare Prop), high (2+), medium (1)
- **Run:** `make vacuous-axioms`

### Check 19: Citation Lint
- **Script:** `scripts/citation-lint.sh`
- **What it catches:** Sorry'd theorems without `-- REFERENCE:` documentation
- **Reports:** Citation coverage percentage
- **Run:** `make citation-lint`

### Check 20: Dashboard YAML Lint
- **Script:** `scripts/dashboard-yaml-lint.sh`
- **What it validates:** `@dashboard` YAML headers for required fields, valid phase (0-10), valid difficulty (trivial/easy/medium/hard/very-hard), snake_case ids
- **Run:** `make dashboard-yaml-lint`

### Check 21: Proof Chain Lint
- **Script:** `scripts/proof-chain-lint.py`
- **What it catches:** Stale entries in `ConstructiveProofChain.lean` DAG vs `.sorry-db` reality
- **Run:** `make proof-chain-lint`

## Integrity Execution Model

**During `make session` (21 checks):**
- Wave 1 (16 checks, parallel): audit, vacuous, contagion, deps, sig-drift, sorry-docs, csimp, imports, noncomputable, struct-fields, tautologies, instance-sorrys, vacuous-axioms, citation-lint, dashboard-yaml-lint, proof-chain-lint
- Wave 2 (4 checks, parallel, build-dependent): axiom trace, axiom audit, envcheck, proof metrics
- Wave 3 (overlapped): `#lint`

**During `make end` (10 checks in Phase A):**
- sorry scan, reference scan, vacuous regression, signature drift, axiom contagion, journal bridge, structure fields, instance sorrys, tautology/false-done, vacuous axioms

**Gates before commit:**
- `!! VACUOUS REGRESSION` -- new True-typed declarations
- `!! SIGNATURE DRIFT DETECTED` -- type signatures weakened
- `!! NEW CONTAGION` -- sorry'd definitions poisoning milestones
- `!! FALSE-DONE` -- tautological proofs marked done
- `!! TRUE PLACEHOLDER FIELDS` -- structure fields weakened

## Inline Test Patterns

### `#check` Verification

After key definitions, verify types match expectations:
```lean
#check @UnboundedOperator.IsSymmetric
#check @UnboundedOperator.IsSelfAdjoint
#check @UnboundedOperator.resolvent_identity
```
Located: `PhysProof/Analysis/UnboundedOperator/Adjoint.lean:272-273`, `Spectrum.lean:548-550`

### `#eval` Tests

For computable code (Layer 1), verify concrete outputs:
```lean
#eval hasGap [0, 5, 6]          -- expected: true  (gap between 0 and 5)
#eval hasGap [0, 1, 2]          -- expected: false (no gap, 0 and 1 adjacent)
#eval hasGap [0]                 -- expected: false (no positive levels)
#eval hasGap [0, 100]            -- expected: true  (gap between 0 and 100)
#eval runBF ",." [42]            -- expected: some [42]
#eval runBF "+++[.-]"            -- expected: some [3, 2, 1]
```
Located: `PhysProof/Foundations/ItFromBit/GapDetector.lean:547-553`, `Interpreter.lean:303-311`

### `assert_no_sorry` Guards

Regression prevention for proved declarations:
```lean
-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
-- ============================================================
assert_no_sorry canonicalSymplecticForm_nondegenerate
assert_no_sorry legendreTransform_involutive
-- ============================================================
```
Located: end of every file with proved declarations (e.g., `Hamiltonian.lean:861-867`, `Basic.lean:257`)

Generated by: `scripts/generate-guards.py`
Skips: declarations transitively poisoned by sorry'd definitions (from `.contagion-db`)

## Sorry-db: The Central Testing Database

**File:** `.sorry-db` (JSON, ~637 entries)

Every sorry declaration is tracked with:
```json
{
  "file": "PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean",
  "line": 452,
  "name": "stepApprox_convergence",
  "kind": "theorem",
  "status": "open",
  "difficulty": "hard",
  "sorry_count": 1,
  "strategy": "...",
  "reference": "Reed & Simon Vol. I, Ch. VII",
  "blocked_by": ["integralDom"],
  "blocks": ["spectral_theorem"],
  "attempts": 2,
  "attempt_history": [...]
}
```

**Stats maintained:** total open, done, vacuous, ready, blocked, stuck, in_progress, per-phase breakdown

**Updated by:** `scripts/sorry-scan.sh` (run via `make scan`)
**Queried by:** `make targets` (ranked by dependency-weighted score), `make sorry` (list all/ready)

## Dashboard Smoke Tests

### Browser Test (`tests/dashboard-smoke.js`)

- **Framework:** Puppeteer (headless Chrome)
- **Setup:** `cd tests && npm install`
- **Run:** `node tests/dashboard-smoke.js`
- **Flags:** `--skip-server` (assume wrangler running), `--url <url>` (test production)
- **Assertions:**
  - Page loads (`document.body.innerText.length > 100`)
  - Key DOM selectors visible: `#app-shell`, `#header`, `#content`
  - Screenshots captured to `tests/dashboard-screenshot.png` and `tests/narrative-screenshot.png`
- **When to run:** Before and after every dashboard edit, before `make deploy`

### API Endpoint Test (`tests/data-pipeline-smoke.sh`)

- **Framework:** curl + python3 JSON parsing
- **Setup:** wrangler dev running on port 8787
- **Run:** `bash tests/data-pipeline-smoke.sh` or `--start-server` to auto-start
- **Tests:** GET for each `/api/data/*` dataset, 404 for invalid dataset, POST refresh, rate limiting
- **Output:** PASS/FAIL count with color

## Validation Pattern (Physics vs Experiment)

The `PhysProof/Validation/` directory contains files that test formal proofs against experimental data:

```lean
-- Define experimental measurement
def hensen2015 : Measurement := {
  value := 2.42,
  uncertainty := 0.20,
  unit := "dimensionless (CHSH S-parameter)",
  ...
}

-- Prove measurement violates LHV bound
theorem hensen_violates_lhv : ¬ (hensen2015.consistentWith (Set.Icc 0 2)) := by
  apply violates_lhv_of_lower_gt_two
  norm_num

-- Prove measurement consistent with QM
theorem hensen_consistent_with_qm : hensen2015.consistentWith (Set.Icc 0 (2 * Real.sqrt 2)) := by
  ...
```

Located: `PhysProof/Validation/BellTest.lean`, `SpectralTest.lean`, `QCDTest.lean`, etc. (22 test files)

## Continuous Learning Database

Beyond the sorry-db, several databases track integrity state:

| Database | File | Updated by | Purpose |
|----------|------|------------|---------|
| Sorry DB | `.sorry-db` | `scripts/sorry-scan.sh` | Track every sorry declaration status |
| Audit DB | `.audit-db` | `scripts/audit-scan.sh` | Parse @audit tags, compute integrity scores |
| Contagion DB | `.contagion-db` | `scripts/axiom-contagion.py` | Poison graph from sorry'd definitions |
| Signature Registry | `.signature-registry` | `scripts/signature-registry.py` | Type signature snapshots for drift detection |
| Proof Metrics DB | `.proof-metrics-db` | `scripts/proof-metrics.sh` | Proof term depth/complexity tracking |

## Coverage

**Requirements:** No formal coverage target. Progress measured by sorry count:
- Current: 130 open, 507 done (79.5% done)
- Per-phase breakdown tracked in `.sorry-db` stats

**View Progress:**
```bash
make stats                          # Full statistics
make targets                        # Top proof targets ranked by score
make sorry                          # List ready sorrys
make sorry ALL=1                    # List all sorrys
```

## Common Patterns

**Async/Concurrent Testing:**
Not applicable (Lean4 proofs are synchronous and deterministic).

**Error Testing (proving negation):**
```lean
-- Prove no LHV model can reproduce all QM correlations
theorem bells_theorem :
    ¬ ∃ model : LocalHiddenVariableModel,
      ∀ (a b : ℕ), model.correlation a b = quantumCorrelation_singlet a b := by
  intro ⟨model, h⟩
  -- Use CHSH inequality violation to derive contradiction
  ...
```

**Numeric Bounds:**
```lean
-- Tsirelson bound via squaring trick
theorem consistent_qm_of_sq_le (m : Measurement)
    (h : (m.value + m.uncertainty)^2 ≤ 8) : ... := by
  norm_num at h
  ...
```

---

*Testing analysis: 2026-04-03*
