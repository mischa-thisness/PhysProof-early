# The drafted Schwartz OS spec forces a sharp energy eigenvalue

Task `claude-schwartz-spec-eigenvalue-obstruction-2026-11-15`, session 1061, Claude Code worker
(Opus 5.5). Kind: META evidence. Stage: local check, pending integration.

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
away from `0`, so the Gaussian control never ties to it.

## What is proved

File: `SchwartzSpecEigenvalueObstruction.lean`, namespace `PhysProof.SchwartzSpecObstruction`.
All 20 declarations are sorry-free, and `#print axioms` gives `[propext, Classical.choice,
Quot.sound]` for every one. Each has an `assert_pure_kernel` guard.

| Declaration | Statement (informal) |
|---|---|
| `ae_eq_of_laplace_one_two` | A finite measure on `ℝ` with no mass below `0`, total mass `c`, and `∫ e^{-tλ} dμ = e^{-mt} c` at `t = 1, 2` is concentrated at `m`. |
| `proj_singleton_apply_eq_self_of_ae` | If the scalar spectral measure `μ_v` of a Borel PVM `E` is concentrated at `m`, then `E({m}) v = v`. |
| `proj_singleton_ne_of_eigen` | A nonzero vector fixed by `E({m})` is not fixed by `E({m'})` for `m' ≠ m`. |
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

### The mathematical hinge

Take the tie's witness `f` (positive-time, with `R f - ⟪Ω, R f⟫ Ω ≠ 0`) and put `v = R f`.

1. Vacuum clause and `S₁ = 0`: `⟪Ω, v⟫ = 0`, so `v ≠ 0`.
2. Heat clause at `g = f`, read through `offDiagIntegralB_self`:
   `∫ e^{-τλ} dμ_v(λ) = S₂(θf, T_τ f)`.
3. `massiveGaussian_semigroup_law`: `S₂(θf, T_τ f) = e^{-mτ} S₂(θf, f)`; the Gram clause gives
   `S₂(θf, f) = ‖v‖² = μ_v(ℝ)`.
4. `WightmanTheory.spectralMeasureH_vanishes_below_zero` (W3 through the marginal): `μ_v` has
   no mass below `0`, so `e^{-τλ} ≤ 1` on its support and every integral is finite.
5. `∫ (e^{-λ} - e^{-m})² dμ_v = e^{-2m}‖v‖² - 2e^{-m}·e^{-m}‖v‖² + e^{-2m}‖v‖² = 0`, from the
   samples `τ = 1` and `τ = 2` only. Hence `λ = m` for `μ_v`-almost every `λ`, and
   `E_H({m}ᶜ) v = 0`, that is `E_H({m}) v = v`.

The proof uses no Lorentz covariance and no field operator, only `qft.vacuum` and
`qft.spectralMeasureH`. So the integration review's finding that `SchwartzTwoPointTie` never
mentions `qft.fieldMap` does not weaken this result: even the weak tie forces the eigenvalue.

## What is not proved

* **The hypothesis `PositiveEnergyAtomsVanish FI` is not proved, for any `FI`.** Target 2 is a
  hypothesis-form refutation: the spec is refuted exactly if the hypothesis holds. The
  hypothesis is the standard fact that the energy of a Lorentz-covariant theory with the
  spectrum condition has no eigenvalue other than `0`. Proving it for the in-tree
  `WightmanTheory` was rejected as a work item for session 1061 (very hard). One concrete
  obstacle: the in-tree structure states strong continuity only for the translation subgroup
  (`translations_generated`), not for the Lorentz part of `poincareRep`. The free-field
  results above check the hypothesis on one theory, the in-tree free massive scalar, which is
  nontrivial and gapped. They say nothing about other theories. No in-tree `WightmanTheory`
  is known to violate the hypothesis.
* The free-field proof uses the concrete Fock construction (mass-shell product measures),
  not Lorentz covariance. It is not a template for the general hypothesis.
* Nothing here concerns the O(4)-invariant Yukawa control (`SchwartzYukawaControl.lean`): its
  decay statement is an inequality, and step 3 above needs the exact law.
* The file does not show that adding O(4) invariance (or a Källén–Lehmann representation) to
  the input repairs the spec. That is the expected remedy, not a proved one.

## What this means for the decision

On this evidence the draft is not yet a faithful replacement for the reconstruction axiom. As
typed, it quantifies over Euclidean two-point data that no relativistic theory should
reproduce: data whose decay rate ignores spatial momentum. Fed such data, the spec must return
a relativistic theory with a sharp positive energy. The in-tree free massive scalar, a
concrete relativistic theory, cannot be that theory for any mass
(`not_tie_massiveGaussian_freeWightman`). Before adoption, the input side needs a restriction
that excludes this data, for example O(4) invariance (OS1) in `SchwartzEuclideanTwoPoint` or
`SchwartzOSMassGapHypotheses`, or a spectral (Källén–Lehmann) form of the two-point function.
The alternative is to prove that a `WightmanTheory` can carry a positive energy eigenvalue.
That would mean the in-tree Wightman structure is weaker than the physics it names. Which
route to take is Mischa's decision. This directory supplies the kernel-checked evidence.

## Controls

| Control | Kind | Expected | Observed |
|---|---|---|---|
| `one_laplace_sample_not_enough` | kernel counterexample to the naive one-sample rigidity | `δ₀ + δ₂` meets the `t = 1` data but is not a point mass | proved, standard axioms |
| `proj_singleton_ne_of_eigen` | kernel negation of the flipped claim | eigenvector not at `m' ≠ m` | proved, standard axioms |
| Mutant: target 1 with `{2 * m}` in the conclusion | compile-time mutant | fails to elaborate | `error: Application type mismatch` at `ae_eq_of_laplace_one_two hsupp hc (hlap 1 _)`: data is `Real.exp (-m * 1) * c`, the mutant needs `Real.exp (-(2 * m) * 1) * c` |
| `vacuumWightmanTheory_noEnergyEigenvectorAt` | non-vacuity of the per-theory predicate on an in-tree inhabitant | holds at every `E ≠ 0` | proved, standard axioms |
| `freeWightman_noEnergyEigenvectorAt` | the hypothesis checked on the in-tree nontrivial gapped free scalar | holds at every `E ≠ 0` | proved, standard axioms |
| `not_tie_massiveGaussian_freeWightman` | the Gaussian tie fails on a concrete relativistic theory | no tie for any `M, m > 0` | proved, standard axioms |

The mutant's source and output are in `mutant-eigen-at-two-m.lean.txt` and
`mutant-eigen-at-two-m.out.txt`.

## Reproduce

```
/home/mischa/projects/PhysProof-scratch/loop-2026-11-15/lean-check.sh \
  <worktree> META/schwartz-os-spec-obstruction-2026-11-15/SchwartzSpecEigenvalueObstruction.lean
```

This elaborates the file against main's build at base `b5e30e24c` with the lakefile options.
Exit code 0 means no errors, no warnings, and 20 `#print axioms` lines, all reading
`[propext, Classical.choice, Quot.sound]`.

## Files

* `SchwartzSpecEigenvalueObstruction.lean`: the module.
* `mutant-eigen-at-two-m.lean.txt`, `mutant-eigen-at-two-m.out.txt`: the failing mutant and
  its output.
* `receipt.json`: hashes, checks, axioms, controls, limitations.
