# Session 793 — three squares

## Goal

Session 792 built the `HasCausalOrder` interface and deliberately left its Minkowski
instance unclaimed, naming the reason in the module docstring: transitivity is *"the reverse
triangle inequality for causal vectors, genuine Lorentzian work and its own brick."*

An interface with no model is a vocabulary. This session was that brick.

## What we proved

`PhysProof/Physics/QFT/Axioms/MinkowskiCausal.lean` — nine declarations, every theorem
`assert_pure_kernel`:

- **`lorentzInner_apply`** — the coordinate form, `⟪x,y⟫ = −x₀y₀ + x₁y₁ + x₂y₂ + x₃y₃`.
  `lorentzInner` is defined through `Matrix.diagonal` and `mulVec`, which is the right shape
  for index gymnastics and the wrong one for arithmetic.
- **`FuturePointingCausal`** — `0 ≤ u 0` and `lorentzInner u u ≤ 0`.
- **`lorentzInner_nonpos_of_futureCausal`** — the physics. Two future-pointing causal vectors
  have nonpositive Lorentz product: **two legal signals cannot compose into an illegal one.**
- **`minkowskiPrecedes_refl`** and **`minkowskiPrecedes_trans`** — the two `HasCausalOrder`
  laws, and with them **`instance : HasCausalOrder (Fin 4 → ℝ)`**.
- **`spacelikeSeparated_spatial_displacement`** — two events at equal time displaced in
  space, neither preceding the other. The witness that `SpacelikeSeparated` is *non-vacuous*
  on flat spacetime, which is what stops the whole interface being an elaborate way to say
  nothing.

## What worked

- **Squaring before comparing, which removed every square root.** The textbook argument
  writes the causal condition as `‖u⃗‖ ≤ u₀` and applies Cauchy–Schwarz to norms — and the
  square roots are exactly what makes that awkward to formalize. Comparing
  `(Σ uᵢvᵢ)² ≤ (Σ uᵢ²)(Σ vᵢ²) ≤ u₀²v₀²` instead is polynomial throughout, and the gap in
  the first inequality is the Lagrange identity, whose defect is a sum of **exactly three
  squares**: `(u₁v₂−u₂v₁)² + (u₁v₃−u₃v₁)² + (u₂v₃−u₃v₂)²`. `nlinarith` closes it from those
  three `sq_nonneg` hints. There is no `Real.sqrt` anywhere in the file.
- **Printing the goal instead of inferring it, again.** `lorentzInner_apply` failed twice on
  a tactic chain I was confident in. `trace_state` showed the actual obstruction —
  `norm_num` resolves `(1 : Fin 4) = 0` but leaves `if 2 = 0` and `if 3 = 0` standing — which
  I would not have guessed, because it half-works. Second time this run that printing beat
  reasoning, and both times the failure was *partial* in a way that made the wrong theory
  plausible.
- **Landing the non-vacuity witness in the same file as the instance.** An instance says the
  laws hold; `spacelikeSeparated_spatial_displacement` says the derived notion is actually
  achieved. Without it the interface could be perfectly lawful and empty — the same
  anti-degeneracy discipline as s792's `spacelikeSeparatedRegions_self_iff` and s790's
  `dynkinType_dimCollision_sound`, now three sessions running.
- **Building on `Fin 4 → ℝ` rather than inventing a spacetime type.** That is what
  `MinkowskiSpace` already unfolds to, so the instance attaches to the existing
  `DoubleCone` / `causalComplement` vocabulary in `HaagKastler.lean` with no adapter.

## What didn't work

- **`norm_num` on `Fin` literals, halfway.** It reduces index 0 and index 1 and silently
  leaves 2 and 3. Explicit `have h2 : ((2 : Fin 4) = 0) = False := by decide` was needed, and
  the same shape recurred for `![…]` evaluation, which needed
  `Matrix.cons_val_two` / `cons_val_three`. A tactic that fails cleanly costs one build; one
  that half-succeeds cost two, because the residue looked like a different problem.
- **My first `simp only` set was wrong about which unfolding lemma applies.** I reached for
  `Matrix.mulVec` and `Matrix.diagonal` directly; `Matrix.mulVec_diagonal` is the lemma that
  actually collapses the sum, and it exists precisely because the manual route is unpleasant.

## Proof patterns discovered

1. **When a formalization drags in `Real.sqrt`, look for the squared form.** Norm
   inequalities are the natural language of the textbook and the wrong language for
   `nlinarith`. Squaring both sides of a nonnegative comparison is free, and it turns
   Cauchy–Schwarz into a polynomial identity with an explicit sum-of-squares defect. This
   generalises well past Minkowski — any `‖·‖`-mediated bound with nonnegative sides is a
   candidate.
2. **A tactic that half-works is more expensive than one that fails.** `norm_num` closing
   indices 0 and 1 left a goal that looked like a *different* obstruction, so the next two
   attempts were aimed at the wrong thing. When a goal shrinks but does not close, print it
   before theorising about the residue.
3. **Ship the instance and the non-vacuity witness together.** Three sessions have now
   produced the same pairing: a definition plus the theorem that stops it being satisfiable
   for free. The instance alone is checkable and uninformative.

## Difficulty calibration

- `lorentzInner_nonpos_of_futureCausal`: rated hard going in — s792's own docstring called it
  genuine Lorentzian work — actually easy once squared. hard → easy, and the re-rating is
  about the *encoding*, not about me: the same theorem via norms would still be hard.
- `lorentzInner_apply`: rated trivial, actually medium. I predicted a one-line `simp`;
  expected an unfolding, actual result was two builds of `Fin`-literal wrangling. The
  bookkeeping outcost the mathematics, which is the reverse of the usual complaint.
- `minkowskiPrecedes_trans`: rated medium, actually easy — once the key inequality is in
  hand it is `nlinarith` on three known-nonpositive quantities.
- The whole module: rated medium-hard, actually medium. First obstruction unpredicted for
  the fifth consecutive iteration, but for the first time it was *below* the prediction.

## Literature

- **Hawking, S. W. & Ellis, G. F. R.**, *The Large Scale Structure of Space-Time* (CUP,
  1973), DOI 10.1017/CBO9780511524646, Ch. 6 — causal structure, and the transitivity of the
  causal relation this module proves for flat spacetime.
- **Lagrange's identity** — `(Σaᵢ²)(Σbᵢ²) − (Σaᵢbᵢ)² = Σ_{i<j} (aᵢbⱼ − aⱼbᵢ)²`. In three
  dimensions the right-hand side is `‖a × b‖²`, three terms, which is exactly the hint set
  `nlinarith` needs. Classical, and the reason this proof is short.
- **Malament, D.**, *The class of continuous timelike curves determines the topology of
  spacetime*, J. Math. Phys. **18** (1977) 1399 — why the causal order is the right thing to
  axiomatise: it fixes the conformal geometry. It does not fix the volume element, and
  nothing here claims otherwise.
- `PhysProof/Foundations/Convention.lean` — the project-wide `(−,+,+,+)` signature this
  module inherits rather than re-choosing.

## Formalization insights

**The difficulty of a theorem is a property of its encoding, not of the theorem.** The
reverse triangle inequality is genuinely a piece of Lorentzian geometry, and s792 priced it
as its own brick on exactly that basis. What made it cheap was not insight into the physics
but a decision about representation: comparing squares rather than norms. The mathematics
did not get easier; the statement got closer to what `nlinarith` can see.

That is worth separating from the usual "it was easier than expected" note, because the
*prediction* was defensible. If the file had defined `lorentzInner` through a `NormedSpace`
structure the textbook route would have been forced and the estimate would have been right.
The cheapness came from `Convention.lean` having defined it as a concrete matrix product
over `Fin 4 → ℝ` — a choice made for unrelated reasons, years of sessions earlier, which
turned out to determine the cost of this proof.

## In plain language

Two events are causally related when a signal — travelling at most at light speed — can get
from one to the other. For that to behave like an order, chaining has to work: if A can
reach B and B can reach C, then A can reach C. You cannot combine two legal journeys into an
illegal one.

Written in coordinates that becomes an inequality between two collections of numbers, and
the textbook proof of it reaches for lengths and square roots. Square roots are miserable to
reason about mechanically. Squaring everything first turns the whole argument into ordinary
polynomial algebra, and then the crucial step is a two-hundred-year-old identity: a certain
quantity is exactly a sum of three squares. Squares are never negative, so the inequality
holds. That is the entire proof.

Where it leaks: the "signal travelling" picture suggests motion and time evolution, but
nothing here mentions paths — it is a static inequality between two coordinate vectors, and
"at most light speed" is the conclusion drawn from a sign condition on a quadratic form
rather than an assumption fed in.

Analogy confidence: 88/100

## How this connects to the mass gap

`HaagKastler.lean` builds `DoubleCone` and `causalComplement` from precisely the relation
this module axiomatises, so the instance lands on the existing vocabulary with no adapter.
More to the point: **the interface from s792 was a vocabulary, and it now has a model at the
exact spacetime the Haag–Kastler recovery theorem is about.**

The Clay road runs through this. Osterwalder–Schrader reconstruction needs reflection
positivity about a time slice; the Wightman axioms need spacelike commutativity. Both are
statements over a causal order, and both currently sit above an LCQFT layer that has none.
The remaining gap is now exactly one decision wide — `prop-2026-08-05-005`, attaching the
order to `GlobHypSpacetime` — rather than a body of unbuilt geometry, which is what the
referent said two sessions ago.

## Sorry status changes

**None.** `haagKastler_is_lcqft_on_minkowski_unconditional` keeps its `sorry` and remains
untypeable until the attachment decision lands; nothing here changes that, and claiming
otherwise would be the mistake s791 spent the session avoiding. Open stays at `8`, permanent
`26`, done `684`. Nine new declarations, all sorry-free and pure-kernel.

## What should happen next

1. **`prop-2026-08-05-005` is now cheap to say yes to.** Two sessions ago attaching a causal
   order to `GlobHypSpacetime` meant committing to unbuilt geometry. The interface exists,
   its laws are proved, and it has a working model on flat spacetime. The remaining question
   is only which of the three attachment shapes to use.
2. **Then restate `haagKastler_is_lcqft_on_minkowski_unconditional`** with genuine locality
   and covariance clauses. Not before — s791's finding stands.
3. **Poincaré covariance is the next unbuilt piece.** Locality is now expressible;
   covariance still needs the isometry group, which needs more than the causal order
   (Malament fixes conformal geometry, not the metric). That is an honest remaining gap and
   should be named as one rather than assumed to follow.
4. **Mischa's queue is ten**, `prop-2026-08-04-007` still first — two theorems vacuous today
   is a live defect, not a latent one.

## Session audit

- **Full `lake build` clean**: 8,675 jobs, 0 errors, 0 `error:` lines, `Found 0 errors in
  10179 declarations` — up 9.
- **Every theorem `assert_pure_kernel`**; both definitions `assert_no_sorry`. Nothing in the
  module rests on a project axiom, which matters because its content is that flat spacetime's
  causal order is *proved* rather than postulated.
- **No `Real.sqrt` in the file** — checked, not assumed; the squared-form route was taken
  deliberately and the docstring records why.
- **One commit**, `b05d27760`, pushed. Staged file-by-file.
- **Attempt logged** against `haagKastler_is_lcqft_on_minkowski_unconditional` as `direct:`,
  with the method note and the tactic note.
- **Not done**: the `GlobHypSpacetime` attachment, and Poincaré covariance. Both named,
  neither smuggled.
