import PhysProof.Physics.QFT.Axioms.CPTTheorem
set_option autoImplicit false

/-!
# s919 adversarial verification: `wightman_forward_tube_analyticity_axiom`

Re-check of the scout probe `qft-axioms/ForwardTubeDegenerate.lean` plus
independent exact-statement checks:
  (a) scout proof copied (renamed namespace),
  (b) explicit-universe `type_of%` check,
  (c) verbatim, fully unfolded copy of the def body checked against the axiom,
  (d) meta-level syntactic equality of the two constants' types,
  (e) a stronger degeneracy witness: the statement holds with a value
      independent of `qft` except via ‖Ω‖² = 1, and `F 0` is not even in the tube.
-/

open PhysProof

namespace S919QFTVerify

universe u v

theorem tube_point :
    0 < ((fun μ : Fin 4 => if μ = 0 then Complex.I else 0) 0).im ∧
    lorentzInner (fun μ => ((fun μ : Fin 4 => if μ = 0 then Complex.I else 0) μ).im)
                 (fun μ => ((fun μ : Fin 4 => if μ = 0 then Complex.I else 0) μ).im) < 0 := by
  constructor
  · simp
  · simp [lorentzInner, minkowskiMetric, Matrix.mulVec, dotProduct, Fin.sum_univ_four,
      Matrix.diagonal]

/-- (a) scout proof. -/
theorem fwd_tube_provable
    {FieldIndex : Type u} [Fintype FieldIndex] [DecidableEq FieldIndex]
    {H : Type v} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (qft : WightmanTheory FieldIndex H) :
    WightmanForwardTubeProperty qft :=
  ⟨⟨fun μ : Fin 4 => if μ = 0 then Complex.I else 0, tube_point⟩,
   ⟨fun _ => (‖qft.vacuum‖ : ℂ) ^ 2, analyticOn_const, rfl⟩⟩

/-- (b) explicit-universe exact-statement check (both universe orders tried below). -/
example : type_of% @PhysProof.wightman_forward_tube_analyticity_axiom.{u, v} :=
  @fwd_tube_provable.{u, v}

/-- (b') scout's form. -/
example : type_of% @PhysProof.wightman_forward_tube_analyticity_axiom :=
  @fwd_tube_provable

/-- (c) verbatim unfolded statement, copied from the def body at CPTTheorem.lean:538. -/
theorem fwd_tube_unfolded
    {FieldIndex : Type u} [Fintype FieldIndex] [DecidableEq FieldIndex]
    {H : Type v} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (qft : WightmanTheory FieldIndex H) :
  (∃ (ζ₀ : Fin 4 → ℂ),
     0 < (ζ₀ 0).im ∧
     lorentzInner (fun μ => (ζ₀ μ).im) (fun μ => (ζ₀ μ).im) < 0) ∧
  (∃ (F : (Fin 4 → ℂ) → ℂ),
     AnalyticOn ℂ F
       { ζ : Fin 4 → ℂ | 0 < (ζ 0).im ∧
         lorentzInner (fun μ => (ζ μ).im) (fun μ => (ζ μ).im) < 0 } ∧
     F (fun _ => 0) = (‖qft.vacuum‖ : ℂ) ^ 2) :=
  fwd_tube_provable qft

/-- (c') the verbatim copy is the axiom's output (copy checked against original). -/
example
    {FieldIndex : Type u} [Fintype FieldIndex] [DecidableEq FieldIndex]
    {H : Type v} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (qft : WightmanTheory FieldIndex H) :
  (∃ (ζ₀ : Fin 4 → ℂ),
     0 < (ζ₀ 0).im ∧
     lorentzInner (fun μ => (ζ₀ μ).im) (fun μ => (ζ₀ μ).im) < 0) ∧
  (∃ (F : (Fin 4 → ℂ) → ℂ),
     AnalyticOn ℂ F
       { ζ : Fin 4 → ℂ | 0 < (ζ 0).im ∧
         lorentzInner (fun μ => (ζ μ).im) (fun μ => (ζ μ).im) < 0 } ∧
     F (fun _ => 0) = (‖qft.vacuum‖ : ℂ) ^ 2) :=
  PhysProof.wightman_forward_tube_analyticity_axiom qft

/-- (e) stronger degeneracy: the origin is NOT in the tube, so the
    "boundary value" clause constrains nothing about F on the tube. Any
    analytic function on the tube (here: the zero function off the origin
    is irrelevant; we use the piecewise function equal to 0 on the tube and
    ‖Ω‖² elsewhere) works. -/
theorem origin_not_in_tube :
    ¬ (0 < ((fun _ : Fin 4 => (0:ℂ)) 0).im ∧
       lorentzInner (fun μ => ((fun _ : Fin 4 => (0:ℂ)) μ).im)
                    (fun μ => ((fun _ : Fin 4 => (0:ℂ)) μ).im) < 0) := by
  simp

theorem fwd_tube_with_zero_on_tube
    {FieldIndex : Type u} [Fintype FieldIndex] [DecidableEq FieldIndex]
    {H : Type v} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (qft : WightmanTheory FieldIndex H) :
    ∃ F : (Fin 4 → ℂ) → ℂ,
      AnalyticOn ℂ F
        { ζ : Fin 4 → ℂ | 0 < (ζ 0).im ∧
          lorentzInner (fun μ => (ζ μ).im) (fun μ => (ζ μ).im) < 0 } ∧
      F (fun _ => 0) = (‖qft.vacuum‖ : ℂ) ^ 2 ∧
      ∀ ζ ∈ { ζ : Fin 4 → ℂ | 0 < (ζ 0).im ∧
          lorentzInner (fun μ => (ζ μ).im) (fun μ => (ζ μ).im) < 0 }, F ζ = 0 := by
  classical
  let T : Set (Fin 4 → ℂ) := { ζ : Fin 4 → ℂ | 0 < (ζ 0).im ∧
          lorentzInner (fun μ => (ζ μ).im) (fun μ => (ζ μ).im) < 0 }
  refine ⟨fun ζ => if ζ ∈ T then 0 else (‖qft.vacuum‖ : ℂ) ^ 2, ?_, ?_, ?_⟩
  · have : Set.EqOn (fun ζ => if ζ ∈ T then (0:ℂ) else (‖qft.vacuum‖ : ℂ) ^ 2)
        (fun _ => (0:ℂ)) T := fun ζ hζ => by simp [hζ]
    exact (analyticOn_const).congr this
  · have h0 : (fun _ : Fin 4 => (0:ℂ)) ∉ T := origin_not_in_tube
    simp only [h0, if_false]
  · intro ζ hζ
    simp [show ζ ∈ T from hζ]

/- (d) meta-level: the two constants' types are syntactically equal after
    instantiating both with the same universe parameters. -/
open Lean Meta Elab Command in
#eval show CommandElabM Unit from do
  let env ← getEnv
  let some ax := env.find? ``PhysProof.wightman_forward_tube_analyticity_axiom
    | throwError "axiom not found"
  let some pf := env.find? ``S919QFTVerify.fwd_tube_provable
    | throwError "proof not found"
  logInfo m!"axiom levelParams = {ax.levelParams}, proof levelParams = {pf.levelParams}"
  let lvls := ax.levelParams.map Level.param
  let tAx := ax.instantiateTypeLevelParams lvls
  let tPf := pf.instantiateTypeLevelParams lvls
  logInfo m!"syntactically equal (==): {tAx == tPf}"
  let defeq ← liftTermElabM <| isDefEq tAx tPf
  logInfo m!"defeq: {defeq}"
  logInfo m!"isAxiom: {ax.isAxiom}"

#print axioms fwd_tube_provable
#print axioms fwd_tube_unfolded
#print axioms fwd_tube_with_zero_on_tube
#print axioms origin_not_in_tube
set_option pp.universes true in
#check @PhysProof.wightman_forward_tube_analyticity_axiom

end S919QFTVerify
