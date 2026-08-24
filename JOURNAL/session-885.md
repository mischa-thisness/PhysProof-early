# Session 885 — 2026-08-24 (the constant is the same tower)

## Goal

s884 proved that one product step preserves second order and left the constants
as "arithmetic, named not claimed". s883 had named the gap before that: `o(1)`
in Lean, `O(ε²)` in the s881 and s882 journals.

This session does the arithmetic, and the arithmetic turned out to have a shape.

## What we proved

**`prodErr_le_of_le'` — the composable form.** s884's version required the same
`K₁, K₂` on both sides, which cannot compose: the accumulated first-order size
grows `K₂ → 2K₂ → 3K₂` at each nesting. This takes four independent constants,
and its conclusion is

```
prodErr rA mA rB mB ≤ prodErr KA₁ KA₂ KB₁ KB₂ · ε²
```

**The bounding constant is `prodErr` of the bounding constants.** That is not a
coincidence: `prodErr` is bilinear in exactly the way the estimate is, so the
second-order coefficient of a product step is the same expression applied to
the coefficients.

**`squareBound_le` — the rate, instantiated.** With `K₁ = C²·nrm·e^C` bounding
each edge remainder (the `e^{Cε} ≤ e^C` step is where `ε ≤ 1` is used) and
`K₂ = C` each first-order size, three applications give

```
squareBound C nrm L ε ≤ (2L + prodErr (prodErr (prodErr K₁ K₂ K₁ K₂) 2K₂ K₁ K₂) 3K₂ K₁ K₂) · ε²
```

on `ε ∈ [0, 1]`. The coefficient is `squareBound`'s own shape evaluated at the
coefficients — the tower reproduced one level up.

**`prodErr_nonneg`**, needed to feed one step's output into the next as a
remainder.

**What this closes.** The `O(ε²)` claim of s881 and s882 was an observation
about a formula; s883 proved only `o(1)` and said so; this is the theorem.

## What we advanced but didn't complete

**Identifying the second-order term as `−ε²·F`** — unchanged, HARD, the next
arc. The expansion's *magnitude* is now fully controlled; its *content* is not.

## What worked / what didn't

- **Generalising rather than patching** — s884's lemma failed to compose, and the fix was four independent constants rather than a `max` over two. The `max` version would have worked and would have hidden the structure.
- **Letting the conclusion find its own shape** — I wrote the six-term bound out, noticed it was `KB₁ + KA₁ + KA₂KB₂ + KA₂KB₁ + KA₁KB₂ + KA₁KB₁`, and recognised `prodErr`'s own definition. Stating it that way made the three-fold instantiation legible instead of a degree-4 polynomial.
- **`le_of_eq (by ring)` for the accumulated sizes** — `C·ε + C·ε ≤ (C+C)·ε` is an equality; no monotonicity needed.
- **Hand-built `mul_nonneg` chains where `positivity` could not help** — `positivity` does not read hypotheses, so `0 ≤ C·(C·(nrm·e^{Cε})·ε)·ε` needed the nesting written out by hand from `hC`, `hnrm`, `hε0`.
- **Both theorems first attempt.** The session was arithmetic and the arithmetic was clean once the shape was seen.

## Proof patterns discovered

- **A lemma that cannot compose is under-generalised, not wrong** — s884's same-constant form is true and useless one level up; four constants cost nothing and make the nesting exact.
- **Let the bound's shape mirror the object's** — `prodErr` bounding `prodErr` is not decoration: it makes a three-deep instantiation readable and it is *why* the constants nest correctly.
- **`positivity` cannot use hypotheses** — for `0 ≤ x` where `x` is a product of variables known nonneg only from context, write the `mul_nonneg` nesting by hand.

## Difficulty calibration

- `prodErr_le_of_le'`: rated EASY, actual EASY — s884's proof with four constants substituted; first attempt.
- `prodErr_nonneg`: rated TRIVIAL, actual TRIVIAL — `unfold; positivity` (no hypotheses needed, all inputs are explicit binders).
- `squareBound_le`: rated MEDIUM, actual MEDIUM — three nested applications with twelve side conditions each; the work was bookkeeping, and it was real bookkeeping.
- **Identifying the second-order term as `−ε²F`: rated HARD, NOT ATTEMPTED.**
- recognising `prodErr` in the six-term bound: rated TRIVIAL, actual EASY — predicted a degree-4 polynomial to carry around, actual a three-deep application of a function already in the file.

Twenty-third session. The `O(ε²)` arc is now complete as an *estimate*: the
expansion exists (s881), its constants come from the connection (s882), it
vanishes (s883), one step preserves the order (s884), and the rate is explicit
(s885). Everything after this is about *content*, not magnitude.

## Literature

- **Wilson (1974), *Phys. Rev. D* 10, 2445** — `1 − a²F + O(a³)`; the rate with an explicit constant is what a continuum-limit argument consumes.
- **Landau / Bachmann order notation** — `prodErr_le_of_le'` is `O(ε²)·O(1) + O(ε)·O(ε) ⊆ O(ε²)` with the implied constant made explicit and, unusually, *structural*.
- **Kobayashi & Nomizu I, §II.5** — the rectangle-commutator identity, whose content half remains.

## Formalization insights

**Recognising your own definition in a bound's right-hand side.** The six terms
`KB₁ + KA₁ + KA₂KB₂ + KA₂KB₁ + KA₁KB₂ + KA₁KB₁` are literally
`prodErr KA₁ KA₂ KB₁ KB₂`. Writing the conclusion that way turned a
degree-4 polynomial into a three-deep application of one function, which is the
difference between a theorem a caller can use and one they must re-derive.

**`positivity` is syntactic and hypothesis-blind.** It proves `0 ≤ x²` and
`0 < exp y` from the expression alone; it cannot use `hC : 0 ≤ C` from context.
Products of context-nonneg variables need `mul_nonneg` written out.

## In plain language

The bound on a small square is built by applying one rule three times. Earlier
sessions showed it shrinks to nothing, then that the rule never worsens the
order. What was left was to actually add up the constants and say how large the
bound is.

Doing that turned up something nicer than a number: **the constant has the same
shape as the bound**. The rule that combines two quantities also combines their
sizes, in the same way — so the answer for three steps is the same three-step
expression, with prices in place of quantities.

Which means the claim "it shrinks like the area" is now a theorem with a
formula attached, rather than an observation about how a formula looks.

(Confidence: 95. "Constant has the same shape" is exactly
`prodErr rA mA rB mB ≤ prodErr KA₁ KA₂ KB₁ KB₂ · ε²`. Where it breaks: "prices
in place of quantities" suggests an exact substitution, and it is an
*inequality* — the constants bound, they do not equal.)

## How this connects to the mass gap

A continuum limit sums roughly `a⁻⁴` plaquettes, so it needs the per-plaquette
error to be `O(a²)` with a constant controlled by the connection — not merely
`o(1)`, and not with an unquantified constant. That is now proved, with the
constant explicit in `C` (the coefficient bound), `nrm` and `L`.

Scope: magnitude only. The second-order term is bounded and not identified;
there is still no `F`.

## What should happen next

1. **Identify the second-order term as `−ε²·F`** — the next arc, HARD, and the
   only thing between this development and the field strength.
2. **Multiplicativity under subdivision** — untouched, and what a continuum
   limit needs after the per-plaquette estimate.
3. **A numeric sanity check** — instantiate at `constPlanar quatI quatJ`,
   `ε = π/2` (where `rectHolonomy_quatI_quatJ` gives the exact `−1`) and see how
   loose the tower is. Expected: very. Worth knowing by how much.

## Open questions

- The constant is a three-deep `prodErr` in `K₁ = C²·nrm·e^C` and `K₂ = C`.
  Expanded it is degree-4 in `K₁, K₂`; is the true constant anywhere near that,
  or is the nesting paying four times for the same cancellation?
- `squareBound_le` needs `ε ≤ 1`. Is there a version with `ε ≤ ε₀` carrying
  `ε₀` into the constant, for a caller who wants a fixed lattice spacing?
- `prodErr_le_of_le'` has twelve hypotheses, nine of them nonnegativity. Would
  a bundled "second-order datum" structure (`r, m, K₁, K₂` with the four
  nonnegativity and two bound facts) make the three-fold instantiation shorter,
  or is that the premature packaging s868 declined?

## Sorry status changes

None. Three sorry-free declarations added, all `assert_no_sorry` and
`assert_pure_kernel` guarded.

## Session audit (22 dimensions)

Manual observations:

- Full build clean: 8700 jobs, 0 errors, 11032 declarations, six linters green.
- No new imports.
- Over-claiming guarded: the journal states in three places that this completes
  the arc as an *estimate* and that the second-order term is still bounded
  rather than identified.
- The s883 gap is explicitly closed and named as closed: `o(1)` → `O(ε²)` with
  an explicit constant, so the s881/s882 prose claim is now a theorem.
- Emits run under `timeout` (caller-side mitigation for
  `prop-2026-08-24-002`), and close-outs use a watchdog that kills `emit.sh`
  children older than a minute.

## Files modified

```
 PhysProof/Geometry/FiberBundle/UnitaryBundleLift.lean | 105 ++
```

## Activity log highlights

- `proved squareBound_le` — the rate, with the constant turning out to be the same tower
