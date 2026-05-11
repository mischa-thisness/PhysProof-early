# Yang-Mills Mass Gap — ARS Paper Context

**Created**: 2026-05-10 session 447. Seed context for ARS plan mode.

## Project anchor

Repository: **PhysProof** — formal Lean 4 library on physics, computation, and information.
This paper covers Pillar 1 of 5: the Yang-Mills mass gap construction.

## Headline theorem

`yang_mills_existence_and_mass_gap` (in `PhysProof/Targets/YangMillsMassGap.lean`)

## 8 unconditional companions (per docs/PILLAR-COMPLETION-CRITERIA.md)

Covering OS reconstruction, Wightman / Haag-Kastler axioms, Stone's theorem,
transfer matrix construction, CPT, lattice → continuum, mass-gap definition, etc.

## Scope paths

- `PhysProof/Physics/QFT/`
- `PhysProof/Targets/{YangMillsMassGap, MassGapFromLattice, MassGapFromOS, ConstructiveProofChain, SpectralGapHierarchy, SpectralGapUndecidability}.lean`
- `PhysProof/Foundations/{InformationThermodynamics, Holography, Pregeometry}/`

## Status (session 447)

SHAPED. 9 unconditional companion theorems status=done; FockSpace migration closed s328–329; Fermion ladder Rungs 1-2 done s331; 5 axioms retired s328-333; Phase C closed s392. `release-audit.py --pillar yang-mills` reports 0 blockers. Active-pillar rotated to riemann s394 (next pillar).

## Critical-path Mathlib gaps (informational — to mention as "in-house build queue" per s397 charter)

- `weighted_stepFun_L2_convergence` (×11 use sites)
- Spectral theorem for bounded self-adjoint operators
- Gaussian measures on Hilbert/Banach
- Hilbert tensor-product completion
- Principal bundles / Lie group fibrations

## Existing PhysProof infrastructure to draw from

- `Papers/awareness/refs.bib` (existing bibtex — seed bibliography)
- `Papers/awareness/blueprint/` (Lean-Blueprint++ pattern for theorem indexing)
- `Papers/awareness/main.tex` (LaTeX style template — APA 7.0)
- `data/experiment-benchmark.json` (193 experiments across 7 domains for empirical anchoring)
- `docs/YANG-MILLS-CONSTRUCTION.md` (in-house build charter, s397)

## Target shape

- ~15–25k words (paper of substance, full pipeline)
- Style: hand-authored ~28-32 pp; this paper longer
- Format: LaTeX → PDF + HTML preview + blueprint companion
- Output directory: `Papers/yang-mills/`

## License and attribution

PhysProof is CC-BY-SA 4.0. The generated paper inherits this license.
ARS (Academic Research Skills) is CC-BY-NC 4.0. Per its attribution requirement,
include in paper acknowledgments:

> *"Generated with assistance from Academic Research Skills by Cheng-I Wu
> (https://github.com/Imbad0202/academic-research-skills, CC-BY-NC 4.0)."*

## Audience

Working mathematicians + theoretical physicists familiar with constructive QFT.
Targeting a venue that publishes Clay-Prize-class formalization work
(e.g., *Bulletin of the AMS*, *Communications in Mathematical Physics*, or arXiv preprint).

## Notes for ARS plan mode

- This is Pillar 1 of 5. Future ARS runs will produce pillars 2 (GUP), 3 (Bootstrap), 4 (Riemann); pillar 5 (AWARENESS) is already published.
- Mischa wants depth over token efficiency. "Regardless of cost." Use the full 10-stage pipeline.
- Two existing PhysProof papers (`Papers/awareness/`, `Papers/in-verse-elephant/`) are stylistic precedents — read them for tone calibration.
