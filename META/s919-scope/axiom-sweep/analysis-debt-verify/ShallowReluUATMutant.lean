import PhysProof.Foundations.ComputableAnalysis.NeuralApproximation
set_option autoImplicit false
-- Control: type_of% must REJECT a term proving a different (here: (ε/2)-instantiated,
-- unweakened) statement. Expected: a type-mismatch error on the first example only.
example : type_of% @PhysProof.multivariate_continuous_to_shallow_relu_uat_axiom :=
  fun n f hf K hK ε hε =>
    PhysProof.multivariate_continuous_to_shallow_relu_uat_axiom n f hf K hK (ε / 2) (by linarith)
-- Positive control: the identity tie elaborates.
example : type_of% @PhysProof.multivariate_continuous_to_shallow_relu_uat_axiom :=
  @PhysProof.multivariate_continuous_to_shallow_relu_uat_axiom
