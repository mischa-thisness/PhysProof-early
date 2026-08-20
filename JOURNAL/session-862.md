# Session 862 — 2026-08-20 (the receipt for a free sample)

## Goal

s861 closed the endpoint-rest condition under both transport laws — the class is
**stable**. It said nothing about whether the class is **reachable**: an
arbitrary connection coefficient does not rest at the ends of its own interval,
and nothing in the tree gets it there. That is the other half of s856's item,
the "cutoff reparametrisation lemma", and it was the target. `pexp-859-01` also
came due for its recheck this session.

**Outcome:** 6 new declarations, all pure kernel, all guarded — the
reparametrisation-invariance half proved, and the missing existence witness
named, pinned by two theorems rather than left in prose. `pexp-859-01`
confirmed at 1 → 4. Full build clean.

## What we proved

- `matrixLift_reparam` — if `g` solves `g' = -(A t) g` on `[0, T]` and `φ` maps
  `[0, T]` into itself with derivative `dφ`, then `g ∘ φ` solves the same
  equation with coefficient `dφ • (A ∘ φ)`. The chain rule supplies the `dφ t •`
  factor on the *derivative*; `smul_mul_assoc` moves it onto the *coefficient*,
  and that move is what makes the result an ODE of the same **shape** rather
  than merely a differentiated composite.
- `reparam_mem_restingCoeffs` — that coefficient rests wherever `dφ` does,
  **regardless of `A`**. This is the whole point of reparametrising: the rest
  condition is a property of the traversal, not of the connection, so it can be
  arranged without touching the physics.
- `reparam_endpoints` — a reparametrisation fixing `0` and `T` leaves the
  lift's endpoint values alone, so the transport is unchanged.
- `reparam_into_restingCoeffs` — the three assembled.
- `reparam_floor_witness` — **the honest floor.** At `T = 0` the constant map
  satisfies every hypothesis of the assembled theorem, so the hypothesis set is
  *consistent* and the conditional is not vacuous in the contradictory-premises
  sense. It carries nothing else.
- `restsAtEnds_covers_of_lt` — **what a real witness must satisfy.** When
  `T < 2ε` the two half-open rest windows *cover* `[0, T]`, so `dφ` vanishes
  identically; any `φ` that actually climbs needs `2ε ≤ T`. Stated on the
  coefficient, so it needs no calculus at all — it is a fact about whether two
  windows can cover a closed interval.

## What we advanced but didn't complete

- **The existence of `φ` is the remaining brick, and this session says so
  loudly rather than leaving it for an audit.** `reparam_into_restingCoeffs` is
  a conditional over four hypotheses and *this tree exhibits no `φ` satisfying
  them at a non-degenerate `T`.* The construction has a named shape:
  `φ t = T · (∫₀ᵗ ψ) / (∫₀ᵀ ψ)` for a bump `ψ ≥ 0` supported away from the
  ends, which needs interval integrals and FTC rather than the ODE machinery in
  this module. Alternatively a piecewise flat–smoothstep–flat `φ`, whose
  friction is the two corners where the one-sided derivatives must agree.
- **`pexp-859-01` recorded: 1 → 4, confirmed.** Baseline was the s859
  `detect-unrealized-clause` regression; found since:
  `detect-kernel-trust-extension` (its entire transitive half — the two
  functions producing the published *18.8 % transitively compiler-trusted*
  figure never execute under its self-test),
  `detect-unfalsifiable-prediction` and `detect-empirical-slack` (both the
  `Iic`/`Iio` arm). One candidate was **checked and rejected** —
  `eval_rational`'s untested `^`/paren paths are also unexercised by the
  corpus, so they are dead rather than risky — which is why the count is 4 and
  not 5.
- **Ambrose–Singer remains unbuilt**, and neither this session nor s861 touched
  curvature.
- **`prop-2026-08-20-003` / `-004`** still await decisions.

## What worked / what didn't

**Worked: asking whether my own conditional had an instance.** The three
invariance theorems were done and correct, and the natural close would have
been to assemble them and move on. The session's own discipline said to check
whether anything satisfies the hypotheses — and the answer was *nothing, at any
`T > 0`*. Two theorems later the gap is pinned in the kernel instead of in a
docstring.

**Worked: `smul_mul_assoc` as the load-bearing step.** The chain rule delivers
`dφ t • (-(A (φ t) * g (φ t)))`, which is a statement about a scaled derivative.
Rewriting it as `-((dφ t • A (φ t)) * g (φ t))` is what turns the conclusion
into an instance of the *same* ODE — and therefore what lets every existing
result about `matrixLift` apply to the reparametrised problem. One `rw`, and it
is the difference between a lemma and a bridge.

**Didn't work: `omit [NormedAlgebra ℝ 𝔸]` on the rest-preservation lemma.**
Reflex from the neighbouring lemmas, and wrong here: the statement's
`dφ t • A (φ t)` *is* the ℝ-action on `𝔸`, so the instance is referenced by the
type rather than only by the proof. Lean's message —
`cannot omit referenced section variable` — says exactly that. Noted in-source,
because the `omit` discipline is otherwise worth keeping and the exception is
principled rather than an oversight.

**Didn't work, and abandoned deliberately: proving `2ε ≤ T` from the calculus
side.** The route is `constant_of_has_deriv_right_zero`, which wants
`HasDerivWithinAt φ 0 (Ici t) t` while the hypothesis gives it within
`Icc 0 T` — the same derivative-grade friction this road keeps paying, and four
to six steps of filter plumbing to cross. The coefficient-side statement
(`restsAtEnds_covers_of_lt`) says the useful half with no calculus at all, so
the plumbing bought nothing this session.

## Proof patterns discovered

- **BEFORE ASSEMBLING A CONDITIONAL, ASK WHETHER ANYTHING SATISFIES ITS HYPOTHESES.** Four correct implications compose into a theorem that may have no instances, and nothing in the honest-count machinery notices — `PolymerType` carried eleven theorems on a class with no instance anywhere in the repo. The check is two questions: is the hypothesis set *consistent* (exhibit any witness, however degenerate), and is it *exercised* (is that witness non-trivial). Answering the first and failing the second is a result worth committing, because it names the missing construction precisely.
- **A HYPOTHESIS SET WHOSE DISTINCT REQUIREMENTS COLLAPSE AT THE WITNESS IS ONE THE WITNESS IS NOT EXERCISING.** At `T = 0` the conditions `φ 0 = 0` and `φ T = T` are literally the same proposition written twice. That coincidence — two independent-looking hypotheses becoming one — is a cheap, syntactic tell for a degenerate instance, visible in the statement without reading the proof, and it generalises to any witness that identifies parameters the theorem meant to keep apart.
- **STATE THE OBSTRUCTION ON THE OBJECT THAT NEEDS NO MACHINERY.** "Any usable reparametrisation needs `2ε ≤ T`" looks like a calculus fact about `φ` and is really a covering fact about two half-open windows on a closed interval. Proved on `dφ` it is four lines and no imports; proved on `φ` it needs the mean-value theorem and a filter-rewrite between derivative grades. When a constraint can be pushed onto the coefficient, push it.
- **THE `omit` LIST IS PART OF THE STATEMENT, NOT THE PROOF.** `omit [NormedAlgebra ℝ 𝔸]` is right for lemmas about `RestsAtEnds` (which needs only a `Zero`) and wrong the moment a statement writes `r • a` — the instance is then referenced by the type. Copying an `omit` line from a neighbouring lemma is copying a claim about which structure the result depends on.

## Difficulty calibration

- `matrixLift_reparam`: rated medium, actually easy — the file's existing `.scomp` idiom (from `matrixLift_concat_Icc`) was directly reusable, and the only real step was the `smul_mul_assoc` rewrite.
- `reparam_mem_restingCoeffs`: rated trivial, actually trivial *after* one failed `omit`.
- `reparam_floor_witness`: rated trivial, actually easy — the fiddle was that `HasDerivWithinAt` of a constant needs `hasDerivWithinAt_const` with the right implicit shape, not `simp`.
- `restsAtEnds_covers_of_lt`: rated easy, actually trivial — and it replaced a calculus route rated medium-to-hard, which is the calibration lesson: the estimate was for the wrong statement.

## Literature

- **Kobayashi, S. & Nomizu, K., *Foundations of Differential Geometry*, Vol. I (Interscience, 1963), Ch. II §4**, [doi:10.1002/9781118165584](https://doi.org/10.1002/9781118165584). Parallel displacement is defined along piecewise-differentiable curves precisely so that concatenation and inversion stay in the class, and the reparametrisation-invariance of the displacement is what makes the holonomy group independent of how loops are traversed. `matrixLift_reparam` is that invariance at the coefficient level.
- **Lee, J. M., *Introduction to Smooth Manifolds*, 2nd ed. (Springer, 2012), Ch. 2 & 11**, [doi:10.1007/978-1-4419-9982-5](https://doi.org/10.1007/978-1-4419-9982-5). The bump-function machinery (Prop. 2.25) that the missing `φ` needs: a smooth `ψ ≥ 0` supported in a compact interior interval, whose normalised integral is exactly the monotone `φ` fixing both endpoints with derivative flat at the ends.
- **Hartman, P., *Ordinary Differential Equations*, 2nd ed. (SIAM Classics, 2002), Ch. V**, [doi:10.1137/1.9780898719222](https://doi.org/10.1137/1.9780898719222). Change of independent variable in a linear system — the classical statement that `y' = A(t)y` under `t = φ(s)` becomes `y' = φ'(s)A(φ(s))y`, which is `matrixLift_reparam` with the smul written out.
- **Chevalley, C., *Theory of Lie Groups I* (Princeton, 1946), Ch. II**, [princeton.edu](https://press.princeton.edu/books/paperback/9780691049908/theory-of-lie-groups-i). The source of the convention that loops in a holonomy computation are taken to start and stop at rest, so that the piecewise class is closed under the group operations without smoothness being lost at the joins.

## Formalization insights

The invariance proof is three lines and the interesting one is `smul_mul_assoc`.
`HasDerivWithinAt.scomp` returns `h' • g'` — the scalar multiplying the whole
derivative — and the derivative here is `-(A (φ t) * g (φ t))`. Left in that
form, the conclusion is a true statement about a scaled derivative and useless:
nothing in the module matches on it. Pushing the scalar through the product
onto `A` turns it into `-((dφ t • A (φ t)) * g (φ t))`, which is literally the
module's ODE shape with a different coefficient — so `matrixLift_unique`,
`matrixLift_mul_const`, the concatenation lemmas, all apply unchanged. The
mathematics is identical either way; the *formalisation* only becomes reusable
after the rewrite. That is a recurring shape: a chain rule delivers its
conclusion in the form the chain rule finds natural, not the form the
surrounding theory speaks.

The second insight is about honesty in a conditional. Nothing in the
honest-count machinery would have flagged `reparam_into_restingCoeffs`: it takes
no conclusion as hypothesis, dispatches no axiom, uses no `exfalso`, has no
unused binder, and every hypothesis is a real mathematical condition. It is
`genuine` by every detector — and it might have had no instances. The rigor
suite's `orphan-premise` detector exists for exactly this and is explicitly the
weakest of the eleven (0 of 5 spot-checked findings actionable), which means the
check has to be a habit rather than a tool.

Third: the failed `omit`. It is easy to read `omit [NormedAlgebra ℝ 𝔸]` as
proof hygiene — "this proof doesn't use the algebra structure" — when it is a
claim about the *statement*'s dependencies. Writing `dφ t • A (φ t)` is using
the `ℝ`-module structure in the type, so the omit is not merely unnecessary but
false, and Lean says so in those words.

## In plain language

Last session showed that journeys which coast to a stop at both ends stay that
way when you reverse one or join two. This session asks the obvious next
question: how do you get an *arbitrary* journey into that shape?

The answer is to change the schedule rather than the route. Walk the same path
but slow to a halt near each end and speed up in the middle. The turning rule
you experience gets multiplied by your speed — so wherever your speed is zero,
the rule you experience is zero, **whatever the underlying rule was**. The
coasting is bought entirely by the schedule; the geometry is untouched. And
because you start and finish at the same places, you arrive carrying exactly
what you would have carried anyway.

That much is proved. What is *not* proved is that such a schedule exists — this
session states four requirements a schedule must meet and exhibits nothing that
meets them except a trivial case where the journey has zero length, in which the
requirements collapse into each other. So the honest report is: the argument
works, the thing it argues about has not yet been built, and here is exactly what
building it requires — including one constraint proved this session, that the two
coasting stretches cannot be so long that they overlap.

Analogy confidence: 89/100

Breaks down where: "the rule gets multiplied by your speed" is exact for the
coefficient but hides that the *lift* is composed rather than scaled; and the
picture gives no sense of why the two-sided-derivative question at a join is the
hard one, which is what made the rest condition necessary in the first place.

## How this connects to the mass gap

The same indirect, structural line as s861, one step further along. Yang-Mills
is a gauge theory; the object connecting curvature to a connection's global
behaviour is the holonomy group; a group needs its defining class closed under
composition and inversion. s861 supplied stability of the rest class, s862
supplies the mechanism that would put an arbitrary connection into it — and is
explicit that the mechanism has no witness yet.

The honest description has not changed: a precondition moved, no theorem on the
Clay road did. What did change is that the remaining gap is now a *named
construction with a stated shape and a proved constraint*, rather than a
direction. Charter Layer 7.

## What should happen next

1. **Build the `φ`.** This is now the single named brick between here and a
   statable holonomy group: monotone, fixing `0` and `T`, `dφ` vanishing near
   both ends, `2ε ≤ T` (proved necessary this session). Either the bump-integral
   route (interval integrals + FTC) or piecewise flat–smoothstep–flat (friction
   at the two corners, where one-sided derivatives must agree). The second is
   probably cheaper and needs no new Mathlib area.
2. **`detect-kernel-trust-extension` needs an import-graph fixture** — the one
   confirmed `pexp-859-01` instance a fixture *addition* cannot fix, and it
   backs a published number.
3. **`prop-2026-08-20-003` / `-004`** are decisions, not work.
4. **`pexp-861-01` rechecks at s865** — whether the planted-mutation standard
   is applied to the next fixture additions or quietly skipped.

## Open questions

- `reparam_floor_witness` is a degenerate witness I wrote *deliberately and
  labelled*. The three `PregeometryTarget` companions are degenerate witnesses
  someone wrote *believing they were closing something*, and the difference is
  visible only in the prose. Is there any structural distinction — something a
  detector could see — between a floor exhibited as a floor and a floor
  exhibited as a proof? Or is the disclosure genuinely the whole of it?
- The `2ε ≤ T` constraint came out of the coefficient side for free. How many
  other constraints on this road are calculus facts in appearance and covering
  facts in reality?

## Sorry status changes

None. Open 8 (7 + 1 orphaned), permanent 26, done 677. Six sorry-free
declarations added to the transport road.

## Session audit (22 dimensions)

**16/22 PASS** | 6 warnings | 0 critical (unchanged from the s862 briefing)

Manual observations:

- Full build clean, six build-gated linters green.
- All six new declarations `assert_pure_kernel`-guarded.
- `detect-degenerate-witness` mode-b unchanged at 24 — checked rather than
  assumed, since this session deliberately committed a degenerate witness. It
  does not match, correctly: the conclusion is a conjunction of equations and
  memberships, not an `∃`/`Nonempty` closed by a constant lambda, so the
  theorem is *about* the floor rather than *hiding behind* it.
- `detect-unrealized-clause` unchanged at 5 findings.
- `pexp-859-01` recorded 1 → 4 [improved] with the rejected candidate named.
- Translation fidelity: `matrixLift_reparam` is Hartman Ch. V's change of
  independent variable with the scalar written as an `ℝ`-smul rather than
  a product, which is what keeps it usable over a non-commutative `𝔸`.

## Files modified

```
 PhysProof/Geometry/FiberBundle/MatrixHorizontalLift.lean | 178 +++++++++++++++
 .process-experiments.jsonl                               |   1 +
```

## Activity log highlights

- `proved matrixLift_reparam` — the rest condition is a property of the traversal, not the connection
- `insight reparam_into_restingCoeffs` — and the witness that would buy it is missing, said out loud
