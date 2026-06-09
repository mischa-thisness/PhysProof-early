# Papers

Paper sources and per-module HTML renders for the PhysProof project.

## Paper sources

Five pillar papers + four standalone papers + two specials. Each has TeX +
refs.bib + build.sh + compiled HTML. Status banners are updated at every
substantive revision; the table at the bottom of this section is the
authoritative ledger.

### Standalone

- **`awareness/`** — *The Participatory Proof* (V2.1, 2026-05-24, EW-2). Introduces the four-condition AWARENESS structural predicate and shows PhysProof satisfies it. Lean anchors: [`PhysProof/Foundations/Awareness/`](../PhysProof/Foundations/Awareness/). Published at [physproof.thisness.us/awareness](https://physproof.thisness.us/awareness). Status: **LIVE · V2.1**.

- **`in-verse-elephant/`** — *The In-Verse Elephant, Compiled* (V1.2, 2026-05-24, EW-3). A reply to Curt Jaimungal's *Reverse Elephant* plenary. Compiles five phenomena (Anamorphosis / Blocked / Cornucopia / Diagonalisation / Phantom) into a machine-checkable correspondence with the five-bucket honest-count classifier. Lean anchors in [`PhysProof/Foundations/Metatheory/`](../PhysProof/Foundations/Metatheory/). Published at [physproof.thisness.us/in-verse-elephant](https://physproof.thisness.us/in-verse-elephant). Status: **LIVE · V1.2**.

- **`quantum-cyclic-universe/`** — *Quantum Cyclic Universe* (V1, 2026-06-03). A balanced, honest companion to [arXiv:2605.30405](https://arxiv.org/abs/2605.30405) (Carroll-Diachenko-Dulani 2026). Kernel-checks the periodicity/entropy core of the quantum cyclic cosmology (wavefunction periodicity, irrational-period impossibility, second-quantized-Boltzmann periodicity, and a non-empty Big-Bounce safe window) while preserving the paper's conjectural spacetime-emergence map as a named open gap rather than asserting it. Lean anchors in [`PhysProof/Physics/Cosmology/CyclicUniverse/`](../PhysProof/Physics/Cosmology/CyclicUniverse/) (5 files) + [`PhysProof/Validation/CosmologyGravity/CyclicUniverseTest.lean`](../PhysProof/Validation/CosmologyGravity/CyclicUniverseTest.lean). Status: **LIVE · V1**.

- **`chiang-reply/`** — *The Deepfake Medium, Compiled* (V1, 2026-06-04). A stress test of the AWARENESS predicate against Ted Chiang's *No, Artificial Intelligence Is Not Conscious* (The Atlantic, 2026-06-03). Compiles the essay into eight charges and a four-valued verdict map; the distribution (4 conceded-in-advance · 2 self-applied · 1 closed-with-open-weightiness · 1 open-tension) is the thesis — Chiang attacks claims AWARENESS never made, except the first-person voice, which genuinely lands and stays open. Single Lean anchor [`PhysProof/Foundations/Metatheory/ChiangTest.lean`](../PhysProof/Foundations/Metatheory/ChiangTest.lean) (zero axioms; two permanent sorrys `first_person_voice_tension`, `structural_weightiness_gap`). Published at [physproof.thisness.us/chiang-reply](https://physproof.thisness.us/chiang-reply). Status: **LIVE · V1**.

- **`compression-intelligence/`** — *Compression Is Intelligence, Compiled* (V1, 2026-06-08). A reply to 3Blue1Brown's *Reinventing Entropy | Compression & Intelligence* that compiles the video's information theory into kernel-checkable Lean and sorts its claims. The high-proven-content inverse of the Chiang reply: the video named a hole in the library (no classical Shannon entropy), so we **built it** — the new sorry-free, axiom-free subtree [`PhysProof/Foundations/InformationTheory/`](../PhysProof/Foundations/InformationTheory/) (ShannonEntropy, CrossEntropyKL, SourceCoding) proves entropy, the discrete Gibbs inequality, and the **complete noiseless source-coding theorem** H ≤ L < H+1 (achievability + converse). The anchor [`PhysProof/Foundations/Metatheory/CompressionIntelligence.lean`](../PhysProof/Foundations/Metatheory/CompressionIntelligence.lean) sorts eight claims into five dispositions (4 provenInHouse · 1 trueIdentityModelingClaim · 1 statedCorrespondence · 1 empiricallyCorrelated · 1 permanentGap); zero axioms, three permanent sorrys (`compression_is_not_understanding`, `optimal_compressor_unrealizable`, `loss_minimization_is_not_agency`). Published at [physproof.thisness.us/compression-intelligence](https://physproof.thisness.us/compression-intelligence). Status: **LIVE · V1**.

### Pillar papers (5-pillar attack strategy, see `docs/STRATEGY.md`)

- **`yang-mills/`** — *Yang-Mills Mass Gap — A Constructive Approach* (s447, 296 KB self-contained HTML, 13 sections, 109-node Figure 1, 38 bib entries). The first pillar paper. Status: **LIVE · V1 · published at [physproof.thisness.us/yang-mills](https://physproof.thisness.us/yang-mills)**.

- **`bootstrap/`** — *Digital Physics Bootstrap: It from Bit, Compiled*. Builds the It-from-Bit thesis from the 102-character Brainfuck gap detector. Status: **predraft · CHAPTER-PLAN v1 + 5/5 audits complete · drafting deferred**.

- **`gup/`** — *Generalized Uncertainty Principle and the Mass Gap*. Connects the GUP cutoff to Yang-Mills' mass gap. Status: **predraft · §11 reframe required · CHAPTER-PLAN v1**.

- **`riemann/`** — *Riemann Hypothesis as a Spectral-Bridge Theorem*. Two-track plan (random-matrix and Selberg-zeta). Status: **predraft · §10.5 honest framing · CHAPTER-PLAN v1**.

### Specials

- **`theorem-shorts/`** — Single-theorem one-pagers for citation-stable extraction (one HTML per landed unconditional companion or proved capstone). Status: **growing · regenerated session-by-session**.

- **`validation-as-proof/`** — *Validation as Proof* memo (hyperresearch deep-dive output). Status: **draft · companion to docs/VALIDATION-AS-PROOF.md**.

### Status ledger

| Paper | Latest version | Date | Lean anchors | Deploy |
|-------|----------------|------|--------------|--------|
| awareness | V2.1 | 2026-05-24 | `Foundations/Awareness/` (2 files) | LIVE |
| in-verse-elephant | V1.2 | 2026-05-24 | `Foundations/Metatheory/` (4 files) | LIVE |
| quantum-cyclic-universe | V1 | 2026-06-03 | `Physics/Cosmology/CyclicUniverse/` (5 files) + `Validation/CosmologyGravity/CyclicUniverseTest.lean` | LIVE |
| chiang-reply | V1 | 2026-06-04 | `Foundations/Metatheory/ChiangTest.lean` (1 file) | LIVE |
| compression-intelligence | V1 | 2026-06-08 | `Foundations/InformationTheory/` (3 files) + `Foundations/Metatheory/CompressionIntelligence.lean` | LIVE |
| yang-mills | V1 | 2026-05-10 | 109 YM-scope nodes, dashboard-wired | LIVE |
| bootstrap | predraft | 2026-05-11 | (audits done, drafting deferred) | not yet |
| gup | predraft | 2026-05-11 | (audits done, §11 reframe required) | not yet |
| riemann | predraft | 2026-05-11 | (audits done, two-track plan) | not yet |
| theorem-shorts | growing | session-by-session | per-theorem | regenerated |
| validation-as-proof | draft | 2026-05-17 | (memo, no formal anchors) | doc-only |

Banners updated session 469 (EW-10).

## Per-module HTML renders

`modules/` contains ~184 `PhysProof_<Category>_<Module>_<Entity>.html` files, one per notable Lean declaration. These are auto-generated from the source tree by `scripts/export-papers-html.py` and provide citation-stable URLs for each formalized object. `modules/index.html` is the navigation page.

These files are regenerated on each session end; they are tracked in git as a way to carry the project's external-facing surface alongside the Lean source.

## Building a paper

```bash
cd Papers/awareness             # or in-verse-elephant
bash build.sh                   # LaTeX → HTML pipeline
```

Both papers have `Makefile` + `build.sh` + `refs.bib` + `main.tex` and render to `index.html` in their own subdirectory.

## Policy

The §8 *HonestGaps* admissions in the *In-Verse Elephant* paper (Is→Ought, Predicate→Extension, Vagueness-Ontological) are permanent sorrys by design. Any session that discharges one without a corresponding paper revision would falsify the framework. See [`PhysProof/Foundations/Metatheory/HonestGaps.lean`](../PhysProof/Foundations/Metatheory/HonestGaps.lean).
