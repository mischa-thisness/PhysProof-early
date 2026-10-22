# Second quantization on completed Fock space

This branch constructs the actual second quantization of an arbitrary complex
one-particle linear isometry. It is a pure support result for a future Scalar
representation construction. No existing axiom has been retired by this branch.

Base: `931956883e6690fcf5f09c96f440f769d3400a30`, the fixed reviewed release
predecessor explicitly assigned by the parent coordinator. Branch:
`codex/fock-second-quantization-2026-10-22`. Owner: Codex Fock second quantization
worker; no session assigned. Owned paths are the new
`PhysProof/Physics/QFT/FreeField/FockSecondQuantization.lean` and this META directory.
Existing source, declarations, and signatures are unchanged.

## Construction and interface

All APIs are in `PhysProof.BoseFockSpace`.

- `secondQuantization h T : BoseFockSpace h →L[ℂ] BoseFockSpace h` is constructed
  from formal finite linear combinations of pure symmetric tensors. Equality of
  their Gram inner products supplies the norm bound and makes the continuous
  extension agree on their dense image. No representation or covariance datum
  is assumed to construct the map.
- `secondQuantization_pureFock`, `secondQuantization_inner`,
  `secondQuantization_isometry`, `secondQuantization_vacuum`,
  `secondQuantization_comp`, and `secondQuantization_id` establish its expected
  tensor action, isometry, vacuum preservation, and functoriality.
- `secondQuantizationSector`, `secondQuantization_single`, and
  `secondQuantization_apply` describe its action on each entire completed sector.
  The extension from algebraic symmetric tensors uses closed equality sets and
  the genuine Hilbert completion. It does not identify a completed sector with
  its algebraic subspace.
- `secondQuantization_mem_finiteParticle` preserves the exact existing domain.
  Creation and annihilation intertwine first as bounded maps between fixed
  completed sectors. The component formula then proves
  `secondQuantization_segalField` for every finite-particle vector. The full
  unbounded Segal field is never treated as a continuous Fock operator.

The input `T : h →ₗᵢ[ℂ] h` need not be surjective. Annihilation covariance is valid
for the transformed label `T f`, since every contraction coefficient is preserved
by `T.inner_map_map`. The source imports no ScalarField module and uses none of
its six remaining model assumptions.

## Controls and validation

The scalar-phase theorem proves that a unit phase `c` acts as `c^n` on degree `n`.
A concrete quarter-turn sends a normalized nonzero one-particle state to `I`
times itself and differs from identity. It sends a nonzero two-particle state to
its negative; nonvanishing follows from the genuine annihilation contraction.
The third control instantiates Segal covariance on a nonzero one-particle input
with nonzero field label, retaining both contraction and creation terms.

Final command, through the mandatory wrapper:

```sh
LAKE_NO_EMIT=1 bash scripts/lake-build.sh PhysProof.Physics.QFT.FreeField.FockSecondQuantization
```

The runner supplies the explicit worker/investigation, unsets the session,
and uses a private COW `.lake` with two Lean threads. Build06 passed **8276 jobs**,
exit 0, **889 unchanged Lean/config input hashes**, **20 strict pure-kernel
guards**, and no owned-source warnings. Both the construction and headline
covariance theorem print exactly `propext`, `Classical.choice`, and `Quot.sound`.
This is a targeted local wrapper check, not a standalone clean kernel replay
or a combined integration/full-build receipt.

Source SHA256: `4a545556fc5cde12b11f818a525d6065573ee8d6833347351805b2c0e5714cfe`.
Final log SHA256:
`3133b4c551e815c3ce8684610000702d0b0d215acc84fca6d8f4f24ba705fa2c`.
See `build06-result.json`, `build06-inputs.json`, and `build06.log.gz`.
All six attempts are retained. The substantive core passed build03; builds04–06
completed the nonidentity controls (beta normalization, then the imaginary-part
contradiction `I ≠ 1`). No admitted proof or new axiom was committed.

All five scoped honesty scanners found zero issues. The degeneracy scan ran
without the global registry, as recorded by its `registry_missing` flag; it is
an owned-source corpus scan, not a global registry audit. `git diff --check`
passes. The exact scan copy is retained with a `.lean.txt` extension.

## Handoff boundary

The independent analysis reviewer has reviewed the full mathematical core;
its final hash-bound review will be appended as evidence. A future Scalar adapter
must construct the actual one-particle phase/pullback isometry using Lorentz
mass-shell measure invariance and the correct transpose Fourier formula, then
use this Gamma map for the three existing representation/vacuum/covariance
claims. Those claims are not counted as retired here. Existing Scalar ownership,
Gemini Validation scopes, main integration, and publication stay with their
respective owners. Normal hooks/signing and worker-branch submission are used.

## Final review and submission followup

Source checkpoint `2f290a62dfc7e1031d1d440cf67e756fe15611d9` is signed and
pushed. The final independent analysis review is PASS, explicitly bound to the
source hash above and including all concrete phase controls. See
`independent-review.json`. No source bytes changed after build06. Both normal
hooks and signing completed; the catalogue-drift hook warned without modifying
`.sorry-db`, which remains integrator-owned. This followup is evidence only.
