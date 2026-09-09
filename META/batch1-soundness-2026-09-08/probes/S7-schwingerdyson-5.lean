import PhysProof.Physics.QFT.Axioms.WightmanAxioms
open PhysProof

namespace S7Probe

/-- `D` is the Euler-Lagrange operator of the classical action `S`. -/
def IsEulerLagrangeOpOf
    (classicalAction : (MinkowskiSpace → ℝ) → ℝ)
    (eulerLagrangeOp : (MinkowskiSpace → ℝ) → MinkowskiSpace → ℝ) : Prop :=
  ∀ (φ : MinkowskiSpace → ℝ) (h : SchwartzSpace4),
    HasDerivAt
      (fun t : ℝ => classicalAction
        (fun x : MinkowskiSpace => φ x + t * h ((WithLp.equiv 2 (Fin 4 → ℝ)).symm x)))
      (∫ x : EuclideanSpace ℝ (Fin 4),
        eulerLagrangeOp φ (WithLp.equiv 2 (Fin 4 → ℝ) x) * h x)
      0

/-- The homogeneous field equation on the Wightman two-point function. -/
def wightmanFieldEquationCondition {FI : Type*}
    [Fintype FI] [DecidableEq FI]
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H]
    (qft : WightmanTheory FI H)
    (eulerLagrangeOp : (MinkowskiSpace → ℝ) → MinkowskiSpace → ℝ) :
    Prop :=
  let vac : qft.commonDomain :=
    ⟨qft.vacuum, qft.vacuum_in_domain⟩
  ∀ (i : FI) (f g : SchwartzSpace4),
    ∃ (Df : SchwartzSpace4),
      (∀ x : EuclideanSpace ℝ (Fin 4),
        Df x = eulerLagrangeOp
          (fun p => f ((WithLp.equiv 2 (Fin 4 → ℝ)).symm p))
          (WithLp.equiv 2 (Fin 4 → ℝ) x)) ∧
      @inner ℂ H _ qft.vacuum
          (qft.fieldMap i Df (qft.fieldMap i g vac) : H) = 0

#check @IsEulerLagrangeOpOf
#check @wightmanFieldEquationCondition

end S7Probe
