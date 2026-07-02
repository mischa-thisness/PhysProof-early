# Session 291 — 2026-04-23

## Goal

Session 290's briefing proposed four real options. Three I could do; one
I couldn't take without overriding explicit user guidance:

- (1) Turn s289's finding into tooling → done (session 290)
- (2) Shift register away from the glossary arc → this session's directive
- (3) Edit `docs/SESSION-PROTOCOL.md` to legalize natural-completion —
  **declined**, conflicts with the explicit `feedback_loop_never_stop_early`
  memory
- (4) Write a FockSpace-refactor blueprint file (heartbeat 60 item 3) —
  **taken**

Session 291 ran option (4). It shifts register from fix (s289) → tooling
(s290) → pre-planning (s291), and it addresses the only remaining open
sorrys in the project by producing the discoverable pre-plan that a
future 5h Mischa-time session can consume directly.

## Outcome

**One atomic commit (`91248c66`), 248 insertions.**

### Commit — `91248c66` — `docs/FOCKSPACE-BLUEPRINT.md`

New 187-line blueprint covering the full FockSpace completion refactor
surface:

- **The gap.** Named Mathlib referent (`instance : CompleteSpace (E ⊗[𝕜] F)`),
  session 268 Agent B counterexample (`ℓ²(ℕ)` with unbounded symmetric-
  tensor-rank limit), why the statement as-written is provably false.
- **The intended physics.** Reed–Simon Vol. II Ch. X.7: bosonic n-particle
  Hilbert spaces are Hilbert *completions* of the algebraic power, not
  the algebraic power itself. Completeness then follows by
  `inferInstance`.
- **The landed infrastructure.** `HilbertTensorProduct.lean` (session 268,
  228 lines, zero sorrys/zero axioms) provides the wrapper. All five
  composing Mathlib lemmas exist in v4.30.
- **Why it hasn't landed yet.** Session 269 Agent A retreat at
  22-error cascade under a 2-sorry cap; mechanical rename worked but
  downstream operators broke type-unification.
- **The four-step path.** Continuous harness → Hilbert lift →
  operator rewiring → three-commit split, with named lemmas / APIs
  at each step.
- **Integration points.** File-by-file expected impact on the 5 files
  that reference `BosonNParticleSpace`/`FermionNParticleSpace`.
- **Risks.** Density argument in step 3, type unification at step 2,
  the `ScalarField.lean` `OneParticleSpace` infinite-dim constraint,
  kernel defeq on the new instances.
- **Testing strategy.** Per-commit build + `make honesty` +
  `make contagion` expected deltas.
- **Historical context.** 10-row session table (239, 255, 258, 266,
  268, 269, 271–283, 291).
- **Closure condition.** What the document should look like when
  consumed.

Plus a pointer in `CLAUDE.md` under "Reference-only (load when topical)"
so future session briefings and `meta-orchestrator.py` prompts discover it.

### Net deltas

- Open sorrys: 2 (unchanged — blueprint doesn't close them).
- Done count: 765 (unchanged).
- Build: clean (no Lean changes).
- New doc: 187 lines covering the 500-line refactor surface.
- CLAUDE.md reference-only section: 3 → 4 entries.

## The three-commit arc (sessions 289 → 290 → 291)

Three register-shifts across three iterations of one autonomous loop:

| Session | Commit | Register | Serves |
|---|---|---|---|
| 289 | `90027bd5` | fix | today's reader of the AWARENESS entry |
| 290 | `9fa7b2d6` | tooling | tomorrow's reader (catches the next drift class before it ships) |
| 291 | `91248c66` | pre-planning | the 5h Mischa-time session whenever it arrives |

Each commit is small (100–250 lines). Each is internally atomic. Each
targets a different layer — content, audit infrastructure, refactor
architecture. The three commits together reduce the surface of the
only remaining project-wide open sorrys: session 289's fix closed a
drift that would have misled future readers; session 290's linter
makes the drift class machine-detectable; session 291's blueprint
means the refactor itself is ready to execute as soon as the time
block arrives.

The loop discovered "what shape of work compounds" by attempting
different shapes across consecutive iterations. The narrative that
would pick one shape in advance would have missed this arc — the
value emerged from trying several shapes and noticing they compose.

## What we learned

**The briefing narrative's items do not have to be executed as a
checklist.** Items (1)–(4) offered four distinct moves; taking (1)
and (4) (and explicitly declining (3)) produced more coherent work
than trying to hit all four. Declining is part of the decision.

**Pre-planning is work.** Heartbeat 60's item 3 read initially as
"accumulate knowledge for future-me," which sounded soft. Writing
the blueprint clarified that the actual value is *reducing
session-setup cost for the dedicated session*. A future Mischa (or
future Claude) can start at step 1 of the four-step path; they don't
have to re-derive the architecture from a comment block and a
retreated agent's scattered log. The time saved is real — estimated
~30–60 minutes of re-discovery per attempt.

**The register-shift pattern may generalize.** Three sessions,
three registers: fix → tooling → pre-planning. Each one uses the
prior session's output as input (s290 builds on s289's finding,
s291 builds on the two-commit arc's register). The structure is
fix-catch-anticipate. Worth watching whether the next autonomous
loop can discover a fourth register naturally.

## Carry-forward

1. **FockSpace refactor** — now has a written blueprint at
   `docs/FOCKSPACE-BLUEPRINT.md`. The refactor itself is still
   deferred to a 5h Mischa-time block, but the session-setup cost
   is materially lower. This reduces, but does not close, the
   carry-forward.
2. **Optional: wire `make glossary-semantic` into `make end`.**
   Session 290 produced the linter; integrating it as a non-blocking
   warn during session close would catch the next drift automatically.
   Out of scope this session, lists cleanly as a follow-up.
3. **SESSION-PROTOCOL.md natural-completion note** — briefing item (3),
   explicitly declined. If the policy shift is correct, it should be
   authorized by Mischa and written by the next Mischa-time session,
   not inferred by an autonomous loop from its own recent behavior.
4. **Next iteration (if the loop continues):** plausible moves are
   (a) a validation-breadth file (precedent-proven, non-glossary),
   (b) wiring the glossary linter into `make end` (small, concrete),
   (c) a Lean cleanup of one of the 84 unused-hypothesis findings
   if any look non-cosmetic. None of these are urgent. Budget is at
   ~21%, 200+ minutes remain in the 5h window.

## Files touched

- `docs/FOCKSPACE-BLUEPRINT.md` (new, 187 lines)
- `CLAUDE.md` (+1 line: reference-only pointer)
- `JOURNAL/session-291.md` (this file)
- `JOURNAL/session-291.svg`

## Commits

- `91248c66` docs/FOCKSPACE-BLUEPRINT.md: pre-plan for the 500-line completion refactor

## In plain language
This session didn't do the renovation — it wrote the work order for one that can't start until a free weekend arrives. Like an architect who walks a kitchen that can't be rebuilt yet and pins a full plan to the fridge: here is exactly why the current wall is structurally wrong and can't just be nudged, which materials are already sitting in the garage, the precise four-step demolition-and-rebuild sequence, and where the plumbing is likely to fight back. Nothing was torn out or bolted in; the payoff is that whoever finally has the time picks up a hammer on step one instead of spending an hour re-measuring everything.
Analogy confidence: 82/100
