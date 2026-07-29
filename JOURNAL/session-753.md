# Session 753 — √S is a symbol of B, and the density it induces is 1 − t²

**Date:** 2026-07-29 · **Regime:** PROOF · **Active pillar:** riemann
**Commits:** `d1d1f983c` · **Build:** clean (8653 jobs) · **Open sorrys:** 8, unchanged (charter build-queue work)

## Goal

Advance the energy identity along the route s752's retraction opened. That
retraction replaced a wrong referent ("needs the square root of an unbounded
inverse") with two right ones: (a) a monotone-convergence passage for an
unbounded symbol, (b) `D(T) = range(gramSqrt)`. Before either, one thing had to
be true that nobody had checked: that `√S` is reachable by the
measure-transformation law at all.

## What we proved

### `√S` is a symbol of `B`

```lean
theorem gramSqrt_eq_cfc_sqrt_one_sub_sq (hsa : T.IsSelfAdjoint) :
    gramSqrt T hsa
      = cfc (R := ℝ) (fun t => Real.sqrt (1 - t * t)) (boundedTransformClm T hsa)
```

`RMKSpectral.diagMeasure_integral_cfc` — the law `∫ g dμ_{f(B)x} = ∫ f²·g dμ_x`
— is stated for **symbols of `B`**, not for operators built some other way.
`gramSqrt` was defined as `CFC.sqrt (gramResolvent …)`, three constructions
away, so the law could not see it. This theorem closes that distance in four
adapters over Mathlib, every one first try:

| step | lemma | why it is legal |
|---|---|---|
| `0 ≤ I − B²` | s751 operator identity + `gramResolvent_nonneg` | the Gram operator is `R*R` |
| leave `NNReal` | `CFC.sqrt_eq_real_sqrt` | positivity |
| non-unital → unital | `cfcₙ_eq_cfc` | `√0 = 0` |
| split the composite | `cfc_comp` | both factors continuous on `σ(B)` |

### The density law

```lean
theorem diagMeasure_gramSqrt (x : H) (g : C_c(ℝ, ℝ)) :
    ∫ t, g t ∂(diagMeasure B (gramSqrt T hsa x))
      = ∫ t, (1 - t * t) * g t ∂(diagMeasure B x)
```

`dμ^B_{√S x} = (1 − t²)·dμ^B_x`. The subtlety is that `(√(1 − t²))² = 1 − t²`
only where the radicand is nonnegative — off `[−1,1]` Lean's `√` returns `0`
and the two symbols genuinely disagree. `μ^B_x` is carried by `σ(B) ⊆ [−1,1]`
(`diagMeasure_compl_spectrum` plus s751's
`abs_le_one_of_mem_spectrum_boundedTransform`), so the identification is a.e.
and the density is exactly `1 − t²`.

### The arithmetic, now visible end to end

For `x = √S y` — and `range(gramSqrt) ⊆ D(T)` is proved, so every such `x` is
in the domain:

```
∫ λ² dμ^T_x  =  ∫ φ(t)² dμ^B_x          (s752, change of variables)
             =  ∫ (1 − t²)·φ(t)² dμ^B_y  (s753, density law)
             =  ∫ t² dμ^B_y              (φ(t)² = t²/(1 − t²) cancels exactly)
             =  ‖By‖²  =  ‖T(√S y)‖²  =  ‖Tx‖²
```

**Every factor in that chain is proved.** The one step not yet legal is that
`φ²` is not a compactly-supported test symbol, so the density law does not
apply to it as stated. That is the remaining brick, and it is monotone
convergence — exactly what the s752 retraction predicted, and not a new
operator theory.

3 declarations, sorry-free, all under `assert_no_sorry`.

## What we advanced but didn't complete

**The energy identity itself.** Two named gaps remain, both unchanged from
s752's corrected pricing: the monotone-convergence passage for `φ²`, and
`D(T) = range(gramSqrt)` for the `↔` direction. The second was *not* attacked
this session — the first is the gateway and the second only matters once the
identity holds on the range.

**The legacy `pushforwardPVM` is still wrong, seven sessions running.**

## What worked

- **Naming the gateway before the goal.** The obvious target was the energy identity. The thing that had to be true first — that `√S` is a symbol of `B` — was invisible until I asked which hypothesis `diagMeasure_integral_cfc` actually takes. It takes `f : C(ℝ,ℝ)` and an operator of the form `f(B)`, and nothing in the repository had ever written `gramSqrt` that way.
- **Grepping Mathlib for four lemma names in a row and typing none of them from memory.** `CFC.sqrt_eq_real_sqrt`, `cfcₙ_eq_cfc`, `cfc_comp`, `cfc_id'` — the last found only after `cfc_id` failed, which is the one miss and it cost a single build.
- **Probing each adapter separately before assembling.** Four probes, each its own `example`, each its own build. When the assembly ran it was a `rw` chain over already-verified steps and it compiled first try.
- **Reading the a.e. subtlety off the definitions rather than discovering it in an error.** `Real.sqrt` of a negative is `0`, so `(√(1−t²))² ≠ 1−t²` off the window; I wrote the `filter_upwards` before the build rather than after a failed `simp`.
- **Letting `rfl` do the pointwise-multiplication step.** When `simp only [ContinuousMap.mul_apply, ContinuousMap.coe_mk]` made no progress in the real file (it had worked in the scratch), replacing it with a `have … := rfl` stating the pointwise value fixed it immediately and is more robust than any lemma-name guess.

## Proof patterns discovered

- **1. WHEN A LAW WON'T APPLY, CHECK WHETHER THE OBJECT IS IN THE LAW'S VOCABULARY BEFORE BLAMING THE LAW.** `diagMeasure_integral_cfc` looked inapplicable to `gramSqrt` for three sessions. It was not the law that was too weak — `gramSqrt` was simply never written as a symbol of `B`. The general move: read the law's hypotheses as a *vocabulary*, then ask whether your object can be re-expressed in it. That re-expression is often several adapters and no new mathematics.
- **2. A TOTAL FUNCTION'S DEGENERACY RECURS AT EVERY LEVEL, AND THE FIX IS THE SAME EVERY TIME.** `φ` degenerates off `(−1,1)`; `√` degenerates off `[0,∞)`. Both times the repair is: find the set the measure is carried by, show the symbols agree there, conclude a.e. Third instance in three sessions (s751 projections, s752 integrals, s753 symbols), and it is now cheap enough to write before the build rather than after.
- **3. PROBE EACH ADAPTER, ASSEMBLE ONCE.** A four-step Mathlib chain has four independent failure modes and one of them was a name (`cfc_id` vs `cfc_id'`). Four small `example`s localise the failure to one line; a single big proof reports it as one opaque rewrite failure somewhere in a chain.
- **4. `rfl` BEATS A SIMP-LEMMA GUESS FOR POINTWISE VALUES OF BUNDLED FUNCTIONS.** `((f * g) • h) t` unfolds definitionally. Stating the unfolded value as a `have … := rfl` is one line, needs no lemma name, and does not break when the ambient `open`s change — which is exactly what broke the `simp only` when the same code moved from scratch into a file with different scoped notation.

## Difficulty calibration

- `gramSqrt_eq_cfc_sqrt_one_sub_sq`: rated medium (an unknown number of Mathlib adapters), actually easy — reason: exactly four adapters, all of which exist and all of which fired with `fun_prop` discharging the continuity side conditions.
- `diagMeasure_gramSqrt`: rated medium, actually easy — reason: `diagMeasure_integral_cfc` does the work; the only content is the a.e. congruence, and `diagMeasure_compl_spectrum` was already there for it.
- `cfc_id` vs `cfc_id'`: rated trivial, actually trivial-but-wrong-first-time — reason: `cfc_mul` splits `t * t` into two `fun x => x` factors, and `cfc_id` is stated for `id`; the lambda form needs the primed name. One build.
- The energy identity: rated hard, actually still hard and the *reason held this time* — the s752 correction (monotone convergence, not unbounded calculus) survived contact with the next session, which is the first forward pricing of this arc to do so.

Shape prediction from iteration 2's emission — "expect a monotone-convergence
brick before the energy identity, not inside it" — **held**. Session count for
the two gateway bricks: predicted one, actual one.

## Literature

- **Mathlib**, `CFC.sqrt_eq_real_sqrt`, `cfcₙ_eq_cfc`, `cfc_comp`, `cfc_id'` — the four adapters. Worth recording that `CFC.sqrt` is defined as `cfcₙ NNReal.sqrt`, i.e. through the *non-unital* calculus over `ℝ≥0`, which is why reaching the unital real calculus takes two steps rather than none.
- **Schmüdgen, K.** (2012), *Unbounded Self-adjoint Operators on Hilbert Space*, GTM 265, §5.2 — the source for both the density law (as a statement about `(I+T²)^{-1/2}`) and for the remaining `D(T) = ran((I+T²)^{-1/2})`. [doi:10.1007/978-94-007-4753-1](https://doi.org/10.1007/978-94-007-4753-1)
- **Kaufman, R.** (1978) — the inversion whose reading s752 corrected. Today's `gramSqrt_eq_cfc_sqrt_one_sub_sq` is that correction made mechanical: the factor `(I − B²)^{-1/2}` is not merely bounded, it is a *continuous function of `B`*. [Sebestyén & Stochel, *On Kaufman's theorem*, JMAA 2013](https://www.sciencedirect.com/science/article/pii/S0022247X13009323)

## Formalization insights

**1. `CFC.sqrt` is not `cfc Real.sqrt`, and the gap is two lemmas wide.**
Mathlib defines `CFC.sqrt a = cfcₙ NNReal.sqrt a` — non-unital, over `ℝ≥0`.
Getting to `cfc Real.sqrt a` needs `sqrt_eq_real_sqrt` (positivity) then
`cfcₙ_eq_cfc` (`√0 = 0`). Neither is hard; both are invisible until you try to
apply a `cfc`-stated lemma to a `CFC.sqrt`-defined object.

**2. Scoped notation travels with `open`, and moving code between files can
break a `simp only` without changing a character of it.** `C_c(ℝ, ℝ)` needed
`open CompactlySupported CompactlySupportedContinuousMap`, which the target
file lacked. Adding it fixed the parse and simultaneously broke a `simp only`
that had worked in the scratch, because the new scope changed which coercion
`simp` saw. The lesson is not "avoid `open`" — it is that a proof verified in
one scope is verified in *that* scope.

**3. `filter_upwards [hae] with t ht` is the idiom for a.e. reasoning here, and
the `ae_iff` step needs the complement written in the exact shape the
null-set theorem uses.** `simpa [Set.compl_setOf] using hnull` bridged it.
Same class as s752's `{t | ¬ |t| < 1} = {t | 1 ≤ |t|}` and s751's
`‖t‖`-versus-`|t|`: three sessions, three set-shape mismatches, all one line.

**4. Second lemma-name miss of the arc's last three sessions, versus at least
one per session before that.** The habit that changed is grepping the pinned
tree before typing. The one that got through (`cfc_id`) was a case where the
name I typed *exists* and is simply about `id` rather than `fun x => x` — a
class grepping does not catch, and the same shape as s751's `‖t‖`/`|t|` miss.

## In plain language

To compute an average of an unbounded quantity, the construction squashes it
into a window, computes there, and un-squashes. Two sessions ago we showed the
un-squashing is invisible to averages. Yesterday we showed the broken part of
the window carries no weight.

Today's question was narrower and more mechanical: the compression factor
itself — the operator that does the squashing — was built by one recipe, and
the rule that says how it re-weights averages only speaks about things built
by a *different* recipe. Today proves the two recipes give the same object.
That sounds like bookkeeping, and it is, but it is the bookkeeping that lets
the rule be used at all.

And the payoff is visible: the re-weighting turns out to be exactly the
reciprocal of the awkward part of the quantity we want to average. They cancel.
What is left is an average we already know how to compute. The only thing still
missing is permission to run that cancellation on a quantity that grows without
bound — which is an ordinary limit argument, not new machinery.

*Confidence: 87.* The "two recipes, same object" framing is faithful. Where it
breaks: "re-weights averages" makes the density law sound like a change of
units, when it is really a statement about how a spectral measure transforms
under a function of the operator; and calling the last step "ordinary" is a
prediction, not a fact.

## How this connects to the mass gap

The mass-gap statement is about where a Hamiltonian's spectral measure can put
weight, and every quantitative version of it is an integral against `μ_x`. The
energy identity `‖Tx‖² = ∫ λ² dμ_x` is the bridge between the operator-norm
side of such statements and the measure side. Today put every factor of that
bridge in place except a limit.

There is also a smaller connection worth noting. The density `1 − t²` vanishes
exactly at the two endpoints that s751 spent a session on. The junk set, the
non-eigenvalue property, and the density all meet at `±1`, and each of the
three explains why the others are harmless there.

## Sorry status changes

None. Open 8, done 682, unchanged. Charter build-queue construction; the
Stage-2 arc is sorry-neutral by design.

3 new declarations, all sorry-free, all guarded by `assert_no_sorry`.

## Session audit

- **Build:** clean, full `lake build`, 8653 jobs, all linting passed. Two build errors this session, both mechanical (`cfc_id` name, and a `simp only` broken by a scope change).
- **Statement verification:** ran on the target. No defect found this time — the statement was correct as carried, which is worth recording after two sessions where it was not.
- **Forward pricing:** s752's corrected referent **held** — the remaining step is monotone convergence, as predicted. First forward pricing of this arc to survive contact with the next session.
- **Effort protocol:** N/A — no attackable sorry touched. All six FATIGUED walls left alone.
- **Autonomy:** no level-3 or level-4 actions.
- **Emissions:** 4 events this iteration, all with plain-language glosses and confidence ratings.
- **Open for Mischa, unchanged:** `prop-2026-07-27-002`'s `vacuous == 0` criterion; the s749 Level-4 violation (reflog `b2d63e94e`); s750's cold-path question; `prop-2026-07-29-003`.

## What should happen next

1. **The monotone-convergence passage.** Extend `diagMeasure_gramSqrt` (and `diagMeasure_integral_cfc` behind it) from `C_c` test symbols to the unbounded `φ(t)² = t²/(1 − t²)`, via truncations `φ_n = min(φ², n)` and `MeasureTheory.lintegral_iSup` / monotone convergence. *Derived* — the bounded case is proved and the truncations are elementary. Shape-only, no LOC figure; and per s752's own calibration note, expect it to touch more files than the argument suggests.

2. **Then the energy identity on `range(gramSqrt)`**, stated honestly at that scope, with the `↔` left open. Every other factor is proved; see the four-line chain above.

3. **Then `D(T) = range(gramSqrt)`** for the `↔`. *Assumed* to be the harder of the two. Before building: check whether `gramResolvent_maps_to_domain` + `T_gramResolvent_eq` already give a route — that check was scheduled in s752 and has not been run.

4. **Mischa — four open items**, unchanged and all decisions rather than work.
