import Fredenhagen

/-!
Planted mutants of `fredenhagen_1985`, each with the colleague's own proof script unchanged.
Expected: `control_unmutated` compiles; every `mutant_*` fails to elaborate. A compile failure only
shows the proof is sensitive; the refutations in `SkepticRefute.lean` show the mutated statements
are false.
-/

noncomputable section
open Set

namespace PhysProof.SkepticMutantsFail
open Fredenhagen

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

theorem control_unmutated (E : BorelPVM H) {m τ : ℝ} (hm : 0 < m) (hτ : 0 < τ)
    (hsupp : E.proj ({0} ∪ Ici m)ᶜ (measurableSet_offSpectrum m) = OrthogonalProjection.zero)
    (Ω : H) (hΩ : ‖Ω‖ = 1)
    (hzero : (E.proj {0} (measurableSet_singleton 0)).toClm = InnerProductSpace.rankOne ℂ Ω Ω)
    (A B : H →L[ℂ] H)
    (hcomm : ∀ t : ℝ, |t| ≤ τ →
      (E.expOp t).comp (A.comp (E.expOp (-t))) * B = B * (E.expOp t).comp (A.comp (E.expOp (-t)))) :
    ‖inner ℂ Ω (A (B Ω)) - inner ℂ Ω (A Ω) * inner ℂ Ω (B Ω)‖ ≤
      Real.exp (-m * τ) *
        (‖A.adjoint Ω‖ * ‖B Ω‖ * ‖A Ω‖ * ‖B.adjoint Ω‖) ^ (1 / 2 : ℝ) := by
  rw [← Real.sqrt_eq_rpow]
  exact fredenhagen_open ⟨hm, hsupp, hΩ, hzero⟩ hτ (fun t ht => hcomm t ht.le)

/-- M1: rate `2m`. -/
theorem mutant_rate_two_m (E : BorelPVM H) {m τ : ℝ} (hm : 0 < m) (hτ : 0 < τ)
    (hsupp : E.proj ({0} ∪ Ici m)ᶜ (measurableSet_offSpectrum m) = OrthogonalProjection.zero)
    (Ω : H) (hΩ : ‖Ω‖ = 1)
    (hzero : (E.proj {0} (measurableSet_singleton 0)).toClm = InnerProductSpace.rankOne ℂ Ω Ω)
    (A B : H →L[ℂ] H)
    (hcomm : ∀ t : ℝ, |t| ≤ τ →
      (E.expOp t).comp (A.comp (E.expOp (-t))) * B = B * (E.expOp t).comp (A.comp (E.expOp (-t)))) :
    ‖inner ℂ Ω (A (B Ω)) - inner ℂ Ω (A Ω) * inner ℂ Ω (B Ω)‖ ≤
      Real.exp (-(2 * m) * τ) *
        (‖A.adjoint Ω‖ * ‖B Ω‖ * ‖A Ω‖ * ‖B.adjoint Ω‖) ^ (1 / 2 : ℝ) := by
  rw [← Real.sqrt_eq_rpow]
  exact fredenhagen_open ⟨hm, hsupp, hΩ, hzero⟩ hτ (fun t ht => hcomm t ht.le)

/-- M2: nondegeneracy dropped. -/
theorem mutant_no_nondeg (E : BorelPVM H) {m τ : ℝ} (hm : 0 < m) (hτ : 0 < τ)
    (hsupp : E.proj ({0} ∪ Ici m)ᶜ (measurableSet_offSpectrum m) = OrthogonalProjection.zero)
    (Ω : H) (hΩ : ‖Ω‖ = 1)
    (A B : H →L[ℂ] H)
    (hcomm : ∀ t : ℝ, |t| ≤ τ →
      (E.expOp t).comp (A.comp (E.expOp (-t))) * B = B * (E.expOp t).comp (A.comp (E.expOp (-t)))) :
    ‖inner ℂ Ω (A (B Ω)) - inner ℂ Ω (A Ω) * inner ℂ Ω (B Ω)‖ ≤
      Real.exp (-m * τ) *
        (‖A.adjoint Ω‖ * ‖B Ω‖ * ‖A Ω‖ * ‖B.adjoint Ω‖) ^ (1 / 2 : ℝ) := by
  rw [← Real.sqrt_eq_rpow]
  exact fredenhagen_open ⟨hm, hsupp, hΩ, by assumption⟩ hτ (fun t ht => hcomm t ht.le)

/-- M3: commutation dropped. -/
theorem mutant_no_comm (E : BorelPVM H) {m τ : ℝ} (hm : 0 < m) (hτ : 0 < τ)
    (hsupp : E.proj ({0} ∪ Ici m)ᶜ (measurableSet_offSpectrum m) = OrthogonalProjection.zero)
    (Ω : H) (hΩ : ‖Ω‖ = 1)
    (hzero : (E.proj {0} (measurableSet_singleton 0)).toClm = InnerProductSpace.rankOne ℂ Ω Ω)
    (A B : H →L[ℂ] H) :
    ‖inner ℂ Ω (A (B Ω)) - inner ℂ Ω (A Ω) * inner ℂ Ω (B Ω)‖ ≤
      Real.exp (-m * τ) *
        (‖A.adjoint Ω‖ * ‖B Ω‖ * ‖A Ω‖ * ‖B.adjoint Ω‖) ^ (1 / 2 : ℝ) := by
  rw [← Real.sqrt_eq_rpow]
  exact fredenhagen_open ⟨hm, hsupp, hΩ, hzero⟩ hτ (fun t ht => by assumption)

/-- M4: commutation window `|t| ≤ τ/2`, rate kept at `m`. -/
theorem mutant_half_window (E : BorelPVM H) {m τ : ℝ} (hm : 0 < m) (hτ : 0 < τ)
    (hsupp : E.proj ({0} ∪ Ici m)ᶜ (measurableSet_offSpectrum m) = OrthogonalProjection.zero)
    (Ω : H) (hΩ : ‖Ω‖ = 1)
    (hzero : (E.proj {0} (measurableSet_singleton 0)).toClm = InnerProductSpace.rankOne ℂ Ω Ω)
    (A B : H →L[ℂ] H)
    (hcomm : ∀ t : ℝ, |t| ≤ τ / 2 →
      (E.expOp t).comp (A.comp (E.expOp (-t))) * B = B * (E.expOp t).comp (A.comp (E.expOp (-t)))) :
    ‖inner ℂ Ω (A (B Ω)) - inner ℂ Ω (A Ω) * inner ℂ Ω (B Ω)‖ ≤
      Real.exp (-m * τ) *
        (‖A.adjoint Ω‖ * ‖B Ω‖ * ‖A Ω‖ * ‖B.adjoint Ω‖) ^ (1 / 2 : ℝ) := by
  rw [← Real.sqrt_eq_rpow]
  exact fredenhagen_open ⟨hm, hsupp, hΩ, hzero⟩ hτ (fun t ht => hcomm t ht.le)

/-- M5 (should COMPILE): window `|t| ≤ τ/2` with rate halved; colleague's proof at `τ/2`. -/
theorem mutant_half_window_half_rate (E : BorelPVM H) {m τ : ℝ} (hm : 0 < m) (hτ : 0 < τ)
    (hsupp : E.proj ({0} ∪ Ici m)ᶜ (measurableSet_offSpectrum m) = OrthogonalProjection.zero)
    (Ω : H) (hΩ : ‖Ω‖ = 1)
    (hzero : (E.proj {0} (measurableSet_singleton 0)).toClm = InnerProductSpace.rankOne ℂ Ω Ω)
    (A B : H →L[ℂ] H)
    (hcomm : ∀ t : ℝ, |t| ≤ τ / 2 →
      (E.expOp t).comp (A.comp (E.expOp (-t))) * B = B * (E.expOp t).comp (A.comp (E.expOp (-t)))) :
    ‖inner ℂ Ω (A (B Ω)) - inner ℂ Ω (A Ω) * inner ℂ Ω (B Ω)‖ ≤
      Real.exp (-m * (τ / 2)) *
        (‖A.adjoint Ω‖ * ‖B Ω‖ * ‖A Ω‖ * ‖B.adjoint Ω‖) ^ (1 / 2 : ℝ) := by
  rw [← Real.sqrt_eq_rpow]
  exact fredenhagen_open ⟨hm, hsupp, hΩ, hzero⟩ (half_pos hτ) (fun t ht => hcomm t ht.le)

#print axioms control_unmutated
#print axioms mutant_half_window_half_rate

end PhysProof.SkepticMutantsFail
