import PhysProof.Targets.ItFromBitBridge
/-! M5 falsity controls at the number operator N_max on ℓ² with its legacy spectral measure
diagOpMaxSpectralMeasure (the s913 positive instance). -/
namespace PhysProof
open Set UnboundedOperator
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

def Supp_m5a {T : UnboundedOperator H} {hsa : T.IsSelfAdjoint} (E : SpectralMeasure T hsa) : Prop :=
  ∀ (l : ℝ), (↑l : ℂ) ∈ T.spectrum →
    ∀ ε : ℝ, 0 < ε → E.pvm.proj (Ioo (l - ε) (l + ε)) = OrthogonalProjection.zero
def Supp_m5b {T : UnboundedOperator H} {hsa : T.IsSelfAdjoint} (E : SpectralMeasure T hsa) : Prop :=
  ∀ (l : ℝ), (↑l : ℂ) ∈ T.spectrum →
    ∀ ε : ℝ, E.pvm.proj (Ioo (l - ε) (l + ε)) ≠ OrthogonalProjection.zero
def Supp_m5c {T : UnboundedOperator H} {hsa : T.IsSelfAdjoint} (E : SpectralMeasure T hsa) : Prop :=
  ∀ (l : ℝ), (↑l : ℂ) ∈ T.resolventSet →
    ∀ ε : ℝ, 0 < ε → E.pvm.proj (Ioo (l - ε) (l + ε)) ≠ OrthogonalProjection.zero

/-- an eigenvalue is a spectral point (T - z not injective) -/
theorem mem_spectrum_of_mem_pointSpectrum (T : UnboundedOperator H) {z : ℂ}
    (hz : z ∈ T.pointSpectrum) : z ∈ T.spectrum := by
  obtain ⟨x, hx0, hx⟩ := hz
  intro hres
  have hinj := hres.1.1
  have h0 : T.shiftByScalar z x = T.shiftByScalar z 0 := by rw [hx, map_zero]
  exact hx0 (hinj h0)

noncomputable abbrev Nsm : SpectralMeasure numberOperatorMax (diagOpMax_isSelfAdjoint_direct _) :=
  diagOpMaxSpectralMeasure (fun n : ℕ => (n : ℝ)) (diagOpMax_isSelfAdjoint_direct _)

theorem one_mem_numberOperatorMax_spectrum : ((1 : ℝ) : ℂ) ∈ numberOperatorMax.spectrum := by
  have := mem_spectrum_of_mem_pointSpectrum numberOperatorMax numberOperatorMax_firstExcited_mem
  simpa using this

/-- M5a refuted: the mutant would zero the band (0,2) around the eigenvalue 1, but the LANDED
theorem says that band is nonzero. -/
theorem m5a_refuted : ¬ Supp_m5a Nsm := by
  intro hm
  have h := hm 1 one_mem_numberOperatorMax_spectrum 1 one_pos
  exact spectralMeasure_supportsSpectrum Nsm 1 one_mem_numberOperatorMax_spectrum 1 one_pos h

/-- M5b refuted (independently of the landed theorem): at ε = 0 the band is empty. -/
theorem m5b_refuted : ¬ Supp_m5b Nsm := by
  intro hm
  have h := hm 1 one_mem_numberOperatorMax_spectrum 0
  apply h
  rw [show Ioo ((1:ℝ) - 0) (1 + 0) = ∅ by simp]
  exact Nsm.pvm.proj_empty

/-- M5c refuted: 1/2 is a real RESOLVENT point of N_max, and the legacy measure vanishes on
(1/4, 3/4) ⊆ (0, 1). -/
theorem m5c_refuted : ¬ Supp_m5c Nsm := by
  intro hm
  have hres : ((1/2 : ℝ) : ℂ) ∈ numberOperatorMax.resolventSet := by
    have := numberOperatorMax_spectrum_empty_Ioo_zero_one (1/2) (by constructor <;> norm_num)
    simpa [UnboundedOperator.spectrum] using this
  have h := hm (1/2) hres (1/4) (by norm_num)
  apply h
  have hz := numberOperatorMax_spectralMeasure_vanishes_Ioo_zero_one
    (Ioo ((1/2 : ℝ) - 1/4) (1/2 + 1/4)) (by intro x hx; constructor <;> linarith [hx.1, hx.2])
  exact hz

#print axioms m5a_refuted
#print axioms m5b_refuted
#print axioms m5c_refuted
end PhysProof
