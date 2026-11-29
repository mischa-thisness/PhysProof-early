---
name: spectral_stage4_bw_grade
description: "s774 — Stage-4 statement finding: uniqueness is FALSE over the landed RepresentsB (negation pushforward doubles every asymmetric witness; dirac(±1) both represent idOp); repaired grade RepresentsBW = scalar clauses + first-moment tie on D(T)×D(T); the y-over-H variant is a Bochner-junk trap"
metadata: 
  node_type: memory
  type: project
  originSessionId: 569d4830-9996-4a87-bbcf-688a534083b7
  modified: 2026-08-02T01:49:55.059Z
---

**s774 (2026-08-02)** — Stage 4 of the spectral program opened by
refutation-and-repair, all pure kernel set, in the new home
`PhysProof/Analysis/SpectralTheory/SpectralUniqueness.lean` (+ audit §13
pins, bank §12 appendix).

- **The finding:** the banked Stage-5 target `∃! E, RepresentsB T hsa E` is
  FALSE — both landed clauses factor through `λ²`, so
  `representsB_negPushforward` doubles every witness asymmetric about 0;
  `representsB_not_unique` exhibits `idOp` with `BorelPVM.dirac (±1)`.
  Classical mirror: RepresentsB pins exactly the modulus data `|T|`; the
  polar-decomposition sign freedom is what the pushforward realizes.
- **The repair:** `RepresentsBW := RepresentsB ∧ ⟪Tx,y⟫ =
  offDiagIntegralB E λℂ x y` with **both x,y ∈ D(T)**. Quantifying `y : H`
  is the **Bochner-junk trap** (2nd sighting after s718): polarization
  states leave the domain, diverging first moments totalize to junk 0, the
  clause goes false at the true witness. On D×D nothing is lost — clause (1)
  puts `E(S)v ∈ D(T)` for bounded bands, so route (ii) lives in the square.
  Discrimination proved both ways (`representsBW_dirac_one_idOp`,
  `not_representsBW_dirac_neg_idOp`); engine = `offDiagIntegralB_dirac`
  (four-diagonal combination collapses to `f(a)·⟪x,y⟫` via Mathlib
  `inner_eq_sum_norm_sq_div_four`).
- **Open (typed sorrys, the honest targets):** `spectral_existsBW` —
  reduces by polarization to the DIAGONAL first moment of the lift
  (`Re⟪x,Tx⟫ = ∫λdμ_x` via RMK/CFC tie at `id` + §4 CoV + truncation
  ladder; `|λ| ≤ 1+λ²` for integrability). `spectral_uniqueBW` — bank route
  (ii); the legacy D4 `ib_resolvent_left_inverse` rides a transitive sorry
  through `integralBounded_indicatorBdd_tendsto`, so the BorelPVM twin must
  be rebuilt from the clean §10 calculus, NOT re-plumbed blind.
- **Meta:** the bank's pre-registered risk terms are 0-for-3 stages at
  predicting first obstructions; its §8 statement-recheck protocol is
  3-for-3 at catching them. Pre-registered prices decay; pre-registered
  checks compound.

Related: [[spectral_stage1_closed]], [[diagonal_spectral_arc]],
[[loop_two_terminal_hazards]]
