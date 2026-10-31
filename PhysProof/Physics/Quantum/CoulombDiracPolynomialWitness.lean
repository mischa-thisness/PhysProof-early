/- @dashboard
id: coulomb_dirac_polynomial_witness
label: Constructed Coulomb Dirac radial polynomials
phase: 2
difficulty: hard
blocks: hydrogen_dirac_enclosure
blockedBy: coulomb_dirac_quantization
witness_level: intended
desc: Constructs nonzero radial polynomial solutions for the four hydrogen levels entering the 1S–2S and 2S–6P centroid comparison. This is existence within the explicit Coulomb radial model, not spectral completeness or operator-domain membership.
relevance: Makes the energy comparison use actual solutions of the model equations.
diffRationale: Finite Laguerre polynomial identities, transformation to both coupled radial equations, and nonzero coefficient certificates.
-/

/- NARRATIVE
The terminating Laguerre construction supplies the radial polynomial factors
for the required states. Both coupled equations, degree bounds, and nonzero
constant and leading coefficients are checked. The positive energy is the
same function derived in CoulombDiracQuantization. No experimental frequency
or fitted energy correction enters these witnesses. Angular separation,
operator domains, normalization and completeness are not established here.
-/

/- PLAIN
The earlier argument showed which energies a polynomial solution must have.
Here we construct the polynomial solutions themselves and check the equations.
confidence: 94
breaks: These finite radial solutions do not establish the full hydrogen operator or its interaction with the apparatus.
-/

/- REFERENCES
PAPER: Ciftci, Hall and Saad, Iterative solutions to the Dirac equation (2005)
  url: https://arxiv.org/abs/math-ph/0505069
  "Equations (2.4)–(2.10) and section 4 give the radial transformation and terminating polynomial construction."
-/

import PhysProof.Physics.Quantum.CoulombDiracQuantization
import Mathlib.Tactic.ComputeDegree
import Mathlib.Tactic.FieldSimp

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

namespace PhysProof.CoulombDirac
open Polynomial

/-- Laguerre's differential equation after the change of variable rho = 2 lambda r. -/
def LaguerreRadial (N : ℕ) (gamma lambda : ℝ) (H : ℝ[X]) : Prop :=
  X * H.derivative.derivative + C (1 + 2 * gamma) * H.derivative -
    C (2 * lambda) * X * H.derivative + C (2 * lambda * N) * H = 0

/-- Upper radial polynomial, with a common harmless nonzero scalar left uncancelled. -/
noncomputable def upperPolynomial (N : ℕ) (b kappa : ℝ) (H : ℝ[X]) : ℝ[X] :=
  X * H.derivative + C (b - kappa - N) * H

/-- Lower radial polynomial in the same radial convention as the quantization module. -/
noncomputable def lowerPolynomial (N : ℕ) (b kappa t : ℝ) (H : ℝ[X]) : ℝ[X] :=
  C t * (X * H.derivative - C (N + b - kappa) * H)

/-- Algebraic transfer from the finite Laguerre equation to both Dirac equations. -/
theorem laguerre_to_radial {N : ℕ} {a E gamma kappa lambda b t : ℝ} {H : ℝ[X]}
    (hL : LaguerreRadial N gamma lambda H)
    (h1 : (E + 1) * t = lambda) (h2 : E - 1 = -lambda * t)
    (h3 : a * t = b - N - gamma) (h4 : a = t * (b + N + gamma))
    (hb : b ^ 2 - (N : ℝ) ^ 2 - 2 * N * gamma - kappa ^ 2 = 0) :
    RadialPolynomialSystem a E gamma kappa lambda
      (upperPolynomial N b kappa H) (lowerPolynomial N b kappa t H) := by
  have c1 := congrArg (C : ℝ →+* ℝ[X]) h1
  have c2 := congrArg (C : ℝ →+* ℝ[X]) h2
  have c3 := congrArg (C : ℝ →+* ℝ[X]) h3
  have c4 := congrArg (C : ℝ →+* ℝ[X]) h4
  have cb := congrArg (C : ℝ →+* ℝ[X]) hb
  simp only [map_add, map_sub, map_mul, map_neg, map_one, map_zero, map_pow, map_ofNat] at c1 c2 c3 c4 cb
  unfold LaguerreRadial at hL
  simp only [map_add, map_mul, map_one, map_ofNat] at hL
  constructor
  · dsimp [upperPolynomial, lowerPolynomial]
    simp only [derivative_mul, derivative_C, derivative_X, one_mul,
      map_add, map_sub, map_one]
    linear_combination X * hL + H * cb -
      (X ^ 2 * H.derivative - (C (N : ℝ) + C b - C kappa) * X * H) * c1 -
      (X * H.derivative - (C (N : ℝ) + C b - C kappa) * H) * c3
  · dsimp [upperPolynomial, lowerPolynomial]
    simp only [derivative_mul, derivative_C, derivative_X, zero_mul, one_mul,
      zero_add, add_zero, map_add, map_sub, map_one]
    linear_combination C t * X * hL + C t * H * cb +
      (X ^ 2 * H.derivative + (C b - C kappa - C (N : ℝ)) * X * H) * c2 +
      (X * H.derivative + (C b - C kappa - C (N : ℝ)) * H) * c4

/-- Explicit monic Laguerre polynomials evaluated at 2 lambda X for degrees used here. -/
noncomputable def finiteLaguerre (N : ℕ) (g l : ℝ) : ℝ[X] :=
  let z : ℝ[X] := C (2 * l) * X
  match N with
  | 0 => 1
  | 1 => z - C (2 * g + 1)
  | 4 => z ^ 4 - C (4 * (2 * g + 4)) * z ^ 3 +
      C (6 * (2 * g + 3) * (2 * g + 4)) * z ^ 2 -
      C (4 * (2 * g + 2) * (2 * g + 3) * (2 * g + 4)) * z +
      C ((2 * g + 1) * (2 * g + 2) * (2 * g + 3) * (2 * g + 4))
  | 5 => z ^ 5 - C (5 * (2 * g + 5)) * z ^ 4 +
      C (10 * (2 * g + 4) * (2 * g + 5)) * z ^ 3 -
      C (10 * (2 * g + 3) * (2 * g + 4) * (2 * g + 5)) * z ^ 2 +
      C (5 * (2 * g + 2) * (2 * g + 3) * (2 * g + 4) * (2 * g + 5)) * z -
      C ((2 * g + 1) * (2 * g + 2) * (2 * g + 3) * (2 * g + 4) * (2 * g + 5))
  | _ => 0

/-- Only these four degrees are asserted to be solutions by this finite construction. -/
def SupportedRadialDegree (N : ℕ) : Prop := N = 0 ∨ N = 1 ∨ N = 4 ∨ N = 5

theorem finiteLaguerre_equation {N : ℕ} (hN : SupportedRadialDegree N) (g l : ℝ) :
    LaguerreRadial N g l (finiteLaguerre N g l) := by
  rcases hN with rfl | rfl | rfl | rfl <;>
    simp [finiteLaguerre, LaguerreRadial, derivative_mul, derivative_pow,
      map_add, map_mul, map_sub, map_ofNat] <;> ring

#check laguerre_to_radial
#check finiteLaguerre_equation

theorem finiteLaguerre_degree {N : ℕ} (hN : SupportedRadialDegree N) (g l : ℝ) :
    (finiteLaguerre N g l).natDegree ≤ N := by
  rcases hN with rfl | rfl | rfl | rfl <;> dsimp only [finiteLaguerre] <;>
    simp only [← map_mul, ← map_add, ← map_ofNat] <;> compute_degree!

theorem finiteLaguerre_top {N : ℕ} (hN : SupportedRadialDegree N) (g l : ℝ) :
    (finiteLaguerre N g l).coeff N = (2 * l) ^ N := by
  rcases hN with rfl | rfl | rfl | rfl <;>
    simp only [finiteLaguerre, mul_pow, ← map_pow, coeff_add, coeff_sub, coeff_C_mul,
      coeff_X_pow, coeff_C, coeff_X, coeff_one] <;> norm_num

theorem finiteLaguerre_constant_ne_zero {N : ℕ} (hN : SupportedRadialDegree N)
    {g : ℝ} (hg : 0 < g) (l : ℝ) : (finiteLaguerre N g l).coeff 0 ≠ 0 := by
  rcases hN with rfl | rfl | rfl | rfl <;>
    simp only [finiteLaguerre, mul_pow, ← map_pow, coeff_add, coeff_sub, coeff_C_mul,
      coeff_X_pow, coeff_C, coeff_X, coeff_one] <;> norm_num
  all_goals (repeat' constructor)
  all_goals nlinarith

theorem upperPolynomial_coeff (N j : ℕ) (b kappa : ℝ) (H : ℝ[X]) :
    (upperPolynomial N b kappa H).coeff j =
      ((j : ℝ) + b - kappa - N) * H.coeff j := by
  cases j with
  | zero => simp only [upperPolynomial, coeff_add, coeff_C_mul, coeff_X_mul_zero,
      Nat.cast_zero, zero_add]
  | succ j => simp only [upperPolynomial, coeff_add, coeff_C_mul, coeff_X_mul, coeff_derivative,
      Nat.cast_add, Nat.cast_one]; ring

theorem lowerPolynomial_coeff (N j : ℕ) (b kappa t : ℝ) (H : ℝ[X]) :
    (lowerPolynomial N b kappa t H).coeff j =
      t * ((j : ℝ) - N - b + kappa) * H.coeff j := by
  cases j with
  | zero => simp only [lowerPolynomial, coeff_sub, coeff_C_mul, coeff_X_mul_zero,
      Nat.cast_zero]; ring
  | succ j => simp only [lowerPolynomial, coeff_sub, coeff_C_mul, coeff_X_mul, coeff_derivative,
      Nat.cast_add, Nat.cast_one]; ring

theorem upperPolynomial_degree {N : ℕ} (b kappa : ℝ) {H : ℝ[X]}
    (hH : H.natDegree ≤ N) : (upperPolynomial N b kappa H).natDegree ≤ N := by
  apply natDegree_le_iff_coeff_eq_zero.2
  intro j hj
  rw [upperPolynomial_coeff, coeff_eq_zero_of_natDegree_lt (lt_of_le_of_lt hH hj), mul_zero]

theorem lowerPolynomial_degree {N : ℕ} (b kappa t : ℝ) {H : ℝ[X]}
    (hH : H.natDegree ≤ N) : (lowerPolynomial N b kappa t H).natDegree ≤ N := by
  apply natDegree_le_iff_coeff_eq_zero.2
  intro j hj
  rw [lowerPolynomial_coeff, coeff_eq_zero_of_natDegree_lt (lt_of_le_of_lt hH hj), mul_zero]

/-- Construct the regular polynomial level for each supported degree and physical branch.
The coupling is positive and subcritical; degree zero requires negative kappa.
All solution fields are constructed, rather than assumed as premises. -/
noncomputable def finitePolynomialLevel {a kappa : ℝ} {N : ℕ}
    (ha : 0 < a) (hak : a ^ 2 < kappa ^ 2) (hN : SupportedRadialDegree N)
    (hbranch : 0 < N ∨ kappa < 0) : RegularPolynomialLevel a N kappa := by
  let g := Real.sqrt (kappa ^ 2 - a ^ 2)
  let d := (N : ℝ) + g
  let b := Real.sqrt (d ^ 2 + a ^ 2)
  let l := a / b
  let t := a / (b + d)
  let H := finiteLaguerre N g l
  have hg : 0 < g := Real.sqrt_pos.2 (sub_pos.2 hak)
  have hgsq : g ^ 2 = kappa ^ 2 - a ^ 2 := Real.sq_sqrt (sub_pos.2 hak).le
  have hd : 0 < d := by dsimp [d]; positivity
  have hb : 0 < b := Real.sqrt_pos.2 (by positivity)
  have hbsq : b ^ 2 = d ^ 2 + a ^ 2 := Real.sq_sqrt (by positivity)
  have hbd : 0 < b + d := by positivity
  have hl : 0 < l := div_pos ha hb
  have hbn : b ^ 2 - (N : ℝ) ^ 2 - 2 * N * g - kappa ^ 2 = 0 := by
    dsimp [d] at hbsq
    nlinarith
  have hlead : b - kappa ≠ 0 := by
    intro h
    rcases hbranch with hNp | hk
    · have hn : (0 : ℝ) < N := by exact_mod_cast hNp
      nlinarith [mul_pos hn hg]
    · linarith
  have hconst : b - kappa - N ≠ 0 := by
    intro h
    rcases hbranch with hNp | hk
    · have hn : (0 : ℝ) < N := by exact_mod_cast hNp
      have hprod : (N : ℝ) * (g - kappa) = 0 := by nlinarith
      have hgk : g = kappa := sub_eq_zero.1 ((mul_eq_zero.mp hprod).resolve_left (ne_of_gt hn))
      rw [hgk] at hgsq
      nlinarith
    · have hdN : (N : ℝ) < b := by
        have hn : (0 : ℝ) ≤ N := Nat.cast_nonneg N
        dsimp [d] at hbsq
        nlinarith [mul_nonneg hn hg.le, sq_pos_of_pos ha]
      linarith
  have h1 : (d / b + 1) * t = l := by
    dsimp [t, l]
    field_simp
    ring
  have h2 : d / b - 1 = -l * t := by
    dsimp [t, l]
    field_simp
    nlinarith
  have h3 : a * t = b - N - g := by
    dsimp [t]
    field_simp
    dsimp [d] at hbsq ⊢
    nlinarith
  have h4 : a = t * (b + N + g) := by
    dsimp [t, d]
    field_simp
    ring
  refine {
    E := d / b
    gamma := g
    lambda := l
    p := upperPolynomial N b kappa H
    q := lowerPolynomial N b kappa t H
    equations := laguerre_to_radial (finiteLaguerre_equation hN g l) h1 h2 h3 h4 hbn
    p_degree := upperPolynomial_degree b kappa (finiteLaguerre_degree hN g l)
    q_degree := lowerPolynomial_degree b kappa t (finiteLaguerre_degree hN g l)
    leading_nonzero := ?_
    constant_nonzero := ?_
    gamma_pos := hg
    energy_nonneg := (div_pos hd hb).le
    decay_pos := hl }
  · rw [upperPolynomial_coeff]
    have hcoeff : H.coeff N = (2 * l) ^ N := finiteLaguerre_top hN g l
    rw [hcoeff]
    have hcancel : (N : ℝ) + b - kappa - N = b - kappa := by ring
    rw [hcancel]
    exact mul_ne_zero hlead (pow_ne_zero _ (by positivity))
  · rw [upperPolynomial_coeff]
    simpa only [Nat.cast_zero, zero_add] using
      mul_ne_zero hconst (finiteLaguerre_constant_ne_zero hN hg l)

/-- The constructed upper polynomial has exactly the requested degree, not merely an upper bound. -/
theorem finitePolynomialLevel_degree {a kappa : ℝ} {N : ℕ}
    (ha : 0 < a) (hak : a ^ 2 < kappa ^ 2) (hN : SupportedRadialDegree N)
    (hbranch : 0 < N ∨ kappa < 0) :
    (finitePolynomialLevel ha hak hN hbranch).p.natDegree = N :=
  natDegree_eq_of_le_of_coeff_ne_zero
    (finitePolynomialLevel ha hak hN hbranch).p_degree
    (finitePolynomialLevel ha hak hN hbranch).leading_nonzero

/-- Constructed 1S radial solution for every hydrogen coupling in the subcritical range. -/
noncomputable def hydrogen1SLevel {a : ℝ} (ha : 0 < a) (ha1 : a < 1) :
    RegularPolynomialLevel a 0 (-1) :=
  finitePolynomialLevel ha (by nlinarith) (Or.inl rfl) (Or.inr (by norm_num))

/-- Constructed 2S radial solution. -/
noncomputable def hydrogen2SLevel {a : ℝ} (ha : 0 < a) (ha1 : a < 1) :
    RegularPolynomialLevel a 1 (-1) :=
  finitePolynomialLevel ha (by nlinarith) (Or.inr (Or.inl rfl)) (Or.inl (by norm_num))

/-- Constructed 6P_(1/2) radial solution, with radial degree five. -/
noncomputable def hydrogen6PHalfLevel {a : ℝ} (ha : 0 < a) (ha1 : a < 1) :
    RegularPolynomialLevel a 5 1 :=
  finitePolynomialLevel ha (by nlinarith) (Or.inr (Or.inr (Or.inr rfl))) (Or.inl (by norm_num))

/-- Constructed 6P_(3/2) radial solution, with radial degree four. -/
noncomputable def hydrogen6PThreeHalvesLevel {a : ℝ} (ha : 0 < a) (ha1 : a < 1) :
    RegularPolynomialLevel a 4 (-2) :=
  finitePolynomialLevel ha (by nlinarith) (Or.inr (Or.inr (Or.inl rfl))) (Or.inl (by norm_num))

/-- Non-vacuity of all four radial level hypotheses used by the hydrogen comparison.
Only positivity and subcriticality of the coupling are premises. -/
theorem hydrogen_four_levels_exist {a : ℝ} (ha : 0 < a) (ha1 : a < 1) :
    Nonempty (RegularPolynomialLevel a 0 (-1)) ∧
    Nonempty (RegularPolynomialLevel a 1 (-1)) ∧
    Nonempty (RegularPolynomialLevel a 5 1) ∧
    Nonempty (RegularPolynomialLevel a 4 (-2)) :=
  ⟨⟨hydrogen1SLevel ha ha1⟩, ⟨hydrogen2SLevel ha ha1⟩,
    ⟨hydrogen6PHalfLevel ha ha1⟩, ⟨hydrogen6PThreeHalvesLevel ha ha1⟩⟩

example : Nonempty (RegularPolynomialLevel (3 / 5) 5 1) :=
  ⟨hydrogen6PHalfLevel (by norm_num) (by norm_num)⟩

#check finitePolynomialLevel
#check hydrogen_four_levels_exist
assert_no_sorry hydrogen_four_levels_exist
assert_pure_kernel hydrogen_four_levels_exist
assert_pure_kernel finitePolynomialLevel
assert_pure_kernel finitePolynomialLevel_degree

end PhysProof.CoulombDirac
