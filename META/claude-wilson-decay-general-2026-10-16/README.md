# claude-wilson-decay-general-2026-10-16

General-dimension strong-coupling covariance decay for the finite-torus Wilson
Gibbs measure, generalising `WilsonStrongCouplingDecay` (which is pinned to
`d = 4`, `degreeBound 4 = 20`, thresholds `1/80` and `1/160`) to every `d ≥ 2`.

New file: `PhysProof/Physics/QFT/Constructive/WilsonStrongCouplingDecayGeneral.lean`
(namespace `PhysProof.WilsonStrongCouplingDecayGeneral`), a leaf importing only
`WilsonStrongCouplingDecay` plus the pin utilities. No frozen file was edited.

## What is proved

- `decayRateGen d β := -log (degreeBound d · activationBound (2β))` and
  `decayRateGen_four_eq_decayRate : decayRateGen 4 β = decayRate β`.
- `degreeBound_pos_of_two_le`, `degreeBound_real_pos_of_two_le`, and the value
  lemmas `degreeBound_two/three/four = 4/12/20`.
- Derived thresholds (from `activationBound β ≤ 2β`, never asserted):
  `small_coupling_of_lt_threshold` (`β < 1/(4·degreeBound d)` gives ratio `< 1`) and
  `small_coupling_half_of_le_threshold` (`β ≤ 1/(8·degreeBound d)` gives ratio `≤ 1/2`).
  At `d = 4` these are exactly `1/80` and `1/160` (controls in the file).
- `geometric_eq_exp_rateGen`, `ratio_pos`, `decayRateGen_pos`.
- `abs_covariance_general_exponential`: `|cov| ≤ 2·MF·MG·|touching S|·q/(1 − D q) · exp(−decayRateGen d β · m)`.
- `general_prefactor_le`: on `[0, 1/(8·degreeBound d)]` the prefactor is at most
  `2·K·(2(d−1))/degreeBound d` (= `3K/5` at `d = 4`, matching `four_prefactor_le`).
- `abs_covariance_general_uniform`: rate `log 2`, prefactor uniform in rank and
  volume, zero-coupling endpoint included via `covariance_zero_coupling`.

All 14 theorems carry `assert_pure_kernel`; 11 of them also carry
`assert_no_sorry` (the three one-line `decide` value lemmas
`degreeBound_two/three/four` are pinned by `assert_pure_kernel` only). The five
`#print axioms` lines show only `propext, Classical.choice, Quot.sound`.

## What is NOT claimed

Finite torus, fixed `L`, strong coupling only. No infinite-volume or continuum
limit, no spectral or transfer-matrix statement, no mass gap, no covariance
positivity. `d ≤ 1` is excluded because `degreeBound d = 0` by ℕ truncation
makes `decayRateGen d β = 0`; the control `example : decayRateGen 1 β = 0`
records this so no positivity statement can be closed vacuously.

## Receipt

`validation.json` (fields per the coordination contract) and
`build-WilsonStrongCouplingDecayGeneral.log.gz` (gzip of the wrapper's full
`.last-build-output`; sha256 in `validation.json`). Build exit 0,
`Build completed successfully (3367 jobs)`, zero warnings on the new file.

## Integrator request

Add `import PhysProof.Physics.QFT.Constructive.WilsonStrongCouplingDecayGeneral`
to `PhysProof.lean` next to the existing `WilsonStrongCouplingDecay` import.
