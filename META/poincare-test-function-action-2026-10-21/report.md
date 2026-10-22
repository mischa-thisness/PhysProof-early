# Poincaré test-function action law

The exact existing Schwartz test-function action now has a proved multiplication
law, identity law and both inverse-action laws. The targeted wrapper build passed
8304 jobs on the first attempt, with seven strict pure-kernel guards and no new
module warnings. This is supporting mathematics for the proposed free-field
representation multiplication retirement; this branch itself removes no axiom.

## Source and ownership

- Author and registry owner: Codex Poincare action worker.
- Investigation: `poincare-test-function-action-2026-10-21`; no assigned session.
- Base: fetched main `85c4d81a79765e098c7f06a4ebec0b32e4982553`.
- Signed source checkpoint: `491b44b428802080a61aa4027ab18a363c8c1bbf`.
- Branch: `codex/poincare-test-function-action-2026-10-21`.
- Worktree: `/home/mischa/.codex/worktrees/poincare-action-law/PhysProof`.
- Exact claimed paths: the new `PhysProof/Physics/QFT/FreeField/PoincareActionLaw.lean`
  module and this META directory.

Fresh seats and shared claims were inspected before the atomic claim. Main and
experimental validation remain with the designated integrator and other workers.
No ScalarField, FockSpace or Validation source was edited. The private writable
`.lake` was copied with preserved metadata and copy-on-write from the completed
Spin10 worker cache, followed by `scripts/setup-worktree.sh`. No shared dependency
cache was written. Builds used explicit worker identity, no session and
`LAKE_NO_EMIT=1`.

## Exact mathematics and interface

```lean
theorem PhysProof.poincareActTestFn_mul
    (g₁ g₂ : PoincareCover) (f : SchwartzSpace4) :
    poincareActTestFn (g₁ * g₂) f =
      poincareActTestFn g₁ (poincareActTestFn g₂ f)
```

The proof expands the genuine Poincaré semidirect multiplication. Its inverse
affine coordinates compose in reverse order; the pullback on functions therefore
has the left-action order above. `poincareActTestFn_apply` is proved by `rfl` to
the original definition, preserving its Schwartz smoothness and decay proofs.
The module directly imports WightmanAxioms, so ScalarField can import it without
a cycle or a proof transplant. No new axiom, `sorry`, alternative action or
extra transformation premise was introduced.

Additional exports are `poincareActTestFn_one`, `poincareActTestFn_inv_act`,
`poincareActTestFn_act_inv`, and the pointwise translation formula. A nonzero
time translation moves the origin to time `-2` under pullback, and every test
function is restored by the inverse transformation. These controls check the
physical translation sign and composition order rather than only a zero function.

## Evidence and limits

`build-receipt.json` binds the source hash, source/configuration input manifest,
exact target, full wrapper log and seven guards. The full raw build log is retained
locally and committed as lossless `build01.log.gz`; failed attempts do not exist.
The printed headline closure is exactly `propext`, `Classical.choice`, `Quot.sound`.
Existing dependency warnings are preserved in the log; the new module has none.
Four bounded honesty scans cover the exact new source; their outputs and scope
limitations are retained. No canonical report was regenerated. The independent
mathematical review passed at the same source hash; see `independent-review.md`.

Normal Git hooks and signing were used. The advisory existing `.sorry-db` drift
warning was retained without modifying canonical reports or bypassing hooks.
This evidence establishes a local targeted build, not a full integration build,
independent clean kernel replay, main integration or publication. The free-field
multiplication retirement still requires its cyclicity and covariance assembly.

The checked API and fixed source commit were sent to the parent and physics
worker. A read-only review of the separate cyclic covariance support is recorded
in `cyclic-covariance-review.md`.
