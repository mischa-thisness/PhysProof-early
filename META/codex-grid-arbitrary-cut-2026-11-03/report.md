# Every cut can attain its smaller-side entropy bound

For every positive local dimension q and every region A of a finite square grid,
`exists_state_entropy_eq_min_volume` constructs a normalized pure vector with
entropy `min(|A|, |Aᶜ|) * log q`. The helper
`exists_state_entropy_eq_volume_of_card_le_compl` handles the smaller-side case.
These are two new theorem exports in `PhysProof/Physics/Quantum/GridArbitraryCut.lean`.

Choose an equally sized subset B of the exterior of the smaller region. A
maximally entangled ket pairs configurations on B and A, and the unused exterior
sites carry a pure factor. The existing nested partial-trace API identifies the
actual grid marginal. Equality of the two marginal entropies computes its value;
complementary entropy handles the other size ordering. The smaller side is the
capacity limit, and this construction fills it.

This is an arbitrary-cut kinematic saturation result. It supplies no local
preparation algorithm, geometric site pairing, Hamiltonian, ground-state
property, or spectral gap. It can support a later strip-sharpness theorem once
that strip's cardinality and boundary are supplied. No existing target was changed.

## Exact source and scope

- Base: `446410fe901071f1c68048c31e922e8ce52f6a1c`; fresh parent-provided main base, no dependency merges.
- Branch: `codex/grid-arbitrary-cut-2026-11-03`.
- Signed source commit: `caa4008739a490a83bca64dc3160daaade5d135a`; good signature verified.
- Source SHA-256: `2896cbf5b301c0c3ef98668cf62704dedacfc5035d5da969eca3812502408769`.
- Owned paths: the new leaf and this evidence directory. Root imports and
  existing source files are unchanged.

## Validation and attempt boundary

The final targeted `bash scripts/lake-build.sh PhysProof.Physics.Quantum.GridArbitraryCut`
completed **18,308 jobs**, with the new leaf built in **8.8 seconds**, no leaf
warnings or errors, both pure-kernel guards passing, and both explicit axiom
reports restricted to `propext`, `Classical.choice`, and `Quot.sound`.

Inline controls exercise both unbalanced orientations on a four-qutrit grid,
positive entropy, the balanced case, empty/full cuts, and local dimension one.
The initial attempt failed on generic lattice lemma namespaces and a minimum
coercion; the actual MES/reduction construction needed no mathematical revision.
Both attempt source snapshots and full logs remain available. Full logs were
losslessly compressed after review; `validation.json` records compressed and
uncompressed hashes, and `build-final-target.log` is an exact final-target excerpt.

Two peer agents independently reviewed the final source and observed the final
author log. The parent independently reviewed the final source. All returned
PASS with no actionable findings; details and exact source binding are in
`review.json`. Normal signing and commit hooks ran; the advisory catalogue drift
was retained for integrator closeout, with no canonical store edit.

This is a local incremental target build in a private writable cache. Replayed
dependency diagnostics retain historical cache-origin paths and inherited warnings;
the final target's command uses this worktree. No full aggregate build, clean
independent replay, external-kernel acceptance, canonical integration, or public
readback is claimed.

## Handoff

The parent submits the fixed signed worker tip and `validation.json`. Gemini,
as named integrator, owns any root import, canonical validation, store updates,
landing and publication. The source proof and evidence package are ready for that
handoff; those later stages require their own receipts.
