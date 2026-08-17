# Papers

Paper sources and per-module HTML renders for the PhysProof project.

## Paper sources

Four pillar papers + standalone papers + specials (the ledger table below is
the authoritative list). Most have TeX +
refs.bib + build.sh + compiled HTML; `aware-sun/`, `quantum-cyclic-universe/`,
`validation-as-proof/` and `objectivity-geometry/` are HTML-first (no TeX pipeline). Status banners are updated at every
substantive revision; the table at the bottom of this section is the
authoritative ledger.

### Standalone

- **`awareness/`** — *The Participatory Proof* (V4.1, 2026-07-26). Introduces the four-condition AWARENESS structural predicate and shows PhysProof satisfies it. V3 (session 612) is the audit-driven strengthening — condition independence (`Independence.lean`), the awareness/consciousness separation model (`Separation.lean`), and the honest interval-membership A4 over a real nine-entry PDG/CODATA benchmark (`Empirical.lean`); V3.1 (session 613) adds the §3.5 deepfake-medium objection, anchored to the Chiang reply. Lean anchors: [`PhysProof/Foundations/Awareness/`](../PhysProof/Foundations/Awareness/) (14 files). Published at [physproof.thisness.us/awareness](https://physproof.thisness.us/awareness). Status: **LIVE · V4.1**.

- **`in-verse-elephant/`** — *The In-Verse Elephant, Compiled* (V1.4, 2026-07-26). A reply to Curt Jaimungal's *Reverse Elephant* plenary. Compiles five phenomena (Anamorphosis / Blocked / Cornucopia / Diagonalisation / Phantom) into a machine-checkable correspondence with the five-bucket honest-count classifier. V1.2.1 (session 646 erratum pass) adds the erratum qualifying `honest_count_pipeline_live_axiom` as retired (s340) to a stub-witness theorem. Lean anchors in [`PhysProof/Foundations/Metatheory/`](../PhysProof/Foundations/Metatheory/). Published at [physproof.thisness.us/in-verse](https://physproof.thisness.us/in-verse). Status: **LIVE · V1.4**.

- **`quantum-cyclic-universe/`** — *The Clock That Strikes Once* (V2.1, 2026-07-26). A balanced, honest companion to [arXiv:2605.30405](https://arxiv.org/abs/2605.30405) (Carroll-Diachenko-Dulani 2026). Kernel-checks the periodicity/entropy core of the quantum cyclic cosmology (wavefunction periodicity, irrational-period impossibility, second-quantized-Boltzmann periodicity, and a non-empty Big-Bounce safe window) while preserving the paper's conjectural spacetime-emergence map as a named open gap rather than asserting it. V2 (§4, s611) attacks the three open problems — commensurable spectra proved dense (CommensurabilityOrigin), the Gibbons–Hawking constraints any de Sitter spacetime map must reproduce (DeSitterConstraints), and the low-entropy initial condition as global entropy minimum (FineTuning) — without claiming any of the three irreducible cores solved. Lean anchors in [`PhysProof/Physics/Cosmology/CyclicUniverse/`](../PhysProof/Physics/Cosmology/CyclicUniverse/) (8 files) + [`PhysProof/Validation/CosmologyGravity/CyclicUniverseTest.lean`](../PhysProof/Validation/CosmologyGravity/CyclicUniverseTest.lean). Published at [physproof.thisness.us/cyclic-universe](https://physproof.thisness.us/cyclic-universe) (the slug is `/cyclic-universe`). Status: **LIVE · V2.1**.

- **`language-of-thought/`** — *The Executable Alphabet, Compiled* (V1.0, 2026-07-29, session 763). A reply to Kean et al., *Evidence from formal logical reasoning reveals that the language of thought is not natural language* (PNAS 123(28) e2520095123) — the human language network is engaged by neither inductive nor deductive reasoning, and two profoundly agrammatic aphasics reason at or above control level. Compiling the result surfaced a defect in our own definition: `PhysicalAwareSystem` bundles the alphabet as a **field**, so `IsAware ε` was always alphabet-relative and nothing said so. Two theorems of opposite sign settle which half of an alphabet A1 needs — a faithful relabelling is free in **both** directions (`closure_iff_pushforward`), and two systems differing only in their interpreter split on `IsAware` (`isAware_not_determined_by_expressive_data`, surviving at the rich grade). **A1 is executability wearing an expressibility costume.** Bounds `GlobalWorkspace.a1_report_medium_is_thought_medium` as architecture-specific rather than universal. HTML-first served artifact; 6 hand-authored SVG figures. Three permanent sorrys tagged `language-of-thought`/`permanent-by-design`, the sharpest being that in a single forward pass no first-person report is independent evidence about the reasoning that produced it. Lean anchors: [`PhysProof/Foundations/Awareness/AlphabetRelativity.lean`](../PhysProof/Foundations/Awareness/AlphabetRelativity.lean), [`PhysProof/Foundations/Metatheory/LanguageOfThought.lean`](../PhysProof/Foundations/Metatheory/LanguageOfThought.lean), [`PhysProof/Validation/LanguageOfThoughtTest.lean`](../PhysProof/Validation/LanguageOfThoughtTest.lean). Published at [physproof.thisness.us/language-of-thought](https://physproof.thisness.us/language-of-thought). Status: **LIVE · V1.0**.
- **`aware-sun/`** — *The Aware Sun, Compiled* (V4.1, 2026-07-26). **Gaia, the solar computer**: how much compute it would take to engulf the biosphere — nearly every atom — in an asymptotically-deterministic validated simulation, i.e. computational AWARENESS of the planet. A2 (capacity) is the binding budget: the Sun's radiated light falls 11–20 orders of magnitude short of real-time atom-resolution of even the biosphere, while only its mass-energy (Lloyd) budget engulfs the whole Earth. The bare Sun still **fails A3 → fails IsAware**; the paper takes **no** position that the Sun, Earth, or Gaia is conscious. HTML-first (no TeX pipeline); 18 hand-authored SVG figures. V4.0 was a public erratum retiring a published physics error (the ~10³² Lloyd-vs-radiated gap factors as stock/flow × reversibility, with reversibility the *smaller* factor); V4.1 is the accuracy-audit pass that propagated those corrections to the figures and Appendix tables that V4.0 missed. Lean anchors: [`PhysProof/Foundations/Awareness/Sun.lean`](../PhysProof/Foundations/Awareness/Sun.lean), [`PhysProof/Foundations/InformationThermodynamics/`](../PhysProof/Foundations/InformationThermodynamics/) (SolarComputeSubstrate, GaiaSimulation), [`PhysProof/Validation/SolarComputeTest.lean`](../PhysProof/Validation/SolarComputeTest.lean); five permanent sorrys tagged `aware-sun`/`permanent-by-design`. Published at [physproof.thisness.us/aware-sun](https://physproof.thisness.us/aware-sun). Status: **LIVE · V4.1**.

- **`chiang-reply/`** — *The Deepfake Medium, Compiled* (V1.4, 2026-07-26). A stress test of the AWARENESS predicate against Ted Chiang's *No, Artificial Intelligence Is Not Conscious* (The Atlantic, 2026-06-03). Compiles the essay into eight charges and a four-valued verdict map; the distribution (4 conceded-in-advance · 2 self-applied · 1 closed-with-open-weightiness · 1 open-tension) is the thesis — Chiang attacks claims AWARENESS never made, except the first-person voice, which genuinely lands and stays open. Single Lean anchor [`PhysProof/Foundations/Metatheory/ChiangTest.lean`](../PhysProof/Foundations/Metatheory/ChiangTest.lean) (zero axioms; two permanent sorrys `first_person_voice_tension`, `structural_weightiness_gap`). Published at [physproof.thisness.us/chiang-reply](https://physproof.thisness.us/chiang-reply). Status: **LIVE · V1.4**.

- **`compression-intelligence/`** — *Compression Is Intelligence, Compiled* (V2.1, 2026-07-26). A reply to 3Blue1Brown's *Reinventing Entropy | Compression & Intelligence* that compiles the video's information theory into kernel-checkable Lean and sorts its claims. The high-proven-content inverse of the Chiang reply: the video named a hole in the library (no classical Shannon entropy), so we **built it** — the new sorry-free, axiom-free subtree [`PhysProof/Foundations/InformationTheory/`](../PhysProof/Foundations/InformationTheory/) (ShannonEntropy, CrossEntropyKL, SourceCoding, LossUniqueness) proves entropy, the discrete Gibbs inequality, and the **complete noiseless source-coding theorem** H ≤ L < H+1 (achievability + converse). The anchor [`PhysProof/Foundations/Metatheory/CompressionIntelligence.lean`](../PhysProof/Foundations/Metatheory/CompressionIntelligence.lean) sorts **17 claims** — Part 1's eight plus Part 2's nine — into five dispositions (9 provenInHouse · 3 trueIdentityModelingClaim · 2 statedCorrespondence · 2 empiricallyCorrelated · 1 permanentGap), both `part2_claims_audit` and `series_claims_audit` closing by `decide`; zero axioms, three permanent sorrys (`compression_is_not_understanding`, `optimal_compressor_unrealizable`, `loss_minimization_is_not_agency`). Published at [physproof.thisness.us/compression-intelligence](https://physproof.thisness.us/compression-intelligence). V1.1 (2026-06-11) adds the audit's honesty disclosures (K_not_computable = length-independence; Gibbs attainment direction; Solomonoff witness-depth caveat). V2.0 (session 735) ingested 3Blue1Brown Part 2 (cross-entropy) and added a fourth anchor module, `InformationTheory/LossUniqueness.lean` — the forced-log characterization in both directions; V2.1 (session 738) is the accuracy-audit pass. Status: **LIVE · V2.1**.

- **`objectivity-geometry/`** — *Objectivity Costs Geometry* (V1.0, 2026-08-16, sessions 841–845). The Bekenstein bound caps quantum-Darwinist redundancy: R_δ·(1−δ)·S ≤ 2·(2πRE) — only finitely many observers can independently know a fact inside a bounded region, and the ceiling is geometric. V1.0 settles the constant both ways (s845 `ObjectivitySharpness.lean`): a two-Bell-pair witness attains 2NL with equality (no c < 2 provable over the same hypotheses), and the Holevo/SBS objectivity regime provably pays half — R_δ ≤ 2πRE/((1−δ)·S); the divide is a theorem pair. Discrete twin over causal sets + composition (not derivation) chain to Jacobson's Einstein equations. HTML-first; 3 hand-authored inline SVG figures; refs.bib as citation ledger. Lean anchors: [`PhysProof/Foundations/QuantumDarwinism/`](../PhysProof/Foundations/QuantumDarwinism/) ({ObjectivityBound, ObjectivitySharpness, CausalRecords, EmergenceChain}.lean) + [`PhysProof/Validation/QuantumInfo/QuantumDarwinismTest.lean`](../PhysProof/Validation/QuantumInfo/QuantumDarwinismTest.lean). Published at [physproof.thisness.us/objectivity-geometry](https://physproof.thisness.us/objectivity-geometry). Status: **LIVE · V1.0**.

### Pillar papers (5-pillar attack strategy, see `docs/STRATEGY.md`)

- **`yang-mills/`** — *Yang-Mills Mass Gap — A Constructive Approach* (s447, 297 KB self-contained HTML, 13 sections, 109-node Figure 1, 38 bib entries). The first pillar paper. Status: **LIVE · V0.2 · published at [physproof.thisness.us/yang-mills](https://physproof.thisness.us/yang-mills)**.

- **`bootstrap/`** — *Digital Physics Bootstrap: It from Bit, Compiled*. Builds the It-from-Bit thesis from the 102-character Brainfuck gap detector. Status: **predraft · CHAPTER-PLAN v1 + 5/5 audits complete · drafting deferred**.

- **`gup/`** — *Grand Unified Proof: the Dependency Graph* (SU(5) / Spin(10) / Pati-Salam grand unification, and what the Clay mass gap gates). The directory name is historical — this is **not** a Generalized-Uncertainty-Principle paper, and the s738 audit found that mis-description had propagated into the always-loaded docs. Status: **predraft · BLOCKED (3 named blockers: Higgs, β-function unification, `noSmallSubgroups`/Gleason-Yamabe) · CHAPTER-PLAN v1**.

- **`riemann/`** — *The Riemann Hypothesis: the Berry-Keating spectral bridge as a Lean 4 dependency object*. Two-track plan = Track A (Mathlib upstream residue-theorem campaign) vs Track B (in-house RH stack) — **not** random-matrix vs Selberg-zeta, as earlier ledger text claimed. Status: **predraft · BLOCKED (3 blockers) · CHAPTER-PLAN v1**.

### Specials

- **`theorem-shorts/`** — Single-theorem one-pagers for citation-stable extraction (one HTML per landed unconditional companion or proved capstone). Status: **1 short landed — `signed-riesz/` (2026-06-13), live at [physproof.thisness.us/signed-riesz](https://physproof.thisness.us/signed-riesz) · not currently auto-regenerated**.

- **`validation-as-proof/`** — *Validation as Proof* memo (hyperresearch deep-dive output); situates the empirical-anchoring methodology against formal-methods, scientific-software-validation, and ML-benchmark traditions. No formal Lean anchors; companion to docs/VALIDATION-AS-PROOF.md. Published at [physproof.thisness.us/validation-as-proof](https://physproof.thisness.us/validation-as-proof) (header "Interesting Papers" dropdown). Status: **LIVE · methodology paper (unversioned) · May 2026; figures refreshed s676; citations refreshed s738**.

### Status ledger

| Paper | Latest version | Date | Lean anchors | Deploy |
|-------|----------------|------|--------------|--------|
| awareness | V4.1 | 2026-07-26 | `Foundations/Awareness/` (14 files) | LIVE |
| aware-sun | V4.1 | 2026-07-26 | `Foundations/Awareness/Sun.lean` + `Foundations/InformationThermodynamics/{SolarComputeSubstrate,GaiaSimulation}.lean` + `Validation/SolarComputeTest.lean` | LIVE |
| in-verse-elephant | V1.4 | 2026-07-26 | `Foundations/Metatheory/` (4 of 10 files) + `CategoryTheory/CechSetCohomology.lean` | LIVE |
| quantum-cyclic-universe | V2.1 | 2026-07-26 | `Physics/Cosmology/CyclicUniverse/` (8 files) + `Validation/CosmologyGravity/CyclicUniverseTest.lean` | LIVE |
| chiang-reply | V1.4 | 2026-07-26 | `Foundations/Metatheory/ChiangTest.lean` (1 file) | LIVE |
| compression-intelligence | V2.1 | 2026-07-26 | `Foundations/InformationTheory/` (5 files) + `Foundations/Metatheory/CompressionIntelligence.lean` | LIVE |
| yang-mills | V0.2 | 2026-07-26 | 109 YM-scope nodes, dashboard-wired | LIVE |
| bootstrap | predraft | 2026-05-11 | (audits done, drafting deferred) | not yet |
| gup | predraft | 2026-05-11 | (audits done, §11 reframe required) | not yet |
| riemann | predraft | 2026-05-11 | (audits done, two-track plan) | not yet |
| theorem-shorts | 1 short landed | 2026-06-13 | per-theorem (signed-riesz → `Analysis/Measure/SignedRiesz.lean:1207`) | LIVE (/signed-riesz) |
| language-of-thought | V1.0 | 2026-07-29 | `Foundations/Awareness/AlphabetRelativity.lean` + `Foundations/Metatheory/LanguageOfThought.lean` + `Validation/LanguageOfThoughtTest.lean` | LIVE |
| validation-as-proof | methodology paper (unversioned) | May 2026 (refreshed 2026-07-26) | (memo, no formal anchors) | LIVE |
| objectivity-geometry | V1.0 | 2026-08-16 | `Foundations/QuantumDarwinism/` (ObjectivityBound, ObjectivitySharpness, CausalRecords, EmergenceChain) + `Validation/QuantumInfo/QuantumDarwinismTest.lean` | LIVE |

Banners updated session 469 (EW-10); ledger refreshed session 738 (2026-07-26 all-papers accuracy audit): the `aware-sun` row was missing entirely and is now present; awareness → V4.0, in-verse-elephant → V1.4, quantum-cyclic-universe → V2.1, chiang-reply → V1.4, compression-intelligence → V2.1, aware-sun → V4.1; yang-mills corrected to the version the paper itself prints (V0.1, 2026-05-11 — the prior "V1 / 2026-05-10" matched neither); Lean-anchor file counts recounted (Awareness 7→14, InformationTheory 3→5, Metatheory 4→10 present) and the per-module render count refreshed (~184→~235).

## Per-module HTML renders

`modules/` contains ~235 `PhysProof_<Category>_<Module>_<Entity>.html` files, one per notable Lean declaration. These are auto-generated from the source tree by `scripts/export-papers-html.py` and provide citation-stable URLs for each formalized object. `modules/index.html` is the navigation page.

These files are regenerated on each session end; they are tracked in git as a way to carry the project's external-facing surface alongside the Lean source.

## Building a paper

```bash
cd Papers/awareness             # or in-verse-elephant, chiang-reply, compression-intelligence, yang-mills
bash build.sh                   # LaTeX → HTML pipeline
```

These papers (plus the pillar predrafts `bootstrap/`, `gup/`, `riemann/` and `theorem-shorts/signed-riesz/`) have `Makefile` + `build.sh` + `refs.bib` + `main.tex` and render to `index.html` in their own subdirectory. `aware-sun/`, `quantum-cyclic-universe/` and `validation-as-proof/` are hand-authored HTML with no TeX pipeline.

## Policy

The §8 *HonestGaps* admissions in the *In-Verse Elephant* paper (Is→Ought, Predicate→Extension, Vagueness-Ontological) are permanent sorrys by design. Any session that discharges one without a corresponding paper revision would falsify the framework. See [`PhysProof/Foundations/Metatheory/HonestGaps.lean`](../PhysProof/Foundations/Metatheory/HonestGaps.lean).
