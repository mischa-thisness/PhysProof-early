# Disjoint grid-region entropy subadditivity

The new `PhysProof.GridQuantumState.vonNeumannEntropy_union_le_add` proves
`S(A ∪ B) ≤ S(A) + S(B)` for any normalized grid vector and disjoint regions.
It relabels the actual union reduction by the existing configuration partition,
applies the proved finite-state subadditivity theorem, and identifies both
partial traces with the actual region reductions. No pure-marginal or
product-state premise is needed. The theorem does not assert an overlapping-
region extension or an area-law bound, and uses no Hamiltonian or gap premise.

The only source change is
`PhysProof/Physics/Quantum/GridEntropySubadditivity.lean`; evidence is confined to
this META directory. The task starts from fresh canonical base
`2f1985effb244c5ec9ae427a07fd288c6e9fda8e`. There is no unpublished logical
dependency. The source imports `GridPureRegion`; its existing partition and
marginal declarations do not require the pure-region hypothesis used by other
theorems in that file. This dependency supplies QuantumInfo's proved
`Sᵥₙ_subadditivity` transitively and does not import `GridIsoperimetry`.

Three inline controls passed: all actual basis product states attain equality;
an empty region directly instantiates the new theorem; and the actual Bell
state gives strict inequality across its singleton endpoint and complement.
The new leaf has one public theorem, one named transitive pure-kernel guard,
one `#check`, and one explicit axiom report. There are no new definitions,
admissions, trust extensions or local budget overrides.

## Validation

The sole attempt completed with actual wrapper exit code 0. The command was
`bash scripts/lake-build.sh PhysProof.Physics.Quantum.GridEntropySubadditivity`,
executed in this isolated worktree with `PHYSPROOF_AGENT=codex`, task-specific
investigation identity, worker coordination role, `LAKE_NO_EMIT=1`, and no
session ID. It completed 18,342 jobs; the new leaf compiled in 12 seconds,
with zero own-file warnings or errors. The axiom report contains exactly
`propext`, `Classical.choice`, and `Quot.sound`. The first frozen source passed
unchanged; there are no failed or warning-bearing own-source attempts to hide.

Exact source SHA-256:
`2601fb5620c03a26a6eebc0a2a5d36e1ef127b73782c0c48d4af273b536c533c`.
Exact complete raw build-log SHA-256:
`3a313a1f4462913d29357a2984602f8c6f7965bc243a6e3c9cab64b396ac9894`.
The attempt receipt and exit sidecar retain the actual subprocess return code;
the source snapshot matches final bytes. `log-manifest.json` records the raw
and stored gzip hashes, sizes and verified lossless roundtrip. The target-only
excerpt is convenient reading, not a substitute for the complete raw log.
Raw trailing whitespace is preserved exactly inside gzip.

This is an author targeted incremental build using a private reflink seed.
Replayed dependency output includes historical warnings and old worktree paths;
the new leaf's actual compiler invocation points into this claimed worktree.
The evidence is not an independent clean replay, an external-kernel replay,
a full integration build, or publication. No additional Lean build is needed
for evidence-only packaging when source bytes remain fixed.

All twelve routed manuals were compared against the receipt for manuals fully
read earlier in this continuous session. Every hash matched. This verifies
unchanged prior reading; it does not claim a new full reread. The reading and
cache receipts retain that distinction. Related declarations and attempt names
were searched before writing; no duplicate grid union-entropy declaration was
found.

## Handoff boundary

The source commit is `908c9dfacdcb1bdb77a2affbb1de80e3e69dfeef` with verified `G` signature status.
Both independent peers and the parent returned final PASS at the exact source
and raw-log hashes; `reviews.json` records their findings and evidence limits.
The normal source commit passed its hooks. The catalogue guard emitted a WARN
that a fresh scan would change the unstaged catalogue, explicitly without
modifying it. No hooks were bypassed and no foreign catalogue was edited.
Evidence is packaged in a separate normal signed commit; the final worker tip
and remote confirmation are supplied in the handoff rather than self-referenced
inside this receipt.

The parent coordinates worker review, mailbox communication and registry
submission. The named Gemini integrator owns canonical integration, lifecycle
and publication. Worker commits and review do not establish any of those later
stages. No root imports, existing source, canonical checkout or lifecycle
artifacts were edited.
