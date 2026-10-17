# claude-wilson-decay-rate-2026-10-16

M3 brick: `strongCouplingDecayRate β : ℝ≥0∞`, the supremum in the extended
nonnegative reals of every real rate `r` for which the M2 uniform covariance
bound (`abs_covariance_four_uniform`) holds with `r` in place of `log 2` and
the pinned prefactor `MF * MG * (3 * S.card / 5)`.

File: `PhysProof/Physics/QFT/Constructive/WilsonStrongCouplingDecayRate.lean`
(new leaf module; imports only M2 and the two guard utilities).

Proved (all `assert_no_sorry` + `assert_pure_kernel`, standard axioms only):

- `ValidDecayRate β r` — the M2 hypothesis class at `K := S.card`, rate `r`.
- `validDecayRate_antitone`, `validDecayRate_four_log_two` (`0 ≤ β ≤ 1/160`),
  `validDecayRate_zero` (`β = 0`, every `r`).
- `strongCouplingDecayRate β := ⨆ (r) (_ : ValidDecayRate β r), ENNReal.ofReal r`.
- `ofReal_le_strongCouplingDecayRate`, `log_two_le_strongCouplingDecayRate`,
  `strongCouplingDecayRate_pos`, `strongCouplingDecayRate_le_iff`,
  `strongCouplingDecayRate_zero` (`= ⊤`).
- Optional: `validDecayRate_decayRate`, `decayRate_le_strongCouplingDecayRate`
  relating the explicit M2 real rate on `0 < β ≤ 1/160`.

Not claimed: mass gap, spectral gap, transfer-matrix quantity, the referent of
`latticeGapSurvivesContinuumLimit_unconditional` or `uv_stability`, any
infinite-volume or continuum limit, physical-distance conversion, finiteness
(`≠ ⊤`) at positive coupling, or anything for `β` outside `[0, 1/160]`.

Build: `LAKE_NO_EMIT=1 bash scripts/lake-build.sh
PhysProof.Physics.QFT.Constructive.WilsonStrongCouplingDecayRate`, exit 0.
Receipt: `validation.json`; log: `build-WilsonStrongCouplingDecayRate.log.gz`.

Integrator: add the root import to `PhysProof.lean` next to line 370.
