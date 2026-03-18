# Coding Conventions

**Analysis Date:** 2026-03-17

## Language and Project Settings

**Language:** Lean 4 (Mathlib v4.29.0-rc6)

**Global linter options** (set in `lakefile.toml`):
- `autoImplicit = false` — all variables must be explicitly introduced
- `relaxedAutoImplicit = false` — no implicit argument inference shortcuts
- `weak.linter.mathlibStandardSet = true` — Mathlib standard linting rules
- `maxHeartbeats = 500000` — raised for complex analysis proofs
- `maxSynthPendingDepth = 3`

These enforce strict, explicit code. Any implicit variables must be declared
via `variable` blocks or explicit `{curly}` / `[bracket]` arguments.

## File Header Convention

Every `.lean` file begins with a dashboard metadata block followed by an
extended module docstring, then imports, then code. The header format is:

```lean
/- @dashboard
id: module_id
label: Human Label
phase: N
difficulty: easy|medium|hard|very-hard
blocks: dep1, dep2
blockedBy: dep3
desc: One-line description
relevance: Why this module exists in the Yang-Mills chain
diffRationale: Difficulty justification. N sorrys remain.
ref: Primary reference
url: Wikipedia URL
links:
  - Link label | URL | type
---
# Module Title

Extended module description in Lean doc-comment style.

## Main definitions

* `PhysProof.SomeName` — description

## Key results

* `theorem_name` — what it proves

## Connection to Yang-Mills

How this module advances the mass gap formalization.
-/
```

The dashboard block is parsed by `scripts/sorry-scan.sh` and
`update-sorry.py` for the project dashboard at physproof.thisness.us.

## Naming Conventions (follow Mathlib exactly)

**Types and structures:** `UpperCamelCase`
```lean
structure UnboundedOperator ...
structure WightmanTheory ...
structure BFState ...
inductive BFInstruction ...
```

**Definitions and lemmas:** `camelCase` with dot-notation for namespacing
```lean
def UnboundedOperator.graph
def UnboundedOperator.IsClosed
theorem UnboundedOperator.IsSelfAdjoint.isClosed
```

**Propositions as definitions:** `IsCamelCase` (Mathlib-style predicate naming)
```lean
def UnboundedOperator.IsClosed
def UnboundedOperator.IsSymmetric
def UnboundedOperator.IsSelfAdjoint
def UnboundedOperator.IsEssSelfAdjoint
```

**Hypothesis arguments:** `h`-prefix, descriptive suffix
```lean
(hsa : T.IsSelfAdjoint)
(hm : 0 < m)
(hclosed : T.IsClosed)
(hclosable : T.IsClosable)
(hST : S ≤ T.domain)
```

**Universe-polymorphic variables:** `{H : Type*}` form (Mathlib convention)

**`abbrev` vs `def`:** Use `abbrev` for transparent type aliases that should
unfold automatically during unification, `def` for opaque definitions.
```lean
abbrev MinkowskiSpace := Fin 4 → ℝ
abbrev SchwartzSpace4 : Type := SchwartzMap (EuclideanSpace ℝ (Fin 4)) ℝ
abbrev BFConfig := List BFInstruction × BFState
abbrev LatticeSite (N : ℕ) := Fin 4 → Fin N
```

## Namespace Pattern

All code lives in `namespace PhysProof`. Sub-namespaces follow the primary
type being defined:

```lean
namespace PhysProof

namespace UnboundedOperator
-- definitions and theorems about UnboundedOperator
end UnboundedOperator

end PhysProof
```

Secondary `open` statements appear at file scope after imports, opening only
what is needed:
```lean
open scoped InnerProductSpace ComplexConjugate   -- Analysis files
open InnerProductSpace ComplexConjugate          -- Adjoint.lean
open MeasureTheory Set Function                  -- SpectralMeasure.lean
open MeasureTheory Filter Set                    -- Semigroup.lean
open Matrix                                      -- PoincareGroup.lean, MatrixLieGroup.lean
open Dimension                                   -- PhysicalConstants.lean
```

Scoped `open Classical in` is used locally when classical reasoning is needed
for a single definition, avoiding global pollution.

## Noncomputable Marking

**Rule:** Mark `noncomputable section` at the top of any file that depends
on `Classical.choice` (virtually all analysis files).

```lean
noncomputable section

namespace PhysProof
-- ... all definitions are implicitly noncomputable
end PhysProof
```

**Exception:** `ItFromBit/` files MUST remain computable (no
`noncomputable section`). This is the whole point of the Wheeler
"It from Bit" construction — the BF interpreter is actually executable.

Files without `noncomputable section`:
- `PhysProof/Foundations/ItFromBit/Brainfuck.lean`
- `PhysProof/Foundations/ItFromBit/Interpreter.lean`
- `PhysProof/Foundations/ItFromBit/TuringComplete.lean`
- `PhysProof/Foundations/ItFromBit/GapDetector.lean`
- `PhysProof/Foundations/ItFromBit/GapCorrectness.lean`
- `PhysProof/Foundations/ItFromBit/ItFromBit.lean`

These also set `set_option autoImplicit false` explicitly (it is set
globally in `lakefile.toml`, but the explicit local setting documents intent).

## Import Policy

**Mathlib-first:** Before writing any definition, search Mathlib for existing
infrastructure. Use `import Mathlib` as a nuclear option during development,
then narrow to specific imports for production.

**Import ordering** (top of file):
1. `import Mathlib` OR specific Mathlib imports
2. `import PhysProof.<Module>` — local dependencies

**Import narrowing:** Analysis files (e.g., `Adjoint.lean`) use targeted
imports. Files still under active development often use `import Mathlib`.

## Variable Declarations

Shared typeclass assumptions are declared via `variable` blocks at the top
of a section:
```lean
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
variable (T : UnboundedOperator H)
```

The standard Hilbert space variable block appears in almost every analysis
file. Use implicit braces `{H : Type*}` for types, square brackets for
typeclass instances.

## Documentation Standards

**Every public definition needs a docstring** (`/-- ... -/` style). The
docstring template:

```lean
/-- Short one-line summary.

Extended explanation of what the definition captures and why it is
the right definition. For physics concepts, include:
- The mathematical definition
- The physics interpretation
- Any subtle distinctions from related concepts

## Physics context
[Why this matters physically]

## Mathematical properties
[Key formal properties] -/
def ...
```

**Inline comments in proofs** explain non-obvious steps. Use `-- Step N:` to
number major proof phases. Use `-- Key step:` to flag the crucial insight.

**`WARNING:` prefix** used for counterintuitive distinctions:
```lean
-- WARNING: Symmetric does NOT imply self-adjoint for unbounded operators.
```

**TODO comments** for intentional placeholders:
```lean
smooth : True := trivial -- TODO: replace with actual smoothness condition
```

## Sorry Documentation

Every `sorry` must have a structured comment immediately after:

```lean
theorem foo ... := by
  sorry
  -- SORRY STATUS: Known theorem, not yet formalised
  -- DIFFICULTY: Hard (estimated 500-800 lines)
  -- STRATEGY: Use spectral theorem + Bochner integral for forward direction,
  --           strong derivative + graph closure for reverse direction
  -- REFERENCE: Reed & Simon, Methods of Modern Mathematical Physics, Vol. I, Thm VIII.7
  -- DEPENDENCIES: SpectralTheorem.lean must be complete first
  -- ESTIMATED EFFORT: 2-4 weeks for experienced Lean4 developer
```

The fields SORRY STATUS, DIFFICULTY, STRATEGY, REFERENCE, DEPENDENCIES are
all required for any non-trivial sorry. The sorry scanner in
`scripts/sorry-scan.sh` groups sorrys by parent declaration.

## Attribute Usage

**`@[simp]`:** Used extensively in `Units.lean` for the `Dimension` type —
component accessor lemmas are registered as simp lemmas so that `ext <;>
simp` can prove equality of dimensions automatically.
```lean
@[simp] theorem Dimension.add_length (a b : Dimension) : (a + b).length = a.length + b.length := rfl
```

**`@[ext]`:** Used on `Dimension.ext` to register the extensionality tactic:
```lean
@[ext] theorem Dimension.ext {a b : Dimension} (...) : a = b := by cases a; cases b; simp_all
```

**`private`:** Used for auxiliary lemmas not in the public API, especially
intermediate steps in long proofs:
```lean
private lemma lorentz_col0_sq ...
private def plv ...       -- helper for parser roundtrip proof
private theorem plv_char ...
```

## Proof Style

**Tactic mode preferred** for theorems with non-trivial proofs.

**Term mode** used for short equational proofs and definitions.

**Proof structure for long proofs:** Comment each major phase:
```lean
  -- Step 1: Show the domains are equal as sets
  have hdom_set : (S.domain : Set H) = (T.domain : Set H) := by ...
  -- Step 2: Lift to Submodule equality
  have hdom : S.domain = T.domain := SetLike.ext' hdom_set
  -- Step 3: Destructure and use domain equality
```

**Common tactic patterns observed:**
- `ext ⟨x, hx⟩` — extensionality with immediate destructuring
- `simp only [...]` — explicit simp, never bare `simp` in final proofs
- `exact?` / `apply?` — used for discovery, results then inlined
- `omega` — arithmetic on `Nat` / `Int`
- `nlinarith` — nonlinear arithmetic (e.g., Lorentz matrix identity proofs)
- `native_decide` — used in ItFromBit roundtrip proofs for character-level facts
- `linear_combination` — for goals of the form `a = b` provable by linear
  combination of hypotheses
- `termination_by cs => cs.length` with `decreasing_by all_goals omega` —
  well-founded recursion pattern used in `parseLoop`

**`calc` blocks** used for multi-step equational reasoning:
```lean
calc Λ.transpose * minkowskiMetric
    = Λ.transpose * minkowskiMetric * Λ * Λ⁻¹ := by ...
  _ = minkowskiMetric * Λ⁻¹ := by rw [hm]
```

## Inner Product Convention

Mathlib's inner product is **linear in the first argument** for real scalars,
and **conjugate-linear in the first argument** for complex:
`@inner ℂ H _ x y` is conjugate-linear in `x`, linear in `y`.

Physics bra-ket uses the opposite convention. Always use Mathlib's convention
in code; document with a comment when physics convention is referenced.

## Error Handling

Lean 4 / Mathlib is a proof assistant: there is no runtime error handling.
"Error handling" means:

- **Total functions**: Fuel-bounded BF interpreter returns `Option`, not a
  partial function. Pattern: `none` for halted/error, `some result` for success.
- **Obligatory hypotheses**: Functions that can fail take a proof of
  non-failure as an argument (e.g., `adjoint (hclosable : T.IsClosable)`).
- **Subtype encoding**: Domain restrictions use subtype values
  `(x : T.domain)` rather than separate `h : x ∈ T.domain` arguments, so
  the typechecker enforces domain membership.

## Formatting Observations

- 2-space indentation throughout
- Lines kept under ~100 characters where practical
- Multi-line function signatures: one argument per line, aligned with opening paren
- Structure field docstrings use `/-- ... -/` inside the `where` block

---

*Convention analysis: 2026-03-17*
