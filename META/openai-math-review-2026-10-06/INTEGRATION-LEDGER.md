# OpenAI math integration ledger

Author: Codex. 2026-10-07T04:59:35.589771+00:00

This is generated from `integration.json`. The original audit remains unchanged.

Source inspection, local builds, independent replay and publication are distinct checks.

| ID | Action | Status | Evidence / next step |
|---|---|---|---|
| A01 | Correct stale frontier and pillar text | done | docs/FRONTIER-RESEARCH.md; docs/QUANTUM-GRAVITY-ROADMAP.md; docs/STRATEGY.md; docs/PILLAR-COMPLETION-CRITERIA.md; docs/AXIOM-LEDGER.md |
| A02 | Reconcile the random 3-SAT models | queued | Integration candidate from the source audit; no local verification yet. |
| A03 | Plane coloring: seven-color upper bound | in_progress | Inspected the pinned 8-module, 518-line seven-color construction and started local compatibility builds. Six-color lower bound remains source inspection only. |
| A04 | Kolmogorov extension for real coordinates | done | PhysProof/Analysis/Measure/Kolmogorov.lean; PhysProof.lean; receipts/kolmogorov-build.log; receipts/full-build.txt |
| A05 | Design the M2 percolation-comparison road | queued | Integration candidate from the source audit; no local verification yet. |
| A06 | A measure-based entropy-to-variance bound | done | PhysProof/Analysis/SpectralGap/MeasureLogSobolev.lean; receipts/entropy-build.log; receipts/wave2-full-build.txt |
| A07 | Frozen capstone statements and Comparator | queued | Adopt the frozen-statement practice. Full Comparator execution needs reviewed tooling and definition/proof separation; definitions containing witnesses must never be holes. |
| A08 | QMA definitions and NP inclusion | queued | Integration candidate from the source audit; no local verification yet. |
| A09 | Derive the quantum benchmark statements | queued | Integration candidate from the source audit; no local verification yet. |
| A10 | State the two-dimensional area-law target | queued | Integration candidate from the source audit; no local verification yet. |
| A11 | Simply connected spheres toward SU(N) | queued | Integration candidate from the source audit; no local verification yet. |
| A12 | GW150914 radiated-energy validation | queued | Integration candidate from the source audit; no local verification yet. |
| A13 | A lower bound for the hydrogen energy form | queued | Integration candidate from the source audit; no local verification yet. |
| A14 | Machine-level complexity bridges | queued | Integration candidate from the source audit; no local verification yet. |
| A15 | Hadamard and rectangle-residue ports | queued | Integration candidate from the source audit; no local verification yet. |
| A16 | Cite forced-flow universal computation | queued | Integration candidate from the source audit; no local verification yet. |
| A17 | Longer-term operator algebra and quantum matter | queued | Integration candidate from the source audit; no local verification yet. |
| S01 | docs/FRONTIER-RESEARCH.md:80-86 checked | done | docs/FRONTIER-RESEARCH.md |
| S02 | FRONTIER-RESEARCH.md:78, :280; docs/STRATEGY.md:157 | done | docs/FRONTIER-RESEARCH.md; docs/STRATEGY.md |
| S03 | FRONTIER-RESEARCH.md:30 (also :31-33, :42-47, :216, :279); docs/QUANTUM-GRAVITY-ROADMAP.md:43-45 checked | done | docs/FRONTIER-RESEARCH.md; docs/QUANTUM-GRAVITY-ROADMAP.md |
| S04 | FRONTIER-RESEARCH.md:249 | done | docs/FRONTIER-RESEARCH.md |
| S05 | Foundations/Metatheory/PvsNPCompiled.lean:582-586 (also :180, :241, :721-724); Foundations/Complexity/RandomSAT.lean:181; Papers/p-vs-np/index.html:422 checked | queued | Original audit finding; recheck current source before editing. |
| S06 | Combinatorics/MoserSpindle.lean:11, :78, :87, :121, :175-179, :343-350; Papers/proof-indigestion/main.tex:508-509, index.html:525, README.md:96 checked | queued | Original audit finding; recheck current source before editing. |
| S07 | Validation/CondensedMatter/FQHEFractionalChargeTest.lean:541-556 | queued | Original audit finding; recheck current source before editing. |
| S08 | docs/STRATEGY.md:65 | done | docs/STRATEGY.md |
| S09 | Papers/p-vs-np/index.html:440 | queued | Original audit finding; recheck current source before editing. |
| S10 | docs/STRATEGY.md:51-53 checked | done | docs/STRATEGY.md |
| S11 | docs/AXIOM-LEDGER.md:102 checked | done | docs/AXIOM-LEDGER.md |
| S12 | docs/WITNESS-DEPTH.md:180-181 | done | docs/WITNESS-DEPTH.md; receipts/full-build.txt |
| S13 | .compiler-trust-registry.json | done | .compiler-trust-registry.json; receipts/compiler-trust.txt |
| S14 | Foundations/Metatheory/Lean4LeanAdapter.lean:1-60 | queued | Original audit finding; recheck current source before editing. |
| S15 | Physics/QFT/Constructive/ClusterExpansion.lean:9, :42, :299, :583; :96, :119-127 | queued | Original audit finding; recheck current source before editing. |
| S16 | Foundations/CellularAutomata.lean:41, :213-218 | queued | Original audit finding; recheck current source before editing. |
| S17 | Foundations/Pregeometry/TensorNetwork.lean:276 | queued | Original audit finding; recheck current source before editing. |
| S18 | docs/PILLAR-COMPLETION-CRITERIA.md:113, :115, :122, :140 | done | docs/PILLAR-COMPLETION-CRITERIA.md |

## Next decisions

- `openai-math-minlos-next`: Does the new real-coordinate product measure concentrate on the continuous dual under the nuclear hypotheses? Build the nuclear concentration and measurable projection steps before attempting to retire minlos_extension_axiom.
- `openai-math-comparator-scope`: Can a frozen capstone challenge compare every witness-bearing definition by value? Inspect Comparator at the matching toolchain tag and design the trusted definition boundary before running it.
