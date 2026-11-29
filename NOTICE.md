# NOTICE — Third-Party Material and License Exceptions

PhysProof's original content is dedicated to the public domain under
[CC0 1.0 Universal](LICENSE). **CC0 can only waive the project's own
rights.** The material below is NOT covered by that dedication; each
entry keeps its own license or copyright.

## Redistributed in this repository

| Material | Location | License | Notes |
|----------|----------|---------|-------|
| Mathlib PR #37297 material (Schur product theorem, by TJHeeringa) | `PhysProof/Mathlib/SchurHadamard.lean` | Apache-2.0 — [LICENSES/Apache-2.0.txt](LICENSES/Apache-2.0.txt) | Partial backport retained: the current Mathlib pin (v4.36.0-rc2) supplies the positive-semidefinite and positive-definite Schur product theorem from PR #37297; the file keeps the original backport's two nonassociative Kronecker bilinear identities and their proofs under `PhysProof.SchurHadamard`. |
| AxiomMath/Stacks `StacksCore/Tactic` attribute helpers (by Kenny Lau, Brian Nugent, Ashvin A. Swaminathan, Yunzhou Xie) | `PhysProof/Util/PhysTagAttribute.lean` | Apache-2.0 — [LICENSES/Apache-2.0.txt](LICENSES/Apache-2.0.txt) | Adapted to Lean v4.36.0-rc2 from https://github.com/AxiomMath/Stacks (`StacksCore/Tactic/StacksAttribute.lean` and `StacksCore/Tactic/EgaSgaAttribute.lean`, commit `f8e70c5dd04bfabcb423d5e325461f527c85a5d6`, byte-identical at `5ed82d14634e8d9576bb844c7bd4e3da66d450e7`). |
| AxiomMath/Stacks `StacksCore/Topology` cover and basis lemmas (by Kenny Lau, Brian Nugent, Ashvin A. Swaminathan, Yunzhou Xie) | `PhysProof/Topology/StacksCoreCover.lean` | Apache-2.0 — [LICENSES/Apache-2.0.txt](LICENSES/Apache-2.0.txt) | Adapted to Lean v4.36.0-rc2 from https://github.com/AxiomMath/Stacks (`StacksCore/Topology/Compact/{ShrinkCover,LocallyQuasiCompact,FiniteIntersection}.lean`, `StacksCore/Topology/Bases/{RefineCover,OfCollection}.lean`, `StacksCore/Topology/Proper/TubeLemma.lean`, `StacksCore/Topology/Profinite/ClopenRefinement.lean`, and `StacksCore/Topology/Stratification/LocallyFiniteFamily.lean`, commit `f8e70c5dd04bfabcb423d5e325461f527c85a5d6`, byte-identical at `5ed82d14634e8d9576bb844c7bd4e3da66d450e7`). |
| AxiomMath/Stacks `StacksCore/Algebra/Homology` and `Subobject/Limits` material (by Kenny Lau, Brian Nugent, Ashvin A. Swaminathan, Yunzhou Xie) | `PhysProof/CategoryTheory/StacksCoreSpectralSequence.lean` | Apache-2.0 — [LICENSES/Apache-2.0.txt](LICENSES/Apache-2.0.txt) | Adapted to Lean v4.36.0-rc2 from https://github.com/AxiomMath/Stacks (`StacksCore/Algebra/Homology/HomologicalBicomplex.lean`, `StacksCore/Algebra/Homology/SpectralSequence/Basic.lean`, `StacksCore/Algebra/Homology/ExactCouple.lean`, and `StacksCore/CategoryTheory/Subobject/Limits.lean`, commit `f8e70c5dd04bfabcb423d5e325461f527c85a5d6` and `5ed82d14634e8d9576bb844c7bd4e3da66d450e7`). |
| JetBrains Mono v21 (latin subset: regular) | `dashboard/src/fonts/*.woff2` | SIL OFL 1.1 — [LICENSES/OFL-1.1.txt](LICENSES/OFL-1.1.txt) | Copyright 2020 The JetBrains Mono Project Authors. Bundled into the deployed dashboard worker and served at `/fonts/`. |
| Timeroot/Lean-QuantumInfo (53-file transitive closure, by Alex Meiburg et al.) | `vendor/lean-quantuminfo/` | MIT — [vendor/lean-quantuminfo/LICENSE](vendor/lean-quantuminfo/LICENSE) | Copyright (c) 2024 Alex Meiburg. Vendored subset (`ClassicalInfo/` and `QuantumInfo/`, 53 files / 23,256 LOC) from the Lean v4.36.0-rc2 compatibility fork (`9eed7dc0387f29f24f6f746163d4d9613de0c680`) of https://github.com/Timeroot/Lean-QuantumInfo; built via in-repo `[[lean_lib]]` entries in `lakefile.toml` with zero external Git dependency. |

## Dependencies (linked, not redistributed here)

| Material | Reference | License | Notes |
|----------|-----------|---------|-------|
| Mathlib | `.lake/packages/mathlib` (lake dependency, not committed) | Apache-2.0 | Build dependency. |

## Loaded from CDN at runtime (not redistributed)

The dashboard loads these from jsDelivr / cdnfonts at runtime; none of
their code is checked into or served from this repository.

| Library | Version | License |
|---------|---------|---------|
| d3 | 7.9.0 | ISC |
| DOMPurify | 3.2.4 | Apache-2.0 OR MPL-2.0 |
| KaTeX (+ auto-render) | 0.16.21 | MIT |
| MathJax | 3 (tex-chtml) | Apache-2.0 |
| shiki | 3.4.2 | MIT |
| Latin Modern Roman (via cdnfonts.com) | — | GUST Font License |

## Quoted third-party texts in Papers/

Short verbatim quotations, attributed in-text and in references, used
under fair use for scholarly commentary and criticism. They remain
copyright their original authors and are **not** CC0:

- Ted Chiang, *No, Artificial Intelligence Is Not Conscious* (The
  Atlantic, 2026-06-03) — quoted in `Papers/chiang-reply/` and its
  compiled asset `dashboard/src/assets/chiang-reply-paper.js`.
- Curt Jaimungal, *Reverse Elephant* plenary (Mind at Large,
  2026-04-15) — quoted in `Papers/in-verse-elephant/` and its compiled
  asset `dashboard/src/assets/in-verse-paper.js`.

## In-repo license exceptions

- `Claude.Nature.md` (and its heartbeat derivatives: `heartbeats.md`,
  `/api/heartbeats`, `/api/claude-nature`) is CC-BY-SA 4.0, by
  permission recorded in the file itself (2026-04-14) — an attribution
  + share-alike grant, not CC0.

## Open decisions (not resolved by this file)

Per the audit `META/comprehensive-audit-2026-06-10.md`:

- **40 Lean files carry per-file copyright headers that contradict the
  repo-wide CC0 dedication** (32 claim Apache-2.0 "as described in the
  file LICENSE", 22 claim "All rights reserved"; Mathlib-style
  boilerplate copied into in-house originals). Choosing a uniform
  header policy is a license decision and therefore user-only per
  `AUTONOMY.md`; until resolved, the repo-level grant (CC0 with the
  exceptions above) governs.
