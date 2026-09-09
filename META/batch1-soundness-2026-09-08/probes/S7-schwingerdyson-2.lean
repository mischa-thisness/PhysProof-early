import PhysProof.Physics.QFT.FreeField.ScalarField
import PhysProof.Physics.QFT.Axioms.WightmanAxioms

open PhysProof

namespace S7Probe

/-- REDUCTION: if there is a test function whose mass-shell restriction vanishes
    but whose self-integral does not, then `schwingerDysonCondition` fails at the
    repository's own free scalar field for EVERY Euler-Lagrange operator. -/
theorem sd_false_at_freeScalarField
    (m : ℝ) (hm : 0 < m)
    (f : SchwartzSpace4)
    (hoff : massShellRestriction m hm f = 0)
    (hnz : (∫ x : EuclideanSpace ℝ (Fin 4), f x * f x) ≠ 0)
    (D : (MinkowskiSpace → ℝ) → MinkowskiSpace → ℝ)
    (hSD : schwingerDysonCondition (freeScalarField m hm) D) :
    False := by
  obtain ⟨Df, _hpin, heq⟩ := hSD () f f
  have h2 := freeScalarField_twoPoint m hm Df f
  rw [hoff, inner_zero_right] at h2
  -- h2 : smearedWightmanFunction (freeScalarField m hm) [((), Df), ((), f)] = 0
  have hL : (0 : ℂ) = -Complex.I * ((∫ x : EuclideanSpace ℝ (Fin 4), f x * f x : ℝ) : ℂ) := by
    rw [← h2]; exact heq
  have : ((∫ x : EuclideanSpace ℝ (Fin 4), f x * f x : ℝ) : ℂ) = 0 := by
    have hI : (-Complex.I) ≠ 0 := by simp [Complex.I_ne_zero]
    exact (mul_eq_zero.mp hL.symm).resolve_left hI
  exact hnz (by exact_mod_cast this)

#print axioms sd_false_at_freeScalarField

end S7Probe
