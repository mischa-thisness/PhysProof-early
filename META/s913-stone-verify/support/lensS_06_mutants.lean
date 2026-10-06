import PhysProof.Targets.ItFromBitBridge
open PhysProof PhysProof.UnboundedOperator

namespace S6
noncomputable abbrev N : UnboundedOperator DiagH := numberOperatorMax
noncomputable abbrev hN : N.IsSelfAdjoint := diagOpMax_isSelfAdjoint_direct _
noncomputable abbrev EN : SpectralMeasure N hN :=
  diagOpMaxSpectralMeasure (fun n : ℕ => (n : ℝ)) (diagOpMax_isSelfAdjoint_direct _)
noncomputable abbrev EB : BorelPVM DiagH := EN.pvm.toBorelPVM

theorem N_eq : N = BorelPVM.unbOperatorB EB idℂ idℂ_measurable :=
  eq_unbOperatorB_of_spectralMeasure N hN EN

theorem one_mem : ((1 : ℝ) : ℂ) ∈ N.spectrum := by
  rw [numberOperatorMax_spectrum_eq]; exact ⟨1, by norm_num⟩

/-- (3/2, 2) carries no spectrum of N (σ(N) = ℕ). -/
theorem no_spec_32_2 : ∀ r : ℝ, r ∈ Set.Ioo (3/2 : ℝ) 2 → (↑r : ℂ) ∉ N.spectrum := by
  intro r hr hz
  rw [numberOperatorMax_spectrum_eq] at hz
  obtain ⟨n, hn⟩ := hz
  have hn' : (n : ℂ) = (r : ℂ) := hn
  have hnr : (n : ℝ) = r := by exact_mod_cast hn'
  have h1 : (3/2 : ℝ) < n := by rw [hnr]; exact hr.1
  have h2 : (n : ℝ) < 2 := by rw [hnr]; exact hr.2
  have h1' : 1 < n := by exact_mod_cast (by linarith : (1:ℝ) < n)
  have h2' : n < 2 := by exact_mod_cast h2
  omega

/-- MUTANT A (band moved off l, to (l + ε, l + 2ε)) — kernel-refuted at N, l = 1, ε = 1/2. -/
theorem mutantA_band_off_l_refuted :
    ¬ ∀ (E : BorelPVM DiagH) (l ε : ℝ), 0 < ε →
      E.proj (Set.Ioo (l + ε) (l + 2 * ε)) measurableSet_Ioo = OrthogonalProjection.zero →
      ((l : ℝ) : ℂ) ∈ (BorelPVM.unbOperatorB E idℂ idℂ_measurable).resolventSet := by
  intro hall
  have hband : EB.proj (Set.Ioo ((1:ℝ) + 1/2) (1 + 2 * (1/2))) measurableSet_Ioo
      = OrthogonalProjection.zero := by
    have h := mathlib_debt_spectralMeasure_vanishes_off_spectrum N hN EN (3/2) 2 (by norm_num)
      no_spec_32_2 (Set.Ioo ((1:ℝ) + 1/2) (1 + 2 * (1/2))) (by norm_num)
    exact h
  have h := hall EB 1 (1/2) (by norm_num) hband
  rw [← N_eq] at h
  exact one_mem h

/-- MUTANT B (drop 0 < ε) — kernel-refuted at N, l = 1, ε = 0 (empty band). -/
theorem mutantB_drop_hε_refuted :
    ¬ ∀ (E : BorelPVM DiagH) (l ε : ℝ),
      E.proj (Set.Ioo (l - ε) (l + ε)) measurableSet_Ioo = OrthogonalProjection.zero →
      ((l : ℝ) : ℂ) ∈ (BorelPVM.unbOperatorB E idℂ idℂ_measurable).resolventSet := by
  intro hall
  have hband : EB.proj (Set.Ioo ((1:ℝ) - 0) (1 + 0)) measurableSet_Ioo
      = OrthogonalProjection.zero :=
    BorelPVM.proj_Ioo_eq_zero_of_forall_mem_resolventSet EB (1 - 0) (1 + 0)
      (fun r hr => absurd hr (by simp))
  have h := hall EB 1 0 hband
  rw [← N_eq] at h
  exact one_mem h

/-- Control: the LANDED statement is consistent with the same instance (the correct band at
l = 1 is nonzero, so the hypothesis is simply unavailable there). -/
theorem landed_hypothesis_unavailable_at_one (ε : ℝ) (hε : 0 < ε) :
    EB.proj (Set.Ioo (1 - ε) (1 + ε)) measurableSet_Ioo ≠ OrthogonalProjection.zero :=
  fun h0 => one_mem (by rw [N_eq]; exact BorelPVM.mem_resolventSet_of_proj_Ioo_eq_zero EB 1 ε hε h0)

end S6
#print axioms S6.mutantA_band_off_l_refuted
#print axioms S6.mutantB_drop_hε_refuted
#print axioms S6.landed_hypothesis_unavailable_at_one
