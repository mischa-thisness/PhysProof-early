# Independent review of the root build50 sources

Reviewer: `/root/kernel_semantics/scalarfield_lean436`. Result: **no actionable source-review blockers**. This is a source review with a separately attributed root build receipt; the reviewer launched no Lean builds or probes and made no changes in the root checkout.

The reviewed base was `f040cd0d240adde98bf16cb9a00ff8dced2fda2e`. Root advanced to `cd36bf5504bd495661f5f549bf323a9ec52e9e35` during review, but the three baseline source blobs and all reviewed working-source hashes remained unchanged. The exact patch is retained in [reviewed.patch](reviewed.patch), with preservation results and source references in [review.json](review.json).

| Module | Declarations | Existing guards | Review result |
|---|---:|---:|---|
| PathReparameterization | 17 | 9 pure-kernel | `Function.comp_def` unfolds the same composition in the chain-rule proof; hypotheses and horizontal ODE are unchanged. |
| NormedBaseFrame | 27 | 13 pure-kernel | `convert ... <;> try rfl` discharges definitional conversion goals; the actual gauge derivative and ordered multiplication proof remain unchanged. |
| SOConnectivity | 109 | 33 pure-kernel, 15 no-sorry | Matrix entrywise scalar API, explicit preimage membership, and definitional conversion fixes preserve the proofs. Two intentional instance-registration changes are detailed below. |

All 153 declaration names and types are preserved. Exactly two declaration kinds change from `instance` to `def`; the other 151 headers are unchanged. The two geometry modules retain all five and nine non-proof declarations respectively. SOConnectivity retains its other 21 non-proof declarations, and both converted constructors retain their exact field bodies after normalization of the declaration keyword. This is not a claim that all declaration kinds or registrations are unchanged.

## Intentional instance-registration exception

`instCompactSimpleLieGroupSU (n : ℕ) (hn : 2 ≤ n)` and `SOSimple (n : ℕ) (hn : 3 ≤ n) (h4 : n ≠ 4)` become ordinary definitions with the same names, binder types, return types, and bodies. Automatic instance registration and the corresponding `@[nolint impossibleInstance]` suppressions are removed. The dimension bounds remain explicit and are not replaced with weaker assumptions.

Installed Lean 4.36 source explains why this is required. `Lean/Meta/Instances.lean:284–290` routes `addInstance` through `checkImpossibleInstance`. That check, at lines 238–269, rejects non-instance explicit arguments that cannot be inferred from the return type or instance-implicit argument dependencies. The builtin `instance` attribute invokes this path at lines 343–350. A Mathlib `nolint` annotation does not bypass this core error. These source files and exact hashes are bound in [review.json](review.json).

The reducibility detail was checked separately. `CompactSimpleLieGroup` is declared `: Prop` in `PhysProof/Algebra/LieGroup/CompactSimple.lean:237`. `Lean/Elab/MutualDef.lean:1228–1234` gives automatic `instanceReducible` status only to non-Prop data instances. That additional status therefore does not apply to these two proof-valued constructors. The default status is semireducible (`Lean/ReducibilityAttrs.lean:82–91`). No compatibility or reducibility flag is added by this patch.

All nine executable named caller applications in current project Lean sources supply the bounds explicitly:

- `SOConnectivity.lean`: the SO(5), SO(6), and SU(3) concrete controls.
- `Targets/GrandUnification.lean`: three field accesses supplying `n` and `hn`.
- `Physics/GUT/GeorgiGlashow.lean`: three field accesses supplying `5` and a proved bound.

The complete caller locations, code, source hashes, and matching root-input status are recorded in the JSON. This verifies the current named API uses by source inspection; it is not an independent downstream compilation claim.

## Assumptions and guards

All 70 guard commands, imports, namespaces, option settings, and explicit attribute commands are unchanged; the only annotation removal is the two intentional impossible-instance linter suppressions. No `sorry`, `admit`, `unsafe`, `opaque`, `partial`, or `native_decide` tokens are added. The geometry modules declare no axioms. SOConnectivity retains exactly its five existing axiom declarations: `instCompactSimpleLieGroupG₂`, `E₈`, `instTopologicalSpaceE₈`, `instGroupE₈`, and `instCompactSimpleLieGroupE₈`. No new assumption or altered physical/mathematical scope was found. Transitive axiom closures were not recomputed by this reviewer.

## Root build receipt and source binding

The root agent's **cached local wrapper build50**, using `leanprover/lean4:v4.36.0-rc1`, passed the three targets: **18,209 jobs**, exit **0**, **131.121 seconds**. The copied [command receipt](root-build50-command.json) records 913 identical before/after Lean/config input hashes, `inputs_unchanged=true`, and base HEAD `f040cd0d240adde98bf16cb9a00ff8dced2fda2e` before and after. Each reviewed source hash matches both build snapshots:

- PathReparameterization: `e60c637d31f57a45761768ba3c341770c498de484ea26925024bcd3f0d30e5df`
- NormedBaseFrame: `42cac4aade1b5df5616a50bac15ec07d8511b7150773d8f53e8c1d6761aa5f29`
- SOConnectivity: `6f25902d8bf274da95fe8d40c0519a937a451c3d1e13374c716a6cdd652f04bc`

Root receipt SHA256: `ab0b81017ce99a272714485efa6d8198af50c7f8bc91b2520e97d3482222bcf7`.
Root log SHA256: `bbd8fb642620fa3eda4e55f42acfc471cd08940ce744491f95723fdd85fabeb3`.

The root log is `/home/mischa/.codex/worktrees/lean436-combined/PhysProof/META/lean436-combined-2026-10-23/build50-geometry-followers.log`. Its successful result was read directly and attributed to the root executor. This review does not establish a clean full-root build, independent verified-kernel replay, canonical integration, or publication.

This is an evidence-only follow-up to the worker's signed SignDefect source submission `f5e0c1e5d5717e2ea0c8e1e1091bb74a5e0772c1`. Prior source files and submission evidence are unchanged. The parent explicitly requested this append and retains integration ownership.
