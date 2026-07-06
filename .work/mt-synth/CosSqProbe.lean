import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Inverse

open Real

theorem cosSq_le_of_arccos_le {r θ : ℝ} (hr1 : -1 ≤ r) (hr2 : r ≤ 1)
    (hθ0 : 0 ≤ θ) (hθ : θ ≤ Real.pi / 2) (hang : Real.arccos r ≤ θ) :
    Real.cos θ ^ 2 ≤ r ^ 2 := by
  have hθπ : θ ≤ Real.pi := by have := Real.pi_pos; linarith
  have hmono : Real.cos θ ≤ Real.cos (Real.arccos r) :=
    Real.cos_le_cos_of_nonneg_of_le_pi (Real.arccos_nonneg r) hθπ hang
  rw [Real.cos_arccos hr1 hr2] at hmono
  have hcos0 : 0 ≤ Real.cos θ := Real.cos_nonneg_of_mem_Icc ⟨by linarith, hθ⟩
  nlinarith [hmono, hcos0]

#check @cosSq_le_of_arccos_le
