/-
Route A probe 3 — replacing the confinement premise by theorems.
 Layer T (explicit spectrum): sin((n+1)πx/ℓ) is a Dirichlet eigenmode of
   -d²/dx² on [0,ℓ] with frequency (n+1)π/ℓ; every such frequency is ≥ π/ℓ;
   a CavityEmbedding with ℓ ≤ 2R therefore satisfies DirichletConfined R as a
   THEOREM.
 Layer W (lowest mode, any mode): Dirichlet–Wirtinger inequality (sorry — the
   one genuinely hard lemma), and the corollary that EVERY Dirichlet eigenmode
   has ω ≥ π/ℓ, proved here FROM Wirtinger by integration by parts.
-/
import Mathlib
import PhysProof.Physics.Quantum.BekensteinBound

set_option autoImplicit false

namespace PhysProof
namespace QuantumDarwinism

open scoped BigOperators
open Real intervalIntegral MeasureTheory

def DirichletConfined {N : ℕ} (R : ℝ) (ω : Fin N → ℝ) : Prop :=
  ∀ k, Real.pi / (2 * R) ≤ ω k

/-- Frequency of the n-th (0-indexed) Dirichlet mode of a massless field
(c = 1) on a segment of length ℓ. -/
noncomputable def dirichletModeFreq (ℓ : ℝ) (n : ℕ) : ℝ := ((n : ℝ) + 1) * Real.pi / ℓ

/-- The n-th Dirichlet mode profile. -/
noncomputable def dirichletMode (ℓ : ℝ) (n : ℕ) (x : ℝ) : ℝ :=
  Real.sin (dirichletModeFreq ℓ n * x)

theorem dirichletMode_zero (ℓ : ℝ) (n : ℕ) : dirichletMode ℓ n 0 = 0 := by
  simp [dirichletMode]

theorem dirichletMode_end (ℓ : ℝ) (hℓ : 0 < ℓ) (n : ℕ) : dirichletMode ℓ n ℓ = 0 := by
  unfold dirichletMode dirichletModeFreq
  have : ((n : ℝ) + 1) * Real.pi / ℓ * ℓ = ((n + 1 : ℕ) : ℤ) * Real.pi := by
    field_simp; push_cast; ring
  rw [this]
  exact Real.sin_int_mul_pi _

/-- First derivative of the mode. -/
theorem dirichletMode_hasDerivAt (ℓ : ℝ) (n : ℕ) (x : ℝ) :
    HasDerivAt (dirichletMode ℓ n)
      (dirichletModeFreq ℓ n * Real.cos (dirichletModeFreq ℓ n * x)) x := by
  unfold dirichletMode
  have h := ((hasDerivAt_id x).const_mul (dirichletModeFreq ℓ n)).sin
  simpa [mul_comm] using h

/-- **Eigenmode equation**: u'' = -ω² u. -/
theorem dirichletMode_eigen (ℓ : ℝ) (n : ℕ) (x : ℝ) :
    HasDerivAt (fun y => dirichletModeFreq ℓ n * Real.cos (dirichletModeFreq ℓ n * y))
      (-(dirichletModeFreq ℓ n) ^ 2 * dirichletMode ℓ n x) x := by
  unfold dirichletMode
  have h := (((hasDerivAt_id x).const_mul (dirichletModeFreq ℓ n)).cos).const_mul
    (dirichletModeFreq ℓ n)
  convert h using 1
  simp; ring

/-- Every Dirichlet frequency is at least the fundamental π/ℓ. -/
theorem dirichletModeFreq_ge_fundamental (ℓ : ℝ) (hℓ : 0 < ℓ) (n : ℕ) :
    Real.pi / ℓ ≤ dirichletModeFreq ℓ n := by
  unfold dirichletModeFreq
  rw [div_le_div_iff_of_pos_right hℓ]
  have : (1 : ℝ) ≤ (n : ℝ) + 1 := by linarith [(Nat.cast_nonneg n : (0:ℝ) ≤ n)]
  nlinarith [Real.pi_pos]

/-- A cavity embedding: the region of circumscribing radius R contains a
segment of length ℓ ≤ 2R on which a massless field obeys Dirichlet
conditions; fragment k is the occupation of mode `mode k`. -/
structure CavityEmbedding (N : ℕ) where
  R : ℝ
  hR : 0 < R
  ℓ : ℝ
  hℓ : 0 < ℓ
  hℓR : ℓ ≤ 2 * R
  mode : Fin N → ℕ

noncomputable def CavityEmbedding.ω {N : ℕ} (M : CavityEmbedding N) (k : Fin N) : ℝ :=
  dirichletModeFreq M.ℓ (M.mode k)

/-- **The confinement premise, now a theorem** for every cavity embedding. -/
theorem CavityEmbedding.confined {N : ℕ} (M : CavityEmbedding N) :
    DirichletConfined M.R M.ω := by
  intro k
  have h1 := dirichletModeFreq_ge_fundamental M.ℓ M.hℓ (M.mode k)
  have h2 : Real.pi / (2 * M.R) ≤ Real.pi / M.ℓ :=
    div_le_div_of_nonneg_left Real.pi_pos.le M.hℓ M.hℓR
  exact h2.trans h1

/-! ### Layer W — Dirichlet–Wirtinger (the hard lemma) and its corollary -/

/-- **Dirichlet–Wirtinger inequality** (1-D Poincaré with sharp constant):
for f vanishing at both ends of [0,ℓ], (π/ℓ)²∫f² ≤ ∫f'². NOT in Mathlib.
Planned proof: phase-twist h = f·e^{-iπx/ℓ} (h 0 = h ℓ = 0), then
`fourierCoeffOn_of_hasDerivAt` + `tsum_sq_fourierCoeffOn` (Parseval), the
twisted derivative having coefficients i(2n+1)π/ℓ·ĥ(n), |2n+1| ≥ 1. -/
theorem dirichlet_wirtinger (ℓ : ℝ) (hℓ : 0 < ℓ) (f f' : ℝ → ℝ)
    (hf : ∀ x ∈ Set.uIcc 0 ℓ, HasDerivAt f (f' x) x)
    (hf' : ContinuousOn f' (Set.uIcc 0 ℓ))
    (h0 : f 0 = 0) (hℓ0 : f ℓ = 0) :
    (Real.pi / ℓ) ^ 2 * ∫ x in (0:ℝ)..ℓ, f x ^ 2 ≤ ∫ x in (0:ℝ)..ℓ, f' x ^ 2 := by
  sorry

/-- **Every Dirichlet eigenmode has frequency ≥ π/ℓ** — from Wirtinger by one
integration by parts (∫u'² = -∫u·u'' = ω²∫u², boundary terms vanish). This is
the "minimum localization energy" as a theorem about ALL modes, not a
definition of the spectrum. -/
theorem dirichlet_eigen_freq_ge (ℓ : ℝ) (hℓ : 0 < ℓ) (u u' : ℝ → ℝ) (ω : ℝ)
    (hω : 0 ≤ ω)
    (hu : ∀ x ∈ Set.uIcc 0 ℓ, HasDerivAt u (u' x) x)
    (hu' : ∀ x ∈ Set.uIcc 0 ℓ, HasDerivAt u' (-ω ^ 2 * u x) x)
    (hu'c : ContinuousOn u' (Set.uIcc 0 ℓ))
    (h0 : u 0 = 0) (hℓ0 : u ℓ = 0)
    (hnz : 0 < ∫ x in (0:ℝ)..ℓ, u x ^ 2) :
    Real.pi / ℓ ≤ ω := by
  have hW := dirichlet_wirtinger ℓ hℓ u u' hu hu'c h0 hℓ0
  -- integration by parts: ∫ u' * u' = [u u'] - ∫ u * u'' = ω² ∫ u²
  have huc : ContinuousOn u (Set.uIcc 0 ℓ) :=
    fun x hx => (hu x hx).continuousAt.continuousWithinAt
  have hibp := intervalIntegral.integral_mul_deriv_eq_deriv_mul hu hu'
    (hu'c.intervalIntegrable)
    ((ContinuousOn.mul (continuousOn_const) huc).intervalIntegrable)
  have hkey : ∫ x in (0:ℝ)..ℓ, u' x ^ 2 = ω ^ 2 * ∫ x in (0:ℝ)..ℓ, u x ^ 2 := by
    have e1 : ∫ x in (0:ℝ)..ℓ, u x * (-ω ^ 2 * u x) =
        -(ω ^ 2 * ∫ x in (0:ℝ)..ℓ, u x ^ 2) := by
      rw [← intervalIntegral.integral_const_mul, ← intervalIntegral.integral_neg]
      congr 1; ext x; ring
    have e2 : ∫ x in (0:ℝ)..ℓ, u' x ^ 2 = ∫ x in (0:ℝ)..ℓ, u' x * u' x := by
      congr 1; ext x; ring
    rw [e2]
    rw [e1, h0, hℓ0] at hibp
    linarith
  rw [hkey] at hW
  have hsq : (Real.pi / ℓ) ^ 2 ≤ ω ^ 2 := le_of_mul_le_mul_right hW hnz
  have hpl : 0 ≤ Real.pi / ℓ := div_nonneg Real.pi_pos.le hℓ.le
  exact (pow_le_pow_iff_left₀ hpl hω (by norm_num)).mp hsq

#print axioms CavityEmbedding.confined
#print axioms dirichletMode_eigen
#print axioms dirichletMode_end
#print axioms dirichlet_eigen_freq_ge

end QuantumDarwinism
end PhysProof
