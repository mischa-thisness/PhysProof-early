import PhysProof.Analysis.UnboundedOperator.AnalyticVector
import PhysProof.Analysis.UnboundedOperator.Closure
import PhysProof.Analysis.UnboundedOperator.Spectrum

/-! s918 nelson-inventory feasibility probe A1: the closure-side gap items
G1 (symmetric => closable), G2 (closure of symmetric is symmetric),
G3 (an analytic orbit of T is an analytic orbit of any extension S). -/

noncomputable section
namespace PhysProof
namespace UnboundedOperator

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- G1: a symmetric operator is closable. -/
theorem IsSymmetric.isClosable {T : UnboundedOperator H} (hsym : T.IsSymmetric) :
    T.IsClosable := by
  intro y hy
  have hS_closed : _root_.IsClosed (⋂ (x : T.domain), { p : H × H |
      @inner ℂ H _ p.2 (↑x) = @inner ℂ H _ p.1 (T.toFun x) }) :=
    isClosed_iInter fun x => isClosed_eq
      (continuous_snd.inner continuous_const) (continuous_fst.inner continuous_const)
  have hgraph_sub : (T.graph : Set (H × H)) ⊆ ⋂ (x : T.domain), { p : H × H |
      @inner ℂ H _ p.2 (↑x) = @inner ℂ H _ p.1 (T.toFun x) } := by
    rintro p ⟨u, rfl⟩
    simp only [Set.mem_iInter, Set.mem_setOf_eq]
    intro x
    exact hsym u x
  have hmem := closure_minimal hgraph_sub hS_closed hy
  simp only [Set.mem_iInter, Set.mem_setOf_eq, inner_zero_left] at hmem
  apply T.domain_dense.eq_of_inner_left ℂ
  intro v hv
  rw [inner_zero_left]
  exact hmem ⟨v, hv⟩

/-- G2: the closure of a symmetric operator is symmetric. -/
theorem IsSymmetric.closure_isSymmetric {T : UnboundedOperator H} (hsym : T.IsSymmetric) :
    (closure T).IsSymmetric := by
  have hcl := hsym.isClosable
  have hG := closure_graph hcl
  -- stage 1: every closure-graph point is symmetric against every T-graph point
  have stage1 : ∀ p ∈ _root_.closure (T.graph : Set (H × H)), ∀ u : T.domain,
      @inner ℂ H _ p.2 (↑u) = @inner ℂ H _ p.1 (T.toFun u) := by
    intro p hp
    have hS_closed : _root_.IsClosed (⋂ (u : T.domain), { p : H × H |
        @inner ℂ H _ p.2 (↑u) = @inner ℂ H _ p.1 (T.toFun u) }) :=
      isClosed_iInter fun u => isClosed_eq
        (continuous_snd.inner continuous_const) (continuous_fst.inner continuous_const)
    have hsub : (T.graph : Set (H × H)) ⊆ ⋂ (u : T.domain), { p : H × H |
        @inner ℂ H _ p.2 (↑u) = @inner ℂ H _ p.1 (T.toFun u) } := by
      rintro q ⟨w, rfl⟩
      simp only [Set.mem_iInter, Set.mem_setOf_eq]
      intro u; exact hsym w u
    have := closure_minimal hsub hS_closed hp
    simpa only [Set.mem_iInter, Set.mem_setOf_eq] using this
  -- stage 2: fix a closure-graph point p, close in the second slot
  intro a b
  have ha : ((a : H), (closure T).toFun a) ∈ _root_.closure (T.graph : Set (H × H)) := by
    rw [← hG]; exact ⟨a, rfl⟩
  have hb : ((b : H), (closure T).toFun b) ∈ _root_.closure (T.graph : Set (H × H)) := by
    rw [← hG]; exact ⟨b, rfl⟩
  set p : H × H := ((a : H), (closure T).toFun a)
  have hS2 : _root_.IsClosed { q : H × H | @inner ℂ H _ p.2 q.1 = @inner ℂ H _ p.1 q.2 } :=
    isClosed_eq (continuous_const.inner continuous_fst) (continuous_const.inner continuous_snd)
  have hsub2 : (T.graph : Set (H × H)) ⊆ { q : H × H | @inner ℂ H _ p.2 q.1 = @inner ℂ H _ p.1 q.2 } := by
    rintro q ⟨u, rfl⟩
    exact stage1 p ha u
  exact closure_minimal hsub2 hS2 hb

/-- G3: an analytic orbit of `T` is an analytic orbit of any extension `S ⊇ T`. -/
def AnalyticOrbit.ofExtension {T S : UnboundedOperator H} (hext : S.IsExtensionOf T)
    {x : H} (o : AnalyticOrbit T x) : AnalyticOrbit S x where
  seq := o.seq
  seq_zero := o.seq_zero
  seq_in_domain n := by
    obtain ⟨w, hw⟩ := hext ⟨⟨o.seq n, o.seq_in_domain n⟩, rfl⟩
    have h1 : (w : H) = o.seq n := congrArg Prod.fst hw
    exact h1 ▸ w.2
  seq_step n := by
    obtain ⟨w, hw⟩ := hext ⟨⟨o.seq n, o.seq_in_domain n⟩, rfl⟩
    have h1 : (w : H) = o.seq n := congrArg Prod.fst hw
    have h2 : S.toFun w = T.toFun ⟨o.seq n, o.seq_in_domain n⟩ := congrArg Prod.snd hw
    have h3 : ∀ h : o.seq n ∈ S.domain, S.toFun ⟨o.seq n, h⟩ = S.toFun w :=
      fun h => congrArg S.toFun (Subtype.ext h1.symm)
    rw [h3, h2, o.seq_step n]
  radius := o.radius
  radius_pos := o.radius_pos
  series_summable := o.series_summable

theorem HasDenseAnalyticVectors.of_extension {T S : UnboundedOperator H}
    (hext : S.IsExtensionOf T) (hd : HasDenseAnalyticVectors T) :
    HasDenseAnalyticVectors S :=
  hd.mono fun _ hx => by
    obtain ⟨o⟩ := hx
    exact ⟨o.ofExtension hext⟩

end UnboundedOperator
end PhysProof

#print axioms PhysProof.UnboundedOperator.IsSymmetric.isClosable
#print axioms PhysProof.UnboundedOperator.IsSymmetric.closure_isSymmetric
#print axioms PhysProof.UnboundedOperator.HasDenseAnalyticVectors.of_extension
