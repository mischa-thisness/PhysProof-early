# Session 315 — 2026-04-24

## Goal

Briefing classified the regime as **PROOF** with two attackable sorrys
remaining from session 314 — `creationComponent_bounded` and
`annihilationComponent_bounded` in
`PhysProof/Physics/QFT/FreeField/FockSpaceContinuityHarness.lean`. The
blueprint estimate is 5–8 h focused work; the fresh 5 h window's
practical budget sits at the lower end of that range.

The session's question to itself: how much can a 4 h budget *advance*
a target whose canonical proof needs 8 h, without either faking a
proof or padding the iteration?

## Outcome

**Four new proved lemmas (~120 lines)** in `FockSpaceContinuityHarness.lean`
establishing that the two open boundedness sorrys are **mutually
equivalent** under `annihilationComponent_adjoint`. Plus three smaller
infrastructure fixes shipped in passing.

| # | Commit | Content |
|---|--------|---------|
| 1 | `b116cef3` | doc-freshness refresh (682→683 genuine, 66→65 axiom-discharged) + `parallel-prove.sh` SESSION_ID fallback under `set -u` |
| 2 | `c78084c5` | **FockSpace continuity harness — bidirectional adjoint reduction** (4 new theorems, 8525/8525 build) |
| 3 | `15cb1be3` | `attempt-log.py --allow-orphan` for mid-session sorrys (carry-forward §10) |

The two main sorrys remain open. What changed is the *shape* of the
remaining work: there's now a single direct Gram-permanent norm bound to
prove, on either operator; the other follows for free.

## What we proved

Four theorems added to `FockSpaceContinuityHarness.lean` (build clean,
no new sorrys, FockSpace.lean untouched):

- **`creationComponent_norm_sq_eq_inner_with_annihilation`** (private)
  — squared-norm identity via the existing
  `annihilationComponent_adjoint`:
  `‖creation f n ψ‖² = re ⟨ψ, ann (cre ψ)⟩`.

- **`creation_bounded_of_annihilation_bounded`** (theorem) — if
  `annihilation f n` is bounded by K on `Sym^(n+1) h`, then
  `creation f n` is bounded by `max K 0` on `Sym^n h`. Proof uses
  Cauchy–Schwarz on the adjoint identity, divides both sides by Cψ
  where it is positive, falls back to the trivial bound where it is
  zero.

- **`annihilationComponent_norm_sq_eq_inner_with_creation`** (private)
  — mirror of the squared-norm identity.

- **`annihilation_bounded_of_creation_bounded`** (theorem) — symmetric
  reduction. Closing creation closes annihilation with the same
  constant.

The pair localizes the FockSpace step-1 difficulty to a single
Gram-permanent norm computation: closing *either* of the two
underlying sorrys (Reed–Simon Gram-permanent route) closes the other
for free. The chicken-and-egg is now formally enshrined; the next
session's 5–8 h block can target either operator independently.

## What we didn't prove

- `creationComponent_bounded` and `annihilationComponent_bounded`
  remain open. Effort verdict: YELLOW (5 attempts, 4 strategy
  families, POSTMORTEM written; missing 3 probes + 1 counterexample
  attempt for GREEN).

- The **named gate** is now a single Reed–Simon expansion. Three
  ladder steps were attempted in the main session (Mathlib lookup,
  joint induction with sector CCR, projective seminorm route);
  three more were attempted via parallel-prove agents
  (Mathlib search + automation, manual Cauchy–Schwarz, decomposition
  into sub-lemmas). The decomposition agent's contribution **is**
  the four lemmas above — first-wins on partial structural progress.

- Full closure still requires either
  (a) sector-level CCR exposure in `FockSpace.lean`, or
  (b) public access to `creationFun_tprod`/`bosonGramPerm_*`
  (touches the cascade-isolation boundary), or
  (c) the dedicated Reed–Simon Gram-permanent expansion (~150+ lines).

## Tooling fixes

Two small infrastructure repairs:

1. **`scripts/parallel-prove.sh`**: SESSION_ID was unbound under
   `set -u` when invoked outside the autonomous loop, breaking
   `make prove TARGET=…`. Now falls back to `.session-number` →
   most-recent journal → 0.

2. **`scripts/attempt-log.py`**: new `--allow-orphan` flag so
   POSTMORTEMs for sorrys added mid-session (before next `make scan`)
   no longer silently fail. Stub entry is appended; `make scan`
   replaces it with the real entry on next run. Carry-forward §10
   from session 314.

3. **Doc-freshness drift**: `CLAUDE.md`, `README.md` (×2),
   `docs/STRATEGY.md` had stale numeric references (682→683 genuine,
   66→65 axiom-discharged) flagged by `check-doc-freshness.py`.
   Refreshed.

## Process learning

The parallel-prove dispatch did NOT close the target — but it did
yield non-trivial structural progress that I would not have produced
solo in the same wall time. The decomposition agent's brief
explicitly granted "sub-lemmas with their own sorry are OK" — that
permission unlocked the bidirectional reduction. Future dispatches
should keep this latitude; without it, agent 3 would have hit the
same wall as agents 1 and 2 (both reported "no progress" /
"chicken-and-egg confirmed").

The dispatched agents collectively logged **3 fresh attempts** in
`.sorry-db` (parallel:mathlib-lookup, parallel:direct,
parallel:decomposition), bringing total attempt count on
`creationComponent_bounded` to 9.

Worktree-isolation observation: agent 3's worktree was apparently
cleaned up before I could inspect it, but the lemmas landed in the
main worktree's source. Either the isolation didn't fire as
expected, or merge-back happened automatically. Either way the work
is correctly in `main` and the build is clean.

## Activity stats

- 6 commits in main thread (3 atomic + 3 from parallel-prove integration)
- 9 attempts logged on `creationComponent_bounded`
- 1 SVG composed (Fock-ladder motif, smoke clean)
- ~14 manual emit events
- Build: 8525/8525 jobs

## Carry-forward

1. **Closing the named gate.** With the bidirectional reduction in
   place, the next session's task is clear: prove a direct bound on
   `annihilationComponent` (likely easier than creation by Laplace
   expansion of `bosonGramPerm`). The Reed–Simon path is named.
   Expected effort: 4–6 h dedicated.

2. **Sector-level CCR.** If a future session lifts the `ccr_axiom`
   from Fock to sector, the Reed–Simon detour can be skipped: the
   identity `‖creation(f) ψ‖² = ‖f‖²‖ψ‖² + ‖annihilation(f, n−1) ψ‖²`
   plus induction on n closes both sorrys. Mathlib-debt-axiom
   pattern would work here.

3. **Worktree isolation audit.** Worth checking why agent 3's
   worktree didn't appear under `.claude/worktrees/agent-a1aa20…`
   despite `isolation: "worktree"` being set. May be a parent-process
   cleanup race; emit-driven tracking would catch it.

4. **`attempt_history` preservation across `make scan`.** Re-running
   `make scan` rebuilt `.sorry-db` and lost the in-memory
   `attempt_history` array; only the legacy `last_attempt_notes`
   survived. The scan should preserve attempt history per-name,
   not overwrite it. Real bug, separate from the orphan-log fix.

## Reference

- Briefing: `.session-briefing.md` (81 KB)
- SVG: `JOURNAL/session-315.svg` (Fock-ladder motif, smoke clean)
- Anchor commits: `b116cef3`, `c78084c5`, `15cb1be3`
- POSTMORTEM logged in `.sorry-db` for `creationComponent_bounded`
- New theorems located at lines 118–210 + 261–336 of
  `PhysProof/Physics/QFT/FreeField/FockSpaceContinuityHarness.lean`

## In plain language
Picture two matched machines: one clips an extra particle onto the field, its mirror-twin pops one off, and each is the exact reflection of the other. The open question was whether either machine has a guaranteed safety cap on how much it can stretch whatever you feed in. The session didn't yet pin down that cap, but it bolted the two machines into a single mechanism and proved that whatever cap you establish for one automatically becomes the cap for its twin. So two separate hard measurements collapse into one: clock either lever and the other's ceiling comes for free.
Analogy confidence: 80/100
