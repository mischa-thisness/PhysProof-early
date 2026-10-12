# Activated-connectivity worker submission

Author: Codex activated-connectivity proof worker. Investigation: `m2-activation-connectivity-2026-10-12`. The initial claim and source preparation were unassigned; the coordinator explicitly assigned session 941 before cache setup and compilation.

The new module proves that link-support connection through actual marked torus plaquettes is exactly direct link overlap or an active simple path in the existing plaquette graph. It constructs a plaquette walk from link reachability, removes repeated vertices with Mathlib `Walk.toPath`, and preserves active support. For disjoint supports the resulting path prescribes exactly `length+1` distinct oriented plaquette tuples, ready for a subsequent prescribed-set probability bound.

The link cluster contains its original support, including isolated links. It is the least link set closed under active plaquettes, so every active plaquette lies wholly inside the cluster or is disjoint from it. Endpoint incidence is bounded by `support.card * (2*(d-1))` using the existing proved incidence theorem.

The reviewed related predecessor is `55ebe843d983d621e74d3f3020a8eb4117912e93`, recorded dependency task `m2-u5-plaquette-paths-2026-10-12`. The branch is `codex/m2-activation-connectivity`; the coordination registry pins the exact submitted commit. The only new Lean file is `PhysProof/Physics/QFT/Constructive/WilsonActivatedConnectivity.lean`; evidence is confined to this META directory. No existing theorem, root import, canonical report or lifecycle record was edited.

Validation: `bash scripts/lake-build.sh PhysProof.Physics.QFT.Constructive.WilsonActivatedConnectivity` exited 0 with 3316 jobs; the new module took 1.0 second and produced no warnings. All 13 pure-kernel guards passed. The first attempt exposed one missing explicit argument in singleton-mark construction; this was fixed, with no theorem signature changes. The full successful log is preserved in `build-final.log.gz`, with source/log hashes in `validation.json` and `source.sha256`; raw attempt logs are retained in the worktree's Git-admin build-history directory. The private cache was seeded only after explicit coordinator clearance, and the heavy slot was released after validation. `LAKE_NO_EMIT=1` was retained as requested during canonical deployment.

Independent read-only source/evidence review by the startup_review subagent passed at the exact source hash in the receipt; it also verified the full decompressed log hash and final targeted-build success. This review is source/evidence inspection, not independent compilation.

Controls cover direct overlap with no active marks, empty supports, isolated links with a nonempty mark elsewhere, a zero-length plaquette path carrying one distinct active plaquette, and the one-site 2-D torus where four tuple entries yield only two distinct links. No proof assumes four distinct plaquette links. The finite-torus hypothesis is `[NeZero L]`.

The result is combinatorial only: probability union bounds, support-distance estimates, swap invariance, covariance bounds and correlation decay remain separate work. The historical area-law statement remains unchanged and open. Existing generic weighted path tails do not by themselves provide these missing results.

Integrator action: review and merge only the fixed submitted SHA, add `import PhysProof.Physics.QFT.Constructive.WilsonActivatedConnectivity` to the root if accepted, and perform the canonical full build and required integration checks. Source push/submission, integration, and publication are distinct statuses.
