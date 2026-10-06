import PhysProof.Foundations.ComputableAnalysis.NeuralApproximation
import PhysProof.Foundations.ComputableAnalysis.NeuralGapDetection

set_option autoImplicit false

-- ===== uat-check: closure + statement measurement block =====
#print axioms PhysProof.multivariate_continuous_to_shallow_relu_uat_axiom
#print axioms PhysProof.coordPolynomialFunction_uniform_relu_approximable
#print axioms PhysProof.multivariate_UAT_relu_mlp_certified
#print axioms PhysProof.universal_approximation_certified_unconditional
#print axioms PhysProof.universal_approximation_certified_unconditional.universal_approximation_certified_unconditional_general
#print axioms PhysProof.universal_approximation_scalar_unconditional

open Lean Meta in
#eval show MetaM Unit from do
  let ci ← getConstInfo `PhysProof.multivariate_continuous_to_shallow_relu_uat_axiom
  let kind := match ci with
    | .axiomInfo _ => "axiom" | .thmInfo _ => "theorem" | .defnInfo _ => "def" | _ => "other"
  IO.println s!"UATCHECK KIND: {kind}"
  IO.println s!"UATCHECK LEVELS: {ci.levelParams}"
  IO.println s!"UATCHECK HASH: {ci.type.hash}"
  IO.println s!"UATCHECK TYPE_RAW: {ci.type}"
#print axioms PhysProof.neural_extends_bf_gap_detection_unconditional
