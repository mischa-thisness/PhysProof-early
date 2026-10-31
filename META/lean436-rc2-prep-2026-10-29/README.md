# Lean 4.36.0-rc2 preparation

This worker prepares the retained pre-October-23 upgrade tree on
`codex/lean436-rc2-prep-2026-10-29`, in the isolated
`/home/mischa/.codex/worktrees/lean436-wilson-two-copy/PhysProof` checkout.
Gemini Argon remains the named integrator for canonical main and the submitted
October 25–27 proof queue. This task does not merge main or publish.

The original two-file repair was signed, committed and pushed as
`df154638e1d3e03aae81fe3c9601f491a29500ae`. It preserves the verified
ItFromBitUAT and WilsonOSTransferKernel changes and their historical RC1 evidence.
Claude's single-file docstring handoff was signed-cherry-picked afterward as
`c179f5b36eabc1f9378bd051435dffa34193fbef`.
The complete retained tree now passes on RC2: full build19 completed 20,101
jobs, exit 0, in 88.379 seconds, with unchanged inputs. The source commit
containing this report is the reviewable preparation result; subsequent
exact-commit and selected-kernel receipts are stored outside the checkout.

## Pinned dependencies

| Component | Exact identity |
| --- | --- |
| Lean | `leanprover/lean4:v4.36.0-rc2` |
| Compiler commit | `b35cb10cf2ced51a2fd1880cfdbf75c71ab7a35a` |
| Mathlib | `9d581dfff2e41de989072ea63abf3daf69311520` |
| Lean-QuantumInfo | `9eed7dc0387f29f24f6f746163d4d9613de0c680` |
| ProofWidgets | `16259c0d07d61ee37d999d05b5cf96338b8daa11` |

The QuantumInfo fork revision is signed and pushed to SourceHut, with exact
credential-free HTTPS ref readback. QuantumInfo, ClassicalInfo and StatMech all
passed their private-cache wrapper build: 18,320 jobs, exit 0, 30.999 seconds,
unchanged source and pins. Its three compatibility repairs preserve statements,
mathematical definitions and the existing admission census. The separate outer
repository evidence is submitted at
`4691cd52be2938b7f09254323e7b0daf2ee33ba7`; see
`META/lean436-quantuminfo-2026-10-23/rc2-2026-10-29/HANDOFF.md` in that branch.

The root `lake update` and `lake exe cache get` passed. Cache retrieval took
17.997 seconds and found 9,080 cached artifacts. Cache retrieval is not project
verification. All ten dependency checkouts match the manifest and have clean
sources. The coordination fixture toolchain also now pins RC2.

## Compatibility changes and preserved scope

`final-source-inventory-v2.json` hashes every changed source/configuration file
against `df154638e1d3e03aae81fe3c9601f491a29500ae`. There are nineteen changed
Lean files, including the linter adapter. The root `PhysProof.lean`, its imports,
and all purity/retirement guards remain byte-identical to that predecessor.

| Files | Repair |
| --- | --- |
| PoincareGroup, MatrixLieGroup, SU2Sphere, MassShellLorentz | Twenty-four qualifications of existing Matrix lemmas after protected namespace changes. |
| SpecialUnitaryDiagonalReduction, SpecialUnitaryTwoPlane | Three `Subgroup.Normal.conj_mem` calls use the now-implicit normality instance. The distinct explicit `conj_mem'` API is preserved. |
| ComputableReal | An explicit `change` exposes the existing rational-approximation coercion; the value, convergence statement and witness remain unchanged. |
| CybenkoLemma1, MassGapFromLattice | Continuity-lemma spelling changes; explicit existing function/measurability arguments for Lp lemmas. |
| GrandUnification | The generic non-inferable SU constructor is a `def` instead of an `instance`; parameters, result and fields remain the same. Concrete SU3/SU5 instances stay registered. |
| QDRepeatedWitnessBridge | Remove a redundant `dsimp` in an existing nonnegativity proof argument; density weights and states remain unchanged. |
| NeuralApproximation | Preserve Claude's docstrings, rename two continuity lemmas, use five `p.coeff s` accesses and the renamed product inequality. Mathematical polynomial and approximation definitions retain their meaning. |
| NeuralGapDetection | Explicit membership and function-application bridges; `erw` for four dependent finite-sum rewrites. Indices, derivative orders and thresholds remain unchanged. |
| QDReadoutBridge | Apply normalization to all `convert` goals, unfolding the existing probability definition. States, predictions and rates remain unchanged. |
| WilsonTransferL2 | Explicit simplification of the continuous-linear-map constructor and real-part coercion. The transfer operator definition is unchanged. |
| WilsonTransferL2SquareRoot | Import the CStar operator instances and explicitly specialize Mathlib's existing real continuous-functional-calculus proposition locally; update the implicit positivity argument and idempotence projection. No new premise or custom data instance is introduced, and `sqrtTransfer` remains `CFC.sqrt (transfer ν hβ)`. |
| SpinfoamModel, Redundancy | Restore two original declaration-local `nolint checkUnivs` attributes; Redundancy imports the compatibility linter explicitly. |
| Linter | Restore the old imported-environment `checkUnivs` adapter, preserving the root hard gate and the historical exceptions. Lean's new declaration linter remains enabled. |

These are not all literally proof-body-only edits: the generic SU constructor's
registration, the local CFC proposition instance, equivalent coefficient API
inside `polyEvalBound`, proof arguments inside existing data definitions, and
the linter adapter are explicit exceptions. No theorem conclusion, scientific
assumption, measurement data or resource limit was weakened to obtain acceptance.
No new source admissions, axioms or native proof shortcuts were added.

### Universe-linter compatibility

Batteries removed its environment `checkUnivs` in 4.36; Lean now provides a
default-on declaration linter that emits warnings. Merely deleting the old root
invocation would have weakened the imported-environment failure gate. Instead,
`PhysProof/Linter.lean` preserves the old Batteries algorithm and diagnostics,
using the current framework's generated-name classifier. Normal
`@[nolint checkUnivs]` handling remains available.

The adapter retains three pre-upgrade suppressions by exact name:
`PhysProof.LocalAlgebraNet`, `PhysProof.HKTheory`, and
`TrianglePattern.TriangleFamily`. Two further historical annotations are restored
at their original declaration sites: `PhysProof.Pregeometry.TwoComplex` and
`PhysProof.QuantumDarwinism.QDarwinismSetup`. The initial three-name inventory
was incomplete; the failed build17 and exhaustive comparison with 4.30 main
identified all five. These are restored historical decisions, not new exemptions.
The first two named declarations also retain their existing scoped built-in
linter options.
There is no namespace-wide bypass. Inline positive and negative checks exercise
the actual collector and recursive universe criterion. Independent review
verified the historical algorithm's helper bodies byte-for-byte.

The copied block is attributed to Batteries commit
`bf597c77bf9b8e66720d724928207f5911533113`, under Apache 2.0; the exact license
is retained in `BATTERIES-APACHE-2.0.txt`. See
`linter-compatibility-review.json`. The repository's CC0 license does not replace
that upstream attribution or license.

## Build evidence

`run-build.py` invokes `bash scripts/lake-build.sh` with `LAKE_NO_EMIT=1`, two
Lean threads and CPU affinity 2,3. It snapshots 913 project source/configuration
inputs, HEAD, and ten dependency revisions/statuses before and after. These are
ordinary local builds using private and official dependency artifacts, not
independent artifact-free replays. The project contains 908 source modules plus
the root module.

| Attempt | Result and boundary |
| --- | --- |
| 01 cache | Pass, 60 jobs. |
| 02 four targets | Failed in Matrix API calls, then interrupted to avoid redundant scan compilation. Exit 130; owned remaining compiler children were explicitly stopped. No pass claim. |
| 03 Matrix repair | Pass, 18,203 jobs, 54.293 seconds. |
| 04 four targets | Failed, 2,203.004 seconds. The expensive scan checks passed in 2,161 seconds; special-unitary and L1 calls still needed repair. |
| 05 repaired targets | Failed, 71.321 seconds. Special-unitary, MassGap and GrandUnification passed; ComputableReal exposed a coercion mismatch. |
| 06 full | Failed, 1,603.921 seconds. Remaining failures: NeuralApproximation, QDReadoutBridge, WilsonTransferL2. |
| 07 full | Failed, 36.186 seconds. NeuralApproximation and QDReadoutBridge passed. A guarded Wilson patch had not applied; NeuralGapDetection was newly exposed. |
| 08 neural gap | Failed, 12.804 seconds. WilsonTransferL2 passed; one finite-set membership bridge remained. |
| 09 neural gap | Pass, 18,341 jobs, 11.819 seconds. |
| 10 full | Failed, 38.862 seconds, only WilsonTransferL2SquareRoot. |
| 11 square root | Failed, 34.268 seconds. Additional import and API updates alone did not resolve the real CFC instance. |
| 12 square root diagnostic | Failed, 36.507 seconds. Temporary probes narrowed the failure to real CFC synthesis. |
| 13 square root diagnostic | Pass, 18.394 seconds, explicit specialization with probes still present. |
| 14 square root final | Pass, 7,641 jobs, 17.832 seconds, diagnostic probes removed. |
| 15 full | Failed, 24.586 seconds, only the root's missing `checkUnivs` registration. All library modules passed. |
| 16 linter | Pass, 0.924 seconds, initial adapter candidate. |
| 17 full | Failed, 1,152.109 seconds. All library modules passed; the root found two more historical universe suppressions removed during RC1 migration. |
| 18 full | Failed, 8.303 seconds. Restored annotations required an explicit compatibility-linter import in Redundancy. |
| 19 full | **Pass, 20,101 jobs, 88.379 seconds, unchanged inputs.** Root compilation and all six environment linters passed. |

Every completed build receipt reports unchanged inputs. Earlier failures and
probe-bearing passes remain attempt-specific evidence; they are not relabeled
as validation of a later candidate. Completed text logs are losslessly gzipped;
`archived-log-manifest.json` binds compressed and original hashes. Existing
receipt `log_sha256` values refer to the decompressed original bytes. Historical
patches are likewise preserved losslessly; `archived-patch-manifest.json` records
their original and compressed hashes. Their blank-context prefixes are patch
syntax, not whitespace changes to the Lean sources.

The ProofWidgets sidecar policy was updated only after verifying the relevant
package/lock/trace bytes and Lake build-file behavior. Its 33 regression tests
passed. Trust-scanner and environment-check fixture regressions passed: 7 trust
scan tests, 18 environment checks, 6 compiler-scan assertions, and the detector's
6 positive / 7 negative / advisory / window cases. These are fixture checks, not
external kernel acceptance; see `trust-audit-regressions.json`.

## Single-file Claude handoff

Mischa authorized arranging the NeuralApproximation handoff. Claude froze that
file and preserved its docstrings in signed commit
`2a4cce5461d9a93702ea9a1c27582669bde58b48`. Independent comparison found all
40,073 executable tokens unchanged. The root signed-cherry-pick is `c179f5b3`.
The final combined Neural source hash is
`478ac72fb158455bc8cd6c59eb080421629f319068a86a9724b3398dc92e7d9d`.

The old coordinator had no partial-scope transfer command. A separately
reviewed companion, signed/pushed at
`5cf586d79cbffdc270a2d67584e4db1226ab4f85`, passed 21 new and 70 existing
coordination tests. Claude executed it with its normal owner token: one atomic
transaction transferred only Neural's reservation. Claude's original claim
retains exactly its other 26 scopes; source files, refs and HEADs were unchanged
by the ownership transaction. See `neural-owner-split-receipt.json`.

The companion tooling is submitted separately for integrator review. It is not
part of this upgrade branch, and its submission is not canonical integration.
All other retained Codex scope transitions used normal owner-context commands
after verifying that the old source bytes were preserved in the upgrade tree.

## Selected RC2 kernel verification and integration handoff

The existing `verification/selected-theorems.json` selects four named exports:

- `PhysProof.TheoPhysEvalGPT6.a3a_exact_answer`
- `PhysProof.Quantum.MargolusLevitinFinite.action_bound`
- `PhysProof.Quantum.IdentityChannel.capacity_eq_one`
- `PhysProof.SpecialUnitarySphere.firstColumn_surjective`

All six checker executables and the exporter are installed; the sandbox smoke
check passed. The strict runner rebuilds the selected dependency closure in a
private artifact-free copy, exports these names with their dependencies, and
runs the six checkers. It permits only the three standard kernel axioms and
binds source, compiler, dependency, export, sandbox and checker identities.

The planned receipt directory is outside the source checkout:
`/home/mischa/.codex/verification/lean436-rc2-selected-2026-10-29`.
The committed source must remain completely frozen and clean during that run.
The exact-commit full-build receipt is planned at
`/home/mischa/.codex/verification/lean436-rc2-exact-build-2026-10-29/receipt.json`.
Read each receipt's result, exact source commit, checker results and exclusions
before claiming acceptance. This report does not predeclare that future result.
The historical six-checker receipt at `e4036e68416bb19ebc35301af2ab526afba8c4c0`
remains RC1 evidence only.

The full cached build, artifact-free selected replay, named-export acceptance,
canonical integration and publication are distinct gates. Selected acceptance
will not certify all project declarations: inherited `sorry` and intentional
project axioms remain outside this manifest.

After Argon finishes draining the mainline proof queue, the next integration
step is to merge the completed `origin/main` into the RC2 worktree, resolve the
combined tree, and rerun the full build and relevant checks before changing the
canonical toolchain. Main's newer proof submissions are not covered by this
frozen pre-October-23 preparation result.
