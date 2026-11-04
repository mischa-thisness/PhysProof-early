# Actual FGH binary readout of the cluster pair

The new leaf constructs an actual binary POVM on the fixed FGH region `{(1,2),(1,1),(0,1)}`. Its effects are `(I+Q)/2` and `(I-Q)/2`, where `Q=E20+E02−E31−E13` in the four restricted occupied configurations. Both effects are genuinely positive and their sum is identity. On the actual normalized cluster reduced state the Born law is `(1,0)`; on the actual normalized orthogonal partner it is `(0,1)`. Outcome zero guesses the cluster, outcome one guesses the partner. The existing equal-prior `binarySuccess` is exactly one.

Positivity is earned on all eight local configurations. `I+Q` and `I−Q` each decompose into two rank-one Gram matrices and a nonnegative diagonal on the four unused configurations. A pointwise diagonal/off-diagonal proof establishes the identity decomposition. The actual signed expectations `+1` and `−1` follow from the 16 occupied global matrix entries and the four-branch vector superpositions. The existing local expectation/partial-trace identity and the actual mixed-state trace-one condition turn those values into the four Born probabilities. No success or reduced-matrix conclusion is assumed.

Three inline controls test actual behavior: the unused local pure basis pattern 010 has probabilities `(1/2,1/2)`; every binary POVM on any region of cardinality at most two has identical actual outcome laws for the pair; and both effects are positive with the POVM sum equal to identity. The comparison control quantifies binary (`Fin 2`) measurements specifically.

## Scope and provenance

- Exact reviewed base: `ea6c1afa86eaf05df0d912ceb61c0b9de072c59d`, the submitted explicit-witness predecessor.
- Owned source: `PhysProof/Targets/GridThreeBoxClusterReadout.lean`; sole import `PhysProof.Targets.GridThreeBoxClusterWitness`. Root-only integration is required because the target predecessor already reaches Geometry; no reverse import into Geometry.
- Two public definitions, three public theorem bundles, five checks/guards, three explicit standard-trio axiom reports and three inline controls. Final source: 278 lines.
- Twelve routed manuals rehashed unchanged against prior full readings in this continuous session. Nineteen prerequisite source pins retained; this is not a fresh full-reread claim.
- Private reflink-seeded cache from the reviewed witness; setup receipt retained. Historical dependency replay paths do not represent new compiler invocations. The actual final own-leaf compiler invocation uses this task's worktree.
- Original area-law source is unchanged. No canonical source, root import, catalogue, journal, lifecycle or other worker source was edited.

The result is a finite local binary readout of these two fixed states. It makes no projective-measurement, global-unitary, coherent-recovery, operator-norm, eigenvector, gate-implementation, approximate/asymptotic or general area-law claim. There is no new Hamiltonian or gap premise. Actual normalization comes from the accepted cluster/partner norm theorems passed to `reducedMState`.

## Exact attempts and validation

Command: `bash scripts/lake-build.sh PhysProof.Targets.GridThreeBoxClusterReadout`. Explicit Codex worker identity/investigation, `LAKE_NO_EMIT=1`, `PHYSPROOF_SESSION_ID` unset. Ordinary `lakefile.toml` heartbeat budget 500000; no overrides or new admissions.

Attempts have actual exits `[1,1,1,1,1,1,0,0]`. All eight complete sources, raw logs, receipts and exit sidecars are retained, as are seven successive diffs and the complete initial-to-final diff.

1. Failed: function/diagonal transport, complex-order half positivity, Hermitian matrix coercion and the unused-basis control failed elaboration. The Q expectation theorem passed its guard; the POVM and dependent theorems failed guards through propagated `sorryAx`. This was not package acceptance.
2. Failed: the diagonal-profile codomain defaulted to naturals and the actual basis-control reduction remained unresolved.
3. Failed: the diagonal-add transport and basis-ket coercion still needed explicit bridges. Two unused-simp warnings were incidental.
4. Failed: a private diagonal-transport codomain still inferred naturals.
5. Failed: diagonal-add simplification did not distribute the function sum.
6. Failed: reversing the rewrite did not resolve that transport. No partial check upgraded these failures.
7. Passed the complete package and all controls after explicit matrix extensionality; three unused-simp warnings remained.
8. Passed the complete package after removing those three arguments: exit 0, 18,406 jobs, own leaf 3.9 seconds, five checks/guards, three complete axiom reports containing only `propext`, `Classical.choice`, `Quot.sound`; zero own diagnostics.

All five public declaration headers and bodies remain byte-identical to the initial draft. One control header is whitespace-wrapped only; all three control mathematical statements are preserved. Two prose qualifiers now explicitly say binary POVM. Every failed source and full raw log is retained losslessly; gzip roundtrip receipts preserve trailing whitespace, not sanitized text.

Final source SHA256: `3c28580fcad58d9cfd945bd581113c3ca5978f489d1989942c99c2aca097a4fd`.
Final raw log SHA256: `4a2a5e0d68f70b4a17d3460b78ea589d746e03e11070b14ac8cf694aa42b6b07` (2,117,429 bytes).

Parent, half_cut and loop_review independently reviewed the source and deltas and observed the exact author build receipts/logs. All returned PASS without actionable findings; their review messages are retained in `reviews.json`. This is reviewed source plus source-bound targeted incremental compilation and pure-kernel guards, not independent clean replay, integration, publication or public readback.

Source commit: d7308ccd7149b58487cd95c9adb1d45e5afa4ab7.
The evidence commit is the submitted fixed branch tip; its identity is reported externally to avoid a self-referential artifact. The complete artifact manifest includes the owned Lean source and every owned META file except the manifest itself.
