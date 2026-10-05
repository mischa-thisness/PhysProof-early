-- L1 probe B (small): the BGU insertion text, exactly as in
-- BGU.insert-before-section-DiagonalOnBasis.lean, in the scope it will have in OURS' BGU §9
-- (inside `namespace PhysProof`, file-level `open MeasureTheory Filter`, variable H).
import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

open MeasureTheory Filter

namespace PhysProof

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

-- ===== BEGIN BGU.insert-before-section-DiagonalOnBasis.lean =====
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

-- ===== END =====

-- the same control as a named declaration, only so that `#print axioms` has a subject
open UnboundedOperator in
theorem L1probe_diagOpMax_proper_domain_control : BoundedTransformLift.RepresentsBW
    (diagOpMax (fun n : ℕ => (n : ℝ)))
    (diagOpMax_isSelfAdjoint_direct (fun n : ℕ => (n : ℝ)))
    (diagPVM stdHilbertBasis (fun n : ℕ => (n : ℝ))).toBorelPVM ∧
    (diagOpMax (fun n : ℕ => (n : ℝ))).domain ≠ ⊤ :=
  ⟨diagOpMax_representsBW _ (diagOpMax_isSelfAdjoint_direct _),
    diagOpMax_natCast_domain_ne_top⟩

-- MUTANT (negated second conjunct): must FAIL, proving the control reads the domain
open UnboundedOperator in
example : (diagOpMax (fun n : ℕ => (n : ℝ))).domain = ⊤ := diagOpMax_natCast_domain_ne_top

end PhysProof

#print axioms PhysProof.L1probe_diagOpMax_proper_domain_control
#print axioms PhysProof.diagOpMax_representsBW
#print axioms PhysProof.diagOpMax_eq_unbOperatorB
