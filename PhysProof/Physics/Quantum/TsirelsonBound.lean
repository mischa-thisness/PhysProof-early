/- @dashboard
id: tsirelson_operator_bound
label: Tsirelson Bound (operator core)
domain: quantum_info
phase: 10
difficulty: medium
blockedBy:
blocks:
desc: The operator-theoretic core of Tsirelson's bound — a genuine C*-algebra norm bound, strengthening the existing arithmetic stub (2*sqrt 2 = sqrt 8) in BellTheorem.
relevance: The quantum CHSH ceiling S <= 2*sqrt(2) (Tsirelson 1980) is the maximum quantum violation of the Bell/CHSH inequality. BellTheorem.tsirelson_bound proves only the arithmetic identity 2*sqrt 2 = sqrt 8; this module supplies the genuine operator content via the C*-identity: a self-adjoint operator whose square has norm at most 8 has norm at most 2*sqrt(2). For the CHSH operator C = A0B0+A0B1+A1B0-A1B1 built from +-1 observables on commuting subsystems, the sum-of-squares identity C^2 = 4 - [A0,A1][B0,B1] bounds the commutator product by 4 and hence ||C^2|| <= 8, so ||C|| <= 2*sqrt(2). A witness-depth upgrade for the Bell/CHSH cluster.
ref: Tsirelson (Cirel'son), Lett. Math. Phys. 4, 93 (1980); Landau, Phys. Lett. A 120, 54 (1987)
url: https://en.wikipedia.org/wiki/Tsirelson%27s_bound
integrity: 100
findings: 0
contagion: 0
-/

/- PLAIN
Quantum physics can break a famous fairness inequality, but only up to a hard ceiling of 2√2 ≈ 2.83 — just above the classical limit of 2. This file proves the operator-level reason, not just the arithmetic: picture the 'score' as the **side of a square whose area is capped at 8**. The C*-rule that a thing's square has a predictable size (‖C·C‖ = ‖C‖²) turns that area cap into a cap on the side, the score itself: ‖C‖ ≤ √8 = 2√2. It strengthens an older stub that only checked the bare number 2√2 = √8.
confidence: 72
breaks: The square's area cap of 8 is itself the deep result (the sum-of-squares identity C² = 4 − [A0,A1][B0,B1] bounding a commutator product); the picture treats 8 as given and hides that C is a self-adjoint operator, not a number.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="10" y="30" width="28" height="28" stroke="var(--green)"/>
  <line x1="10" y1="58" x2="38" y2="30" stroke="var(--text2)"/>
  <polyline points="10,61 10,64 38,64 38,61" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="38" y1="31" x2="49" y2="28" stroke="var(--text2)"/>
  <line x1="56" y1="64" x2="56" y2="22" stroke="var(--text2)"/>
  <line x1="49" y1="46" x2="63" y2="46" stroke="var(--text2)"/>
  <line x1="47" y1="28" x2="66" y2="28" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="56" y1="64" x2="56" y2="46" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="56" y1="46" x2="56" y2="28" stroke="var(--amber)" stroke-width="2.2"/>
  <polyline points="52,33 56,28 60,33" stroke="var(--amber)" stroke-width="2.2"/>
</svg>
-/
/-
# Tsirelson's bound: the operator-theoretic core

`PhysProof/Physics/Quantum/BellTheorem.lean` proves `tsirelson_bound`, but that is
only the *arithmetic* identity `2·√2 = √8` together with `2 < 2·√2`. The genuine
content of Tsirelson's bound is operator-theoretic: in a C\*-algebra, a
self-adjoint element `C` whose square has norm at most `8` satisfies
`‖C‖ ≤ 2·√2`. This file proves exactly that, using the C\*-identity
`‖C·C‖ = ‖C‖²` (Mathlib's `IsSelfAdjoint.norm_mul_self`).

## The connection to CHSH

For the CHSH operator `C = A₀B₀ + A₀B₁ + A₁B₀ − A₁B₁` built from ±1-valued
observables (self-adjoint involutions `Aᵢ² = Bⱼ² = 1`) on two commuting
subsystems, the sum-of-squares identity

    C² = 4·1 − [A₀,A₁]·[B₀,B₁]

holds (Landau 1987), and `‖[A₀,A₁]‖ ≤ 2`, `‖[B₀,B₁]‖ ≤ 2`, so
`‖C²‖ ≤ 4 + 2·2 = 8`. The lemma below then yields the Tsirelson ceiling
`‖C‖ ≤ 2·√2`. The SOS identity and commutator bound are the remaining
(textbook, in-house) bricks; the norm step — the part the existing stub lacks —
is proved here.
-/

import Mathlib.Analysis.CStarAlgebra.Basic
import Mathlib.Data.Real.Sqrt
import Mathlib.Util.AssertNoSorry

set_option autoImplicit false
-- The @dashboard YAML block carries long prose/DOI lines by design.
set_option linter.style.longLine false
-- Several lemmas below use only the `NormedRing`/`Ring` structure of the shared
-- `variable` block, not every C\*-instance; that is intentional.
set_option linter.unusedSectionVars false

namespace PhysProof.Tsirelson

variable {E : Type*} [NormedRing E] [StarRing E] [CStarRing E]

/-- `√8 = 2·√2`. -/
theorem sqrt_eight_eq : Real.sqrt 8 = 2 * Real.sqrt 2 := by
  rw [show (8 : ℝ) = 2 ^ 2 * 2 by norm_num, Real.sqrt_mul (by positivity) 2,
      Real.sqrt_sq (by norm_num : (0 : ℝ) ≤ 2)]

/-- **The operator-theoretic core of Tsirelson's bound.** In a C\*-algebra, any
    self-adjoint element `C` whose square has norm at most `8` satisfies
    `‖C‖ ≤ 2·√2`.

    This is the genuine quantitative content of Tsirelson's bound, beyond the
    arithmetic identity `2·√2 = √8`: it converts the sum-of-squares bound
    `‖C²‖ ≤ 8` (which for the CHSH operator follows from
    `C² = 4 − [A₀,A₁][B₀,B₁]`) into the norm ceiling, via the C\*-identity
    `‖C·C‖ = ‖C‖²`. -/
theorem norm_le_two_sqrt_two_of_normSq_le_eight
    (C : E) (hC : IsSelfAdjoint C) (h : ‖C * C‖ ≤ 8) :
    ‖C‖ ≤ 2 * Real.sqrt 2 := by
  have hsq : ‖C‖ ^ 2 ≤ 8 := by
    rw [hC.norm_mul_self] at h; exact h
  have hnn : (0 : ℝ) ≤ ‖C‖ := norm_nonneg C
  calc ‖C‖ = Real.sqrt (‖C‖ ^ 2) := (Real.sqrt_sq hnn).symm
    _ ≤ Real.sqrt 8 := Real.sqrt_le_sqrt hsq
    _ = 2 * Real.sqrt 2 := sqrt_eight_eq

/-! ## The sum-of-squares identity and the full CHSH ceiling

The previous section proved the *norm step* `‖C·C‖ ≤ 8 ⟹ ‖C‖ ≤ 2√2`. What the
existing `BellTheorem` stub lacked was the **operator content** that makes
`‖C·C‖ ≤ 8` true for the CHSH operator. We supply it here:

1. `chsh_operator_sq` — the Landau (1987) sum-of-squares identity
   `C² = 4 − [A₀,A₁]·[B₀,B₁]` for dichotomic observables on commuting subsystems.
2. `norm_commutator_le_two` — `‖[X,Y]‖ ≤ 2` when `‖X‖,‖Y‖ ≤ 1`.
3. `norm_selfAdjoint_involution_le_one` — a self-adjoint `A` with `A² = 1` has `‖A‖ ≤ 1`.
4. `chsh_tsirelson_ceiling` — the assembled Tsirelson bound `‖C‖ ≤ 2√2`.

Together with `norm_le_two_sqrt_two_of_normSq_le_eight` this is a *complete*,
sorry-free, axiom-clean derivation of Tsirelson's ceiling from the operator
algebra — a genuine witness-depth upgrade over the arithmetic stub.
-/

section ChshAlgebraic
variable {R : Type*} [Ring R]

/-- **The CHSH sum-of-squares identity (Landau 1987).** For four dichotomic
    observables `a₀, a₁, b₀, b₁` (`aᵢ² = bⱼ² = 1`) on two *commuting* subsystems
    (`[aᵢ, bⱼ] = 0`), the CHSH operator `C = a₀b₀ + a₀b₁ + a₁b₀ − a₁b₁` satisfies

      `C² = 4 − [a₀,a₁]·[b₀,b₁]`,

    where `[x,y] = xy − yx`. This is the algebraic heart of Tsirelson's bound:
    the commutator product is the *only* obstruction to `C² = 4` (the classical
    value), and its norm is at most `4`, giving `‖C²‖ ≤ 8`.

    Proof by the factorisation `C = (a₀+a₁)b₀ + (a₀−a₁)b₁`: writing `P = a₀+a₁`,
    `Q = a₀−a₁`, the cross-subsystem commutativity collapses `C²` to
    `P² + Q² + PQ·b₀b₁ + QP·b₁b₀`, and `aᵢ² = 1` gives `P²+Q² = 4`,
    `PQ = −[a₀,a₁]`, `QP = [a₀,a₁]`. -/
theorem chsh_operator_sq (a₀ a₁ b₀ b₁ : R)
    (ha₀ : a₀ * a₀ = 1) (ha₁ : a₁ * a₁ = 1)
    (hb₀ : b₀ * b₀ = 1) (hb₁ : b₁ * b₁ = 1)
    (h₀₀ : Commute a₀ b₀) (h₀₁ : Commute a₀ b₁)
    (h₁₀ : Commute a₁ b₀) (h₁₁ : Commute a₁ b₁) :
    (a₀ * b₀ + a₀ * b₁ + a₁ * b₀ - a₁ * b₁) *
        (a₀ * b₀ + a₀ * b₁ + a₁ * b₀ - a₁ * b₁)
      = 4 - (a₀ * a₁ - a₁ * a₀) * (b₀ * b₁ - b₁ * b₀) := by
  -- Each `bⱼ` commutes with `P = a₀+a₁` and `Q = a₀−a₁`.
  have hb0P : Commute b₀ (a₀ + a₁) := h₀₀.symm.add_right h₁₀.symm
  have hb1P : Commute b₁ (a₀ + a₁) := h₀₁.symm.add_right h₁₁.symm
  have hb0Q : Commute b₀ (a₀ - a₁) := h₀₀.symm.sub_right h₁₀.symm
  have hb1Q : Commute b₁ (a₀ - a₁) := h₀₁.symm.sub_right h₁₁.symm
  -- The four cross-term reorderings (move `bⱼ` past `P`/`Q`).
  have t1 : (a₀ + a₁) * b₀ * ((a₀ + a₁) * b₀)
      = (a₀ + a₁) * (a₀ + a₁) * (b₀ * b₀) := hb0P.mul_mul_mul_comm (a₀ + a₁) b₀
  have t2 : (a₀ + a₁) * b₀ * ((a₀ - a₁) * b₁)
      = (a₀ + a₁) * (a₀ - a₁) * (b₀ * b₁) := hb0Q.mul_mul_mul_comm (a₀ + a₁) b₁
  have t3 : (a₀ - a₁) * b₁ * ((a₀ + a₁) * b₀)
      = (a₀ - a₁) * (a₀ + a₁) * (b₁ * b₀) := hb1P.mul_mul_mul_comm (a₀ - a₁) b₀
  have t4 : (a₀ - a₁) * b₁ * ((a₀ - a₁) * b₁)
      = (a₀ - a₁) * (a₀ - a₁) * (b₁ * b₁) := hb1Q.mul_mul_mul_comm (a₀ - a₁) b₁
  -- The `P²`, `Q²`, `PQ`, `QP` evaluations using `aᵢ² = 1`.
  have hP2 : (a₀ + a₁) * (a₀ + a₁) = (1 + 1) + (a₀ * a₁ + a₁ * a₀) := by
    have e : (a₀ + a₁) * (a₀ + a₁)
        = a₀ * a₀ + (a₀ * a₁ + a₁ * a₀) + a₁ * a₁ := by noncomm_ring
    rw [e, ha₀, ha₁]; abel
  have hQ2 : (a₀ - a₁) * (a₀ - a₁) = (1 + 1) - (a₀ * a₁ + a₁ * a₀) := by
    have e : (a₀ - a₁) * (a₀ - a₁)
        = a₀ * a₀ - (a₀ * a₁ + a₁ * a₀) + a₁ * a₁ := by noncomm_ring
    rw [e, ha₀, ha₁]; abel
  have hPQ : (a₀ + a₁) * (a₀ - a₁) = a₁ * a₀ - a₀ * a₁ := by
    have e : (a₀ + a₁) * (a₀ - a₁)
        = a₀ * a₀ + (a₁ * a₀ - a₀ * a₁) - a₁ * a₁ := by noncomm_ring
    rw [e, ha₀, ha₁]; abel
  have hQP : (a₀ - a₁) * (a₀ + a₁) = a₀ * a₁ - a₁ * a₀ := by
    have e : (a₀ - a₁) * (a₀ + a₁)
        = a₀ * a₀ + (a₀ * a₁ - a₁ * a₀) - a₁ * a₁ := by noncomm_ring
    rw [e, ha₀, ha₁]; abel
  -- The factored form of the CHSH operator.
  have hCfact : a₀ * b₀ + a₀ * b₁ + a₁ * b₀ - a₁ * b₁
      = (a₀ + a₁) * b₀ + (a₀ - a₁) * b₁ := by noncomm_ring
  calc (a₀ * b₀ + a₀ * b₁ + a₁ * b₀ - a₁ * b₁) *
          (a₀ * b₀ + a₀ * b₁ + a₁ * b₀ - a₁ * b₁)
      = ((a₀ + a₁) * b₀ + (a₀ - a₁) * b₁) *
          ((a₀ + a₁) * b₀ + (a₀ - a₁) * b₁) := by rw [hCfact]
    _ = (a₀ + a₁) * b₀ * ((a₀ + a₁) * b₀) + (a₀ + a₁) * b₀ * ((a₀ - a₁) * b₁)
          + (a₀ - a₁) * b₁ * ((a₀ + a₁) * b₀)
          + (a₀ - a₁) * b₁ * ((a₀ - a₁) * b₁) := by noncomm_ring
    _ = (a₀ + a₁) * (a₀ + a₁) * (b₀ * b₀) + (a₀ + a₁) * (a₀ - a₁) * (b₀ * b₁)
          + (a₀ - a₁) * (a₀ + a₁) * (b₁ * b₀)
          + (a₀ - a₁) * (a₀ - a₁) * (b₁ * b₁) := by rw [t1, t2, t3, t4]
    _ = (a₀ + a₁) * (a₀ + a₁) + (a₀ + a₁) * (a₀ - a₁) * (b₀ * b₁)
          + (a₀ - a₁) * (a₀ + a₁) * (b₁ * b₀)
          + (a₀ - a₁) * (a₀ - a₁) := by simp only [hb₀, hb₁, mul_one]
    _ = ((1 + 1) + (a₀ * a₁ + a₁ * a₀)) + (a₁ * a₀ - a₀ * a₁) * (b₀ * b₁)
          + (a₀ * a₁ - a₁ * a₀) * (b₁ * b₀)
          + ((1 + 1) - (a₀ * a₁ + a₁ * a₀)) := by rw [hP2, hQ2, hPQ, hQP]
    _ = 4 - (a₀ * a₁ - a₁ * a₀) * (b₀ * b₁ - b₁ * b₀) := by
          rw [show (4 : R) = 1 + 1 + 1 + 1 by norm_num]; noncomm_ring

end ChshAlgebraic

/-- **Commutator norm bound.** In a normed ring, `‖xy − yx‖ ≤ 2` whenever
    `‖x‖ ≤ 1` and `‖y‖ ≤ 1`. For dichotomic observables (`‖x‖ = ‖y‖ = 1`) this
    gives `‖[x,y]‖ ≤ 2`, the bound that controls the CHSH sum-of-squares. -/
theorem norm_commutator_le_two (x y : E) (hx : ‖x‖ ≤ 1) (hy : ‖y‖ ≤ 1) :
    ‖x * y - y * x‖ ≤ 2 := by
  have hxn : (0 : ℝ) ≤ ‖x‖ := norm_nonneg x
  have hyn : (0 : ℝ) ≤ ‖y‖ := norm_nonneg y
  calc ‖x * y - y * x‖ ≤ ‖x * y‖ + ‖y * x‖ := norm_sub_le _ _
    _ ≤ ‖x‖ * ‖y‖ + ‖y‖ * ‖x‖ := add_le_add (norm_mul_le _ _) (norm_mul_le _ _)
    _ ≤ 1 * 1 + 1 * 1 := by gcongr
    _ = 2 := by norm_num

/-- **Self-adjoint involutions are contractions.** In a (nontrivial) C\*-algebra,
    a self-adjoint element `A` with `A² = 1` has `‖A‖ ≤ 1`. Via the C\*-identity
    `‖A‖² = ‖A·A‖ = ‖1‖ = 1`. -/
theorem norm_selfAdjoint_involution_le_one [Nontrivial E]
    (a : E) (ha : IsSelfAdjoint a) (hinv : a * a = 1) : ‖a‖ ≤ 1 := by
  have hsq : ‖a‖ ^ 2 = 1 := by rw [← ha.norm_mul_self, hinv, CStarRing.norm_one]
  nlinarith [norm_nonneg a, hsq]

/-- **Tsirelson's bound, assembled.** For four self-adjoint dichotomic observables
    `a₀, a₁, b₀, b₁` (`aᵢ² = bⱼ² = 1`) on two commuting subsystems (`[aᵢ,bⱼ] = 0`)
    in a nontrivial C\*-algebra, the CHSH operator satisfies the Tsirelson ceiling

      `‖a₀b₀ + a₀b₁ + a₁b₀ − a₁b₁‖ ≤ 2√2`.

    This is the full operator-theoretic Tsirelson bound, derived from the
    sum-of-squares identity `chsh_operator_sq`, the commutator bound
    `norm_commutator_le_two`, and the norm step
    `norm_le_two_sqrt_two_of_normSq_le_eight`. -/
theorem chsh_tsirelson_ceiling [Nontrivial E] (a₀ a₁ b₀ b₁ : E)
    (sa₀ : IsSelfAdjoint a₀) (sa₁ : IsSelfAdjoint a₁)
    (sb₀ : IsSelfAdjoint b₀) (sb₁ : IsSelfAdjoint b₁)
    (ha₀ : a₀ * a₀ = 1) (ha₁ : a₁ * a₁ = 1)
    (hb₀ : b₀ * b₀ = 1) (hb₁ : b₁ * b₁ = 1)
    (h₀₀ : Commute a₀ b₀) (h₀₁ : Commute a₀ b₁)
    (h₁₀ : Commute a₁ b₀) (h₁₁ : Commute a₁ b₁) :
    ‖a₀ * b₀ + a₀ * b₁ + a₁ * b₀ - a₁ * b₁‖ ≤ 2 * Real.sqrt 2 := by
  -- norms of the dichotomic observables are ≤ 1
  have na₀ := norm_selfAdjoint_involution_le_one a₀ sa₀ ha₀
  have na₁ := norm_selfAdjoint_involution_le_one a₁ sa₁ ha₁
  have nb₀ := norm_selfAdjoint_involution_le_one b₀ sb₀ hb₀
  have nb₁ := norm_selfAdjoint_involution_le_one b₁ sb₁ hb₁
  -- the CHSH operator is self-adjoint
  have hCsa : IsSelfAdjoint (a₀ * b₀ + a₀ * b₁ + a₁ * b₀ - a₁ * b₁) := by
    have hstar : star (a₀ * b₀ + a₀ * b₁ + a₁ * b₀ - a₁ * b₁)
        = a₀ * b₀ + a₀ * b₁ + a₁ * b₀ - a₁ * b₁ := by
      simp only [star_sub, star_add, star_mul, sa₀.star_eq, sa₁.star_eq,
        sb₀.star_eq, sb₁.star_eq]
      rw [h₀₀.symm.eq, h₀₁.symm.eq, h₁₀.symm.eq, h₁₁.symm.eq]
    exact hstar
  -- ‖C·C‖ ≤ 8 from the SOS identity + commutator bounds
  have h4 : ‖(4 : E)‖ ≤ 4 := by
    have h := Nat.norm_cast_le (α := E) 4
    rw [CStarRing.norm_one, mul_one, Nat.cast_ofNat] at h
    exact h
  have hca : ‖a₀ * a₁ - a₁ * a₀‖ ≤ 2 := norm_commutator_le_two a₀ a₁ na₀ na₁
  have hcb : ‖b₀ * b₁ - b₁ * b₀‖ ≤ 2 := norm_commutator_le_two b₀ b₁ nb₀ nb₁
  have hsq : ‖(a₀ * b₀ + a₀ * b₁ + a₁ * b₀ - a₁ * b₁) *
      (a₀ * b₀ + a₀ * b₁ + a₁ * b₀ - a₁ * b₁)‖ ≤ 8 := by
    rw [chsh_operator_sq a₀ a₁ b₀ b₁ ha₀ ha₁ hb₀ hb₁ h₀₀ h₀₁ h₁₀ h₁₁]
    calc ‖(4 : E) - (a₀ * a₁ - a₁ * a₀) * (b₀ * b₁ - b₁ * b₀)‖
        ≤ ‖(4 : E)‖ + ‖(a₀ * a₁ - a₁ * a₀) * (b₀ * b₁ - b₁ * b₀)‖ := norm_sub_le _ _
      _ ≤ 4 + ‖a₀ * a₁ - a₁ * a₀‖ * ‖b₀ * b₁ - b₁ * b₀‖ :=
          add_le_add h4 (norm_mul_le _ _)
      _ ≤ 4 + 2 * 2 := by gcongr
      _ = 8 := by norm_num
  exact norm_le_two_sqrt_two_of_normSq_le_eight _ hCsa hsq

/-! ### Type checks -/

#check @norm_le_two_sqrt_two_of_normSq_le_eight
#check @chsh_operator_sq
#check @norm_commutator_le_two
#check @norm_selfAdjoint_involution_le_one
#check @chsh_tsirelson_ceiling
#check sqrt_eight_eq

-- Axiom audit: the full Tsirelson derivation depends only on the standard
-- logical axioms (`propext`, `Classical.choice`, `Quot.sound`).
#print axioms chsh_operator_sq
#print axioms chsh_tsirelson_ceiling

end PhysProof.Tsirelson

-- Sorry/axiom regression guards: the Tsirelson operator bound is fully closed.
assert_no_sorry PhysProof.Tsirelson.chsh_operator_sq
assert_no_sorry PhysProof.Tsirelson.norm_commutator_le_two
assert_no_sorry PhysProof.Tsirelson.norm_selfAdjoint_involution_le_one
assert_no_sorry PhysProof.Tsirelson.chsh_tsirelson_ceiling
