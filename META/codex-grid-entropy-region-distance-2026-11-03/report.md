# Entropy bounds for changes of grid region

For one normalized global pure grid vector, the new leaf proves
`|S(A) - S(B)| ≤ S(A ∆ B) ≤ card(A ∆ B) * log q` and the symmetric-difference
entropy triangle inequality. The middle-to-volume inequality is the existing
`vonNeumannEntropy_le_volume`; the new cardinality export composes it with the
new absolute-difference bound. The five public exports are:

- `vonNeumannEntropy_posimodular`
- `vonNeumannEntropy_symmDiff_le_add`
- `abs_vonNeumannEntropy_sub_le_symmDiff`
- `abs_vonNeumannEntropy_sub_le_card_symmDiff`
- `vonNeumannEntropy_symmDiff_triangle`

Submodularity applied to A and B complement, together with actual complementary
entropy equality, gives `S(A\B) + S(B\A) ≤ S(A) + S(B)`. Union subadditivity gives
the symmetric-difference bound. Boolean cancellation yields the two directions
of the absolute-value inequality and the triangle inequality. No marginal,
entropy or product conclusion is supplied as a premise. There is no new
analytic inequality or reduced-state transport assumption.

All five statements require only the same normalized vector and arbitrary
finite regions. No q-positive, nonempty, disjointness, Hamiltonian or gap premise
is added. The q=0/nonempty-grid normalized-vector case is uninhabited; the
existing volume theorem already handles the full natural-q domain. These are
changes of region, not continuity under changes of vector. Complement entropy
uses the actual global pure state; no mixed-global-state extension is claimed.

The triangle is compatible with a pseudometric interpretation, but no metric
instance is constructed and separation is false. Complementary regions always
have zero entropy distance, while a basis-product vector gives zero distance
between every pair. Inline controls prove those facts and reflexivity. An actual
Bell vector with the empty region and endpoint {(0,1)} saturates both bounds at
positive log 2; a separate example directly instantiates the cardinality theorem
on that same normalized vector. No area-law or optimal general model claim is
made.

## Ownership and dependencies

The exact base is reviewed, signed and submitted submodularity predecessor
`f756230a3755339882155b5a1b809b8ff232eb46`, explicitly registered as the task's
logical dependency. Fresh origin/main at setup lacked this leaf, so the reviewed
predecessor was deliberately selected instead. Only
`PhysProof/Physics/Quantum/GridEntropyRegionDistance.lean` and this META directory
are owned. The sole source import is the predecessor Physics leaf; the bounded
78-module PhysProof/QuantumInfo import walk contains no Targets module and no
GridIsoperimetry. Existing dependencies and root imports are unchanged.

Twelve routed manuals remain byte-identical to manuals fully read earlier in
this continuous session; `imports-and-reading.json` records unchanged prior
reading, not a new full reread. Seven supporting dependency hashes were
reverified. The cache was privately reflinked from the stable predecessor under
its shared build lock, with a distinct representative inode and no .lake symlink.
That seeded cache is not independent clean-replay evidence.

## Validation and attempt boundaries

Both attempts used
`bash scripts/lake-build.sh PhysProof.Physics.Quantum.GridEntropyRegionDistance`
in the assigned worktree, with explicit Codex/task/worker identity,
`PHYSPROOF_SESSION_ID` unset, and `LAKE_NO_EMIT=1`.

Attempt 1 has actual wrapper exit 1. All five exported theorem proofs and guards
elaborated with standard-trio reports, but three inline controls failed to
normalize finite-set empty/universal sets against lattice bottom/top. Two
unused-simp warnings accompanied the failed control. The entire attempt remains
FAILED; passing named declarations alone did not validate the package.

Attempt 2 has actual wrapper exit 0: 18,344 jobs, own leaf 13 seconds, five guards,
five checks, three explicit reports containing only `propext`, `Classical.choice`
and `Quot.sound`, and zero own diagnostics. Only three example simp lists changed
between snapshots; all five public statements and proof bodies are byte-identical.
No budget, recursion, linter or trust overrides were added.

Final source SHA-256:
`328533b2ba077e9b3f2b40704542fd18d4079c8be68e592bf226c39be4507ec1`.
Final complete raw-log SHA-256:
`f36d60e185f82979238abe074055c2e1a51b88ee655cb2706ad569abc46e58ab`.
Exact source snapshots, actual exit sidecars and subprocess receipts are retained.
Lossless gzip logs preserve all original bytes, including thirteen trailing-
whitespace lines in each raw log. `log-manifest.json` records raw/stored hashes,
sizes and roundtrip checks. `gzip -dc build-attempt-N.log.gz` recovers the original
raw bytes. The readable target excerpt supplements the complete log.

Historical dependency replay paths and warnings remain in the raw evidence.
The actual new-leaf compiler invocation is in this worker's private worktree.
Author targeted incremental compilation and peer source/log observation are
distinct from independent clean replay, external-kernel replay, a full canonical
integration build and publication.

## Signed source, review and handoff

Source commit `edd4aa7595a579e6810393e411f2ff85ff756f3a` has a verified good signature (`G`).
Normal secrets and bound hooks passed. The catalogue guard warned that a fresh
catalogue would differ and explicitly left the working `.sorry-db` unchanged.
No foreign catalogue was staged and no hook was bypassed.

The parent and both independent peers accepted the exact final source and
observed author build with no actionable findings. `reviews.json` retains their
source/log bindings and evidence grades. The parent authorized normal signed scoped commits and branch push.
The parent handles worker coordination, mailbox and registry submission. The
named Gemini integrator alone owns canonical integration, lifecycle and
publication. This worker performed no mailbox, registry or global lifecycle
actions and changed no existing source or root imports.
