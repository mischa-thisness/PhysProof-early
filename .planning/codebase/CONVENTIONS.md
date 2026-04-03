# Coding Conventions

**Analysis Date:** 2026-04-03

## Naming Patterns

**Files:**
- PascalCase for Lean module files: `SpectralMeasure.lean`, `BellTheorem.lean`, `WickRotation.lean`
- Module paths mirror directory hierarchy: `PhysProof/Analysis/UnboundedOperator/Basic.lean` maps to `PhysProof.Analysis.UnboundedOperator.Basic`
- Related files grouped in subdirectories by topic: `UnboundedOperator/{Basic,Adjoint,Spectrum,SpectralMeasure,SpectralTheorem,StonesTheorem,Semigroup}.lean`

**Types and Structures:**
- CamelCase: `UnboundedOperator`, `OrthogonalProjection`, `WickRotation`, `LocalHiddenVariableModel`
- Typeclasses and structures share the same CamelCase convention
- Compound adjectives in type names: `CompactSimpleLieGroup`, `OperatorValuedDistribution`

**Definitions and Lemmas:**
- camelCase with dot namespacing: `UnboundedOperator.graph`, `OrthogonalProjection.apply_apply`
- Predicate names use `Is` prefix: `IsClosed`, `IsClosable`, `IsSymmetric`, `IsSelfAdjoint`, `IsCore`, `IsExtensionOf`
- Theorem names follow Mathlib snake_case: `spectrum_real`, `chsh_inequality`, `hellinger_toeplitz`
- Private helpers: `private def`, `private theorem` with descriptive names

**Hypotheses:**
- `h`-prefix for proof hypotheses: `(hsa : T.IsSelfAdjoint)`, `(hm : 0 < m)`, `(hclosed : T.IsClosed)`
- Descriptive suffixes: `hb0`, `ha1`, `hPx`, `hdom`, `hST`
- Bound variables: `(a b : ℕ)`, `(l : model.Lam)`, `(x y : H)`

**Variables:**
- Universe-polymorphic Hilbert spaces: `variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]`
- Use `Type*` for universe polymorphism, not concrete universe levels
- Implicit variables with `{}`, explicit with `()`

## Code Style

**Formatting:**
- No project-level formatter enforced (Lean4 does not have a canonical formatter)
- `autoImplicit = false` and `relaxedAutoImplicit = false` in `lakefile.toml` globally
- Per-file `set_option autoImplicit false` and `set_option relaxedAutoImplicit false` used in files that predate the global setting or need explicit control
- Line width: informal ~100 character target, no hard enforcement
- Indentation: 2 spaces for proof blocks, consistent with Mathlib

**Linting:**
- `weak.linter.mathlibStandardSet = true` in `lakefile.toml` enables Mathlib syntax linters at build time
- Custom compile-time linter in `PhysProof/Linter.lean`:
  - `vacuousDecl` (enabled by default): flags `True` conclusions, `exists x, True`, `True` structure fields
  - `sorryInDef` (opt-in): flags `sorry` in definition bodies (axiom contagion risk)
  - `barePropField` (opt-in): flags bare `Prop` structure fields
- Suppress with `@[nolint vacuousDecl]` for known exceptions (currently ~30 files use this)
- Mathlib env_linters run via `make lint` / `#lint in PhysProof`: simpNF, unusedArguments, dupNamespace, checkUnivs, synTaut, impossibleInstance, docBlame, etc.

**Global Settings (`lakefile.toml`):**
```toml
pp.unicode.fun = true
autoImplicit = false
relaxedAutoImplicit = false
weak.linter.mathlibStandardSet = true
maxSynthPendingDepth = 3
maxHeartbeats = 500000
```

**Local Option Overrides:**
- Use `set_option maxHeartbeats 800000 in` (scoped to single declaration) for complex proofs
- Used extensively in `PhysProof/Algebra/LieGroup/CompactSimple.lean` (heartbeats up to 6400000 for matrix computations)
- `set_option maxRecDepth 4096` only when deeply nested recursion is unavoidable

## File Structure Convention

Every `.lean` file follows this structure:

1. **`@dashboard` YAML header** (in block comment `/-  ... -/`):
   - Required fields: `id`, `label`, `phase` (0-10), `difficulty` (trivial/easy/medium/hard/very-hard), `desc`
   - Recommended: `blocks`, `blockedBy`, `ref`, `url`, `links`
   - Separated from body by `---`
   - Body contains: title, description, `## Main definitions`, `## Main results`, `## Connection to Yang-Mills`

2. **REFERENCES block** (in block comment `/-  ... -/`):
   ```lean
   /- REFERENCES
   TEXTBOOK: Reed & Simon, Methods of Modern Mathematical Physics Vol. I, Academic Press 1972
     url: https://doi.org/10.1016/B978-0-12-585001-8.X5001-6
     "Ch. VIII: unbounded operators on Hilbert spaces"

   PAPER: Osterwalder & Schrader, Comm. Math. Phys. 31 (1973)
     url: https://doi.org/10.1007/BF01645738
     "OS axioms for Euclidean field theory"
   -/
   ```

3. **Imports** (narrowed from Mathlib where possible; `import Mathlib` is allowed but flagged by `make imports`):
   ```lean
   import PhysProof.Analysis.UnboundedOperator.Basic
   import Mathlib.Analysis.InnerProductSpace.Dual
   import Mathlib.Util.AssertNoSorry
   ```

4. **`noncomputable section`** for files depending on analysis (ℝ, ℂ, integrals)

5. **`namespace PhysProof`** (all code lives in this namespace)

6. **Section headers** using `/-! ## N. Section Name -/`

7. **Definitions and theorems** with docstrings

8. **`assert_no_sorry` guards** at the end of the file for proved declarations

9. **`end PhysProof`** namespace closer

## Import Organization

**Order:**
1. Internal PhysProof imports (alphabetical)
2. Mathlib-specific imports (alphabetical by module path)
3. `Mathlib.Util.AssertNoSorry` (always last among imports, always present)

**Path Aliases:**
- No path aliases used; all imports use full module paths
- `import Mathlib` is a "nuclear option" for debugging — 42 files currently use it and should be narrowed

**Key Pattern:**
```lean
import PhysProof.Analysis.UnboundedOperator.Spectrum
import Mathlib.MeasureTheory.Measure.MeasureSpace
import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Topology.Algebra.Module.Basic
import Mathlib.Util.AssertNoSorry
```

## Docstring Convention

**Every public definition needs a docstring** using `/-- ... -/`:

```lean
/-- The spectral gap (mass gap) of a self-adjoint operator T.

Given a self-adjoint operator T with spectral measure E, the spectral gap
is the infimum of the positive spectrum:
  Δ = inf {λ > 0 : λ ∈ σ(T)}

## Physics context
- Δ > 0 means the theory has massive particles (mass ≥ Δ)
- Δ = 0 means the theory has massless excitations

## Mathematical properties
- For bounded self-adjoint operators, the gap can be computed from the spectrum
- For unbounded operators, we use the spectral measure to define it -/
noncomputable def spectralGap ...
```

**Pattern for structure docstrings:** Explain each field, include physics motivation, cite references.

**Section headers:** Use `/-! ## Section Name -/` to break files into logical sections:
```lean
/-! ## Part I: Local Hidden Variable Models -/
/-! ## 1. Instruction Set -/
```

**`gemini-suggest` comments:** External review suggestions tracked inline with status:
```lean
-- gemini-suggest: <suggestion text>
-- STATUS: DEFERRED — <rationale for deferral>
```

## Sorry Documentation

**Every sorry MUST have a documentation block** directly below it (or nearby):

```lean
theorem stones_theorem ... := by
  sorry
  -- SORRY STATUS: Known theorem, not yet formalized
  -- DIFFICULTY: Hard (estimated 500-800 lines)
  -- STRATEGY: Use spectral theorem + Bochner integral for forward direction,
  --           strong derivative + graph closure for reverse direction
  -- REFERENCE: Reed & Simon, Methods of Modern Mathematical Physics, Vol. I, Thm VIII.7
  -- DEPENDENCIES: SpectralTheorem.lean must be complete first
  -- ESTIMATED EFFORT: 2-4 weeks for experienced Lean4 developer
```

**Required fields:**
- `SORRY STATUS:` (always)
- `DIFFICULTY:` (always)

**Recommended fields:**
- `STRATEGY:` (how to prove it)
- `REFERENCE:` (textbook/paper citation)
- `DEPENDENCIES:` (what must be done first)
- `ESTIMATED EFFORT:` (time estimate)

**Statement bug documentation** (when the sorry is on a wrong statement):
```lean
  -- SORRY STATUS: STATEMENT BUG — bound is unprovable as stated
  -- DIFFICULTY: N/A (statement needs correction)
  -- ANALYSIS (session 141): The RHS 4C²(‖E_m x‖² - ‖E_n x‖²) = 4C²‖annulus‖² only
  --   measures the annular (outer) contribution. But the difference T_m x - T_n x
  --   decomposes into: ...
```

**Special statuses:**
- `SORRY STATUS: N/A (this is a Prop definition, no proof needed)` for definitional props
- `SORRY STATUS: STATEMENT BUG — <description>` for incorrect statements
- `SORRY STATUS: Mathlib blocker — requires <missing infrastructure>` for upstream gaps

## Error Handling

**Patterns:**
- No exceptions — Lean4 proofs are total. Partial functions return `Option` or require proof of preconditions
- Use `by_cases` for case splits on decidable propositions
- Fuel-bounded computation: `BFInterpreter` uses `(fuel : ℕ)` to guarantee termination
- Sorry as honest failure marker: never fake a proof, always leave `sorry` with documentation

**Noncomputable Discipline:**
- Mark definitions `noncomputable` proactively for anything depending on `Classical.choice`, ℝ, ℂ, limits, integrals
- Layer 1 (Computation) files in `Foundations/ItFromBit/` MUST remain computable — 0 `noncomputable` allowed
- Layer 2 (Information Bridge) files SHOULD prefer constructive definitions
- Layer 3 (Physics/Analysis) files are expected to be noncomputable
- Enforced by `scripts/noncomputable-audit.py`

## Assert-No-Sorry Guards

Proved declarations receive regression guards at the end of the file:

```lean
-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
-- ============================================================
assert_no_sorry canonicalSymplecticForm_nondegenerate
assert_no_sorry legendreTransform_involutive
assert_no_sorry hamilton_eulerLagrange_equiv
-- ============================================================
```

- Auto-generated by `scripts/generate-guards.py` from `.sorry-db` status=done entries
- Requires `import Mathlib.Util.AssertNoSorry`
- Guards are auto-skipped for declarations transitively poisoned by sorry'd definitions (computed from `.contagion-db`)
- Build fails if a guarded declaration regresses to sorry

## @dashboard YAML Header

Every `.lean` file has a `@dashboard` YAML block as the first element. This feeds the live dashboard at physproof.thisness.us.

```lean
/- @dashboard
id: spectral_measure
label: Spectral Measures
phase: 1
difficulty: very-hard
blocks: pvm_bridge
blockedBy: spectrum
desc: Projection-valued measures for self-adjoint operators
relevance: The spectral measure E of the Hamiltonian H defines quantum measurement...
diffRationale: Mathlib has no projection-valued measure infrastructure...
ref: Reed & Simon Vol. I, Ch. VII
url: https://en.wikipedia.org/wiki/Projection-valued_measure
links:
  - Spectral theorem (Wikipedia) | https://en.wikipedia.org/wiki/Spectral_theorem | wiki
  - Reed & Simon Vol. I | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | source
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-17
---
# Module Title

Module documentation (markdown) follows the --- separator.
-/
```

**Required fields:** `id` (snake_case), `label`, `phase` (0-10), `difficulty` (trivial/easy/medium/hard/very-hard), `desc`
**Validated by:** `scripts/dashboard-yaml-lint.sh`

## Module Documentation Pattern

After the `@dashboard` header, modules follow this standard layout:

```lean
---
# Human-Readable Title

Description paragraph explaining the physics and mathematics.

## Main definitions

* `PhysProof.TypeName` -- description
* `PhysProof.TypeName.method` -- description

## Main results

* `theorem_name` -- statement in words

## Connection to Yang-Mills

Why this module matters for the mass gap problem.
-/
```

## @audit Tags

Inline audit findings use `-- @audit` tags parsed by `scripts/audit-scan.sh`:

```lean
-- @audit type:vacuous-existential severity:HIGH
-- @audit type:sorryd-instance severity:CRITICAL
```

Valid types: `vacuous-existential`, `vacuous-conjunction`, `true-placeholder`, `true-return-type`, `sorryd-type`, `sorryd-prop`, `sorryd-instance`, `poisoned-morphism`, `missing-sorry-doc`, `incomplete-sorry-doc`, `incomplete-condition`, `proved-trivial`, `axiom-trace`, `done-vacuous`

Valid severities: `CRITICAL`, `HIGH`, `MEDIUM`, `WEAK`, `LOW`

## Proof Style

**Tactic mode preferred** for non-trivial proofs:
```lean
theorem correlation_bound ... := by
  unfold LocalHiddenVariableModel.correlation
  calc ‖∫ l, ...‖
      ≤ ∫ l, ‖...‖ ∂model.mu := norm_integral_le_integral_norm _
    _ ≤ ... := by apply integral_mono_of_nonneg ...
```

**Term mode** for simple constructions:
```lean
instance : CoeFun (UnboundedOperator H) (fun T => T.domain → H) :=
  ⟨fun T => T.toFun⟩
```

**`calc` blocks** for chain-of-inequalities proofs (common in analysis):
```lean
calc ‖P.toClm x‖ * ‖P.toClm x‖
    = RCLike.re (@inner ℂ H _ (P.toClm x) (P.toClm x)) := by rw [inner_self_eq_norm_mul_norm]
  _ ≤ ‖x‖ * ‖P.toClm x‖ := norm_inner_le_norm x (P.toClm x)
```

**Proof discovery:** Use `exact?`, `apply?`, and search `.lake/packages/mathlib/` with grep before writing custom lemmas. Mathlib-first principle.

**Inline `#check` verification** after key definitions:
```lean
#check @UnboundedOperator.IsSymmetric
#check @UnboundedOperator.IsSelfAdjoint
```

**Inline `#eval` tests** for computable code:
```lean
#eval hasGap [0, 5, 6]   -- expected: true
#eval runBF "+++[.-]"     -- expected: some [3, 2, 1]
```

## Validation Files

Physics predictions are validated against experimental data using files in `PhysProof/Validation/`:
- Each test file imports the relevant theory module and experimental data
- `Measurement` structure encodes value +/- uncertainty with citation
- Generic lemmas like `violates_lhv_of_lower_gt_two` provide reusable proof patterns
- `norm_num` discharges concrete numerical bounds

---

*Convention analysis: 2026-04-03*
