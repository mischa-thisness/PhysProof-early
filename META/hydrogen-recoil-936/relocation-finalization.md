# Hydrogen enclosure relocation: evidence finalization

Research-agent follow-up for session 936, checked at 2026-10-10T18:56:08.062293+00:00. This is a current metadata review, not a new Lean build, independent replay or publication receipt. It follows the coordinator's architecture correction and preserves all earlier dated notes and receipts unchanged.

The canonical implementations are now `PhysProof/Validation/ParticlePhysics/HydrogenDiracEnclosure.lean` and `PhysProof/Validation/ParticlePhysics/HydrogenRecoilEnclosure.lean`. Their public declaration namespaces and numerical statements are unchanged. A byte comparison against the pre-relocation files at HEAD confirms that the Dirac implementation is identical and the recoil implementation differs only in its import of the canonical Dirac module. The old Computable Dirac path is an import-only compatibility shim; the unpublished Computable recoil path is removed. Current evidence points to the implementations, not the shim.

The three authored JSON files now use canonical implementation paths: `data/validation-trails.json` (hydrogen steps and input keys), `data/validation-evidence-reviews.json` (hydrogen input keys), and `data/progress-evidence.json` (the two hydrogen cards' supporting sources). Their affected input hashes were bound to the reviewed relocated files and the import-only change in `Hydrogen2026Test.lean`. All other records, the exact measurement annotation, historical integration metadata and the global progress reviewed revision were preserved. The progress revision remains `4d170f26dc59669b2a34004d8aa95bce90c03770`; the coordinator will bind any later reviewed source commit separately.

`ROADMAP.md` and `docs/VALIDATION-AS-PROOF.md` contain no path-specific enclosure references, so they required no relocation-only edit. No scientific scope, interval, benchmark observation or registered comparison was added by relocation. The compatibility shim's import policy and root imports belong to the coordinator's architecture change; no further architecture decision was required for the authored evidence records.

## Reviewed input digests

| Canonical input | SHA-256 |
|---|---|
| `PhysProof/Validation/ParticlePhysics/HydrogenDiracEnclosure.lean` | `2010dd4c195bd984bd67ea1211872c82109120fe910f966671badb40b21f61c4` |
| `PhysProof/Validation/ParticlePhysics/HydrogenRecoilEnclosure.lean` | `99760de3b216477898e1fadd7c48f906ef8568acc6f915b0554e972bb1ae8bad` |
| `PhysProof/Validation/ParticlePhysics/Hydrogen2026Test.lean` | `f58ba12c2824349be89f6b0d7b00ca2bd5d94455a527c780cc822c90ebcaa7f9` |

These digests are present in both hydrogen input maps. Historical hashes in prior notes and build receipts were not rewritten. Review currency is separate from source-build fingerprint currency: the coordinator must use a successful build receipt for the relocated source tree and regenerate the catalogue, dependency evidence and final dashboard data before publication.

## Read-only checks

- All three JSON files parse. Unrelated records, historical integration fields and the exact hydrogen annotation are unchanged.
- No current enclosure reference in those JSON files points to either Computable path. Supporting declaration line numbers resolve in their canonical files.
- Every hydrogen trail and audit declaration exists at its stated source path, and all cited step files have reviewed input entries.
- The existing source-audit parser accepts the exact row joins and all ten audit records are current. The hydrogen derivation trail's input hashes are current.
- The global progress reviewed revision is unchanged. No new observation, audit record, numerical claim or proof statement was introduced.

No Lean edits, build, generator, commit, lifecycle command or deployment was performed by the research agent. The earlier dashboard-evidence-finalization note remains a dated record of its original handoff; this appended relocation note describes the later source layout and current hash binding.
