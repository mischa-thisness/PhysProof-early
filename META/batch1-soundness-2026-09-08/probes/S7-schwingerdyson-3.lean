import PhysProof.Physics.QFT.Axioms.WightmanAxioms

open PhysProof

namespace S7Probe

/-- PURE-KERNEL hypothesis form. If some test function `f` annihilates the vacuum
    (`φ_i(f)Ω = 0`) yet has nonvanishing self-integral, then NO Euler-Lagrange
    operator satisfies `schwingerDysonCondition` for that theory. -/
theorem schwingerDyson_vacuum_annihilating_testfn_yields_false
    {FI : Type*} [Fintype FI] [DecidableEq FI]
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (qft : WightmanTheory FI H)
    (D : (MinkowskiSpace → ℝ) → MinkowskiSpace → ℝ)
    (i : FI) (f : SchwartzSpace4)
    (hann : qft.fieldMap i f ⟨qft.vacuum, qft.vacuum_in_domain⟩ = 0)
    (hnz : (∫ x : EuclideanSpace ℝ (Fin 4), f x * f x) ≠ 0)
    (hSD : schwingerDysonCondition qft D) :
    False := by
  obtain ⟨Df, _hpin, heq⟩ := hSD i f f
  rw [hann, map_zero] at heq
  rw [Submodule.coe_zero, inner_zero_right] at heq
  have hI : (-Complex.I) ≠ 0 := by simp [Complex.I_ne_zero]
  have : ((∫ x : EuclideanSpace ℝ (Fin 4), f x * f x : ℝ) : ℂ) = 0 :=
    (mul_eq_zero.mp heq.symm).resolve_left hI
  exact hnz (by exact_mod_cast this)

#print axioms schwingerDyson_vacuum_annihilating_testfn_yields_false

end S7Probe
