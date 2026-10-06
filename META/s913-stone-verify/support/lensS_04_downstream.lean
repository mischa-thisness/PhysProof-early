import PhysProof.Targets.YangMillsMassGap
import PhysProof.Physics.CondensedMatter.BandGap
open PhysProof

-- (a) Yang-Mills consumer: original vs. landed companion
#check @PhysProof.yang_mills_it_from_bit
#check @PhysProof.yang_mills_it_from_bit_of_hasMassGap
#print axioms PhysProof.yang_mills_it_from_bit
#print axioms PhysProof.yang_mills_it_from_bit_of_hasMassGap

-- (b) BandGap consumer: the `example` at BandGap.lean:1204-1218, hE_support discharged
example
    {H_space : Type*} [NormedAddCommGroup H_space]
    [InnerProductSpace ℂ H_space] [CompleteSpace H_space]
    (H_crystal : UnboundedOperator H_space)
    (hsa : H_crystal.IsSelfAdjoint)
    (E : SpectralMeasure H_crystal hsa)
    (Δ : ℝ)
    (hgap : HasBandGap H_crystal hsa E Δ)
    (spec : FiniteSpectrum)
    (hembed : FiniteSpectrumEmbedsInSpectrum spec H_crystal)
    (h0 : (0 : Nat) ∈ spec)
    (hexcited : ∃ e ∈ spec, 2 ≤ e)
    (hΔ_large : 1 < Δ) :
    ∃ (Δ_fin : ℕ), FiniteSpectrumHasGap spec Δ_fin :=
  it_from_bit_bridge_unconditional H_crystal hsa E spec hembed Δ hgap h0 hexcited hΔ_large

-- (c) the in-file consumer mathlib_debt_spectralMeasure_Ici_nonzero_of_excited, hE_support discharged
theorem S4_Ici_nonzero_of_excited_unconditional
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) (Δ r : ℝ) (hΔ_pos : 0 < Δ) (hr_ge : Δ ≤ r)
    (hr_spec : (↑r : ℂ) ∈ T.spectrum)
    (hgap_below : ∀ S : Set ℝ, S ⊆ Set.Ioo 0 Δ → E.pvm.proj S = OrthogonalProjection.zero)
    (hzero : E.pvm.proj (Set.Ici Δ) = OrthogonalProjection.zero) : False :=
  mathlib_debt_spectralMeasure_Ici_nonzero_of_excited T hsa E Δ r hΔ_pos hr_ge hr_spec
    (spectralMeasure_supportsSpectrum E) hgap_below hzero
#print axioms S4_Ici_nonzero_of_excited_unconditional

-- (d) with s913, hgap_below in (c) is ALSO redundant: a spectral point r ≥ Δ > 0 already has
-- a band inside Ici Δ ∪ (0,Δ); the boundary case r = Δ needs the lower half-band (Δ-ε, Δ) ⊆ (0,Δ)
-- to vanish, which the hypothesis hgap_below supplies — so (c) is minimal as stated. Check instead
-- that the STRICT case needs neither:
theorem S4_Ici_nonzero_strict
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) (Δ r : ℝ) (hr_gt : Δ < r)
    (hr_spec : (↑r : ℂ) ∈ T.spectrum)
    (hzero : E.pvm.proj (Set.Ici Δ) = OrthogonalProjection.zero) : False := by
  have hε : 0 < (r - Δ) / 2 := by linarith
  have hsub : Set.Ioo (r - (r - Δ) / 2) (r + (r - Δ) / 2) ⊆ Set.Ici Δ := by
    intro x hx; simp only [Set.mem_Ioo] at hx; simp only [Set.mem_Ici]; linarith [hx.1]
  exact spectralMeasure_supportsSpectrum E r hr_spec _ hε (E.pvm.proj_subset_zero _ _ hsub hzero)
#print axioms S4_Ici_nonzero_strict
