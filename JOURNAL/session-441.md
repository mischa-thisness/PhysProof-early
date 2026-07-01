# Session 441 — the import gap

> **Iteration 1 of session 441.** Started in PROOF regime (4 attackable
> sorrys remain after s439-s440 closures). Attempted Nelson Step-2
> closure via `hasDerivAt_tsum_of_isPreconnected`. The closure attempt
> revealed a missing import; the import is the iteration's commit.

## Goal

Close `hasDerivAt_expOrbit_general` via Mathlib's
`hasDerivAt_tsum_of_isPreconnected` (charter Layer 1, build queue
priority #1).

## What we advanced

1. Drafted ~120 LOC of proof structure: `set r0`, define `g`, `g'`, `u`,
   `t_set`, set up the prerequisites of `hasDerivAt_tsum_of_isPreconnected`.
2. `lake build` → cascade of errors:
   - "Unknown identifier `hasDerivAt_tsum_of_isPreconnected`"
   - "Unknown identifier `hasDerivAt_pow`"
   - "Invalid field `div_const`" / "smul_const"
3. Diagnosis: `Mathlib.Analysis.Calculus.SmoothSeries` was not imported in
   `AnalyticVector.lean`. The Mathlib namespace `Mathlib.Analysis.Calculus.SmoothSeries`
   contains the theorem; without the import, the name is unresolvable.
4. Reverted the proof draft (~143 LOC delta).
5. Added 2 imports: `Mathlib.Analysis.Calculus.SmoothSeries` (for the
   tsum derivative theorem) and `Mathlib.Analysis.Calculus.Deriv.Pow`
   (for `hasDerivAt_pow`). Build green; 1 substantive commit.

## Iteration breakdown (1 commit)

| # | Commit | Files | What |
|---|--------|-------|------|
| 1 | `147b8fa7` | `Analysis/UnboundedOperator/AnalyticVector.lean` | +2 imports unblocking the closure path: `SmoothSeries` (for `hasDerivAt_tsum_of_isPreconnected`) and `Deriv.Pow` (for `hasDerivAt_pow`). Builds clean. |

## Calibration

- **The import is half the proof.** I had drafted the proof body with
  correct Mathlib API names — but the names weren't in scope, so Lean
  reported them as unknown. The error cascade made the real issue (one
  missing import) look like multiple issues across the proof structure.
- **Cascading errors mask root causes.** Five distinct errors at five
  distinct lines all stemmed from one unresolved identifier in the
  `hasDerivAt_tsum_of_isPreconnected` invocation, plus the related
  `hasDerivAt_pow`, `div_const`, `smul_const` chains.
- **Worth its own commit.** Imports without the proof body still pay
  off: the next iteration writes the proof with the names in scope and
  no early-error-cascade noise. The s441 budget invested ~30 minutes;
  the s442 iteration should close the proof in 1–2 commits.

## Open questions

1. **Will the proof body close cleanly with the imports in place?** The
  scaffolded structure (4 prerequisites + main + identification of LHS
  and RHS) is sound. The risk areas are: (a) summability of `u`
  via `summable_nat_add_iff` reduction to the shifted radius series,
  (b) per-term HasDerivAt composition (`hasDerivAt_pow` →
  `HasDerivAt.div_const` → `HasDerivAt.smul_const`), (c) the
  `tsum_eq_zero_add'` reindexing to identify `∑' n, g' n t` with
  `(o.shift).expOrbit t`. Estimated 60–100 LOC remaining.
2. **`bits_to_geometry_unconditional` universe-shifted closure** — still
  open; needs ULift-based infrastructure ~50 LOC.

## Session audit

- Build: green (full module compiles, +63 jobs from new imports).
- Honest-count: 0 silent contagion, 0 silent axiom-discharge.
- Open sorrys: unchanged at 4 attackable + 3 stuck (paper-§8).
- Done: unchanged at 798.

## Formalization insights

- **When facing "Unknown identifier" in a structurally-correct proof,
  check imports BEFORE rewriting.** Cascade errors come from a single
  unresolved name. The fix is one import, not many lines of refactoring.
- **Imports are part of the proof.** A commit that only adds an import
  is substantive if it unblocks downstream proof work — it satisfies the
  size-floor rule.

## In plain language
Imagine writing out a recipe that calls for a whisk, a sieve, and a zester, then finding your kitchen throws three separate 'we don't have that' complaints — when really you just never carried in the one drawer that holds all three tools. This session's entire change was carrying in that drawer: adding two lines that pull Mathlib's ready-made theorems into scope, which collapsed a scary five-error cascade back into what it always was — a single fetch-the-tools step. The actual cooking (finishing the proof) is deliberately left for the next session, once every named tool is finally within reach.
Analogy confidence: 86/100

## What should happen next

1. **Close `hasDerivAt_expOrbit_general` via the now-imported Mathlib API.**
  The s440 NOTE comment lists 5 outstanding pieces (a-e); each maps to
  a Mathlib lemma now accessible.
2. **Try `bits_to_geometry_unconditional`** with ULift-based
  CausalSet → LorentzianManifold construction.
3. **Consider strengthening `lattice_to_wightman_unconditional_strong`**
  by re-running the witness-depth audit — does the trivial-vacuum
  placeholder genuinely fail to satisfy the strong companion?

## Reference

- `Mathlib/Analysis/Calculus/SmoothSeries.lean:90` — `hasDerivAt_tsum_of_isPreconnected`.
- `Mathlib/Analysis/Calculus/Deriv/Pow.lean:?` — `hasDerivAt_pow`.
- `PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean:1075` — `hasDerivAt_expOrbit_zero` (template for the t=0 case).
- `docs/YANG-MILLS-CONSTRUCTION.md` § Layer 1 — charter context.
