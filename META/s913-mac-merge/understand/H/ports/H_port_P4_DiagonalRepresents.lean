-- UNIT H port P4: THEIRS' (bcf4c0c76) DiagonalRepresents.lean additions l.536-571, verbatim, except
-- `diagOpMax_eq_unbOperatorB` -> `diagOpMax_eq_unbOperatorB_mac` (same full name exists in OURS' BorelGradeUnbounded.lean l.1351).
-- NOTE: in OURS the import direction is BorelGradeUnbounded -> DiagonalRepresents (OURS BGU l.191); THEIRS has the reverse.
import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded
import PhysProof.Analysis.UnboundedOperator.DiagonalRepresents
import PhysProof.Analysis.UnboundedOperator.DiagonalOperatorMaximal

namespace PhysProof
open UnboundedOperator in
/-- Every maximal diagonal operator supplies a representation witness.
The natural-number symbol below gives a concrete unbounded instance. -/
theorem diag_representsBW (lam : ℕ → ℝ) (hsa : (diagOpMax lam).IsSelfAdjoint) :
    BoundedTransformLift.RepresentsBW (diagOpMax lam) hsa (diagPVM stdHilbertBasis lam).toBorelPVM :=
  SpectralMeasure.representsBW_toBorelPVM _ hsa (diagOpMaxSpectralMeasure lam hsa)
end PhysProof


namespace PhysProof
open UnboundedOperator in
/-- The fourth spelling (the concrete maximal diagonal operator) is the Borel calculus of its
diagonal PVM -- by restriction + identification, no Nelson, no diagonal-specific analysis. -/
theorem diagOpMax_eq_unbOperatorB_mac (lam : ℕ → ℝ) :
    diagOpMax lam = BorelPVM.unbOperatorB (diagPVM stdHilbertBasis lam).toBorelPVM idℂ idℂ_measurable :=
  BorelPVM.eq_unbOperatorB_of_representsBW _ (diagOpMax_isSelfAdjoint_direct lam) _
    (diag_representsBW lam (diagOpMax_isSelfAdjoint_direct lam))
end PhysProof

assert_pure_kernel PhysProof.diag_representsBW
assert_pure_kernel PhysProof.diagOpMax_eq_unbOperatorB_mac

namespace PhysProof
open UnboundedOperator

/-- A representation witness with a proper domain: this control is genuinely unbounded. -/
example : BoundedTransformLift.RepresentsBW
    (diagOpMax (fun n : ℕ => (n : ℝ)))
    (diagOpMax_isSelfAdjoint_direct (fun n : ℕ => (n : ℝ)))
    (diagPVM stdHilbertBasis (fun n : ℕ => (n : ℝ))).toBorelPVM ∧
    (diagOpMax (fun n : ℕ => (n : ℝ))).domain ≠ ⊤ :=
  ⟨diag_representsBW _ (diagOpMax_isSelfAdjoint_direct _),
    diagOpMax_natCast_domain_ne_top⟩

end PhysProof

-- ===== UNIT H appended =====
#print axioms PhysProof.diag_representsBW
#print axioms PhysProof.diagOpMax_eq_unbOperatorB_mac
-- statement identity with OURS' twins
example : type_of% @PhysProof.diagOpMax_representsBW := @PhysProof.diag_representsBW
example : type_of% @PhysProof.diagOpMax_eq_unbOperatorB := @PhysProof.diagOpMax_eq_unbOperatorB_mac
-- THEIRS' unbounded control, re-expressed with OURS' names only (the form to port into OURS' BorelGradeUnbounded.lean)
namespace PhysProof
open UnboundedOperator
example : BoundedTransformLift.RepresentsBW
    (diagOpMax (fun n : ℕ => (n : ℝ)))
    (diagOpMax_isSelfAdjoint_direct (fun n : ℕ => (n : ℝ)))
    (diagPVM stdHilbertBasis (fun n : ℕ => (n : ℝ))).toBorelPVM ∧
    (diagOpMax (fun n : ℕ => (n : ℝ))).domain ≠ ⊤ :=
  ⟨diagOpMax_representsBW _ (diagOpMax_isSelfAdjoint_direct _),
    diagOpMax_natCast_domain_ne_top⟩
end PhysProof
