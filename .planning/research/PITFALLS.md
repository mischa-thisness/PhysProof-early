# Domain Pitfalls

**Domain:** Formal experimental validation for physics theorems
**Researched:** 2026-03-26

## Critical Pitfalls

Mistakes that cause rewrites or major issues.

### Pitfall 1: Assuming ℝ Has Decidable Ordering

**What goes wrong:** Writing `if x ≤ y then ...` or `Decidable.decide (x ≤ y)` where `x y : ℝ`. Attempting to use `native_decide` on real number comparisons.
**Why it happens:** Coming from programming languages where floating-point comparison is automatic. Lean's `ℝ` is the completion of `ℚ` via Cauchy sequences -- it has no computable ordering.
**Consequences:** Type errors (`failed to synthesize Decidable (x ≤ y)`), or if using `Classical.dec`, loss of computability (the resulting definition is `noncomputable`).
**Prevention:** Never use `if/then/else` or `Decidable` with `ℝ`. Use `Prop`-valued statements (`x ≤ y : Prop`) proved by tactics (`norm_num`, `linarith`). All measurement data should be `ℚ`, cast to `ℝ` only in propositions.
**Detection:** The `noncomputable` keyword appearing on definitions that should be computable.

### Pitfall 2: norm_num Fails on Non-Perfect Square Roots

**What goes wrong:** Writing `by norm_num` to close a goal like `√2 ≤ 1.5` or `2.42 ≤ 2 * √2`. The proof fails silently (tactic does not close the goal).
**Why it happens:** Mathlib's `norm_num` extension for `Real.sqrt` only evaluates perfect squares (`√4 = 2`, `√(9/4) = 3/2`). For `√2`, `√3`, etc., `norm_num` leaves the expression unreduced.
**Consequences:** Proof attempt fails. Developer may be confused about what is and isn't provable.
**Prevention:** Always use the squaring trick for non-perfect-square roots:
  1. Rewrite `q ≤ √n` as `q² ≤ n` using `Real.le_sqrt`
  2. Rewrite `√n ≤ q` as `n ≤ q²` using `Real.sqrt_le_left`
  3. After squaring, both sides are rational, so `norm_num` succeeds.
**Detection:** `norm_num` failing to close a goal containing `Real.sqrt` with a non-perfect-square argument.

### Pitfall 3: Weakening Bounds to Make Proofs Easier

**What goes wrong:** Replacing `2 * Real.sqrt 2` with `3` (a weaker bound) because it is easier to prove `2.42 ≤ 3` than `2.42 ≤ 2√2`. The theorem is still true but loses precision.
**Why it happens:** Laziness or unfamiliarity with the squaring trick.
**Consequences:** The validation loses its value -- proving `S ∈ [0, 3]` for the CHSH test is trivially true but says nothing about quantum mechanics. The Tsirelson bound `2√2` is the precise QM prediction.
**Prevention:** Always use the exact theoretical bound from the proved theorem. If the squaring trick is too hard, leave a `sorry` with the correct statement rather than weakening the bound.
**Detection:** Code review. Compare bounds in validation theorems against bounds in source theorems.

## Moderate Pitfalls

### Pitfall 4: Forgetting push_cast When Mixing ℚ and ℝ

**What goes wrong:** Lean cannot unify `↑(a + b)` with `↑a + ↑b` where `↑` is `ℚ → ℝ`. Proofs get stuck on cast mismatches.
**Why it happens:** `ℚ → ℝ` is a ring homomorphism, but Lean does not automatically push casts through arithmetic.
**Prevention:** Call `push_cast` early in any proof that mixes `ℚ` measurement data with `ℝ` theoretical bounds. This normalizes all casts to atomic positions.
**Detection:** Error messages mentioning `Rat.cast` or `↑` in unexpected positions.

### Pitfall 5: Incorrect Uncertainty Propagation

**What goes wrong:** Using `δ(a*b) = δa * δb` (wrong) instead of `δ(a*b) ≤ |a|*δb + |b|*δa + δa*δb` (correct). Or forgetting that subtraction uncertainty adds, not subtracts.
**Why it happens:** Confusing absolute uncertainty with relative uncertainty. In formal proofs, we use absolute uncertainty (matching `CertifiedApprox`).
**Prevention:** Follow the `CertifiedApprox` patterns exactly:
  - Addition: radii add (`CertifiedApprox.add`)
  - Scalar multiply: radius scales by `|c|` (`CertifiedApprox.mulRat`)
  - General multiply: requires auxiliary bounds (`CertifiedApprox.mul`)
**Detection:** Build failures when proving `radius_nonneg` or `bound` fields.

### Pitfall 6: Natural Units vs SI Units Confusion

**What goes wrong:** Encoding an experimental value in SI units (e.g., energy in joules) but comparing against a theoretical bound in natural units (where hbar = c = 1).
**Why it happens:** PhysProof uses natural units internally, but papers report results in SI.
**Prevention:** The CHSH test is dimensionless (no units issue). For dimensionful quantities (Bekenstein bound), convert all data to natural units in `ExperimentalData.lean` and document the conversion.
**Detection:** Bounds that are off by many orders of magnitude (a sure sign of unit mismatch).

### Pitfall 7: Encoding Wrong Experimental Values

**What goes wrong:** Typo in the measurement value or uncertainty. E.g., encoding `242/1000` instead of `242/100` for `S = 2.42`.
**Why it happens:** Manual transcription from papers.
**Prevention:** Always include a citation with page number and table number in the docstring. Include `#eval` or `#check` statements that print the rational value for visual verification:
```lean
#eval (hensen_2015_chsh.value : Float)  -- should print 2.42
```
**Detection:** The consistency proof may still go through with wrong data (if the error is small). Docstring review is essential.

## Minor Pitfalls

### Pitfall 8: Over-Engineering the Measurement Type

**What goes wrong:** Adding fields for systematic uncertainty, statistical uncertainty, confidence level, measurement apparatus description, etc. to the `Measurement` structure.
**Prevention:** Start minimal: `value`, `uncertainty`, `uncertainty_nonneg`. Add fields only when a concrete use case requires them.

### Pitfall 9: Forgetting Positivity Side Conditions

**What goes wrong:** `Real.le_sqrt` requires `0 ≤ x` and `0 ≤ y` as side conditions. Forgetting them leaves unprovable goals.
**Prevention:** Always discharge positivity side conditions immediately with `by positivity` or `by norm_num`.

### Pitfall 10: Not Testing with #check and example

**What goes wrong:** A definition compiles but has the wrong type (e.g., measurement interval going the wrong direction).
**Prevention:** After every definition, write `#check` and `example` tests:
```lean
#check hensen_2015_chsh.interval  -- should be Set ℝ
example : (2.22 : ℝ) ∈ hensen_2015_chsh.interval := by ...
```

## Phase-Specific Warnings

| Phase Topic | Likely Pitfall | Mitigation |
|-------------|---------------|------------|
| Measurement.lean | Over-engineering the structure | Start with 3 fields only |
| Consistency.lean | Cast mismatches (ℚ vs ℝ) | Use `push_cast` early |
| BellTest.lean | norm_num failing on √2 | Use squaring trick |
| BekensteinTest.lean | Pi bounds not tight enough | Use `pi_gt_three` / `pi_lt_four` or manual tightening |
| ExperimentalData.lean | Transcription errors | Cite paper, page, table; add `#eval` checks |
| Falsifiability.lean | Confusing ¬consistent with inconsistent | `¬ (m.consistentWith lo hi)` is what we want |

## Sources

- Mathlib `Tactic/NormNum/RealSqrt.lean`: Confirmed `norm_num` only handles perfect squares (read source)
- Mathlib `Data/Real/Sqrt.lean`: Confirmed `le_sqrt` requires positivity side conditions (read source)
- PhysProof `CertifiedApproximation.lean`: Confirmed error propagation patterns (read source)
- PhysProof `BellTheorem.lean`: Confirmed squaring trick usage for `1 < √2` (read source line 299-301)
