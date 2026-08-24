# Session 883 — 2026-08-24 (a bound that never gets small is a statement about nothing)

## Goal

s881 and s882 delivered the `O(ε²)` expansion and filled in its constants. Both
journals asserted that "every term of the `prodErr` tower is `O(ε²)` or
smaller" — by inspection, in prose.

The right-hand side of `norm_squareHolonomy_sub_one_le` is a three-deep
`prodErr` tower over `Real.exp (P.bd · ε)`. Asserting it vanishes with `ε` is
exactly the kind of claim this arc has repeatedly found to be about the
statement rather than the subject.

## What we proved

**`squareBound C nrm L ε`** — the theorem's right-hand side, named as a
function of the side length. `squareHolonomy_bound_eq` ties the two by `rfl`,
so nothing below requires re-reading the tower.

**`squareBound_zero`** — the bound is exactly `0` at `ε = 0`. Every term
carries at least one factor of `ε`, so the whole tower collapses; `simp` with
`prodErr` unfolded does it.

**`continuous_squareBound`** — a polynomial in `ε` and `Real.exp (C·ε)`;
`fun_prop` after unfolding.

**`tendsto_squareBound_zero`** — therefore the bound tends to `0` as the square
shrinks. That is what makes `norm_squareHolonomy_sub_one_le` a statement about
small squares rather than a true inequality that never bites.

## What we advanced but didn't complete

**The rate.** This establishes `o(1)`, not `Θ(ε²)`. Every term visibly carries
at least two factors of `ε` — `m = C·ε` twice, or `r` which is `O(ε²)` on its
own — so the second-order rate is there to be extracted, and extracting it is a
separate statement about `squareBound / ε²` having a finite limit.

Saying "`O(ε²)`" in a journal and proving `o(1)` in Lean is precisely the gap
this session was opened to notice, and it is now one step narrower rather than
closed.

**Identifying the second-order term as `−ε²·F`** — unchanged, HARD, the next
arc.

## What worked / what didn't

- **Naming the right-hand side before reasoning about it** — `squareBound` plus one `rfl` lemma means the vanishing proof never mentions `prodErr` and the theorem never changes. Same move as s880's `prodErr` itself, one level up.
- **`fun_prop` after `unfold`** — the bound is a composite of `Real.exp`, products and sums; the automation handles it once the definitions are transparent.
- **The `@[simp]` on `squareBound_zero`** — it is the kind of fact a later instantiation will want silently.
- **Checking a claim the previous two journals asserted** — s881 and s882 both said "every term is `O(ε²)` or smaller" as an observation. It is true, and now one third of it is a theorem.
- **First attempt.** Twenty-first session.

## Proof patterns discovered

- **An estimate is only an estimate if it vanishes** — a bound that is true and never small is indistinguishable, in use, from having no bound. Proving the limit is the cheapest possible check that the tower was assembled right.
- **Prove the weakest honest version and name the gap** — `o(1)` is what falls out of continuity; `Θ(ε²)` needs a quotient argument. Claiming the second in a journal while proving the first is the failure mode, and the fix is to write both down.
- **A `rfl` bridge lets a definition be introduced without touching the theorem** — `squareHolonomy_bound_eq` means `norm_squareHolonomy_sub_one_le`'s statement is untouched and its right-hand side is now a named object.

## Difficulty calibration

- `squareBound` + `squareHolonomy_bound_eq`: rated TRIVIAL, actual TRIVIAL — a definition and an `rfl`.
- `squareBound_zero`: rated EASY, actual TRIVIAL — `simp [squareBound, prodErr]`.
- `continuous_squareBound`: rated MEDIUM, actual TRIVIAL — `unfold; fun_prop`.
- `tendsto_squareBound_zero`: rated EASY, actual EASY — `ContinuousAt` rewritten through the value at `0`.
- **The rate (`squareBound / ε²` bounded): rated MEDIUM, NOT ATTEMPTED.**
- **Identifying the second-order term as `−ε²F`: rated HARD, NOT ATTEMPTED.**

Twenty-first session. Nothing here was hard; the session's value is that it
converted an assertion made twice in prose into a theorem, and named precisely
what part of the assertion is still prose.

## Literature

- **Wilson (1974)** — the plaquette expansion is an asymptotic statement in the lattice spacing; a bound that does not vanish would not support a continuum limit.
- **Kobayashi & Nomizu I, §II.5** — the rectangle-commutator identity is a statement about the limit, which is why the vanishing is the minimum sanity condition.

## Formalization insights

**`fun_prop` handles `exp`-and-polynomial composites once definitions are
unfolded.** `unfold squareBound prodErr; fun_prop` discharges continuity of a
three-deep tower; without the unfold it cannot see through the definitions.

**A `rfl` bridge is the cheap way to introduce a name after the fact.** The
alternative — editing `norm_squareHolonomy_sub_one_le` to use `squareBound` —
changes a landed statement for presentational reasons. The bridge lemma costs
one line and leaves the theorem alone.

## In plain language

The last two sessions produced a bound and asserted, in words, that it gets
small when the loop gets small. That assertion is the whole point of the bound:
a limit on how much the arrow can turn, which does not shrink as the loop
shrinks, tells you nothing at all.

This session checks it. The bound is exactly zero for a loop of zero size, and
it varies continuously, so it does shrink to nothing.

What is still an assertion rather than a check: *how fast* it shrinks. The
claim has always been "like the area" — like the side length squared — and what
is proved is only "it goes to zero". Every ingredient for the stronger version
is visible in the formula; nobody has written the argument.

(Confidence: 96. "Zero at zero, continuous, therefore vanishing" is exactly the
three theorems. Where it breaks: nothing — the plain-language version is if
anything *weaker* than the Lean, since it does not say the bound is a named
object that later work can reason about.)

## How this connects to the mass gap

The continuum limit of a lattice gauge theory takes the spacing to zero and
needs the per-plaquette error to vanish with it. A non-vanishing bound would
mean the discretisation never converges, whatever else is true.

Scope: this is the minimum condition, proved. It is not the rate, and the rate
is what makes the action finite.

## What should happen next

1. **The rate** — `squareBound C nrm L ε / ε²` is bounded as `ε → 0`. Every
   term carries two factors of `ε`; the argument is division and a limit.
2. **Identify the second-order term as `−ε²·F`** — the next arc, HARD.
3. **Multiplicativity under subdivision** — untouched.

## Open questions

- How loose is the bound in absolute terms? At `constPlanar quatI quatJ` with
  `ε = π/2` the exact answer is `‖−1 − 1‖ = 2` (s865), and the tower there is
  `C = 1`, `nrm = 1`, `L = 0`, giving `r = e^{π/2}(π/2)² ≈ 11.9` and a total
  well over `100`. So the bound is vacuous at the one point with an exact
  answer — it is asymptotic, and `π/2` is not small. Worth stating in Lean?
- Is `L = 0` admissible for `constPlanar`? The components are constant, so
  `‖A₁ σ t − A₁ σ t'‖ = 0 ≤ 0·|t − t'|` — which would make the first half of
  the bound vanish identically and recover `constPlanar_firstOrderTerm = 0`
  (s877) by a second route. A cheap cross-check not yet written.
- `squareBound` takes `nrm` as a parameter rather than `‖(1 : 𝔸)‖` directly,
  so it is algebra-agnostic. Is that the right generality, or should it be a
  `PlanarConnection` method?

## Sorry status changes

None. Five sorry-free declarations added (one `def`, four theorems), all
`assert_pure_kernel` guarded and the four theorems `assert_no_sorry` guarded.

## Session audit (22 dimensions)

Manual observations:

- Full build clean: 8700 jobs, 0 errors, 11028 declarations, six linters green.
- No new imports.
- **The session exists because two previous journals asserted something in
  prose.** s881 and s882 both wrote "every term is `O(ε²)` or smaller" as an
  observation; a third of that is now a theorem and the remaining two thirds
  are named as NOT ATTEMPTED with a difficulty rating.
- Over-claiming guarded: the docstring states that this establishes `o(1)` and
  not the rate, in the same paragraph that says the rate is available.
- Cross-session: close-out gate (hold until `dashboard/` and `tests/` are clean)
  honoured at s882 and the resulting commit `da1ac4e6c` swept nothing foreign —
  first clean close-out since the gate was agreed.

## Files modified

```
 PhysProof/Geometry/FiberBundle/UnitaryBundleLift.lean | 78 ++
```

## Activity log highlights

- `proved tendsto_squareBound_zero` — the bound vanishes, so the estimate is an estimate
