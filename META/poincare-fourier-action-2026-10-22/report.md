# Fourier covariance of the actual Poincaré test action

The new `PoincareFourierAction.lean` proves the Fourier formula needed to construct
an actual free-field Poincaré representation: inverse affine pullback becomes a
positive translation phase and the transpose Lorentz action on frequency space.
This is a proved support result; this lane changes no existing axiom declaration
and does not claim the later Scalar construction is already complete.

Owned source SHA256:
`82df7bbce1d725c580bcd6a54b1458d1399f0967db3038daeb0a4f3aade88f5a`.
Base: `931956883e6690fcf5f09c96f440f769d3400a30`, explicitly assigned reviewed
release candidate containing the preceding twelve retirements and current main.
Branch: `codex/poincare-fourier-action-2026-10-22`.
Owner: Codex Poincare Fourier action worker; no session assigned.
Owned paths: `PhysProof/Physics/QFT/FreeField/PoincareFourierAction.lean` and this META.
No Scalar, Validation, canonical reports, lifecycle or publishing files were edited.

## Exact interface and mathematics

Namespace `PhysProof.PoincareFourierAction` exports:

- `fourierInv_comp_inverse_affine`: for a finite-dimensional real inner-product
  space and a volume-preserving continuous linear equivalence A, the inverse
  Fourier transform of `x ↦ f (A.symm (x-a))` at p equals
  `exp(2πi⟪a,p⟫) * fourierInv f (A.adjoint p)`. Translation and the actual
  measure-preserving equivalence justify both changes of variables. Total
  Bochner integrals make the identity valid for arbitrary functions; no
  integrability or Schwartz regularity is asserted for such arbitrary functions.
- `lorentzEuclidean` and `lorentzEuclidean_measurePreserving`: the actual
  restricted Lorentz matrix acts as a continuous linear equivalence in the
  Euclidean Schwartz norm and preserves four-dimensional volume by determinant one.
- `lorentzEuclidean_adjoint_apply`: its Euclidean adjoint is exactly matrix transpose.
- `fourierInv_poincareActTestFn`: the actual existing real Schwartz action,
  pointwise complexified, satisfies the formula with positive phase and
  `(sl2c_to_lorentz g.2).val.transpose` acting on the Fourier variable.
- `fourierInv_translation`: the arbitrary-test translation specialization.

The pointwise identification with `poincareActTestFn` is definitional. The module
imports Wightman/Poincaré action definitions through `PoincareActionLaw`, with no
Scalar representation, covariance, unitarity or vacuum axioms. Ordinary volume
preservation is explicitly distinct from mass-shell measure preservation. The
latter and completed Fock second quantization are independent concurrent lanes.
The eventual Scalar adapter can use `SchwartzMap.fourierInv_coe` to identify its
Schwartz-valued transform with the functional transform in this interface.

## Controls and validation

Controls cover arbitrary real Schwartz tests under identity and translations,
a positive quarter-period phase equal to `I`, and the actual SL2 diagonal matrix
`diag(2,1/2)`. Its induced Lorentz boost has the t/z block
`[[17/8,15/8],[15/8,17/8]]`. The checked transpose-not-inverse theorem rules out
silently using Euclidean orthogonality for a boost. These controls distinguish
both the Fourier sign and the frequency-transform conventions.

Final wrapper invocation, supplied by `run-build.py`:

```sh
LAKE_NO_EMIT=1 LEAN_NUM_THREADS=2 bash scripts/lake-build.sh \
  PhysProof.Physics.QFT.FreeField.PoincareFourierAction
```

The runner sets explicit worker/investigation identity and unsets session ID.
Build08 passed **8305 jobs**, exit 0, **889 unchanged Lean/config input hashes**,
**eight strict pure-kernel guards**, and **zero warnings in the owned source**.
The main printed closure contains only `propext`, `Classical.choice`, and
`Quot.sound`. Final uncompressed wrapper log SHA256:
`af7822f2a9377021dd94c4aeb032b3f6d84ca955301ff74a1db4a94192527f69`.
See `build08.json`, `build08-inputs.json`, and `build08.log.gz`.

All eight attempt receipts and losslessly compressed logs are preserved.
The first four attempts fixed coercion/rewrite details; build05 passed the core;
build06 exposed finite-index normalization in the boost control; build07 passed
all statements with two style warnings; build08 removed those warnings. Failed
elaboration can produce `sorryAx` diagnostics from the strict guards, which
correctly rejected those incomplete builds; no source `sorry` or axiom was added.

The analysis peer independently read the frozen whole source and recomputed its
hash, confirming the mathematical argument and controls. See
`independent-review.json`. Five scoped scanners found no owned findings; the
witness scanner's missing-global-registry flag is preserved and is not a global
registry audit. `run-scans.py`, exact `.lean.txt` source copy, raw scanner outputs,
and `scans.json` retain scope and commands. `git diff --check` passed.

Private writable `.lake` was copied using COW from the completed Poincaré action
worker and confirmed by `scripts/setup-worktree.sh`. No `.env` was copied, no
source timestamps were normalized, and no source changed during its builds.
Replayed dependency logs may contain their original worker paths; the actual
new module compiler invocation and output artifacts belong to this worktree.
This is a targeted local wrapper build and strict Lean axiom audit with independent
source review, not a full integration build or independent clean kernel replay.
Normal hooks/signing and fixed-SHA registry submission are required for handoff;
submission is distinct from canonical landing or publication.

## Independent parent-release evidence audit

At the parent's request, a separate read-only audit verified its existing
`931956883e6690fcf5f09c96f440f769d3400a30` release build. This worker changed no
parent files and ran no duplicate build. `review-release.py` and
`release-independent-review.json` bind the result to receipt/log/lineage hashes.

The audit independently rehashed all **889** source/config inputs against exact
Git content and recorded actual mtimes, all **7088** project artifacts, and
**886** fresh `.ilean` files. It verified **750** unchanged source mtimes from the
completed twelve-retirement predecessor, **5584** identical and **1504** changed
artifacts, and **8323** unchanged dependency trace hashes/mtimes. All **28**
accepted batch Lean files and **142** current-main Validation files remain byte
identical. An independent nested-comment/string-aware declaration scan confirms
**124 → 112**, exactly twelve removed axioms and zero added. The full wrapper
record is exit 0, empty target, **9202 jobs**, **188** genuinely rebuilt modules.
No source/cache discrepancy was found. Dashboard production, deployment and
public readback are outside this audit.

## Reflection and next handoff

Keeping the generic affine integral identity separate from the Lorentz
coordinates made the convention easy to verify. Explicit pointwise integrand
factoring avoided fragile rewriting across bundled linear-map coercions. The
boost control is essential: the Fourier dual is transpose even though Lorentz
matrices preserve a different, indefinite bilinear form.

The next construction joins this exact Fourier formula to the separate
mass-shell measure-preserving transpose action and completed Fock second
quantization. That mathematical work, and any retirement of Scalar data or
covariance axioms, remains with the allocated peers and parent integrator.
