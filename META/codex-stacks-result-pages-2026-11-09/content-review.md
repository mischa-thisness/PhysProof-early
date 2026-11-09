# Result-page content review

Author: Codex content worker. Date: 2026-11-09.
Source revision: `2111aff66de066fc0111abcd35f082055b9caace` (the parent’s pinned main predecessor).

This is an authored source-inspection record, not an independent semantic review. Every page deliberately retains `semanticReview.status = not_recorded` and `machineEvidence.status = source_inspected`. No Lean build, replay, axiom-census run or publication was performed by this worker.

The parent verified direct approval for the bounded result-page pilot and supplied the claimed worktree. The parent reported the baseline dashboard smoke passing before authorizing these writes. This worker owns only `dashboard/src/results/catalogue.json` and this note; parent owns integration and UI tests. No proof source, Papers content, count policy, registry or permanent ID was changed.

## Identity and source binding

The catalogue contains exactly ten results. A page is addressed by its existing fully qualified Lean declaration (`/results?declaration=...`). There are no new slugs or permanent result IDs. The empirical page reuses the existing Validation row `alpha_inverse_mutant-bec6523c`.

Each declaration excerpt is a verbatim source header up to the proof assignment (the axiom entry is its whole declaration). `contextNote` states the namespace and relevant section binders, so the excerpt is not presented as the fully elaborated Lean type. `sourceSha256` hashes the complete source file. The source bytes were compared with `git show 2111aff66de066fc0111abcd35f082055b9caace:<path>` before authoring.

There was no generated `.decl-index.json` in this worker worktree. Names and lines were checked using the existing `scripts/build-decl-index.py` `scan_file` function in memory, with Python bytecode writes disabled. This is the existing lexical source-index machinery, not a compiler-derived declaration census, and no generated index file was written.

## Scientific scope review

| Page | Primary source | Scope boundary retained |
|---|---|---|
| Where can one classical bit be read? | `PhysProof/Targets/GridThreeBoxClusterCoherentRegionInformation.lean:87` | Uniform classical Fin 2 label; any subset of the 3×3 grid; binary existence and finite-outcome zero converse. Individual site coordinates are not the larger original partition regions. No quantum recovery claim. |
| When a finite gap detector tells the truth | `PhysProof/Foundations/ItFromBit/ItFromBit.lean:233` | Finite natural-number list, zero plus an excitation, Δ≥2. No continuum-spectrum interpretation is supplied. |
| Why this tiny detector needs 19 fuel | `PhysProof/Foundations/ItFromBit/ShortGapDetector.lean:682` | Exact interpreter fuel threshold on encodeUnary images only; both verdicts and off-image disagreement retained. No algorithmic minimality claim. |
| An actual operator with a spectral gap | `PhysProof/Analysis/UnboundedOperator/MassGapToyModel.lean:201` | Explicit multiplication operator on L²(ℝ), positive Δ and exact spectrum. No interacting field theory or unique vacuum. |
| When a growing budget still leaves an error floor | `PhysProof/Physics/QFT/FreeField/FreeScalarRemoteBoxGrowingBudget.lean:36` | Fixed A,D with nonzero covariance; m>0; nonnegative budget times massive decay tends to zero; eventually uniform over norm-feasible B in translated boxes. Positive floor only, no error→1 or sharp approximation threshold. |
| The Bekenstein interface assumes its bound | `PhysProof/Physics/Quantum/BekensteinBound.lean:346` | Assumed bound unfolded definitionally. Role specification; physical realizability and a derivation of the Bekenstein bound remain absent. |
| Same descriptions, different AWARENESS outcomes | `PhysProof/Foundations/Awareness/AlphabetRelativity.lean:392` | Constructed Boolean interpreters and declared-grade IsAware at 0.03; toy zero-deviation benchmark; positive-temperature and one-verdict definitions disclosed. No phenomenal or live-system certification. |
| When local assignments fit together | `PhysProof/CategoryTheory/CechSetCohomology.lean:217` | Arbitrary graph relation and list of cover indices; inhabited value type; assumed compatibility; uniqueness only on covered region. No higher cohomology conclusion. |
| The Yang–Mills construction still owed | `PhysProof/Targets/YangMillsMassGap.lean:552` | Open construction obligation represented by explicit axiom. The theorem’s name does not promote axiom dependence into a solution. |
| A wrong constant that passes a wide test | `PhysProof/Validation/MutationTest.lean:198` | Synthetic transcription mutation; tight-band rejection and wide-band acceptance together. Existing row false flag is an intended negative control; no physical falsification or source-authentication inference. |

## Verification performed

- Confirmed HEAD prints the pinned source revision.
- Compared every listed Lean source and the reused validation JSON byte-for-byte with that revision.
- Resolved all 21 declaration name/file/line triples with the existing source-index parser in memory.
- Confirmed exactly ten unique primary declarations, one cluster interaction, no independent-review claims and no new result IDs.
- Reused the actual row id, display label, Lean definition and source path from tracked unified-validation JSON.
- Read the source around the declarations, including relevant definition scopes; source guard commands such as `assert_pure_kernel` are not treated as executed receipts.

The parent must run the applicable dashboard syntax and smoke checks for the combined change. This note supplies no build or publication certification.

## Final content check

A separate read-only check parsed the final JSON and revalidated all 21 excerpts as exact prefixes of the pinned source at their recorded lines, all qualified names using the existing parser, all full-file hashes, the ten primary names, independent-review placeholders, empirical row arrays and analogy limits. It exited 0. This is content validation, not Lean execution.

## Source hashes

| Source | SHA-256 of full file |
|---|---|
| `PhysProof/Analysis/UnboundedOperator/MassGapToyModel.lean` | `45af65278304d1c812da8751d17f1885a209c9ac68ceb3d8ea650cc9494d65eb` |
| `PhysProof/CategoryTheory/CechSetCohomology.lean` | `4c6a876ffc16f0c4fe0ef0c4ec00d08925a5b9ab2a7648544031031337f9b7d8` |
| `PhysProof/Foundations/Awareness/AlphabetRelativity.lean` | `e1e8041527ab6cbc8e3d0323bf27e837dd43e11c1bdf0d1b8c875db00fe17a53` |
| `PhysProof/Foundations/Awareness/Core.lean` | `e28e86fa7d2e55be61b336c7f2ab4dcc6eff223354b5280ece90904bf6be06fa` |
| `PhysProof/Foundations/ItFromBit/ItFromBit.lean` | `04e82b1519ea7bfaa1aa295f14093e31c9a8d25fa24c052ebd31af4148938dca` |
| `PhysProof/Foundations/ItFromBit/ShortGapDetector.lean` | `dccda2e5d814ea3c31fa197e0169dddecfbe8c754b40c4633306d6fa142b4bf0` |
| `PhysProof/Physics/QFT/FreeField/FreeScalarRemoteBoxGrowingBudget.lean` | `e38b1cc713d0ace0c096bfa84a072b043a8228c2b84aefb1aeec54b4b873594c` |
| `PhysProof/Physics/Quantum/BekensteinBound.lean` | `896a436f0551328c4c771241a7f6341eff388351280acf8c02e3d55955d75cd6` |
| `PhysProof/Targets/GridThreeBoxClusterCoherentRegionInformation.lean` | `9eb2235de476a32a2ba35942836227b2a10da966dcc5963172ffdac56991ec46` |
| `PhysProof/Targets/YangMillsMassGap.lean` | `2a7e05aebbdbf410f95e31bbdaad68ca6722b34cec73e64f7591e9ca02061a81` |
| `PhysProof/Validation/Measurement.lean` | `214b3bdf73691b6b35f3cad779fe32b96ae6ba66a760130c6e5f9dc6a9d3ad66` |
| `PhysProof/Validation/MutationTest.lean` | `11fd6f3bb4b36e80b8f84e93645813a332736eeab68cefca5f118f91043e409d` |
| `dashboard/src/data/unified-validation.json` | `a9ab34bd68d0ff28f93da36bd870540bb282ae567a98daa11a81fc294295dee8` |
| `PhysProof/Foundations/ItFromBit/GapDetector.lean` | `f919ce72f56a7fca91fc4d0952db9a8496086b51cc7880158555fa0a796eca18` |
| `PhysProof/Validation/Consistency.lean` | `bac00e76b7e9df1c50e83de7f7b1dd1cc28ad18fbec95f91a36ca47d0c7e9dff` |
