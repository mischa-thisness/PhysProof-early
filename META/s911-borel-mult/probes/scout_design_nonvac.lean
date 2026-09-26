import PhysProof.Analysis.UnboundedOperator.BorelGradeCalculus
import PhysProof.Analysis.UnboundedOperator.DyadicAveragedSampling
import PhysProof.Analysis.SpectralTheory.RMKSpectralConstruction
open PhysProof
-- The mutant-refutation controls quantify over `E : BorelPVM ℂ`; they are non-vacuous:
example : Nonempty (BorelPVM ℂ) := ⟨(ProjectionValuedMeasure.pointPVM 0).toBorelPVM⟩
#check @RMKSpectral.spectralBorelPVM
