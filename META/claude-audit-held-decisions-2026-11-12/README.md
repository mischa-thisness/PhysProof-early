# Two held decisions from the audit, taken on the owner's delegation

Task `claude-audit-held-decisions-2026-11-12` (and a second submission of
`claude-audit-first-fixes-2026-11-12` for `README.md`), branch `claude/priceless-kalam-099f6b`.

Authority: I put two questions to Mischa in the audit thread on 2026-11-12. He answered there
at 02:10Z: "Make decisions you see as best".

## 1. The Yang-Mills pillar's stale blocker is retired (`docs/pillar-criteria.json`)

The row `spectral_theorem_bounded_self_adjoint` (kind `mathlib_pr`) was the single blocker
keeping the Yang-Mills pillar BLOCKED. Checked before acting:

- its ledger entry in `.mathlib-contributions.json` has been `closed` since 2026-10-04 (s914);
- the axiom it existed to retire, `stones_theorem_bijection_nontrivial_axiom`, is no longer
  declared as an axiom (no `axiom` declaration under `PhysProof/`; the `StonesTheorem.lean`
  header says it is a theorem since s913).

The row is now a `retired_blocker`, following the precedent of
`weighted_stepFun_L2_convergence` in the same file, with the history written into its note.

`python3 scripts/release-audit.py` after the change: Yang-Mills SHAPED (0 blockers), Bootstrap
SHAPED, AWARENESS SHAPED; GUP BLOCKED, Riemann BLOCKED, quantum-cyclic-universe BLOCKED, L5
audit BLOCK, release BLOCKED. The live Yang-Mills paper's line "Verdict: SHAPED (0
blocker(s))" is therefore true again, and no paper was edited.

SHAPED is a bookkeeping verdict on a criteria list. It does not say the mass gap is proved.
README says so beside the verdicts.

Why this and not "correct the paper to BLOCKED": that would have published a verdict whose
printed reason ("drafted in ledger but not yet filed") was false.

Effect to expect at the next publish: the dashboard header's pillar count rises by one.

## 2. "8 attackable" now reads "8 open", with the classifier's split (`README.md`, `ROADMAP.md`)

Four hand-written labels called all eight open sorries attackable. `.effort-summary.json`
rates 1 attackable and 7 as statement findings. The labels now say "open" and give the split
as a dated statement (2026-11-12). The AUTO-STATE markers are untouched: README 102 marker
strings before and after, ROADMAP unchanged in count.

Left for later, not done here:

- a generated marker for the split, so the dated sentence cannot go stale (menu item 5c);
- CLAUDE.md's generated "Ready: 8 / Blocked: 0", which comes from the scanner
  (`scripts/sorry-scan.sh`, held by another submitted task);
- the two older `docs/STRATEGY.md` sentences about this blocker are dated history and stay.

## Validation

- `docs/pillar-criteria.json` parses as JSON after the edit; the edit replaced one exact block.
- `scripts/release-audit.py --pillar <each>` and `--version 4.0.0` run and print the verdicts
  above.
- README and ROADMAP edits were exact-match replacements with a count assertion per edit.
- No Lean file changed, so no build was run.
