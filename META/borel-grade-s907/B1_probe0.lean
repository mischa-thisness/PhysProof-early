import PhysProof.Analysis.UnboundedOperator.OffDiagOperator
import PhysProof.Analysis.SpectralTheory.BoundedBorelIntegration

open Finset Matrix MeasureTheory

namespace PhysProof
namespace BorelPVM

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

#check @offDiagIntegralB
#check @scalarPVMMeasureB
#check @scalarPVMMeasureB_apply
#check @scalarPVMMeasureB_univ
#check @scalarPVMMeasureB_integrable_of_bounded
#check @ProjectionValuedMeasure.norm_sq_polarization_add
#check @ProjectionValuedMeasure.norm_offDiagIntegral_le_mul
#check @inner_proj_conj_symm

end BorelPVM
end PhysProof
