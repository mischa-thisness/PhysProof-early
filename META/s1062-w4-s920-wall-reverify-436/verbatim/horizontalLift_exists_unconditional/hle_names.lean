import PhysProof.Geometry.FiberBundle.Connection
import PhysProof.Geometry.FiberBundle.HorizontalLiftPicard
import PhysProof.Geometry.FiberBundle.HorizontalVelocity

set_option autoImplicit false

open PhysProof

-- docstring of horizontalLift_exists_unconditional cites this companion:
#check @horizontalLift_exists_smooth
-- the derivative-grade restatement that does exist:
#check @horizontalLift_deriv_existence
#check @horizontalLift_deriv_uniqueness
#print axioms horizontalLift_deriv_existence
#print axioms horizontalLift_deriv_uniqueness
