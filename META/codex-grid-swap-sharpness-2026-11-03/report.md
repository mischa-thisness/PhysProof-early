# One SWAP attains the factor-two selected-crossing bound

Author: Codex swap sharpness worker.
Task: `codex-grid-swap-sharpness-2026-11-03`.

The new leaf constructs a normalized two-by-two qubit vector with a Bell
pair inside each column, hence a pure product across the left-column cut.
A genuine SWAP unitary on the top horizontal edge turns it into two diagonal
Bell pairs. Its actual output vector is proved equal to a specified
`maximalCutState`, so the existing actual-reduction theorem gives cut entropy
`2 * Real.log 2`. Exactly one selected gate crosses the cut.

Consequently the existing factor-two selected-crossing allowance for arbitrary
pure cut-product inputs is attained, and replacing its coefficient by one
would fail. This input is internally entangled on each side; it is not the
basis product input of the sharper one-layer theorem.

## Actual state and operator construction

`swapCut` is the left column `{(0,0), (1,0)}`. Private coordinate equivalences
order the sites of each column from top to bottom. `swapInput` is the actual
`regionProductState` of the two reindexed `Ket.MES (Fin 2)` kets. Its norm-one
and zero-cut-entropy theorems are derived from the existing product-state APIs.
The existential product-factor theorem exhibits those constructed factors;
no input entropy premise is assumed.

`swapGate` is an actual `EdgeGate 2 2`. Its local matrix is the permutation
matrix for the configuration equivalence that exchanges the values at the
two top-row endpoints. The pinned library establishes this matrix's unitarity.
The grid's actual `liftLocal` and `asMap` executor are used throughout.

`coefficientMatrix_liftLocal` and `PEquiv.toMatrix_toPEquiv_mul` reduce this
operator action to the actual row permutation of the coefficient matrix.
Four explicit corner evaluations identify the resulting amplitudes. The
initial amplitudes are `1/2` exactly when the two values inside each column
agree. After the SWAP, they are `1/2` exactly when opposite diagonal values
agree. This is precisely the specified `swapPairing` used by `maximalCutState`.
The equality is an exact vector equality, including its positive phases,
not an assumed entropy value or only a density-matrix equivalence.

The headline exports are `swapGate_prepares_maximalCut`, `swapGate_entropy`,
`swap_selectedCrossing_sharp`, and `swap_boundary_saturation`. There are eleven
public declarations in total: four definitions and seven theorems, each with
a transitive `assert_pure_kernel` guard. No statement was weakened, and no
new admission or project axiom was introduced.

## Scope and controls

The final diagonal pairs cross the cut, but are not nearest-neighbor edges.
The proof therefore uses the general maximal-cut reduction theorem, not the
Bell-layer formula restricted to selected actual edges.

The geometric boundary of this cut is two. The same example satisfies
`S = Real.log 2 * boundary swapCut`. It refutes the coefficient-one
selected-crossing extension to arbitrary pure cut-product inputs; it does
not refute the coefficient-one geometric-boundary inequality. No local
Hamiltonian, ground-state or spectral-gap property of the output is asserted,
and the original `UniformAreaLaw` target is unchanged.

Three inline controls use the actual executor:

- Two applications of the supported SWAP return every input vector.
- The identity gate on the same crossing edge leaves this input's cut entropy zero.
- The all-zero basis product vector is fixed by SWAP, distinguishing it from
  the internally entangled input used by the counterexample.

## Source, provenance and validation

Fresh fetched `origin/main` base:
`09c5fa718ec4084b3641f1c70e16c25e1afd5b65`.
There is no dependency merge or unpublished source dependency. In particular,
the leaf does not import the later `GridLayerEntropy` submission. Only
`PhysProof/Targets/GridSwapSharpness.lean` and this claimed META directory
were written. Existing source, root imports, journals and lifecycle files
were not modified.

Final source SHA-256:
`cbc45d9e2a0e1b83e010a79ba96ab367098d398a4cfe82068030d11d54222bf6`.
Final plain log SHA-256:
`b4ac803da32e02bb5725d682e83a8bd4a0329bde15be0d58f9953f48d13b86b5`.

The route-selected manuals were verified in this worktree against the exact
complete contents already read during the collaboration. Their hashes are
recorded in `validation.json`. A source search found no existing actual grid
SWAP entropy-sharpness result. The existing product-state, local-operator,
permutation-matrix and maximal-cut APIs were inspected before implementation.

Every attempt ran the wrapper in the claimed private worktree, with owner
identity, worker role, task investigation ID, session variable unset, and
`LAKE_NO_EMIT=1`:

```sh
bash scripts/lake-build.sh PhysProof.Targets.GridSwapSharpness
```

Final attempt 5 passed: exit zero, 18,336 jobs, own leaf 14 seconds, zero own
warnings or errors. All eleven guards passed; all three explicit axiom
reports contain only `propext`, `Classical.choice`, and `Quot.sound`.
The project default `maxHeartbeats = 500000` was retained without a local
override. The full log preserves existing dependency warnings and admissions;
their presence is not a new-leaf diagnostic or a claim that the whole imported
development is admission-free. The new exports' dependency guards are the
specific checks reported here.

The parent seeded a private reflink cache from the completed Bell-entropy
worktree under its shared build lock, then ran `setup-worktree`. The cache
is not a symlink, and the sampled predecessor artifact has a separate inode.
The source base is fresh main while seed artifacts include older reviewed
worktrees. Historical compiler paths in replayed dependency messages remain
visible. The final own-leaf compiler invocation names this exact worktree.
This is a targeted incremental local build, not an independent clean replay,
external-kernel verification, full integration build, or publication receipt.

## Retained attempt boundaries

Each attempt preserves exact source bytes and a JSON command/exit receipt.
Attempts 1–4 have complete lossless gzip logs; attempt 5 retains its plain log.
Compressed and uncompressed hashes are recorded in `validation.json`.

1. Attempt 1 failed on coordinate inverse proofs, scalar inverse normalization,
   product-equality/cardinality normalization and beta reduction after matrix
   injectivity. Its downstream guards correctly rejected incomplete proofs.
2. Attempt 2 repaired those points but timed out while broadly simplifying
   the final vector equality; the basis-vector control also needed directed
   equality simplifications. The failed declaration and dependent diagnostics
   remain in that exact attempt log.
3. Attempt 3 replaced broad unfolding by four directed corner identities and
   proved the output equality and all exports within the normal budget. The
   complete target still failed on an explicit/implicit argument typo in the
   basis-vector control; this was not a successful package validation.
4. Attempt 4 passed the entire leaf, with one unused simplifier-argument warning.
5. Attempt 5 removed that unused argument and passed without own diagnostics.

Later success is not attributed to earlier failed source snapshots.

## Review and handoff

The parent, `/root/half_cut`, and `/root/loop_review` independently reviewed
the complete final source or complete reviewed-draft-to-final diff, verified
the frozen source against the attempt-5 snapshot, and observed the final
author log. All three gave PASS with no actionable findings. They checked
the actual permutation action, positive-phase vector equality, genuine
cut-product normalization/zero entropy, selected-crossing versus geometric
boundary distinction, and all three actual-executor controls. Their evidence
is source review plus observation of the author's targeted incremental build;
it does not claim an independent compiler replay.

The untouched plain compiler log contains twelve inherited trailing-whitespace
lines, so a whole-change `git diff --check` reports those raw-output lines.
The authored Lean, report and JSON files pass their whitespace check. The raw
log is preserved byte-for-byte to retain its reviewed hash.

Worker submission, canonical integration and publication remain separate
steps owned by the parent and named integrator.
