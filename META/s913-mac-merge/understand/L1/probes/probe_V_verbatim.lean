-- L1 probe V: THEIRS' text VERBATIM on top of OURS' BorelGradeUnbounded (import BGU only).
-- Part 1: THEIRS BGU 580-645 (norm identity, L2 lemma, #check, guards), THEIRS' scoping.
-- Part 2: THEIRS DiagonalRepresents 535-571 (diag_representsBW, diagOpMax_eq_unbOperatorB, guards, example).
-- EXPECTED: Part 1 compiles (OURS' same-named norm identity is downstream, in StonesTheorem);
--           Part 2's diagOpMax_eq_unbOperatorB collides with OURS' declaration in BGU.
import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

open MeasureTheory Filter

namespace PhysProof
namespace BorelPVM

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

open ProjectionValuedMeasure (symTrunc symTrunc_measurable symTrunc_norm_le symTrunc_eq_of_le
  symTrunc_tendsto norm_symTrunc_sub_le_of_ge norm_symTrunc_le symTrunc_conj
  symBddSet symBddSet_measurable symBddSet_monotone symBddSet_iUnion)

-- ===== BEGIN THEIRS BGU 580-645 verbatim =====
/-- The spectral isometry also compares a bounded symbol with an unbounded one
on its full square-integrability domain. Passing bounded truncations to the
limit identifies the actual vector distance, not merely weak convergence. -/
theorem norm_offDiagOpB_sub_unbOpB_sq (E : BorelPVM H) (g f : ℝ → ℂ) {C : ℝ}
    (hg : Measurable g) (hgb : ∀ t, ‖g t‖ ≤ C) (hf : Measurable f)
    {x : H} (hx : x ∈ unbDomainB E f) :
    ‖offDiagOpB E g hg hgb x - unbOpB E f hf x‖ ^ 2 =
      ∫ t, ‖g t - f t‖ ^ 2 ∂(scalarPVMMeasureB E x) := by
  have hd (n : ℕ) : ∀ t, ‖g t - symTrunc f n t‖ ≤ C + (n : ℝ) := fun t =>
    (norm_sub_le _ _).trans (add_le_add (hgb t) (symTrunc_norm_le f n t))
  have heq (n : ℕ) :
      ‖offDiagOpB E g hg hgb x -
        offDiagOpB E (symTrunc f n) (symTrunc_measurable hf n) (symTrunc_norm_le f n) x‖ ^ 2 =
      ∫ t, ‖g t - symTrunc f n t‖ ^ 2 ∂(scalarPVMMeasureB E x) := by
    have h := congrArg (fun T : H →L[ℂ] H => T x)
      (offDiagOpB_sub E g (symTrunc f n) hg hgb
        (symTrunc_measurable hf n) (symTrunc_norm_le f n)
        (hg.sub (symTrunc_measurable hf n)) (hd n))
    simp only [ContinuousLinearMap.sub_apply] at h
    rw [← h, norm_offDiagOpB_apply_sq]
  have hL : Tendsto (fun n : ℕ => ‖offDiagOpB E g hg hgb x -
      offDiagOpB E (symTrunc f n) (symTrunc_measurable hf n) (symTrunc_norm_le f n) x‖ ^ 2)
      atTop (nhds (‖offDiagOpB E g hg hgb x - unbOpB E f hf x‖ ^ 2)) :=
    ((tendsto_const_nhds.sub (tendsto_unbOpB E f hf hx)).norm).pow 2
  have hint : Integrable (fun t => 2 * (‖g t‖ ^ 2 + ‖f t‖ ^ 2))
      (scalarPVMMeasureB E x) :=
    ((mem_unbDomainB_of_bounded E hg hgb x : Integrable _ _).add hx).const_mul 2
  have hR := tendsto_integral_of_dominated_convergence
    (μ := scalarPVMMeasureB E x)
    (F := fun n t => ‖g t - symTrunc f n t‖ ^ 2)
    (f := fun t => ‖g t - f t‖ ^ 2)
    (fun t => 2 * (‖g t‖ ^ 2 + ‖f t‖ ^ 2))
    (fun n => ((hg.sub (symTrunc_measurable hf n)).norm.pow_const 2).aestronglyMeasurable)
    hint (fun n => Eventually.of_forall fun t => by
      rw [Real.norm_eq_abs, abs_of_nonneg (sq_nonneg _)]
      have hb : ‖g t - symTrunc f n t‖ ≤ ‖g t‖ + ‖f t‖ :=
        (norm_sub_le _ _).trans (add_le_add le_rfl (norm_symTrunc_le f n t))
      have hs := pow_le_pow_left₀ (norm_nonneg _) hb 2
      nlinarith [sq_nonneg (‖g t‖ - ‖f t‖)])
    (Eventually.of_forall fun t =>
      ((tendsto_const_nhds.sub (symTrunc_tendsto f t)).norm).pow 2)
  exact tendsto_nhds_unique (hL.congr heq) hR

/-- Scalar `L²` convergence to a possibly unbounded symbol gives strong
convergence of the bounded spectral integrals on the symbol's domain. -/
theorem offDiagOpB_tendsto_unbOpB_of_L2 (E : BorelPVM H)
    {ι : Type*} {l : Filter ι} (g : ι → ℝ → ℂ) (C : ι → ℝ)
    (hg : ∀ i, Measurable (g i)) (hgb : ∀ i t, ‖g i t‖ ≤ C i)
    (f : ℝ → ℂ) (hf : Measurable f) {x : H} (hx : x ∈ unbDomainB E f)
    (hL2 : Tendsto (fun i => ∫ t, ‖g i t - f t‖ ^ 2 ∂(scalarPVMMeasureB E x))
      l (nhds 0)) :
    Tendsto (fun i => offDiagOpB E (g i) (hg i) (hgb i) x) l
      (nhds (unbOpB E f hf x)) := by
  rw [tendsto_iff_norm_sub_tendsto_zero]
  have h := (Real.continuous_sqrt.tendsto 0).comp hL2
  simp only [Real.sqrt_zero] at h
  convert h using 1
  funext i
  dsimp only [Function.comp_apply]
  rw [← norm_offDiagOpB_sub_unbOpB_sq E (g i) f (hg i) (hgb i) hf hx,
    Real.sqrt_sq (norm_nonneg _)]

#check @norm_offDiagOpB_sub_unbOpB_sq
#check @offDiagOpB_tendsto_unbOpB_of_L2
assert_pure_kernel PhysProof.BorelPVM.norm_offDiagOpB_sub_unbOpB_sq
assert_pure_kernel PhysProof.BorelPVM.offDiagOpB_tendsto_unbOpB_of_L2
-- ===== END THEIRS BGU 580-645 =====

end BorelPVM
end PhysProof

#print axioms PhysProof.BorelPVM.norm_offDiagOpB_sub_unbOpB_sq
#print axioms PhysProof.BorelPVM.offDiagOpB_tendsto_unbOpB_of_L2

-- ===== BEGIN THEIRS DiagonalRepresents 535-571 verbatim (its file-level opens first) =====
open scoped ENNReal
open Filter Function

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
theorem diagOpMax_eq_unbOperatorB (lam : ℕ → ℝ) :
    diagOpMax lam = BorelPVM.unbOperatorB (diagPVM stdHilbertBasis lam).toBorelPVM idℂ idℂ_measurable :=
  BorelPVM.eq_unbOperatorB_of_representsBW _ (diagOpMax_isSelfAdjoint_direct lam) _
    (diag_representsBW lam (diagOpMax_isSelfAdjoint_direct lam))
end PhysProof

assert_pure_kernel PhysProof.diag_representsBW
assert_pure_kernel PhysProof.diagOpMax_eq_unbOperatorB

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
-- ===== END THEIRS DiagonalRepresents 535-571 =====

#print axioms PhysProof.diag_representsBW
#print axioms PhysProof.diagOpMax_eq_unbOperatorB
