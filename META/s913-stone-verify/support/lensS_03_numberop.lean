import PhysProof.Targets.ItFromBitBridge
open PhysProof PhysProof.UnboundedOperator

namespace S3

noncomputable abbrev N : UnboundedOperator DiagH := numberOperatorMax
noncomputable abbrev hN : N.IsSelfAdjoint := diagOpMax_isSelfAdjoint_direct _
noncomputable abbrev EN : SpectralMeasure N hN :=
  diagOpMaxSpectralMeasure (fun n : ℕ => (n : ℝ)) (diagOpMax_isSelfAdjoint_direct _)

/-- Half 1a: `1 ∈ σ(N)`. -/
theorem one_mem_spectrum : ((1 : ℝ) : ℂ) ∈ N.spectrum := by
  rw [numberOperatorMax_spectrum_eq]
  exact ⟨1, by norm_num⟩

/-- Half 1b: every band around 1 has nonzero legacy projection (supports lemma at l = 1). -/
theorem band_around_one_ne_zero (ε : ℝ) (hε : 0 < ε) :
    EN.pvm.proj (Set.Ioo (1 - ε) (1 + ε)) ≠ OrthogonalProjection.zero :=
  spectralMeasure_supportsSpectrum EN 1 one_mem_spectrum ε hε

/-- Half 2a: `1/2 ∉ σ(N)`. -/
theorem half_not_mem_spectrum : ((1/2 : ℝ) : ℂ) ∉ N.spectrum :=
  numberOperatorMax_spectrum_empty_Ioo_zero_one (1/2) ⟨by norm_num, by norm_num⟩

/-- Half 2b: the band `(1/4, 3/4)` around `1/2` has zero legacy projection. -/
theorem band_around_half_eq_zero :
    EN.pvm.proj (Set.Ioo (1/2 - 1/4) (1/2 + 1/4)) = OrthogonalProjection.zero :=
  numberOperatorMax_spectralMeasure_vanishes_Ioo_zero_one _
    (fun x hx => ⟨by linarith [hx.1], by linarith [hx.2]⟩)

/-- Borel grade, both halves of `mem_spectrum_unbOperatorB_idℂ_iff` on the SAME operator. -/
noncomputable abbrev EB : BorelPVM DiagH := EN.pvm.toBorelPVM

theorem N_eq_unbOperatorB : N = BorelPVM.unbOperatorB EB idℂ idℂ_measurable :=
  eq_unbOperatorB_of_spectralMeasure N hN EN

/-- ⇒ half at l = 1: 1 ∈ σ(∫λ dE_B) so every Borel band around 1 is nonzero. -/
theorem borel_band_around_one_ne_zero (ε : ℝ) (hε : 0 < ε) :
    EB.proj (Set.Ioo (1 - ε) (1 + ε)) measurableSet_Ioo ≠ OrthogonalProjection.zero := by
  have h1 : ((1 : ℝ) : ℂ) ∈ (BorelPVM.unbOperatorB EB idℂ idℂ_measurable).spectrum := by
    rw [← N_eq_unbOperatorB]; exact one_mem_spectrum
  exact (BorelPVM.mem_spectrum_unbOperatorB_idℂ_iff EB 1).1 h1 ε hε

/-- ⇐ half at l = 1/2: the Borel band (1/4, 3/4) is zero, so 1/2 is in the resolvent set of N. -/
theorem half_mem_resolventSet_via_band :
    ((1/2 : ℝ) : ℂ) ∈ N.resolventSet := by
  have h0 : EB.proj (Set.Ioo (1/2 - 1/4) (1/2 + 1/4)) measurableSet_Ioo
      = OrthogonalProjection.zero := band_around_half_eq_zero
  have := BorelPVM.mem_resolventSet_of_proj_Ioo_eq_zero EB (1/2) (1/4) (by norm_num) h0
  rw [← N_eq_unbOperatorB] at this
  exact this

/-- and the iff ⇐ direction confirms 1/2 ∉ σ independently of DiagonalOperatorSpectrum's resolvent. -/
theorem half_not_mem_spectrum_via_iff :
    ((1/2 : ℝ) : ℂ) ∉ (BorelPVM.unbOperatorB EB idℂ idℂ_measurable).spectrum := by
  intro h
  have := (BorelPVM.mem_spectrum_unbOperatorB_idℂ_iff EB (1/2)).1 h (1/4) (by norm_num)
  exact this band_around_half_eq_zero

end S3

#print axioms S3.band_around_one_ne_zero
#print axioms S3.band_around_half_eq_zero
#print axioms S3.borel_band_around_one_ne_zero
#print axioms S3.half_mem_resolventSet_via_band
#print axioms S3.half_not_mem_spectrum_via_iff
