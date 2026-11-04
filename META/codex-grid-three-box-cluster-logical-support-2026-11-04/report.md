# Exact supported logical transitions in the fixed cluster code

The new root-only target strengthens the existing cardinality bound to an exact
region criterion. Write F=(1,2), G=(1,1), H=(0,1), K=(0,0), and E(A) for
F∈A ∧ G∈A ∧ (H∈A ∨ K∈A).

- `threeBoxClusterLogicalX_support_eligible` proves that any complex operator
  supported on A which maps coherent-plus exactly to coherent-minus requires
  E(A). There is no reverse-action, Hermiticity, unitarity, operator-norm or
  cardinality premise.
- `threeBoxClusterLogicalXGate_exists_iff` proves that an actual LocalGate with
  support contained in A exchanging both coherent columns exists iff E(A).
  The H branch reuses the published full X_F X_G Z_H gate. The new private K
  branch is the full eight-dimensional X_F X_G Z_K unitary, earned by the
  tensor-unitary construction and its actual occupied columns and exterior
  matching. It is not the earlier sparse matrix-unit observable.

The necessity proof applies the actual local-action coefficient-matrix formula
once. Outside E(A), the public PhaseLoss theorem makes K_plus K_minus† zero.
The exact transition gives a K_plus = K_minus; hence the actual minus reduced
matrix is zero, contradicting its trace-one norm. The selective first-factor
rewrite uses only that transition and does not require reverse action.
No new polarized trace lemma, decoder, generic covariance, or global 512-state
enumeration is needed. Only the small local unitary coordinates are enumerated.

Four inline controls demonstrate the new content: actual full-unitary exchange
on both FGH and FGK; failure of even one-way action on the seven-site H/K
complement; the same failure on each eight-site F/G complement; and the existing
nontrivial singleton logical Z. Support containment is a region certificate,
not elementary gate arity or circuit depth. The result is not a generic quantum
code-distance theorem, a new recovery theorem, or an original area-law closure.
The H and K representatives agree on the code action, not as global operators.

## Exact validation and scope

Fresh fetched origin base: `094a695cf55c48b0b5a582d1a1460cef85bc9189`.
Final source SHA256: `b93297a6ac18f56dd96d1780b3f4f671c2597c0ceb6b80dd6308df978333bf45`.
The complete initial, attempt-1 and final source are byte-identical: 221 lines,
two public theorems, no public definitions, four controls, two checks, two
pure-kernel guards, and two explicit complete axiom reports.

The first and only targeted wrapper attempt passed: one attempt with both exit sidecars zero,
18,430 jobs, owned leaf 5.0s, zero owned diagnostics, and exactly `propext`,
`Classical.choice`, `Quot.sound` in each public axiom report. Raw log SHA256:
`55e0d736428c101514a38aafbc33bc7674e5350bc3ce42f3a4db0beeb92457ac`
(2,429,515 bytes). There is no failed attempt or source delta to preserve.
Exact initial/attempt snapshots, raw and wrapper streams, dual exit sidecars,
readable owned-target excerpt and lossless gzip receipts are retained.

The command was `bash scripts/lake-build.sh PhysProof.Targets.GridThreeBoxClusterLogicalSupport`
with explicit Codex task/worker identity, no assigned session, LAKE_NO_EMIT=1,
private nonsymlink cache and default proof budgets. No limit or linter was
disabled. Parent's setup receipt records the seed lock, private cache copy,
distinct representative olean inode and successful worktree setup.

Twelve routed manual hashes match their earlier complete reading in this
continuous collaboration; this is not a new transcript-reading certification.
Fourteen dependency/toolchain pins match. Six protected inputs were captured
and checked against this fresh 094a base, including the root and Geometry;
older-base hashes were not reused. No protected input was edited.

Evidence grade is author targeted incremental compilation plus independent
source/API and observed-log reviews. Inherited cached compiler diagnostics and
warnings remain in raw logs and are distinct from owned-leaf diagnostics. This
is not independent clean replay, external-kernel replay, full canonical build,
integration, deployment or public readback. Parent handles registry submission;
Gemini alone owns integration and publication. The integrator must add the root
import and run its ordinary gates. No existing proof, root import, catalogue,
mailbox, registry or lifecycle source was changed by this worker.
