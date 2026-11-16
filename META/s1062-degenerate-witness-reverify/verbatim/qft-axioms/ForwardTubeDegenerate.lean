import PhysProof.Physics.QFT.Axioms.CPTTheorem
set_option autoImplicit false

/-!
# s919 axiom sweep (qft-axioms): `wightman_forward_tube_analyticity_axiom`
is provable as stated, by a degenerate witness.

`WightmanForwardTubeProperty qft` (CPTTheorem.lean:538) is
`(∃ ζ₀, 0 < Im ζ₀⁰ ∧ ⟨Im ζ₀, Im ζ₀⟩_L < 0) ∧
 (∃ F, AnalyticOn ℂ F tube ∧ F 0 = ‖Ω‖²)`.
The only place `qft` enters is the number `‖qft.vacuum‖²` (= 1). A constant
function is analytic, so `F := fun _ => ‖Ω‖²` witnesses the second conjunct;
`ζ₀ := (i, 0, 0, 0)` witnesses the first. The docstring of the axiom itself
names this witness and declines to use it; the point here is only that the
axiom adds nothing the kernel cannot already prove.
-/

open PhysProof

namespace S919QFT

/-- The point `(i, 0, 0, 0)` lies in the forward tube. -/
theorem tube_point :
    0 < ((fun μ : Fin 4 => if μ = 0 then Complex.I else 0) 0).im ∧
    lorentzInner (fun μ => ((fun μ : Fin 4 => if μ = 0 then Complex.I else 0) μ).im)
                 (fun μ => ((fun μ : Fin 4 => if μ = 0 then Complex.I else 0) μ).im) < 0 := by
  constructor
  · simp
  · simp [lorentzInner, minkowskiMetric, Matrix.mulVec, dotProduct, Fin.sum_univ_four,
      Matrix.diagonal]

/-- The degenerate proof of the axiom's exact statement. -/
theorem wightman_forward_tube_analyticity_provable
    {FieldIndex : Type*} [Fintype FieldIndex] [DecidableEq FieldIndex]
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (qft : WightmanTheory FieldIndex H) :
    WightmanForwardTubeProperty qft :=
  ⟨⟨fun μ : Fin 4 => if μ = 0 then Complex.I else 0, tube_point⟩,
   ⟨fun _ => (‖qft.vacuum‖ : ℂ) ^ 2, analyticOn_const, rfl⟩⟩

/-- Exact-statement check: the proof inhabits the axiom's elaborated type. -/
example : type_of% @PhysProof.wightman_forward_tube_analyticity_axiom :=
  @wightman_forward_tube_analyticity_provable

#print axioms wightman_forward_tube_analyticity_provable

end S919QFT
