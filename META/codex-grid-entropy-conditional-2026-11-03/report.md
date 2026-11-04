# Conditional-entropy bounds for actual grid regions

For the same normalized global pure grid vector, this leaf proves three bounds:

- `vonNeumannEntropy_conditional_antitone`: `S(A ∪ C) - S(C) ≤ S(A ∪ B) - S(B)` when `B ⊆ C` and `A ∩ C ⊆ B`.
- `abs_vonNeumannEntropy_conditional_le_sdiff`: `|S(A ∪ B) - S(B)| ≤ S(A \ B)`.
- `abs_vonNeumannEntropy_conditional_le_card_sdiff`: `|S(A ∪ B) - S(B)| ≤ card(A \ B) * log q`.

Actual entropy submodularity applied to `(A ∪ B, C)` gives the first inequality:
the two set hypotheses identify its union with `A ∪ C` and intersection with B.
The second specializes the existing actual region-distance theorem, since
`(A ∪ B) ∆ B = A \ B`. The existing volume bound supplies the third. There is no
assumed entropy inequality, marginal factorization or desired conclusion among
the premises.

The first theorem allows old overlap inside B. Its second set hypothesis means
new conditioning sites cannot belong to A outside B; it is weaker than requiring
A and C disjoint. Both set hypotheses matter independently. Actual Bell controls
show a valid strict decrease from positive log 2 to negative log 2, directly
instantiate the theorem, saturate both signs of the cardinality bound, and show
failure when either hypothesis is omitted. Basis-product and A-contained-in-B
controls give exact zero endpoints. All seven examples use actual states or
finite-set identities, without an assumed entropy value.

The two magnitude bounds allow arbitrary overlapping finite regions. All three
exports retain only normalization and their stated finite-set premises, with no
q-positive, product-state, Hamiltonian or gap hypothesis. Normalized states do
not exist on a nonempty q=0 grid; the existing volume theorem already covers the
natural-q domain. These bounds concern changing regions of one fixed pure
vector. No state-continuity, arbitrary geometric bound or area-law result is
claimed. The leaf uses explicit differences and does not duplicate Geometry's
conditional-entropy definition.

## Ownership and dependencies

The exact base is reviewed, signed and submitted region-distance predecessor
`b980f12c6042e0afcd23a01cb913597f5a780b20`, explicitly registered as this task's
logical dependency. Fresh origin/main `8231f131f96bfd8e874edd281179fb9100dae8d8`
at setup lacked that dependency, so the reviewed predecessor was deliberately
selected. Only `PhysProof/Physics/Quantum/GridEntropyConditional.lean` and this
META directory are owned. The sole import is the predecessor Physics leaf; the
bounded 79-module PhysProof/QuantumInfo import walk contains no Targets module
and no GridIsoperimetry. Existing dependencies and root imports are unchanged.

Twelve routed manuals remain byte-identical to manuals fully read earlier in
this continuous session. `imports-and-reading.json` records that prior reading
and current hash verification, not a new full reread. Eight supporting dependency
hashes were reverified. The private cache was reflinked from the stable predecessor
under its shared build lock, with a distinct representative inode and no .lake
symlink. This seeded cache is not independent clean-replay evidence.

## Validation and attempt boundaries

Both attempts used
`bash scripts/lake-build.sh PhysProof.Physics.Quantum.GridEntropyConditional`
in the assigned worktree with explicit Codex/task/worker identity,
`PHYSPROOF_SESSION_ID` unset and `LAKE_NO_EMIT=1`.

Attempt 1 has actual wrapper exit 1. All three exported theorem proofs, guards
and standard-trio reports passed, but one Bell countercontrol referenced the
nonexistent `Finset.union_univ`. The entire attempt remains FAILED; passing
individual declarations did not validate the complete package.

Attempt 2 has actual wrapper exit 0: 18,346 jobs, own leaf 6.5 seconds, three
guards, three checks, three explicit reports containing only `propext`,
`Classical.choice` and `Quot.sound`, and zero own diagnostics. Only that control's
union-with-univ rewrite changed, to `Finset.union_eq_right.mpr (Finset.subset_univ _)`.
All three public statements and proof bodies are byte-identical across attempts;
all control statements are unchanged. No budget, recursion, linter or trust
overrides were added.

Final source SHA-256:
`0e0f525843acf95a4252c26f8034156442d2b14cb33ddd1ba211ae4a09d25ee7`.
Final complete raw-log SHA-256:
`6c9c130f7ebdbfadeed6cd954834ef235bf004eba17b97b864f4b11f3fbaa0f7`.
Exact source snapshots, actual exit sidecars and subprocess receipts are retained.
Lossless gzip logs preserve every original byte, including thirteen trailing-
whitespace lines in each raw log. `log-manifest.json` records raw/stored hashes,
sizes and roundtrip checks; `gzip -dc build-attempt-N.log.gz` recovers the raw bytes.
The readable target excerpt supplements the complete log.

Historical dependency replay paths and warnings remain in the raw evidence.
The actual new-leaf compiler invocation is in this private worker worktree.
Author targeted incremental compilation and independent peer source/log review
are distinct from independent clean replay, external-kernel replay, a full
canonical integration build and publication.

## Review and handoff

Source commit `6c247fe055e33b67a4fe889f0c1356657678fa76` has a verified good signature (`G`).
Normal secrets and bound hooks passed. The catalogue guard warned that a fresh
catalogue would differ and explicitly left the working `.sorry-db` unchanged.
No foreign catalogue was staged and no hook was bypassed.

The parent and both independent peers accepted these exact source/log identities
with no actionable findings. `reviews.json` retains their bindings and evidence
grades. The parent authorized normal signed scoped commits and branch push.
The parent handles worker coordination, mailbox and registry submission. The
named Gemini integrator alone owns canonical integration, lifecycle and
publication. This worker performed no mailbox, registry or global lifecycle
actions and changed no existing source or root imports.
