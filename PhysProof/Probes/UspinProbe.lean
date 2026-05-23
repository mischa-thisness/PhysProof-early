import PhysProof.Geometry.FiberBundle.Curvature

namespace PhysProof.GaugeLieAlgebra

open PhysProof

/-- Probe: what is `bracketSC gellMann (e8 5) (e8 6)`?
    Expected: `(-1/2)·e₂ + (1/2)·e₇` (U-spin Cartan, dual to V-spin `[e₃, e₄]`). -/
example :
    bracketSC gellMann (e8 5) (e8 6) =
      (fun a => if a = 2 then (-(1 / 2) : ℝ) else if a = 7 then (1 / 2 : ℝ) else 0) := by
  funext a
  fin_cases a <;>
    simp [bracketSC, gellMann, gm3raw, e8, Fin.sum_univ_eight, Pi.single_apply] <;>
    norm_num

end PhysProof.GaugeLieAlgebra
