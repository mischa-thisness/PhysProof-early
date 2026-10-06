import PhysProof.Physics.QFT.Axioms.CPTTheorem
set_option autoImplicit false

/-!
# s919 axiom sweep (qft-axioms): the hypothesis of
`wightman_reconstruction_antiunitary_axiom` holds for every Wightman theory

`wightman_reconstruction_antiunitary_axiom` (CPTTheorem.lean:1270) takes
`_hJostIdentity : JostPointReflectionProperty qft`. That property is
`BargmannHallWightmanProperty qft ∧ ∃ γ, path 1 → −I in SO(4,ℂ)`, and
`BargmannHallWightmanProperty qft = WightmanForwardTubeProperty qft ∧ ∃ Λ, Λ = −I`.
The forward-tube property is provable for every `qft` (constant witness, see
ForwardTubeDegenerate.lean), and the other two pieces are the in-tree theorems
`bargmann_hall_wightman_extension_axiom` / `jost_point_total_reflection_axiom`
(theorems despite their names). So the axiom is, in effect, the UNCONDITIONAL claim
`∀ qft, ∃ Θ : CPTOperator H, ΘΩ = Ω ∧ Θ D ⊆ D ∧ ∀ a, Θ U(a,1) = U(−a,1) Θ on D`
— which mentions no field operator at all.
-/

open PhysProof

namespace S919QFT

theorem forward_tube_holds
    {FieldIndex : Type*} [Fintype FieldIndex] [DecidableEq FieldIndex]
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (qft : WightmanTheory FieldIndex H) :
    WightmanForwardTubeProperty qft := by
  refine ⟨⟨fun μ : Fin 4 => if μ = 0 then Complex.I else 0, ?_, ?_⟩,
          ⟨fun _ => (‖qft.vacuum‖ : ℂ) ^ 2, analyticOn_const, rfl⟩⟩
  · simp
  · simp [lorentzInner, minkowskiMetric, Matrix.mulVec, dotProduct, Fin.sum_univ_four,
      Matrix.diagonal]

/-- The axiom's hypothesis holds for every Wightman theory, axiom-free. -/
theorem jost_holds
    {FieldIndex : Type*} [Fintype FieldIndex] [DecidableEq FieldIndex]
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (qft : WightmanTheory FieldIndex H) :
    JostPointReflectionProperty qft :=
  jost_point_total_reflection_axiom qft
    (bargmann_hall_wightman_extension_axiom qft (forward_tube_holds qft))

/-- Hence the axiom is equivalent to its hypothesis-free form. -/
theorem antiunitary_axiom_iff_unconditional
    {FieldIndex : Type*} [Fintype FieldIndex] [DecidableEq FieldIndex]
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (qft : WightmanTheory FieldIndex H) :
    (JostPointReflectionProperty qft → WightmanReconstructionAntiunitaryProperty qft) ↔
    ∃ (Θ : CPTOperator H),
      Θ.toFun qft.vacuum = qft.vacuum ∧
      (∀ (v : H), v ∈ qft.commonDomain → Θ.toFun v ∈ qft.commonDomain) ∧
      (∀ (a : MinkowskiSpace) (v : H), v ∈ qft.commonDomain →
        Θ.toFun (qft.poincareRep (a, 1) v) =
        qft.poincareRep ((-a : MinkowskiSpace), 1) (Θ.toFun v)) :=
  ⟨fun h => (h (jost_holds qft)).2, fun h _ => ⟨jost_holds qft, h⟩⟩

/-- Exact-statement anchor: the axiom instantiated through `jost_holds`. -/
example {FieldIndex : Type*} [Fintype FieldIndex] [DecidableEq FieldIndex]
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (qft : WightmanTheory FieldIndex H) : WightmanReconstructionAntiunitaryProperty qft :=
  wightman_reconstruction_antiunitary_axiom qft (jost_holds qft)

#print axioms jost_holds
#print axioms antiunitary_axiom_iff_unconditional

end S919QFT
