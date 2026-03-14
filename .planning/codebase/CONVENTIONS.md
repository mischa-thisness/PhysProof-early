# Coding Conventions

**Analysis Date:** 2026-03-14

## Naming Patterns

**Files:**
- Lean source files use CamelCase: `Basic.lean`, `SpectralMeasure.lean`, `HilbertSpaceQM.lean`
- Directory names use CamelCase matching Lean module paths: `UnboundedOperator/`, `FiberBundle/`, `LieGroup/`
- Shell scripts use kebab-case: `sorry-scan.sh`, `lean-oracle.sh`, `push-dashboard.sh`
- Python scripts use kebab-case: `next-target.py`, `update-sorry.py`, `bridge-journals.py`
- The root import file matches the project name: `PhysProof.lean`

**Lean Types and Structures:**
- CamelCase for types, structures, and classes: `UnboundedOperator`, `WightmanTheory`, `CompactSimpleLieGroup`
- Nested namespaces mirror the directory hierarchy: `PhysProof.UnboundedOperator.IsClosed`
- Abbreviations use CamelCase: `SchwartzSpace4`, `MinkowskiSpace`, `SpacetimeIndex`

**Lean Definitions and Lemmas:**
- Follow Mathlib convention: dot-separated camelCase within namespaces
- Definitions: `UnboundedOperator.graph`, `UnboundedOperator.shiftByScalar`, `yangMillsFieldContent`
- Theorems: `spectrum_real`, `resolvent_identity`, `minkowskiMetric_symm`, `hellinger_toeplitz`
- Boolean predicates as `Is`-prefixed: `IsClosed`, `IsSymmetric`, `IsSelfAdjoint`, `IsClosable`
- Extension predicates: `IsExtensionOf`, `IsCore`

**Hypothesis Variables:**
- Prefix with `h`: `hsa : T.IsSelfAdjoint`, `hm : 0 < m`, `hclosed : T.IsClosed`
- Domain/membership variables: `hmem`, `hy_mem`, `hy_dom`
- Closability hypothesis: `hclosable : T.IsClosable`

**Universe-Polymorphic Variables:**
- Use `{H : Type*}` with `[NormedAddCommGroup H] [InnerProductSpace C H] [CompleteSpace H]`
- Always explicit (project uses `autoImplicit = false`)

## Code Style

**Formatting:**
- No external formatter (Lean 4 does not have a standard `prettier`-equivalent)
- Indentation: 2 spaces (Lean standard)
- Line width: no hard limit; prefer readable breaks at logical boundaries
- Section separators use ASCII box-drawing with equal signs:
  ```lean
  -- ============================================================
  -- Section Name
  -- ============================================================
  ```

**Linting:**
- Lean compiler is the linter; `lake build` must succeed with zero errors
- `sorry` warnings are expected and tracked separately via `scripts/sorry-scan.sh`
- `lakefile.toml` enforces:
  - `autoImplicit = false` -- every variable must be explicitly declared
  - `relaxedAutoImplicit = false`
  - `pp.unicode.fun = true` -- pretty-prints `fun a => b` as `fun a ↦ b`
  - `weak.linter.mathlibStandardSet = true` -- enables Mathlib-compatible linting

**Noncomputable:**
- Mark definitions `noncomputable` proactively; nearly everything in analysis requires it
- Use `noncomputable section` at file level when most definitions need it
- Example from `PhysProof/Analysis/UnboundedOperator/Basic.lean`:
  ```lean
  noncomputable section
  namespace PhysProof
  ```

## Import Organization

**Order:**
1. Copyright header (when present):
   ```lean
   /-
   Copyright (c) 2026 PhysProof Contributors. All rights reserved.
   Released under Apache 2.0 license as described in the file LICENSE.
   Authors: PhysProof Contributors
   -/
   ```
2. Specific Mathlib imports (preferred for files under active iteration):
   ```lean
   import Mathlib.Analysis.InnerProductSpace.Basic
   import Mathlib.Analysis.InnerProductSpace.Dual
   import Mathlib.Topology.Algebra.Module.Basic
   ```
3. Or catch-all `import Mathlib` (acceptable for skeleton files, slower ~60s):
   ```lean
   import Mathlib
   ```
4. PhysProof internal imports:
   ```lean
   import PhysProof.Analysis.UnboundedOperator.Basic
   import PhysProof.Foundations.Convention
   ```

**Path Aliases:**
- No aliases. All imports use full module paths matching the directory structure.

**Guideline:** Use specific Mathlib imports for files you iterate on frequently. Use `import Mathlib` as a catch-all for skeleton files where speed is not critical.

## Error Handling

**Lean-Specific Patterns:**
- Errors at compile time are blocking: file must typecheck
- Use `sorry` for unproven goals with structured documentation (see Sorry Documentation below)
- Use `trivial` as a placeholder for trivially-true propositions (e.g., `Prop := True`)
- Never leave an unintentional `sorry`; every one must have a `-- SORRY STATUS:` comment

## Documentation

**Module-Level Docstrings:**
- Every file begins with a `/-! ... -/` module docstring after imports
- Structure follows Mathlib convention:
  ```lean
  /-!
  # Module Title

  Description of what this file formalises.

  ## Main definitions

  * `Namespace.Definition` -- short description
  * `Namespace.OtherDef` -- short description

  ## Key results

  * `theorem_name` -- one-line summary

  ## Physics context

  [Optional: explain why this matters physically]

  ## Sorry status

  [Summary of what is and isn't proved]

  ## References

  * Author, *Title*, Chapter/Section
  -/
  ```

**Definition Docstrings:**
- Every public definition gets a `/-- ... -/` docstring
- Include: mathematical description, physics context, implementation notes
- Example from `PhysProof/Analysis/UnboundedOperator/Adjoint.lean`:
  ```lean
  /-- An unbounded operator T is self-adjoint if T = T*, meaning both
  D(T) = D(T*) and Tx = T*x for all x in D(T).

  Self-adjointness is strictly stronger than symmetry for unbounded operators.
  It is the correct hypothesis for:
  - The spectral theorem
  - Stone's theorem (generation of unitary groups)
  - Functional calculus

  **Implementation note:** This definition uses the raw `adjointDomain`
  characterization rather than the `adjoint` function... -/
  ```

**Sorry Documentation:**
- Every `sorry` must have a structured comment block immediately after:
  ```lean
  theorem stones_theorem ... := by
    sorry
    -- SORRY STATUS: Known theorem, not yet formalized
    -- DIFFICULTY: Hard (estimated 500-800 lines)
    -- STRATEGY: Use spectral theorem + Bochner integral for forward direction
    -- REFERENCE: Reed & Simon, Methods of Modern Mathematical Physics, Vol. I, Thm VIII.7
    -- DEPENDENCIES: SpectralTheorem.lean must be complete first
    -- ESTIMATED EFFORT: 2-4 weeks for experienced Lean4 developer
  ```
- Required fields: `SORRY STATUS`, `DIFFICULTY`
- Optional fields: `STRATEGY`, `REFERENCE`, `DEPENDENCIES`, `ESTIMATED EFFORT`
- Difficulty scale: `trivial`, `easy`, `medium`, `hard`, `very-hard`

**Inline Comments:**
- Use `-- ` for single-line code comments explaining proof steps
- Use section separators (`-- ====`) to divide major logical blocks within a file
- Use `-- TODO:` for known future work within a proof
- Convention notes at end of files use bare `/-` block comments (not docstrings)

## Function/Definition Design

**Structure Definitions:**
- Use Lean 4 `structure` with field docstrings:
  ```lean
  structure UnboundedOperator (H : Type*) [...] where
    /-- The domain of the operator -/
    domain : Submodule C H
    /-- The domain is dense in H -/
    domain_dense : Dense (domain : Set H)
    /-- The operator as a linear map -/
    toFun : domain ->L[C] H
  ```
- Include `deriving` when useful: `deriving DecidableEq, Repr`

**Coercion Instances:**
- Define `CoeFun` instances for operator-like structures:
  ```lean
  instance : CoeFun (UnboundedOperator H) (fun T => T.domain -> H) :=
    {fun T => T.toFun}
  ```

**Abbreviations vs. Definitions:**
- Use `abbrev` for transparent type aliases: `abbrev MinkowskiSpace := Fin 4 -> R`
- Use `def` for types with distinct identity: `def SpecialUnitaryGroup (n : N) : Type := ...`

**Proof Style:**
- Tactic proofs preferred over term proofs for non-trivial results
- Common tactic patterns:
  - `simp [...]` with explicit lemma lists
  - `ext` for extensionality
  - `fin_cases` for finite index brute-force computation
  - `positivity`, `norm_num`, `nlinarith` for numerical goals
  - `obtain ... := ...` for destructuring existentials
  - `exact` over `rw` when defeq suffices (handles coercion mismatches better)
  - `filter_upwards with n` instead of deprecated `Filter.eventually_of_forall`

## Module Design

**Exports:**
- The root file `PhysProof.lean` imports all modules explicitly
- No barrel files; each module is imported individually where needed
- Modules open specific namespaces with `open scoped` for notation:
  ```lean
  open scoped InnerProductSpace ComplexConjugate
  ```

**Namespace Organization:**
- Top-level namespace: `PhysProof`
- Sub-namespaces for major types: `UnboundedOperator`, `SpecialUnitaryGroup`
- All definitions live within the `PhysProof` namespace
- Use `_root_.` to escape namespace shadowing (e.g., `_root_.IsClosed` for topological closedness vs. graph closedness)

## Git Conventions

**Commit Messages:**
- Conventional commits format: `type(scope): description`
- Types used: `feat`, `fix`, `refactor`, `chore`, `docs`
- Session commits: `session NNN: summary of what was proved/changed`
- Examples from recent history:
  ```
  feat: dashboard live activity, SourceHut commit replay, logo v2
  session 013: 9 MatrixLieGroup sorrys eliminated
  fix: dashboard sr.ht link, detailed README for SourceHut mirror
  refactor: fix Lean architecture issues from deep analysis
  ```

**Branching:**
- Work happens on `main` branch directly
- Claude Code worktrees created automatically under `.claude/worktrees/`

**Session Workflow:**
- Start: `make session` or `bash scripts/start-session.sh`
- End: `make end` or `bash scripts/end-session.sh "message"`
- End-session script handles: sorry scan, CLAUDE.md update, journal bridging, git commit/push, dashboard sync, SourceHut sync

**Journal Entries:**
- Stored in `JOURNAL/session-NNN.md`
- Format:
  ```markdown
  # Session NNN -- YYYY-MM-DD

  ## Goal
  ## What I proved
  ## What I learned
  ## Files modified
  ## Sorry status changes
  ## Next session should
  ```

## Mathlib Compatibility

**Principle:** Mathlib-first. Search Mathlib before defining anything. Use the same naming conventions and code style as Mathlib.

**Key Rules:**
- Never redefine something Mathlib already has
- Use Mathlib's inner product convention (conjugate-linear in first argument)
- Use Mathlib's `@simp` lemmas for simp set extensions
- Follow Mathlib's `ext` pattern for extensionality lemmas
- Use `@[ext]` attribute on structure extensionality theorems

---

*Convention analysis: 2026-03-14*
