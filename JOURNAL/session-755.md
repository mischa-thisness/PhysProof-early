# Session 755 — range √S = D(T), and the third "we lack X" instinct to be wrong

**Date:** 2026-07-29 · **Regime:** PROOF · **Active pillar:** riemann
**Commits:** `571dacc2a` · **Build:** clean (8653 jobs) · **Open sorrys:** 8, unchanged

## Goal

The open half. s754 proved the energy identity on `range gramSqrt` and wrote,
in three places, that the range was not known to exhaust `D(T)`. Closing that
was the only thing between the theorem and the axiom it heads for.

Also, finally: run the route check s752 scheduled and s753 and s754 both
deferred — *as an attempt rather than an assertion*, which is what
`pexp-752-01` commits me to.

## What we proved

### `D(T) ⊆ range √S`, without an unbounded functional calculus

The obvious witness for `x ∈ D(T)` is `y = (I+T²)^{1/2} x`, and that operator
does not exist in this repository. That is where I nearly stopped — and it is
exactly the shape of claim `pexp-752-01` says to attempt before publishing.

So I wrote the symbol instead. The missing operator is
`C = (I+T²)^{1/2}(T − i)⁻¹`, whose `T`-symbol is `√(1+λ²)/(λ − i)`. **Its
modulus is 1 everywhere.** An operator with a unimodular symbol is an
isometry, and an isometry has no business needing an unbounded calculus. That
was the tell.

Chasing it down:

```lean
theorem resolventAtI_eq_boundedTransform_gramSqrt (hsa : T.IsSelfAdjoint) (w : H) :
    resolventAtI T hsa w
      = boundedTransformClm T hsa (gramSqrt T hsa w) + Complex.I • gramResolvent T hsa w
```

**The resolvent factors through bounded operators.** The proof is two steps:
`B(√S w)` is, by unfolding `boundedTransformClm` and `√S² = S`, literally
`T(S w)`; and `T_gramResolvent_eq` evaluates that as `R(i)w − i·S w`. Both
were already in the file. Nobody had put them next to each other.

Then `√S` commutes with `B` for free — s753's
`gramSqrt_eq_cfc_sqrt_one_sub_sq` says `√S` is a symbol of `B`, and Mathlib's
`Commute.cfc_real` says a calculus of `B` commutes with `B`. So the
factorisation rearranges:

```
x = R(i) w = B(√S w) + i·S w = √S(B w) + i·√S(√S w) = √S (B w + i·√S w)
```

with `w = (T − i)x`. The witness is a single bounded vector.

```lean
theorem range_gramSqrt_eq_domain (hsa : T.IsSelfAdjoint) :
    Set.range (gramSqrt T hsa) = (T.domain : Set H)
```

Schmüdgen §5.2, both inclusions, bounded operators only.

### The energy identity, at full domain scope

```lean
theorem energy_identity (x : T.domain) :
    ∫ lam, lam ^ 2 ∂(BorelPVM.scalarPVMMeasureB
        (spectralBorelPVMUnbounded T hsa) (↑x : H)) = ‖T.toFun x‖ ^ 2
```

s754's caveat retires. The identity now holds for **every** element of `D(T)`,
and the module narrative says so instead of the disclaimer it carried
yesterday.

7 declarations, sorry-free, all under `assert_no_sorry`.

## What we advanced but didn't complete

**Supersession is still NOT claimed, and the reason is a Lean fact rather than
a mathematical one.** The `↔` form needs `x ∉ D(T) → ∫ λ² dμ_x = ∞`. But
`μ^T_x` is a *finite* measure for every `x`, and Lean's Bochner integral
returns `0` on a non-integrable integrand — so the Bochner statement of that
direction is not merely unproved, it is the wrong statement. The honest
version lives in the `lintegral` form. Written into the module narrative
rather than papered over.

**The legacy `pushforwardPVM` is still wrong, nine sessions running.**

## What worked

- **Writing the symbol instead of concluding the operator was missing.** `√(1+λ²)/(λ − i)` has modulus 1. That one line said "isometry", isometry said "lives in the bounded algebra", and the bounded algebra said "you already have the pieces". The whole session turns on a computation that took a minute and was not in any plan.
- **Attempting before asserting, exactly as `pexp-752-01` requires.** I wrote the statement with a `sorry` and two supporting probes first. Probe B — that `D(T)` is exactly `range R(i)` — is what reframed the goal from "invert `√S`" to "factor `R(i)`", and that reframing is the proof.
- **Two facts that had never been adjacent.** `boundedTransformClm_apply` and `T_gramResolvent_eq` have coexisted for hundreds of sessions. Composing them gives `B∘√S = T∘S` in three lines. The finding is not new mathematics; it is that nobody had written the composition.
- **s753's CFC characterisation paying an unanticipated dividend.** It was proved to reach the measure-transformation law. Today it supplied the commutation `√S·B = B·√S` in one line via `Commute.cfc_real`. A theorem that says "this object is a symbol of that one" keeps paying, because every symbol lemma in Mathlib becomes applicable.
- **Refusing the easy version of the `↔`.** The Bochner form of the converse would have compiled and looked like a completion. It is the wrong statement, and saying so costs one paragraph.

## Proof patterns discovered

- **1. A UNIMODULAR SYMBOL MEANS THE OPERATOR IS IN THE BOUNDED ALGEBRA, EVEN WHEN ITS FORMULA IS A QUOTIENT OF UNBOUNDED THINGS.** `(I+T²)^{1/2}(T − i)⁻¹` reads as unbounded-over-unbounded. Its symbol has modulus 1. When a formula's *shape* suggests unboundedness, compute the symbol before believing the shape — this is the third time this arc that the shape lied.
- **2. WHEN YOU CANNOT INVERT A MAP ONTO A TARGET, LOOK FOR A SURJECTION ONTO THAT TARGET AND FACTOR IT INSTEAD.** "Show `D(T) ⊆ range √S`" invited inverting `√S`. `R(i)` is already onto `D(T)`, so it sufficed to factor `R(i)` through `√S` — and factoring a map you have is much easier than inverting one you do not.
- **3. TWO LEMMAS THAT HAVE NEVER APPEARED IN THE SAME PROOF ARE A CANDIDATE COMPOSITION.** `B∘√S = T∘S` is a three-line consequence of two long-standing lemmas. The reason it did not exist is that no previous proof needed both. Same class as s754's missing measure bridge — the repository's gaps are between things, not in them.
- **4. A CHARACTERISATION THEOREM ("X IS A Y") IMPORTS EVERY LEMMA ABOUT Ys.** s753 proved `√S` is a symbol of `B` to reach one measure law. Today that same theorem supplied a commutation from a Mathlib lemma about calculi. Characterisations are worth proving beyond the use that motivates them.

## Difficulty calibration

- `D(T) ⊆ range gramSqrt`: rated hard and multi-session (s754's "assumed to be the hardest remaining item"), actually easy — reason: the unbounded witness is a red herring; `R(i)` is already onto the domain and factors through bounded operators, so no new construction was needed at all.
- `resolventAtI_eq_boundedTransform_gramSqrt`: rated unknown, actually trivial — reason: two existing lemmas composed, three lines.
- `commute_gramSqrt_boundedTransformClm`: rated medium, actually trivial — reason: s753's characterisation plus Mathlib's `Commute.cfc_real`, one line.
- `energy_identity` at full scope: rated medium, actually trivial — reason: once the range equals the domain, it is `obtain` plus `Subtype.ext` plus the s754 theorem.

The estimate that failed was mine from **yesterday's journal**, which called
item 1 "assumed to be the harder of the two" and scheduled it as a
multi-session build. It took under an hour. Third consecutive session where a
forward pricing about *tooling* was wrong while the pricing of the
*mathematics* held.

## Literature

- **Schmüdgen, K.** (2012), *Unbounded Self-adjoint Operators on Hilbert Space*, GTM 265, §5.2 — `D(T) = ran((I+T²)^{-1/2})`, the statement closed today. The textbook proof goes through the unbounded `(I+T²)^{1/2}`; the proof here does not, because it factors the resolvent instead of inverting the square root. [doi:10.1007/978-94-007-4753-1](https://doi.org/10.1007/978-94-007-4753-1)
- **Kaufman, R.** (1978) — the bounded-transform inversion whose reading s752 corrected, s753 made mechanical, and s755 now completes: every operator in `T = B(I − B²)^{-1/2}` is bounded, and the domain of the composite is exactly the range of the right factor. [Sebestyén & Stochel, JMAA 2013](https://www.sciencedirect.com/science/article/pii/S0022247X13009323)
- **Mathlib**, `Commute.cfc_real` — a continuous functional calculus of `a` commutes with `a`, with no self-adjointness hypothesis needed over `ℝ` because of the junk-value convention.

## Formalization insights

**1. `Commute.cfc_real` needs `.eq` to become a rewritable equation.**
`Commute x y` is `x * y = y * x` wrapped; `(Commute.cfc_real (Commute.refl B) f).eq`
is the equation. The `Commute` API is the right level to search at — the
`_real` variant exists precisely so you do not have to supply `IsSelfAdjoint`.

**2. `congr_fun (congr_arg DFunLike.coe h) w` then `simpa [ContinuousLinearMap.mul_apply]`
is the idiom for turning an operator identity into a pointwise one.** Used
three times today. Worth having as a reflex, because operator-level lemmas are
what the algebra produces and pointwise facts are what the assembly needs.

**3. Lean's Bochner integral returns `0` on a non-integrable integrand, which
makes one direction of an `↔` a trap.** `x ∉ D(T) → ∫ λ² dμ_x = ∞` cannot be
stated in Bochner form at all — the integral is a real number and the measure
is finite. The honest form is `lintegral`. A completion that ignored this
would have compiled and been wrong.

**4. Zero lemma-name misses again, second time in three sessions.** The two
names I needed (`Commute.cfc_real`, `resolventAtI_left_inverse`) were both
found by grep before typing. The habit is holding.

## In plain language

Yesterday's result computed the total energy of a state, but only for states
reachable by a particular construction. The question left open was whether
every state the operator can act on is reachable that way.

It is, and the argument is a small piece of misdirection resolved. The natural
way to show it would be to undo the construction — to invert it — and undoing
it appears to need a tool nobody has built. But there is a *different*
construction that reaches every such state, already in the project: the
resolvent. So instead of inverting one map, you take the other apart and put
it back together in a different order. Both pieces turn out to be things
already on the shelf.

The tell was arithmetic. The tool that looked unbuildable has a "gain" of
exactly 1 at every frequency — it distorts nothing, it only rotates. Anything
that only rotates is a well-behaved bounded object, whatever its formula looks
like. Writing that down took a minute and replaced a plan for several
sessions.

*Confidence: 88.* The rotation metaphor is faithful — a unimodular symbol is
literally a phase. Where it breaks: "frequency" is standing in for a point of
the spectrum, and "reachable by a construction" hides that the construction is
a specific bounded operator with a specific range, not a general procedure.

## How this connects to the mass gap

The energy identity is the bridge from operator-norm statements to
spectral-measure statements, and it now spans the whole domain rather than a
subspace of it. A mass-gap argument quantifies over all states the Hamiltonian
acts on; until today, a version phrased through this lift would have quantified
over less, and the gap between "all of `D(H)`" and "a dense subspace of
`D(H)`" is exactly the kind of quiet weakening the project's honest-count
detectors exist to surface.

## Sorry status changes

None. Open 8, done 682. Charter build-queue construction; the Stage-2 arc has
been sorry-neutral by design throughout.

7 new declarations, all sorry-free, all guarded by `assert_no_sorry`.

## Session audit

- **Build:** clean, full `lake build`, 8653 jobs, all linting passed. Zero build errors this session.
- **`pexp-752-01` honoured.** The claim "the repository lacks `(I+T²)^{1/2}`" was attempted before being published — and the attempt is what found the route that made it unnecessary. This is the experiment's first live test and it paid immediately.
- **Statement verification:** ran. No defect in the target statement; the defect was in my own plan for it.
- **Scope honesty:** supersession of `constructSpectralPVM_domain_scalarMeasure_axiom` explicitly NOT claimed, with the Bochner-versus-`lintegral` reason recorded in the module narrative.
- **Effort protocol:** N/A — no attackable sorry touched. All six FATIGUED walls left alone.
- **Autonomy:** no level-3 or level-4 actions.
- **Emissions:** 3 events, all with plain-language glosses and confidence ratings.
- **Open for Mischa, unchanged:** `prop-2026-07-27-002`'s `vacuous == 0` criterion; the s749 Level-4 violation (reflog `b2d63e94e`); s750's cold-path question; `prop-2026-07-29-003`.

## What should happen next

1. **The `lintegral` form of the converse**, `x ∉ D(T) → ∫⁻ λ² dμ_x = ∞`, which is the only thing left before supersession can be claimed honestly. *Derived* — `range_gramSqrt_eq_domain` gives the contrapositive shape, and the measure machinery is all in place. Shape-only, no LOC figure.

2. **Then the supersession claim** against `constructSpectralPVM_domain_scalarMeasure_axiom`, with the `assert_uses_axiom_matching` control pair — the discipline s746 established and s739 withheld for seven sessions. *Checked* — no supersession is honest until item 1 lands.

3. **The two-names-one-object sweep**, still not run. It is `pexp-754-02`'s own falsifier and was scheduled last session. *Derived* — a grep over definition docstrings for repeated descriptions is cheap, and it has already paid once without being looked for.

4. **Mischa — four open items**, unchanged and all decisions rather than work.
