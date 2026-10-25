# A separate Pati–Salam candidate passes the exact kernel compatibility test

`PatiSalamHyperchargeCandidate.lean` constructs an actual homomorphism on the
existing matrix groups and proves

```text
(Subgroup.zpowers diagonalSign).comap betaPlus = inclSM.ker
```

Here `diagonalSign = (-I₄, -I₂, -I₂)` in the existing **unquotiented** product
`SU4 × SU2 × SU2`. The new candidate is

```text
betaPlus(h, g, a) = (diag(a h, a⁻³), g, diag(a³, a⁻³)).
```

These exponents match the explicit β formula in
[Baez–Huerta, §3.3, PDF page 54](https://arxiv.org/pdf/0904.1556#page=54),
after reordering factors to the repository's convention. The primary PDF text
was checked on 2026-10-25. The old SU(4) block is `diag(a⁻¹ h, a³)`;
the candidate is separately named and leaves the old map untouched.

The homomorphism reuses the old SU(4) homomorphism at the inverse circle element,
and takes the unchanged SU(2)L and SU(2)R factors. Explicit matrix theorems check
each resulting factor. This reuse supplies genuine unitarity and determinant
proofs without changing the old definition or using any retained GUT axiom.

## Exact results and controls

| Result | Proved content |
|---|---|
| `betaPlus_eq_one_iff` | `β₊(h,g,a)=1` iff `a³=1`, `h=a⁻¹ I₃`, and `g=1`. |
| `diagonalSign_sq`, `diagonalSign_ne_one` | The actual sign has order two and is not the identity. |
| `mem_sign_iff` | Its generated subgroup contains exactly identity and sign. |
| `betaPlus_mem_sign_iff`, `sign_preimage_eq_SU5_kernel` | The preimage of that subgroup equals the existing SU(5) kernel, in both directions. |
| `old_mismatch_not_one` | The boundary witness `(ω I₃,I₂,ω)` is not killed by β₊. The fixed predecessor proves the old map kills it. |
| `candidate_differs_from_original` | The two actual homomorphisms are distinct. |
| `sm_generator_maps_to_sign` | The existing generator, whose circle phase is **positive** `exp(iπ/3)`, maps to the sign. |
| `sm_generator_square_maps_to_one` | Its square maps to the identity. |

The proof of the preimage equality extracts the two block equations from
`inclSM x = 1`. The determinant of the SU(2) equation yields `(a³)² = 1`, hence
`a³ = ±1`. Both choices make all three candidate factors the same scalar sign.
Conversely, the candidate's scalar SU(4) and SU(2)L components recover the two
SU(5) identity blocks. The argument proves the necessary compatibility directly;
it does not assume a Spin inclusion or the desired commuting square.

The sign is a concrete nonidentity image, and the old mismatch is a concrete
nonidentity image. These controls rule out a trivial-map solution. The kernel
characterization is exact; this leaf does not additionally claim a cyclic-group
equivalence merely from the notation “Z₃.”

## What remains before a joint Spin(10) model

The fixed faithful SU(5) lift is a separate construction. To build the intended
Pati–Salam leg and compare it with that lift, the remaining obligations include:

1. Actual identifications of native `SU4` with `EuclideanSpin.Spin 6`, and of
   native `SU2 × SU2` with `EuclideanSpin.Spin 4`, with coordinate conventions,
   continuity and explicit central-sign behavior.
2. A genuine Clifford block homomorphism from `Spin 6 × Spin 4` to `Spin 10`,
   with its exact diagonal-sign kernel and its actual vector action.
3. Compatibility of these coordinate choices with the existing SU(5)
   realification/lift, followed by the full commuting-square theorem.
4. A separately reviewed migration of the original maps and retained axioms,
   respecting the owner-retained joint-model decision. No such migration is
   included in this submission.

Numeric phase exponents alone are not a formal fermion representation, and the
kernel equality alone is not the full Spin commuting diagram. Existing prose,
including differing hypercharge/charge-conjugation conventions, is preserved.
This leaf retires no axiom.

## Reproduction and evidence

Task `pati-salam-hypercharge-candidate-2026-10-25`, assigned worker session
**1015**, explicitly depends on `gut-embedding-kernel-boundary-2026-10-25` at
reviewed SHA `f3f3d6da3e85e56ba2c212b4a8adada92d5d9bb0`. The exact predecessor
is used so its old-map obstruction remains a direct formal control. Managed
worktree creation completed and registered at
`/home/mischa/.codex/worktrees/pati-salam-hypercharge-candidate/PhysProof`,
branch `codex/pati-salam-hypercharge-candidate-2026-10-25`. The exact two-path
claim precedes all source writes. Fresh seats and claims were inspected; the
foreign-owned original GUT files were preserved.

The frozen 285-line source has SHA-256
`8585394c50d08689f08a02f93b1a847b603a17ad6d80e4dd998594bc2b0ef98b`.
All **2,280** pre-existing tracked Lean files, including **967** under
`PhysProof/`, retain their baseline hashes. These are this dependency snapshot's
file counts, not a canonical-release inventory.

With explicit worker identity, session 1015, `LAKE_NO_EMIT=1`, two Lean threads
and a private writable reflink cache, the final source passed:

```text
bash scripts/lake-build.sh PhysProof.Physics.GUT.PatiSalamHyperchargeCandidate
Built PhysProof.Physics.GUT.PatiSalamHyperchargeCandidate (13s)
Build completed successfully (8298 jobs).
```

All **15** strict guards passed. Four complete actual axiom reports contain only
`propext`, `Classical.choice`, and `Quot.sound`. The leaf has zero warnings;
dependencies replayed 589 inherited warnings. `Spin10Model` and its retained
diagram/inclusion axioms are absent from the 35-module PhysProof import closure.
Other imported modules have unrelated assumptions; the named guards independently
exclude them from these results.

Eight bounded source scanners returned zero findings. The two `rfl` component
formulas were classified as interface lemmas. The one-file scanner corpus has
no degenerate-witness registry and skips three external symbols; these limits
are explicit in `scans.json` and `validation.json`.

Attempt 1 exposed product-instance, projection, matrix-scalar and finite-order
elaboration issues. Attempt 2 left three helper failures and correctly failed
the strict dependency guards. Attempt 3 passed the final unchanged source.
Every attempted source and full build log is retained privately with hashes;
compact actual diagnostics and complete axiom reports are tracked in this META
directory. No check, hook or signature was bypassed. This is targeted local
validation, not an independent kernel replay, full integration build or
publication receipt.

In plain language: the candidate now identifies the same starting points as the
SU(5) route once the Pati–Salam diagonal sign is identified. That removes the
specific kernel obstruction, but the maps into their common Spin(10) destination
still need construction and comparison. Confidence 95/100: the analogy captures
the equivalence classes but suppresses their matrix and topology structure.
