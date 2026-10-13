import PhysProof.Physics.QFT.Constructive.WilsonTorusSymmetry
import PhysProof.Physics.QFT.Constructive.LatticeGaugeTheory

open PhysProof PhysProof.LatticeRectangle PhysProof.WilsonPlaquetteGraph PhysProof.WilsonGibbs

-- The field M1 U4b-iii needs: strict positivity of EVERY rectangle (all I J, wrapped ones included)
-- for the full side-4, d = 4, SU(2) Wilson action at positive coupling.
def M1MissingTheorem : Prop :=
  ∀ (β : ℝ), 0 < β → ∀ (x : Site 4 4) (μ ν : Fin 4), μ ≠ ν →
    ∀ I J : ℕ, 0 < wilsonW (N := 2) (torusPlaquettes 4 4) β x μ ν I J

-- What it would buy: the instance, with every field proved
noncomputable example (h : M1MissingTheorem) (β : ℝ) (hβ : 0 < β) :
    Constructive.WilsonLoopExpectation where
  expectation := wilsonW (N := 2) (torusPlaquettes 4 4) β 0 0 1
  expectation_pos := h β hβ 0 0 1 (by decide)
  expectation_le_one := fun I J => (abs_le.mp (abs_wilsonW_le_one _ _ _ _ _ _ _)).2

-- what is proved today: the 1x1 case
example (β : ℝ) (hβ : 0 < β) (p : TorusPlaq 4 4) :
    0 < WilsonGibbs.plaqExpectation (N := 2) (torusPlaquettes 4 4) β (plaqTuple p) :=
  WilsonTorusSymmetry.four_plaqExpectation_pos hβ p
#check @wilsonW_one_one
