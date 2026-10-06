import PhysProof.Analysis.SpectralGap.CorrelationDecay
import PhysProof.Targets.ItFromBitBridge
open PhysProof

namespace S5
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- The consequent of `hcalc` (projection vanishing on (0,b)) is EQUIVALENT, since s913, to
spectral emptiness of (0,b): ⇐ is the vanishing theorem, ⇒ is the support theorem. -/
theorem consequent_iff (Ham : UnboundedOperator H) (hsa : Ham.IsSelfAdjoint)
    (E : SpectralMeasure Ham hsa) (b : ℝ) (hb : 0 < b) :
    (∀ (S : Set ℝ), S ⊆ Set.Ioo 0 b → E.pvm.proj S = OrthogonalProjection.zero)
      ↔ (∀ r : ℝ, r ∈ Set.Ioo 0 b → (↑r : ℂ) ∉ Ham.spectrum) := by
  constructor
  · intro hvan r hr hspec
    obtain ⟨hr0, hrb⟩ := hr
    have hε : 0 < min r (b - r) / 2 := by
      have : 0 < b - r := by linarith
      positivity
    have hsub : Set.Ioo (r - min r (b - r) / 2) (r + min r (b - r) / 2) ⊆ Set.Ioo 0 b := by
      intro x hx
      obtain ⟨h1, h2⟩ := hx
      have hm1 : min r (b - r) ≤ r := min_le_left _ _
      have hm2 : min r (b - r) ≤ b - r := min_le_right _ _
      constructor <;> linarith
    exact spectralMeasure_supportsSpectrum E r hspec _ hε (hvan _ hsub)
  · intro hemp
    exact mathlib_debt_spectralMeasure_vanishes_off_spectrum Ham hsa E 0 b hb hemp

/-- `logSobolev_implies_spectral_gap` restated with `hcalc`'s consequent in spectral terms.
Derivable from the landed theorem (so the restatement is no stronger). -/
theorem logSobolev_implies_spectral_gap_spec
    (Ham : UnboundedOperator H) (hsa : Ham.IsSelfAdjoint)
    (E : SpectralMeasure Ham hsa)
    (α : ℝ) (hLSI : LogSobInequality H α)
    (Omega : H) (hOmega : Ham.IsGroundState Omega)
    (hexcited : E.pvm.proj (Set.Ici (α / 2)) ≠ OrthogonalProjection.zero)
    (hvar : ∀ f : H, ‖f‖ ^ 2 - ‖@inner ℂ H _ Omega f‖ ^ 2 ≤ hLSI.entropy f)
    (hform : ∀ f : H, ∀ hf : f ∈ Ham.domain,
      hLSI.dirichlet f ≤ (@inner ℂ H _ f (Ham.toFun ⟨f, hf⟩)).re)
    (hcalc' : (∀ f : H, ∀ hf : f ∈ Ham.domain, @inner ℂ H _ Omega f = 0 →
        α / 2 * ‖f‖ ^ 2 ≤ (@inner ℂ H _ f (Ham.toFun ⟨f, hf⟩)).re) →
      ∀ r : ℝ, r ∈ Set.Ioo 0 (α / 2) → (↑r : ℂ) ∉ Ham.spectrum) :
    HasMassGap Ham hsa E (α / 2) := by
  have hα : 0 < α / 2 := by have := hLSI.constant_pos; linarith
  exact logSobolev_implies_spectral_gap Ham hsa E α hLSI Omega hOmega hexcited hvar hform
    (fun hA => (consequent_iff Ham hsa E (α / 2) hα).2 (hcalc' hA))

/-- ...and conversely the landed form follows from the spectral restatement: the two are
interderivable, so the restatement neither weakens nor strengthens the theorem. -/
theorem logSobolev_implies_spectral_gap_from_spec
    (Ham : UnboundedOperator H) (hsa : Ham.IsSelfAdjoint)
    (E : SpectralMeasure Ham hsa)
    (α : ℝ) (hLSI : LogSobInequality H α)
    (Omega : H) (hOmega : Ham.IsGroundState Omega)
    (hexcited : E.pvm.proj (Set.Ici (α / 2)) ≠ OrthogonalProjection.zero)
    (hvar : ∀ f : H, ‖f‖ ^ 2 - ‖@inner ℂ H _ Omega f‖ ^ 2 ≤ hLSI.entropy f)
    (hform : ∀ f : H, ∀ hf : f ∈ Ham.domain,
      hLSI.dirichlet f ≤ (@inner ℂ H _ f (Ham.toFun ⟨f, hf⟩)).re)
    (hcalc : (∀ f : H, ∀ hf : f ∈ Ham.domain, @inner ℂ H _ Omega f = 0 →
        α / 2 * ‖f‖ ^ 2 ≤ (@inner ℂ H _ f (Ham.toFun ⟨f, hf⟩)).re) →
      ∀ (S : Set ℝ), S ⊆ Set.Ioo 0 (α / 2) →
        E.pvm.proj S = OrthogonalProjection.zero) :
    HasMassGap Ham hsa E (α / 2) := by
  have hα : 0 < α / 2 := by have := hLSI.constant_pos; linarith
  exact logSobolev_implies_spectral_gap_spec Ham hsa E α hLSI Omega hOmega hexcited hvar hform
    (fun hA => (consequent_iff Ham hsa E (α / 2) hα).1 (hcalc hA))

end S5
#print axioms S5.consequent_iff
#print axioms S5.logSobolev_implies_spectral_gap_spec
#print axioms S5.logSobolev_implies_spectral_gap_from_spec
#print axioms PhysProof.logSobolev_implies_spectral_gap
