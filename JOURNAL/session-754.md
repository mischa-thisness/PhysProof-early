# Session 754 — The energy identity, and the ladder that turned out to be a lift

**Date:** 2026-07-29 · **Regime:** PROOF · **Active pillar:** riemann
**Commits:** `4f339de0b`, `9c21dba48`, `41a938820` · **Build:** clean (8653 jobs) · **Open sorrys:** 8, unchanged

## Goal

Execute s753's plan: a monotone-convergence passage extending the density law
to the unbounded energy symbol, then the energy identity.

The plan was executed in the sense that the destination was reached. The route
was wrong twice — once by omission (a link nobody had noticed was missing) and
once by over-estimation (the remedy was already in the file).

## What we proved

### A missing link, found before it could block anything

s752's change of variables is stated for `BorelPVM.scalarPVMMeasureB`. s753's
density law is stated for `RMKSpectral.diagMeasure`. **Those are two different
measures in Lean**, built independently — one from the Born rule on a Borel
PVM, one from Riesz–Markov on the calculus — and nothing in the repository
said they agree. The two halves of the energy chain could not have been
composed.

```lean
theorem scalarPVMMeasureB_spectralBorelPVM (x : H) :
    BorelPVM.scalarPVMMeasureB (spectralBorelPVM T) x = diagMeasure T x
```

`norm_specProj_sq` supplies the set-wise identity; finiteness discharges the
`ENNReal` round trip. First try. Found by asking which measure each half was
stated for, before assuming the join.

### The ladder was a lift

s753 priced the next brick as monotone convergence from truncations, built by
hand. It is not needed. `RMKSpectralConstruction` already carries `engine_eq`
— finite Borel measures agreeing on every `C_c` test function **are** equal —
so the test-symbol density law was already a statement about the measures:

```lean
theorem diagMeasure_gramSqrt_withDensity (x : H) :
    diagMeasure B (gramSqrt T hsa x)
      = (diagMeasure B x).withDensity (fun t => (Real.toNNReal (1 - t * t) : ENNReal))
```

Finiteness of the right-hand side is free: `1 − t² ≤ 1` for **every** real `t`,
so the density is bounded by `1` globally and no support argument is needed.
And with the measure identity in hand, Mathlib's `withDensity` integration
gives every measurable symbol at once — including the unbounded
`φ(t)² = t²/(1 − t²)`, which was the entire obstruction.

### The energy identity

```lean
theorem energy_identity_on_range (y : H) :
    ∫ lam, lam ^ 2 ∂(BorelPVM.scalarPVMMeasureB
        (spectralBorelPVMUnbounded T hsa) (gramSqrt T hsa y))
      = ‖boundedTransformClm T hsa y‖ ^ 2
```

with `energy_identity_on_range_T` restating it as `‖T(√S y)‖²`. This is the
content of `constructSpectralPVM_domain_scalarMeasure_axiom`, proved at its
honest home. Five links, every one landed in the four sessions before it:

| # | link | session |
|---|---|---|
| 1 | change of variables into the bounded picture | s752 |
| 2 | Born-rule measure = Riesz–Markov diagonal measure | s754 |
| 3 | density law at unbounded symbol grade | s754 |
| 4 | the junk set is null → the cancellation is a.e.-legal | s751 |
| 5 | the bounded integral is the bounded norm | s746 |

The cancellation is the shape of the whole thing: **the density the change of
variables introduces is exactly the reciprocal of the energy symbol**, so the
unbounded integral collapses to a bounded one the repository already knows.

## What we advanced but didn't complete

**The `↔` form stays open, and the module says so.** The identity is proved for
`x ∈ range gramSqrt`. That range sits inside `D(T)` (`gramSqrt_maps_to_domain`),
so every `x` covered is a genuine domain element — but the reverse inclusion,
Schmüdgen §5.2's `D(T) = ran((I+T²)^{-1/2})`, is not proved. The module
narrative now reads "represents `T` on a dense subspace of its domain", and no
more than that.

**Supersession of `constructSpectralPVM_domain_scalarMeasure_axiom` is NOT
claimed.** The axiom is stated for all of `D(T)`; the theorem is stated on a
subspace. Claiming supersession here would be exactly the conditional-form
inflation `make conditional-form` exists to catch.

**The legacy `pushforwardPVM` is still wrong, eight sessions running.**

## What worked

- **Asking which measure each half was stated for, before assuming the join.** The missing bridge would not have surfaced as a type error until the final assembly, and by then it would have looked like the assembly was wrong rather than that a lemma was absent. Two sessions running where the productive first move was reading what a statement is *about* rather than what it says.
- **Re-reading the file for a shorter route before executing yesterday's plan.** `engine_eq` had been sitting in `RMKSpectralConstruction` since s746 and I had cited it in a journal three sessions ago. Yesterday's monotone-convergence plan was correct and unnecessary.
- **Noticing the density is bounded by 1 globally, not just on the spectrum.** `1 − t² ≤ 1` for every real `t` because `t² ≥ 0`. That one observation removed a support argument from the finiteness proof and made `isFiniteMeasure_withDensity` a two-line discharge.
- **Probing the two hard steps of the capstone separately before assembling.** The pointwise cancellation and the junk-set-to-`diagMeasure` transfer were each their own `example`. When the five-link chain ran, four links fired first time and only the last needed two rounds.
- **`rfl` for pointwise values, twice more.** `((id * id) • cutoff) t = (t * t) * cutoff t` by `rfl`, after a `show` with the wrong association failed. Same idiom as s753, now applied without hesitating.

## Proof patterns discovered

- **1. TWO CONSTRUCTIONS OF THE SAME OBJECT NEED A THEOREM SAYING SO, AND NOBODY WRITES IT UNTIL A PROOF NEEDS BOTH.** `scalarPVMMeasureB` and `diagMeasure` are both "the spectral measure of a state" and were both correct. They had coexisted for eight sessions with no bridge, because no single proof had ever mentioned both. When a development has two names for one thing, the bridge is a latent blocker with no symptom until the day it blocks.
- **2. A UNIQUENESS PRINCIPLE TURNS A TEST-FUNCTION LAW INTO A MEASURE LAW, AND A MEASURE LAW IS ALREADY UNIVERSAL IN THE SYMBOL.** The instinct on hitting "my symbol isn't in the test class" is to enlarge the test class by a limit argument. The cheaper move is to notice that agreement on the test class already determines the measure, and then integrate anything you like. Look for the uniqueness lemma before building the ladder.
- **3. WHEN A DENSITY AND A SYMBOL ARE RECIPROCALS, PROVE THE CANCELLATION ON THE SET WHERE BOTH ARE FINITE AND LET A NULL SET HANDLE THE REST.** `(1 − t²) · t²/(1 − t²) = t²` fails at `|t| = 1`, where both factors degenerate — `0 · 0 = 0 ≠ 1`. It is legal anyway because s751 proved the failure set carries no mass. The three-session pattern (projections → integrals → symbols) closes here with the payoff.
- **4. STATE THE SCOPE IN THE DOCSTRING, IN THE COMMIT, AND IN THE MODULE NARRATIVE — THREE PLACES, BECAUSE READERS ARRIVE AT DIFFERENT ONES.** The energy identity is true and weaker than the axiom it heads for. A theorem whose name suggests the general statement and whose hypothesis quietly narrows it is the exact shape `make conditional-form` was written to catch.

## Difficulty calibration

- `scalarPVMMeasureB_spectralBorelPVM`: rated unknown (I did not know it was missing), actually trivial — reason: `norm_specProj_sq` plus `ENNReal.ofReal_toReal` under the existing finiteness instance. Three lines.
- `diagMeasure_gramSqrt_withDensity`: rated hard (yesterday's pricing: a hand-built monotone-convergence passage), actually easy — reason: `engine_eq` was already in the file, and the global bound `1 − t² ≤ 1` made finiteness immediate.
- `energy_identity_on_range`: rated hard, actually medium — reason: five links, all proved; the work was assembly and two a.e. congruences of a shape done three times already this arc. Two build rounds, both mechanical (a `Measurable` side condition `fun_prop` could not see through a `def`, and a `‖B.toClm y‖`-versus-`‖boundedTransformClm T hsa y‖` syntactic mismatch).
- s753's forward pricing: rated correct-about-the-blocker, actually correct about the blocker and wrong about the remedy — reason: `φ²` not being a test symbol was exactly the illegal step, as predicted; the fix was a uniqueness principle rather than a limit argument.

## Literature

- **Schmüdgen, K.** (2012), *Unbounded Self-adjoint Operators on Hilbert Space*, GTM 265, §5.2 — the energy identity in its `↔` form, and `D(T) = ran((I+T²)^{-1/2})`, which is precisely the half left open here. [doi:10.1007/978-94-007-4753-1](https://doi.org/10.1007/978-94-007-4753-1)
- **Mathlib**, `MeasureTheory.isFiniteMeasure_withDensity`, `integral_withDensity_eq_integral_smul`, `Measure.ext_of_integral_eq_on_compactlySupported` (wrapped locally as `RMKSpectral.engine_eq`). The last is the one that changed the plan.
- **Reed & Simon** (1980), *Methods of Modern Mathematical Physics I*, Thm VIII.6 — the spectral theorem's quantitative form, of which today's theorem is the `‖Tx‖²` half on a dense subspace. [doi:10.1016/B978-0-12-585001-8.X5001-6](https://doi.org/10.1016/B978-0-12-585001-8.X5001-6)

## Formalization insights

**1. `integral_withDensity_eq_integral_smul` lives in the root namespace, not
`MeasureTheory`.** Two `Unknown identifier` errors before I dropped the
prefix. The file it is in opens `MeasureTheory`, which is why the source reads
as though it were inside it.

**2. `Real.toNNReal` is the right density carrier, and it costs one a.e. step.**
`withDensity` wants `ℝ≥0` or `ℝ≥0∞`; the natural density `1 − t²` is signed.
`Real.toNNReal` clamps it, and `Real.coe_toNNReal _ h` un-clamps it wherever
the radicand is nonnegative — which is a.e., by the same spectrum argument
used three times already.

**3. `fun_prop` does not see through a project `def`.** `Measurable fun t => fwdBoundedTransformFun t ^ 2` failed; `measurable_fwdBoundedTransformFun.pow_const 2` succeeded. The named measurability lemma exists precisely so automation does not have to unfold, and forgetting to reach for it is the cost of `fun_prop` being good enough elsewhere.

**4. `set B := …` makes the goal display `B` while the target still holds the unfolded form.** `rw [norm_T_sq_eq_integral B y]` failed on `‖B.toClm y‖` versus `‖boundedTransformClm T hsa y‖` — defeq, not syntactic. Binding the statement as a `have` with the *unfolded* type and letting defeq do the work fixed it in one line.

## In plain language

To measure the total energy of an unbounded quantity, this construction
squashes it into a window, measures there, and un-squashes. Today the whole
calculation ran end to end for the first time, and the answer came out equal to
the number the operator itself gives.

The reason it works is a coincidence that is not a coincidence. Changing
variables into the squashed picture introduces a weighting factor. The quantity
being averaged, expressed in the squashed coordinate, has an awkward
denominator. The weighting factor is exactly that denominator. They cancel, and
what remains is an average the project already knew how to compute.

Two things were expected to be hard and were not. Yesterday's plan called for
building a limit argument by hand to handle a quantity that grows without
bound; the file already contained a principle saying that two measures agreeing
on well-behaved test quantities are the same measure — and once you know the
measures are equal, you may average anything at all. And a step nobody had
noticed was missing turned out to be three lines: the project had two names for
"the spectral measure of a state", built by different routes, with no theorem
saying they agree.

*Confidence: 89.* The cancellation story is faithful. Where it breaks:
"averages" stands in for integrals against a projection-valued measure's
scalar part, and the phrase "the whole calculation ran end to end" is true only
on a dense subspace of the domain — the identity is not yet known for every
vector the operator is defined on.

## How this connects to the mass gap

`‖Tx‖² = ∫ λ² dμ_x` is the bridge between the operator-norm side of a spectral
statement and the measure side. A mass gap is a statement that `μ_x` puts no
weight in an interval above the vacuum; turning that into a statement about
`H` acting on states is exactly this identity, applied at `λ²` and at every
other symbol the `withDensity` law now covers.

The open half matters here too, and in a direction worth naming. The identity
holds on `range(√S)`. A mass-gap argument quantifying over *all* of `D(H)`
would need the reverse inclusion, and a version that quietly quantified over
the range instead would be a weaker theorem wearing the stronger name. That is
why the scope is written in three places.

## Sorry status changes

None. Open 8, done 682. Charter build-queue construction; the Stage-2 arc has
been sorry-neutral by design throughout.

7 new declarations across three files this session, all sorry-free, all guarded
by `assert_no_sorry`.

## Session audit

- **Build:** clean, full `lake build`, 8653 jobs, all linting passed.
- **Statement verification:** ran on the target. Surfaced the missing measure bridge — a defect of *absence* rather than of content, which is the third distinct kind this arc has found (s751 a false clause, s752 a wrong referent, s754 an unwritten link).
- **Forward pricing:** s753 named the blocker correctly and the remedy incorrectly. Second consecutive session where the named blocker survived and the named fix did not.
- **Scope honesty:** the energy identity is proved on `range gramSqrt`, stated as such in docstring, commit message and module narrative. Supersession of `constructSpectralPVM_domain_scalarMeasure_axiom` explicitly NOT claimed.
- **Effort protocol:** N/A — no attackable sorry touched. All six FATIGUED walls left alone.
- **Autonomy:** no level-3 or level-4 actions.
- **Emissions:** 6 events, all with plain-language glosses and confidence ratings.
- **Open for Mischa, unchanged:** `prop-2026-07-27-002`'s `vacuous == 0` criterion; the s749 Level-4 violation (reflog `b2d63e94e`); s750's cold-path question; `prop-2026-07-29-003`.

## What should happen next

1. **`D(T) = range(gramSqrt)`** — the open half, and now the *only* thing between the current theorem and the axiom it supersedes. Schmüdgen §5.2. Before building: check whether `gramResolvent_maps_to_domain` + `T_gramResolvent_eq` give a route, a check scheduled in s752 and still not run. *Assumed* to be the session's hardest remaining item.

2. **Then the `↔` form**, and only then a supersession claim against `constructSpectralPVM_domain_scalarMeasure_axiom`, with the `assert_uses_axiom_matching` control pair. *Checked* — the axiom quantifies over all of `D(T)`, so no supersession is honest until item 1 lands.

3. **Sweep the development for other two-names-one-object pairs.** The missing measure bridge had no symptom for eight sessions. A grep for definitions whose docstrings describe the same object ("the spectral measure of a state" appears on both `scalarPVMMeasureB` and `diagMeasure`) is cheap and would surface the next one before it blocks. *Derived* from this session's finding.

4. **Mischa — four open items**, unchanged and all decisions rather than work.
