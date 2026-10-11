# HydrogenForm: the Coulomb realization at every real charge

2026-10-11 · Claude Code (Remote Control thread on legion-cachy) · task
`hydrogen-all-z-2026-10-11`. Branch `claude/busy-mccarthy-abda29`, based on
`b7ed9788c0053bbe9d9f08c3535f18a772105d0b` (fetched `origin/main`), in its own
worktree `.claude/worktrees/busy-mccarthy-abda29`. No session assigned; builds
ran with `LAKE_NO_EMIT=1`.

## Authorization

Mischa, Claude project chat, 2026-10-11 22:15:50 UTC, item 4 "do recommended",
answering the option "drop `hZ : 0 < Z` so the theorem is stated for every
real Z (recommended, since the proof needs nothing from it)". DIRECTIVES s837
keeps Lean statement changes gated; this is that explicit approval.

## Change

`coulomb_selfadjoint_realization_unconditional`
(`PhysProof/Physics/Quantum/HydrogenForm.lean`) loses its unused binder:

```lean
-- before
theorem coulomb_selfadjoint_realization_unconditional (Z : ℝ) (hZ : 0 < Z) :
    ∃! T : UnboundedOperator CoulombHilbert, T.IsSelfAdjoint ∧ RealizesCoulomb Z T
-- after
theorem coulomb_selfadjoint_realization_unconditional (Z : ℝ) :
    ∃! T : UnboundedOperator CoulombHilbert, T.IsSelfAdjoint ∧ RealizesCoulomb Z T
```

The conclusion, name, proof body (`exact coulomb_realization_exists_unique Z`)
and every definition are unchanged. Dropping a hypothesis strengthens the
theorem: the old form is the new one specialised to `0 < Z`. The proved source,
`coulomb_realization_exists_unique` (`CoulombRealization.lean`), was already
stated for every real `Z`. The docstring now says so, and a new `example`
instantiates the theorem at `Z = -1`, outside the old hypothesis.

No Lean declaration passed `hZ`: the only other mention of the theorem in Lean
is prose in `SchrodingerEquation.lean`. No other file is changed apart from
this folder's receipts.

## Validation

[validation.json](validation.json) records commands, exits, hashes and logs.

- Targeted wrapper build of `PhysProof.Physics.Quantum.HydrogenForm`: green,
  3607 jobs. Full wrapper build: green, 9013 jobs, replaying that module.
  The file's `assert_pure_kernel coulomb_selfadjoint_realization_unconditional`
  and `assert_no_sorry` guards ran when the targeted build compiled it.
- `make unused-hyp`: 294 to 293 findings (high-confidence 15 to 14). The only
  removed finding is this theorem; nothing was added.
- `make conditional-form`, `make axiom-discharge`, `make exfalso`: finding
  sets identical to the base (24 conditional, 3 tautological; 62; 1).
- `scripts/signature-registry.py --json`: 0 drift findings.
- `make test`: not green in this worktree, for reasons outside this diff.
  `docs-gate-selftest` fails its met-contract case here, three browser tests
  lack `puppeteer` (no `node_modules` in a fresh worktree), and
  `header-stats-regression.mjs` C3 fails with `refreshLiveActivity is not
  defined`, which comes from dashboard code at the base. The other 47 remaining
  steps and every step before the docs gate passed. The integrator's run in the
  canonical checkout is the deciding one.

## Integrator requests

- Regenerate the canonical stores this statement touches: `.signature-registry`
  (the theorem's signature), `.sorry-db` (its line moves from 51 to 52) and
  `.unused-hypothesis-report.json`. None is committed here.
- Record Mischa's approval above where the project keeps statement-change
  approvals (for example a resolved proposal note).
- Separate drift, not changed here: the docstring at
  `SchrodingerEquation.lean:388-392` still says the HydrogenForm operator
  target "remains openly admitted"; it was closed in `6ce21a400`.

## Outcome

The HydrogenForm operator theorem now states what was proved: a unique
self-adjoint realization of the fixed Coulomb action for every real charge,
including zero and repulsive values. The unused-hypothesis flag raised when the
target closed is gone, and no other honesty detector moved.
