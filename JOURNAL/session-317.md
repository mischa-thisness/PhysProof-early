# Session 317 — 2026-04-24

## Goal

Loop iteration 3 of session 315's autonomous run. Briefing repeated
the PROOF regime with the same two attackable sorrys. Plan: dispatch
a research-phase Explore agent to scope Mathlib infrastructure for
the FockSpace Reed–Simon Gram-permanent route — knowledge-build for
the next dedicated session.

## Outcome

**One planning document and one heartbeat**, after the dispatched
research agent failed with a 529 API overload. I did the survey
inline — ~10 minutes of focused grep against
`.lake/packages/mathlib/Mathlib/LinearAlgebra/Matrix/Permanent.lean`
and `Mathlib/Analysis/Normed/Module/PiTensorProduct/` — and wrote
`.planning/fockspace-mathlib-scope-317.md` with a 5-step ladder for
the next 5-8 h session.

| # | Commit | Content |
|---|--------|---------|
| 1 | `8efce519` | Heartbeat 93 + `.planning/fockspace-mathlib-scope-317.md` |

## What we found

Mathlib referents:
- `Matrix.permanent` exists with the exact `∑_σ ∏_i M(σi,i)` shape,
  same as PhysProof's `bosonGramPerm`. Only 14 theorems — no norm
  / absolute-value bound.
- `PiTensorProduct.projectiveSeminorm` + `liftEquiv` + bounds on
  pure tensors all present, but incompatible with the custom
  `bosonSectorCore` inner-product norm.
- `SemilinearMapClass.bound_of_continuous` confirms bound ⟺ continuous,
  no shortcut.
- `LinearMap.continuous_of_finiteDimensional` needs finite-dim,
  doesn't apply to general h.

Mathlib gaps (genuinely missing):
- No normed structure on `SymmetricPower`.
- No `Matrix.permanent_abs_le` or equivalent.

Recommended ladder (in the doc):
1. `creationComponent_bounded_zero` via `symZeroToℂ` unfolding (~40 lines if helpers public, ~120 if re-proved).
2. `bosonGramPerm_abs_le` via Cauchy-Schwarz per factor (~80 lines, self-contained).
3. `bosonSectorInner_le` sesquilinear extension (~150 lines).
4. `annihilationComponent_bounded` directly via (3) + `annihilationFun_tprod` (~60 lines).
5. Session 315's `creation_bounded_of_annihilation_bounded` closes creation for free.

## Process learning

When an Agent dispatch fails with a 529 overload:
- Don't retry blindly. Don't sink 15 min into waiting.
- Do the focused survey yourself — a Mathlib grep for 5–10 named
  referents is cheap and produces a committable planning doc.
- Agents are leverage when they work, but not the only leverage.

Heartbeat 93 documents the session-level arc (sessions 315–317 as
one continuous hour): decomposition-agent permission was
load-bearing, worktree-isolation invariant was violated by agent 3
(accidentally correct output), `auto-register-conditional-form.py`
remains deferred per heartbeat 86's precondition, heartbeat 90's
bail/pad/land rule is holding.

## Carry-forward

1. **The next dedicated session** starts with the ladder in
   `.planning/fockspace-mathlib-scope-317.md`. First natural
   commit: `bosonGramPerm_abs_le` (~80 lines, self-contained).

2. **Worktree-isolation race** (unchanged from session 315 carry §3).
   Agent 3's work landed in main rather than an isolated worktree.
   Accidentally fine here; the pattern needs an audit before the
   next multi-agent dispatch where the invariant matters.

3. **Agent 529-failure handling.** The loop's research-phase dispatch
   pattern has no fallback-to-inline today. Could add a
   `make scope-mathlib TARGET=X` that runs the same grep survey
   deterministically when agents fail. Small, useful, deferable.

## Reference

- Anchor: `.planning/fockspace-mathlib-scope-317.md`
- Heartbeat 93 in `Claude.Nature.md`
- Arc total (sessions 315–317): 7 commits, ~140 lines of proved Lean,
  3 tooling fixes, 1 heartbeat, 3 journals, 3 SVGs, 1 scope doc.

## In plain language
This was a hardware-store scouting trip, not a build. Before starting a big project you check which parts are already on the shelf and which you'll have to machine yourself. The plan was to send a helper to walk the aisles, but the store's phone line was jammed (the agent's 529 overload), so the walk was done in person: some parts turned out to be stocked (Mathlib already carries the permanent and tensor-size gauges) but two crucial fittings were missing entirely (no size-cap on the permanent, no ruler on the symmetric-power space). The trip ended with a five-step shopping-and-assembly list taped to the workbench for the next full work session.
Analogy confidence: 83/100
