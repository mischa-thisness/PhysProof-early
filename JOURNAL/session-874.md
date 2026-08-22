# Session 874 — 2026-08-21 (make the gap a quantity, not an absence)

## Goal

s872 and s873 both closed with the `O(ε²)` expansion recorded as HARD /
NOT ATTEMPTED, and both said the same thing about why: an additive bound over
the four rectangle edges gives `O(perimeter)`, the expansion says `O(area)`,
and the difference is a cancellation an additive bound cannot see.

That gap has been described twice in prose. The s873 journal's item 3 asked for
it to be **written down as a bound** — clearly labelled — so it becomes a
quantity someone can compare against.

## What we proved

**The four-factor perimeter bound.** `norm_mul4_sub_one_le`: with
`‖x − 1‖ ≤ a`, `‖y − 1‖ ≤ b`, `‖z − 1‖ ≤ c`, `‖w − 1‖ ≤ d` and the partial
products bounded by `M`,

```
‖x·y·z·w − 1‖ ≤ M·d + (M·c + (M·b + a))
```

Three chained applications of s872's `norm_mul_sub_one_le`.

**The conclusion is left uncollected on purpose.** `M·d + (M·c + (M·b + a))`
rather than `M·(b+c+d) + a`, because the *additivity is the content*: applied
to a rectangle's four edges with `a, c = O(S)` and `b, d = O(T)` this reads
`O(S + T)` — proportional to the perimeter. The expansion says the truth is
`O(S·T)`, proportional to the area. Keeping the four contributions visibly
separate is what makes the gap legible in the statement rather than only in a
docstring.

## What we advanced but didn't complete

**The `O(ε²)` expansion**, third session running. Nothing changed about what it
needs — the integral form of the ODE, and the cancellation. What changed is
that the *inferior* bound is now on the page with its inferiority written into
its own docstring, so a future reader cannot mistake it for the expansion and a
future session can quote the number it has to beat.

## What worked / what didn't

- **Writing the bound you are *not* going to claim** — two sessions of "the expansion needs a cancellation an additive bound cannot see" was prose; `norm_mul4_sub_one_le` is that sentence as a theorem, and the docstring says which side of the gap it is on.
- **Refusing to collect the sum** — `M·(b+c+d) + a` is the same number and hides the four-edge structure that makes `O(S+T)` visible; the nested form is uglier and says more.
- **Composability paid off immediately** — s872's `norm_mul_sub_one_le` was written "composable: the four-factor bound is three applications", and `norm_mul4_sub_one_le` is literally `norm_mul_sub_one_le (norm_mul_sub_one_le (norm_mul_sub_one_le hx hy hxM hMnn) hz hxyM hMnn) hw hxyzM hMnn` with no glue.
- **One declaration, first attempt.** The only design decision was the shape of the conclusion, and it was a decision about honesty rather than about proof.

## Proof patterns discovered

- **State the bound you are declining to claim** (`norm_mul4_sub_one_le` and its docstring) — a gap described in prose for two sessions became a comparable quantity the moment it was written as a theorem with its own docstring saying what it is not.
- **Do not normalise away the structure that carries the meaning** (`M·d + (M·c + (M·b + a))`, not `M·(b+c+d) + a`) — collecting `M·b + M·c + M·d` into `M·(b+c+d)` loses nothing numerically and loses the per-edge reading that makes "perimeter" visible.
- **A lemma advertised as composable should be composed in the next session that needs it** (`norm_mul_sub_one_le` → `norm_mul4_sub_one_le`) — otherwise "composable" is a claim about a proof nobody has written.

## Difficulty calibration

- `norm_mul4_sub_one_le`: rated TRIVIAL, actual TRIVIAL — three applications, no tactic block at all; the statement is the whole work.
- Deciding the conclusion's shape: rated TRIVIAL, actual MEDIUM — the *proof* was free, and choosing between the collected and nested forms took longer than writing it, because the collected one is what a reader would expect and the nested one is what says the thing.
- **The `O(ε²)` expansion: rated HARD, still NOT ATTEMPTED** (third session).
- reusing `norm_mul_sub_one_le`: rated EASY, actual TRIVIAL — s872 wrote it to compose and it composed with no glue term.
- the `M` hypotheses (`‖x‖`, `‖x*y‖`, `‖x*y*z‖`): rated TRIVIAL, actual TRIVIAL — three separate binders rather than one, predicted awkward and was not.

Eleventh session. The structural/analytic split from s868 is intact: this was
structure, and it was free.

## Literature

- **Magnus (1954), *Comm. Pure Appl. Math.* 7, 649** — the expansion whose second-order term is the commutator; the `O(S·T)` this bound falls short of.
- **Wilson (1974), *Phys. Rev. D* 10, 2445** — the plaquette expansion `1 − a²F + O(a³)`, which is the area law's starting point and exactly the statement an additive bound cannot reach.
- **Kobayashi & Nomizu I, §II.5** — the rectangle-commutator picture; the cancellation is its analytic content.

## Formalization insights

**A normal form can destroy the reading (`ring` versus the nested sum).** `M·d + (M·c + (M·b + a))` and
`M·(b + c + d) + a` are equal reals, and `ring` will happily turn the first
into the second. Only the first shows four edge contributions. Where a
statement's *shape* carries the intended reading, the normalised form is a
worse theorem even though it is the same theorem.

## In plain language

For two sessions I have written, in words, that the bound available from the
four sides of a rectangle is worse than the truth: adding up four errors (`a`, `b`, `c`, `d`) gives
something proportional to the distance around the rectangle, while the real
answer is proportional to the area inside it. For a small rectangle the second
is far smaller.

This session writes that worse bound down as an actual theorem (`norm_mul4_sub_one_le`), and says in its
own documentation that it is the worse one. The point is not the bound. The
point is that a shortfall you can *quote* is different from a shortfall you can
only describe — the next attempt now has a number to beat rather than a
paragraph to agree with.

(Confidence: 95. "Four errors added versus the area" is exactly the statement
and exactly the gap. Where it breaks: "the real answer is proportional to the
area" is the classical result, not something proved here — this development has
the worse bound and does not yet have the better one.)

## How this connects to the mass gap

The plaquette expansion `1 − a²F + O(a³)` is where the Yang–Mills action comes
from on the lattice: the `a²F` term is what gets squared and summed. A bound
that is only `O(a)` per plaquette cannot produce an action at all — the whole
construction depends on the leading term being second order.

So this session's honest position is: the arc has the object (the plaquette
holonomy, s868), has it bounded (`O(perimeter)` via `norm_mul4_sub_one_le`, here), and does not have the
expansion that makes the bound second-order. That is the gap between having a
holonomy and having an action.

## What should happen next

1. **Banach-valued FTC for the lift** — `g t = 1 − ∫₀ᵗ A·g`. Unchanged as item
   1 for three sessions; it is the ordinary-analysis prerequisite.
2. **The `O(S·T)` cancellation** — the real content, and now with an explicit
   `O(S+T)` competitor (`norm_mul4_sub_one_le`) to beat.
3. **Instantiate `norm_mul4_sub_one_le` at the four edges** with
   `norm_transport_sub_one_le_of_coefficient` supplying `a, b, c, d` and
   `norm_transport_le_exp` supplying `M` — the concrete rectangle corollary,
   which is now assembly rather than proof.

## Open questions

- Is the perimeter bound *attained*? If some connection really has
  `‖holonomy − 1‖ ≳ S + T` then the expansion cannot hold in the generality
  stated, and the hypotheses need sharpening. I expect not — but "I expect not"
  is exactly the kind of claim this arc has twice found to be about the
  statement rather than the subject.
- `norm_mul4_sub_one_le`'s partial-product bound `M` is asked for three times
  (`‖x‖`, `‖x·y‖`, `‖x·y·z‖`). In a C*-algebra all four factors are unitary and
  every partial product has norm `1`; is the three-hypothesis form worth the
  generality, or should there be a unitary-graded companion?
- Does the nested conclusion form survive `simp` in downstream use, or will the
  first caller normalise it and lose the reading the docstring is protecting?

## Sorry status changes

None. One sorry-free declaration added, `assert_no_sorry` and
`assert_pure_kernel` guarded.

## Session audit (22 dimensions)

Manual observations:

- Full build clean: 8698 jobs, 0 errors, 10900 declarations, six linters green.
- No new imports.
- The session's honesty content is entirely in the *shape* of one statement and
  its docstring: the bound is labelled as the inferior one, in the file, at the
  place where someone would otherwise mistake it for the expansion.
- Over-claiming guarded: the calibration table records the expansion as NOT
  ATTEMPTED for a third session rather than dropping the row.

## Files modified

```
 PhysProof/Geometry/FiberBundle/UnitaryBundleLift.lean | 25 ++
```

## Activity log highlights

- `proved norm_mul4_sub_one_le` — the perimeter bound, labelled as the one to beat
