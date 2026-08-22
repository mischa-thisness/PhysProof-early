# Session 880 — 2026-08-21 (name the per-step fee)

## Goal

s879 built the assembly primitive: a product bound that *carries* the
first-order terms instead of absorbing them. Four edges need three
compositions of it. This session does the composition.

## What we proved

**`prodErr`** — the error budget of one product step, named:

```
prodErr rA mA rB mB = rB + rA + mA·mB + mA·rB + rA·mB + rA·rB
```

Without the name, the four-fold bound is a forty-term expression in which
nobody can see that it is three nested applications of one rule. With it, the
conclusion reads as what it is.

**The four-fold assembly.** `norm_mul4_sub_one_sub_add_le`:

```
‖x·y·z·w − (1 + (X + Y + Z + W))‖
  ≤ prodErr (prodErr (prodErr rx mx ry my) (mx+my) rz mz) (mx+my+mz) rw mw
```

Three applications of s879's primitive, each folding the accumulated
first-order term into the next product's `X`, with `‖X+Y‖ ≤ mx+my` and
`‖X+Y+Z‖ ≤ mx+my+mz` from `norm_add_le`.

**Why this is the shape of the expansion.** Instantiated at a rectangle's four
edges, `X + Y + Z + W` is `PlanarConnection.firstOrderTerm` (up to the two
`star` sign flips of s878), which `norm_firstOrderTerm_le` (s877) bounds by
`O(S·T)`. Every term inside `prodErr` is a product of two first-order
quantities, hence also second order. **Both halves are second order** — which
is the `O(ε²)` statement.

## What we advanced but didn't complete

**The instantiation**, and it is the last step. What remains is to feed the
four concrete edges in: `norm_transport_sub_first_order_le` (s876) for bottom
and right, `norm_star_transport_sub_first_order_le` (s878) for top and left,
`norm_transport_le_exp` (s873) for the four `m`s, and then match
`X + Y + Z + W` against `firstOrderTerm`'s `(∫₀ˢ …) − (∫₀ᵀ …)` shape.

That match is the part that can go wrong: four signs, two of them flipped by
`star`, and a reassociation. It is bookkeeping, and the journal has said so
for four sessions; saying it again is not the same as having done it.

## What worked / what didn't

- **Naming the step budget before composing** — `prodErr rA mA rB mB` turns an unreadable conclusion into a legible one, and the proof of the four-fold version is five lines because each step's bound is a term rather than an expression.
- **Folding the accumulated first-order term into the next `X`** — the composition works because the primitive is stated with *arbitrary* `X`, so `X+Y` can play that role at the second step. That was not deliberate design in s879; it fell out of stating the primitive generally.
- **`norm_add_le` for the accumulated `m`s** — `‖X+Y‖ ≤ mx+my` and `‖X+Y+Z‖ ≤ mx+my+mz` are the only extra ingredients `norm_mul4_sub_one_sub_add_le` needs.
- **First attempt, no build cycle.** Seventeenth session in a row where the work was upstream of the proof.

## Proof patterns discovered

- **Name the per-step quantity before composing steps** (`prodErr`, not the expanded sum) — the alternative is a conclusion whose *shape* (three nested applications) is invisible, which makes it unusable and unreviewable even though it is correct.
- **State a primitive with arbitrary parameters and composition comes free** — `norm_mul_sub_one_sub_add_le`'s `X` was never meant to be an accumulator, and `X + Y` works as one at the second step because nothing in the statement assumed otherwise.
- **"It is bookkeeping" is a claim, not a completion** — four sessions have now described the instantiation as mechanical. It is still not written, and the sign matching is exactly where a mechanical step stops being one.

## Difficulty calibration

- `prodErr` (the definition): rated TRIVIAL, actual TRIVIAL — but it is the reason the next theorem is readable, which is not a trivial contribution.
- `norm_mul_sub_one_sub_add_le'`: rated TRIVIAL, actual TRIVIAL — the same lemma with the bound named.
- `norm_mul4_sub_one_sub_add_le`: rated EASY, actual EASY — first attempt; two `norm_add_le` chains and three applications.
- **The instantiation at the four edges: rated MEDIUM, NOT ATTEMPTED** — downgraded from HARD, because every ingredient exists and only the sign matching is left.

Seventeenth session. The `O(ε²)` expansion's difficulty rating has now moved
HARD → MEDIUM for the first time in nine sessions, which is the first honest
sign that it is close rather than merely being approached.

## Literature

- **Dyson (1949)** — the composition is the iterated form; `prodErr` collects the second-order kernel.
- **Magnus (1954)** — where `X·Y` terms resum into a commutator; visible here as the `mA·mB` term of each `prodErr`.
- **Kobayashi & Nomizu I, §II.5** — the rectangle-commutator identity, whose analytic proof is this composition instantiated.

## Formalization insights

**A named intermediate quantity can be the difference between a usable theorem
and a correct one.** The four-fold bound without `prodErr` is the same
inequality; with it, a reader can see the recursion and a caller can compute the
budget step by step. Naming is not cosmetic when the alternative is a
forty-term expression.

**Generality in a primitive buys composition for free.**
`norm_mul_sub_one_sub_add_le` takes `X` and `Y` as arbitrary elements of `𝔸`; nothing
required them to be "the first-order term of a factor". That is why `X + Y` can
be substituted at the next step without a new lemma.

## In plain language

If four steps each cost you something, and you want to know the total, you have
two choices: write out the total as one long sum, or name what one step costs (`prodErr`)
and say "three of those, nested".

The second is the same number and a completely different object. You can read
it. You can check it. You can see that it is the same rule applied repeatedly
rather than an arbitrary expression that happens to be right.

This session names the per-step cost and composes it four times, so the
statement about the whole rectangle now has the first-order effects of all four
sides visible in it — which is the prerequisite for saying that they cancel.

(Confidence: 95. "Name the step, compose three times" is exactly what the
theorem is. Where it breaks: "cost" suggests the terms add up, and the point is
that some of them *subtract* — the metaphor cannot carry the cancellation it is
setting up.)

## How this connects to the mass gap

Each `prodErr` contains an `mA·mB` term, and at the rectangle those are the
products of the edges' first-order terms — the place where `X·Y` and `Y·X`
appear separately and their difference is the commutator, the non-abelian half
of `F`.

Scope: the terms are now present in a statement about the four-fold product.
Nothing here extracts the commutator, and the instantiation that would put real
integrals in those slots is not written.

## What should happen next

1. **Instantiate at the four edges.** Every ingredient exists; the work is four
   sign choices and one reassociation.
2. **State the headline**: for a square of side `ε`,
   `‖rectangleHolonomy − 1‖ ≤ K·ε²`.
3. **Extract the commutator** from the `mA·mB` slots.

## Open questions

- `prodErr rA mA rB mB` is not symmetric in its two argument pairs (`rB + rA + mA·mB + mA·rB +
  rA·mB + rA·rB`), which reflects the non-commutativity — but is the asymmetry
  real or an artifact of which factor was expanded first? For the rectangle it
  will not matter (all four are bounded the same way), but a symmetric version
  might compose more cleanly.
- Should there be an `n`-fold version by induction rather than a hand-written
  four-fold one? For lattice refinement — many plaquettes — the answer is
  probably yes, and the four-fold version would become its `n = 4` case.
- The bound's *order* is what matters, but its *value* is now computable. Is it
  worth an instantiated numeric example (say `constPlanar quatI quatJ` at
  `S = T = π/2`, where `rectHolonomy_quatI_quatJ` gives the exact answer `−1`) as a sanity check that the budget is not absurdly loose?

## Sorry status changes

None. Three sorry-free declarations added, all `assert_no_sorry` (the two
theorems) and `assert_pure_kernel` (all three) guarded.

## Session audit (22 dimensions)

Manual observations:

- Full build clean: 8698 jobs, 0 errors, 10911 declarations, six linters green.
- No new imports.
- Over-claiming guarded: the "what we advanced" section names the sign matching
  as the place a mechanical step stops being mechanical, rather than repeating
  "it is bookkeeping" for a fifth time without qualification.
- The expansion's difficulty rating moved HARD → MEDIUM, recorded in the
  calibration table with the reason.

## Files modified

```
 PhysProof/Geometry/FiberBundle/UnitaryBundleLift.lean | 45 ++
```

## Activity log highlights

- `proved norm_mul4_sub_one_sub_add_le` — name the per-step fee and the four-step total becomes readable
