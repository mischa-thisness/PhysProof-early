# Five unresolved closure entries: source triage

At exact `a45df3cc18b83246bf5fa7a4647ba3ddd7583acd`, the committed genuine-closure report retains **five unresolved catalogue-to-constant identities**. These same five rows already appear at `4f5c5ada31397ffb2759011d7d7f790deed67be8`; all four attributed Lean modules are byte-identical between those commits. This is not a new consequence of the HK correction. No entry is shown false by this review.

| Historical catalogue entry | Current source observation | Disposition for future work |
|---|---|---|
| `inst_CompactSimpleLieGroup`, CompactSimple:120 | Line120 is bibliography; no instance command remains there. SU construction is now `SOConnectivity.lean:3433`, `instCompactSimpleLieGroupSU`, an explicit-bound definition. Old description says SU while strategy says G2. | Relocation/kind-change and ambiguous historical attribution need an owner decision; do not infer a unique compiled identity. |
| `inst_CompactSpace`, MatrixLieGroup:420 | The live anonymous compactness instance is **still at420**. | Not established as stale. Inspect the original content-bound `.ilean` range and compiler name; precise resolver failure remains unmeasured here. |
| `inst_SMKernel.Normal_L216`, StandardModelGroup:216 | Line216 is inside another proof; the normality instance is at366. | Stale synthetic coordinates; append reviewed declaration mapping. |
| `inst_Primcodable_LatticeHamiltonianDesc_L162` | Line162 is bibliography; the current instance is at320. | Review jointly with L180 as candidate duplicate history. |
| `inst_Primcodable_LatticeHamiltonianDesc_L180` | Line180 is bibliography; the same one current instance is at320. | Preserve both historical records; any supersession/deduplication needs an explicit owner decision. |

`findings.json` preserves all five full catalogue records, exact source excerpts/hashes, historical split/refactor commit summaries, and read-only Git commands. The CompactSimple split is documented by `2c7c36b47a1d42d0c0be8128abc28217471ea477`; the SU instance-to-definition migration by `31db2b4019ffeab2c3294a68108b5bc7e7422584`; the rational-data Primcodable replacement by `66678debd002dbcb3090af20b830b34fba0a3b88`.

The catalogue's `provenance: present` is a lexical type-name-proximity heuristic (`sorry-scan.sh:635–640`), not compiled identity. Its anonymous-instance line refresh also retains `_Lnumber` in the searched string (`549–556`), so old synthetic line suffixes are not actual source type names. The strict closure resolver properly demands a unique module/name or a content-bound `.ilean` declaration range, and refuses obsolete lines landing inside another declaration. These policies explain the stale-coordinate cases without authorizing fuzzy purity assignment.

The MatrixLieGroup case remains a narrower measurement gap. The current source checkout has no `.axiom-closure-pure.json` sibling or matching report-run `.ilean` evidence. This review did not execute the resolver against reconstructed evidence, regenerate reports, or claim that a missing local sibling caused the original run's failure. Future diagnosis should inspect the actual producing pair/range and retain its failure reason.

The committed report itself says `counts_complete: false`, `evidence_status: partially-unverified`, with nullable confirmed counts. Its recorded `census_current: true` was not revalidated here. The observed 500/62/5 raw breakdown remains unchanged; no entry was promoted to pure or impure, and no new acceptance criterion was introduced during the live attempt.
