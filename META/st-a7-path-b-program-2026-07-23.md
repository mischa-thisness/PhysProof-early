# ST-A7 path-(b) program — banked s728 (2026-07-23)

Recon: one read-only agent, full consumer-tree trace of
`weighted_stepFun_L2_convergence` (PVMIntegration.lean:1898). This bank
follows the s726 rot rule: **every claim below is a floor, not a target —
re-verify file:line anchors by declaration name at land time** (five files
in this tree changed in s726-s727 alone).

## The finding that reshapes the wall

Statement-level contagion is the dominant mechanism: `integralBounded` is
the DEFINITIONAL root (its body calls `stepApprox_convergence` → the
axiom), so no theorem re-proof can shed the axiom while its type names
`integralBounded`/`integralUnbounded`/`Represents`. Only two moves work:
body-swaps of defs whose symbols are continuous-only, and PARALLEL defs +
restated consumers. Additionally: `integralBounded_indicatorBdd_tendsto_axiom`
(the second PVM axiom) statement-names `integralBounded`, so the density
leg carries BOTH axioms — and the clamp route's replacement density drops
both.

## Stage 1 — the one-swap (half-session, single file)

`spectralUnitaryOp` (StonesTheorem.lean:752-754): definitional consumer,
symbols exclusively continuous (`expFun t`), name appears in NO other file.
Swap body `integralBounded (expFun t) …` → `integralBoundedContinuous
(expFun t) (expFun_bdd t) (expFun_continuous t)`; add `expFun_continuous`
(~5 LOC; proof exists inline as `hexpFun_cont` at :1032). Re-point five
proofs to existing axiom-free continuous twins (pinned in
PVMIntegrationAxiomAudit.lean:79-92): `_one` (PVMIntegration:2937),
`_comp` (:3316 — both factors continuous here), `_adjoint` (:3764),
`_tendsto_stepApprox` (:2853). `strong_continuity` needs hypothesis
plumbing only. ~100-150 LOC + ~7 `assert_not_axiom` certificate lines.
Payoff: the Stone unitary-group half U(t) sheds the axiom. Caveats: the
generator half (`spectralGenerator_extends`, `stones_theorem`) still
statement-inherits via `Represents` — untouched by this swap;
`spectralUnitaryGroup_map_add`'s `congr 1` step must be redone (function-
argument congruence; continuity proofs are Props, same trick works).

## Stage 0 — three small axiom-free API lemmas (prerequisites for Stage 2)

The continuous namespace lacks: (1) `norm_integralBoundedContinuous_le`
(~40-60 LOC via `_eq_pvmIntegralOp` + `norm_pvmIntegralMap_le`, both
axiom-free); (2) positivity `0 ≤ Re⟪x, (∫g dE)x⟫` for real g ≥ 0
(~60-120 LOC via `integralBoundedContinuous_tendsto_stepApprox` + the
diagonal step identity); (3) the windowed uniform bound
`‖(∫clamp_n dE)(E([−N,N))x)‖ ≤ (N+1)·‖E([−N,N))x‖` uniformly in n —
requires EXTRACTING the window-localization machinery living only inside
the private proof `cauchySeq_stepApprox_fixed` (PVMIntegration ~1428-1652),
~150-250 LOC. Extraction is a prerequisite, not free.

## Stage 2 — the clamp unbounded calculus (the big prize)

`clampId N := t ↦ ((max (−N) (min N t) : ℝ) : ℂ)` — bounded by N,
CONTINUOUS (so the axiom-free `integralBoundedContinuous` applies),
exactly id on [−N,N], composition-idempotent ladder. Build ADDITIVE
(never redefine): `integralUnboundedContinuous` + `RepresentsC` +
restated BK witness. What breaks vs truncFun and the replacements:
- Exact Pythagoras (`conj_truncFun_mul_eq`) fails for clamps
  (`clamp_n·clamp_m ≠ clamp_n²` on |t|>n). SURVIVES AS INEQUALITY:
  `Re⟪T_n x, T_m x⟫ ≥ ‖T_n x‖²` (pointwise `clamp_n·clamp_m ≥ clamp_n²
  ≥ 0`) ⇒ `‖T_m x − T_n x‖² ≤ a_m − a_n`, monotone bounded ⇒ Cauchy.
  Needs Stage-0 positivity.
- indicatorBdd density leg dies (`_comp` needs both factors continuous).
  REPLACEMENT: window projections directly — `tendsto_proj_Ico_to_id`
  (sorry-free, asserted at PVMIntegration:4412) + Stage-0 windowed bound.
  This replacement is what drops the SECOND axiom too.
- Survives verbatim: `integralLinearMap` limit algebra, the s726
  characterization lemmas (by construction), the mass-gap predicate.
- The diagonal bridge re-proof SIMPLIFIES: clampId is globally continuous
  → `integralBoundedContinuous_diagPVM` (DiagonalFunctionalCalculus:498,
  axiom-free) applies directly; no ±N intCast workaround needed.

## Stage 3 — RepresentsC + BK witness restatement + certificates

`RepresentsC` over `integralUnboundedContinuous idℂ`… wait — idℂ is
unbounded-continuous; the clamp calculus covers it. Restate
`diagPVM_represents_diagOpMax` and the BK witness on `RepresentsC`;
`assert_not_axiom` pins. Deliberately DO NOT assert the agreement theorem
`integralUnboundedContinuous = integralUnbounded` (it would re-import the
axiom via the statement — the `integralBoundedContinuous_eq_integralBounded`
precedent, audit file lines 48-51). Old `Represents` keeps its axioms and
its consumers (uniqueness chain: resolventFun × tfc products are NOT
separable; `borelFunctionalCalculus` is measurable BY DESIGN and stays —
that is ST-A7 path (a)'s honest residual).

## Endgame

After Stages 0-3: `berryKeatingOperator_exists_diagonal`'s closure =
kernel set + `nelson_analytic_vector_ess_self_adjoint_axiom` ONLY.
Estimate: ~800-1200 LOC, 2-4 sessions (Stage 0+1 fit one session; the
s725 lesson says price the KIND: Stage 1 is interface-shaped, Stages 0/2
are mathematical).

## Non-goals (named, not smuggled)

General measurable f is NOT rescued by any clamp — `borelFunctionalCalculus`
keeps the axiom until path (a) (dyadic-martingale averaging) lands.
`spectral_theorem` (SpectralTheorem:2648) is an axiom-front; only its
statement-inheritance is in play here.

## Stage-3 surface inventory (appended s731, from the Stage-2 builder's report)

**Now exists**: `clampedIntegralUnbounded` (statement names nothing
measurable — RepresentsC will be statement-clean of both axioms);
`mem_clampDomain_iff` + `clampedIntegralUnbounded_apply_eq_of_tendsto`
(the two lemmas the s726 Represents proof consumed); `clampId_of_abs_le`;
diagonal evaluation tool-complete via the axiom-free
`integralBoundedContinuous_diagPVM` (DiagonalFunctionalCalculus:498) with
`clampId N / N / norm_clampId_le N / clampId_continuous N` slotting
directly (witness defeq `clampId_bdd N`); NO ±N intCast workaround needed.

**Stage 3 proper**: (1) `RepresentsC` def (sibling of
`SpectralMeasure.Represents`, restated over `clampedIntegralUnbounded`);
(2) diagonal domain equality `maxDomain = clampDomain` (s726 proof
transfers; clamp exact per coordinate once N ≥ ⌈|lam k|⌉); (3) value
agreement via s717 `tendsto_mulLp_norm_zero` (deficit symbol eventually
zero per coordinate); (4) BK witness restatement + dual pins (use
`assert_not_axiom_matching` for the private axiom); (5) do NOT state
agreement with the measurable calculus (re-imports both axioms).

Kill-pattern note (s731): three background-shell kills, zero foreground;
run lifecycle steps FOREGROUND (each fits 600s), background only for
worktree agents (4/4 completed).

## PROGRAM COMPLETE (s732, same day as banked)

All four stages landed s729-s732. Machine-checked endgame:
`#print axioms diagonalBKSpectralMeasure_representsC` = kernel set +
`nelson_analytic_vector_ess_self_adjoint_axiom` ONLY. Residual: the
`BerryKeatingOperator.represents` structure field (prop-2026-07-23-002,
Mischa's decision) + path (a) for the general measurable case (named
non-goal). This bank is now historical record.
