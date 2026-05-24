# Papers coverage audit — 2026-05-23

**241 nodes** audited across three surfaces. Source data:
`.sorry-db`, `.papers-db`, `.references-db`, `docs/pillar-criteria.json`,
`Papers/modules/*.html`, `.papers-render-audit.json` (if present).

---

## Surface 1 — literature citations

- **Wide (any literature signal)**: 241 / 241
- **Narrow (`links[type=paper]` only)**: 225 / 241
- has textbook/book link: 40
- has arxiv URL anywhere: 148
- has `ref` string: 235
- has `.references-db` entry: 231
- **missing paper link (narrow)**: 16
- **missing all literature (wide)**: 0

## Surface 2 — modal paper popup

- has `.papers-db` entry: 228 / 241
- has rendered `Papers/modules/*.html`: 228 / 241
- covered by bespoke pillar paper: 86 / 241
- **modal loadable** (papers-db OR bespoke): 241 / 241
- **not loadable**: 0

## Surface 3 — KaTeX render correctness

- static well-formedness: 228 pass · 0 fail · 13 n/a
- dynamic render (Puppeteer): 0 pass · 0 fail · 241 unknown

_Run `make papers-render-check` to populate dynamic render status._

## Orphan papers (no node)

23 `.papers-db` entries for Lean files no longer in `.sorry-db`. Housekeeping candidates — auto-generator never garbage-collected them.

- `PhysProof/Validation/AsymptoticFreedomTest.lean`
- `PhysProof/Validation/BekensteinTest.lean`
- `PhysProof/Validation/BellTest.lean`
- `PhysProof/Validation/BlackHoleTest.lean`
- `PhysProof/Validation/CMBTest.lean`
- `PhysProof/Validation/CPViolationTest.lean`
- `PhysProof/Validation/CasimirQHETest.lean`
- `PhysProof/Validation/ConstructiveQFTTest.lean`
- `PhysProof/Validation/ElectronGMinus2Test.lean`
- `PhysProof/Validation/GUTTest.lean`
- `PhysProof/Validation/GlueballTest.lean`
- `PhysProof/Validation/GravitationalWaveTest.lean`
- `PhysProof/Validation/HiggsTest.lean`
- `PhysProof/Validation/LambShiftTest.lean`
- `PhysProof/Validation/MuonGMinus2Test.lean`
- `PhysProof/Validation/NeutrinoTest.lean`
- `PhysProof/Validation/QCDTest.lean`
- `PhysProof/Validation/QuarkMassTest.lean`
- `PhysProof/Validation/SpectralTest.lean`
- `PhysProof/Validation/SuperconductorTest.lean`
- `PhysProof/Validation/TeleportationTest.lean`
- `PhysProof/Validation/TopQuarkTest.lean`
- `PhysProof/Validation/WBosonTest.lean`

## Missing modal paper (no `.papers-db`, not in pillar scope)

_(none)_
## Static well-formedness failures

_(none)_

## Missing paper-link citation (narrow Surface 1)

16 nodes have no `links[type=paper]`. Many have textbook / wiki / mathlib links instead — the dashboard References card still renders. This list is the remediation target for **primary-literature** anchoring (arXiv / DOI), not the broader 'any reference' question.

### PhysProof/Foundations/Convention.lean/ — 1

- **convention** — `PhysProof/Foundations/Convention.lean` (textbook, refs-db)

### PhysProof/Foundations/ItFromBit/ — 8

- **bf_compiler** — `PhysProof/Foundations/ItFromBit/Compiler.lean` (refs-db)
- **bf_gap_correctness** — `PhysProof/Foundations/ItFromBit/GapCorrectness.lean` (refs-db)
- **gap_corr_computation** — `PhysProof/Foundations/ItFromBit/GapCorrectnessComputation.lean` (refs-db)
- **gap_corr_frames** — `PhysProof/Foundations/ItFromBit/GapCorrectnessFrames.lean` (refs-db)
- **gap_corr_structure** — `PhysProof/Foundations/ItFromBit/GapCorrectnessStructure.lean` (refs-db)
- **gap_corr_structure_native** — `PhysProof/Foundations/ItFromBit/GapCorrectnessStructureNative.lean` (refs-db)
- **gap_corr_structure_scan_checks** — `PhysProof/Foundations/ItFromBit/GapCorrectnessStructureScanChecks.lean` (refs-db)
- **hardware_in_the_loop** — `PhysProof/Foundations/ItFromBit/HardwareInTheLoop.lean` (refs-db)

### PhysProof/Interactive/Explore.lean/ — 1

- **interactive_explore** — `PhysProof/Interactive/Explore.lean` (refs-db)

### PhysProof/Mathlib/ULiftInnerProduct.lean/ — 1

- **ulift_inner_product** — `PhysProof/Mathlib/ULiftInnerProduct.lean` (refs-db)

### PhysProof/Physics/Classical/ — 1

- **ym_equations** — `PhysProof/Physics/Classical/YangMillsClassical.lean` (textbook, refs-db)

### PhysProof/Physics/QFT/ — 4

- **short_distance** — `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean` (refs-db)
- **local_op_assign** — `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean` (refs-db)
- **stress_tensor** — `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean` (refs-db)
- **clustering** — `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean` (refs-db)

