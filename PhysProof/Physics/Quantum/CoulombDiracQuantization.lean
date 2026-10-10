/- @dashboard
id: coulomb_dirac_quantization
label: Dirac Coulomb polynomial quantization
phase: 2
difficulty: hard
blocks: coulomb_dirac_polynomial_witness, hydrogen_dirac_enclosure
blockedBy:
witness_level: declared
desc: Derives the relativistic energy condition from the two polynomial radial Dirac equations and a nonzero leading coefficient. A concrete ground-state polynomial pair shows the hypotheses are inhabited. Operator domains, angular separation and completeness of the spectrum remain outside this polynomial model.
relevance: Supplies physical model equations behind a hydrogen correction rather than inserting a fitted frequency shift.
diffRationale: Coefficient extraction, elimination and positive-root selection. No project axiom or experimental datum enters the derivation.
-/

/- NARRATIVE
In units with rest energy one, factor each radial component as r^gamma exp(-lambda r)
times a polynomial. The two equations below are the radial Dirac equations after
that substitution, for potential -a/r. Their highest two powers force both the
mass-shell relation and a E = lambda (N + gamma). Their constant terms force
gamma squared = kappa squared - a squared. This is a necessary quantization
condition for the stated polynomial ansatz, not a construction of a self-adjoint
Dirac Hamiltonian or a completeness theorem. Normalizability, domain membership,
and the general existence of excited-state solutions are not proved here.
-/

/- PLAIN
A relativistic electron model supplies two linked equations. A finite polynomial
solution can satisfy them only at particular energies. The proof extracts that
restriction before comparing any numbers with a measured spectral line.
confidence: 88
breaks: Solving these polynomial equations is only one part of the full operator and measurement model.
-/

/- REFERENCES
PAPER: Ciftci, Hall and Saad, Iterative solutions to the Dirac equation (2005)
  url: https://arxiv.org/abs/math-ph/0505069
  "Radial Coulomb equations (2.4)-(2.10) and terminating-series energy condition."
-/

import Mathlib.Algebra.Polynomial.Derivative
import Mathlib.Data.Real.Sqrt
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Positivity
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

namespace PhysProof.CoulombDirac
open Polynomial

/-- Radial Dirac equations after removing r^gamma exp(-lambda r), in units m=c=hbar=1.
The energy E includes rest energy. These equations are the explicit physical model. -/
def RadialPolynomialSystem (a E gamma kappa lambda : ℝ) (p q : ℝ[X]) : Prop :=
  X * p.derivative + C (gamma + kappa) * p - C lambda * X * p -
    C (E + 1) * X * q - C a * q = 0 ∧
  X * q.derivative + C (gamma - kappa) * q - C lambda * X * q +
    C (E - 1) * X * p + C a * p = 0

#check RadialPolynomialSystem

private theorem coeff_X_derivative (p : ℝ[X]) (n : ℕ) :
    (X * p.derivative).coeff n = (n : ℝ) * p.coeff n := by
  cases n with
  | zero => simp
  | succ n => simp [coeff_derivative, mul_comm]

/-- Finite polynomial termination forces the relativistic mass shell and quantization.
The energy is derived from the coupled equations, not assumed as a spectral formula. -/
theorem polynomial_quantization {a E gamma kappa lambda : ℝ} {p q : ℝ[X]} {N : ℕ}
    (hs : RadialPolynomialSystem a E gamma kappa lambda p q)
    (hp : p.natDegree ≤ N) (hq : q.natDegree ≤ N) (hlead : p.coeff N ≠ 0) :
    E ^ 2 + lambda ^ 2 = 1 ∧ a * E = lambda * ((N : ℝ) + gamma) := by
  have hpz : p.coeff (N + 1) = 0 := coeff_eq_zero_of_natDegree_lt (by omega)
  have hqz : q.coeff (N + 1) = 0 := coeff_eq_zero_of_natDegree_lt (by omega)
  have ft := congrArg (fun f : ℝ[X] => f.coeff (N + 1)) hs.1
  have gt := congrArg (fun f : ℝ[X] => f.coeff (N + 1)) hs.2
  simp only [coeff_add, coeff_sub, coeff_C_mul, mul_assoc, coeff_X_mul,
    coeff_derivative, hpz, hqz, mul_zero, add_zero, zero_add, coeff_zero] at ft gt
  have t1 : lambda * p.coeff N + (E + 1) * q.coeff N = 0 := by linarith
  have t2 : lambda * q.coeff N + (1 - E) * p.coeff N = 0 := by linarith
  have shell : E ^ 2 + lambda ^ 2 - 1 = 0 := by
    have h : (E ^ 2 + lambda ^ 2 - 1) * p.coeff N = 0 := by
      linear_combination lambda * t1 - (E + 1) * t2
    exact (mul_eq_zero.mp h).resolve_right hlead
  have fn := congrArg (fun f : ℝ[X] => f.coeff N) hs.1
  have gn := congrArg (fun f : ℝ[X] => f.coeff N) hs.2
  simp only [coeff_add, coeff_sub, mul_assoc, coeff_C_mul, coeff_X_derivative,
    coeff_zero] at fn gn
  have quant : lambda * ((N : ℝ) + gamma) - a * E = 0 := by
    have h : (lambda * ((N : ℝ) + gamma) - a * E) * p.coeff N = 0 := by
      linear_combination (lambda * fn - (E + 1) * gn +
        ((N : ℝ) + gamma - kappa) * t1 + a * t2 + (X * p).coeff N * shell) / 2
    exact (mul_eq_zero.mp h).resolve_right hlead
  constructor <;> linarith

/-- The nonzero constant coefficient fixes the Coulomb exponent. -/
theorem polynomial_origin_condition {a E gamma kappa lambda : ℝ} {p q : ℝ[X]}
    (hs : RadialPolynomialSystem a E gamma kappa lambda p q) (hp : p.coeff 0 ≠ 0) :
    gamma ^ 2 = kappa ^ 2 - a ^ 2 := by
  have f := congrArg (fun r : ℝ[X] => r.coeff 0) hs.1
  have g := congrArg (fun r : ℝ[X] => r.coeff 0) hs.2
  simp only [coeff_add, coeff_sub, mul_assoc, coeff_C_mul, coeff_X_mul_zero,
    mul_zero, add_zero, zero_add, sub_zero, coeff_zero] at f g
  have h : (gamma ^ 2 - kappa ^ 2 + a ^ 2) * p.coeff 0 = 0 := by
    linear_combination (gamma - kappa) * f + a * g
  have := (mul_eq_zero.mp h).resolve_right hp
  linarith

/-- Positive-energy root selected from the two independently derived constraints. -/
theorem energy_from_quantization {a E lambda d : ℝ} (hE : 0 ≤ E) (hd : 0 < d)
    (hshell : E ^ 2 + lambda ^ 2 = 1) (hq : a * E = lambda * d) :
    E = d / Real.sqrt (d ^ 2 + a ^ 2) := by
  have hx : 0 < d ^ 2 + a ^ 2 := by positivity
  have hr := Real.sq_sqrt (le_of_lt hx)
  have hrp := Real.sqrt_pos.2 hx
  have heq : (E * Real.sqrt (d ^ 2 + a ^ 2)) ^ 2 = d ^ 2 := by
    nlinarith [sq_nonneg (a * E - lambda * d),
      show (a * E) ^ 2 = (lambda * d) ^ 2 from congrArg (fun x : ℝ => x ^ 2) hq]
  have hp : E * Real.sqrt (d ^ 2 + a ^ 2) = d := by
    nlinarith [mul_nonneg hE (le_of_lt hrp)]
  exact (eq_div_iff (ne_of_gt hrp)).2 hp

/-- The positive root evaluated by the enclosure module. N is the radial polynomial degree. -/
noncomputable def energy (a : ℝ) (N : ℕ) (k : ℝ) : ℝ :=
  let d := (N : ℝ) + Real.sqrt (k ^ 2 - a ^ 2)
  d / Real.sqrt (d ^ 2 + a ^ 2)

/-- The numerical energy function is forced by the radial equations, with the regular
positive Coulomb exponent and the positive-energy branch stated explicitly. -/
theorem polynomial_energy {a E gamma kappa lambda : ℝ} {p q : ℝ[X]} {N : ℕ}
    (hs : RadialPolynomialSystem a E gamma kappa lambda p q)
    (hp : p.natDegree ≤ N) (hq : q.natDegree ≤ N)
    (hlead : p.coeff N ≠ 0) (hzero : p.coeff 0 ≠ 0)
    (hgamma : 0 < gamma) (hE : 0 ≤ E) : E = energy a N kappa := by
  have horigin := polynomial_origin_condition hs hzero
  have hg : Real.sqrt (kappa ^ 2 - a ^ 2) = gamma := by
    rw [← horigin, Real.sqrt_sq hgamma.le]
  have h := polynomial_quantization hs hp hq hlead
  simpa [energy, hg] using energy_from_quantization hE
    (show 0 < (N : ℝ) + gamma by positivity) h.1 h.2

/-- A regular finite-polynomial radial solution. The fields expose model premises;
none of them assumes the energy formula later derived from the equations. -/
structure RegularPolynomialLevel (a : ℝ) (N : ℕ) (kappa : ℝ) where
  E : ℝ
  gamma : ℝ
  lambda : ℝ
  p : ℝ[X]
  q : ℝ[X]
  equations : RadialPolynomialSystem a E gamma kappa lambda p q
  p_degree : p.natDegree ≤ N
  q_degree : q.natDegree ≤ N
  leading_nonzero : p.coeff N ≠ 0
  constant_nonzero : p.coeff 0 ≠ 0
  gamma_pos : 0 < gamma
  energy_nonneg : 0 ≤ E
  decay_pos : 0 < lambda

/-- The bundled radial solution has the derived energy. -/
theorem RegularPolynomialLevel.energy_eq {a kappa : ℝ} {N : ℕ}
    (s : RegularPolynomialLevel a N kappa) : s.E = energy a N kappa :=
  polynomial_energy s.equations s.p_degree s.q_degree s.leading_nonzero
    s.constant_nonzero s.gamma_pos s.energy_nonneg

theorem energy_neg_k (a : ℝ) (N : ℕ) (k : ℝ) : energy a N (-k) = energy a N k := by
  simp [energy]

/-- Binding energy divided by squared coupling. Cancelling this common factor
before interval arithmetic avoids a loss of precision between large rest energies. -/
noncomputable def scaledBinding (x : ℝ) (N : ℕ) (k : ℝ) : ℝ :=
  let d := (N : ℝ) + Real.sqrt (k ^ 2 - x)
  let s := Real.sqrt (d ^ 2 + x)
  1 / (s * (s + d))

/-- Exact rationalization, including every order of the one-body Dirac correction. -/
theorem energy_eq_scaledBinding (a : ℝ) (N : ℕ) (k : ℝ) (ha : 0 < a) :
    energy a N k = 1 - a ^ 2 * scaledBinding (a ^ 2) N k := by
  let d := (N : ℝ) + Real.sqrt (k ^ 2 - a ^ 2)
  have hd : 0 ≤ d := by dsimp [d]; positivity
  have hx : 0 < d ^ 2 + a ^ 2 := by positivity
  have hs := Real.sq_sqrt hx.le
  have hsp := Real.sqrt_pos.2 hx
  change d / Real.sqrt (d ^ 2 + a ^ 2) =
    1 - a ^ 2 * (1 / (Real.sqrt (d ^ 2 + a ^ 2) * (Real.sqrt (d ^ 2 + a ^ 2) + d)))
  field_simp
  nlinarith

/-- Non-vacuity: a nonzero ground-state polynomial pair for any 0<a<1.
This checks both radial equations, not just the final energy relation. -/
theorem ground_polynomial_witness {a : ℝ} (ha : 0 < a) (ha1 : a < 1) :
    RadialPolynomialSystem a (Real.sqrt (1 - a ^ 2)) (Real.sqrt (1 - a ^ 2)) (-1) a
      (C (1 + Real.sqrt (1 - a ^ 2))) (C (-a)) := by
  have hs := Real.sq_sqrt (show 0 ≤ 1 - a ^ 2 by nlinarith)
  have hc : (C (Real.sqrt (1 - a ^ 2)) : ℝ[X]) ^ 2 = 1 - (C a) ^ 2 := by
    simpa using congrArg (C : ℝ →+* ℝ[X]) hs
  constructor
  · simp only [derivative_C, derivative_one, mul_zero, zero_add, map_add, map_sub, map_neg, map_one]
    linear_combination hc
  · simp only [derivative_C, derivative_one, mul_zero, zero_add, map_add, map_sub, map_neg, map_one]
    linear_combination X * hc

example : RadialPolynomialSystem (3 / 5) (4 / 5) (4 / 5) (-1) (3 / 5)
    (C (9 / 5)) (C (-3 / 5)) := by
  have h := ground_polynomial_witness (a := (3 / 5 : ℝ)) (by norm_num) (by norm_num)
  have hr : Real.sqrt (1 - (3 / 5 : ℝ) ^ 2) = 4 / 5 :=
    (Real.sqrt_eq_iff_eq_sq (by norm_num) (by norm_num)).2 (by norm_num)
  rw [hr] at h
  convert h using 1 <;> norm_num

#check polynomial_quantization
#check energy_from_quantization
assert_no_sorry polynomial_quantization
assert_pure_kernel polynomial_quantization
assert_pure_kernel polynomial_origin_condition
assert_pure_kernel energy_from_quantization
assert_pure_kernel ground_polynomial_witness
assert_pure_kernel polynomial_energy
assert_pure_kernel RegularPolynomialLevel.energy_eq
assert_pure_kernel energy_eq_scaledBinding
end PhysProof.CoulombDirac
