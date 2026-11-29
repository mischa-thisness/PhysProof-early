---
name: road001_calculus_constructed
description: "s902 — the bounded Borel functional calculus is CONSTRUCTED in-house (pvmBorelOp), a unital *-homomorphism, pure kernel; both refuted PVM axioms closed from both sides; road-001 4/9 -> 6/12"
metadata:
  node_type: memory
  type: project
---

**s902.** `pvmBorelOp E f : H →L[ℂ] H` for every bounded measurable `f`, in
`PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean`. Defining property
`⟪x, (∫ f dE) y⟫ = ∫ f dμ_{x,y}`. Pure kernel; `stepApprox` appears nowhere in
it; neither refuted axiom is in its closure. ~92 declarations, 13 commits.

**What it has:** the indicator law `∫1_S dE = E S` (by construction), unitality,
`*`-linearity in the symbol, `(∫f dE)* = ∫conj f dE`, self-adjointness on real
symbols, positivity on nonnegative ones, commutation with every spectral
projection, general multiplicativity, `‖∫f dE‖ ≤ ‖f‖_∞` sharp, bounded
convergence (weak), and `∫ f d(δ_θ) = f(θ)·I` as an independent value check.

**Both refuted axioms closed from both sides**, each stated in the *same*
vocabulary as its refutation (that is why `pvmBorelOpB` exists — see
[[replacement_table_is_prose]]):
- `weighted_stepFun_L2_convergence`: `integralBounded_not_indicatorCalculus`
  (fails the defining law at the Dirac PVM on 1/3) vs
  `pvmBorelOpB_isIndicatorCalculus` (holds for every `E`).
- `integralBounded_indicatorBdd_tendsto_axiom`: `dyadic_reading_refuted` (s804)
  vs `pvmBorelOp_indicatorBdd_tendsto_axiom_form`.

**The technique that carried it**, worth reusing: `offDiagIntegral_self` makes
the diagonal `⟪x,Tx⟫` an honest integral against `μ_x`, and over ℂ a diagonal
identity IS an operator identity (`inner_map_self_eq_zero`, no symmetry needed).
So the repeated question is *can I write this statement with the same vector in
both slots?* — `E(S) T` cannot, `E(S) T E(S)` can. Separately: Mathlib
integrates only positive measures, so **unsign the identity** before integrating
(`scalarPVMMeasure_hexagon`, six positive terms).

**One approximation in the whole thing**, at the very end of multiplicativity,
on symbols only — `SimpleFunc.approxOn` + weak convergence. Never on operators,
never in a definition. Most of that unit's length was witness plumbing;
`pvmBorelOp_congr'` (bound-witness independence by proof irrelevance) is what
makes it survivable.

**The UNBOUNDED calculus is also built** (same session, same file): `symTrunc`,
`cauchySeq_pvmBorelOp_symTrunc` (truncations converge where `∫‖f‖²dμ_x < ∞` —
this is where multiplicativity was the prerequisite, since an *inequality* for
`‖Tx‖` does not make a sequence Cauchy), `pvmUnbDomain` as a **submodule** (via
`μ_{x+y} ≤ 2(μ_x+μ_y)`), `pvmUnbOp` linear on it, `pvmUnbOp_eq_pvmBorelOp` (it
EXTENDS the bounded one — for bounded `f` the truncation sequence is eventually
*constant*), `inner_pvmUnbOp_self` (Born rule), `pvmUnbOp_symmetric` (symmetric,
**not** self-adjoint — the adjoint-domain half is not proved and the docstring
says so), `pvmUnbDomain_dense`, and `pvmUnbOperator` as a first-class
`UnboundedOperator`.

**`PVMRepresentsBorel`** (SpectralTheorem.lean) is the migration target, with
`pvmRepresentsBorel_self` as its model. **Run this control** — it is the s901
finding in two lines: `assert_pure_kernel PhysProof.PVMRepresents` FAILS naming
both refuted axioms; `PVMRepresentsBorel` passes. A `def : Prop` carrying refuted
axioms contaminates every theorem quantifying over it through a binder.

**`pvmBorelOp_eq_integralBoundedContinuous`** (s902) closes `U3a-2`: the
reconstruction and the axiom-free continuous calculus are the SAME operator on
bounded continuous symbols (weak limit = strong limit along the step symbols, via
`pvmBorelOp_stepSymbol` — `stepApprox` IS the reconstruction at the step symbol).
**Corollary, one `.trans` away and deliberately not instantiated** (it would be a
permanent carrier): `pvmBorelOp = integralBounded` on CONTINUOUS symbols, so the
old construction produced the right values there.

**Road-001 state:** 7/12 landed. Census 48 carriers = **43 actionable** + 5
artifacts, headline 12 (was 49/13) — six dead contaminated declarations deleted.
**No consumer is migrated.**

**Zero-consumer sweeps: see `META/zero-consumer-carrier-census-s902.md` and
`prop-2026-09-01-003`.** 15 actionable carriers have no code uses, and FOUR are
terminal Clay-road results (`stones_theorem_forward`, the two
`spectralGenerator` theorems + companions) — see [[check_the_other_axis]]. Open: `U3a-2-continuous-bridge` (agree with
`integralBoundedContinuous` on continuous symbols — needs the stepApprox→Bochner
link), `U3a-replace-def` (the pointing, overlaps U3b), `U3b` (a PURE migration
now: all five headline carriers have equal-strength replacements, but ALL FIVE
HAVE LIVE CONSUMERS so there are no free deletions), `U4`'s remaining half (move
the six StonesTheorem sites + the SpectralTheorem uniqueness site onto
`PVMRepresentsBorel`, which means re-proving them). Then `U5`/`U6`.

**Also still open and named:** whether `pvmBorelOp` agrees with `integralBounded`
on the symbols the Yang-Mills road actually integrates. The refutation was about
the METHOD; no instrument is pointed at the values.

Related: [[sibling_module_before_pricing]], [[road002_statement_corrected]],
[[integralbounded_is_the_defect]], [[refuted_axiom_has_no_bucket]].
