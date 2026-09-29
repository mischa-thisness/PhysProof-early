/-
Honesty lens, s913 verify. Task item 2 (circularity / conditional form of
`eq_unbOperatorB_of_representsBW`). Observation while reading the landed proof: it
destructures `⟨⟨hdom, -⟩, htie⟩` — the ENERGY clause of `RepresentsB` is never used.
So the domain-iff clause + the first-moment tie already pin `T = ∫ λ dE`, and the energy
identity is a consequence. Kernel-check: RepresentsBW ↔ (domain iff) ∧ (tie).

Also: a placement/import check for the header's "Placement" paragraph, which says none of the
imported closures reach `StonesTheorem`. If `integrable_sq_of_bddAbove_clampIntegrals`
(StonesTheorem.lean) resolves here, that claim is false.
-/
import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

open MeasureTheory PhysProof PhysProof.BorelPVM

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- Domain clause + tie ⇒ `T = ∫ λ dE`, WITHOUT the energy clause. Body is the landed proof
with the destructuring changed. -/
theorem eq_unbOperatorB_of_dom_tie (T : UnboundedOperator H) (E : BorelPVM H)
    (hdom : ∀ x : H, x ∈ (T.domain : Set H)
      ↔ Integrable (fun lam : ℝ => lam ^ 2) (scalarPVMMeasureB E x))
    (htie : ∀ (x y : T.domain),
      @inner ℂ H _ (T.toFun x) (↑y : H) = offDiagIntegralB E (fun lam => (lam : ℂ)) (↑x : H) (↑y : H)) :
    T = unbOperatorB E idℂ idℂ_measurable := by
  have hmem : ∀ x : H, x ∈ T.domain ↔ x ∈ unbDomainB E idℂ := by
    intro x
    rw [mem_unbDomainB]
    simp only [norm_idℂ_sq]
    exact hdom x
  have hval : ∀ (x : H) (hx : x ∈ T.domain),
      T.toFun ⟨x, hx⟩ = unbOpB E idℂ idℂ_measurable x := by
    intro x hx
    refine T.domain_dense.eq_of_inner_left ℂ (fun y hy => ?_)
    have h1 := htie ⟨x, hx⟩ ⟨y, hy⟩
    have h2 := inner_unbOpB E idℂ idℂ_measurable ((hmem y).mp hy) ((hmem x).mp hx)
    have h3 := unbOpB_symmetric E idℂ idℂ_measurable idℂ_real ((hmem x).mp hx) ((hmem y).mp hy)
    rw [h3, h2]
    exact h1
  apply UnboundedOperator.ext
  ext ⟨a, b⟩
  constructor
  · rintro ⟨⟨x, hx⟩, hxy⟩
    refine ⟨⟨x, (hmem x).mp hx⟩, ?_⟩
    rw [← hxy]
    show (x, unbOpB E idℂ idℂ_measurable x) = (x, T.toFun ⟨x, hx⟩)
    rw [hval x hx]
  · rintro ⟨⟨x, hx⟩, hxy⟩
    refine ⟨⟨x, (hmem x).mpr hx⟩, ?_⟩
    rw [← hxy]
    show (x, T.toFun ⟨x, (hmem x).mpr hx⟩) = (x, unbOpB E idℂ idℂ_measurable x)
    rw [hval x]

/-- **The energy clause of `RepresentsBW` is redundant**: `RepresentsBW T hsa E` is
equivalent to the domain-iff clause plus the first-moment tie. -/
theorem representsBW_iff_dom_tie (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : BorelPVM H) :
    BoundedTransformLift.RepresentsBW T hsa E ↔
      ((∀ x : H, x ∈ (T.domain : Set H)
          ↔ Integrable (fun lam : ℝ => lam ^ 2) (scalarPVMMeasureB E x)) ∧
       ∀ (x y : T.domain),
         @inner ℂ H _ (T.toFun x) (↑y : H)
           = offDiagIntegralB E (fun lam => (lam : ℂ)) (↑x : H) (↑y : H)) := by
  constructor
  · rintro ⟨⟨hdom, -⟩, htie⟩
    exact ⟨hdom, htie⟩
  · rintro ⟨hdom, htie⟩
    exact representsBW_of_eq_unbOperatorB T hsa E (eq_unbOperatorB_of_dom_tie T E hdom htie)

/-- Even `hsa` is a consequence: domain clause + tie force self-adjointness. -/
theorem isSelfAdjoint_of_dom_tie (T : UnboundedOperator H) (E : BorelPVM H)
    (hdom : ∀ x : H, x ∈ (T.domain : Set H)
      ↔ Integrable (fun lam : ℝ => lam ^ 2) (scalarPVMMeasureB E x))
    (htie : ∀ (x y : T.domain),
      @inner ℂ H _ (T.toFun x) (↑y : H) = offDiagIntegralB E (fun lam => (lam : ℂ)) (↑x : H) (↑y : H)) :
    T.IsSelfAdjoint := by
  rw [eq_unbOperatorB_of_dom_tie T E hdom htie]
  exact unbOperatorB_isSelfAdjoint E idℂ idℂ_measurable idℂ_real

#print axioms eq_unbOperatorB_of_dom_tie
#print axioms representsBW_iff_dom_tie
#print axioms isSelfAdjoint_of_dom_tie

-- Placement check: does StonesTheorem sit in this module's import closure?
-- (Expected per the header: NO — this #check should FAIL to resolve.)
#check @PhysProof.ProjectionValuedMeasure.integrable_sq_of_bddAbove_clampIntegrals
