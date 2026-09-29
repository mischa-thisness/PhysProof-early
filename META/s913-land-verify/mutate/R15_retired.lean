/- M2 falsity control for m15: without the spectrum-free hypothesis the retired theorem is
   FALSE — the point PVM at 1/2 on ℂ puts E({1/2}) = id inside (0, 1). -/
import PhysProof.Targets.ItFromBitBridge
import PhysProof.Analysis.UnboundedOperator.DyadicAveragedSampling

open MeasureTheory
namespace PhysProof
open ProjectionValuedMeasure

theorem id_ne_zero_C :
    (OrthogonalProjection.id : OrthogonalProjection ℂ) ≠ OrthogonalProjection.zero := by
  intro h
  have := congrArg (fun P : OrthogonalProjection ℂ => P.toClm 1) h
  simp [OrthogonalProjection.id, OrthogonalProjection.zero] at this

theorem R15_no_spec_hyp_FALSE :
    ¬ (∀ (T : UnboundedOperator ℂ) (hsa : T.IsSelfAdjoint)
        (E : SpectralMeasure T hsa) (a b : ℝ), a < b →
        ∀ S : Set ℝ, S ⊆ Set.Ioo a b → E.pvm.proj S = OrthogonalProjection.zero) := by
  intro h
  have h1 := h _ _ (SpectralMeasure.ofBorelCalculus (pointPVM (1/2))) 0 1 one_pos {1/2}
    (by intro x hx; rw [Set.mem_singleton_iff] at hx; rw [hx]; constructor <;> norm_num)
  rw [SpectralMeasure.ofBorelCalculus_pvm] at h1
  have : (pointPVM (1/2)).proj {1/2} = OrthogonalProjection.id := by
    simp [pointPVM]
  rw [this] at h1
  exact id_ne_zero_C h1

end PhysProof

#print axioms PhysProof.R15_no_spec_hyp_FALSE
