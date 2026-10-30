# ScalarField Lean 4.36 compatibility submission

Author: Codex ScalarField compatibility worker. Investigation: `lean436-scalarfield-port-2026-10-23`. No session number or lifecycle ownership.

`PhysProof.Physics.QFT.FreeField.ScalarField` now passes local compilation on `leanprover/lean4:v4.36.0-rc1`. The unchanged source first produced 18 direct errors at 16 unique source lines. The final build completed 18,267 Lake jobs in 34.22 seconds with exit 0. All 912 recorded Lean/config inputs remained unchanged across that build. See [validation.json](validation.json), [build03-port-receipt.json](build03-port-receipt.json), and [build03-port.log](build03-port.log).

## Ownership and dependencies

The parent explicitly assigned this source file and this META directory only, authorized the isolated managed worktree, and retained integration ownership. The shared registry claim is `lean436-scalarfield-port-2026-10-23`, on branch `codex/lean436-scalarfield-port-2026-10-23`.

- Reviewed root checkpoint: `5f91241f9d0a57df30a5faef747b3d055d30cff5`.
- Required signed ScalarJoint prerequisite: `f2abe9f4b642dc9b57ff27c21d4eefe61fc6d51c`.
- Signed dependency merge before this port: `82721d9b269301fd197e4d501d8932634ac21cb2`.
- Original source SHA256: `81b476b692b5e1c6143ca0db2b0222392ebae18e1f5618c0784fadceecd67e3a`.
- Final source SHA256: `a08b9780f23683089d10b58d195fd6d39a1d972dcd5f0d1b3410f5d8af773c20`.

The dependency merge preserves both histories; the integrator may apply just the final port commit onto a checkpoint already containing ScalarJoint. No main push, deployment, session reservation, or other seat modification was performed.

## Proof changes and preservation

The changes supply explicit dependent function codomains, underlying Lp arguments, scalar types, implicit Hilbert-space arguments, and intermediate equalities where Lean 4.36 elaboration no longer accepts the former rewriting pattern. Creation and annihilation scalar-linearity proofs select the existing dependent-if branches using the same Memℓp equivalence. Inner-product conjugation retains the original scalar orientation. Existing Fock-space vacuum helper theorems discharge the same statements directly.

The lexical preservation audit checks all 177 declaration headers, 198 guards, and namespace/import/attribute/option controls unchanged. There are no `sorry`, `admit`, `opaque`, `unsafe`, `partial`, or `native_decide` tokens before or after. The existing single declared `freeScalarField_locality_axiom` remains. The four capstones `freeScalarField`, `freeScalarField_isWightman`, `freeScalarField_massGap`, and `freeScalarField_twoPoint` print exactly `propext`, `Classical.choice`, `Quot.sound`, and `freeScalarField_locality_axiom` as their axioms; no `sorryAx` appears. See [preservation.json](preservation.json), [preservation.py](preservation.py), and [final-axiom-output.log](final-axiom-output.log).

Independent reviewer `/root/kernel_semantics` reviewed the initial and final proof changes and exact Fock helper statements, finding no source-review blockers or added assumptions, options, or changed guards. The final review specifically checks the dependent-if branches, conjugation orientation, and normalized-vacuum theorem instantiation. Both review stages are retained in [source-review.json](source-review.json) and [final-source-review.json](final-source-review.json).

## Validation provenance

With explicit root authorization, the completed frozen trust build21 sources and caches were copied read-only from `/home/mischa/.codex/worktrees/lean436-trust-audit/PhysProof` into this worker's private `.lake/scalarfield-preview` using `cp -a --reflink=auto`. Source and pin hashes before/after copying matched. Every build used the absolute owned `scripts/lake-build.sh`, explicit Lean 4.36, `LAKE_NO_EMIT=1`, and no session ID; the command and environment are recorded in each receipt. No shared cache was written.

All 79 project modules in ScalarField's transitive import closure have exactly the same source hashes as the owned worker checkout. The copied seed contains 59 other source differences, recorded in [borrowed-source.patch](borrowed-source.patch), but none belongs to that target closure. All 10 dependency package checkouts are clean and match the manifest's exact revisions. See [project-import-closure.json](project-import-closure.json), [dependency-pins.json](dependency-pins.json), and [seed-receipt.json](seed-receipt.json).

The build evidence is an incremental local target compilation. The project-wide build, independent verified-kernel replay, canonical integration, and publication remain the integrator's work. Existing warnings, including dependent-if theorem deprecation warnings, do not prevent this target from compiling. The baseline and intermediate failed runs are retained as diagnostic history.
