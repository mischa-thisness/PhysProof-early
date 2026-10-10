# Pending hydrogen integration: glossary evidence note

Read-only comparison on 2026-10-10 against the frozen 611-entry glossary. The inspected worktree was `/home/mischa/.codex/worktrees/experimental-validation-expansion/PhysProof`, at `cf254fef2d2228b35102d46bfb21ca3358ecefdc`. It had advanced beyond the requested `15c2a70e6`; no Lean or validation-manual changes occurred between that commit and the inspected HEAD. This note establishes source inspection, not publication, compilation or independent kernel replay.

**No existing glossary definition was made inaccurate by this extension.** The current `coulomb-hamiltonian` entry already separates hydrogen formulas, operator-domain results and relativistic models. `certified-approximation`, `consistent-with`, `testable-prediction`, `experimental-tension` and `validation-omnibus` retain the necessary model, interval and provenance limits. No current glossary source reference points to the relocated hydrogen enclosure module.

If this branch is integrated, four genuinely missing concepts merit entries. The title/matching-form inventory contains none of them:

| Proposed ID | Necessary content and evidence |
|---|---|
| `reduced-mass` | Define μ = mₑmₚ/(mₑ+mₚ), with the source's dimensionless μ/mₑ = ρ/(1+ρ). Distinguish a common scale from state-dependent corrections. `CoulombFiniteMass.lean:32–38`. |
| `finite-mass-correction` | Explain the explicitly retained finite-mass energy terms, their connection to the derived one-body energy, and the separate omitted recoil/radiative/nuclear-size terms. The source does not derive the full two-body spectrum or full recoil. `CoulombFiniteMass.lean:14–21,35–59`. |
| `fine-structure-centroid` | Explain the specified 1:2 average of 6P₁/₂ and 6P₃/₂, and cancellation of this displayed angular term only. Do not imply all spin-dependent, hyperfine or recoil corrections cancel. `CoulombFiniteMass.lean:65–75`. |
| `omitted-correction-budget` | Explain a necessary constraint on δ₂₆ − R·δ₁₂ after eliminating a common scale. It is neither a prediction of each missing correction nor a proved physical remainder bound. `HydrogenRecoilTest.lean:59–82`. |

Precise future matching forms should include “reduced mass,” “finite-mass correction,” “quadratic mass correction,” “fine-structure centroid,” and “omitted correction budget.” Avoid assigning the generic word “recoil” to this restricted truncation, or the generic word “centroid” to its particular spectroscopic convention. A short optional clarification to `certified-approximation` could say that a certified numerical/model enclosure does not automatically bound omitted physical terms; its current definition is not false.

The new theorem `hydrogen_quadratic_mass_shift` encloses the calibrated shift in [−5.148, −5.142] MHz. `hydrogen_omitted_terms_must_meet_budget` requires the combined omitted contribution to lie in [1.067167, 1.067171] GHz under its explicit input boxes. These are the final theorem endpoints, rather than the tighter exploratory central estimates in early research notes. The implementation retains a positive first-line fitting witness and reuses the existing adjusted mass measurement; it adds no independent observation. The endpoint widths bound numerical/input variation, not the physical truncation remainder or a statistical confidence level.

The [CODATA 2022 primary source, Eq. 30 and sections III.1.1–III.1.2](https://arxiv.org/html/2409.03787v1#S3.SS1.SSS1) was inspected. Its displayed finite-mass formula includes an ellipsis and treats additional relativistic recoil separately. This supports the vocabulary distinction; it is not a claim that all physical remainder terms were independently recalculated for this note.

Inspected source hashes:

- `PhysProof/Physics/Quantum/CoulombFiniteMass.lean`: `79053c1101f7ddaa7ad8bd34a1075714a6ec1d204ac914bdfcf4969da500fe3b`
- `PhysProof/Validation/ParticlePhysics/HydrogenRecoilEnclosure.lean`: `99760de3b216477898e1fadd7c48f906ef8568acc6f915b0554e972bb1ae8bad`
- `PhysProof/Validation/ParticlePhysics/HydrogenRecoilTest.lean`: `ff434e8c2e26f1bb10453122a0842d94751618c4ce6e1a96b1cfb166a34bf520`
- `PhysProof/Validation/ParticlePhysics/Hydrogen2026Test.lean`: `f58ba12c2824349be89f6b0d7b00ca2bd5d94455a527c780cc822c90ebcaa7f9`
- `docs/VALIDATION-AS-PROOF.md`: `1ca44580950cb0e1dcdc50e626504b97b271bea93869d5413d4fcf11c0f5b658`

No canonical glossary, coverage map, Lean source, historical record or publication state was edited.
