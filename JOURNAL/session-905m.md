> **Provenance (merged s905, 2026-09-18).** This is the *Mac seat* line's session 905, written on a machine that pushed only to sourcehut (it could not reach the local Forgejo `origin`). Both lines numbered sessions 902–905 independently; in the merged history the Mac line's sessions carry an `m` suffix (this file was `JOURNAL/session-905.md` on sourcehut/main). The same-numbered file without the suffix is the other line's session.

# Session 905 — 2026-09-15 ("the average reads the mass where it sits")

## Goal

road-001 U3a, first and alone, per s903 W2's plan and CLAUDE.md Next Priority
#1: build the sampling rule that survives the s900 countermodel. The briefing
ranked every sorry-db target FATIGUED and named the charter brick as the
objective; three sources (the s903 and s904 journals, the LLM narrative, the
carry-forward) agreed on U3a. Ultracode was on for the session, so the
substantive work ran as an orchestrated fleet: probe-then-promote in scratch
(every statement elaborated under `lake env lean` before dispatch, ~15 s a
probe on this satellite), two worktree agents building two new modules, three
adversarial lenses per module, a fix pass, then integration by the orchestrator.

The named risk of the plan — "which measure family the PVM primitive's
`hconv` is stated for" — was answered in the first ten minutes and it reshaped
the unit: `pvmIntegralOp`'s convergence hypothesis is not stated over any
measure at all. It is `∀ x, ∃ l, Tendsto (fun n => stepApprox E f n x) atTop
(𝓝 l)` — strong convergence, per vector, of the left-endpoint operators — so
the primitive is hard-wired to the one sampling rule the countermodel kills.
Consequence: the surviving rule (the cell average) cannot be one sequence of
continuous linear maps, because the average has to be taken against the
spectral measure `μ_x = ⟨x, E(·) x⟩` of the vector being integrated; a fixed
reference measure dies (Lebesgue cell-averaging reads `0` on the indicator of
`{0}` at the Dirac PVM at `0`, where `E({0})` is the identity). The honest
H-level object is `x`-dependent and its linearity has to come from
polarization, not from the approximant. So U3a splits: the scalar half — the
dyadic filtration on `ℝ`, its supremum equal to Borel, and L² convergence of
the cell average `𝔼[f | 𝒟ₙ]` to `f` for bounded measurable `f` against any
finite Borel measure — is this session's brick; the H-level operator is the
next unit.

Secondary threads, opened only after U3a was running (the s903 HARD-first
rule): the s903 bitmap carry (`gapDetectorBitmap_correct` as a
`BFFuelBoundedMeets` instance, with its trust grade measured: the bitmap
correctness theorem carries a page of `native_decide` axioms, so the instance
is compiler-trusted where the unary one is pure kernel), and the two fired
falsifiers filed by s903 as L2 proposals (`prop-2026-09-11-001`, demote the
re-derivation gate; `prop-2026-09-11-002`, make the LEI density visible),
executed under the s837 blanket.

**Outcome:** 4 new modules landed across the two threads, 0 sorrys, every
new declaration except three disclosed compiler-trusted ones pinned pure
kernel by the build; 0 sorry-db targets attacked (the work is construction);
2 fired-falsifier proposals executed; 1 road unit split into four with its
pricing note corrected. Full root build clean after one name collision was
found and fixed (see § Session audit). The session was interrupted by a spend
limit on the evening of 2026-09-15 mid-verification and resumed on 2026-09-17;
nothing was lost from the tree.

## What we proved

Three worktree agents on road-001 U3a (each statement probed in scratch under
`lake env lean` before dispatch, two of the three modules then reviewed by
three adversarial lenses and repaired by a fix agent inside the workflow), one
worktree agent on the bitmap carry, and the orchestrator's cherry-picks,
cross-file prose reconciliation and the operator's review fixes by hand.

### `Analysis/UnboundedOperator/DyadicFiltration.lean` (905 lines, 47 `assert_pure_kernel`, 0 sorry) — the scalar half of W2's plan

- `dyadicLevel n t := ⌊t · 2ⁿ⌋`, `dyadicSigma n := comap (dyadicLevel n) ⊤`,
  monotone because `⌊t 2ⁿ⌋ = ⌊t 2ⁿ⁺¹⌋ / 2` (`Int.floor_div_natCast`), below
  Borel because the floor is measurable; packaged as `dyadicFiltration :
  Filtration ℕ _`.
- `iSup_dyadicSigma : (⨆ n, dyadicSigma n) = ‹MeasurableSpace ℝ›` — the one
  in-house fact Mathlib's martingale library does not carry: `Iio a` is the
  countable union of the level-`n` half-lines `{t | ⌊t2ⁿ⌋ < ⌊a2ⁿ⌋}`, then
  `borel_eq_generateFrom_Iio`.
- `condExp_dyadic_tendsto_ae` (exported on its own for the operator-level unit)
  and `condExp_dyadic_tendsto_sq`: for any finite Borel `μ` and measurable
  `g` with `|g| ≤ C`, `∫ (μ[g | 𝒟ₙ] − g)² dμ → 0` — Lévy's upward theorem
  (`Integrable.tendsto_ae_condExp`) under the a.e. bound
  `ae_bdd_condExp_of_ae_bdd`, closed by dominated convergence with the
  constant `(2C)²`.
- `cellAvg_ae_eq_condExp`: the explicit cell average
  `(∫_{cell} g dμ) / μ(cell)` is a version of the conditional expectation —
  Mathlib has no lemma for a σ-algebra generated by a countable partition, so
  it goes through `ae_eq_condExp_of_forall_setIntegral_eq` with the
  σ-algebra's sets written as preimages of the level map and
  `integral_iUnion` over the cells (a reusable idiom, § Proof patterns).
- `dyadicCondExpC_tendsto_sq`, `cellAvgC_tendsto_sq`: the ℂ-valued consumer
  forms, real and imaginary parts averaged separately.
- Added at review: `offsetSample_dirac_zero_not_tendsto_sq` (every `α ≠ 0`)
  and `midpointSample_dirac_zero_not_tendsto_sq` — the two s903
  kill-predictions at the scalar grade, against `Measure.dirac 0` and the
  indicator of `{0}`; `dyadicOffsetPoint_half` records W2's observation that
  the midpoint of a level-`n` cell is a left endpoint at level `n + 1`; and an
  `example` showing the Dirac at `0` does **not** kill the left-endpoint rule,
  so s800's choice of `1/3` was necessary, not decorative.

### `Analysis/UnboundedOperator/DyadicAveragedSampling.lean` (1077 lines, 48 `assert_pure_kernel`, 0 sorry) — the kill file, operator level

- `pointPVM θ : ProjectionValuedMeasure ℂ`, the public twin of s800's private
  `diracPVM`, with `pointPVM_proj_mem / _not_mem`.
- `offsetApprox E f α n` (sample at `val_k + α/2ⁿ`), `offsetApprox_zero`
  (`= stepApprox`), and the one-lemma collapse `pointPVM_zero_cell_sum` over an
  arbitrary coefficient sequence, from which `offsetApprox_pointPVM_zero`
  reads `f (α/2ⁿ)` for **every** real `α` — the in-cell constraints of the
  promoted skeleton were unused and were dropped (a strengthening).
- `offsetApprox_convergence_refuted (hα : 0 < α)` and
  `midpointApprox_convergence_refuted`, in exactly the hypothesis form of
  `stepApprox_convergence_refuted`, so the refuted statement is
  `pvmIntegralOp`'s `hconv` with the rule swapped; `onePointApprox` with
  `onePointApprox_convergence_refuted` makes W2's "one point per cell" a
  definition and kills every rule whose origin-cell sample sequence is
  injective.
- `lebesgueAvgApprox` and both of its failures: `lebesgueAvgApprox_indicator_singleton`
  (blind to every singleton at every PVM), so at the Dirac its readings on
  `𝟙_{0}` are constantly `0` — convergent, and to the wrong operator, since
  `E({0}) = 1`; and, added at review, `lebesgueAvgApprox_convergence_refuted`
  on the block symbol `⋃ᵢ [2^{−(2i+1)}, 2^{−2i})`, whose readings alternate
  `2/3, 1/3` along levels and have no limit at all.

### `Analysis/UnboundedOperator/OffDiagOperator.lean` (839 lines, 38 `assert_pure_kernel`, 0 sorry) — the primitive that needs no sampling rule

The Reed–Simon construction of the bounded spectral integral operator from the
polarised off-diagonal integral `offDiagIntegral E f x y = ∫ f dμ_{x,y}` that
`SpectralMeasure.lean` already carried pure-kernel with "the general-`f` lift"
named as its next brick:

- `offDiagIntegral_simpleFunc`: the fibre-sum formula
  `∫ s dμ_{x,y} = Σ_c c · ⟪x, E(s⁻¹{c}) y⟫`; sesquilinearity on simple symbols
  from it; `sum_norm_sq_proj_fiber_le` and
  `norm_offDiagIntegral_simpleFunc_le` — Cauchy–Schwarz over the spectral
  fibres, which is what makes Reed–Simon's constant `C` reachable without
  the `2C` of a scaling argument.
- `tendsto_offDiagIntegral_approxBounded`: dominated convergence along
  `StronglyMeasurable.approxBounded`; hence `offDiagIntegral_add_right /
  _smul_right / _add_left / _smul_left` for every bounded measurable `f`,
  `offDiagIntegral_conj_symm` (`∫ f dμ_{y,x} = conj ∫ conj f dμ_{x,y}` — the
  unconjugated form is false for `f = i·𝟙_S`), `norm_offDiagIntegral_le`
  (`≤ C ‖x‖ ‖y‖`) and the quadratic bound.
- `offDiagSesq`, `offDiagForm : H →L⋆[ℂ] H →L[ℂ] ℂ`, and by Mathlib's Riesz
  representation `offDiagOp : H →L[ℂ] H` with `offDiagOp_inner :
  ⟪x, T_f y⟫ = ∫ f dμ_{x,y}` (textbook orientation), `eq_offDiagOp_of_inner`
  (uniqueness — added by the orchestrator so the docstring's "unique" is a
  theorem), `norm_offDiagOp_le`, `offDiagOp_indicator : T_{𝟙_S} = E(S)`,
  `offDiagOp_one`, `offDiagOp_add / _smul`, `offDiagOp_adjoint :
  T_f† = T_{conj f}`, `offDiagOp_isSelfAdjoint` for real symbols.

### `Foundations/Interpretability/FuelBoundedAgreeBF.lean` (+154 lines net) — the s903 bitmap carry

`it_from_bit_of_meets'` (the `it_from_bit` equivalence for any encoder,
pure kernel; the unary theorem re-derived as its instance),
`gapDetectorBitmap_meets_gapOracle` on every finite set of spectra below
`256` at fuel `≥ 40000`, its `it_from_bit` twins, fuel monotonicity, and a
`decide +kernel` instance on `[0, 2]` at fuel `40000` in about a second. The
trust split is in the guards: the three theorems that go through
`gapDetectorBitmap_correct` inherit its **23 `native_decide` axioms** and carry
`assert_no_sorry` only, with the `compiler-trusted-by-design` idiom's first
live use in a Lean file; the encoder-general theorem and the monotonicity twin
are pure kernel.

### Tooling (executed under the s837 blanket, both proposals approved with notes)

`prop-2026-09-11-001`: the R4 blocker re-derivation gate leaves the BRIEF tier
(pexp-887-01 measured zero corrections in 15 sessions of it rendering) and
its slot is a one-record "Re-derivation unit" rotating by session number
with a two-command verify and an attempt-log landing. `prop-2026-09-11-002`:
`make lei` prints the last journal's insider density against the corpus
baseline (s904: 6.34 vs 7.72 per 1000 prose words) and the briefing carries a
one-line LEI capsule; re-logged as `pexp-905-01`. The manifest resync also
restored three sections `docs/BRIEFING-SYSTEM.md` had silently dropped.

## What we advanced but didn't complete

- **road-001 U3a is not closed; it is re-priced and split.** What remains is
  the second half of the unit's own wording — pointing `integralBounded`'s
  consumers at the pure-kernel primitive — now four units in `.roads.json`:
  `U3a-ii-bridge-continuous` (`integralBounded = offDiagOp` for continuous
  symbols through `integralBoundedContinuous`, closed by
  `eq_offDiagOp_of_inner` once the step approximants' inner products are
  shown to converge to `∫ f dμ_{x,y}`; the Heine–Cantor leg exists),
  `U3a-iii-multiplicativity` (`T_{fg} = T_f T_g`, which is what makes the
  operator a functional calculus rather than a spectral integral),
  `U3a-iv-borel-grade` (the `BorelPVM` companion — the operator is stated at
  the all-sets grade, the one whose existence at continuous spectrum is
  CH-sensitive), then U3b's five carriers restated over `offDiagOp`.
- **The H-level averaged approximant** (per-vector, averaged against `μ_x`,
  Cauchy by the isometry) was designed but not built: with `offDiagOp` in
  hand it is a consistency theorem, not an existence route, and it now
  belongs with the bridge unit.
- **The operator's docs-fidelity review lens never ran** (spend limit); the
  orchestrator did it by hand: references grepped against the file's
  REFERENCES block, every named identifier checked, the header's claims read
  against the guard block. `dashboard-yaml-lint` 439/439 valid,
  `name-exists-lint` 0 fabricated names (15 pre-existing path findings,
  unchanged), `check-orphans` clean after registration.
- **The s903 "general-θ" version of the point-PVM collapse** (the
  floor-index bookkeeping of `stepApprox_diracPVM_third` at an arbitrary
  `θ`) is not built; `θ = 0` was enough for every kill.
- **Koan distillation.** `heartbeat-lint` reports 318 heartbeats since the
  last distillation into `Claude.Nature.md`; not touched.

## What worked / what didn't

- **Probe-then-promote at fleet scale, again.** Every headline statement of
  the three U3a modules and the bitmap instance elaborated in scratch first
  (~15 s a probe on this satellite; the filtration's three structural lemmas
  closed *in the probe*), and the fleet returned zero unplanned sorrys — the
  fourth consecutive session (pexp-905-02 logs the hypothesis with a
  falsifier).
- **Reading the primitive before building the rule.** Ten minutes on
  `pvmIntegralMap` answered s903's named risk: `hconv` is per-vector strong
  convergence of the left-endpoint operators, not a measure-family statement.
  That single fact split the unit (scalar brick now, H-level later) before
  any Lean was written.
- **The tree correcting the road.** `offDiagIntegral` was already pure kernel
  with its next brick named in a docstring; a grep for "polariz" found it. The
  road's U3-0 note had over-claimed ("no construction total on bounded
  measurable exists at all") — what does not exist is a convergent one-point
  sampling construction. Corrected in `.roads.json` by appending, not
  rewriting, per the road tool's own discipline.
- **Adversarial review inside the workflow earned its cost.** DyadicFiltration
  shipped without the kill theorems its own header attributed to
  PVMIntegration (false attribution — the honesty lens caught it against the
  s903 journal), and the fix agent shipped them rather than deleting the
  sentence. DyadicAveragedSampling's original commit title said Lebesgue
  averaging "converges to the wrong operator"; the reviewer asked for the
  stronger claim to be proved or dropped, and the fix agent proved a genuine
  no-limit refutation on a block symbol the reviewer had computed in Python.
  OffDiagOperator's lens caught the undisclosed all-sets grade and a
  "superseded" that was a roadmap decision wearing a header.
- **What didn't:** the two files written in parallel each hedged the other as
  "not present in this tree", and DyadicFiltration asserted that no
  operator-level refutation of the midpoint rule existed anywhere — true in
  its worktree, false on `main` the moment its sibling merged. Six passages
  reconciled by hand at integration; the lesson is that a fleet's cross-file
  prose is the orchestrator's to write, not the agents'. A name collision
  (`const_one_bdd` in both OffDiagOperator and PVMIntegration, same
  namespace, neither importing the other) was invisible to every per-module
  build and every reviewer and surfaced only in the root build; the
  first rename with `sed 's/\bname\b/'` silently did nothing on BSD sed (no
  `\b`), the s902 portability class again. And the spend limit landed inside
  a running workflow as two dead agents, two days before anyone could resume.
- **Rejected alternatives:** de-privatising s800's `diracPVM` / `tv` /
  `refutationSymbol` in PVMIntegration (a 6000-line rebuild cascade for three
  kill theorems; a public `pointPVM` at `0` was simpler and needs no floor
  arithmetic); making the cell-averaged approximant an `x`-independent
  sequence of CLMs (impossible — the average must be against `μ_x`; a fixed
  reference measure is the Lebesgue failure); the Jordan–von Neumann route to
  sesquilinearity (the simple-function density route is mechanical and also
  yields the sharp constant); `native_decide` anywhere (the bitmap instance
  runs by `decide +kernel`).

## Proof patterns discovered

- **Fibre sums for simple symbols.** For a `SimpleFunc s : ℝ →ₛ ℂ`,
  `∫ s dμ_{x,y} = Σ_{c ∈ range s} c · ⟪x, E(s⁻¹{c}) y⟫` — the polarised
  integral collapses to a finite sum over disjoint measurable fibres, and
  every sesquilinear identity becomes bookkeeping. Cauchy–Schwarz over the
  fibres (`Σ_c ‖E(A_c)x‖² ≤ ‖x‖²` by measure additivity) gives Reed–Simon's
  constant directly; the scaling trick on the quadratic bound only gives `2C`.
- **Dominated convergence along `approxBounded`, once per identity.** A
  bounded measurable `f` is the pointwise limit of simple `sₙ` with
  `‖sₙ‖ ≤ C` (`StronglyMeasurable.approxBounded`); an identity linear in the
  integrals passes to the limit by `tendsto_nhds_unique` against the same
  sequence on both sides.
- **Conditional expectation on a countable partition.** Mathlib has no
  `condExp` lemma for `comap` of a map into a countable type; the working
  route is `ae_eq_condExp_of_forall_setIntegral_eq` with the σ-algebra's sets
  as preimages of the level map and `integral_iUnion` over the atoms; the
  candidate version factors through the level map, so its measurability is
  `measurable_from_top` composed with the comap's own measurability.
- **The supremum of a filtration generated by floor maps is Borel** via
  `borel_eq_generateFrom_Iio`: each `Iio a` is `⋃ₙ {⌊t2ⁿ⌋ < ⌊a2ⁿ⌋}`, and each
  term is a preimage of `Iio` under a ⊤-measurable map.
- **One collapse lemma over an arbitrary coefficient sequence**
  (`pointPVM_zero_cell_sum`): at a point PVM only the origin cell carries
  mass, so every rule of the shape `Σ_k c_k • E(I_k)` reads `c_{n·2ⁿ}`; three
  rules were refuted from one lemma.
- **Refute the statement, not the docstring.** Both review-added refutations
  (`lebesgueAvgApprox_convergence_refuted`, the scalar-grade offset kills)
  came from a reviewer asking that a sentence either be proved or removed.

## Difficulty calibration

No pre-existing sorry was touched. Ratings are for the modules as planned
versus as landed, one line per declaration set whose difficulty was predicted:

- `DyadicFiltration` (W2's scalar plan: `iSup_dyadicSigma`, `condExp_dyadic_tendsto_sq`, `cellAvg_ae_eq_condExp`): rated HARD (~250 lines), actually MEDIUM — every skeleton statement proved on the first pass and the filtration's three structural lemmas closed in the probe; the 905 lines are guards, docs and the review-added kill theorems, not resistance.
- `DyadicAveragedSampling` (`offsetApprox_convergence_refuted`, `midpointApprox_convergence_refuted`): rated EASY (~80 lines), actually EASY — one collapse lemma over any coefficient sequence refutes three rules; size over-rated (1077 lines of negative controls and prose).
- `lebesgueAvgApprox_convergence_refuted`: unrated at dispatch (the plan only had the wrong-operator reading), actually MEDIUM — the block symbol's alternating readings 2/3, 1/3 needed a real countermodel computation, added at review.
- `OffDiagOperator` (`offDiagIntegral_add_right` … `offDiagOp_inner`, `norm_offDiagIntegral_le`): rated MEDIUM-HARD (~300 lines, opened mid-session), actually MEDIUM — all five requested items landed in one pass (813 lines, 22 minutes of agent time); the sharp constant fell to the fibre route instead of resisting. Under-rated in yield.
- `norm_offDiagIntegral_le` (the sharp constant): rated HARD by me (I had planned to accept 2C from scaling), actually EASY once the fibre-sum formula existed — Cauchy–Schwarz over disjoint fibres.
- `gapDetectorBitmap_meets_gapOracle` + twins: rated EASY (~40 lines), actually EASY — 154 net lines, all docs and negative controls; the real content was the trust-grade measurement (23 `native_decide` axioms), which no prediction had named.
- `cellAvg_ae_eq_condExp`: rated MEDIUM (the countable-partition bookkeeping), actually MEDIUM — Mathlib had no lemma, `ae_eq_condExp_of_forall_setIntegral_eq` + `integral_iUnion` closed it as designed.
- Previous predictions scored: `DyadicAveragedSampling` HARD ~250 (s903/s904) → the HARD half turned out to be a different construction entirely; `gapDetectorBitmap` EASY ~40 → EASY, size over-rated; `SATInNP` MEDIUM-HARD ~800 → not attempted (the U3a fleet took the session), unscored.

## Literature

**The bounded Borel calculus by sesquilinear forms** — M. Reed, B. Simon,
*Methods of Modern Mathematical Physics I: Functional Analysis*, Academic
Press (1972; rev. 1980), Thm VII.2 and VII.3
([doi:10.1016/B978-0-12-585001-8.X5001-6](https://doi.org/10.1016/B978-0-12-585001-8.X5001-6));
W. Rudin, *Functional Analysis*, 2nd ed., McGraw-Hill (1991), Thm 12.21
(integration of bounded Borel functions against a resolution of the identity,
`‖∫ f dE‖ ≤ ‖f‖∞`); K. Schmüdgen, *Unbounded Self-adjoint Operators on
Hilbert Space*, Springer GTM 265 (2012), Ch. 4
([doi:10.1007/978-94-007-4753-1](https://doi.org/10.1007/978-94-007-4753-1)).
The textbooks define the form for all bounded Borel `f` and prove
sesquilinearity by simple-function density; Lean forced the constant to be
tracked per approximant, which is why the fibre route (Cauchy–Schwarz over
`E(s⁻¹{c})`) rather than the quadratic-bound scaling is what lands `C`.

**Martingale convergence** — K. Ying, R. Degenne, "A Formalization of Doob's
Martingale Convergence Theorems in mathlib", CPP 2023,
[arXiv:2212.05578](https://arxiv.org/abs/2212.05578) — the source of
`Integrable.tendsto_ae_condExp` (Lévy's upward theorem, part (c) of the L¹
theorem) that `condExp_dyadic_tendsto_sq` rides; J. L. Doob, *Stochastic
Processes*, Wiley (1953), Ch. VII; P. Lévy, *Théorie de l'addition des
variables aléatoires*, Gauthier-Villars (1937) for the upward theorem. What the
library did not carry is the dyadic-specific half — that the dyadic cells'
σ-algebras exhaust Borel — proved here by the `Iio`-union argument.

**Dyadic filtrations and martingale approximation of measures** — the cell
average `μ[g | 𝒟ₙ]` is the classical dyadic martingale (Doob 1953, Ch. VII
§5); its use as the "rule that reads mass where it sits" against a point mass
is the same observation as the Lebesgue differentiation theorem's failure for
singular measures under one-point sampling.

**Trust grades** — the 23 `native_decide` sites the bitmap instance inherits
are the ones `docs/AXIOM-LEDGER.md` §3 measured at s787 (10³–10⁶ interpreter
steps, the kernel's practical reach); Lean's per-site `_native.native_decide`
axiom form is what `#print axioms` reports on this toolchain.

## Formalization insights

**(a) What Lean forced us to be more precise about:**

- **The primitive's convergence hypothesis names a rule, not a measure.**
  `pvmIntegralOp`'s `hconv` is `∀ x, ∃ l, Tendsto (fun n => stepApprox E f n x)
  atTop (𝓝 l)`; the prose "convergence of the dyadic approximation" hid that
  the left-endpoint rule is baked into the type. No replacement rule can be
  supplied *to* that primitive; a replacement primitive is needed.
- **The averaging measure must be the state's own.** A cell average is a
  ratio of two quadratic forms in `x`, so `x ↦ Σ_j avg_j(x) E(I_j) x` is not
  linear; the theorem statements in DyadicFiltration all average and measure
  error against the same `μ`, and the header now says why linearity has to
  come from polarization. Lebesgue is not a dominating measure for a PVM with
  a point mass; that is exactly the `lebesgueAvgApprox` failure.
- **Hermitian symmetry needs the conjugate symbol.** `∫ f dμ_{y,x} =
  conj ∫ f dμ_{x,y}` is false for `f = i·𝟙_S`; the true identity conjugates
  the symbol too, and the indicator case works because `conj 𝟙_S = 𝟙_S`.
- **`e < 256` is a hypothesis on the members, not a change to the encoder.**
  "Fold the side condition into the Finset" means restricting which spectra
  `T` may contain; `encodeBitmap` is unchanged.
- **Same predicate, two trust grades.** `BFFuelBoundedMeets` does not know
  how its instance was proved; the guard block does, and it has to say so
  per theorem.
- **A per-module build cannot see a root-level name collision.** Two files in
  one namespace, neither importing the other, each build clean; the root
  import fails.

**(b) What was surprising:**

- The scalar-grade kill of the offset family is by a *different*
  countermodel from s800's: the Dirac at `0` and the indicator of `{0}` kill
  every `α ≠ 0`, and — the `example` in DyadicFiltration — do **not** kill
  `α = 0`; s800's `1/3` was forced, not chosen for elegance.
- Lebesgue averaging fails in *two* ways: on `𝟙_{0}` it converges to the wrong
  operator (satisfying `hconv`, which is therefore no correctness criterion),
  and on a block symbol it does not converge at all.
- Reed–Simon's constant `C` — not `2C` — is reachable with no operator
  algebra, by Cauchy–Schwarz over the spectral fibres of a simple function.
- The fuel-monotonicity twin of the bitmap instance is pure kernel although it
  names the compiler-trusted program: the trust attaches to the correctness
  *proof*, not to the program.
- An operator that the road had been trying to reach through sampling rules
  for eight sessions was one docstring away, and the docstring said so.

## In plain language

Imagine trying to weigh a suitcase that might hold a single heavy pebble.
One kind of scale pokes one spot in each compartment — the corner, the
middle, a fixed fraction along — and reports what it felt there. Whatever
spot it chooses, the pebble can sit where it never pokes, and a suitcase
painted so that every other spot it *would* poke is marked makes the
readings flip "heavy, light, heavy, light" forever; the scale never settles.
That is what this session proved about every one-point rule, in the exact
form the integration primitive asks for. A second kind of scale pours each
compartment out onto a pan and weighs it — it cannot miss the pebble, and as
the compartments are cut finer the per-compartment weight becomes the weight
at each point. That is the cell average, and its convergence is now a
theorem for any finite measure. But the pan has to be the suitcase's own:
weigh the compartments on a scale calibrated for a different suitcase
(Lebesgue measure) and the pebble reads as nothing. And then the third thing:
you do not need compartments at all. Weigh the suitcase four times with two
mirrors — the four polarised states — and combine the readings; the
combination is a single number for every pair of suitcases, and a number for
every pair is the same thing as one machine acting on each. That machine is
the spectral integral operator, built this session with no compartments, no
rule, and no assumption of convergence.

Analogy confidence: 78/100
Breaks down where: the four "weighings" are complex-valued and combine with
factors of `i`, which no pan reproduces; and "a number for every pair is a
machine" is the Riesz representation theorem, which needs the bound
`C ‖x‖ ‖y‖` the pebble picture does not show.

## How this connects to the mass gap

`integralBounded` is the bounded functional calculus every spectral statement
on the Yang-Mills road goes through — Stone's theorem forward direction, the
spectral generator lemmas, the Schwinger two-point decay on the OS road, the
Riemann pillar's spectral measure are all carriers of the refuted convergence
axiom it binds (13 headline carriers by `make warrant-empty`). road-001 is the
retirement of that axiom, and U3a was its open construction question:
what replaces a definition whose body is false. Today the tree has the
answer in the form the textbooks use — `offDiagOp`, total on bounded
measurable symbols, pure kernel, with `T_{𝟙_S} = E(S)` — and it has the
theorem saying which of the sampling rules the old body might have been
repaired with actually survives (the spectral-measure cell average) and which
cannot (every one-point rule, every fixed reference measure). What separates
this from the warrants becoming real is the bridge to the continuous case,
multiplicativity, the Borel-grade twin and the five carrier restatements —
four road units with named files and no unknown mathematics in them. The
It-from-Bit side moved too: the bitmap gap detector now meets the same
fuel-bounded specification as the unary one, and the trust ledger records
exactly which of the two the kernel checked itself.

## What should happen next

1. **road-001 U3a-ii, the continuous bridge** (`OffDiagOperator.lean`, ~120
   lines, EASY-MEDIUM): `integralBounded E f _ _ = offDiagOp E f _ _` for
   continuous bounded `f` through `integralBoundedContinuous` — show
   `⟪x, stepApprox E f n y⟫ → ∫ f dμ_{x,y}` (the Heine–Cantor leg is
   `weighted_stepFun_L2_convergence_continuous`) and close with
   `eq_offDiagOp_of_inner`. This is the theorem U3a's own verify line names.
2. **U3a-iii, multiplicativity** (~200 lines, MEDIUM): `offDiagOp (f·g) =
   offDiagOp f ∘ offDiagOp g` via `proj_inter` through the fibre-sum formula
   and one dominated-convergence pass per side; with it the operator is the
   functional calculus of Reed–Simon VII.2(a).
3. **U3b over `offDiagOp`**: restate `integralBounded_adjoint / _comp /
   norm_integralBounded_le / cauchySeq_stepApprox_measurable / ib_indep`,
   member-level measured first (the s826 discipline), with `assert_not_axiom`
   pins — the first carriers to lose the refuted warrant.
4. **U3a-iv, the `BorelPVM` twin** (~300 lines of port, MEDIUM): every
   projection the file evaluates is on a measurable set.
5. **The bitmap carry's sibling question**: whether the 23 `native_decide`
   sites behind `gapDetectorBitmap_correct` split like s787's (a few sites
   carrying the cost) — `docs/AXIOM-LEDGER.md` §3 says 42 sites in the subtree
   stay compiler-trusted; the closure here carries 23, which is a smaller
   target than the ledger's count suggests.
6. **Orchestrator rule for fleets**: cross-file prose (sibling references,
   "exists anywhere in the tree" claims) is written at integration, not by
   the agents; and root-level name collisions need a pre-merge grep of new
   declaration names against the namespace (the s905 script is in the
   journal's audit section) until a lint carries it.

### Previous predictions

- `DyadicAveragedSampling` (s903/s904): predicted HARD, ~250 lines,
  counterexamples first then the averaged rule — the counterexamples landed
  in that file (EASY, as W2 said) and the averaged rule landed in a separate
  scalar module; the HARD half of the prediction (the operator) was
  superseded by a construction the plan did not know about. Right in shape,
  wrong in where the difficulty was.
- `gapDetectorBitmap` meets instance (s903/s904): EASY, ~40 lines, no risk —
  EASY; the one risk nobody named (trust grade) was real and was measured.
- `SATInNP` (s904): not attempted; unscored.

### Predictions for next session

- U3a-ii bridge: EASY-MEDIUM, ~120 lines; key risk is that
  `weighted_stepFun_L2_convergence_continuous` is stated at the weighted-sum
  level and the inner-product convergence needs a polarisation of it.
- U3a-iii multiplicativity: MEDIUM, ~200 lines; risk is the product of two
  `approxBounded` sequences not being the `approxBounded` sequence of the
  product (use `approxOn` on the product, or prove the simple-function case
  and dominate the product directly).
- U3b restatements: MEDIUM, ~300 lines across two files; risk is
  `integralBounded_comp`, which needs U3a-iii.

## Open questions

- Is `offDiagOp` equal to `integralBoundedContinuous` on continuous symbols
  *definitionally* up to proof irrelevance, or only propositionally? The two
  are built by different limits (strong limit of step operators vs Riesz on a
  form); the bridge is propositional and that is enough, but if a
  `simp`-normal form is wanted downstream one of them should become the
  definition.
- The scalar cell-average theorem holds for every finite Borel measure; does
  the road still want an H-level averaged approximant at all, now that
  existence needs no approximant? Its value would be a *consistency* theorem
  (the averaged sums converge to `offDiagOp`), which is the spectral
  analogue of Lebesgue differentiation — real content, but not on the
  critical path.
- The spend limit interrupts a workflow by killing agents, not by pausing
  them; should the fleet script land each module the moment its build agent
  returns, before verification, so an interruption leaves the branch with
  the raw landing recorded in the journal? This session's builders had all
  committed in their worktrees, which is what saved the work.

---

## Sorry status changes

- No sorry changed status. The open pool is the same 7 (2 attackable
  `horizontalLift` markers, 5 statement findings) and 32 permanent
  admissions; 657 done unchanged — the 4 modules' theorems are construction,
  not sorry closures, and none is a sorry-db target.
- `weighted_stepFun_L2_convergence` gained one `probe:` entry (the
  `hconv`-is-not-a-measure-family finding), not a genuine attempt; its
  retirement road gained three units and a corrected pricing note.

Scanner at close-out: 7 open, 32 permanent, 657 done (+0 this session).

## Files modified

- `PhysProof/Analysis/UnboundedOperator/DyadicFiltration.lean` (new, 905 lines; agent build + review fixes, then three cross-file passages reconciled at integration)
- `PhysProof/Analysis/UnboundedOperator/DyadicAveragedSampling.lean` (new, 1077 lines; agent build + two review passes, then three hedges and the dashboard `relevance` reconciled at integration)
- `PhysProof/Analysis/UnboundedOperator/OffDiagOperator.lean` (new, 839 lines; agent build, then the review's should-fix items and `eq_offDiagOp_of_inner` added by the orchestrator, and `const_one_bdd` renamed to `bdd_const_one` after the root-build collision with `PVMIntegration.lean`)
- `PhysProof/Foundations/Interpretability/FuelBoundedAgreeBF.lean` (+168/−14: the bitmap instance, its trust-grade disclosure, four inline examples, guards)
- `PhysProof.lean` (three imports registered after `PVMIntegration`)
- `.roads.json` (road-001: U3-0 note corrected by appendix, U3a landings recorded, three new units, U3b re-targeted, reverified s905)
- `scripts/compose-briefing.py`, `scripts/lei_lib.py`, `scripts/lei-audit.py`, `docs/BRIEFING-SYSTEM.md`, `.briefing-section-manifest.json`, `.proposals.json`, `.process-experiments.jsonl` (the two proposal executions; `pexp-905-01`, `pexp-905-02`)
- `heartbeats.md` (649, 650), `JOURNAL/session-905.{md,svg,mobile.svg}`
- Memory (outside the repo): `mac-satellite-session-gotchas.md` gained the spend-limit-inside-a-workflow pattern.

## Activity log highlights

- `16:31` session_start · `16:38` briefing ingested · `16:39` strategy `road-001-U3a` — the play: U3a first and alone, kill-predictions then the surviving rule, probe-then-promote.
- `16:48` discovery `road-001-U3a` — `hconv` is strong convergence of the left-endpoint operators, not a measure-family statement; the averaged rule cannot be a CLM sequence.
- `16:55` insight `FuelBoundedAgreeBF` — the bitmap correctness theorem is compiler-trusted (a page of `native_decide` axioms); explain `road-001-U3a` — why one-point rules die and averaging survives (depth 1).
- `17:00` strategy / discovery / insight / pattern from the kill-file agent — one collapse lemma over any coefficient sequence; the in-cell constraints were unused; Lebesgue averaging is blind to singletons; `onePointApprox` makes W2's reframing a definition.
- `17:01`–`17:08` strategy / discovery / insight / pattern from the scalar agent — Lévy upward + DCT; no Mathlib `condExp` lemma for a countable partition; the supremum-equals-Borel fact is the in-house half; the partition idiom.
- `17:04` milestone ×2 — `prop-2026-09-11-001` and `-002` executed under the s837 blanket.
- `17:08` calibration `road-001-U3a` — U3-0's pricing note overstated; the Reed–Simon form is total and its integral was already pure kernel.
- `17:09` milestone `FuelBoundedAgreeBF` — the bitmap instance landed, trust split in the guards.
- `17:20`–`17:30` strategy / discovery / insight from the operator agent — bypass sampling entirely; the sharp constant by Cauchy–Schwarz over fibres; what remains for the migration.
- `17:40` milestone ×2 — `DyadicFiltration` and `DyadicAveragedSampling` landed on `main`.
- *(2026-09-15 evening: spend limit; the operator's docs lens and fix agent died; no further events until the resume.)*
- `19:43` (2026-09-17) milestone `OffDiagOperator` — the primitive landed; calibration `session-905` — the interruption, and the lens done by hand.

## Session audit (22 dimensions)

```
make session (2026-09-15 16:31–16:36): Wave 1 complete (0 failures) · Wave 2
build-dependent checks complete · Integrity checks complete (0 failures) ·
build clean (cached) · AUTO-STATE healed (README, ROADMAP, GLOSSARY, PITCHES,
STRATEGY) · doc freshness fresh · briefing self-audit: 1 finding (build stamp 3d)
Briefing: 17/22 PASS | 5 warnings | 0 critical — WARNING axiom traces (two 60 s
elaboration timeouts, pre-existing), @[csimp] scan (2 registered escapes, 46
native_decide uses, none new), import hygiene (50 nuclear imports, pre-existing),
environment replay (started in background), vacuous axioms (1 pre-existing).
```

Gates run at integration (2026-09-17, after the resume), each by its script
because `/usr/bin/make` began refusing to run mid-close-out (Xcode license
prompt; `sudo xcodebuild -license` is Mischa's to accept):

- **Full root build** (`LAKE_NO_EMIT=1 bash scripts/lake-build.sh`): clean,
  8,750 jobs, "All linting checks passed", `.build-clean-stamp` refreshed
  19:54. The first root build failed on exactly one thing — `const_one_bdd`
  declared in both `OffDiagOperator.lean` and `PVMIntegration.lean` in the
  same namespace, neither importing the other, invisible to every per-module
  build and to all six review lenses; renamed to `bdd_const_one` (the
  `sed 's/\b…\b/'` rename silently did nothing on BSD sed — the s902
  portability class again — and was redone with a Python replace). A
  pre-merge scan of the three modules' 134 new declaration names against the
  436 other `.lean` files found no second real collision (`dyadicCell` lives
  in a different namespace in `SpectralGeneralCaseAudit.lean`).
- **Per-module builds**: DyadicFiltration 2,560 jobs, DyadicAveragedSampling
  2,498, OffDiagOperator 2,514, FuelBoundedAgreeBF 867 — 0 errors; the only
  diagnostics are the house `longLine` warnings on YAML metadata lines.
- **Guards executed by the root build**: DyadicFiltration 47
  `assert_pure_kernel` + 13 `assert_no_sorry`; DyadicAveragedSampling 48 + 38;
  OffDiagOperator 38 + 38 (including the orchestrator-added
  `eq_offDiagOp_of_inner`); FuelBoundedAgreeBF +2 pure-kernel and +5 no-sorry,
  with the three compiler-trusted theorems deliberately un-pinned and the
  split recorded in a comment beside the guards.
- **`#print axioms`** (reviewer lenses, scratch files): every one of the
  operator module's 37 original public declarations reads exactly
  `[propext, Classical.choice, Quot.sound]`; `gapDetectorBitmap_correct` and
  its three consumers read the standard three plus 23
  `_native.native_decide` axioms, verbatim in the module docstrings.
- **`scripts/check-orphans.sh`**: 439 reachable, 0 orphans after the three
  imports were registered (both landed modules had been orphans in their
  worktrees, as each review's must-fix said).
- **`scripts/dashboard-yaml-lint.sh`**: 439/439 valid, 0 errors, 5
  pre-existing warnings.
- **`scripts/lint-name-existence.py`**: 0 fabricated names, 15 fabricated-path
  findings (16 at s904; none new), 4 allowlisted.
- **`scripts/smoke-session-svg.py`**: clean after one pass (two text
  overlaps in the polarization panel and one missing sketch row, fixed).
- **`scripts/heartbeat-lint.py --strict`**: 649 entries, #650 carries a
  hypothesis + falsifier; koan backlog 318 (advisory, untouched).
- **`python3 scripts/road.py validate`**: valid after the U3a split (12 units,
  4 landed).
- **Adversarial review inside the fleet** (6 lenses over the two dyadic
  modules, 2 of 3 over the operator before the spend limit): 3 must-fix (all
  three "the module is an orphan" — the orchestrator's registration step),
  17 should-fix, 33 notes; every must/should item applied, none refused, no
  statement weakened; two findings were closed by *proving* the stronger
  claim (the block-symbol Lebesgue refutation; the scalar-grade offset kills).
- **`make integrity`** was not run under its umbrella (no `make`); the
  standalone checks above are the members that touch this session's files.
  `envcheck` is not attempted on this 18 GB machine (s902/s904 precedent).

Manual observations: AUTONOMY — three new files under an existing directory
and one extended module (level 1); two L2 proposals executed under the s837
blanket with the audit trail on the feed and here; the road-record edit is
the blanket-L2 bookkeeping half of R1; no level-3 action taken (the
"superseded" sentence a reviewer flagged was rewritten to say the retirement
of the sampling route is a road decision, and the road records it as split,
not retired). Translation fidelity: every theorem statement in the three new
modules was probed in scratch before dispatch and shipped at the promoted
strength or stronger (two unused in-cell hypotheses dropped); `offDiagOp_inner`
is Reed–Simon's orientation verbatim; the all-sets PVM grade is now disclosed
in the operator's header, desc and docstring. Spend limit: the fleet's
`<failures>` list and the workflow journal were read before anything was
declared done.
