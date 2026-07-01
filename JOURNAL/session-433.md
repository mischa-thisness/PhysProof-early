# Session 433 — 2026-05-07

## Goal

Iter-2 of the new autonomous-loop run. Continue Nelson retirement
infrastructure: refactor the canonical zero orbit out of an
existential into a named `def`, then prove its evolution map is
identically zero. Pure proof + small refactor. ~25 LOC, no new
axioms.

## What we landed

One file extended (~30 net LOC), no new axioms, one new sorry-free
lemma plus a small refactor.

**Extended `PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean`:**

- `AnalyticOrbit.zero` (def, ~10 LOC):
    For any unbounded operator `T`, the canonical zero orbit
    `AnalyticOrbit T (0 : H)` with `seq n = 0` for every `n`,
    `radius = 1`, summability via `simp`. Refactored out of
    iter-2's inline existential in `zero_isAnalyticVector`.
- `zero_isAnalyticVector` (now a 1-line corollary):
    `AnalyticVector T (0 : H)` via `⟨AnalyticOrbit.zero T⟩`.
    The substantive content moved to `AnalyticOrbit.zero`.
- `AnalyticOrbit.expOrbit_zero_orbit` (`@[simp]` lemma, ~5 LOC):
    `(AnalyticOrbit.zero T).expOrbit t = 0` for any `t : ℂ`.
    Proof: `unfold expOrbit`; the term-wise series at the zero
    orbit is `(t^n / n!) • 0 = 0`; `simp` closes the tsum-of-zeros.

## What we did NOT prove

- **Differentiability of `t ↦ expOrbit o t`** (rest of step 2).
- **Uniform-in-orbit norm bound** (step 3 follow-on after this
  iteration's `norm_expOrbit_le`).
- **Steps 4-5** of the Nelson retirement plan.

## Difficulty calibration

`AnalyticOrbit.zero`: rated trivial, actually trivial — ~15 minutes
predicted for the refactor + zero-orbit evolution lemma; actual
~10 minutes. Build clean on first try.
The refactor was mechanical (extract structure literal from inside
`refine ⟨...⟩` to a `def`), the `expOrbit_zero_orbit` proof reduced
to `simp` after the type-narrowing `show` to expose the constant-zero
sequence.

## What worked

- **Refactoring to expose canonical witnesses.** Iter-2's
  `zero_isAnalyticVector` had the constant-zero orbit baked in as
  an inline existential. Pulling it out as `AnalyticOrbit.zero`
  lets downstream lemmas talk about its evolution directly. The
  predicate-level `zero_isAnalyticVector` stays as a one-line
  corollary. Pattern: when an existential's witness has a canonical
  form worth referring to, surface it as a `def`.
- **`@[simp]` for boundary-orbit evaluation.** Marking
  `expOrbit_zero_orbit` as a simp lemma surfaces the zero-orbit
  → zero-evolution identity to any future proof working with the
  zero orbit.

## Proof patterns

- **Existential-to-def refactor.** When an `Iff.rfl`/`Nonempty`-
  exhibited witness has a canonical form, extract it as a `def`
  and re-derive the predicate-level lemma as a one-line corollary.
  Reusable for any "canonical witness inside an existential" shape.
- **`expOrbit` of a constant-zero sequence is zero.** Recipe:
  `unfold expOrbit` to expose the tsum, `show` to narrow the
  function type to the constant-zero sequence, `simp` closes
  the tsum-of-zeros.

## Sorry status changes

None. Open count unchanged at 3. Axiom count unchanged at 123.
+1 def + 1 sorry-free lemma; refactored 1 existing lemma.

## What we proved

- `AnalyticOrbit.zero` — canonical zero-orbit witness as a `def`.
- `AnalyticOrbit.expOrbit_zero_orbit` — evolution of zero orbit
  is identically zero (`@[simp]`).

## What we advanced

- Charter Layer 1: AnalyticVector.lean now has the canonical zero
  orbit as a `def` plus its evolution sanity. The orbit-API is more
  complete: zero / smul / add construction + evolution-zero / -add /
  -smul properties of `expOrbit`.

## Formalization insights

The `show (∑' _n, (t^n / n!) • (0 : H)) = 0` step before `simp` is
needed because Lean's `simp` doesn't otherwise reduce the underlying
`AnalyticOrbit.zero T |>.seq n` to `0` automatically — the `show`
makes the type ascription explicit and exposes the constant-zero
function shape. After that, `simp` handles `c • 0 = 0` and
`tsum_zero` automatically.

The refactor preserves backward compatibility: `zero_isAnalyticVector`
has the same signature and same operational behavior; only its
internal proof now references `AnalyticOrbit.zero`. Downstream
callers of `zero_isAnalyticVector` (e.g. `zero_mem_analyticVectorSet`)
are unchanged.

## Literature

No new external citations. Internal references:
- AnalyticVector.lean iters 2-10 + iter-1 of new run (predecessor).
- Mathlib's `tsum_zero`, `smul_zero`, `simp` machinery.

## In plain language
Picture a cupboard where an earlier proof only promised, in passing, 'somewhere in here sits an empty jar.' This session takes that empty jar out, prints a label on it, and stands it on its own shelf so any later recipe can grab it by name instead of rummaging through the old proof. It then records the obvious companion fact: leave the empty jar on the stove for any length of time and it stays empty — start with nothing, let it evolve forward, and you still have nothing.
Analogy confidence: 74/100

## Open questions

- **Should the `AnalyticOrbit.zero T` extraction be done for
  `AnalyticOrbit.smul` and `AnalyticOrbit.add` too?** Currently
  those are already `def`s (not inside existentials), so no
  extraction needed. The pattern only applies when the witness
  is buried inside `⟨...⟩` like the original zero case.
- **Differentiability remains the big remaining piece**. Mathlib's
  `FormalMultilinearSeries.ofScalars` is for *constant scalar*
  coefficients (∑ cᵢ • xⁱ), not vector-valued (∑ vᵢ * xⁱ where
  v_i depends on i). The `expOrbit` formal series doesn't fit
  `ofScalars` directly. A general `FormalMultilinearSeries`
  construction with vector-valued coefficients is more involved.
  Probably worth a multi-iteration arc.

## Audience

What this iteration built: a small structural cleanup. The
canonical zero orbit (the trivial analytic-vector witness) now
exists as a named `def` rather than buried in an existential
proof. Its evolution map is identically zero — the trivial fact
that doing nothing forever produces nothing. Both small;
together they round out the orbit-API's symmetry.

The main value is the refactor pattern: "existentials with
canonical witnesses" should usually expose the witness as a
`def`. It's a small move that pays out whenever a downstream
lemma needs to talk about the witness directly. Iter-1 of the
new run had a similar pattern (`norm_expOrbit_le` is orbit-
specific; if I'd needed to call it on the zero orbit, I'd have
needed the witness exposed). This iteration heads off that
friction.

## Reference

- Commit: this iteration's commit (see git log).
- Modified: `PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean`.
- Build: `lake build` clean on first try.
- File now: 1 axiom + 1 structure + 7 defs (one new) + 16 lemmas
  (one new), ~675 LOC, sorry-free.
