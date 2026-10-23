# Completed symmetric-sector L² realization

The new module constructs a complex linear isometry from each actual completed
bosonic sector into the genuine product-measure L² space. It proves exact
intertwining between second-quantized one-particle phase evolution and the
ambient multiplier by the sum of the frequencies, at every positive or negative
time. Its range is closed and invariant under those phases.

This is mathematical support for the joint-spectrum construction. It retires
no axiom by itself and makes no surjectivity claim onto ambient L².

## Source and ownership

- Base: `17f197c73417a9710c358e8d4728b5e81f939bfa`, fetched `origin/main`.
- Branch: `codex/symmetric-l2-realization-2026-10-22`.
- Claims: `symmetric-l2-realization-2026-10-22` and the separately authorized
  `symmetric-l2-gram-export-2026-10-22`.
- New source: `PhysProof/Physics/QFT/FreeField/SymmetricL2Realization.lean`.
- Existing source: only a 901-byte public `inner_pureTensor` export appended to
  `PhysProof/Physics/QFT/FreeField/FockSpace.lean`.
- `preservation.json` proves all previous Fock bytes are unchanged. Scalar,
  Validation, canonical reports and lifecycle state are outside this work.

The source uses the full Gram-permanent norm already present in FockSpace.
Consequently the permutation sum is normalized by `1 / sqrt(n!)`, not `1 / n!`.
The completed extension is justified by exact Gram equality on finite formal
combinations and dense completed pure tensors. All representative equations are
almost-everywhere equations. The empty-sector norm-one and concrete nonzero
repeated two-particle norm-square-two controls check normalization and the
vacuum boundary case.

## Verification

Command: `python3 META/symmetric-l2-realization-2026-10-22/build.py 04
PhysProof.Physics.QFT.FreeField.SymmetricL2Realization`.

This executes the ordinary `bash scripts/lake-build.sh` wrapper in the owned
worktree with explicit worker identity, no assigned session, and
`LAKE_NO_EMIT=1`. The private writable cache was a reflink copy of a completed
release cache. Build04 passed **8282 jobs**, with **893 Lean/config inputs
unchanged**, no new-module warnings, twelve strict guards in the new module
and one strict guard on the Fock export. Both headline printed closures contain
exactly `propext`, `Classical.choice`, and `Quot.sound`.

- Realization source SHA256:
  `c0e26ab69f54e7a33628f26b35f029371df1608b7e99e10528f59df890e82761`.
- Fock source SHA256:
  `fbefb5c901ddad6e7ca9232a3e451a140fd2750d16f59ca5d3789724d79c51b1`.
- Build04 log SHA256:
  `a4168aaefef601ea8b98e48487cfdfa3dd76753f96e09be0538f40b4a4e02a75`.

Build01/02 failures and their unchanged-input receipts are preserved. Build03
passed; build04 removed only an automatically included unused SigmaFinite
premise on an algebraic density lemma. `LEAN_NUM_THREADS=2` was supplied, but
inspection showed this Lean release uses its native concurrency default unless
given `-j`; the environment variable is not evidence of an effective thread cap.

Scoped source scans cover the new module and only the appended Fock export.
Axiom-discharge, conditional-form, exfalso-vacuous and degenerate-witness scans
have zero findings. The degenerate scan is explicitly registry-free corpus
mode. The unused-hypothesis scan has one low-confidence lexical finding:
`hω` in `measurable_totalFrequency` is genuinely consumed by `fun_prop`; the
measurability conclusion does not hold for arbitrary nonmeasurable frequencies.

Parent's independent mathematical review is bound to the two final source
hashes above. It confirms actual Fubini, full Gram normalization, dense
completion, all-time phase intertwining and nonzero controls. No reviewer ran
a duplicate build or changed this source.

## Coordination and remaining work

The first 30-minute leases expired around the first long build/correction;
the same-owner tokens renewed both still-reserved claims for two hours.
`lease-renewal.json` records exact timing and the lapse openly. No ownership
was released or reassigned, and no foreign source was touched.

The immutable `compression-stage.lean.txt` is uncompiled planning material.
Its compression portion was transferred to the foundations agent's separate
claimed module. Its phase-to-projection portion belongs to this worker's next
separate `BorelPVMInvariantSubspace` lane. Neither draft is imported or counted
as proved here. Parent owns actual Scalar assembly, integration and publication.
