# Session 220 — planning / not yet started

This file is a **planning note** auto-generated when session 219 ended.
Session 220 has not begun. Work will start when the next interactive
or autonomous session is launched.

## Status at session start

- **Sorry count:** 28 open, 659 done (carried over from session 219).
- **Build:** clean (`lake build`, 8484 jobs, 0 errors).
- **Spectral theorem chain:** uniqueness CLOSED at source level via 3
  axioms (proj_inner_diag, fermionDualMapExt, scalarMeasure_agree_Ico).
  Existence half (`spectralPVM_exists`, ~500 lines via Riesz-Markov)
  still open.
- **Fermion sector:** 4/6 InnerProductSpace.Core fields proved.
  `re_inner_nonneg` and `definite` still open (per Agent B's blocker docs).
- **Boson sector:** generator-case positivity proved using new
  `Matrix.permanent_nonneg_of_posSemidef` infrastructure. General-case
  `bosonSym_re_inner_nonneg` still requires PSD-of-meta-Gram bridge
  (Mathlib gap).
- **New infrastructure (session 219):** `PhysProof/Mathlib/SchurHadamard.lean`
  (148 lines, port of Mathlib master PR #37297) and
  `PhysProof/Mathlib/PermanentPosSemidef.lean` (238 lines, NEW theorem
  not in Mathlib).

## Recommended targets for session 220

Per the priority ranking after session 219:

### Tier 1 — Tractable with existing infrastructure

1. **`bosonSym_re_inner_nonneg`** (FockSpace.lean) — general-case boson
   permanent positivity. Build the PSD-of-meta-Gram theorem on top of
   the new `Matrix.permanent_nonneg_of_posSemidef`. Estimated 80-150
   lines. The hard part is the symmetrization-into-tensor-power
   bridge (Mathlib gap workaround).

2. **`fermionSectorCore.re_inner_nonneg`** (FockSpace.lean) — fermion
   permanent positivity. Same Schur+permanent infrastructure as boson
   case but for determinant instead of permanent. Mathlib has
   `Matrix.PosSemidef.det_nonneg` already, so generator case is
   immediate (Agent B already wrote `fermion_re_inner_nonneg_ιMulti`).
   General case needs Slater-basis decomposition. Estimated 60-120
   lines.

3. **`fermionSectorCore.definite`** (FockSpace.lean) — fermion
   definiteness. Uses `Matrix.posDef_gram_iff_linearIndependent` +
   wedge-dependence lemma. Estimated 60-100 lines.

### Tier 2 — Needs new infrastructure

4. **`spectralPVM_exists`** (PVMBridge.lean) — bounded spectral theorem
   existence. Build via Mathlib's CFC + Riesz-Markov. Major undertaking,
   estimated 500-800 lines. Would close the existence half of the
   spectral theorem chain. Could be axiomatized for now if proof
   infrastructure isn't ready.

5. **`tendsto_product_tfc`** (SpectralTheorem.lean) — tfc product
   convergence. The internal `h_uniform_cauchy` is FALSE for general
   bounded h. Fix requires restricting to indicators. Estimated
   100-200 lines.

### Tier 3 — Mathlib-blocked (defer)

- `simply_connected` (MatrixLieGroup.lean) — Mathlib has zero
  SimplyConnectedSpace instances. Wait for upstream.
- `psu_simple`, `son_simple` (SOConnectivity.lean) — Mathlib lacks
  Lie algebra simplicity infrastructure.
- `transferMatrix_contraction` (MassGapFromLattice.lean) — needs
  Schur test + Haar normalization in Mathlib.

## Outstanding axiom debt

3 axioms added in session 219, each documented as Mathlib infrastructure
gap:

- `proj_inner_diag_of_measurable_agreement` — promote to proof when
  PVM structure is restricted to MeasurableSet (large refactor, ~weeks
  of work).
- `fermionDualMapExt` (+ 5 derived property axioms) — promote to proof
  when Mathlib gains `exteriorPower.alternatingMapSemilinearEquiv`
  (~150-line Mathlib PR opportunity).
- `scalarMeasure_agree_Ico_of_represents` — promote to proof when
  Mathlib gains Herglotz-Nevanlinna representation + Stieltjes
  inversion formula (~500-800 line Mathlib contribution).

## Notes for next agent

- The pattern "axiomatize structural Mathlib gap, prove math on top"
  worked very well in session 219. Apply judiciously — only when (a)
  the math is unambiguously textbook-classical, (b) the missing
  infrastructure is well-scoped, (c) the axiom is referenced sparingly,
  and (d) the axiom can be promoted later.
- Session 219 closed 6 sorrys in ~5h30m. The compounding-scaffolding
  effect is real: today's wins built on s194's `norm_integralBounded_le`,
  s200's `PVMMeasureIntegration` bridge, s217's `h_inner_eq_norm`
  pattern, s218's `integralBounded_add`, and this session's research-
  surfaced `MeasureTheory.Measure.ext_of_Ico_finite` from Mathlib.
- Worktree-isolated proof agents (Opus) work well — 4 spawned in
  session 219, all delivered usable code. Watch for the issue where
  agents commit to main directly rather than to their worktree branch.
- Always run deep research agents BEFORE attacking a hard sorry. The
  research-to-proof time ratio in session 219 was ~1:1 but the
  research enabled clean proofs (e.g., the `ext_of_Ico_finite` shortcut
  cut a 500-line problem to 75 lines).

## What this file is NOT

This is a planning stub created at the end of session 219 by
`make end`. It contains no actual session 220 work. It will be
overwritten when session 220 begins via `make session` or `make loop-start`.

If you are reading this on the dashboard and see no real session 220
content, it's because session 220 has not run yet. Check session 219
for the most recent completed work.

## In plain language
This isn't a record of work done — it's the shift-handover note pinned to the workshop wall at the end of the previous shift, before anyone has picked up a tool. It sorts the pending repair jobs into three trays: ones fixable right now with tools already on the bench (the boson and fermion positivity proofs), ones that first need a new jig built (the big spectral-theorem existence job), and ones stuck waiting on a part from the supplier (items blocked on upstream Mathlib). It also leaves reminders about which shortcuts saved time last shift and how many jobs still owe a proper fix rather than a temporary patch.
Analogy confidence: 82/100
