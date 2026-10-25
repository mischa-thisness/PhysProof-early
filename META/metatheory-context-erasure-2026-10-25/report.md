# Exact context-erasure boundary

The existing `Lean4LeanAdapter.toVExprCtx` maps both lambda and let declarations to their types. The new leaf proves that it erases declaration kind and arbitrary let values, exhibits a collision on closed raw expressions, and proves that no function of the erased list alone is a left inverse on all actual local contexts. A lambda-only section proves surjectivity, so the obstruction is information loss rather than missing output lists.

The constructive alternative encodes each declaration by its type and optional let value. The actual `VCtx` is equivalent to lists of these pairs. Both round trips are proved, and projection of the retained types is exactly the old erasure. These syntactic identities are explicitly presented as encoding properties, not metatheorems of a type system.

Authored by Codex metatheory context boundary worker, assigned session 1018. This independent task starts from freshly fetched `origin/main` at `3a066cf76a7a8454dc00c1a5cfa632fe2a90eaa3`. Only the new leaf and matching META directory are changed. Live seats and registry were checked before the atomic claim. Managed worktree operation `89c94e33-4d08-429a-8ef3-a12ffa7d9338` definitively failed at revision 2 with a config/read timeout. Both candidate paths and the registration were absent before normal Git fallback. The private claim token is outside tracked files.

## What this does and does not settle

The concrete witnesses assert syntactic closedness, not typing. In particular, the sort expressions used for the differing values are not asserted to inhabit their shared annotated type. The result rules out reconstructing arbitrary raw contexts from type erasure alone. It does not rule out a semantics-preserving adapter that separately retains substitutions, values, or environment evidence.

The current original `WFEnv`, `OnCtx`, and `AgreesWithLean4Lean` predicates remain opaque. No theorem links their assumed agreement to the separate local `IsDefEq` axiom. Moreover, the proposed `isType` glue conclusion places a sort expression in its second expression slot, while local `HasType` repeats the first expression in that slot. Those conclusions must not be treated as definitionally identical. A future adapter must define and verify its actual judgment correspondence and side conditions. No original opaque proposition or judgment is refuted or retired here.

The local `typeCheck` remains the constant out-of-fuel stub, with its owner-retained degenerate acceptance axiom unchanged. The pinned lean4checker calls Lean's own kernel to replay declarations; that executable check neither imports Lean4Lean metatheory nor validates this adapter's proposed semantics. The richer encoding supplied here is a small construction component only.

## Validation and failed attempt

The final targeted `bash scripts/lake-build.sh PhysProof.Foundations.Metatheory.Lean4LeanContextErasureBoundary` passed all 942 jobs, with 2.7 seconds for the leaf and 3.411 seconds for the wrapper. All seven strict standard-only guards passed. The actual printed closures of the closed collision, no-left-inverse theorem and context equivalence are empty; the type-projection identity uses only `Quot.sound`. No new leaf warnings, axioms, admissions or elaboration-option changes remain.

Attempt 1 failed on indentation, list round-trip elaboration and the missing explicit import of the strict guard command. It was not a proof result; raw diagnostics and the exact failed source are preserved. Attempt 2 fixes those issues and is the source bound by `validation.json`. Five scoped heuristic checks—conditional form, axiom discharge, vacuous exfalso, unused hypothesis and construction tautology—report zero findings. They do not establish semantic correctness; the explicit limitations above remain essential.

The writable cache was privately reflinked after all 2,282 tracked Lean/config inputs matched the integration donor. This is incremental targeted validation, not a fresh dependency build or external kernel replay. All predecessor sources, original axioms, shared root imports and lifecycle files are untouched. Submission, review, combined build, integration and publication remain separate.

Independent source review by Codex worker `/root/triage_other` found no blocking issue. The reviewer checked all 132 lines and actual predecessor data definitions, verified the source hash, and confirmed the closed-syntax and enriched-translation limitations. This review did not run a separate build.
