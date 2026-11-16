# The drafted Schwartz OS spec forces a sharp energy eigenvalue

Task `claude-schwartz-spec-eigenvalue-obstruction-2026-11-15`, session 1061, Claude Code worker
(Opus 5.5). Kind: META evidence. Stage: local check, pending integration (review round 2).

**Decision this informs:** `s920-ostheory-test-function-restatement` (status `revised`), on
whether to adopt `SchwartzOSReconstructionWithMassGapSpec`
(`PhysProof/Physics/QFT/Axioms/SchwartzMassiveControl.lean`, Gemini seat) as the replacement
for `os_reconstruction_with_mass_gap_and_nontriviality_axiom`.

This directory changes no in-tree statement and retires nothing. The Lean file is not imported
by `PhysProof.lean` (root import: none).

## Result in one paragraph

The spec's input condition `SchwartzOSMassGapHypotheses T m` does not ask for O(4) invariance,
and the anisotropic control `massiveGaussianSchwartzTwoPoint m hm` meets it. Its Euclidean time
decay is an exact single exponential `e^{-mτ}`, the same for every spatial profile. Any
`WightmanTheory` tied to it by `SchwartzTwoPointTie` must therefore contain a nonzero state,
orthogonal to the vacuum, on which the Hamiltonian `P₀` has the sharp eigenvalue `m`. So the
spec demands, for every `m > 0`, a relativistic theory with a positive energy eigenvalue. In a
Lorentz-covariant theory the energy has no positive eigenvalue (a moving particle's energy
`√(p² + m²)` is spread over a continuum). If that standard fact holds for the in-tree
`WightmanTheory`, the spec is false. That fact is a hypothesis here, not a theorem. It is
checked, and holds, on the in-tree free massive scalar `freeWightman`: its energy has no atom
away from `0`, so the Gaussian control never ties to it. It also holds on the in-tree
pathological gapped model `ZeroMomentumModel.theory`. The spec is refuted if the hypothesis
holds; the converse is not claimed.

## What is proved

File: `SchwartzSpecEigenvalueObstruction.lean`, namespace `PhysProof.SchwartzSpecObstruction`.
All 23 declarations are sorry-free, and `#print axioms` gives `[propext, Classical.choice,
Quot.sound]` for every one. Each has `assert_no_sorry` and `assert_pure_kernel` guards.

| Declaration | Statement (informal) |
|---|---|
| `ae_eq_of_laplace_one_two` | A finite measure on `ℝ` with total mass `c` and `∫ e^{-tλ} dμ = e^{-mt} c` at `t = 1, 2` is concentrated at `m`. No support condition. |
| `proj_singleton_apply_eq_self_of_ae` | If the scalar spectral measure `μ_v` of a Borel PVM `E` is concentrated at `m`, then `E({m}) v = v`. |
| `proj_singleton_ne_of_eigen` | Pinning: a nonzero vector fixed by `E({m})` is not fixed by `E({m'})` for `m' ≠ m`. |
| `tie_massiveGaussian_eigen` (target 1) | `SchwartzTwoPointTie (massiveGaussianSchwartzTwoPoint m hm) qft → ∃ v ≠ 0, ⟪Ω, v⟫ = 0 ∧ E_H({m}) v = v`, for every `qft : WightmanTheory FI H`. |
| `tie_massiveGaussian_not_hasMassGap_above` | Under the same tie, `¬ qft.hasMassGap m'` for every `m' > m`. |
| `spec_forces_sharp_energy_state` | `SchwartzOSReconstructionWithMassGapSpec FI →` for every `m > 0` there is a nontrivial `WightmanTheory FI H` with `hasMassGap m`, no gap above `m`, and an eigenvector of `P₀` at `m` orthogonal to the vacuum. No extra hypothesis. |
| `NoEnergyEigenvectorAt qft E` (def) | Every vector fixed by `E_H({E})` is zero. |
| `PositiveEnergyAtomsVanish FI` (def) | `NoEnergyEigenvectorAt qft E` for every `WightmanTheory FI H` (`H : Type`) and every `E > 0`. |
| `not_spec_of_noEigenAt` | If, for one `m > 0`, no `WightmanTheory FI H` with `hasMassGap m` has an eigenvector at `m`, then `¬ SchwartzOSReconstructionWithMassGapSpec FI`. |
| `not_spec_of_noPositiveEigen` (target 2) | `PositiveEnergyAtomsVanish FI → ¬ SchwartzOSReconstructionWithMassGapSpec FI`. |
| `one_laplace_sample_not_enough` | Control: `δ₀ + δ₂` meets the support, mass and `t = 1` conditions at `m = -log((1 + e⁻²)/2) > 0`, fails the `t = 2` condition, and is not concentrated at `m`. |
| `noEnergyEigenvectorAt_of_vacuum_spans` | Control: if every vector is a multiple of the vacuum, `NoEnergyEigenvectorAt qft E` for every `E ≠ 0`. |
| `vacuumWightmanTheory_noEnergyEigenvectorAt` | Control: the in-tree inhabitant `vacuumWightmanTheory` satisfies the predicate at every `E ≠ 0`. |
| `measurable_massShellEnergy`, `volume_energy_levelSet`, `measure_energy_levelSet` | `√(‖p‖² + m²) = c` cuts out a sphere in `ℝ³`, null for Lebesgue measure and for the mass-shell measure. |
| `pi_energy_sum_levelSet` | `{p ∈ (ℝ³)^{k+1} : Σᵢ √(‖pᵢ‖² + m²) = E}` is null for the product mass-shell measure (Fubini over the first particle). |
| `freeWightman_energy_proj_singleton_eq_zero` | The energy PVM of `WightmanTie.freeWightman m hm` vanishes on `{E}` for every `E ≠ 0`. |
| `freeWightman_noEnergyEigenvectorAt` | The free field satisfies `NoEnergyEigenvectorAt` at every `E ≠ 0`. |
| `not_tie_massiveGaussian_freeWightman` (optional target 3) | `¬ SchwartzTwoPointTie (massiveGaussianSchwartzTwoPoint M hM) (freeWightman m hm)` for all `M > 0`, `m > 0`. |
| `zeroMomentumModel_energy_proj_singleton_eq_zero` | Stress test: the energy PVM of the in-tree degenerate gapped model `WightmanTie.ZeroMomentumModel.theory Δ hΔ` vanishes on `{E}` for every `E ≠ 0` (its energy level sets lie in hyperplanes, null for `Lebesgue + δ₀`). |
| `zeroMomentumModel_noEnergyEigenvectorAt` | That model satisfies `NoEnergyEigenvectorAt` at every `E ≠ 0`. |
| `not_tie_massiveGaussian_zeroMomentumModel` | `¬ SchwartzTwoPointTie (massiveGaussianSchwartzTwoPoint M hM) (ZeroMomentumModel.theory Δ hΔ)` for all `M > 0`, `Δ > 0`. |

### The mathematical hinge

Take the tie's witness `f` (positive-time, with `R f - ⟪Ω, R f⟫ Ω ≠ 0`) and put `v = R f`.

1. Vacuum clause and `S₁ = 0`: `⟪Ω, v⟫ = 0`, so `v ≠ 0`.
2. Heat clause at `g = f`, read through `offDiagIntegralB_self`:
   `∫ e^{-τλ} dμ_v(λ) = S₂(θf, T_τ f)`.
3. `massiveGaussian_semigroup_law`: `S₂(θf, T_τ f) = e^{-mτ} S₂(θf, f)`; the Gram clause gives
   `S₂(θf, f) = ‖v‖² = μ_v(ℝ)`.
4. `∫ (e^{-λ} - e^{-m})² dμ_v = e^{-2m}‖v‖² - 2e^{-m}·e^{-m}‖v‖² + e^{-2m}‖v‖² = 0`, from the
   samples `τ = 1` and `τ = 2` only. Hence `λ = m` for `μ_v`-almost every `λ`, and
   `E_H({m}ᶜ) v = 0`, that is `E_H({m}) v = v`.

Integrability in step 4 needs no support condition: if `e^{-2λ}` is `μ_v`-integrable then so
is `e^{-λ} ≤ 1 + e^{-2λ}`; if it is not, its Bochner integral is `0` by convention, which forces
`‖v‖² = 0`, so `μ_v = 0`. The first version of this file used the spectral condition W3
(`spectralMeasureH_vanishes_below_zero`) to make integrability easy; an independent verifier
showed that step is redundant, and it was removed.

The proof uses no Lorentz covariance, no field operator and no spectral condition, only
`qft.vacuum` and `qft.spectralMeasureH`. So the integration review's finding that `SchwartzTwoPointTie` never
mentions `qft.fieldMap` does not weaken this result: even the weak tie forces the eigenvalue.

## What is not proved

* **The hypothesis `PositiveEnergyAtomsVanish FI` is not proved, for any `FI`.** Target 2 is a
  hypothesis-form refutation: the spec is refuted if the hypothesis holds. The converse is not
  claimed; the spec could fail for other reasons. The hypothesis is the standard fact that
  the energy of a Lorentz-covariant theory with the spectrum condition has no eigenvalue other
  than `0`. Proving it for the in-tree `WightmanTheory` was rejected as a work item for
  session 1061 (very hard).
* Where such a proof would start is an assessment, not a result. `PoincareCover` is the
  genuine semidirect product `ℝ⁴ ⋊ SL(2,ℂ)` (`PoincareGroup.lean`), so `poincareRep_mul`
  gives `U(L) U(a) U(L)⁻¹ = U(L a)` with no continuity in `L` needed. The likely missing
  in-tree pieces are (i) covariance of the joint energy-momentum PVM,
  `U(L) E(S) U(L)* = E(L S)`, from `poincareRep_mul` plus uniqueness of the spectral measure of
  the translation group, and (ii) the measure-class argument: by (i) the joint spectral type
  is Lorentz quasi-invariant, and a quasi-invariant σ-finite measure on the closed forward
  cone gives no weight to any hyperplane `{p₀ = E}` with `E > 0` (disintegration over Lorentz
  orbits). Quasi-invariance is essential: a bare finite measure can charge uncountably many
  boosted hyperplanes. Lebesgue measure on the segment `{(1, 0, 0, t) : |t| < 1/2}` is carried
  by `{(Λp)₀ = 2}` for every boost `Λ` of rapidity `arccosh 2` in a direction of the `x`–`y`
  plane. The previous version of this item said that a σ-finite spectral type (separability)
  cannot charge uncountably many boosted hyperplanes; that sentence was false and is replaced
  (review round 2). The first version of this README named the lack of strong continuity for
  the Lorentz part of `poincareRep` as "one concrete obstacle"; review judged that a likely
  misdiagnosis, and it is withdrawn.
* The hypothesis is checked on two in-tree gapped theories: the free massive scalar
  (nontrivial) and `ZeroMomentumModel.theory` (`HKClustering/ZeroMomentumTheory.lean`, a
  pathological model with a degenerate zero eigenvalue and zero fields, so not
  `isNontrivial`; `theory_fields_zero`). The second is the natural in-tree stress test for
  the hypothesis, and it satisfies it. These checks say nothing about other
  theories. No in-tree `WightmanTheory` is known to violate the hypothesis.
* The free-field and zero-momentum proofs use each model's concrete construction (mass-shell
  product measures; an explicit multiplier on `L²(Lebesgue + δ₀)`), not Lorentz covariance.
  They are not templates for the general hypothesis.
* Nothing here concerns the O(4)-invariant Yukawa control (`SchwartzYukawaControl.lean`): its
  decay statement is an inequality, and step 3 above needs the exact law.
* The file does not show that adding O(4) invariance (or a Källén–Lehmann representation) to
  the input repairs the spec, nor that either is necessary. Some input restriction of that
  kind is suggested, not proved, and the suggestion is conditional on
  `PositiveEnergyAtomsVanish`.

## What this means for the decision

On this evidence the draft is not yet a faithful replacement for the reconstruction axiom. As
typed, it quantifies over Euclidean two-point data that no relativistic theory should
reproduce: data whose decay rate ignores spatial momentum. Fed such data, the spec must return
a relativistic theory with a sharp positive energy. The in-tree free massive scalar, a
concrete relativistic theory, cannot be that theory for any mass
(`not_tie_massiveGaussian_freeWightman`), and neither can the in-tree pathological gapped
model (`not_tie_massiveGaussian_zeroMomentumModel`). If `PositiveEnergyAtomsVanish` holds,
the input side needs a restriction that excludes this data before adoption. Candidates
(suggested, not proved sufficient or necessary): O(4) invariance (OS1) in
`SchwartzEuclideanTwoPoint` or `SchwartzOSMassGapHypotheses`, or a spectral (Källén–Lehmann)
form of the two-point function. The alternative is to exhibit a `WightmanTheory` with a
positive energy eigenvalue. That would mean the in-tree Wightman structure is weaker than the
physics it names. Which
route to take is Mischa's decision. This directory supplies the kernel-checked evidence.

## Controls

| Control | Kind | Expected | Observed |
|---|---|---|---|
| `one_laplace_sample_not_enough` | kernel counterexample to the naive one-sample rigidity | `δ₀ + δ₂` meets the `t = 1` data but is not a point mass | proved, standard axioms |
| `proj_singleton_ne_of_eigen` | pinning: the eigenvector produced at `m` is not also an eigenvector at `m' ≠ m` | holds for every `m' ≠ m` | proved, standard axioms |
| Mutant: target 1 with `{2 * m}` in the conclusion, same proof script | proof-script mutant (tests the script, not the falsity of the mutated statement) | fails to elaborate | `error: Application type mismatch` at `ae_eq_of_laplace_one_two hc (hlap 1 _)`: data is `Real.exp (-m * 1) * c`, the mutant needs `Real.exp (-(2 * m) * 1) * c` |
| `vacuumWightmanTheory_noEnergyEigenvectorAt` | non-vacuity of the per-theory predicate on an in-tree inhabitant | holds at every `E ≠ 0` | proved, standard axioms |
| `freeWightman_noEnergyEigenvectorAt` | the hypothesis checked on the in-tree nontrivial gapped free scalar | holds at every `E ≠ 0` | proved, standard axioms |
| `not_tie_massiveGaussian_freeWightman` | the Gaussian tie fails on a concrete relativistic theory | no tie for any `M, m > 0` | proved, standard axioms |
| `zeroMomentumModel_noEnergyEigenvectorAt`, `not_tie_massiveGaussian_zeroMomentumModel` | the hypothesis stress-tested on the in-tree pathological gapped model | holds at every `E ≠ 0`; no tie for any `M, Δ > 0` | proved, standard axioms |

The mutant's source and output are in `mutant-eigen-at-two-m.lean.txt` and
`mutant-eigen-at-two-m.out.txt`.

## Reproduce

```
/home/mischa/projects/PhysProof-scratch/loop-2026-11-15/lean-check.sh \
  <worktree> META/schwartz-os-spec-obstruction-2026-11-15/SchwartzSpecEigenvalueObstruction.lean
```

This elaborates the file against main's build at base `b5e30e24c` with the lakefile options.
Exit code 0 means no errors; the `assert_no_sorry` and `assert_pure_kernel` guards make that
cover sorry and non-standard axioms. Lean also exits 0 when there are warnings, so the rest is
read from the output: it should show no warnings and 23 `#print axioms` lines reading
`[propext, Classical.choice, Quot.sound]`. The recorded run (receipt, `checks`) showed both.

## Files

* `SchwartzSpecEigenvalueObstruction.lean`: the module.
* `mutant-eigen-at-two-m.lean.txt`, `mutant-eigen-at-two-m.out.txt`: the failing proof-script
  mutant and its output (regenerated in the repair round against the support-free lemma;
  section header renamed and re-run in review round 2, same error at the same position).
* `receipt.json`: hashes, checks, axioms, controls, limitations.

## Repair round (independent review)

An independent review of the first submission found six minor issues. All are fixed here:

1. "The spec is refuted exactly if the hypothesis holds" read as an iff. Only
   `PositiveEnergyAtomsVanish FI → ¬ Spec FI` is proved. The text now says "if", and that the
   converse is not claimed.
2. The support hypothesis `μ (Iio 0) = 0` of `ae_eq_of_laplace_one_two` was redundant. It is
   dropped (the lemma is strictly stronger), and target 1 no longer uses W3.
3. `proj_singleton_ne_of_eigen` was described as the kernel negation of the mutant "the tie
   puts the eigenvalue elsewhere". It only pins the produced vector. It is now described as
   pinning, and the `2 m` mutant as a proof-script mutant only.
4. The lack of strong continuity for the Lorentz part of `poincareRep` was named as "one
   concrete obstacle" to the hypothesis. That is withdrawn; the likely missing pieces are named
   above as an assessment.
5. The review suggested `ZeroMomentumModel.theory` as the natural in-tree stress test for the
   hypothesis. It is now checked (three new declarations) and satisfies it.
6. Emitted events cannot be edited. Corrections for the integrator (event ids as cited by the
   review; times are from `JOURNAL/activity.log`, 2026-11-15):
   * `1dd177de`, attempt at 17:30:20, target `freeWightman_noEnergyEigenvectorAt`, called
     `freeWightman` "the one in-tree gapped theory". Read: "the one gapped nontrivial in-tree
     `WightmanTheory`". `ZeroMomentumModel.theory` is also gapped (with zero fields).
   * `019f0763`, connection at 17:33:23, target
     `os_reconstruction_with_mass_gap_and_nontriviality_axiom`, said the obstruction shows the
     spec "has to carry" rotation invariance. Read: some input restriction (O(4) or
     Källén–Lehmann) is suggested, not proved necessary or sufficient, and the suggestion is
     conditional on `PositiveEnergyAtomsVanish`.
   * `8d57d834`, struggle at 17:33:24, target `PositiveEnergyAtomsVanish`, said "the spec is
     false exactly when this physics fact holds". Read: "the spec is false if this physics fact
     holds; the converse is not claimed". Its naming of missing boost continuity as the
     obstacle is withdrawn as in item 4.

## Review round 2

A second independent review found three minor wording issues. No theorem statement or proof
changed; the module's check output is identical to the previous round's.

1. Step (ii) of the assessment under "What is not proved" (also the module header and the
   receipt's `limitations`) said a σ-finite spectral type cannot charge uncountably many
   boosted hyperplanes. That is false: Lebesgue measure on `{(1, 0, 0, t) : |t| < 1/2}` is
   carried by `{(Λp)₀ = 2}` for every boost of rapidity `arccosh 2` in a direction of the
   `x`–`y` plane. Step (ii) now uses Lorentz quasi-invariance from step (i) and disintegration
   over Lorentz orbits, and says quasi-invariance is essential. It stays labelled an
   assessment, not a result. No emitted event carried the false sentence: this task's events
   in `JOURNAL/activity.log` that mention boosts or hyperplanes (17:33:24, 18:30:02,
   18:31:56) do not state it, and the 17:33:24 struggle already named boost
   quasi-invariance and disintegration over mass shells.
2. The module's section header "Laplace rigidity on `[0, ∞)`" was left over from the dropped
   support hypothesis. It now reads "Laplace rigidity from two samples", in the module and in
   the mutant record.
3. "Reproduce" said exit code 0 means no warnings. Lean exits 0 with warnings. The text now
   says what the exit code covers (errors, and through the guards sorry and non-standard
   axioms) and what is read from the output (no warnings, 23 standard axiom lines).
