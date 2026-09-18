# The Sturm brick — design panel and landing record (sessions 904–905)

`sturm_count_of_unreducedTridiagonal` (FiniteDimSpectral.lean, merge fae2de31a)
closes both restated bisection theorems through the s904 reductions. This
directory is the audit trail of how the proof came to exist.

- `design-panel.json` — the three planners' structured plans (polynomial /
  matrix-interlacing / inertia) and the judge's scores (97 / 74 / 58).
- `JUDGE-SYNTHESIS.md` — the judge's synthesis, which became a landing recipe
  because the polynomial planner returned the compiled brick rather than a plan.
- `Z_all.lean.txt` — that brick as returned (879 lines, imports the real
  module; `.txt` per the probe-filename guard). `Z_all_verify.out` — its
  independent re-compilation in the s904 verify worktree at 1df553bf3
  (rc=0; closure of the brick and of `bisectNth_converges_to_ith_closed`
  exactly `[propext, Classical.choice, Quot.sound]`).
- `probes-polynomial/` — the planner's grounding probes (`*.lean.txt` + `.out`).
- `splice-sturm-brick.sh` — the reproducible splice (line numbers of 1df553bf3).
- `sturm-landing.progress.md`, `sturm-docstring-edits.py` — the landing
  agent's checkpoint file and its docstring-hygiene script.

The matrix and inertia routes are not landed; the judge notes they are the
ingredient for retiring the private axiom `countEigsBelow_eq_spectrum_count`
(weak Cauchy interlacing for general Hermitian matrices), which the polynomial
route cannot supply — a separate proposal, not bundled here.
