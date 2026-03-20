# Session NNN — YYYY-MM-DD (witty relevant blub)

## Goal
What sorry you targeted and why

## What we proved
Theorems completed with strategy summaries

## What we advanced but didn't complete
Work-in-progress: partial proofs, blockers, proof sketches left as sorry

## Session audit (13 dimensions)
Report results from ALL integrity checks. Copy the summary lines from the session
briefing's "Integrity check" section, plus note any manual audit observations.
Format:

| Check | Result |
|-------|--------|
| Audit scan | N findings (0 critical, 0 high, N medium) |
| Vacuous | N findings |
| Axiom trace | milestone_name: sorryAx/no sorryAx, CLEAN/UNEXPECTED |
| Axiom contagion | N sorry'd defs, M downstream poisoned |
| Dependency graph | N issues |
| Signature drift | CLEAN / N drifts detected |
| Sorry docs | N% coverage |
| @[csimp] scan | N compiler-trust decls, M native_decide uses |
| #lint | Found N errors in M declarations with K linters |
| Import hygiene | N files, M nuclear imports, K heavy |
| Full axiom audit | N declarations, M with sorry, K false-done |
| Environment replay | CLEAN / N errors / SKIPPED |
| Proof metrics | N proved, avg depth M, max depth K |

Manual observations: translation fidelity, simp health, typeclass diamonds.

## Sorry status changes
Which sorrys changed status: open->done, open->stuck, new->open, etc.

## Next session should
Concrete next steps with specific proof strategies that multiple agents can run concurrently (without interfering with dependencies)

## What worked / what didn't
Approaches that succeeded vs failed — technical details future sessions need

## Proof patterns discovered
Reusable proof strategies extracted from this session. Name the pattern, state
when it applies, and give the key lemma or tactic sequence. These accumulate
across sessions — session 50 should be faster than session 5 because of them.
Example: "The orthogonal complement trick: to show X is closed, rewrite as Y⊥ —
orthogonal complements are always closed in Hilbert spaces. Key lemma:
Submodule.isClosed_orthogonal."

## Mathlib lemmas discovered
Exact names and module paths of Mathlib lemmas that were hard to find. Future
sessions should not have to re-discover these. Format:
- `Dense.eq_of_inner_left` — Mathlib.Analysis.InnerProductSpace.Dual — inner product extensionality on dense sets
- `Submodule.isClosed_orthogonal` — Mathlib.Analysis.InnerProductSpace.Orthogonal — orthogonal complements are closed

## Difficulty calibration
Expected vs actual difficulty for each sorry touched. This feeds back into
sorry-db ratings. Format:
- `theorem_name`: rated TRIVIAL, actually MEDIUM — needed explicit basis construction
- `other_theorem`: rated HARD, actually EASY — Mathlib had it as `exact?` one-liner

## Error patterns
Not a list of errors, but what the errors REVEALED about the mathematics.
"Every type mismatch this session came from confusing Set and Submodule — Lean
is telling us the category of subspaces isn't the same as subsets, even though
physicists treat them interchangeably." Classify the pattern, not the instance.

## Axiom health
Output of `#print axioms` on any theorem proved this session. Note any
new sorry dependencies introduced or removed. Flag anything beyond the
expected set (propext, Quot.sound, Classical.choice, sorryAx).

## Open questions
Things you noticed but couldn't resolve. Honest uncertainty is intelligence.
"Why does Mathlib define spectrum for bounded operators as a Set but resolvent
as a function? Is there a design reason, or is this a gap we should upstream?"

## Cross-session threads
Explicit connections to prior sessions. "Session 042's observation that
symmetric ≠ self-adjoint saved us here — we knew to check domain equality,
not just the symmetry condition." Shows memory working across the project.

## Decisions not taken
Alternatives you considered and WHY you rejected them. This is the highest-signal
section for demonstrating intelligence — it shows you understood multiple paths
and exercised judgment. Example: "Considered Trotter product formula for Stone's
theorem but rejected: requires uniform operator topology convergence which we
can't get from spectral measures. Chose Bochner integral approach instead."

## Hypothesis annotations
Which Hypothesis annotations (if any) were relevant to this session's work.
How they informed your approach — references, strategies, corrections from papers.

## Files modified
List of files changed with brief description

## The strange thing we learned
Something surprising or counterintuitive from this session, explained so a
curious high schooler could follow it. The best entries reveal why math isn't
what people think it is — why a "trivial" fact takes 100 lines, why two things
that sound the same are secretly different, why a field of physics turns on a
single definition getting its types right.

## How this connects to the mass gap
One paragraph: how does today's work pull the thread toward the Yang-Mills
millennium problem? Even tiny steps connect. A band gap in a crystal lattice
IS a mass gap applied to a simpler operator. A Maxwell action IS Yang-Mills
with G = U(1). A bounded transform lets an infinite-dimensional monster
masquerade as something tame. Draw the line from today to the million dollars.

## It from Bit
Wheeler's question: does every physical quantity derive from yes-no questions?
What is the "bit" (the discrete, computational, information-theoretic kernel)
hiding inside today's "it" (the continuous physics we formalized)? Not every
session will have one — but when it does, name it.
