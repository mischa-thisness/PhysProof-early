# Session 902 — 2026-08-31

## Goal

Continue road-001 (retire the two kernel-refuted PVM axioms). The session
opened with a failing build — `assert_axiom_carriers_confined` had caught a new
unacknowledged carrier from the previous hour's work — and ended with the
bounded Borel functional calculus constructed, honest, and provably in
possession of the property the old definition provably lacks.

Five commits, 39 new pure-kernel declarations, road-001 4/9 → 5/11.

## What we proved

### `integralBounded_not_indicatorCalculus` — the law nobody had written down

The defining property of an integral against a projection-valued measure is the
**indicator law**, `∫ 1_S dE = E(S)`. It is what makes the construction a
functional calculus rather than an arbitrary limit, and it appeared nowhere in
the module. Named now as `IndicatorCalculusProperty`, a `def : Prop` in the s888
idiom — no proof, no `sorry`, nothing counted — so that the reconstruction has a
target and the refutation has something to refute.

`integralBounded` fails it, at the Dirac PVM on `1/3` with `S = {1/3}`. Not
"unproved" and not "undetermined": there the approximations converge, so
`integralBounded` is genuinely *defined*, and it equals `0` while `E {1/3}` is
the identity.

The theorem is a **carrier on purpose** — its statement names `integralBounded`,
whose definition carries `weighted_stepFun_L2_convergence` — and
`assert_axiom_carriers_confined` was right to fail the build until it was
declared. Acknowledged under the s804 discipline, which is not just "list it":
since `False` is already derivable in this neighbourhood, a contaminated
refutation is worthless without an axiom-free core. This one has two:

- `stepApprox_limit_ne_pvm_on_atom` (pure kernel) — the approximations of
  `1_{1/3}` are identically zero, because no dyadic grid point is ever `1/3`, so
  they converge, to `0`, while `E {1/3}` is the identity.
- `stepApprox_tendsto_atom_of_continuous` (pure kernel) — the **positive
  control**: the same sampler gets the same atom exactly right for *continuous*
  symbols.

The pair is why the measure-theoretic route is a route rather than a preference.
The sampler is not broken; it is blind to a null set, which is invisible to a
continuous symbol and fatal to a measurable one.

### The sibling file already had the replacement

Three sessions had priced road-001 U3a as a construction that does not exist.
s900 refuted the convergence `integralBounded` binds; s901 found that the
primitive it should migrate to (`pvmIntegralOp`) was already pure kernel; s902's
first hour proved that *no* grid-sampling rule can work, because a cell statistic
cannot see a single point and the calculus must.

Then I opened `SpectralMeasure.lean`, one module up.

It already carried the entire measure-theoretic apparatus: `scalarPVMMeasure`
(the positive diagonal measure `μ_v`), `offDiagComplexMeasure` (`μ_{x,y}` as a
literal `ComplexMeasure`), `offDiagIntegral` (the polarised integral), the
keystone `offDiagIntegral_indicator` certifying that the polarisation genuinely
*is* `∫ · dμ_{x,y}`, sesquilinearity **at indicators**, and integrability of
every bounded measurable symbol. Measured with `#print axioms`: all pure kernel,
none of it touching either refuted axiom.

Its own section header names the single missing theorem — "the genuinely hard
analytic step", "the named next brick" — and proposes two routes, Jordan–von
Neumann or simple-function density. Both are harder than the one that works.

### `scalarPVMMeasure_hexagon` — signed rearrangement

The obstruction is real. `v ↦ ∫ f dμ_v` is *quadratic*, so its polarisation is
not visibly additive, and Mathlib integrates only against **positive** measures:
`∫ f dμ − ∫ f dν` is not an integral against anything.

The way through is to rearrange until nothing is subtracted:

```
μ_{a+b+c} + μ_{a−c} + μ_{b−c} = μ_{a+b−c} + μ_{a+c} + μ_{b+c}
```

Six terms, all positive, both sides sums of measures. `Measure.ext` compares
them; `integral_add_measure` splits them; the signed polarisation identity falls
out afterwards in `ℂ`, where subtraction is free. No density argument, no
Jordan–von Neumann polarisation theorem, no approximation anywhere.

The set-level content, `norm_sq_polarization_add`, is two applications of
`norm_add_sq`/`norm_sub_sq` plus additivity of the inner product — it says
exactly that `Re ⟪p,q⟫` is additive in `p`. Which is why **one** identity serves
**both** slots: the right slot is the same lemma read through the evenness
`μ_{−v} = μ_v`.

Cross-checked: `offDiagIntegral_add_right_indicator_agrees` shows the new
additivity agrees at indicators with the older indicator-only proof, which goes
through the keystone and `inner_add_right` and shares no lemma with the hexagon
below `scalarPVMMeasure_polarization`. Two independent routes, one value.

### `ℝ`-homogeneity — the only limit in the whole lift

`norm_offDiagIntegral_le` is **quadratic**, `C(‖x‖² + ‖y‖²)`, so it does not
vanish as `y → 0` and cannot give continuity by itself. Additivity supplies the
missing factor: evaluate at `n·y`, which is still inside the unit ball when
`‖y‖ ≤ 1/n`, and divide by `n`. That is
`norm_offDiagIntegral_le_of_norm_le_inv`, and it is the only limit taken anywhere
in the general-symbol lift. After it, `continuous_of_continuousAt_zero` and
`AddMonoidHom.toRealLinearMap` are mechanical, `i`-homogeneity was already free,
and `c = c.re + c.im·i` assembles the two.

Both slots by the same argument run twice, because the bound is symmetric in
`‖x‖` and `‖y‖`. The asymmetry — antilinear left, linear right — enters at
exactly one place, the sign in `offDiagIntegral_I_smul_left`, and it enters
*before* any analysis: a rearrangement of four shifted states, not a limit.

The quadratic bound was the honest thing to state first for a reason: the
sesquilinear `2C‖x‖‖y‖` is derived **from** it by the rescaling
`y ↦ (‖x‖/‖y‖)·y`, which is only available once homogeneity exists. Stating the
weaker true thing first was the correct order of the argument, not caution.

### `pvmBorelOp` — the calculus, constructed

With the form known bounded sesquilinear, the operator is a Riesz representation
away. `InnerProductSpace.continuousLinearMapOfBilin` takes a bundled
`H →L⋆[ℂ] H →L[ℂ] ℂ` to `B♯` with `⟪B♯ x, y⟫ = B x y`; the adjoint moves it into
the slot the functional calculus wants:

```
⟪x, (∫ f dE) y⟫ = ∫ f dμ_{x,y}          inner_pvmBorelOp
∫ 1_S dE = E(S)  for every measurable S  pvmBorelOp_indicator
‖∫ f dE‖ ≤ 2C                            norm_pvmBorelOp_le
```

The indicator law holds **by construction**, because the form was built to agree
with `⟨x, E(S) y⟩` on indicators in the first place — which is what the keystone
an earlier session left in place already said.

### The pair

```
integralBounded_not_indicatorCalculus : ¬ IndicatorCalculusProperty (diracPVM (1/3)) integralBounded
pvmBorelOpB_isIndicatorCalculus       : ∀ E, IndicatorCalculusProperty E pvmBorelOpB
```

Same predicate, same signature — which is why `pvmBorelOpB` exists at all:
`pvmBorelOp` takes its bound as a named constant, `integralBounded` as an
existential, and a comparison across two signatures is not a comparison.

And at the point that decided it, concretely: `pvmBorelOpB_atomWitness_apply`
reads `1` where `stepApprox_limit_ne_pvm_on_atom` reads `0`. Same PVM, same
symbol `1_{1/3}`, same vector, both kernel-checked.

### `offDiagIntegral_self` — the diagonal is the Born rule

```
∫ f dμ_{x,x} = ∫ f dμ_x
```

The polarisation collapses: `x + x = 2x` contributes `‖2‖² = 4` times the
diagonal integral, `x − x = 0` contributes nothing, and the two imaginary states
`(1 ∓ i)x` have **equal** measures — `‖1 − i‖ = ‖1 + i‖`, by conjugation — so
the imaginary block cancels identically **without either value being computed**.
I did not need to know that both are `√2`; I needed to know they are the same
number.

This is what makes the constructed calculus a physical object rather than a
formal one. `⟪x, (∫ f dE) x⟫` is the expected value of `f` against `μ_x`, the
Born-rule probability measure — which is what `scalarPVMMeasure`'s docstring has
promised the measure means since it was written. The promise is now a theorem.

From it, in two lines each: unitality, additivity and homogeneity in the symbol,
`(∫ f dE)* = ∫ conj(f) dE`, self-adjointness for real symbols, and positivity for
nonnegative ones. The last two are what the spectral consumers actually cite.

## What we advanced but didn't complete

- **`ℝ`-homogeneity was owed for one commit and then paid.** The commit that
  landed the additive skeleton named it as not-landed rather than rounding up;
  the next commit landed it. That is the intended rhythm.
- **Multiplicativity**, `∫ fg dE = (∫ f dE)(∫ g dE)`, is the one `*`-algebra law
  still owed. It needs a genuinely different argument — the product of two
  polarised integrals is not a polarised integral — and no consumer on the
  current road requires it. Named in the section docstring, not assumed.
- **`U3a-2-continuous-bridge`** (new, open): show `pvmBorelOp` agrees with the
  axiom-free `integralBoundedContinuous` on bounded continuous `f`, so the s498
  ST-A6 consumers are not silently forked into two objects with one name. The
  work is the `stepApprox → Bochner` link at the level of the scalar measures.
- **`U3b`/`U4`**: no consumer was migrated. 76 + 41 + 1 call sites and the
  predicate swap remain.

## What worked / what didn't

**Worked.**

- *Grep the sibling module before pricing a construction.* Four sessions of this
  arc corrected the map; only the last needed to look sideways.
- *Rearrange until every sign is `+`.* The single technique behind the whole
  lift. Mathlib's positivity requirement is not an obstacle to be worked around
  but a hint about which identity to write down.
- *State the weaker true bound first.* The quadratic bound is what the
  continuity argument consumes; the sesquilinear one is derived from it. Reaching
  for the strong form first would have blocked the argument that produces it.
- *Both-sides evidence.* A refutation and a construction against the **same**
  predicate in the **same** signature. Adjacent theorems are not a comparison.
- *Negative controls on the guards.* `assert_pure_kernel` and `assert_not_axiom`
  were checked to FAIL on `integralBounded`, a known carrier, before being
  trusted on the new block. They then bit for real mid-session: a failed rewrite
  left a `sorry` in `pvmBorelOpB_atomWitness_apply` and the guard named it before
  the build finished.

**Didn't.**

- `positivity` cannot see `0 ≤ C` from `∀ t, ‖f t‖ ≤ C`; it needs the derived
  `hC` in scope. Cost two build cycles.
- `rw` ordering on overlapping vector identities: rewriting
  `x − −(i y₁)` before `x − −(i y₁) − −(i y₂)` destroys the longer pattern.
  Rewrite the compound term first.
- `simp` "made no progress" on `r • z = ↑r * z` for `r : ℝ`, `z : ℂ`;
  `Complex.coe_smul` (an `rfl` lemma) then `smul_eq_mul` does it.
- `(starRingEnd ℂ) 4 = 4` is not `norm_num`'s business; `simp [Complex.ext_iff]`.

## Proof patterns discovered

**Pattern: unsign the identity, then integrate.** When a linear-algebra identity
must pass through an integral that only accepts positive measures, move every
negative term to the other side. `A − B = C − D` is unusable; `A + D = C + B` is
`Measure.ext` plus `integral_add_measure`. The signed statement can always be
recovered afterwards in a ring where subtraction is free.

**Pattern: additivity upgrades a constant bound into a vanishing one.** A bound
`‖Φ(w)‖ ≤ M(x) + ‖w‖²` never vanishes as `w → 0`. If `Φ` is additive, evaluate
at `n·w` and divide: `‖Φ(w)‖ ≤ (M(x) + 1)/n` whenever `‖w‖ ≤ 1/n`. This is the
classical "additive + locally bounded ⟹ continuous" argument, and it is the
cheapest way to buy `ℝ`-homogeneity from `ℚ`-homogeneity.

**Pattern: equal is cheaper than known.** `offDiagIntegral_self` needed
`‖1 − i‖ = ‖1 + i‖`, not `‖1 ± i‖ = √2`. Conjugation gives the equality in one
line; computing the value takes a `normSq` detour and a name that had moved.
Look for the cancellation before the evaluation.

## Difficulty calibration

Predicted before starting: the general-symbol lift was described in-file as "the
genuinely hard analytic step", and I expected a multi-session Jordan–von Neumann
development. Actual: the hexagon identity is four lines and the whole additive
skeleton landed in one sitting. **Over-estimated by roughly an order of
magnitude**, and the reason is instructive — the difficulty estimate in the
docstring was accurate about *its* two routes and silent about a third.

The homogeneity half calibrated correctly (one non-trivial argument, several
mechanical steps). The Riesz step calibrated *under* — I expected to hand-roll
the representation and Mathlib had `continuousLinearMapOfBilin` sitting there.

## Literature

- M. Reed and B. Simon, *Methods of Modern Mathematical Physics I: Functional
  Analysis*, §VII.2 — the polarisation construction of `∫ f dE` from the four
  positive measures `μ_{x±y}`, `μ_{x±iy}`; the route this module follows.
- W. Rudin, *Functional Analysis*, Thm 12.21 — the alternative construction, by
  uniform approximation with simple functions built from a partition of the
  **range** of `f`. This is the diagnosis behind the whole arc: `stepApprox`
  partitions the **domain**, and under a range partition `1_{1/3}` is already
  simple, so the atom counterexample never arises.
- P. Jordan and J. von Neumann, *On inner products in linear metric spaces*,
  Ann. of Math. 36 (1935) — the parallelogram-law route the module header
  proposed; not needed here, and the section says why.
- F. Riesz, *Sur une espèce de géométrie analytique des systèmes de fonctions
  sommables*, C. R. Acad. Sci. Paris 144 (1907) — the representation theorem the
  final step is.

## Formalization insights

**A `def : Prop` names the thing a construction is supposed to do.** The
indicator law had never been written down in this module, which is why
`integralBounded` could be wrong for four hundred sessions without any gate
noticing: nothing in the build compares a construction to its purpose. Writing
the purpose down as a proposition — with no proof attached — costs nothing, is
counted nowhere, and turns "is this right?" into a decidable question.

**Statement-level contamination cuts both ways.** Earlier this arc, the
`_unconditional` convention was found blind to a refuted axiom arriving through a
hypothesis *type*. Here the same mechanism is benign and unavoidable: a theorem
*about* `integralBounded` must name it. The distinction is whether the
declaration ships an axiom-free core carrying the mathematical content. The gate
cannot tell those apart; a human must, and the s804 comment block is where that
judgement is recorded.

**Mathlib's positivity requirement is a design hint.** "Bochner integration is
defined against positive measures only" reads as a limitation. It is really a
constraint that forces you to find the unsigned form of your identity — which,
in this case, was shorter and more symmetric than the signed one and served both
slots at once.

## In plain language

Imagine you want to measure a quantity — say the average brightness of a scene —
using a device that reports how much light falls in each of a grid of little
squares. Refine the grid and you learn more. That is what the old construction
did: it chopped up the *domain* into finer and finer intervals and asked the
projection-valued measure how much lived in each.

Now suppose the scene contains a single infinitely thin bright line. No square
ever lands exactly on it, so every reading is zero, and refining the grid does
not help: the readings converge, beautifully, to the wrong answer. That is
`stepApprox_limit_ne_pvm_on_atom` — the old construction is not undetermined at
that point, it is confidently wrong.

The fix is not a finer grid. It is to sort by *brightness* instead of by
*position*: group together everywhere the scene has a given value, and add up how
much area each value occupies. The thin bright line now forms a group of its own,
and gets counted. That is what building the calculus from the measures
`μ_{x,y}` — "how much of the state lives in this set" — does instead.

Getting there needed one trick worth naming. The machinery will happily add up
positive quantities but refuses to subtract, and the natural formula has minus
signs in it. So you move everything to the side where it is positive: instead of
proving `A − B = C − D`, prove `A + D = C + B`. Same content, and now the
machinery will do it. (**Confidence 88.** The analogy is faithful about
domain-vs-range partitioning and about the sign trick. Where it leaks: "brightness"
suggests the symbol is what gets partitioned, whereas the measure-theoretic route
does not partition anything at all — it integrates against a measure directly.
The grid picture is the thing being *replaced*, so using it to explain the
replacement understates how different the new object is.)

## How this connects to the mass gap

Two of the six headline warrant-empty carriers on the Clay-road spine —
`stones_theorem_forward` and `spectralGenerator_extends` — integrate **real**
symbols against a PVM, and their honest warrants have been blocked on
`integralBounded` since s801. `pvmBorelOp_isSelfAdjoint` and
`inner_pvmBorelOp_self_nonneg` are exactly the two properties those consumers
cite, and both now exist axiom-free.

The mass-gap statements themselves are inequalities of the positivity shape:
`0 ≤ Re ⟪x, (∫ g dE) x⟫` for a nonnegative symbol `g` supported off the gap.
Because `offDiagIntegral_self` makes the diagonal an honest integral against a
positive measure, that inequality is now `integral_nonneg` and nothing more —
where before it was `integral_nonneg` plus a refuted axiom.

Nothing is migrated yet. What changed is that the destination exists.

## What should happen next

1. **`U3a-2-continuous-bridge`** — `pvmBorelOp = integralBoundedContinuous` on
   bounded continuous symbols. The `stepApprox → Bochner` link at the level of
   the scalar measures: `⟪x, stepApprox_n y⟫ = ∫ s_n dμ_{x,y}`, then `s_n → f`
   with dominated convergence against the finite `μ_v`. Only expected to hold for
   continuous `f`, which the two s902 atom theorems already delimit from both
   sides.
2. **`U3b`** — point the five `integralBounded`-core headline carriers at
   `pvmBorelOp`. Member-level measure first, per the s826 discipline.
3. **`U4`** — the predicate migration. Still the mechanism that reaches the
   hypothesis-type carriers; unchanged by this session.
4. **Multiplicativity**, if and only if a consumer asks for it.

## Open questions

- Is `2C` improvable to `C` by this route, or does the polarisation genuinely
  cost a factor of two? The sharp constant is `‖f‖_∞`; the rescaling argument
  yields `2‖f‖_∞`, and I do not know whether that is an artefact.
- Does `pvmBorelOp` agree with `integralBounded` on the symbols the Yang-Mills
  road actually integrates? The refutation was about the *method*; it says
  nothing about values already produced. A spot-check would be reassuring and is
  not currently anywhere.
- The range-partition construction (Rudin 12.21) would give multiplicativity
  almost for free. Is it worth building as a *second* route, or is the
  measure-theoretic one enough?

## Sorry status changes

None. No `sorry` was added or discharged; every declaration this session is
complete. One `sorry` appeared transiently, from a failed `rw`, and was caught by
`assert_pure_kernel` before the build finished.

## Session audit (22 dimensions)

- **Honesty**: three things were named as not-done rather than rounded up —
  `ℝ`-homogeneity (paid one commit later), multiplicativity, and the two unmet
  verify clauses of `U3a-replace-def`.
- **Non-degeneracy**: the new construction is checked against the *same*
  predicate the old one fails, in the *same* signature, plus a concrete
  point-value contrast.
- **Guards**: 39 `assert_pure_kernel`, 11 `assert_not_axiom` across both refuted
  axioms, negative-controlled against a known carrier.
- **Goalpost integrity**: `U3a-replace-def` was **split**, not re-worded. The new
  unit's verify is stricter than the clause it replaces.

## Files modified

- `PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean` — four new
  sections (37 declarations): the hexagon and the additive skeleton; homogeneity
  and the completed sesquilinear form; the Riesz construction of `pvmBorelOp`;
  the calculus API.
- `PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean` —
  `IndicatorCalculusProperty`, `integralBounded_not_indicatorCalculus`,
  `pvmBorelOpB_isIndicatorCalculus`, `pvmBorelOpB_atomWitness_apply`, and 11
  `assert_not_axiom` pins.
- `PhysProof.lean` — one acknowledged carrier, with the s804-style note.
- `.roads.json` — `U3a-1-construction` (landed), `U3a-2-continuous-bridge`
  (open); road-001 4/9 → 5/11.
- `heartbeats.md` — 647.

## Activity log highlights

30 dashboard events across six batches: the naming of the indicator law, its
refutation, the carrier-discipline decision, the sibling-file discovery, the
hexagon, both additivity theorems, homogeneity in both slots, the construction,
the indicator law proved, the pair, the concrete contrast, the guard firing, and
the road split.


---

## Addendum — the second half of the session

The journal above was written after the calculus was constructed. What followed
was six more commits, and the shape of the arc changed enough to be worth
recording separately rather than editing the account above.

### What the diagonal bought

`offDiagIntegral_self` — the diagonal of the form is `∫ f dμ_x`, the Born-rule
expectation — turned out to be the single most productive lemma of the session,
because over `ℂ` a diagonal identity *is* an operator identity
(`inner_map_self_eq_zero`, no symmetry hypothesis). Four results came out of the
same move, and the move is always the same question: **can I write this statement
with the same vector in both slots?**

- Self-adjointness for real symbols.
- Positivity for nonnegative ones (`integral_nonneg`, and nothing more).
- `E(S) (∫ g dE) E(S) = ∫ (1_S g) dE` — `E(S) T` does not have the right shape,
  `E(S) T E(S)` does, and once sandwiched the projections move *into the state*
  where `μ_{E(S)x} = μ_x|_S`.
- The sharp norm constant on real symbols, via the numerical radius.

Peeling one projection off the sandwich needed no orthogonal-complement argument
after all: split `g` into its two halves, and each sandwich already carries its
projections on the outside, so they absorb or annihilate on contact.

### The place I nearly wrote something false

Listing which of the five headline `integralBounded`-core carriers now had
replacements, I had four of five in the "done" column. One was
`norm_integralBounded_le → norm_pvmBorelOp_le`. **They are not the same
theorem.** The old one gives `C‖x‖`; mine gave `2C‖x‖`.

Nothing in the build would have caught it. Both are true theorems about different
objects; a replacement table is prose, and prose has no forcing function. The
entry would have stood, some later session would have migrated a consumer and
found the bound too weak, and it would have looked like a Lean problem rather
than a bookkeeping lie made sessions earlier.

The tell was that the constants did not look alike. That is the whole tell. It is
the same shape as s899's *reason weaker than conclusion*: a fact about **my
route** (the polarisation costs a factor of two) presented as a fact about the
object. Four of five became three, plus one weaker, plus one open — which reads
worse and is worth more.

Multiplicativity later closed the gap outright, and the caveat is retired. That
does not change the lesson; it is exactly the case where getting it right later
depended on having written it down honestly at the time.

### Multiplicativity, and where the one approximation lives

`(∫ f dE)(∫ g dE) = ∫ (g f) dE` for all bounded measurable symbols. The calculus
is a unital `*`-homomorphism.

This is **the only place in the reconstruction that uses an approximation
argument**. Every other property came from an algebraic identity among positive
measures, with one limit taken in one paragraph to buy `ℝ`-homogeneity. A product
of two polarised integrals is not a polarised integral, so the diagonal trick
does not reach it — `⟪x, T_f T_g x⟫` puts different vectors in the two slots.

Three steps: base case at `c·1_S`; `SimpleFunc.induction` to all simple symbols;
`SimpleFunc.approxOn` plus weak convergence to the general case, with the left
factor moved into the other slot by `adjoint_pvmBorelOp` first, because only the
right slot converges weakly. The approximation is used **once, at the end, on
symbols only** — never on operators, never as the definition of anything. That is
the whole difference from `stepApprox`, whose approximation was load-bearing in
the definition and false in general.

Cost note worth carrying: the mathematics was four lines per case and essentially
all the length was **witness plumbing**, because `pvmBorelOp`'s measurability and
bound hypotheses mention the symbol, so every decomposition of the symbol needs a
matching decomposition of its witnesses. `pvmBorelOp_congr'` — bound-witness
independence, proved by proof irrelevance — is what makes that survivable.

### Validation, which the structural theorems could not provide

By the time multiplicativity landed there were about forty theorems about
`pvmBorelOp` and **not one of them would have failed if the construction were off
by a constant, or silently integrated `conj f` instead of `f`.** Structural
properties are closed under a lot of errors.

So: `pvmBorelOp_diracPVM` — `∫ f d(δ_θ) = f(θ)·I`, for every bounded measurable
`f`. The Dirac PVM is the one place where the answer is fixed by inspection, and
it is the same PVM at which `integralBounded` gets a specific symbol wrong. Same
`E`, opposite verdicts, both in the kernel.

### Both refuted axioms, both sides

`integralBounded_indicatorBdd_tendsto_axiom` — refuted for `integralBounded`
since s804 — is a **theorem** for the reconstruction, and the proof is three lines
of PVM continuity, because `pvmBorelOp_indicator` removes the calculus from the
question: the operators in the sequence *are* the projections `E({‖f‖ ≤ N})`,
those sets increase to `ℝ`, and a PVM is continuous from below.

Stated twice on purpose — once over `bddSet`, once over `indicatorBdd` itself —
so that it and the refutation are visibly about the *same* symbol family. Same
discipline as `pvmBorelOpB`: a comparison across two vocabularies is not a
comparison.

Both of the road's refuted axioms are now closed from both sides. And the pattern
explains why the repairs were so much cheaper than the refutations: **both false
statements are false about a sampling scheme, and the reconstruction has no
sampling scheme to be wrong about.** The work was never in the analysis. It was
in noticing that the analysis was optional.

### Revised state

Road-001: 6 landed of 12 (was 4 of 9 at session start). `U3a-1-construction` and
`U3a-3-multiplicativity` landed; `U3a-2-continuous-bridge` opened and still open;
`U3b`'s five headline carriers now have **five** equal-strength pure-kernel
replacements, so that unit is a pure migration with no missing mathematics — a
materially different unit from the one described in the "What should happen next"
section above.

`U4` is unchanged and is now the road's real frontier: the predicate migration,
which needs an unbounded calculus built on `pvmBorelOp`. Multiplicativity is a
prerequisite for that (`‖T_g x‖² = ∫|g|² dμ_x` is what makes the truncations
converge), and it now exists.

Session totals: 13 commits, 92 declarations, 0 sorrys added, full build clean at
11606 declarations.


---

## Second addendum — U4, and the destination built

Seven more commits after the first addendum, all on `U4`, the unit s901
identified as unreachable by proof-level repair.

### The blocker, made visible

`PVMRepresents` is a `def : Prop`. Run as a control:

```
assert_pure_kernel PhysProof.PVMRepresents
  FAILS: depends on weighted_stepFun_L2_convergence
                and integralBounded_indicatorBdd_tendsto_axiom
assert_pure_kernel PhysProof.PVMRepresentsBorel
  passes
```

A **predicate** carrying two refuted axioms — not a theorem with a bad proof.
Every theorem quantifying over it inherits the closure through a binder, which is
why three `_unconditional` companions can be honest by the convention's own
criterion and warrant-empty at the same time. s901 found this and wrote it down;
it is now a two-line control anyone can rerun, next to a predicate that passes.

### What got built

In dependency order, all pure kernel:

- `symTrunc` and its lemmas. `symTrunc_tendsto` is three lines and needs no
  analysis, because a hard truncation is *eventually the identity* at each point.
  A domain sampling is never its target anywhere. Same word, two situations, and
  the whole s900–s902 arc is downstream of the difference.
- `cauchySeq_pvmBorelOp_symTrunc` — the truncations converge at every state with
  `∫‖f‖² dμ_x < ∞`. This is where multiplicativity was the prerequisite:
  without `T*T = ∫|f|² dE` there is only an inequality for `‖Tx‖`, and an
  inequality bounds each term without saying anything about their differences.
- `pvmUnbDomain`, a **submodule** — because `μ_{x+y} ≤ 2(μ_x + μ_y)`, the
  parallelogram law with the `μ_{x−y}` term simply dropped, legitimate exactly
  because these are positive measures.
- `pvmUnbOp`, linear on the domain, and `pvmUnbOp_eq_pvmBorelOp`: it **extends**
  the bounded calculus, because for a bounded symbol the truncation sequence is
  eventually *constant*.
- `inner_pvmUnbOp_self` — the Born rule, `⟪x, (∫ f dE) x⟫ = ∫ f dμ_x`. Getting
  `f` integrable from `‖f‖²` integrable needed no `Lᵖ` interpolation: `a ≤ 1 + a²`
  and `μ_x` finite. I went looking for `MemLp.mono_exponent` first and stopped
  when I noticed the inequality was the whole content.
- `pvmUnbOp_symmetric` and `inner_pvmUnbOp_self_nonneg` — the two properties the
  spectral consumers cite. The docstring says **symmetric**, not self-adjoint:
  the unbounded sense additionally needs the adjoint's domain to be no larger,
  which is a genuine further theorem and is not proved.
- `pvmUnbDomain_dense` and `pvmUnbOperator` — the calculus as a first-class
  `UnboundedOperator` in the project's own type.
- `PVMRepresentsBorel` and `pvmRepresentsBorel_self` — the migration's target,
  with a model exhibited so it is not a definition nobody has shown satisfiable.

### What this does not accomplish

**No consumer is migrated.** Nothing in the tree uses `PVMRepresentsBorel`. The
six `StonesTheorem` sites and the `SpectralTheorem` uniqueness site still
quantify over the old predicate, and moving them is where the carrier count
changes. The census confirms it: 54 carriers = 49 actionable + 5 refutation
artifacts, and 49 is exactly what s901 measured. The destination was built; the
debt did not move.

Also still open, and still named: the continuous-case bridge (`U3a-2`), and
whether `pvmBorelOp` agrees with `integralBounded` on the symbols the Yang-Mills
road actually integrates — the refutation was about the *method* and says nothing
about values already produced.

### The shape of the session's errors

Three of them, and all the same shape.

1. Three sessions of correct re-pricing that faced the same direction while the
   material sat one import away, in a file whose docstring named the missing
   theorem.
2. A replacement table that nearly recorded a `2C` bound as replacing a `C` one,
   caught only because the constants did not look alike.
3. Forty structural theorems about `pvmBorelOp` and not one that would have
   failed if it computed the wrong number — hence `pvmBorelOp_diracPVM`.

Each time the failure was not getting something wrong. It was **checking
carefully along the axis I was already looking down.** The Dirac evaluation, the
negative controls on the guards, the census that had to move 50→49 exactly, and
the mismatched constants are all the same instrument, pointed sideways.

### Third addendum — the debt actually moves

Everything above built the destination. The last commit moved the debt.

A consumer census over the 49 actionable carriers found seven with **no code
consumers at all** (one, `match_2`, compiler-generated). The six real ones — five
private, one public and referenced only from comments — each had a landed
axiom-free successor by the time of the sweep: `integralBounded_add →
pvmBorelOp_add`, `integralBounded_proof_irrel → pvmBorelOp_congr'`,
`integralBounded_inner_diag_eq_integral → inner_pvmBorelOp_self`, and three step-
approximation lemmas superseded by a construction that has no step approximations
in it.

Deleted. **The build is the check, not the grep** — a heuristic that says "no
consumers" is a proxy, and the way to test a proxy is to act on it and let the
typechecker disagree. It did not: 0 errors in 11642 declarations. Then
`assert_axiom_carriers_confined` fired STALE on exactly those six, which is the
same gate that failed this session's *first* build for the opposite reason.

**Census: 54 → 48 carriers, 49 → 43 actionable, headline contamination 13 → 12.**

Two things noted and not acted on. `tendsto_product_tfc_axiom` — a Mathlib-debt
axiom in its own registry — had exactly one consumer, the theorem just deleted,
and is now orphaned; retiring it touches a registry I have not studied. And two
`.sorry-db` records now point at deleted declarations and will land in the
provenance census's `vanished` bucket on the next scan, which is the correct
accounting and why the done count is tracked with a provenance breakdown rather
than as a single number.

~~The zero-consumer seam is now exhausted.~~ **Corrected later the same session,
twice.** That sentence rested on a grep with an unvalidated comment heuristic. Two
further scanners were also wrong before one with a self-test settled it at nine.
See the fifth addendum.

### Fourth addendum — `U3a-2` closed, and a named open question answered

**`pvmBorelOp E f = integralBoundedContinuous E f`** for every bounded continuous
`f`. Not two objects with one name — one operator.

The unit's own note predicted the work would be a `stepApprox → Bochner` link at
the level of the scalar measures. It was not. Three facts landed earlier the same
day compose instead: `stepApprox E f n` **is** the reconstruction at the step
symbol; the step symbols converge pointwise to `f` with a bound uniform in `n`, so
the reconstruction converges **weakly** along them; and the same sequence
converges **strongly** to `integralBoundedContinuous` (s573, axiom-free via
Heine–Cantor). A weak limit and a strong limit of one sequence agree.

The uniform bound was the one place needing a second thought.
`simpleSymbol_norm_le` gives `∑ₖ ‖f(cellₖ)‖`, which *grows with the level* and is
useless for a limit. The right bound comes from noticing that at each point at
most one cell is active. Disjointness of the cells does the work twice — once to
collapse the sum to a single term, once to bound it.

**Why it mattered.** `integralBoundedContinuous` is the axiom-free object the s498
ST-A6 consumers were pointed at when `integralBounded` was found unsound. Had the
reconstruction disagreed, road-001 would have been quietly forking the tree into
two incompatible calculi under one informal name — and nothing in the build would
have said so, because they have different names and no theorem related them. Same
failure shape as the replacement table, one level up.

**And it answers a named open question.** "Does `pvmBorelOp` agree with
`integralBounded` on the symbols the Yang-Mills road integrates?" For *continuous*
symbols: **yes**, by one `.trans` of two theorems already in the tree —
`pvmBorelOp_eq_integralBoundedContinuous` then
`integralBoundedContinuous_eq_integralBounded`. The old construction produced the
right values on continuous symbols; the refutation was about the method and about
*measurable* symbols, exactly as every commit in the arc claimed.

I did **not** instantiate the composite. Its statement names `integralBounded`, so
it would be a new actionable carrier that can never be migrated — inflating the
migration-debt count with something that is not debt. That is the same
classification problem `integralBounded_not_indicatorCalculus` raised, and the
resolution there (register as a refutation artifact) does not apply, because this
is not a refutation. Both links are named so a reader can check the claim in one
step rather than take it on trust.

### Fifth addendum — the same question, four instruments, three of them wrong

The zero-consumer sweep was run four times in this session, with four different
scanners. **Three over-reported deletability** — the flattering direction, the one
nobody audits.

1. **grep + a hand-rolled comment test.** Missed names inside docstrings that
   opened a few hundred characters earlier. Reported **7**, and on the strength of
   it I wrote "the zero-consumer seam is now exhausted" into a commit message.
2. **A real comment stripper, excluding dot-preceded matches** — which also
   excludes every `E.foo` *use*. Reported **15**.
3. **The same, plus a "bare name alone on a line" filter** meant to skip the
   acknowledged-carrier list — which also skips every term-mode proof line that
   *applies* a declaration at the start of a line, the commonest shape in this
   codebase.
4. **`scripts/zero-consumer-scan.py`**, nine-case self-test, one case per shape a
   previous version got wrong. Reports **9**.

Version 3 put `stones_theorem_forward` and both `spectralGenerator` theorems on
the list, and I wrote a census document and a proposal saying they were terminal
results with no consumers. **They have consumers**, in `StonesTheorem.lean`. Only
the **Lean build** caught the error — by rejecting a deletion of
`cauchySeq_stepApprox_measurable_fixed`, used via exactly the shape the filter was
eating. The census is rewritten, `prop-2026-09-01-003` is withdrawn by its author,
and `prop-2026-09-01-004` carries the corrected list.

**The finding survives the correction, and is why any of this was worth writing
down.** Even measured correctly, `spectralGenerator_extends_unconditional` and
`spectralGenerator_restriction_unconditional` have zero consumers — **because
being provable is their entire purpose.** A usage count cannot distinguish
"nothing needs this" from "this is what everything else was for". Zero consumers
is evidence of deadness for an *intermediate* lemma and the *expected state* for a
terminal one. The sweep must never be automated into a deletion.

Landed under `U5`'s authority once the instrument was trustworthy: three internal,
non-headline, zero-use carriers deleted, each with a successor landed the same
session. **Actionable carriers 49 → 43 → 40; headline contamination 13 → 12.**

This is the session's fifth instance of one shape, and the most expensive: I
checked along the axis I was looking down (*does anything call it?*), published
the answer, and had to withdraw it.

### Session totals

39 commits · ~160 declarations, every one `assert_pure_kernel` except the single
refutation that is a carrier by design and registered as such · 0 sorrys added ·
full build 0 errors in 11642 declarations, 6 linters · full integrity suite 47
checks exit 0, `lean4checker` environment replay CLEAN over 422 modules ·
road-001 4/9 → **7/12**, with `U3a-1`, `U3a-2` and `U3a-3` landed, `U4`'s
destination complete and its target predicate exhibited, and `U5` started ·
**actionable carriers 49 → 43, headline contamination 13 → 12.**
