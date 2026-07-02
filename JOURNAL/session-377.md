# Session 377 — 2026-04-30 (Path A iter 11: `uniformPLApprox_at_one` closes the named gate)

## Goal

Close the named gate from heartbeat 142 — the right-knot identity
`uniformPLApprox K 1 = 1` for arbitrary K — with a focused
arithmetic-only iteration. The s366-375 ten-iteration arc had
assembled 12 sorry-free helpers building toward this lemma; cascade #4
in s375 reverted on the variable-K arithmetic-series step (~80 LOC of
inline arithmetic, `Nat.cast_div` argument order + `Finset.sum_add_distrib`
unsolved goal).

This session attacks the same target with one structural pivot: the
arithmetic-series step is factored into an auxiliary lemma parameterized
by abstract `n` and `D`. The cascade modes that defeated four prior
inline attempts dissolve once the arithmetic is closed in a clean
abstract context first.

**Outcome:** 1 of 1 targets proved sorry-free. Single-attempt success.

## What we proved

**`uniformPLApprox_at_one`** (~30 LOC main + ~12 LOC auxiliary)
— PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean:2836

```lean
@[simp] lemma uniformPLApprox_at_one (K : ℕ) :
    Yarotsky.uniformPLApprox K 1 = 1 := by
  rw [uniformPLApprox_eq_plReluSum]
  rw [Yarotsky.plReluSum_above_thresholds _ _ _
      (fun p hp => (yarotskyTerms_thresholds_in_unit K p hp).2)]
  rw [yarotskyTerms_at_one_sum_finset]
  have hpow_pos : (0 : ℝ) < (2 : ℝ) ^ K := by positivity
  have hpow_ne : (2 : ℝ) ^ K ≠ 0 := ne_of_gt hpow_pos
  have hpow_one_le : (1 : ℕ) ≤ 2 ^ K := Nat.one_le_two_pow
  have hcast : ((2 ^ K - 1 : ℕ) : ℝ) = (2 : ℝ) ^ K - 1 := by
    rw [Nat.cast_sub hpow_one_le]; push_cast; ring
  rw [← Finset.mul_sum]
  rw [aux_sum_one_minus_succ_div _ _ hpow_ne]
  rw [hcast]
  field_simp
  ring
```

**`aux_sum_one_minus_succ_div`** (private, ~12 LOC)
— PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean:2808

```lean
private lemma aux_sum_one_minus_succ_div (n : ℕ) (D : ℝ) (hD : D ≠ 0) :
    ∑ j ∈ Finset.range n, (1 - ((j : ℝ) + 1) / D)
    = (n : ℝ) - (n : ℝ) * ((n : ℝ) + 1) / (2 * D) := by
  induction n with
  | zero => simp
  | succ m ih =>
    rw [Finset.sum_range_succ, ih]
    push_cast; field_simp; ring
```

## What worked

The factorization pattern: instead of attempting the arithmetic
inline (where the variable `2^K - 1` mixes Nat and Real coercions
around `Finset.sum_range_id` and `Finset.mul_sum`), prove the
arithmetic identity in an abstract context with parameter `n : ℕ`
and parameter `D : ℝ ≠ 0`. Then apply the abstract identity once
in the main proof.

The induction step in `aux_sum_one_minus_succ_div` closes by
`push_cast; field_simp; ring` — three primitives that compose
cleanly when the AddGroupExpr has no nested Nat/Real interactions
beyond a single `m + 1` cast.

Cascade-mitigation rules from s368/s371/s373/s375 paid off:

- **Auxiliary induction lemma** instead of inline `Finset.sum_range_id`.
- **`Finset.mul_sum` (forward direction)** to pull `(2/2^K)` out of the sum BEFORE applying the aux.
- **`Nat.cast_sub` bridge** (`hcast`) as a separate hypothesis, not inlined.
- **`field_simp; ring`** as the final closing primitive.

Each rule absorbed one cascade failure mode from the s366-375 arc.

## What didn't

Nothing this iteration. The first attempt landed sorry-free. This is
the s366-375 arc's payoff — every prior iteration had factored the
proof into smaller pieces, and today's iteration is the assembly.

## Proof patterns discovered

**Auxiliary induction lemma extraction**: when a Finset arithmetic
over a let-bound natural variable like `2^K - 1` cascades, factor
the arithmetic into a lemma parameterized by abstract `n` and `D`.
The cascade modes (`Nat.cast_div` argument order, `Finset.sum_sub_distrib`
unsolved, `field_simp` normalization tax) all dissolve when the
arithmetic is closed in a clean abstract context first. The
`aux_sum_one_minus_succ_div` is the canonical example: `∑ j ∈ range n,
(1 - (j+1)/D) = n - n(n+1)/(2D)` — a clean Σⱼ identity over ℝ that
specializes to any `n` and any nonzero `D`.

This pattern is reusable for the upcoming `uniformPLApprox_at_knot
K j` lemma, which will need a similar arithmetic-series identity for
the active set `i ∈ {0, ..., j-1}`.

## Difficulty calibration

`uniformPLApprox_at_one`: predicted MEDIUM (60-150 LOC across multiple iterations after 4 cascade attempts), actually EASY-MEDIUM (~50 LOC
in a single iteration once factored). The naive estimate was wrong
because every prior iteration had assembled a piece of the toolkit;
the remaining work was a single bridge + a single arithmetic identity.

The lesson: when a target survives 4+ cascade attempts, the next
attempt's effort is much smaller than the cumulative cost — the
prior iterations have done most of the work.

## Literature

Yarotsky 2017 — *Error bounds for approximations with deep ReLU networks*,
Neural Networks 94, pp 103–114, https://doi.org/10.1016/j.neunet.2017.07.002.
The depth-K piecewise-linear hierarchy approximating `x²` on `[0,1]`
is from §3.1 (the squaring construction); the right-knot identity
`uniformPLApprox K 1 = 1` is stated implicitly in Yarotsky's §3.1
construction (the PL function passes through the corner points of
`x²`) but proving it formally for variable K required the s366-377
arc's structural decomposition.

## Formalization insights

What Lean forced: the arithmetic-series identity `∑ j ∈ range n, (j+1)
= n(n+1)/2` is "trivially true" in ordinary mathematical practice, but
the Lean proof requires care around (a) the `2^K - 1` Nat-to-Real cast,
(b) the Σ-linearity vs `Finset.sum_sub_distrib` (which doesn't always
fire with the expected normal form), and (c) the `field_simp`
normalization that needs `D ≠ 0` hypotheses fed at the right point.

What was surprising: factoring the arithmetic into an abstract
parameterized lemma made `field_simp; ring` close in one shot. The
inline cascade attempts were defeated not because the math was wrong,
but because the elaborator's choices for typeclass resolution and
normalization vary by the surrounding context. An abstract context
removes the variability.

## In plain language
Picture approximating a smoothly curved skate ramp shaped like y = x² by stacking many simple hinge-shaped pieces (ReLU units), each lying flat until its own kink and then rising — together they trace a many-segment straight-line stand-in for the curve, and the more hinges you add (larger K), the tighter the fit. This session proves that however many hinges you stack, the trace lands exactly on the ramp's top corner: height 1 at x = 1. The proof adds up the little rises each hinge contributes at that corner, and they collapse via the schoolbook staircase sum 1+2+...+n = n(n+1)/2 down to precisely 1.
Analogy confidence: 85/100

## How this connects to the mass gap

`relu_squaring_of_yarotsky` is the bridge from constructive ReLU MLP
representations to polynomial approximation; combined with multivariate
Stone-Weierstrass, it gives uniform approximation of polynomials by
shallow ReLU MLPs. This in turn feeds the universal approximation
theorem (UAT) chain that underwrites `multivariate_UAT_relu_mlp_certified`.
On the It-from-Bit side, the explicit MLP construction is a finite
description of a continuous function — a Brainfuck-flavored discrete
realization of an analog computation, the constructive opposite of
the Cubitt-Pérez-García-Wolf undecidability boundary.

The s366-377 arc closes the right-knot endpoint of this chain. The
next rung is `uniformPLApprox_at_knot K j` (general dyadic identity),
then PL interpolant uniqueness, then variable-K error bound, then
the headline `relu_squaring_of_yarotsky` retires by composition.

## What should happen next

1. **`uniformPLApprox_at_knot K j`** — the general dyadic knot identity
   `uniformPLApprox K (j/2^K) = (j/2^K)²` for `j ∈ {0, …, 2^K}`.
   Subsumes both `_at_zero` (s366) and `_at_one` (s377). Estimate ~80
   LOC. Will need a list-sum-to-Finset bridge that filters by threshold
   (different from the y=1 case where every threshold is active).

2. **PL interpolant uniqueness lemma** — once the knot values
   are pinned, two PL functions agreeing at the knots must be equal.
   ~40 LOC.

3. **`uniformPLApprox_error_bound`** — the variable-K error bound
   `|uniformPLApprox K y - y²| ≤ 1/4^K` on `[0, 1]`. ~30 LOC.

4. **`relu_squaring_of_yarotsky`** retires by composition. ~30 LOC.

### Predictions for next session

`uniformPLApprox_at_knot K j` (NeuralApproximation.lean): MEDIUM —
list-to-Finset bridge with filter is the new structural piece. Estimate
~80 LOC. Key risk: the active-set arithmetic-series for `∑ i ∈ range j,
(j-i-1)/2^K = j(j-1)/(2·2^K)` — apply the same auxiliary-extraction
pattern from today's `aux_sum_one_minus_succ_div`.

## Open questions

The aux lemma `aux_sum_one_minus_succ_div` is `private`. If
`uniformPLApprox_at_knot` needs the same identity, should it be
made public? The pattern suggests a small family of "aux arithmetic
identities" that the upcoming knot-identity proofs will share. Worth
batching the abstraction once a second consumer arises rather than
preemptively generalizing.

---

## Sorry status changes
Scanner: 4 attackable + 3 stuck (permanent admissions) open, 779 done
(uniformPLApprox_at_one is a new sorry-free lemma, not a sorry retired).

## Session audit (23 dimensions)
Build clean (8294 jobs). All Wave-1 checks PASS. SVG smoke-tested clean.

## Files modified
- `PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean`
  — +62 lines (uniformPLApprox_at_one + aux_sum_one_minus_succ_div + docstrings)

Total: 1 .lean file modified.

## Reference

- New lemma: `uniformPLApprox_at_one`
  (`PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean:2836`)
- New aux: `aux_sum_one_minus_succ_div`
  (`PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean:2808`)
- Closes named gate: heartbeat 142 (s375 hand-off)
- Build verified clean.

## SVG

`JOURNAL/session-377.svg` — left half: parabola y = x² with the K=2 PL
approximant overlaid, knots highlighted at corners (0,0) and (1,1) in
green; right half: the four-line algebraic descent that closes the proof
(initial Σ → mul_sum + aux → cast bridge → field_simp+ring → 1); bottom
arc: ten s366-375 ticks closing on the green s377 dot. The named gate
visibly closes.
