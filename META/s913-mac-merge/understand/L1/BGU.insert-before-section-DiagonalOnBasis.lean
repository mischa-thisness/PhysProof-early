open UnboundedOperator in
/-- POSITIVE CONTROL for §9, ported from the Mac seat (s913m), where it closed
`DiagonalRepresents.lean`: the representation witness is inhabited by an operator with a
PROPER domain. At the symbol `n ↦ n` the maximal diagonal operator carries the
`RepresentsBW` tie and its domain is not all of `ℓ²`, so the model the identification is
exhibited on is unbounded in the kernel's sense, not only in this section's prose. -/
example : BoundedTransformLift.RepresentsBW
    (diagOpMax (fun n : ℕ => (n : ℝ)))
    (diagOpMax_isSelfAdjoint_direct (fun n : ℕ => (n : ℝ)))
    (diagPVM stdHilbertBasis (fun n : ℕ => (n : ℝ))).toBorelPVM ∧
    (diagOpMax (fun n : ℕ => (n : ℝ))).domain ≠ ⊤ :=
  ⟨diagOpMax_representsBW _ (diagOpMax_isSelfAdjoint_direct _),
    diagOpMax_natCast_domain_ne_top⟩

