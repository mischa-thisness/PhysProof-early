# Session 498 — 2026-05-26

> **Reconstructed journal (session 574, 2026-05-28).** The original
> session-498.md was a corrupt auto-generated stub (broken
> `scripts/generate-auto-journal.py`, Bugs A+B+C, fixed in commit
> `a022f48de`): it recursively embedded `journal_quality` complaints and
> bled SVG payloads into prose, and recorded "No sorrys proved" — which
> was false. Session 498 in fact proved **40 real lemmas** forming a
> continuous Stone's-theorem / Nelson-Step-5 reconstruction chain, all
> verified present in `PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean`.
> This reconstruction is assembled from the `proved` events in
> `JOURNAL/activity-archive/activity-2026-05.log` (window 2026-05-26
> 19:04–20:22) and the git log; it is the largest single body of real
> work in the past week that the journal record had lost. Identified by
> the session-574 activity-feed audit.

## Goal

Advance the Stone's-theorem reconstruction: build the analytic-vector
isometry layer (Nelson Step 5) — show the candidate one-parameter unitary
group `candidateU` is a well-defined isometry on the dense subspace of
uniform analytic vectors, by establishing the partial-sum / inner-product
identities for the analytic orbit `t ↦ exp(tH)x`.

## What we proved

**40 genuine lemmas** (Charter Layer 1, Nelson Step 5), all in
`PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean`:

*candidateU linear-map layer (14):* `candidateU_LinearMap_at_zero`,
`uniformAnalyticSubmodule_le_of_le`, `dense_iUnion_uniform_of_dense_analytic`,
`candidateU_LinearMap_compatible`, `candidateU_LinearMap_apply_norm_le_via_orbit`,
`range_candidateU_LinearMap_zero`, `ker_candidateU_LinearMap_zero`,
`exists_uniformAnalyticSubmodule_le_both`,
`uniformAnalyticVectorSet_subset_analyticVectorSet`,
`analyticVectorSet_eq_iUnion_uniform`, `uniformAnalyticSubmodule_coe`,
`uniformAnalyticSubmodule_proof_irrelevance`,
`continuous_candidateU_LinearMap_zero`, `candidateU_LinearMap_factor_inclusion`,
`candidateU_LinearMap_apply_eq`.

*AnalyticOrbit inner-product / partial-sum layer (24+):*
`inner_seq_shift`, `inner_seq_eq_of_add_eq`, `inner_seq_self_eq`,
`norm_sq_seq_eq_re_inner_shift`, `im_inner_x_seq_two_n_eq_zero`,
`inner_x_seq_two_n_eq_norm_sq`, `re_inner_x_seq_two_n_nonneg`,
`inner_sum_smul_seq_eq`, `inner_seq_sum_smul_eq`,
`inner_sum_smul_seq_sum_smul_eq`, `inner_sum_smul_seq_sum_smul_eq_shifted`,
`norm_sq_sum_smul_seq_eq_collapsed`, `norm_sq_sum_smul_seq_re_collapsed`,
`norm_sq_partialSum_one`, `norm_sq_partialSum_zero`,
`im_inner_x_seq_eq_zero`, `inner_x_seq_eq_ofReal_re`,
`im_inner_seq_seq_eq_zero`, `inner_seq_seq_eq_ofReal_re`,
`inner_sum_smul_seq_sum_smul_eq_shifted_ofReal`,
`re_inner_sum_smul_seq_sum_smul`, `norm_sq_sum_smul_seq_eq_real`,
`diagonal_partialSum_terms_nonneg`, `diagonal_partialSum_sum_eq`.

## What we advanced but didn't complete

The chain feeds the eventual `candidateU` isometry / Stone's-theorem
unitary-group construction (the unconditional `lattice_to_wightman` /
spectral-reconstruction path). Step 5 partial-sum isometry layer landed;
the assembly into the full strongly-continuous group continued in
subsequent sessions (the s450 `AnalyticOrbit.norm_expOrbit_taylor_bound_at_t`
closure is downstream of this chain).

## What worked / what didn't

- **Worked:** decomposing the isometry proof into inner-product identities
  on the analytic orbit `x_n = Hⁿx / n!`, then collapsing the diagonal +
  off-diagonal partial sums — each identity a small genuine lemma, composed
  upward. The `_ofReal` / `_re` split (separating the real and imaginary
  parts of the orbit inner products) is what made the norm-squared collapse
  tractable.

## Difficulty calibration

Medium, high-throughput: 40 lemmas in ~80 minutes of wall-clock — a
productive autopilot/parallel arc on the unbounded-operator backbone.

## Literature

- Nelson, *Analytic vectors* (Ann. Math. 1959) — the analytic-vector
  density argument this chain formalizes (Step 5).
- Stone's theorem (the target: self-adjoint H ↔ U(t) = exp(−iHt)).
- Reed & Simon, *Methods of Modern Mathematical Physics* I — Stone's theorem
  and the analytic-vector core.

## Formalization insights

The inner-product identities are the load-bearing content of the isometry:
once `‖Σ cₙ xₙ‖²` is shown real and equal to the symmetric double sum, the
unitary-group candidate is well-defined on the dense analytic subspace. The
project's habit of one-lemma-per-identity makes a large arc like this legible
and re-checkable rather than a single opaque mega-proof.

## In plain language
This session checks that one particular way of running a quantum system's clock forward — evolving each state by exp(tH) — never stretches or shrinks it, the way turning a rigid sculpture on a turntable moves every point yet changes no distance between them. Because you can't grab the whole motion at once, it is built from an endless series of small building blocks (the terms Hⁿx/n!, like the slices of a Taylor expansion), and the work is a long itemized ledger of pairwise identities proving that every cross-term between slices tallies up so the total length coming out exactly equals the length going in. Each line of that ledger is proved as its own tiny lemma and stacked upward, keeping the whole rigidity check auditable instead of collapsing it into one opaque calculation.
Analogy confidence: 80/100

## How this connects to the mass gap

Directly: Stone's theorem is on the spectral-theory backbone (Track A) that
feeds the Wightman reconstruction and the unconditional lattice→Wightman
path. The analytic-vector isometry layer is a prerequisite for constructing
the time-evolution unitary group from a self-adjoint Hamiltonian — a
foundational piece of the constructive QFT pipeline.

## Sorry status changes

- 40 genuine lemmas added to AnalyticVector.lean (Stone's-theorem Nelson
  Step 5 chain). (Reconstructed count from the activity archive.)

## Session audit

- Proved (genuine): 40 (Stone's-theorem reconstruction chain)
- Source: `PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean`
- Provenance: reconstructed s574 from `activity-archive/activity-2026-05.log`
  (19:04–20:22) + git log; original auto-stub was corrupt (Bugs A+B+C)
- Auto-generated: original yes (corrupt); this body reconstructed by hand
