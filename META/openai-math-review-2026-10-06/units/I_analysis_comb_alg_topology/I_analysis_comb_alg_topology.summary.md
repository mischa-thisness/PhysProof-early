# Unit I_analysis_comb_alg_topology: summary (105 families)

Tier counts: 1 T1, 0 T2, 5 T3, 99 T4. Per-family records are in `I_analysis_comb_alg_topology.jsonl`.

## T1-ACTIONABLE

**158: The Euclidean plane cannot be colored with five colors.**
- LEAN-CERTIFIED. Listed in `formalization.yaml` main_results at lines 1146 and 1398. I did not rebuild it.
  - `OAI.EuclideanFiveColor.no_proper_five_coloring : ¬ ∃ c : ℂ → Fin 5, ∀ p q, ‖p - q‖ = 1 → c p ≠ c q`. This covers arbitrary colorings, with no measurability assumption.
  - `OAI.Problem160.properColoring_seven`: a 7-coloring of `EuclideanSpace ℝ (Fin 2)` exists.
  - So the chromatic number of the plane is 6 or 7. Neither proof uses `native_decide`.
- PHYSPROOF-FACT (stale claims):
  - `PhysProof/Combinatorics/MoserSpindle.lean` says the record is 5 in several places: line 11 ("not the current record (that is 5, de Grey 2018…)"), line 78, the PLAIN gloss at line 87 ("best known answer today is … at least five"), line 121, and lines 175–179 ("The current record for this constant is **5**").
  - The docstring of `recorded_bounds_are_not_tight` (lines 343–350) says "The database entry for C27a reads `5 ≤ χ(ℝ²) ≤ 7`". The theorem body `(4:ℕ) < 5 ∧ (5:ℕ) < 7 := by decide` is still true, but what it is meant to say ("record = 5") is now wrong.
  - The same claim appears in `Papers/proof-indigestion/main.tex:508-509`, `Papers/proof-indigestion/index.html:525` and `Papers/proof-indigestion/README.md:96`.
- Actions:
  - (a) **Refresh the docstrings, the PLAIN gloss and the theorem statement to the 6 ≤ χ ≤ 7 bracket** (L1, within one file). The Davis–Ivanisvili–Tao database may still read 5, so name which source the bracket refers to. Revising the paper text is L2; republishing it is L3 (AUTONOMY.md:80).
  - (b) **Port the 7-colour upper bound** (L1, add lemmas to an existing file). MoserSpindle.lean:81-83 calls this "an in-house build-queue item". The OAI proof's import closure is 8 modules and 518 lines, Mathlib-only: `OAI/Geometry/PlaneColoring/{Seven,Lattice,Metric,Covering,Assembly,Basic,MeasurableAssembly,MeasurableProper}.lean`. The measurable variant can be dropped.
  - (c) The ≥6 proof is ~30.3k lines (70 modules, continuum/Borel-transfer, not a finite graph): cite as externally Lean-certified; don't port now.
- Gaps: toolchain port v4.34.1 → v4.30.0-rc1; small isometry bridge (OAI: ℂ / `EuclideanSpace`; MoserSpindle: `ℝ × ℝ`, squared distances).

## T2-SUBSTANTIVE
None.

## Key questions

**(1) Reusable Layer 2 / Layer 5 infrastructure.**
- OAI contains very large Fourier-analytic developments: `OAI/Analysis/LipschitzHilbert` (1910 files, ~186k lines, with 343 files under `Fourier/`), `OAI/MeasureTheory/Falconer` (~191k lines) plus `FalconerCompletion` (~56k), `OAI/Analysis/Triangular` (~69k) and `OAI/Analysis/RieszRectifiability` (~66k).
- All proof-specific (band/annular cutoffs, stationary phase, Frostman measures); no tempered-distribution, multiplier or Sobolev API that Layer 2 (`docs/YANG-MILLS-CONSTRUCTION.md:159-190`) could lift. The Carleson project is in OAI's lakefile but no OAI file imports `Carleson.*`.
- **Layer 5 pointer.** OAI depends on the external package `rellich-kondrachov` (github.com/abenenson/rellich-kondrachov @70f85d4). Nine OAI files import its `RellichKondrachov.Analysis.FunctionalSpaces.Sobolev.Euclidean.{H1,Rellich,SupportedH1}` modules; one example is `OAI/MathematicalPhysics/ContinuumCoulomb/OneParticle/PlanarSobolev.lean:2,53` (`abbrev Sobolev := …Euclidean.h1`).
  - Euclidean H¹ + Rellich compactness is squarely Layer 5 (`docs/YANG-MILLS-CONSTRUCTION.md:274-276`: "PhysProof has nothing organised in this layer"). Not vendored, contents uninspected; dependency (L2) or in-house port is a lead for the Layer-5 owner.
- Family 085's challenge (`ComparatorChallenges/DiskMaximal.lean`) has a clean pattern for `HasWeakGradient` / `InW11Loc`, but it is plane-only and ad hoc.

**(2) Stale PhysProof statements.** Only 158. Near-miss checked: `SpectralGapUndecidability.lean:720` ("no formalized Robinson/Kari–Culik Wang tiling") is still true; 155's ~17k-line proof is a ℤ³ translational monotile with no Wang/Robinson/substitution machinery.

**(3) Physics links, judged strictly.** None at T2. The five T3 items are context only:
- **155**: aperiodic tiling, next to the retirement path for the axiom `cubitt_perez_wolf_encoding` (`SpectralGapUndecidability.lean:732-736`). It is useful only as a size calibration against PhysProof's 15–30k LOC estimate at lines 724–727.
- **077**: Fourier restriction. `PhysProof/Physics/QFT/FreeField/ScalarField.lean:416-481` restricts f̂ to the mass shell, but only for Schwartz data, where restriction is trivial.
- **079**: wave-equation local smoothing; no PhysProof target needs Lᵖ space-time estimates.
- **080**: Carleson's Schrödinger problem (unformalized). `SchrodingerSolution` (`SchrodingerEquation.lean:208`) is on bounded observables; Stone gives L², not a.e., convergence; no target asks for it.
- **186**: Friedgut–Kalai threshold width. It applies to graph properties invariant under vertex relabelling, so it does not cover k-SAT (C17 in `PvsNPCompiled.lean:582-587`).

## Cross-cluster pointer (not my family: verify with its owner)

**Family 235** ("Random-SAT thresholds…") claims finite positive limiting thresholds for random k-SAT with "uniformly signed proper clauses sampled with replacement", plus computability of the 3-SAT threshold.
- This bears directly on PhysProof's permanent honest-gap sorry `three_sat_threshold_constant_open` (`PhysProof/Foundations/Metatheory/PvsNPCompiled.lean:715-730`), which is typed for the with-replacement model.
- Closing it would require a paper revision (L3 policy for permanent-by-design sorrys).

## Incidental (outside this review's scope)

`PhysProof/Physics/QFT/Constructive/ClusterExpansion.lean` still carries contaminated references: lines 96, 119–120 give Glimm–Jaffe–Spencer an Acta Math. Scientia DOI (`10.1016/s0252-9602(10)60054-9`); lines 122–127 attach a Saturn-ring "propeller" abstract (arXiv 1811.00682) to Seiler (1982). Known since audit 2026-09-03 (U48__audit-003, minor), unfixed; `MassGapFromLattice.lean:159` records the analogous s797 scrub.

## T3 / T4 one-liners (T4 = no PhysProof anchor unless noted)
- T3: 077, 079, 080, 155, 186 (see (3)).
- T4 analysis/geometry: 071 Koebe · 072 Brennan · 073 Falconer (huge proof-specific Fourier lib) · 074 Kakeya (only FixedScale.lean; conjecture unformalized) · 075 L log L (unformalized) · 076 Littlewood · 078 Bochner-Riesz (unformalized) · 081 Riesz rectifiability · 082 triangular Hilbert · 083 Lipschitz Hilbert · 084 Erdos similarity (Lean: ratio 1/2 only) · 085 disk maximal W^{1,1} (definition pattern only) · 086 trilinear Hilbert (unformalized) · 088 Petty · 089 L1 embeddings · 091 log-BM · 092 covering density · 094 Lp dimension reduction · 095 Lax · 096 Gaussian propeller · 097 Steinitz · 098 Lang-Plaut · 099 edit distance · 100 Bang.
- T4 combinatorics: 156 Borsuk (witness = real pure-state space; curiosity) · 157 Hadwiger · 159 Erdos reciprocal · 160 vdW · 161 Sidorenko · 162 Ryser · 164 Hindman · 165 crossing numbers · 166/167 distances (unit-distance counts not chromatic number) · 169 e-positivity · 170/171/172/189 Ramsey variants · 173 Seymour · 174 thin trees · 175 Talagrand · 176 Kahn-Kalai · 179 circulant Hadamard (no Hadamard/MUB content in PhysProof) · 180 Barnette · 181 Erdos-Gallai · 182 square differences · 183 halving lines · 184 clique-free · 185 matroids · 187 Snaky · 188 triangle removal · 190 matrix removal · 191 Heilbronn · 192 Gopalan-Servedio.
- T4 algebra/rep theory: 168 KL (PhysProof uses only dual Coxeter number) · 193 Serre · 194 Lech · 195 small CM · 196 Kaplansky · 198 finitistic · 199 Auslander-Reiten · 200 EGH · 201 Kurosh · 202 Alperin · 203 Donovan · 205 Saxl (FockSpace uses only trivial/sign S_n parts) · 208 BEO (char-p symmetric, not anyon, categories) · 209 Gersten · 210 Foulkes.
- T4 group theory: 246 Cannon · 247 Burnside · 248 Thompson F ('Thompson' hits are author names) · 249 Eilenberg-Ganea · 252 · 253 · 254 Artin K(pi,1) (no braid groups/anyons) · 255 · 256 Kervaire/Howie · 257 · 258 · 259 fixed price.
- T4 topology: 305 disk embedding (topological, not gauge) · 306 cosmetic surgery · 307 coarse Novikov · 308/311/313/314/318/319 chromatic homotopy · 309 Kervaire p=3 · 310 Quillen · 312 homotopy hypothesis (lemma only; PhysProof Cech is set-level) · 315 Singer · 316 Curtis · 317 Thomason (n=1 classical; nothing new for preorder nerves) · 320 Borel 4D · 321 Wall D(2).
