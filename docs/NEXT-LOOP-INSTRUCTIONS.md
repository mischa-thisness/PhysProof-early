# Next-Loop Instructions — the carry-forward mechanism

This document describes the **mechanism** that carries priorities
forward between autonomous-loop iterations, rather than a static target
list — so the doc stays evergreen even when specific targets move. (The
prior static list, session 237, decayed within ~35 sessions; see the
Historical section.)

## The principle

Autonomous loop iterations read live state, not static target lists.
The carry-forward from one iteration to the next flows through live
artifacts; this file documents what those live artifacts are, how they
surface priorities, and the handful of durable rules every loop
iteration follows.

## Where the loop finds its targets

Each autonomous iteration discovers what to work on by reading, in
this order:

0. **Statement repair projects.** The briefing renders `docs/statement-repairs.json`
   before ordinary targets. Follow the acceptance gates in `docs/STATEMENT-REPAIRS.md`;
   do not retry the jointly refuted horizontal-lift pair or exploit OSTheory collapse.
   These are reviewed design projects, not permission to silently restate live types.
1. **Authored decisions and the latest journal.** Explicit decision IDs and
   dated outcomes carry actionable work forward under
   `docs/SESSION-CONTINUITY.md`. Legacy journal suggestions retain disposition
   unknown; they are not silently asserted to remain open. Include useful next
   work in the journal when it exists. Closeout checks evidence, placeholders,
   author review and the plain-language gloss, with no mandatory tail length
   or list quota.
2. **The briefing's priority-ranking section.** `make session` (the v2
   composer, shipped session 267) renders the current priority ranking
   live from `.priority-ranking.json` + `.sorry-db` + `.contagion-db` +
   `.triage-report.json`. Numbers are regenerated every session; the
   briefing is the authoritative target scoreboard.
3. **The heartbeats.** `heartbeats.md` (source of truth since s575) and
   `Claude.Nature.md` carry the loop's own running reflection — what it
   is good at, where it should pivot, when breadth over-extends. The
   briefing no longer inlines the digest (s581); it points to both files
   as the source, so the next iteration reads them directly.
4. **The dashboard `/live` panel.** For cross-session learning about
   the loop's own phenomenology (decay modes, template thrall,
   convergence signals). Not a priority source; a context source.

Journals, heartbeats, decisions and repair specifications are authored records.
Rankings and briefing summaries are generated from those records and live state.

## Durable rules (these apply to every iteration)

These don't change between sessions; they are the loop contract.

### Before attempting a proof

- **Statement verification** — run the CLAUDE.md Statement Verification
  Protocol (vacuity, circularity, conditional-form, type-constraint,
  counterexample) before spending proof effort on a sorry.
- **Effort protocol** — meet the per-target attempt minimums in
  `docs/EFFORT-PROTOCOL.md` before any `sorry` fallback (logged in
  `.sorry-db`; `make effort TARGET=X` reports the verdict).
- **AXLE advisory pre-flight (optional, fail-soft)** — when the AXLE
  oracle is active (`make axle` confirms the key; the loop emits an
  `axle:loop` pulse), a Mathlib-only-elaborable statement may be
  counterexample-probed with `python3 scripts/axle.py disprove <file>
  --names <N> --emit` before proof effort, and a stuck goal atomized
  with `scripts/axle.py sorry2lemma <file> --emit`. This is ADVISORY:
  the local `lake build` + `assert_pure_kernel` remains THE gate; AXLE
  never blocks, and `verify_proof` permitted_sorries come only from
  `_sorry_classify.is_permanent`. The integration's open carry-forward
  (Track A custom env — the real unlock) lives in
  `META/axle-next-session-prompt.md`,
  `META/axle-integration-proposal-2026-06-08.md`, and memory
  `project_axle_integration` — not as a target list here.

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
- **Run the loop until the 5h token budget is genuinely exhausted** —
  rate-limit hit (429/529), `regime_error` (fail-closed), SVG smoke-gate
  failure, or explicit `make loop-end`. Per the session-397 charter
  (`scripts/session-loop.sh`), no content-based signal halts the loop:
  regime=LAND / empty attackable pool is informational only, and the
  iteration redirects to `make build-queue` (charter build queue) rather
  than stopping.
- **Agents editing Lean files use `isolation: "worktree"`** — the flag
  prevents the build stampede (CLAUDE.md Parallel Session Scaling).
- **Route every build invocation through `bash scripts/lake-build.sh`** —
  flock protection.
- **Prefer Fable 5 (`claude-fable-5`) for sub-agents; Opus is the fallback.** (s711, supersedes "Always Opus".)
- **Before `make loop-end` or cycling:** write the authored outcome capsule
  and a real journal with evidence and a valid gloss. The three-act template
  is optional structure; include the sections the work needs. Automatic
  drafts remain unreviewed until an author checks their claims.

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
  blocker-tag, in-house modules to build). Each iteration's briefing
  surfaces these as the campaign's target candidates.
- **`scripts/regime-detect.py`** — when `.active-pillar` is present and
  the named pillar has open blockers, regime is forced to PROOF
  (overrides default LAND verdict from empty attackable-sorry pool).
- **Phase transitions** — when `release-audit.py --pillar X` exits 0
  (verdict=SHAPED), edit `.active-pillar` to the next pillar name per
  the criteria-doc ordering. Append a heartbeat declaring the
  transition.
- **Mathlib ledger (release gate)** — per the session-397 charter,
  Mathlib is a peer, not an upstream we wait on; the default path for any
  blocker is an in-house module. Where a Mathlib PR is nonetheless filed,
  `scripts/mathlib-contribution-tracker.py` records it and
  `release-audit.py --version 4.0.0` treats the ledger as one
  release-gate input.

The campaign ends when `release-audit.py --version 4.0.0` exits 0 OR
Mischa explicitly removes `.active-pillar`.

Heartbeat 122 records the meta-context for the campaign's beginning.

## Historical

The session-237 enumeration lives at
`docs/audit-archive/next-loop-237.md` for reference. It is useful for
understanding how the loop looked in sessions 238–260, before the
v2 briefing composer (session 267) made per-iteration priority
generation automatic.
