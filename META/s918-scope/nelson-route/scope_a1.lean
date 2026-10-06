import PhysProof.Analysis.UnboundedOperator.AnalyticVector
import PhysProof.Analysis.UnboundedOperator.Closure

/-! s918 scope (nelson-route), Part 1: adversarial statement checks.
Instantiate the axiom's hypotheses and conclusion on a concrete operator
(the everywhere-defined zero operator) WITHOUT using the Nelson axiom, to show
(i) the hypotheses are satisfiable (non-vacuous), (ii) the conclusion is
satisfiable by the in-house definitions, (iii) `seq_step` pins the orbit. -/

noncomputable section
open PhysProof PhysProof.UnboundedOperator

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- (i) hypotheses instantiable: every vector is analytic for the zero operator. -/
theorem s918_zero_hasDense : HasDenseAnalyticVectors (trivialZeroOperator (H := H)) := by
  have : analyticVectorSet (trivialZeroOperator (H := H)) = Set.univ := by
    ext x; simp only [Set.mem_univ, iff_true]; exact ⟨trivialZeroOrbit x⟩
  unfold HasDenseAnalyticVectors; rw [this]; exact dense_univ

/-- (ii) conclusion instantiable without the axiom. -/
theorem s918_zero_isSelfAdjoint : (trivialZeroOperator (H := H)).IsSelfAdjoint :=
  isSelfAdjoint_of_isSymmetric_of_adjointDomain_le trivialZeroOperator_isSymmetric
    (fun _ _ => Submodule.mem_top)

theorem s918_zero_isEssSelfAdjoint : (trivialZeroOperator (H := H)).IsEssSelfAdjoint := by
  have hc := (s918_zero_isSelfAdjoint (H := H)).isClosed
  refine ⟨trivialZeroOperator, hc, fun p hp => hp, fun S _ hSe => hSe, s918_zero_isSelfAdjoint⟩

/-- (iii) `seq_step` forces the orbit: for the zero operator `seq 1 = 0` whatever `x` is. -/
example (x : H) (o : AnalyticOrbit (trivialZeroOperator (H := H)) x) : o.seq 1 = 0 := by
  rw [← o.seq_step 0]; rfl

/-- (iii') orbit uniqueness is already an in-house theorem. -/
example {T : UnboundedOperator H} {x : H} (o₁ o₂ : AnalyticOrbit T x) : o₁.seq = o₂.seq :=
  AnalyticOrbit.seq_eq_of_same_basepoint o₁ o₂

/-- (iv) the minimality clause of `IsEssSelfAdjoint` pins `T_bar = closure T`
(in-house theorem), so the existential is not a loose witness. -/
example {T : UnboundedOperator H} (h : T.IsEssSelfAdjoint) :
    (UnboundedOperator.closure T).IsSelfAdjoint :=
  isSelfAdjoint_closure_of_isEssSelfAdjoint h

#print axioms s918_zero_hasDense
#print axioms s918_zero_isEssSelfAdjoint
