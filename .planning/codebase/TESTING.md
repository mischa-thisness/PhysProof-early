# Testing Patterns

**Analysis Date:** 2026-03-14

## Test Framework

**Runner:**
- Lean 4 type checker (the compiler itself is the test framework)
- `lake build` is the primary test command -- typechecking IS the test
- No separate test runner (no Jest, pytest, etc.)

**Assertion Library:**
- Lean's type system -- if it compiles, the proofs are correct
- `sorry` warnings tracked by `scripts/sorry-scan.sh` as a secondary verification layer

**Run Commands:**
```bash
lake build                                    # Full project build (all files)
lake build PhysProof.Analysis.UnboundedOperator.Basic  # Single module
lake env lean PhysProof/Analysis/UnboundedOperator/Basic.lean  # Check without deps
make build                                    # Full build with error analysis (lean-oracle.sh)
make check F=Analysis.UnboundedOperator.Basic  # Single module with error analysis
make scan                                     # Update sorry database
make stats                                    # Project statistics including sorry counts
```

## Test File Organization

**Location:**
- There are NO separate test files. This project uses Lean 4's proof-as-code paradigm where the source files ARE the tests.
- Each theorem/proof in a `.lean` file is a self-verifying test: if it compiles, the proof is correct.
- `CLAUDE.md` prescribes a `PhysProof.Test/` directory with `#check` and `example` tests per file, but this has NOT been implemented yet.

**Naming:**
- Not applicable -- no test files exist

**Planned Structure (from CLAUDE.md):**
```
PhysProof/
  Test/
    FooTest.lean  # For each Foo.lean, #check and example tests
```

## Test Structure

**The Type Checker as Test Suite:**
Every definition and theorem in a `.lean` file is verified by Lean's kernel. The build output is the test result.

**Compilation Verification Pattern:**
```lean
-- A proven theorem is a passing test:
theorem IsSelfAdjoint.isSymmetric {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) : T.IsSymmetric := by
  intro x y
  -- ... proof steps ...
  -- If this compiles, the theorem is PROVEN. No further assertion needed.

-- A sorry'd theorem is a known-failing test:
theorem hellinger_toeplitz (f : H ->L[C] H)
    (hsym : ...) : exists (C : R), ... := by
  sorry
  -- SORRY STATUS: Classical theorem, proof by closed graph theorem
  -- DIFFICULTY: Medium-Hard
```

**Inline Verification Pattern (prescribed but rarely used):**
```lean
-- #check verifies a definition exists with expected type
#check UnboundedOperator
#check UnboundedOperator.IsClosed

-- example verifies a concrete instantiation works
example : exists T : UnboundedOperator (EuclideanSpace C (Fin 2)),
    T.IsSelfAdjoint := by
  sorry
```

**Actual Usage:**
Only 1 `#check` or `example` found across all PhysProof source files (in `ScalarField.lean`). The prescribed pattern of writing `#check` and `example` tests after every definition has not been followed.

## Sorry Database (Automated Test Tracking)

**Framework:** Custom Python/bash tooling in `scripts/sorry-scan.sh`

**What It Does:**
1. Scans all `.lean` files for `sorry` tokens (excluding comments and metadata)
2. Groups sorrys by enclosing declaration (theorem/def/lemma)
3. Extracts metadata: difficulty, strategy, reference from `-- SORRY STATUS:` comments
4. Generates `.sorry-db` (JSON) with stats and per-sorry tracking
5. Preserves manual annotations (status, blocked_by, attempts) across scans

**Sorry Entry Schema:**
```json
{
  "file": "PhysProof/Analysis/UnboundedOperator/Adjoint.lean",
  "line": 98,
  "name": "def adjoint",
  "kind": "def",
  "decl_name": "adjoint",
  "status": "open",
  "difficulty": "hard",
  "sorry_count": 1,
  "description": "The adjoint operator T* ...",
  "strategy": "Use WithLp 2 plumbing + Submodule.orthogonal_orthogonal_eq_closure",
  "reference": "Reed & Simon Vol I, Theorem VIII.1",
  "blocked_by": [],
  "attempts": 0
}
```

**Status Values:** `open`, `ready`, `done`, `blocked`, `stuck`, `in-progress`

**Run Commands:**
```bash
make scan              # Update .sorry-db
make sorry-list        # List all sorry entries
make sorry-ready       # List ready-to-attempt sorrys
make targets           # Show highest-impact proof targets (scan + next-target.py)
```

**Current Stats (as of 2026-03-14):**
- Open: 169 sorry declarations
- Done: 4
- Ready: 169
- Blocked: 0
- Stuck: 0

## Build Error Analysis

**Framework:** `scripts/lean-oracle.sh` (wraps `lake build`)

**What It Does:**
1. Runs `lake build` (full or single module)
2. Saves raw output to `.last-build-output`
3. Categorizes errors into:
   - Unknown identifiers (missing imports)
   - Type mismatches (coercion/universe issues)
   - Failed synthesis (missing instances)
   - Application type mismatch
   - Universe issues
4. Provides fix suggestions per category

**Usage:**
```bash
make build                                    # Full build with analysis
make check F=Analysis.UnboundedOperator.Basic  # Single module
```

## CI/CD Test Configuration

**GitHub Actions:** 3 workflows in `.github/workflows/`

**`lean_action_ci.yml` -- Primary CI:**
- Triggers: push, pull_request, workflow_dispatch
- Runs: `leanprover/lean-action@v1` (installs Lean, builds project)
- Also runs: `leanprover-community/docgen-action@v1` (generates docs)
- Deployer: GitHub Pages for documentation
- This is the primary "test suite" -- if `lake build` passes in CI, all proofs are valid

**`create-release.yml` -- Release Tags:**
- Triggers: push to main/master when `lean-toolchain` changes
- Creates a release tag matching the Lean version

**`update.yml` -- Dependency Updates:**
- Trigger: manual (workflow_dispatch), scheduled (disabled)
- Uses `leanprover-community/mathlib-update-action` to check for Mathlib updates
- Creates PR if update succeeds, creates issue if update fails

**Post-Commit Hook** (`.git/hooks/post-commit`):
- Runs `sorry-scan.sh` in background after every commit
- Syncs dashboard state via `push-dashboard.sh`
- Fire-and-forget (never blocks git workflow)

## Mocking

**Not Applicable.**
- Lean 4 proofs are self-contained mathematical statements
- No external services to mock
- `sorry` serves as the "mock" mechanism -- it asserts a proposition without proof
- The type system ensures `sorry`'d definitions have correct type signatures even without implementation

## Fixtures and Factories

**Test Data:**
- Concrete types used for verification: `EuclideanSpace R (Fin 2)`, `EuclideanSpace C (Fin 4)`, `Fin 4 -> R`
- Matrix computations verified via `fin_cases` brute-force: e.g., SU(2) generators T1, T2, T3
- Physical constants set to 1 (natural units) for simplicity in proofs

**Concrete Instantiation Examples (from codebase):**
```lean
-- Minkowski metric verified on all 16 entries
theorem minkowskiMetric_sq_eq_one :
    minkowskiMetric * minkowskiMetric = 1 := by
  ext i j
  simp only [minkowskiMetric, Matrix.mul_apply, ...]
  fin_cases i <;> fin_cases j <;> simp

-- SU(2) generator T1 verified skew-Hermitian and traceless
def T1 : LieAlg 2 :=
  {!![0, Complex.I/2; Complex.I/2, 0], by
    constructor
    . ext i j; fin_cases i <;> fin_cases j <;>
        simp [Matrix.conjTranspose_apply, Complex.conj_I] <;> ring
    . simp [Matrix.trace, ...]}
```

## Coverage

**Requirements:** No formal coverage target. The metric is sorry count (169 open, 4 done).

**View "Coverage" (sorry tracking):**
```bash
make stats              # Summary: files, lines, definitions, theorems, sorry breakdown
make sorry-list         # All sorry entries with metadata
make sorry-ready        # Sorrys ready to attempt (not blocked)
make targets            # Highest-impact proof targets
```

**Dashboard:**
- Live at `https://physproof.thisness.us/`
- Graph view shows all 55 nodes with sorry status
- Clicking a node shows inline sorry details

## Test Types

**"Unit Tests" (Type Checking):**
- Every definition and theorem is individually type-checked by Lean's kernel
- `lake build PhysProof.Module.Name` builds a single module
- Equivalent to a unit test: verifies one logical unit in isolation

**"Integration Tests" (Full Build):**
- `lake build` compiles the entire project (35 source files, 8167 build jobs)
- Verifies all imports resolve, all types are consistent across modules
- The root import file `PhysProof.lean` imports all modules, ensuring nothing is orphaned

**"Regression Tests" (CI):**
- GitHub Actions runs `lake build` on every push and pull request
- Mathlib update action detects compatibility breaks with upstream Mathlib changes

**E2E Tests:**
- Not used. The project is a mathematical library, not an application.

## Common Patterns

**Proving a Theorem (the primary "test" activity):**
```lean
theorem IsSelfAdjoint.isClosed {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) : T.IsClosed := by
  -- Step 1: Get closability from self-adjointness
  have hclosable := hsa.isClosable
  -- Step 2: Show graph(T) = graph(T*) by set equality
  have hset : (T.graph : Set (H x H)) =
      ((T.adjoint hclosable).graph : Set (H x H)) := by
    ext p
    constructor
    . rintro {u, hu}
      -- Forward direction proof
      ...
    . rintro {v, hv}
      -- Reverse direction proof
      ...
  -- Step 3: Use adjoint_isClosed
  rw [hset]
  exact adjoint_isClosed T hclosable
```

**Handling Sorry'd Dependencies:**
```lean
-- When a definition is sorry'd, downstream theorems must also be sorry'd
-- Bottom-up proof order is essential
noncomputable def adjoint (hclosable : T.IsClosable) : UnboundedOperator H where
  domain := T.adjointDomain
  domain_dense := by
    -- ... proof with one targeted sorry for WithLp plumbing
    sorry
  toFun := { toFun := fun y => y.property.choose, ... }

-- This theorem depends on adjoint being fully defined:
theorem le_adjoint_adjoint ... := by sorry  -- Blocked until adjoint.domain_dense is filled
```

**Verifying Concrete Computations:**
```lean
-- Use fin_cases for exhaustive case analysis on finite types
theorem minkowskiMetric_signature :
    (minkowskiMetric 0 0 = -1) /\
    (forall i : Fin 3, minkowskiMetric i.succ i.succ = 1) := by
  constructor
  . simp [minkowskiMetric, Matrix.diagonal]
  . intro i
    simp [minkowskiMetric, Matrix.diagonal]
```

**Session-Based Verification Workflow:**
1. Start session: `make session` (generates briefing, shows sorry stats)
2. Work on proofs in Lean files
3. Build to verify: `make build` or `make check F=Module.Name`
4. Track progress: `make scan` (updates sorry database)
5. End session: `make end` (sorry scan, journal, git commit, dashboard sync)

---

*Testing analysis: 2026-03-14*
