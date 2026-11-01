# Re-verification of the 2026-10-17 review items (2026-10-26)

Live tree: `origin/main` `ba5f0cd1e`. One reader per group re-checked each item. Items it marked OPEN or PARTIAL then went to an adversarial skeptic (Lean items: one skeptic per item; record items: one skeptic per group, see `integrator-record-followups.md`). The skeptic checks of FIXED batches were cut off by a usage limit for four groups; those FIXED verdicts rest on the reader alone, and the table says so.

Disposition key: **main** = fixed on `claude/honesty-loose-ends-2026-10-26` (submitted); **main (freed)** = fixed in a file that was reserved by a paused Lean 4.36 task until 2026-10-31, now also on the submitted branch; **integrator** = record followup or store regeneration, texts in `integrator-record-followups.md`; **decision** = needs Mischa.

## Wilson review: WilsonOSTransferKernel, WilsonTransferSquareRoot

| Item | File | Reader verdict | Skeptic | Disposition |
|---|---|---|---|---|
| W-M1 | PhysProof/Physics/QFT/Constructive/WilsonOSTransferKernel.lean | FIXED | batch check: disputed, see notes | already fixed on main |
| W-G4-3 | PhysProof/Physics/QFT/Constructive/WilsonOSTransferKernel.lean | FIXED | batch check: disputed, see notes | already fixed on main |
| W-G4-4 | PhysProof/Physics/QFT/Constructive/WilsonOSTransferKernel.lean | FIXED | batch check: disputed, see notes | already fixed on main |
| W-G4-5 | PhysProof/Physics/QFT/Constructive/WilsonOSTransferKernel.lean | PARTIAL | confirmed | main (freed; applied-modified) |
| W-G4-7 | PhysProof/Physics/QFT/Constructive/WilsonOSTransferKernel.lean | FIXED | batch check: disputed, see notes | already fixed on main |
| W-M3 | META/wilson-transfer-sqrt-2026-10-15/report.md | PARTIAL | confirmed | integrator (correction note text in integrator-record-followups.md) |
| W-G5-8 | PhysProof/Physics/QFT/Constructive/WilsonTransferSquareRoot.lean | FIXED | batch check: disputed, see notes | already fixed on main |
| ALIASES-0be2e5843 | PhysProof/Physics/QFT/Constructive/WilsonOSTransferKernel.lean | FIXED | batch check: disputed, see notes | already fixed on main |
| W1-NF1 | PhysProof/Physics/QFT/Constructive/WilsonTransferSquareRoot.lean | OPEN | confirmed | skipped (`section X` / `end X` lines are code tokens, not docstrings or comments, so this edit is outside the rules and would fai) |
| W1-NF2 | PhysProof/Physics/QFT/Constructive/WilsonTransferSquareRoot.lean | OPEN | confirmed | main (freed; applied-modified) |

Batch skeptic on FIXED items: W-M1: PARTIAL; W-G4-3: FIXED; W-G4-4: FIXED; W-G4-7: FIXED; W-G5-8: FIXED; ALIASES-0be2e5843: FIXED

## Wilson review: L2 square root, spectral decay, rectangle tower, grid

| Item | File | Reader verdict | Skeptic | Disposition |
|---|---|---|---|---|
| W-M4 | PhysProof/Physics/QFT/Constructive/WilsonTransferL2SquareRoot.lean | FIXED | not checked (usage limit) | already fixed on main |
| W-G6-1/G8-3 | PhysProof/Physics/QFT/Constructive/WilsonTransferL2SquareRoot.lean | FIXED | not checked (usage limit) | already fixed on main |
| W-G6-3 | PhysProof/Physics/QFT/Constructive/WilsonTransferL2SquareRoot.lean | FIXED | not checked (usage limit) | already fixed on main |
| W-G6-5 | JOURNAL/session-964.md (record); Lean: WilsonTransferL2SquareRoot.lean | PARTIAL | confirmed | integrator |
| W-G6-6 | PhysProof/Physics/QFT/Constructive/WilsonTransferL2SquareRoot.lean | OPEN | confirmed | main (freed; applied-modified) |
| W-G5-5 | PhysProof/Physics/QFT/Constructive/SpectralCorrelationDecay.lean | FIXED | not checked (usage limit) | already fixed on main |
| W-G5-7 | PhysProof/Physics/QFT/Constructive/SpectralCorrelationDecay.lean | PARTIAL | confirmed | decision |
| W-G3-RT-1 | PhysProof/Physics/QFT/Constructive/WilsonEvenTorusRectangleTower.lean | FIXED | not checked (usage limit) | already fixed on main |
| W-G7-2 | PhysProof/Targets/GridIsoperimetry.lean | FIXED | not checked (usage limit) | already fixed on main |
| W-G1-1 | PhysProof/Physics/QFT/Constructive/WilsonEvenTorusReflection.lean | OPEN | confirmed | main (freed; applied-modified) |
| NF-1 | PhysProof/Physics/QFT/Constructive/WilsonTransferL2SquareRoot.lean | OPEN | confirmed | main (freed; applied) |
| NF-2 | JOURNAL/session-965.md | OPEN | confirmed | integrator |
| NF-3 | PhysProof/Targets/GridIsoperimetry.lean | OPEN | confirmed | main (applied-modified) |

## Wilson review: journals, events, .sorry-db

| Item | File | Reader verdict | Skeptic | Disposition |
|---|---|---|---|---|
| W-M2 | JOURNAL/session-958.md; JOURNAL/session-960.md; JOURNAL/session-964.md | PARTIAL | confirmed | integrator |
| W-M5 | JOURNAL/events/960/4bbcfde8-c2e8-45d6-a711-f3d10e17da25.json; JOURNAL/ | PARTIAL | narrowed | decision |
| W-G5-4 | JOURNAL/session-958.md; heartbeats.md (HB 744, HB 754); JOURNAL/events | PARTIAL | confirmed | integrator |
| W-G7-3 | JOURNAL/session-964.md | FIXED | not checked (usage limit) | already fixed on main |
| W-G2EL-2/G4-6 | JOURNAL/session-957.md; META/even-torus-os-transfer-2026-10-16/validat | PARTIAL | confirmed | integrator |
| W-G3-RT-1-rec | JOURNAL/session-957.md; heartbeats.md (HB 743); JOURNAL/events/957/f80 | PARTIAL | confirmed | integrator |
| W-G6-4/G8-4 | .sorry-db | PARTIAL | narrowed | decision |
| N1-corrections-misdescribe-modules | JOURNAL/session-958.md; JOURNAL/continuity/s958-event-32c406f0-transfe | OPEN | confirmed | integrator |
| N2-s957-phantom-names-in-correction | JOURNAL/session-957.md; JOURNAL/continuity/s957-heartbeat-743-overclai | OPEN | confirmed | integrator |
| N3-s956-authorship-followups-target-nonexistent-events | JOURNAL/continuity/s956-event-*-authorship-followup-s967.json (7 files | OPEN | narrowed | integrator |
| N4-s964-fabricated-attempt-logs | JOURNAL/session-964.md | OPEN | confirmed | integrator |
| N5-s958-rectangle-attribution | JOURNAL/session-958.md | OPEN | confirmed | integrator |
| N6-s957-capsule-hpsd | JOURNAL/continuity/s957-wilson-transfer-review-followup-capsule.json | OPEN | narrowed | integrator |

## Wilson review: stores, roads, queue, authorship, scripts

| Item | File | Reader verdict | Skeptic | Disposition |
|---|---|---|---|---|
| W-M6 | data/progress-evidence.json | FIXED | not checked (usage limit) | already fixed on main |
| W-ROAD | .roads.json | FIXED | not checked (usage limit) | already fixed on main |
| W-QUEUE | CLAUDE.md | FIXED | not checked (usage limit) | already fixed on main |
| W-DET | .degenerate-witness-report.json | PARTIAL | confirmed | integrator |
| W-STRAT | .strategy-index.json | FIXED | not checked (usage limit) | already fixed on main |
| W-GLOSS | dashboard/src/data/glossary-coverage.json | FIXED | not checked (usage limit) | already fixed on main |
| W-AUTH | JOURNAL/continuity/s956-event-*-authorship-followup-s967.json | PARTIAL | narrowed | integrator |
| W-UV | scripts/build-unified-validation.py | FIXED | not checked (usage limit) | already fixed on main |
| NEW-1 | JOURNAL/session-958.md | OPEN | confirmed | integrator |
| NEW-2 | JOURNAL/continuity/s957-wilson-transfer-review-followup-capsule.json | OPEN | confirmed | integrator |
| NEW-3 | data/progress-evidence.json | OPEN | confirmed | integrator (store; text in integrator-record-followups.md) |
| NEW-4 | data/progress-evidence.json | OPEN | confirmed | integrator (store/script; text in integrator-record-followups.md) |
| NEW-5 | META/science-reference-repair-2026-10-14/validation-build.json | OPEN | narrowed | integrator |
| NEW-6 | JOURNAL/session-956.md | OPEN | confirmed | decision |

## Schwartz review: Lean

| Item | File | Reader verdict | Skeptic | Disposition |
|---|---|---|---|---|
| S-F01 | PhysProof/Physics/QFT/Axioms/SchwartzTestFunctions.lean | FIXED | batch check: confirmed | already fixed on main |
| S-F02 | PhysProof/Physics/QFT/Axioms/SchwartzTestFunctions.lean | FIXED | batch check: confirmed | already fixed on main |
| S-F03 | PhysProof/Physics/QFT/Axioms/SchwartzTestFunctions.lean | FIXED | batch check: confirmed | already fixed on main |
| S-F04/F09 | PhysProof/Physics/QFT/Axioms/SchwartzTestFunctions.lean | FIXED | batch check: confirmed | already fixed on main |
| S-F05 | PhysProof/Physics/QFT/Axioms/SchwartzTestFunctions.lean | FIXED | batch check: confirmed | already fixed on main |
| S-F06 | PhysProof/Physics/QFT/Axioms/SchwartzTestFunctions.lean | FIXED | batch check: confirmed | already fixed on main |
| S-F07 | PhysProof/Physics/QFT/Axioms/SchwartzTestFunctions.lean | FIXED | batch check: confirmed | already fixed on main |
| S-F08/C04 | PhysProof/Physics/QFT/Axioms/SchwartzTestFunctions.lean; PhysProof/Phy | FIXED | batch check: confirmed | already fixed on main |
| S-C01 | PhysProof/Physics/QFT/Axioms/SchwartzTestFunctions.lean | FIXED | batch check: confirmed | already fixed on main |
| S-C06 | PhysProof/Physics/QFT/Axioms/SchwartzTestFunctions.lean | FIXED | batch check: confirmed | already fixed on main |
| S-DIR | DIRECTIVES.md | PARTIAL | confirmed | decision (DIRECTIVES.md rationale wording; text in integrator-record-followups.md) |
| S-SPC | PhysProof/Physics/QFT/Axioms/SchwartzPositiveControls.lean | FIXED | batch check: confirmed | already fixed on main |
| N2-bosonic-label | PhysProof/Physics/QFT/Axioms/SchwartzTestFunctions.lean | OPEN | confirmed | main (freed; applied) |
| N3-OS-adjectives | PhysProof/Physics/QFT/Axioms/SchwartzTestFunctions.lean | OPEN | confirmed | main (freed; applied-modified) |
| N4-ReflPos-OS2-label | PhysProof/Analysis/FunctionalIntegral/ReflectionPositivity.lean | OPEN | confirmed | main (applied-modified) |
| N5-ReflPos-physical-Hilbert | PhysProof/Analysis/FunctionalIntegral/ReflectionPositivity.lean | OPEN | confirmed | main (applied) |
| N6-ReflPos-stale-narrative | PhysProof/Analysis/FunctionalIntegral/ReflectionPositivity.lean | OPEN | confirmed | main (applied-modified) |
| N7-ReflPos-translation-direction | PhysProof/Analysis/FunctionalIntegral/ReflectionPositivity.lean | OPEN | confirmed | main (applied-modified) |

## Schwartz review: records

| Item | File | Reader verdict | Skeptic | Disposition |
|---|---|---|---|---|
| S-F11 | JOURNAL/session-963.md; heartbeats.md (HB 749, HB 750); JOURNAL/sessio | FIXED | batch check: disputed, see notes | already fixed on main |
| S-F12 | JOURNAL/session-963.md; JOURNAL/session-964.md; heartbeats.md; JOURNAL | FIXED | batch check: disputed, see notes | already fixed on main |
| S-F13 | .sorry-db; JOURNAL/session-965.md; JOURNAL/session-964.md | FIXED | batch check: disputed, see notes | already fixed on main |
| S-F14 | CLAUDE.md; JOURNAL/session-967.md; JOURNAL/continuity/s967-session-cap | FIXED | batch check: disputed, see notes | already fixed on main |
| S-F16 | JOURNAL/continuity (decision s920-ostheory-test-function-restatement); | FIXED | batch check: disputed, see notes | already fixed on main |
| S-F17 | JOURNAL/session-960.md .. session-967.md | FIXED | batch check: disputed, see notes | already fixed on main |
| S-F18 | JOURNAL/session-967.md; heartbeats.md (HB 753); JOURNAL/continuity/s96 | FIXED | batch check: disputed, see notes | already fixed on main |
| S-F19 | JOURNAL/events/966/f0c08598-9550-48e7-8ae0-c9dfc8e5d0e4.json; JOURNAL/ | FIXED | batch check: disputed, see notes | already fixed on main |
| S-C02 | heartbeats.md (HB 753); JOURNAL/session-967.md; s967/s966 capsules; ev | FIXED | batch check: disputed, see notes | already fixed on main |
| S-C03 | JOURNAL/session-966.svg; JOURNAL/session-966.mobile.svg; JOURNAL/sessi | FIXED | batch check: disputed, see notes | already fixed on main |
| S-F15/F22 | JOURNAL/session-964.md; JOURNAL/session-967.md; JOURNAL/events/964/6cc | FIXED | batch check: disputed, see notes | already fixed on main |
| NF-S2-01 | JOURNAL/session-961.md .. session-967.md; JOURNAL/session-966.svg, ses | OPEN | confirmed | integrator |
| NF-S2-02 | .sorry-db | OPEN | confirmed | integrator |
| NF-S2-03 | JOURNAL/events/967/ffa05770-df4d-431e-ac32-686134b4fe6a.json | OPEN | confirmed | integrator |
| NF-S2-04 | JOURNAL/session-960.md, session-961.md, session-963.md, session-965.md | OPEN | confirmed | integrator |

Batch skeptic on FIXED items: S-F11: FIXED; S-F12: FIXED; S-F13: PARTIAL; S-F14: FIXED; S-F16: FIXED; S-F17: PARTIAL; S-F18: FIXED; S-F19: FIXED; S-C02: FIXED; S-C03: FIXED; S-F15/F22: FIXED

## Schwartz fix-forward (2026-10-19) leftovers

| Item | File | Reader verdict | Skeptic | Disposition |
|---|---|---|---|---|
| S3-a | JOURNAL/events/968/2615a0de-f4d9-442b-b75c-b4358123d51c.json; heartbea | PARTIAL | confirmed | integrator |
| S3-b | JOURNAL/session-969.md; heartbeats.md (HB 757); JOURNAL/events/969/{0e | PARTIAL | narrowed | integrator |
| S3-c | JOURNAL/session-967.md; JOURNAL/continuity/s968-heartbeat-755-audit-fo | FIXED | not checked (usage limit) | already fixed on main |
| S3-d | JOURNAL/session-968.md; JOURNAL/continuity/s968-session-capsule.json;  | PARTIAL | narrowed | integrator |
| S3-e | JOURNAL/events/968/0cd92ea4-bc4b-4fc6-9488-c0daf576508a.json | PARTIAL | confirmed | integrator |
| S3-f | JOURNAL/session-963.md; JOURNAL/session-966.md; JOURNAL/session-967.md | PARTIAL | confirmed | integrator |
| S3-g | JOURNAL/session-957.md | FIXED | not checked (usage limit) | already fixed on main |
| S3-h | .strategy-index.json | FIXED | not checked (usage limit) | already fixed on main |
| S3-i | git commits c561a62ec..ce04cec0d; JOURNAL/events/{968/756d7781,969/ee4 | PARTIAL | narrowed | integrator |
| S3-M1 | scripts/build-proof-atlas.py; docs/DASHBOARD-GUIDE.md | OPEN | confirmed | decision |
| S3-M2 | scripts/push-dashboard.sh; dashboard/src/api/routes.js | OPEN | confirmed | decision |
| S3-M3 | JOURNAL/events/* (glossary_coverage_gap); dashboard/src/data/glossary- | OPEN | confirmed | decision |
| S3-M4 | git common dir physproof-coordination/registry.json (read-only) | FIXED | not checked (usage limit) | already fixed on main |
| S3-N1 | JOURNAL/session-967.md; JOURNAL/session-968.md; JOURNAL/continuity/s97 | OPEN | confirmed | integrator |
| S3-N2 | JOURNAL/continuity/s978-heartbeat-757-verification-followup.json; JOUR | OPEN | confirmed | integrator |
| S3-N3 | JOURNAL/continuity/s978-heartbeat-757-verification-followup.json; JOUR | OPEN | narrowed | integrator |
| S3-N4 | JOURNAL/session-967.md; JOURNAL/continuity/s978-heartbeat-755-verifica | OPEN | narrowed | integrator |
| S3-N5 | JOURNAL/continuity/s978-heartbeat-756-verification-followup.json; JOUR | OPEN | confirmed | integrator |
| S3-N6 | JOURNAL/session-978.md; JOURNAL/continuity/s978-session-capsule.json;  | OPEN | confirmed | integrator |
| S3-N7 | JOURNAL/events/979..1000/*; git commits for sessions 982-1005 | OPEN | narrowed | integrator |

## Status drift: SchrodingerEquation and a tree-wide sweep

| Item | File | Reader verdict | Skeptic | Disposition |
|---|---|---|---|---|
| D-SCH | PhysProof/Physics/Quantum/SchrodingerEquation.lean | OPEN | confirmed | main (freed; applied-modified) |
| D-SWEEP | PhysProof/**/*.lean | OPEN | confirmed | main (the sweep entry; its D-SWEEP-NN children carry the fixes) |
| D-SCH-NF1 | PhysProof/Physics/Quantum/SchrodingerEquation.lean | OPEN | confirmed | main (freed; applied) |
| D-SCH-NF2 | PhysProof/Physics/Quantum/SchrodingerEquation.lean | OPEN | confirmed | main (freed; applied-modified) |
| D-SCH-NF3 | PhysProof/Physics/Quantum/SchrodingerEquation.lean | OPEN | confirmed | main (freed; applied-modified) |
| D-SCH-NF4 | PhysProof/Physics/Quantum/SchrodingerEquation.lean | PARTIAL | corrected | main (freed; applied-modified) |
| D-SWEEP-01 | PhysProof/Physics/QFT/FreeField/ScalarField.lean | OPEN | confirmed | main (freed; applied-modified) |
| D-SWEEP-02 | PhysProof/Axioms/MathLibDebt.lean | OPEN | confirmed | main (applied) |
| D-SWEEP-03 | PhysProof/Mathlib/HilbertTensorProduct.lean | OPEN | confirmed | main (applied-modified) |
| D-SWEEP-04 | PhysProof/Physics/QFT/FreeField/FockSpace.lean | OPEN | confirmed | main (freed; applied-modified) |
| D-SWEEP-05 | PhysProof/Physics/QFT/Axioms/HaagKastler.lean | OPEN | confirmed | main (freed; applied-modified) |
| D-SWEEP-06 | PhysProof/Physics/CondensedMatter/CrystalLattice.lean | OPEN | confirmed | main (applied-modified) |
| D-SWEEP-07 | PhysProof/Targets/GrandUnification.lean | OPEN | confirmed | main (freed; applied-modified) |
| D-SWEEP-08 | PhysProof/Targets/SpectralGapHierarchy.lean | OPEN | confirmed | main (applied-modified) |
| D-SWEEP-09 | PhysProof/Targets/SpectralGapUndecidability.lean | OPEN | confirmed | main (freed; applied-modified) |
| D-SWEEP-10 | PhysProof/Targets/MassGapFromLattice.lean | OPEN | confirmed | main (freed; applied-modified) |
| D-SWEEP-11 | PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean | OPEN | confirmed | main (applied-modified) |
| D-SWEEP-12 | PhysProof/Foundations/AlgorithmicInfo/KolmogorovComplexity.lean | OPEN | confirmed | main (applied-modified) |
| D-SWEEP-13 | PhysProof/Analysis/FunctionalIntegral/GaussianMeasure.lean | OPEN | confirmed | main (freed; applied-modified) |
| D-SWEEP-14 | PhysProof/Foundations/ItFromBit/GapDetector.lean | OPEN | confirmed | main (applied-modified) |
| D-SWEEP-15 | PhysProof/Physics/CondensedMatter/TightBinding.lean | OPEN | confirmed | main (applied-modified) |
| D-SWEEP-16 | PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean | OPEN | confirmed | main (freed; applied-modified) |
| D-SWEEP-17 | PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean | OPEN | confirmed | main (applied-modified) |
| D-SWEEP-18 | PhysProof/Foundations/ItFromBit/HardwareInTheLoop.lean | OPEN | confirmed | main (applied-modified) |
| D-SWEEP-19 | PhysProof/Physics/CondensedMatter/BlochTheory.lean | OPEN | confirmed | main (applied-modified) |
| D-SWEEP-20 | PhysProof/Axioms/MathLibDebt.lean | OPEN | confirmed | main (applied-modified) |
| D-SWEEP-21 | PhysProof/Physics/Quantum/CoulombDomain.lean; CoulombSchwartzOperator. | OPEN | confirmed | main (freed; applied) |
| D-SWEEP-22 | PhysProof/Analysis/HilbertSchmidt.lean | PARTIAL | confirmed | main (applied) |
| D-SWEEP-23 | PhysProof/Analysis/UnboundedOperator/DiagonalPVMOnHilbertBasis.lean | OPEN | confirmed | main (freed; applied-modified) |

