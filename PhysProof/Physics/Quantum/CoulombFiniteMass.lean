/- @dashboard
id: coulomb_finite_mass
label: Hydrogen — displayed finite-mass energy terms
phase: 2
difficulty: medium
blocks: hydrogen_recoil_enclosure
blockedBy: coulomb_dirac_quantization
witness_level: declared
desc: Algebraic consequences of the displayed hydrogen mass terms in CODATA 2022 Eq. 30, using the derived Coulomb–Dirac energy. The angular term cancels in the 1:2 P centroid. The quadratic mass term lowers the transition ratio. The physical derivation of the mass formula and its omitted terms remain open.
relevance: Separates a state-dependent mass correction from a common reduced-mass scale, which cancels from both transitions.
diffRationale: Exact mass algebra, centroid cancellation and a signed ratio identity; no fit to hydrogen frequencies.
-/

/- # Displayed finite-mass Dirac terms

Model input: CODATA 2022, arXiv:2409.03787v1, Eq. (30). Energies are
in electron rest-energy units; `rho` is the proton/electron mass ratio.
This is the displayed truncation, not an exact two-body spectrum. The ellipsis,
the additional recoil in Sec. III.1.2, radiation and nuclear size are unbounded
here. The one-body energy is derived from radial equations in the imported
module; the finite-mass formula itself is an explicitly specified model.
-/

import PhysProof.Physics.Quantum.CoulombDiracQuantization

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

namespace PhysProof.CoulombFiniteMass

/-- Reduced mass in electron-mass units. -/
noncomputable def reducedMass (rho : ℝ) : ℝ := rho / (1 + rho)

/-- The first three displayed terms of Eq. (30), in electron rest-energy units. -/
noncomputable def quadraticEnergy (rho f : ℝ) : ℝ :=
  1 + rho + (f - 1) * reducedMass rho -
    (f - 1) ^ 2 * (reducedMass rho) ^ 2 / (2 * (1 + rho))

/-- Displayed angular mass term; zero on S levels. `n` is principal quantum number. -/
noncomputable def angularShift (x rho : ℝ) (n l : ℕ) (kappa : ℝ) : ℝ :=
  if l = 0 then 0 else
    x ^ 2 * reducedMass rho ^ 3 / (2 * (n : ℝ) ^ 3 * rho ^ 2 * kappa * (2 * l + 1))

noncomputable def displayedEnergy (x rho f : ℝ) (n l : ℕ) (kappa : ℝ) : ℝ :=
  quadraticEnergy rho f + angularShift x rho n l kappa

/-- Coefficient after factoring the common reduced mass and alpha squared. -/
noncomputable def massCoefficient (x rho : ℝ) : ℝ := x * rho / (2 * (1 + rho) ^ 2)

noncomputable def binding (x rho : ℝ) (N : ℕ) (k : ℝ) : ℝ :=
  let b := CoulombDirac.scaledBinding x N k
  b + massCoefficient x rho * b ^ 2

/-- Reconnect the finite-mass formula to the already derived one-body energy. -/
theorem quadraticEnergy_eq_binding (a rho : ℝ) (N : ℕ) (k : ℝ)
    (ha : 0 < a) (hr : 0 < rho) :
    quadraticEnergy rho (CoulombDirac.energy a N k) =
      1 + rho - reducedMass rho * a ^ 2 * binding (a ^ 2) rho N k := by
  rw [CoulombDirac.energy_eq_scaledBinding a N k ha]
  unfold quadraticEnergy binding massCoefficient reducedMass
  field_simp [ne_of_gt (show 0 < 1 + rho by linarith)]
  <;> ring

/-- Exact angular cancellation in the hyperfine-corrected 6P centroid.
It does not assert that other spin-dependent or recoil terms cancel. -/
theorem angular_centroid_cancels (x rho : ℝ) :
    (angularShift x rho 6 1 1 + 2 * angularShift x rho 6 1 (-2)) / 3 = 0 := by
  simp only [angularShift, show ¬ (1 : ℕ) = 0 by decide, ↓reduceIte]
  push_cast
  ring

noncomputable def transition12 (x rho : ℝ) : ℝ := binding x rho 0 1 - binding x rho 1 1
noncomputable def transition26 (x rho : ℝ) : ℝ :=
  binding x rho 1 1 - (binding x rho 5 1 + 2 * binding x rho 4 2) / 3
noncomputable def transitionRatio (x rho : ℝ) : ℝ := transition26 x rho / transition12 x rho

theorem transition12_matches_energy (a rho : ℝ) (ha : 0 < a) (hr : 0 < rho) :
    displayedEnergy (a ^ 2) rho (CoulombDirac.energy a 1 1) 2 0 (-1) -
      displayedEnergy (a ^ 2) rho (CoulombDirac.energy a 0 1) 1 0 (-1) =
      reducedMass rho * a ^ 2 * transition12 (a ^ 2) rho := by
  simp only [displayedEnergy, angularShift, ↓reduceIte, add_zero]
  rw [quadraticEnergy_eq_binding a rho 1 1 ha hr,
    quadraticEnergy_eq_binding a rho 0 1 ha hr]
  unfold transition12
  ring

theorem transition26_matches_energy (a rho : ℝ) (ha : 0 < a) (hr : 0 < rho) :
    (displayedEnergy (a ^ 2) rho (CoulombDirac.energy a 5 1) 6 1 1 +
      2 * displayedEnergy (a ^ 2) rho (CoulombDirac.energy a 4 2) 6 1 (-2)) / 3 -
      displayedEnergy (a ^ 2) rho (CoulombDirac.energy a 1 1) 2 0 (-1) =
      reducedMass rho * a ^ 2 * transition26 (a ^ 2) rho := by
  have hc := angular_centroid_cancels (a ^ 2) rho
  simp only [displayedEnergy]
  rw [quadraticEnergy_eq_binding a rho 5 1 ha hr,
    quadraticEnergy_eq_binding a rho 4 2 ha hr,
    quadraticEnergy_eq_binding a rho 1 1 ha hr]
  simp only [angularShift, ↓reduceIte] at hc ⊢
  unfold transition26
  linarith

/-- Algebra behind the sign: the centroid variance is nonnegative. The two
denominator hypotheses are checked from binding-energy bounds by consumers. -/
theorem ratio_shift_identity (b1 b2 p q y : ℝ)
    (ht : b1 - b2 ≠ 0) (hd : b1 + y * b1 ^ 2 - (b2 + y * b2 ^ 2) ≠ 0) :
    ((b2 + y * b2 ^ 2) - ((p + y * p ^ 2) + 2 * (q + y * q ^ 2)) / 3) /
        (b1 + y * b1 ^ 2 - (b2 + y * b2 ^ 2)) -
      (b2 - (p + 2 * q) / 3) / (b1 - b2) =
      -y * ((b1 - (p + 2 * q) / 3) * (b2 - (p + 2 * q) / 3) +
        2 * (p - q) ^ 2 / 9) / (b1 + y * b1 ^ 2 - (b2 + y * b2 ^ 2)) := by
  generalize he : b1 + y * b1 ^ 2 - (b2 + y * b2 ^ 2) = d at *
  field_simp [ht, hd]
  rw [← he]
  ring

#check quadraticEnergy_eq_binding
#check angular_centroid_cancels
example : angularShift (1 / 4) 1836 1 0 (-1) = 0 := by norm_num [angularShift]
assert_pure_kernel quadraticEnergy_eq_binding
assert_pure_kernel angular_centroid_cancels
assert_pure_kernel ratio_shift_identity
end PhysProof.CoulombFiniteMass
