# Session 451 — 2026-05-13: Nelson Step 3 lands in one iteration

## Goal

The session opened with regime PROOF and **zero attackable sorrys** — the
s450 trio (Taylor-2 bound, no-LHV reformulation, lattice→Wightman strong)
emptied the pool. Three paper-§8 permanent admissions remained (must
preserve). The strategic carry-forward named three build-queue targets:
Layer 1 spectral reconstruction, Layer 6 Killing-Cartan, **Nelson Step 3
(iterated derivative)** — the natural next move after s450 closed Step 2.

The hypothesis going in: with `hasDerivAt_expOrbit_general` (Step 2) and
`norm_expOrbit_taylor_bound_at_t` (the s450 Taylor-2 bound) both
sorry-free, Step 3 should reduce to *one Step-2 application per induction
level*. The s443 lemma `hasDerivAt_shift_expOrbit_general` is already
the k=1 case; the work is to generalize.

The plan: design a recursive `kthExpOrbit : ℕ → ℂ → H` capturing the
k-fold shifted orbit's evolution function (without exposing the
basepoint shift in the type signature), then prove the iterated
derivative theorem by induction on k.

**Outcome:** 1 new headline theorem + 4 sanity lemmas, first-attempt
closure, sorry-free, ~80 LOC. The s450 carry-forward predicted HARD
~150 LOC; actual was MEDIUM ~80 LOC. Charter Layer 1 advances from
Step 2 to Step 3 of 5 in the Nelson-axiom retirement plan.

## What we proved

- **`AnalyticOrbit.kthExpOrbit : ℕ → ℂ → H`** (new definition, ~5 LOC) —
  recursive function returning the k-th derivative function of
  `o.expOrbit`. Defined by pattern matching on the natural argument:
  `k=0` returns `o.expOrbit`; `k+1` returns `(o.shift).kthExpOrbit k`.
  The output type `ℂ → H` is independent of the orbit's basepoint, so
  the recursion is type-stable on the `ℕ` argument despite the recursive
  call landing on a *different* orbit `o.shift : AnalyticOrbit T (o.seq 1)`.
  Conceptually `kthExpOrbit k = ((o.shift)^[k]).expOrbit`, but stated
  without the sigma-typed iterated shift.

- **`kthExpOrbit_zero`, `kthExpOrbit_succ`, `kthExpOrbit_one`,
  `kthExpOrbit_two`** (four sanity lemmas) — all `:= rfl`. The first
  two are tagged `@[simp]` (well, `kthExpOrbit_zero` is — see § Open
  questions on why I didn't simp-tag `_succ`). The last two pin down
  `kthExpOrbit 1 = (o.shift).expOrbit` and
  `kthExpOrbit 2 = ((o.shift).shift).expOrbit` for downstream readability
  and as definitional anchors that connect the new theorem to the
  existing first- and second-derivative lemmas.

- **`AnalyticOrbit.hasDerivAt_kthExpOrbit`** (Charter Layer 1, Nelson
  Step 3) — for any analytic orbit `o : AnalyticOrbit T x`, depth `k`,
  and `t ∈ ℂ` with `‖t‖ < o.radius / 2^(k+1)`,

  ```
  HasDerivAt (o.kthExpOrbit k) (o.kthExpOrbit (k+1) t) t.
  ```

  Induction on `k`, generalizing `x` and `o` so the IH applies to the
  shifted orbit at a fresh basepoint:

  - **Base (k = 0).** Definitional unfolding gives
    `HasDerivAt o.expOrbit ((o.shift).expOrbit t) t` with
    `‖t‖ < o.radius / 2^1 = o.radius / 2`. This is exactly
    `hasDerivAt_expOrbit_general` (the Step-2 lemma, s442).
    Closure: `change ... ; apply ... ; norm_num + rw`.
  - **Succ (k → k+1).** Definitional unfolding twice gives
    `HasDerivAt ((o.shift).kthExpOrbit k) ((o.shift).kthExpOrbit (k+1) t) t`,
    which is the IH applied with `o := o.shift`. The radius
    requirement reduces by the algebraic identity
    `o.r / 2 / 2^(k+1) = o.r / 2^(k+1+1)`, discharged by
    `pow_succ` + `ring`.

  ~80 LOC total including the definition, sanity lemmas, and the
  inductive proof. Sorry-free, lint-clean (only the in-source `show`
  warnings remained, swapped to `change` per Lean 4 linter style).

## What we advanced but didn't complete

Nothing was advanced-but-incomplete. The Nelson Step 3 target landed in
one iteration without a sorry. Steps 4 and 5 of the Nelson retirement
plan (closability of the candidate U(t), Stone-flavour reconstruction)
remain as the natural next layer; this session did not begin those.

The 3 paper-§8 permanent admissions remain at their s306 state — not
"unfinished work" but intentional open gaps preserved by policy.

## What worked / what didn't

**What worked.**

- **Reading the existing file carefully before writing.** The s443
  lemma `hasDerivAt_shift_expOrbit_general` is the k=1 case of the
  new theorem, with an essentially identical proof skeleton
  (`apply (o.shift).hasDerivAt_expOrbit_general` + radius arithmetic).
  That is the *unit* of the induction. Recognising this reduced the
  Step-3 design problem to "generalise the s443 pattern to all k via
  induction" — a transparent restatement, not a hidden invention.

- **Type-stable curried output for dependent-recursion avoidance.**
  The naive iterated-shift definition would have type
  `Σ y : H, AnalyticOrbit T y` (the basepoint changes with each shift),
  forcing dependent recursion. Defining instead `kthExpOrbit : ℕ → (ℂ → H)`
  returns a function whose type doesn't depend on the basepoint. The
  recursive call `(o.shift).kthExpOrbit k` is well-typed because
  `kthExpOrbit` is polymorphic over the basepoint and the *output*
  is type-stable. Lean's structural-recursion checker accepts it on
  the natural-number argument.

- **`induction k generalizing x o`.** Generalising the implicit `x`
  and explicit `o` lets the IH apply at the shifted orbit (basepoint
  `o.seq 1`). Without this, the IH would only quantify over the
  original orbit, and we couldn't reduce the succ case to it.

- **The `change` tactic for definitional unfolding.** Lean 4's style
  linter prefers `change` over `show` when the tactic alters the goal.
  Using `change HasDerivAt o.expOrbit ((o.shift).expOrbit t) t` in the
  base case (after Lean has the unfolded form already) makes the
  intent explicit and clears the lint warnings my first draft produced.

**What didn't work (and was bypassed).**

- **Initial draft used `show`.** Linter flagged it; trivial fix to
  `change`. Documenting because the Lean 4 linter is increasingly
  strict and the pattern recurs.

- **No reformulations needed.** The first draft of the theorem
  statement (including the radius bound `‖t‖ < o.radius / 2^(k+1)`)
  was the one that proved. This is unusual; most sessions of this
  scale require at least one statement-shape iteration. The bound's
  shape came from the s443 special case (`o.radius / 4 = o.radius / 2^2`),
  generalised by the obvious pattern.

**Errors encountered.**

- Two `show → change` lint warnings on first build (lines 2304 and
  2315 of `AnalyticVector.lean`). Standard Lean 4 style nit.
  Resolution: replace `show` with `change`. Same behaviour.

- No type-class friction. No `RCLike` vs `Complex` bridging. No
  `Nat.cast` or `field_simp` blowups. The proof composed cleanly
  because every step was a definitional unfold (cheap) or a single
  algebraic identity (one `pow_succ` + one `ring`).

## Proof patterns discovered

- **Type-stable curried output sidesteps dependent recursion.** When
  iterating a dependent map `f : A x → A (g x)` (here
  `shift : AnalyticOrbit T x → AnalyticOrbit T (o.seq 1)`), the
  basepoint shift blocks `Nat.iterate`. *But* if all you need is a
  value derived from the iterates whose type is *stable* (here
  `expOrbit : AnalyticOrbit T x → ℂ → H` — the output type `ℂ → H`
  doesn't carry the basepoint), define the derived value as a
  recursive function on ℕ with the orbit fixed externally:
  `kthVal o k = if k=0 then deriv 0 o else (f o).kthVal (k-1)`.
  Lean's structural recursion accepts this on the natural argument
  because the *function* is polymorphic over the orbit, and the
  recursive call is on a smaller k. Reusable for any Σ-typed
  iteration whose downstream consumption is in a type-stable codomain.

- **Self-similar induction over a halving constraint.** When a
  predicate P holds at depth k with constraint `‖t‖ < r / 2^(k+1)`
  and the induction step applies P at depth k via a halved-radius
  instance, the constraint composes through `r / 2 / 2^(k+1) =
  r / 2^(k+1+1)` discharged by `pow_succ` + `ring`. Reusable for any
  power-series convergence cascade where each derivation step halves
  the safe ball.

- **The "s443 is k=1 of Step 3" pattern.** When a previous session
  closed a special case k=N of a target by composition (here:
  apply Step-2 to `o.shift`), the general case is often *the same
  composition restated under an induction wrapper*. The s443 proof
  was 6 lines; the general-k proof was 8 lines plus the radius
  identity — essentially identical, plus structural-induction
  bookkeeping. Worth checking before predicting HARD.

## Difficulty calibration

- `AnalyticOrbit.hasDerivAt_kthExpOrbit`: rated HARD, actually MEDIUM —
  s450 carry-forward rated HARD ~150 LOC with named risk "Mathlib's
  `iteratedDeriv` API may not compose cleanly with bespoke
  `AnalyticOrbit.shift`".
  Actual: **MEDIUM ~80 LOC**, first-iteration closure. The named
  risk was real but bypassed by *avoiding* Mathlib's `iteratedDeriv`
  altogether and defining the iterate at the *value* level via
  `kthExpOrbit`. The pattern-discovery (type-stable curried output)
  reduced the difficulty. Calibration delta: HARD → MEDIUM.

- The s450 carry-forward's *prediction-of-risk* was honest but
  obsolete: the right move wasn't to compose with `iteratedDeriv`,
  it was to skip the abstraction. Pre-session difficulty ratings
  should treat "API X may not compose" as one option among many;
  defining a fresh API at the right semantic level is often easier
  than fighting an existing one.

## Literature

- **Nelson, *Analytic vectors*, Annals of Mathematics 70 (1959),
  572–615.** [DOI: 10.2307/1970331](https://doi.org/10.2307/1970331).
  Theorem 3 (essential self-adjointness from dense analytic vectors).
  The iterated derivative `(d/dt)^k expOrbit = ((o.shift)^[k]).expOrbit`
  is implicit in Nelson's argument that the formal power series
  `∑ ((it)^n/n!) T^n x` defines a `C^∞` curve.

- **Reed & Simon, *Methods of Modern Mathematical Physics* Vol. II
  (Academic Press, 1975), Theorem X.39.**
  [DOI: 10.1016/B978-0-12-585002-5.X5001-8](https://doi.org/10.1016/B978-0-12-585002-5.X5001-8).
  The textbook statement of Nelson's theorem; the analytic-vector
  power series convergence radius is what our `o.radius / 2^(k+1)`
  shrinkage captures.

- **Schmüdgen, *Unbounded Self-adjoint Operators on Hilbert Space*
  (Springer, 2012), Chapter 7.**
  [DOI: 10.1007/978-94-007-4753-1](https://doi.org/10.1007/978-94-007-4753-1).
  Section 7.4 on analytic vectors and their derivatives along the
  one-parameter family `t ↦ e^{itT} x`. The depth-k bound on
  `‖(d/dt)^k expOrbit‖` is what gives the analytic-vector
  density-extension argument its bite — Step 4 of our retirement
  plan will use it.

## Formalization insights

**What Lean forced us to be more precise about than the textbook.**

- **The basepoint of the k-fold shifted orbit.** Reed-Simon talks
  freely about "the k-fold orbit T^k x" without worrying about
  domain bookkeeping. In Lean, `o.shift` has type
  `AnalyticOrbit T (o.seq 1)` — a *different* type than
  `AnalyticOrbit T x` because the second type argument is the
  basepoint. Iterating `shift` forces dependent recursion on a
  Σ-type unless you exit to a type-stable codomain. Our `kthExpOrbit`
  exits to `ℂ → H`; the basepoint cancels out at the value level
  even though it's syntactically visible in the recursion.

- **`pow_succ` is `a^(n+1) = a^n * a`, not `a * a^n`.** Trivial
  but worth noting: the identity `o.r / 2 / 2^(k+1) = o.r / 2^(k+2)`
  unfolds via `2^(k+1+1) = 2^(k+1) * 2`, then `ring`. Initially I
  tried `2 * 2^(k+1)` form and had to `mul_comm` — `ring` actually
  handles both orderings, but `pow_succ` lands you in the latter.

- **`induction k generalizing x o`.** The `generalizing` clause is
  load-bearing here. Without it, the IH only quantifies over the
  *original* orbit `o`, and the succ case can't apply IH to
  `o.shift` (which has a different implicit `x`). With it, the IH
  is universal over `x` and `o`, and the succ case is a one-line
  `apply ih (o := o.shift)` followed by the radius arithmetic.

**What was surprising.**

- **The proof was shorter than the docstring.** The theorem statement
  + docstring + comments came to ~50 LOC; the actual proof tactic
  block was ~15 LOC. This inverted ratio reflects that the *idea*
  (recursive `kthExpOrbit` + induction on k composing Step-2) is
  the substantive content, and the Lean realisation is mechanical.
  In sessions where the proof is the work, the ratio is reversed.

- **`change` is sufficient for both directions of unfolding.** Both
  the base case (unfolding `kthExpOrbit 0 = o.expOrbit` and
  `kthExpOrbit 1 = (o.shift).expOrbit`) and the succ case (unfolding
  `kthExpOrbit (k+1)` and `kthExpOrbit (k+2)` both into shift-then-k
  forms) reduce by `change`. This says the definitions are
  computationally well-formed — `rfl` for each unfold step.

## In plain language
Picture a smoothly moving object: you measure its speed, then how fast that speed is changing, then how fast that change is changing, and so on. This session proved you can keep taking 'the change of the change of the change...' forever without ever hitting a snag, and that each new rate is the very same kind of smooth motion as the one before, just nudged one step along -- like opening a Russian nesting doll and finding an identically-shaped doll inside every single time. The one catch: each level of nesting is only guaranteed inside a window half as wide as the previous one, so the dolls keep shrinking even though they never run out.
Analogy confidence: 84/100

## How this connects to the mass gap

The k-th derivative of `o.expOrbit` is the analytic-vector criterion's
formal content. Nelson's theorem says: if the symmetric operator T has
a dense set of analytic vectors, T is essentially self-adjoint.
*Analytic vector* means there is a formal power series
`∑ ((it)^n/n!) T^n x` that converges absolutely in a neighbourhood of
t=0 in ℝ (or ℂ here). Step 3 — the iterated derivative — formalises
that this power series defines a `C^∞` curve through x: the k-th
derivative exists at every t in the safe ball and equals the k-fold
shifted orbit's evaluation.

Without Step 3, the candidate curve `t ↦ U(t) x` is only known to be
differentiable once (Step 2) — insufficient for the Stone-flavour
reconstruction (Step 4) that exhibits U(t) as a strongly continuous
unitary group with generator T. With Step 3, the curve is `C^∞` on a
shrinking but nonempty ball at every depth, which feeds the closability
+ density extension argument that produces the bounded unitary U(t)
defined on all of H.

Once U(t) is a strongly continuous one-parameter unitary group, Stone's
theorem (already in PhysProof, `StoneTheorem.lean`) gives U(t) = e^{itA}
for a self-adjoint A. The dense-analytic-vector hypothesis forces
A = T-bar (closure of T), so T is essentially self-adjoint —
discharging the `nelson_analytic_vector_ess_self_adjoint_axiom`.

The mass gap of the Yang-Mills Hamiltonian H_YM requires the
self-adjointness of H_YM (so that the spectral theorem produces a
well-defined spectrum and the gap is a real number). Nelson's theorem
is the textbook route to that self-adjointness from a dense core (e.g.,
smooth compactly-supported states under the lattice approximation).
This session's closure is one of the layered prerequisites for that
verification — specifically, the `C^∞`-curve regularity that the
Wightman positivity-of-energy axiom needs.

## What should happen next

With the attackable pool still empty (no new sorrys were introduced),
future iterations remain on charter §3 build-queue work:

1. **Nelson Step 4 (closability of the candidate U(t)).** With Step 3
   (iterated derivative) in hand, the candidate one-parameter family
   `t ↦ o.expOrbit t` is `C^∞` on its shrinking ball. The next layer:
   show that the partial sums are `‖·‖`-bounded by `e^{|t| · ‖seq‖ᵣ}`
   on the analytic-vector core, hence the family extends boundedly to
   a candidate unitary U(t) on all of H. ~60 LOC estimate per the
   retirement-plan docstring.

2. **Layer 1 spectral reconstruction `T = ∫ λ dE_T(λ)`.** The PVM
   stack and integral are in place; the statement that an unbounded
   self-adjoint operator reconstructs from its spectral measure has
   scaffolding in `SpectralTheorem.lean` but not full closure.
   Carry-forward from s450 names this as MEDIUM ~100-200 LOC.

3. **Layer 6 Killing-Cartan factor + faithful.** Required for
   compact-simple Lie group representation theory feeding Yang-Mills
   gauge-group structure. From the s450 carry-forward.

### Predictions for next session

- **Nelson Step 4 (closability):** MEDIUM — predict ~60–90 LOC.
  Composes the s451 iterated-derivative bound `‖kthExpOrbit k t‖` (a
  norm-bound corollary that should follow from `norm_expOrbit_le`
  applied to `(o.shift)^[k]`) with a density-extension argument on
  the analytic-vector subspace. Key risk: the density-extension
  argument might require a uniform bound on `‖(o.shift)^[k].seq n‖`
  in terms of `‖o.seq‖` and `n, k` — analogous to the Helper-2
  summability work in s448. Predict 1–2 iterations.

- **Layer 1 spectral reconstruction:** MEDIUM — predict ~100–200 LOC
  composing existing PVM scaffolding with Lebesgue DCT (per s450
  carry-forward). Key risk: the dominating function for the spectral
  approximation sequence may require named-referent measure-theoretic
  infrastructure that doesn't yet exist in PhysProof — would need a
  fresh axiom + retirement plan.

## Open questions

- **Should `kthExpOrbit_succ` be marked `@[simp]`?** Currently it's a
  plain `lemma` (no simp tag) because the `simp` set would unfold
  `o.kthExpOrbit 5` to `(o.shift).kthExpOrbit 4` to
  `((o.shift).shift).kthExpOrbit 3` to ..., which can run for a while.
  But the depth in any actual use site is bounded by what the user
  writes. The conservative choice (no `@[simp]`) is what I shipped;
  if downstream uses force `o.kthExpOrbit (k+1)` patterns to appear,
  upgrading to `@[simp]` is one line.

- **Should `kthExpOrbit` accept `o : AnalyticOrbit T x` only, or
  should there be a more abstract version `kthDeriv : (T : UnboundedOperator H) → (x : H) → AnalyticVector T x → ℕ → ℂ → H`?**
  Current version requires the user to *choose* an orbit. The
  abstract version would project out a Nonempty witness. Practical
  consumers (Stone reconstruction, density-extension) will work
  with a specific orbit, so the current version is fit. But it's
  worth noting that the analytic-vector predicate is fundamentally
  about *existence* of an orbit, not *choice* — so the consumer
  might want a `Classical.choice`-based wrapper.

- **Is the `o.radius / 2^(k+1)` safe-ball shrinkage tight?** The
  proof gets this for free from the Step-2 lemma's `‖t‖ < o.radius / 2`
  cascading through k halvings. But the *true* radius of convergence
  of the k-th derivative series may be larger (the orbit's radius
  itself, not the halved one). The Step-2 proof uses the halving for
  a safety margin in the `hasDerivAt_tsum_of_isPreconnected` setup; a
  tighter Step-2 with full radius would give a tighter Step-3 with
  full radius. Out of scope for this session — but a structural
  improvement worth noting.

---

## Sorry status changes

No sorrys were closed (the attackable pool was already empty at session
start). One new theorem and four new lemmas were added, all sorry-free
from inception:

- `AnalyticOrbit.kthExpOrbit` (def, new)
- `AnalyticOrbit.kthExpOrbit_zero` (lemma, new, simp)
- `AnalyticOrbit.kthExpOrbit_succ` (lemma, new)
- `AnalyticOrbit.kthExpOrbit_one` (lemma, new, definitional sanity)
- `AnalyticOrbit.kthExpOrbit_two` (lemma, new, definitional sanity)
- `AnalyticOrbit.hasDerivAt_kthExpOrbit` (lemma, new, headline)

Scanner counts: open sorrys still 3 (all paper-§8 permanent), done
+5 (or +6 if `kthExpOrbit` counts as a tracked declaration). The new
`assert_no_sorry` guard for `hasDerivAt_kthExpOrbit` is in place.

## Session audit (23 dimensions)

Build clean throughout (8534 jobs, full project rebuild after the new
declarations replayed from cache). Style lints clean in new code
(after `show → change` swap). The pre-existing `show` and
`flexible-simp` warnings in older parts of `AnalyticVector.lean` are
unchanged — fixing them is out of scope for this session.

Manual observations:
- No type-class friction. No coercion blowups. No tactic-state surprises.
- The recursive `def` definition was accepted by Lean's equation
  compiler on first attempt — the type-stable curried-output design
  was correct.

## Files modified

- `PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean` — added
  Step-3 section (lines 2226–2325): recursive `kthExpOrbit`, four
  sanity lemmas, headline `hasDerivAt_kthExpOrbit` with induction on
  k. Added `assert_no_sorry` guard for the new headline. ~95 LOC new
  content (def + 4 lemmas + headline + docstrings).
- `JOURNAL/session-451.md` — this file.
- `JOURNAL/session-451.svg` — hand-composed 900×300 session artwork.
- `Claude.Nature.md` — heartbeat 164 (added in the post-build phase).
