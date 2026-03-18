# Testing Patterns

**Analysis Date:** 2026-03-17

## Test Framework

**Language:** Lean 4 — testing is done entirely within the proof assistant,
not through a separate test runner. There is no external test framework
(no jest, pytest, etc.).

**Verification mechanism:** The Lean type checker is the test runner. A
definition or theorem that compiles without error is "passing." A `sorry`
that type-checks with the correct type signature is a typed stub (intentional
open goal), not a failure.

**Build commands:**
```bash
lake build                                          # Build all targets, run all checks
lake build PhysProof.Analysis.UnboundedOperator.Basic   # Build single module (fast iteration)
lake env lean PhysProof/Analysis/UnboundedOperator/Basic.lean  # Check single file
make check F=Analysis.UnboundedOperator.Basic       # Rich feedback via lean-oracle.sh
```

**CI/CD:** No automated CI pipeline detected. Manual `lake build` is the
verification step. Session end (`make end`) always implies a successful build.

## Test File Organization

**Location:** Tests are inline within source files, not in separate test files.
There is no `Test/` directory. Verification happens at the definition site.

**Forms of inline verification:**

1. **`#check` statements** — verify that a definition has the expected type
2. **`example` blocks** — prove small propositions about definitions
3. **`#eval` statements** — in computable `ItFromBit/` files, evaluate programs

## `#check` Pattern

Used after every significant definition to confirm the elaborated type.
Placed at the end of a namespace or at the end of a file's definition block:

```lean
-- From Adjoint.lean:
#check @UnboundedOperator.IsSymmetric
#check @UnboundedOperator.IsSelfAdjoint

-- From WightmanAxioms.lean:
#check @WightmanTheory
#check @WightmanTheory.hasMassGap
#check @WightmanTheory.applyFieldOps
#check @smearedWightmanFunction
#check @wightmanFunction

-- From YangMillsMassGap.lean:
#check @yang_mills_existence_and_mass_gap
#check @yangMillsFieldContent
#check @WightmanTheory.hasMassGap
```

The `@` prefix forces explicit display of all implicit arguments, making
the full signature visible in the infoview.

## `example` Pattern

Used to verify that key theorems instantiate correctly and that derived
properties hold. Observed in `Adjoint.lean` and `Spectrum.lean`:

```lean
-- Key self-adjointness definitions
#check @UnboundedOperator.IsSymmetric
#check @UnboundedOperator.IsSelfAdjoint
```

In `Spectrum.lean` (4 `#check`/`example` occurrences), spot-check theorems:
```lean
-- Confirm the resolvent identity and spectrum reality theorems type-check
-- after their proofs
```

The CLAUDE.md mandates the following testing pattern for every file:

```lean
-- Type checking tests
#check UnboundedOperator
#check UnboundedOperator.IsClosed
#check @UnboundedOperator.graph

-- Concrete instantiation tests
example : ∃ T : UnboundedOperator (EuclideanSpace ℂ (Fin 2)),
    T.IsSelfAdjoint := by
  sorry -- should be provable

-- Sanity checks
example (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) :
    T.IsSymmetric := by
  exact hsa.isSymmetric

-- Physics sanity: the zero operator has no mass gap
example : ¬ HasMassGap (zeroOperator H) (zeroOperator_selfAdjoint) 1 := by
  sorry -- spectrum of 0 is {0}, no positive spectrum
```

## `#eval` / `native_decide` Pattern

Computable `ItFromBit/` files use `native_decide` for decidable propositions
about concrete values, and `#eval` for running the BF interpreter:

```lean
-- From Brainfuck.lean / GapCorrectness.lean:
have : (bfInstrListToString []).toList = [] := by native_decide
show BFInstruction.moveRight.toStr.toList = ['>'] from by native_decide
```

The `native_decide` tactic compiles to native code and evaluates at
elaboration time. It is appropriate only for computationally decidable
propositions involving small concrete values.

## Proof Verification Pattern

Structural correctness is verified through the proof itself. The pattern
for non-trivial theorems includes:

**Auditing axiom dependencies** (`#print axioms`):
Per CLAUDE.md, every milestone theorem should be checked with:
```
#print axioms MainTheorem
```
Expected output: only `propext`, `Quot.sound`, `Classical.choice`, `sorryAx`.
Any additional axioms are red flags for axiomatic creep.

## Sorry Classification

Sorrys are first-class citizens of the testing framework. Each sorry is
classified by its status:

| Status | Meaning | Example |
|--------|---------|---------|
| `Known theorem, not yet formalised` | Standard math, needs Lean work | `stones_theorem` |
| `Distributional kernel` | Requires infrastructure not yet built | `wightmanFunction` |
| `MILLENNIUM PRIZE PROBLEM -- OPEN` | Unsolved mathematics | `yang_mills_existence_and_mass_gap` |
| `Placeholder` | Intentional stub, type is wrong/incomplete | `covariance : True := trivial` |
| `Delegates to X.lean` | Deferred to another module | downstream callers |

The sorry scanner (`scripts/sorry-scan.sh`) groups sorrys by parent
declaration. `make sorry-list` shows all open sorrys with status.

## Tested Properties by Module

### `PhysProof/Foundations/Units.lean`
- `AddCommGroup Dimension` — all group laws proved via `ext <;> simp <;> ring`
- No sorrys. Fully proved.

### `PhysProof/Foundations/ItFromBit/Brainfuck.lean`
- `bfStep_deterministic` — determinism of BF step relation (exhaustive case split)
- `parse_instrListToString` — roundtrip: `bfParse (instrListToString prog) = some prog`
- No sorrys. Fully proved.

### `PhysProof/Foundations/ItFromBit/Interpreter.lean`
- `bfExecOne_implies_step` — interpreter soundness (exhaustive case split)
- `bfRun_agrees_with_step` — multi-step soundness
- No sorrys. Fully proved.

### `PhysProof/Analysis/UnboundedOperator/Basic.lean`
- `ext` — graph equality implies operator equality (long dependent type proof)
- `IsClosed.isClosable` — closed implies closable
- No sorrys. Fully proved.

### `PhysProof/Analysis/UnboundedOperator/Adjoint.lean`
- `IsSelfAdjoint.isSymmetric` — self-adjoint implies symmetric
- `adjoint_isClosed` — adjoint is always closed
- `IsSelfAdjoint.isClosable` — self-adjoint implies closable
- `IsSelfAdjoint.isClosed` — self-adjoint implies closed
- `hellinger_toeplitz` — everywhere-defined symmetric operator is bounded
- `le_adjoint_adjoint` — T ⊆ T** for closable T
- No sorrys. Fully proved.

### `PhysProof/Analysis/UnboundedOperator/Spectrum.lean`
- `spectrum_real` — spectrum of self-adjoint operator is real
- `residualSpectrum_empty_of_isSelfAdjoint` — self-adjoint has empty residual spectrum
- `resolvent_identity` — first resolvent identity
- `resolventSet_isOpen` — resolvent set is open
- 1 sorry remains: `spectrum_eq_union` (bounded inverse construction)

## Proof Structure for Complex Theorems

Complex theorems use a documented multi-step structure that serves as an
informal specification:

```lean
/-- ... -/
theorem IsSelfAdjoint.isClosed ... := by
  -- The graph of T equals the set { (y,z) | ∀ x ∈ D(T), ⟨y, Tx⟩ = ⟨z, x⟩ }
  -- because T is self-adjoint (D(T) = D(T*) and values agree).
  -- This set is closed (intersection of closed sets).
  have hclosable := hsa.isClosable
  have hset : (T.graph : Set (H × H)) = ...
  ...
```

Each have-step is a named sub-goal corresponding to a step in the mathematical
proof, making the proof a quasi-literate program.

## Performance Testing

`maxHeartbeats = 500000` is set in `lakefile.toml` (10× the Mathlib default).
Complex proofs involving `WithLp` coercions, spectral theory, and inner product
spaces require the raised limit. If a proof exceeds this, it is either:
1. Genuinely hard (needs a different approach), or
2. Using a slow tactic (e.g., `simp` without `only`) that should be made
   explicit.

## Dashboard as Test Report

The live dashboard at physproof.thisness.us serves as a test report:
- Green nodes = fully proved (0 sorrys)
- Colored nodes = in-progress (some sorrys)
- Sorry count from `.sorry-db` is the aggregate test metric

`make scan` updates the sorry count. `make end` syncs to dashboard.

## What Is Not Tested

- No property-based testing (Lean's `Plausible` / `slim_check` not used)
- No integration tests across module boundaries (module correctness is
  established by the type checker at import time)
- No benchmarks (build time serves as proxy performance metric)
- No linting beyond Mathlib's standard set (`weak.linter.mathlibStandardSet`)

---

*Testing analysis: 2026-03-17*
