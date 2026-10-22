# Bounded Fock implementers force one-particle isometry

Author: Codex Fock implementer rigidity worker, foundations subagent.
Task: `fock-implementer-rigidity-2026-10-21`; no assigned session.
Source checkpoint: `043f18a7e99f4967917db8337adf9bf9637e4fe4`.
Branch: `codex/fock-implementer-rigidity-2026-10-21`.
Reviewed dependency: `550614612582d00b1581af2b438aff08ae0389d2`, the Fock cyclicity submission.
Final source SHA-256: `5b763781fc8e2cab43eb1780aa128ebb3736db822fea3733d4a9cb9d154bce8a`.

## Result and exact premises

`BoseFockSpace.oneParticleIsometryOfCovariance` constructs a complex-linear isometry
on an arbitrary complete complex one-particle Hilbert space from two bounded operators
on its actual completed bosonic Fock space. Its inputs are:

- a label map `R : ι → h` whose complex linear span is dense;
- forward and reverse label maps `a b : ι → ι`, with `b (a f) = f`;
- bounded complex-linear Fock maps `U V` preserving the vacuum;
- actual Segal covariance of `U` with `a` and of `V` with `b`, on finite-particle inputs.

The accompanying `_label` theorem proves that this isometry takes `R f` to `R (a f)`.
There is no premise saying either Fock map is isometric, that they are inverses, that they
form a group representation, or that they preserve the finite-particle domain. No
additivity of the abstract labels or their maps is assumed. The complex span density
hypothesis is sufficient; the label set itself need not be dense.

This branch adds a pure mathematical support module. It does **not** modify ScalarField
or retire an existing axiom. The separate isometric-intertwiner proof and the actual
Scalar adapter must still connect this one-particle isometry to Fock unitarity. Any
model-level use must retain the original covariance, vacuum, and operator-data debt.

## Proof content

1. The existing creation ladder has norm squared `n! * (norm f ^ 2)^n`, by its genuine
   creation/annihilation adjoint recursion. It is exactly the repeated completed pure tensor.
2. The top sector of a field word is its completed pure tensor. Subtracting that tensor
   leaves only lower sectors. No unbounded operator is applied to a full-Fock-norm limit.
3. Word transport preserves the closed particle cutoffs, by the exact cutoff-density
   theorem and continuity of the bounded implementer. This gives its mixed top-sector action.
4. The canonical isometric embedding `J : h →L[ℂ] Fock h` sends `f` to the one-particle
   excitation of the vacuum. The induced bounded map is exactly `J.adjoint ∘ U ∘ J`.
   Its action on labels follows from one-letter covariance, not a chosen basis or inverse.
5. Both sides of the mixed top-sector identity are continuous complex-multilinear maps.
   Coordinatewise dense-span extension proves that identity on **all** complex vectors
   before specializing to repeated tensors. This avoids the invalid shortcut of extending
   norm preservation from only a real label set to its complex span.
6. Applying the fixed operator-norm bound in every degree cancels the positive factorial
   factor. If the one-particle norm ratio exceeded one, its powers would be unbounded.
   Thus the induced map is globally contractive. The reverse implementer is also
   contractive, and its composition with the forward one is the identity by dense linear
   extension of `b ∘ a = id`. The two bounds give the genuine isometry.

## Validation and controls

The required wrapper ran as
`python3 META/fock-implementer-rigidity-2026-10-21/build.py 07 PhysProof.Physics.QFT.FreeField.FockImplementerRigidity`,
which invokes `bash scripts/lake-build.sh` with explicit worker identity, session unset,
`LAKE_NO_EMIT=1`, and four Lean threads. **Build07 passed 8,275 jobs**, in 13.07 seconds.
All 877 Lean/config input hashes were unchanged during compilation and remained unchanged
at final evidence capture. This is a targeted worker build, not a full root build or an
independent clean kernel replay. Existing imported FockSpace warnings remain; the new
module emits no warnings.

All **25 strict pure-kernel guards** pass. The headline global one-particle isometry and
reversible label-norm theorem print precisely `[propext, Classical.choice, Quot.sound]`.
The full build07 log SHA-256 is
`3c21ede4cfb63725e14f67106432a46b4c5db90e8125c6c137a26363b435c39b`.
Full raw logs are compressed without deleting or relabeling failed attempts; builds01–05
record the actual elaboration repairs, build06 passed the core, and build07 passed the
final interfaces and controls. Each run has its input hash manifest and exit receipt.

Concrete controls prove the nontrivial factorial norm `norm(y 1 3)^2 = 6`, exclude any
bounded implementer that doubles every one-mode label, and use real labels to derive the
norm of the induced action on the complex direction `I`. The latter exercises the dense
complex-span extension even though `I` is not a real label.

Four bounded scanners on this new module report zero findings: vacuity, conditional form,
axiom discharge, and exfalso. `git diff --check` passes. These heuristic checks supplement
the actual Lean proofs and strict guards.

The analysis subagent independently read the whole final source, recomputed its hash,
and reviewed the finite cutoff, factorial growth, adjoint extraction, multilinear density,
and inverse-action steps. It found no mathematical or interface concerns. Its review is
recorded in `independent-review.json`; it did not perform a duplicate build.
The physics subagent independently reached the same conclusion and rehashed the source,
input entry, and full successful log; see `independent-physics-review.json`.

## Coordination and handoff

Only the new support module and this META directory are owned. No existing Lean source
was edited. The private writable `.lake` was COW-copied from the completed Fock dependency
worktree and checked with `setup-worktree.sh`. No symlink, timestamp normalization, or
freshness bypass was introduced. Atomic claims and explicit dependency lineage were
recorded before writing; the lease was renewed during the task.

The source checkpoint is signed and pushed with normal hooks. The registry submission
pins the final metadata-complete tip. Merge fixed SHAs only after review. The new file
imports FockCyclicity, not ScalarField, so later adoption does not introduce a cycle.
Gemini's experimental Validation scopes and other foreign work remain untouched. No
session lifecycle, canonical report regeneration, main integration, deployment, or
publication occurred.
