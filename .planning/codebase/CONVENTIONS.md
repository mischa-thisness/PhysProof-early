# Coding Conventions

**Analysis Date:** 2026-04-04

## File Header Convention

Every `.lean` file in `PhysProof/` follows a strict header structure:

1. **`@dashboard` YAML block** (required) -- metadata for the dashboard pipeline
2. **Module docstring** (required) -- Markdown body after the `---` separator in the dashboard block
3. **`REFERENCES` block** (required for non-trivial files) -- textbook/paper citations
4. **`set_option` pragmas** -- disable auto-implicit
5. **`noncomputable section`** -- if any definition uses classical reasoning
6. **`namespace PhysProof`** -- all code lives in this namespace

### Dashboard Block Format

```lean
/- @dashboard
id: bell_theorem
label: Bell's Theorem
phase: 9
difficulty: medium
blocks: nonlocal_realism, born_rule_from_bits
blockedBy: hilbert_qm
desc: Bell's inequality, CHSH, Tsirelson bound
relevance: ...
diffRationale: ...
ref: Bell (1964), Clauser-Horne-Shimony-Holt (1969)
url: https://en.wikipedia.org/wiki/Bell%27s_theorem
links:
  - Bell's theorem (Wikipedia) | https://en.wikipedia.org/wiki/Bell%27s_theorem | wiki
  - Bell 1964 | https://doi.org/10.1103/PhysicsPhysiqueFizika.1.195 | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-17
---
# Module Title

Module documentation in Markdown...

## Main definitions
- ...

## Main results
- ...

## Connection to Yang-Mills
- ...
-/
```

Every file (140/140) has a `@dashboard` block. The `sorry-scan.sh` parser reads these blocks for the dashboard pipeline. Required fields: `id`, `label`, `phase`, `desc`. Optional fields: `blocks`, `blockedBy`, `difficulty`, `relevance`, `diffRationale`, `ref`, `url`, `links`, `integrity`, `findings`, `contagion`, `auditDate`, `milestone`.

### References Block Format

```lean
/- REFERENCES
TEXTBOOK: Reed & Simon, Methods of Modern Mathematical Physics Vol. I, Academic Press 1972
  url: https://doi.org/10.1016/B978-0-12-585001-8.X5001-6
  "Ch. VIII: unbounded operators on Hilbert spaces"

PAPER: von Neumann 1930
  url: https://doi.org/10.1007/BF01782338
  "Foundation of unbounded operator theory in Hilbert spaces"
-/
```

78 out of 140 files have a `REFERENCES` block. Format: `TYPE: Author, Title\n  url: ...\n  "Description"`. Types: `TEXTBOOK`, `PAPER`, `SURVEY`.

### Experiment Annotation

Validation test files include `@experiment` YAML blocks that encode experimental measurements for the dashboard data page:

```lean
/- @experiment
- name: hensen2015
  display_name: "Hensen et al. 2015 (loophole-free Bell test)"
  lean_def: hensen2015
  value: 2.42
  uncertainty: 0.20
  unit: "dimensionless"
  theory_bound: "[0, 2*sqrt(2)]"
  theory_bound_name: "Tsirelson bound"
  pass: true
  reference: "Hensen et al., Nature 526, 682-686 (2015)"
  doi: "10.1038/nature15759"
  year: 2015
  lab: "TU Delft"
-/
```

## Naming Patterns

**Follow Mathlib conventions strictly.**

**Types/Structures:** `CamelCase`
- `UnboundedOperator`, `ProjectionValuedMeasure`, `LocalHiddenVariableModel`
- `ConfigurationSpace`, `BFInstruction`, `BFState`

**Definitions/Lemmas:** `camelCase` with dots for namespaced names
- `minkowskiMetric_symm`, `lorentzInner`, `chsh_inequality`
- `integralBounded`, `stepApprox_convergence`
- Use underscores to separate logical components: `bells_theorem`, `quantum_violates_chsh`

**Hypotheses:** `h`-prefix
- `hsa` (self-adjoint), `hm` (measurable), `hclosed` (closed)
- `hf_bdd` (f bounded), `hconv` (convergence), `hlo` (lower), `hhi` (higher)
- `ha0`, `hb1` for indexed bounds

**Variables:** Universe-polymorphic with `{H : Type*}`
- Hilbert spaces: `H` with `[NormedAddCommGroup H] [InnerProductSpace C H] [CompleteSpace H]`
- Operators: `T`, `S` for unbounded operators
- Functions: `f`, `g` for spectral functions

**Files:** `CamelCase.lean` matching the primary definition
- `BellTheorem.lean`, `SpectralMeasure.lean`, `GapCorrectnessComputation.lean`

**Directories:** `CamelCase` matching Lean module path
- `PhysProof/Analysis/UnboundedOperator/`, `PhysProof/Physics/QFT/Constructive/`

## Code Style

**Formatting:**
- No dedicated formatter (no Prettier/ormolu equivalent for Lean 4)
- 2-space indentation inside tactic blocks
- Align structure fields vertically
- Max line width: ~100 characters (soft guideline, not enforced)

**Linting:**
- 6 build-gated linters via `#lint only` in `PhysProof.lean`:
  - `vacuousDecl` (PhysProof custom): catches `True` conclusions, `exists True`, `True` fields
  - `sorryInDef` (PhysProof custom): catches sorry in def bodies (axiom contagion)
  - `barePropField` (PhysProof custom): catches bare `Prop` fields in structures
  - `impossibleInstance` (Batteries): uninferrable instance arguments
  - `synTaut` (Batteries): syntactic tautologies (`a = a`)
  - `checkUnivs` (Batteries): bad universe levels
- Full `#lint in PhysProof` runs 19 linters (informational: `dupNamespace`, `unusedArguments`, `docBlame`, `simpNF`, etc.)
- Suppress known exceptions with `@[nolint linterName]` at the definition site with a comment explaining why

**Build options (in `lakefile.toml`):**
```toml
autoImplicit = false
relaxedAutoImplicit = false
pp.unicode.fun = true
weak.linter.mathlibStandardSet = true
maxSynthPendingDepth = 3
maxHeartbeats = 500000
```

**Per-file pragmas:** Most files also set `set_option autoImplicit false` and `set_option relaxedAutoImplicit false` explicitly (73/140 files).

## Namespace Convention

All code lives in `namespace PhysProof`. Every file opens with `namespace PhysProof` and closes with `end PhysProof`. Nested namespaces follow the type:

```lean
namespace PhysProof
namespace UnboundedOperator
-- definitions and theorems for UnboundedOperator
end UnboundedOperator
end PhysProof
```

## Import Organization

**Order:**
1. Mathlib imports (specific modules, not blanket `import Mathlib` except for foundation files)
2. PhysProof internal imports
3. `Mathlib.Util.AssertNoSorry` (when guards are present)

**Examples of specific imports:**
```lean
import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Analysis.InnerProductSpace.Dual
import Mathlib.Topology.Algebra.Module.Basic
import Mathlib.Util.AssertNoSorry
```

Some foundation files (e.g., `Convention.lean`, `Units.lean`) use `import Mathlib` for convenience. Physics/analysis files prefer specific Mathlib imports.

**Path Aliases:** None. All imports are fully qualified.

## Section Organization

Use `/-! ## Part Name -/` or `/-! ### Subsection Name -/` as section dividers within files:

```lean
/-! ## Part I: Local Hidden Variable Models -/
-- definitions...

/-! ## Part II: The CHSH Inequality -/
-- theorems...

/-! ## Type checks -/
#check definition1
#check theorem1
```

## Noncomputable Sections

Files involving classical reasoning (most physics/analysis files) start with `noncomputable section` after the namespace. 31 out of 140 files use this pattern. This is required when definitions depend on `Classical.choice` (e.g., `Set.Icc`, measure-theoretic constructions).

## Sorry Documentation

**Rule: Typed `sorry` is a feature. NEVER fake a proof.**

When leaving a sorry, document it inline:

```lean
theorem stepApprox_convergence (...) := by
  sorry
  -- SORRY STATUS: Convergence of PVM step approximation for bounded f
  -- DIFFICULTY: Hard
  -- STRATEGY: See docstring above for 3 resolution paths.
  -- REFERENCE: Reed & Simon Vol. I, Thm VII.2
  -- DEPENDENCIES: cauchySeq_stepApprox (continuous case, proved)
```

The `.sorry-db` (JSON, auto-generated by `scripts/sorry-scan.sh`) tracks structured metadata: status, difficulty, strategy, attempts, blockedBy, blocks, reference, tags. Manual enrichment via `python3 scripts/attempt-log.py <name> --session N --strategy "..." --result fail --reason "..."`.

**Critical rules for sorrys:**
- NEVER weaken a type signature to `True` or `exists x, True`
- NEVER replace `sorry` with `trivial` on a vacuous statement
- NEVER claim sorry-free by weakening statements
- `sorry` is always the right answer when in doubt
- A `def foo : True := trivial` is fraud

## Nolint Suppression

Use `@[nolint linterName]` with a mandatory comment:

```lean
@[nolint vacuousDecl] -- Placeholder: actual conclusion needs VExpr.Closed predicate
theorem kernel_closed_under_reduction ...

@[nolint impossibleInstance] -- hn : 2 <= n not inferrable from return type; applied explicitly
instance : CompactSimpleLieGroup (SpecialUnitaryGroup (Fin n) C) ...

@[nolint synTaut] -- Syntactic tautology by design: determinism is by construction (rfl)
theorem rule110_deterministic ...
```

## Docstrings

Every public definition and theorem needs a docstring with physics context:

```lean
/-- An unbounded linear operator on a Hilbert space.

An unbounded operator T on a Hilbert space H consists of:
- A dense subspace D(T) <= H (the domain)
- A linear map T : D(T) -> H

Unlike bounded (continuous) operators, T is not defined on all of H
and is not required to be continuous. Examples from physics:
- Position operator: (x-hat psi)(x) = x psi(x)
- Momentum operator: (p-hat psi)(x) = -i hbar psi'(x)
- Hamiltonians: H = -Delta + V, domain depends on V -/
structure UnboundedOperator (H : Type*) ...
```

Docstrings should include:
- What the definition/theorem represents mathematically
- Physics context and examples
- Connection to Yang-Mills when relevant
- Usage examples for typeclasses

## Gemini Suggestions

External review suggestions from Gemini are preserved as comments:

```lean
-- gemini-suggest: Consider using a unified "domain-safe" composition helper...
-- STATUS: DEFERRED -- good idea but premature abstraction.
```

## Error Handling

**Lean 4 proofs don't have runtime errors.** The error handling convention is:
- Use `sorry` for unproved statements (tracked by sorry-db)
- Use `Option` return types for partial functions (e.g., BF parser)
- Use `noncomputable` for classical constructions
- Use `private` sparingly -- avoid on lemmas that may be needed cross-file

## Assert No Sorry Guards

Proved theorems get regression guards to prevent re-introduction of sorry:

```lean
-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry gapDetectorDirect_eq_hasGap
-- assert_no_sorry scanAndOutput_output  -- skip: transitive sorry (bitmap native_decide)
end PhysProof
-- ============================================================
```

Guards are auto-generated by `python3 scripts/generate-guards.py`. Skipped guards (commented out) are transitively poisoned by sorry'd definitions upstream, computed from `.contagion-db`.

## Variable Conventions

**Hilbert space variables (used across Analysis/):**
```lean
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace C H] [CompleteSpace H]
```

**Open scoped patterns:**
```lean
open scoped InnerProductSpace ComplexConjugate  -- for inner product notation
open MeasureTheory Set Function                 -- for measure theory
open Real InnerProductSpace                     -- for real analysis
```

## Structure Design

**Fields carry proofs, not bare Prop:**
```lean
-- GOOD: specific proposition
structure Measurement where
  uncertainty_nonneg : 0 <= uncertainty

-- BAD: bare Prop (caught by barePropField linter)
structure BadExample where
  smooth : Prop  -- should be: smooth : ContDiff R top f
```

**Design decisions documented inline:**
```lean
-- D-01: Use Q for all values (exact arithmetic, norm_num-friendly)
-- D-02: Citation metadata as structure fields (Lean file = database)
```

## Proof Patterns (Reusable)

1. **Monotone bounded to Cauchy:** If `a_n` monotone+bounded in R, then `a_n -> L` by `tendsto_atTop_ciSup`
2. **Sorry proof-irrelevance:** `integralBounded E f h1 = integralBounded E f h2 by rfl` -- sorry is canonical
3. **Structure extensionality via `mk.injEq`:** `funext + mk.injEq` lifts pointwise equality through nested structures
4. **Indicator truncation for dense domains:** Construct `x_n = E({|f|<=N})x in D`, show `x_n -> x`
5. **BF determinism for frame conditions:** Augment return type with companion property, derive from `bfMultiStep_terminal_eq`

## Private Lemma Convention

**Avoid `private` on lemmas that may be useful in other files.** Private lemmas have caused cross-file inaccessibility issues. If a lemma might be needed downstream, make it public. Use `private` only for truly internal helper lemmas within a single proof.

---

*Convention analysis: 2026-04-04*
