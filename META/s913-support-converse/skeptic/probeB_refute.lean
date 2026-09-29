import PhysProof.Targets.ItFromBitBridge
import PhysProof.Analysis.UnboundedOperator.DiagonalOperatorSpectrum

/-! ## SKEPTIC PROBE B — S4 kernel refutations of the mutated STATEMENTS (independent of the
deliverable's proofs; only landed names + `N_max`). -/

namespace PhysProof
open UnboundedOperator

/-- `1 ∈ σ(N_max)`, as a real cast. -/
theorem skeptic_one_mem_spectrum_numberOperatorMax :
    ((1 : ℝ) : ℂ) ∈ numberOperatorMax.spectrum := by
  rw [numberOperatorMax_spectrum_eq, Complex.ofReal_one]
  exact ⟨1, by norm_num⟩

/-- `N_max` has no spectrum in `(0, 1)`. -/
theorem skeptic_Ioo01_notMem_spectrum :
    ∀ r : ℝ, r ∈ Set.Ioo (0 : ℝ) 1 → (↑r : ℂ) ∉ numberOperatorMax.spectrum := by
  intro r hr hz
  rcases numberOperatorMax_spectrum_gap hz with h | ⟨_, h⟩
  · have : r = 0 := by exact_mod_cast h
    linarith [hr.1]
  · rw [Complex.ofReal_re] at h
    linarith [hr.2]

/-- At `l = 1/2 ∉ σ(N_max)` the band `(1/4, 3/4)` has projection ZERO (retired s913 theorem). -/
theorem skeptic_numberOperatorMax_band_at_half_eq_zero :
    (diagOpMaxSpectralMeasure (fun n : ℕ => (n : ℝ)) (diagOpMax_isSelfAdjoint_direct _)).pvm.proj
      (Set.Ioo ((1 : ℝ) / 2 - 1 / 4) (1 / 2 + 1 / 4)) = OrthogonalProjection.zero :=
  mathlib_debt_spectralMeasure_vanishes_off_spectrum numberOperatorMax
    (diagOpMax_isSelfAdjoint_direct _) (diagOpMaxSpectralMeasure _ _) 0 1 one_pos
    skeptic_Ioo01_notMem_spectrum _ (fun x hx => ⟨by linarith [hx.1], by linarith [hx.2]⟩)

section S4
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- Mutant M1 of `SpectralMeasureSupportsSpectrum`: positivity of `ε` dropped. -/
def SkepticMutantM1 {T : UnboundedOperator H} {hsa : T.IsSelfAdjoint}
    (E : SpectralMeasure T hsa) : Prop :=
  ∀ l : ℝ, (↑l : ℂ) ∈ T.spectrum → ∀ ε : ℝ,
    E.pvm.proj (Set.Ioo (l - ε) (l + ε)) ≠ OrthogonalProjection.zero

/-- Mutant M2 of `SpectralMeasureSupportsSpectrum`: spectral membership of `l` dropped. -/
def SkepticMutantM2 {T : UnboundedOperator H} {hsa : T.IsSelfAdjoint}
    (E : SpectralMeasure T hsa) : Prop :=
  ∀ l : ℝ, ∀ ε : ℝ, 0 < ε →
    E.pvm.proj (Set.Ioo (l - ε) (l + ε)) ≠ OrthogonalProjection.zero

end S4

/-- **Kernel refutation of M1** at `N_max`, `l = 1`, `ε = 0`: the band `(1, 1)` is empty. -/
theorem skeptic_mutantM1_refuted :
    ¬ SkepticMutantM1
      (diagOpMaxSpectralMeasure (fun n : ℕ => (n : ℝ)) (diagOpMax_isSelfAdjoint_direct _)) := by
  intro h
  have h1 := h 1 skeptic_one_mem_spectrum_numberOperatorMax 0
  apply h1
  rw [sub_zero, add_zero, Set.Ioo_self]
  exact (diagOpMaxSpectralMeasure (fun n : ℕ => (n : ℝ))
    (diagOpMax_isSelfAdjoint_direct _)).pvm.proj_empty

/-- **Kernel refutation of M2** at `N_max`, `l = 1/2 ∉ σ`, `ε = 1/4`. -/
theorem skeptic_mutantM2_refuted :
    ¬ SkepticMutantM2
      (diagOpMaxSpectralMeasure (fun n : ℕ => (n : ℝ)) (diagOpMax_isSelfAdjoint_direct _)) := by
  intro h
  exact h (1 / 2) (1 / 4) (by norm_num) skeptic_numberOperatorMax_band_at_half_eq_zero

/-- **Kernel refutation of the `hε`-dropped P4** (the deliverable's headline with `0 < ε`
removed): with `ε = 0` the band is empty, the hypothesis is free, and the conclusion would put
`1 ∈ ρ(N_max)`. So `hε` is load-bearing in P4's statement. -/
theorem skeptic_P4_no_hε_refuted :
    ¬ ∀ (E : BorelPVM DiagH) (l ε : ℝ),
        E.proj (Set.Ioo (l - ε) (l + ε)) measurableSet_Ioo = OrthogonalProjection.zero →
        ((l : ℝ) : ℂ) ∈ (BorelPVM.unbOperatorB E idℂ idℂ_measurable).resolventSet := by
  intro h
  set E := diagOpMaxSpectralMeasure (fun n : ℕ => (n : ℝ)) (diagOpMax_isSelfAdjoint_direct _)
    with hE
  have hT : numberOperatorMax = BorelPVM.unbOperatorB E.pvm.toBorelPVM idℂ idℂ_measurable :=
    eq_unbOperatorB_of_spectralMeasure numberOperatorMax (diagOpMax_isSelfAdjoint_direct _) E
  have h0 : E.pvm.toBorelPVM.proj (Set.Ioo ((1 : ℝ) - 0) (1 + 0)) measurableSet_Ioo
      = OrthogonalProjection.zero := by
    rw [E.pvm.toBorelPVM.proj_congr (by simp : Set.Ioo ((1 : ℝ) - 0) (1 + 0) = ∅) _
      MeasurableSet.empty]
    exact E.pvm.toBorelPVM.proj_empty
  have hres := h E.pvm.toBorelPVM 1 0 h0
  rw [← hT] at hres
  exact skeptic_one_mem_spectrum_numberOperatorMax hres

/-- **Kernel refutation of the `hl`-dropped Borel P4-contrapositive** (i.e. M2 at Borel grade):
`¬ ∀ E l ε, 0 < ε → E((l−ε,l+ε)) ≠ 0` — at `E_{N_max}`, `l = 1/2`, `ε = 1/4`. -/
theorem skeptic_mutantM2B_refuted :
    ¬ ∀ (E : BorelPVM DiagH) (l ε : ℝ), 0 < ε →
        E.proj (Set.Ioo (l - ε) (l + ε)) measurableSet_Ioo ≠ OrthogonalProjection.zero := by
  intro h
  exact h (diagOpMaxSpectralMeasure (fun n : ℕ => (n : ℝ))
    (diagOpMax_isSelfAdjoint_direct _)).pvm.toBorelPVM (1 / 2) (1 / 4) (by norm_num)
    skeptic_numberOperatorMax_band_at_half_eq_zero

end PhysProof

#print axioms PhysProof.skeptic_mutantM1_refuted
#print axioms PhysProof.skeptic_mutantM2_refuted
#print axioms PhysProof.skeptic_P4_no_hε_refuted
#print axioms PhysProof.skeptic_mutantM2B_refuted
