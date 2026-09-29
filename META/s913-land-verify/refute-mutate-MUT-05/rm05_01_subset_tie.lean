/- refute-mutate-MUT-05, probe 01.
   The finding MUT-05 leaves open whether the DOMAIN clause of `representsBW_iff_dom_tie`
   can be dropped (mutant m06b). It cannot (Dirichlet vs Neumann Laplacian — see findings.md,
   RM05-03). What CAN be done is to weaken the two-sided domain clause to a ONE-SIDED
   inclusion `D(T) ⊆ D_E`, because `hsa` (unused by the landed proof) supplies the converse:
   every `y ∈ D_E` lies in `adjointDomain T = domain T`. This file kernel-checks that
   strengthening; it is the corrected form of the finding's SUGGESTED FIX. -/
import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

open MeasureTheory Filter

namespace PhysProof
namespace BorelPVM

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- **One-sided domain inclusion + tie + self-adjointness pin the operator.** Compared with
`eq_unbOperatorB_of_dom_tie`, the `↔` in the domain clause is weakened to `→`; the missing
direction `D_E ⊆ D(T)` is recovered from `hsa`: for `y ∈ D_E`, `x ↦ ⟪y, T x⟫ = ⟪(∫λdE) y, x⟫`
exhibits `y ∈ adjointDomain T`, which equals `domain T` by self-adjointness. -/
theorem eq_unbOperatorB_of_subset_tie_RM05 (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : BorelPVM H)
    (hsub : ∀ x : H, x ∈ (T.domain : Set H)
      → Integrable (fun lam : ℝ => lam ^ 2) (scalarPVMMeasureB E x))
    (htie : ∀ (x y : T.domain),
      @inner ℂ H _ (T.toFun x) (↑y : H)
        = offDiagIntegralB E (fun lam => (lam : ℂ)) (↑x : H) (↑y : H)) :
    T = unbOperatorB E idℂ idℂ_measurable := by
  have hmem : ∀ x : H, x ∈ T.domain → x ∈ unbDomainB E idℂ := by
    intro x hx
    rw [mem_unbDomainB]
    simp only [norm_idℂ_sq]
    exact hsub x hx
  -- values agree on D(T) (identical to the landed argument; both slots lie in D_E)
  have hval : ∀ (x : H) (hx : x ∈ T.domain),
      T.toFun ⟨x, hx⟩ = unbOpB E idℂ idℂ_measurable x := by
    intro x hx
    refine T.domain_dense.eq_of_inner_left ℂ (fun y hy => ?_)
    have h1 := htie ⟨x, hx⟩ ⟨y, hy⟩
    have h2 := inner_unbOpB E idℂ idℂ_measurable (hmem y hy) (hmem x hx)
    have h3 := unbOpB_symmetric E idℂ idℂ_measurable idℂ_real (hmem x hx) (hmem y hy)
    rw [h3, h2]
    exact h1
  -- the converse inclusion D_E ⊆ D(T), through self-adjointness
  have hback : ∀ y : H, y ∈ unbDomainB E idℂ → y ∈ T.domain := by
    intro y hy
    have hadj : y ∈ T.adjointDomain := by
      show ∃ z : H, ∀ x : T.domain, @inner ℂ H _ y (T.toFun x) = @inner ℂ H _ z (↑x : H)
      refine ⟨unbOpB E idℂ idℂ_measurable y, fun x => ?_⟩
      obtain ⟨x, hx⟩ := x
      rw [hval x hx]
      exact (unbOpB_symmetric E idℂ idℂ_measurable idℂ_real hy (hmem x hx)).symm
    have hset : (T.domain : Set H) = (T.adjointDomain : Set H) := hsa.1
    have hmem' : y ∈ (T.adjointDomain : Set H) := hadj
    rw [← hset] at hmem'
    exact hmem'
  apply UnboundedOperator.ext
  ext ⟨a, b⟩
  constructor
  · rintro ⟨⟨x, hx⟩, hxy⟩
    refine ⟨⟨x, hmem x hx⟩, ?_⟩
    rw [← hxy]
    show (x, unbOpB E idℂ idℂ_measurable x) = (x, T.toFun ⟨x, hx⟩)
    rw [hval x hx]
  · rintro ⟨⟨x, hx⟩, hxy⟩
    refine ⟨⟨x, hback x hx⟩, ?_⟩
    rw [← hxy]
    show (x, T.toFun ⟨x, hback x hx⟩) = (x, unbOpB E idℂ idℂ_measurable x)
    rw [hval x]

/-- **The TRUE strengthening of `representsBW_iff_dom_tie`**: the domain clause may be
weakened to the one-sided inclusion `D(T) ⊆ D_E` (but not dropped — RM05-03). -/
theorem representsBW_iff_subset_tie_RM05 (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : BorelPVM H) :
    BoundedTransformLift.RepresentsBW T hsa E ↔
      ((∀ x : H, x ∈ (T.domain : Set H)
          → Integrable (fun lam : ℝ => lam ^ 2) (scalarPVMMeasureB E x)) ∧
       ∀ (x y : T.domain),
         @inner ℂ H _ (T.toFun x) (↑y : H)
           = offDiagIntegralB E (fun lam => (lam : ℂ)) (↑x : H) (↑y : H)) := by
  constructor
  · rintro ⟨⟨hdom, -⟩, htie⟩
    exact ⟨fun x hx => (hdom x).mp hx, htie⟩
  · rintro ⟨hsub, htie⟩
    exact representsBW_of_eq_unbOperatorB T hsa E
      (eq_unbOperatorB_of_subset_tie_RM05 T hsa E hsub htie)

/-- Sanity: the one-sided RHS is implied by the landed two-sided RHS (so the new `↔` is a
strengthening: same LHS, weaker RHS). -/
theorem subset_tie_of_dom_tie_RM05 (T : UnboundedOperator H) (E : BorelPVM H)
    (h : (∀ x : H, x ∈ (T.domain : Set H)
          ↔ Integrable (fun lam : ℝ => lam ^ 2) (scalarPVMMeasureB E x)) ∧
       ∀ (x y : T.domain),
         @inner ℂ H _ (T.toFun x) (↑y : H)
           = offDiagIntegralB E (fun lam => (lam : ℂ)) (↑x : H) (↑y : H)) :
    (∀ x : H, x ∈ (T.domain : Set H)
          → Integrable (fun lam : ℝ => lam ^ 2) (scalarPVMMeasureB E x)) ∧
       ∀ (x y : T.domain),
         @inner ℂ H _ (T.toFun x) (↑y : H)
           = offDiagIntegralB E (fun lam => (lam : ℂ)) (↑x : H) (↑y : H) :=
  ⟨fun x hx => (h.1 x).mp hx, h.2⟩

#print axioms eq_unbOperatorB_of_subset_tie_RM05
#print axioms representsBW_iff_subset_tie_RM05
#print axioms subset_tie_of_dom_tie_RM05

end BorelPVM
end PhysProof
