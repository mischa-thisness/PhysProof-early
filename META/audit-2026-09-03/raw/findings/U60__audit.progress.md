# U60 — Validation/ParticlePhysics (part 2) — COMPLETE

## DONE (read in full, line by line)
- PhysProof/Validation/ParticlePhysics/SpectralTest.lean (658 lines)
- PhysProof/Validation/ParticlePhysics/TopQuarkTest.lean (417 lines)
- PhysProof/Validation/ParticlePhysics/WBosonTest.lean (521 lines)

## Machine state checked
- mechanical-baseline.txt: NO detector leads for any of the three files.
- .sorry-db: zero records for all three files (856 records scanned).
- .axiom-closure-census.json: zero `impure` entries for all three modules.
- .refuted-axioms.json: no carrier in this unit.
- No `axiom`, no `native_decide`, no `sorry` token in the unit.

## Probes run (scratchpad/agents/U60/)
- p1.lean — energy_ratio without hn1/hn2 compiles (unused-hyp confirmed); #print axioms x6 all pure.
- p2.lean — exact residual of rydbergFrequency_matches_derived conjunct 4 is < 2e4 Hz
  (docstring claims ~4.5e6); strengthened energy_ratio_1s_2s compiles; CMS/ATLAS overlap
  witness compiles; #print axioms x6 all pure.
- python3 exact-Fraction recomputation of every numeric docstring claim in the unit.

## FINDINGS: 15 (2 major, 9 minor, 4 enhancement) in U60__audit.jsonl

## OPEN QUESTIONS (handed on, not defects in this unit)
- FundamentalConstantsTest `rydberg_constant` is tagged Dimension.dimensionless while
  SpectralTest's frequency measurements were retagged to Dimension.frequency; the
  cross-epoch wire `rydberg_mInverse_c_exact_gap` multiplies the dimensionless-tagged
  m^-1 literal by a bare c. No type-level claim is made, so not filed as a defect here,
  but the two files disagree about the rate-tag standard.
- FundamentalConstantsTest:524 docstring attributes `electron_mass_mev` to PDG 2024 while
  ParticleZooTest:327 encodes it as CODATA 2022 (s738 refresh). Out of unit.
- Awareness/Empirical.lean:183,210 carry the same stale Parthey attribution as finding 003.
