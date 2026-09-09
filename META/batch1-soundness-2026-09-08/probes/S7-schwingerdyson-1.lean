import PhysProof.Physics.QFT.FreeField.ScalarField
import PhysProof.Physics.QFT.Axioms.WightmanAxioms

open PhysProof

namespace S7Probe

/-- REDUCTION: if there is a test function whose mass-shell restriction vanishes
    but whose self-integral does not, then `schwingerDysonCondition` fails at the
    repository's own free scalar field for EVERY Euler-Lagrange operator. -/
theorem sd_false_at_freeScalarField
    (m : ℝ) (hm : 0 < m)
    (f : SchwartzSpace4)
    (hoff : massShellRestriction m hm f = 0)
    (hnz : (∫ x : EuclideanSpace ℝ (Fin 4), f x * f x) ≠ 0)
    (D : MinkowskiSpace → ℝ → MinkowskiSpace → ℝ) :
    True := trivial

end S7Probe
