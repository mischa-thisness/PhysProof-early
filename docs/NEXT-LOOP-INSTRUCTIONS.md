# Next-Loop Instructions — the carry-forward mechanism

Historically this document was a static target list generated at a fixed
point in time (session 237, `docs/audit-archive/next-loop-237.md`). That
shape decayed fast: 35 sessions later the P0 target had been retired,
the P1 cluster had converged, and the enumerated priorities were no
longer current. This rewrite describes the **mechanism** that replaces
the static list, so that the doc stays evergreen even when specific
targets move.

## The principle

Autonomous loop iterations read live state, not static target lists.
The carry-forward from one iteration to the next flows through live
artifacts; this file documents what those live artifacts are, how they
surface priorities, and the handful of durable rules every loop
iteration follows.

## Where the loop finds its targets

Each autonomous iteration discovers what to work on by reading, in
this order:

1. **The latest `JOURNAL/session-NNN.md` tail.** Every session journal
   closes with a carry-forward list — durable items (FockSpace refactor,
   pending statement decisions, pending user-authorization needs) and
   recent context (what was tried, what pivoted). `scripts/end-session.sh`
   enforces that the tail is populated before the journal is accepted.
2. **The briefing's priority-ranking section.** `make session` (the v2
   composer, shipped session 267) renders the current priority ranking
   live from `.priority-ranking.json` + `.sorry-db` + `.contagion-db` +
   `.triage-report.json`. Numbers are regenerated every session; the
   briefing is the authoritative target scoreboard.
3. **The heartbeat digest.** `Claude.Nature.md` heartbeats 60+ reflect
   on the state of the loop itself — what the loop is good at, where it
   should pivot, when breadth is over-extending. The heartbeat digest
   helper in the briefing surfaces the last few heartbeats to the next
   iteration.
4. **The dashboard `/live` panel.** For cross-session learning about
   the loop's own phenomenology (decay modes, template thrall,
   convergence signals). Not a priority source; a context source.

None of these are authored. All of them are generated at session
bookends from scripts that read live state.

## Durable rules (these apply to every iteration)

These don't change between sessions; they are the loop contract.

### Before attempting a proof

- **Statement verification** (CLAUDE.md Statement Verification Protocol):
  vacuity check, circularity check, conditional-form check, type
  constraint check, counterexample search. Verify the statement before
  spending proof effort on it.
- **Effort protocol** (`docs/EFFORT-PROTOCOL.md`): ≥5 attempts logged in
  `.sorry-db`, ≥3 structurally distinct strategies, ≥3 probes, ≥1
  Mathlib search, ≥1 counterexample attempt, ≥200k tokens on target
  before any `sorry` fallback.

### After proving a sorry

- Run `python3 scripts/generate-guards.py`.
- Run `make contagion` to refresh `.contagion-db` / `.kernel-sorry-db`.
- Emit a celebration SVG (viewBox `0 0 900 70`) via
  `bash scripts/emit.sh insight "TARGET_NAME" "<svg ...>"`.
- Recalibrate difficulty via `make calibrate`.

### Honest-count hygiene

- Every headline-class theorem that lives in conditional-form must
  have an honest `*_unconditional` sorry companion. See
  `docs/WITNESS-DEPTH.md` and CLAUDE.md "Honest `_unconditional`
  Companion Convention."
- Any new axiom-discharge must either be tracked in `.sorry-db` or live
  in `PhysProof/Axioms/MathLibDebt.lean` with a retirement plan. Silent
  axiom-discharges stay at 0.
- After any "proved" event, `make honesty` re-runs the four detectors +
  classifier. The dashboard's "proved" pill remains clickable and
  accurate.

### Loop discipline

- **Preserve every type signature.** Use `sorry` for what isn't yet
  proved, rather than weakening to `True` or `trivial` on a vacuous
  statement (CLAUDE.md core principle #5).
- **Run the loop until budget ≥85% used or `make loop-end` is invoked.**
  Stop on content signals (regime=LAND, attackable pool empty), not on
  time cutoffs.
- **Agents editing Lean files use `isolation: "worktree"`** — the flag
  prevents the build stampede (CLAUDE.md Parallel Session Scaling).
- **Route every build invocation through `bash scripts/lake-build.sh`** —
  flock protection.
- **Always Opus for sub-agents.**
- **Before `make loop-end` or cycling:** write a real journal with all
  three acts so the published record reflects real work, not an auto-stub.

## When to extend this doc

Update this doc only when the **mechanism** changes (new artifacts
surfacing targets, new discipline rules, new invariants). Session-specific
target lists belong in the journal tail or the briefing — both are
regenerated every session.

If you find yourself wanting to write "the P0 target is X" here, stop.
The P0 target lives in `.priority-ranking.json` and is rendered into the
next briefing automatically. Write your observation about X into the
session journal tail instead.

## All-pillars-shaped campaign mechanism (session 340+)

When `.active-pillar` exists at repo root, the autonomous loop is in
campaign mode. The mechanism is mechanism-only (per the doc's discipline
above) — no target lists, just the rules of the system:

- **`.active-pillar`** — one-line file naming the currently-active pillar
  (`awareness`, `bootstrap`, `yang-mills`, `gup`, `riemann`).
- **`docs/pillar-criteria.json`** — source of truth for completion
  criteria. Mirror at `docs/PILLAR-COMPLETION-CRITERIA.md`.
- **`scripts/release-audit.py --what-blocks <pillar>`** — lists remaining
  blockers (axioms needing named referents, theorems needing proof or
  blocker-tag, Mathlib upstream PRs to file). Each iteration's briefing
  surfaces these as the campaign's target candidates.
- **`scripts/regime-detect.py`** — when `.active-pillar` is present and
  the named pillar has open blockers, regime is forced to PROOF
  (overrides default LAND verdict from empty attackable-sorry pool).
- **Phase transitions** — when `release-audit.py --pillar X` exits 0
  (verdict=SHAPED), edit `.active-pillar` to the next pillar name per
  the criteria-doc ordering. Append a heartbeat declaring the
  transition.
- **Mathlib upstream campaign** — `scripts/mathlib-contribution-tracker.py`
  ledger captures upstream PRs filed; `release-audit.py --version 4.0.0`
  treats the ledger as a release-gate.

The campaign ends when `release-audit.py --version 4.0.0` exits 0 OR
Mischa explicitly removes `.active-pillar`.

The plan that introduced this mechanism is at
`~/.claude/plans/what-will-it-take-deep-blossom.md`. Heartbeat 122 records
the meta-context for the campaign's beginning.

## Historical

The session-237 enumeration lives at
`docs/audit-archive/next-loop-237.md` for reference. It is useful for
understanding how the loop looked in sessions 238–260, before the
v2 briefing composer (session 267) made per-iteration priority
generation automatic.
