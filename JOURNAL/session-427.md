# Session 427 — 2026-05-07

## Goal

Iter-6 of the autonomous loop. Briefing reported regime LAND
(unchanged from iters 2-5). With the four-iteration arc on
`AnalyticVector.lean` operationally complete (s423-426), iter-6 is
a clean wrap-up: bridge lemma making the Submodule density API
equivalent to the predicate API, plus a charter document update
reflecting the s423-426 work in `docs/YANG-MILLS-CONSTRUCTION.md`.
Pure proof + doc work, no new axioms.

## What we landed

Two files modified, ~15 LOC code + ~10 lines doc, no new axioms,
one new sorry-free declaration.

**Extended `PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean`:**

- `dense_analyticSubmodule_iff_hasDense` (lemma, ~3 LOC):
  `Dense ((analyticSubmodule T : Set H)) ↔ HasDenseAnalyticVectors T`,
  by `Iff.rfl`. Bridges the two density presentations: the
  Submodule-flavoured one (Mathlib's `Submodule.IsDense` API
  composes with this directly) and the raw predicate version
  (`HasDenseAnalyticVectors`). The proof is `rfl` because the
  Submodule's underlying set is definitionally `analyticVectorSet T`
  (via `analyticSubmodule_coe`), and both `Dense` predicates are
  applied to the same set.

**Updated `docs/YANG-MILLS-CONSTRUCTION.md` §1 Layer 1:**

- The "Analytic vectors, Nelson's theorem" line item now references
  the s423-426 scaffold work explicitly: file path, declaration
  count (1 axiom + 1 structure + 5 defs + 9 lemmas, ~445 LOC), and
  the 5-step ~360 LOC retirement plan. Future sessions reading the
  charter will find a concrete pointer to the in-house build piece
  rather than just a high-level intent statement.

## What we did NOT prove

- **Discharge of `nelson_analytic_vector_ess_self_adjoint_axiom`**.
  Still stated as an axiom; the 5-step retirement plan in
  `AnalyticVector.lean`'s docstring names ~360 LOC of in-house
  construction across power-series convergence, `e^{itT}` curve,
  closability, Stone reconstruction, and a finite-dim test. Multi-
  iteration arc, deferred.
- **One-parameter unitary group infrastructure.** Next named Layer 1
  charter target after Nelson. ~250 LOC scaffold file pattern,
  similar to AnalyticVector. Deferred.

## Difficulty calibration

`dense_analyticSubmodule_iff_hasDense`: rated trivial, actually trivial —
~10-15 minutes predicted for a bridge lemma + doc update; actual ~10
minutes, spot-on. The bridge lemma proved by
`Iff.rfl` because both sides reduce to `Dense (analyticVectorSet T)`
via the `analyticSubmodule_coe` simp lemma added iter-5; no real
proof work, just exposing the equivalence. The doc update was a
mechanical paragraph rewrite.

## What worked

- **Cleaning up loose ends in a small wrap-up iteration.** The
  4-iteration AnalyticVector arc (s423-426) had a clean stopping
  point at the Submodule lift. Iter-6 ties off the predicate-↔-Submodule
  density equivalence (a one-line bridge that future callers will
  reach for) and updates the charter to reflect the work. Both are
  small, both are real value-adds, neither is padding.
- **Documenting the in-house build target inside the charter.**
  YANG-MILLS-CONSTRUCTION.md §1 now points to the file path and
  the retirement plan length. A future session reading the charter
  for "what's done in Layer 1?" will find the concrete answer
  rather than just intent.

## Proof patterns

- **Bridge lemmas via `Iff.rfl`.** When two propositions unfold to
  the same expression via simp lemmas (`@[simp]` carrier identity
  in this case), the bridge `↔` lemma proves by `Iff.rfl`. Cheap
  to write, valuable to expose because future proof goals can pivot
  between the two sides without unfolding work.

## Sorry status changes

None. Open count unchanged at 3. Axiom count unchanged at 123.
+1 sorry-free lemma.

## What we proved

- `dense_analyticSubmodule_iff_hasDense` — the bridge between
  `Dense (analyticSubmodule T : Set H)` and `HasDenseAnalyticVectors T`.

## What we advanced

- Charter Layer 1: `AnalyticVector.lean` is now operationally complete
  for everything below the Nelson axiom. Closure properties + Submodule
  lift + density-API bridge all in place. ~448 LOC, 1 axiom, sorry-free.
- Documentation: `docs/YANG-MILLS-CONSTRUCTION.md` §1 reflects the
  s423-426 scaffold work. The charter is now load-bearing for the
  iteration's progress narrative, not just for intent.
- The 5-iteration arc on `AnalyticVector.lean` (s423→426) + this
  wrap-up iteration is a coherent ~6-iteration story.

## Formalization insights

The `Iff.rfl` bridge between `Dense (S : Set H)` for two
definitionally-equal `S` and `S'` is the cleanest pattern when
both sides should be interchangeable. The trick: define the
Submodule's carrier definitionally (no `mk` constructor wrapping)
so the coercion is `rfl`. iter-5's `@[simp] analyticSubmodule_coe`
made this possible; iter-6 just exploits it.

The cost of carrying both APIs (predicate + Submodule) is roughly
the cost of one bridge lemma per direction. Worth it because callers
have different preferences — proof goals about density may state
either form, and being able to pivot via `Iff.rfl` keeps the proof
overhead near zero.

## Literature

No new external citations. Internal references:
- `docs/YANG-MILLS-CONSTRUCTION.md` §1 (the file being updated).
- `AnalyticVector.lean` iters 2-5 (predecessor work).

## In plain language
Two teams had each stuck their own label on the exact same shelf — one written in the official catalog format, the other a hand-scribbled tag — both meaning 'these vectors fill the whole space.' This session stapled a slip certifying that the two labels point to the identical shelf; it costs nothing to certify because they were always the same shelf, so future clerks can quote whichever label their paperwork happens to use. It also updated the building's directory to record where that shelf sits and which boxes still need to be filed there.
Analogy confidence: 80/100

## Open questions

- **Should the AnalyticVector arc end here?** Six consecutive
  iterations on Layer 1 / one file is substantial. Iter-7 might
  benefit from Layer-variety: Layer 7 ODE axioms (Picard-Lindelöf
  retirements), Layer 6 Killing-Cartan factor, or back to a new
  Layer 1 piece (one-parameter unitary groups). Or the directive-
  audit.py supersession-aware filter from iter-1's open question.
  Decision deferred to iter-7.
- **What's the right next-step within the AnalyticVector retirement
  plan?** Step 1 (power-series convergence, ~80 LOC) is the most
  natural starting point for a future Nelson-axiom retirement. It
  uses the orbit's `series_summable` directly and produces a
  `Summable` result for the `e^{itT}` partial-sum series. Could be
  done as a single iter-7 or split across two iterations. Not
  attempted this session.

## Audience

What this iteration built: a one-line proof that bridges two
equivalent ways of stating "the analytic vectors of `T` are
dense in the Hilbert space" — one using Mathlib's Submodule API,
one using the raw predicate `HasDenseAnalyticVectors`. In physics
language, this is administrative: the same density fact has two
equivalent forms, and downstream proof work can pick the form
that suits its proof goal without unfolding overhead.

The charter document update is the more visible piece: future
readers of the Yang-Mills construction charter §1 will find the
`AnalyticVector.lean` pointer + retirement plan length, rather than
just a high-level intent statement. This is the kind of self-
documenting move that makes the charter load-bearing across
sessions.

The 6-iteration arc on `AnalyticVector.lean` now stands as a
coherent unit: scaffold (s423) → smul (s424) → add (s425) → lift
(s426) → bridge (s427). Each iteration produces something the
next consumes, none of them have new sorrys, and the final state
is a sorry-free ~448 LOC module ready to feed Nelson's-axiom
retirement work in a future session.

## Reference

- Commit: this iteration's commit (see git log).
- Modified: `PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean`,
  `docs/YANG-MILLS-CONSTRUCTION.md`.
- Build: `lake build` clean.
- `AnalyticVector.lean` now: 1 axiom + 1 structure + 5 defs + 1 helper
  + 10 lemmas (including the new bridge), ~448 LOC, sorry-free.
