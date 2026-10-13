import PhysProof.Physics.QFT.Constructive.WilsonTorusSymmetry
import PhysProof.Physics.QFT.Constructive.LatticeGaugeTheory

open PhysProof PhysProof.LatticeRectangle PhysProof.WilsonPlaquetteGraph PhysProof.WilsonGibbs

-- Proposed end statement A (strict, box I J ≤ L = 4): what RP + Cauchy-Schwarz from the plaquette reaches.
def M1BoxPositivity : Prop :=
  ∀ (β : ℝ), 0 < β → ∀ (x : Site 4 4) (μ ν : Fin 4), μ ≠ ν →
    ∀ I J : ℕ, I ≤ 4 → J ≤ 4 → 0 < wilsonW (N := 2) (torusPlaquettes 4 4) β x μ ν I J

-- Proposed end statement B (non-strict, one side ≤ L): what RP alone reaches.
def M1StripNonneg : Prop :=
  ∀ (β : ℝ), 0 ≤ β → ∀ (x : Site 4 4) (μ ν : Fin 4), μ ≠ ν →
    ∀ I J : ℕ, (I ≤ 4 ∨ J ≤ 4) → 0 ≤ wilsonW (N := 2) (torusPlaquettes 4 4) β x μ ν I J

-- The Cauchy-Schwarz step shape (site reflection in ν, half-extents 1 and 0).
def SiteCSStep : Prop :=
  ∀ (β : ℝ) (x : Site 4 4) (μ ν : Fin 4), μ ≠ ν → ∀ I : ℕ,
    (wilsonW (N := 2) (torusPlaquettes 4 4) β x μ ν I 1) ^ 2 ≤
      wilsonW (N := 2) (torusPlaquettes 4 4) β x μ ν I 2

-- Gap check: the box theorem does not type as the interface field (∀ I J needed).
#check @Constructive.WilsonLoopExpectation.expectation_pos
-- μ = ν degenerate W: check the definition unfolds to rectangleLoop x μ μ
example (β : ℝ) (x : Site 4 4) (μ : Fin 4) (I J : ℕ) :
    wilsonW (N := 2) (torusPlaquettes 4 4) β x μ μ I J =
      loopExpectation (N := 2) (torusPlaquettes 4 4) β (rectangleLoop x μ μ I J) := rfl

-- Proposed end statement C (explicit RP area-law lower bound on the box).
def M1BoxLowerBound : Prop :=
  ∀ (β : ℝ), 0 < β → ∀ (x : Site 4 4) (μ ν : Fin 4), μ ≠ ν →
    ∀ I J : ℕ, I ≤ 4 → J ≤ 4 →
      (wilsonW (N := 2) (torusPlaquettes 4 4) β x μ ν 1 1) ^ (I * J) ≤
        wilsonW (N := 2) (torusPlaquettes 4 4) β x μ ν I J

-- C plus the landed base case gives A (sanity of the logical chain).
example (hC : M1BoxLowerBound)
    (hbase : ∀ β : ℝ, 0 < β → ∀ (x : Site 4 4) (μ ν : Fin 4), μ ≠ ν →
      0 < wilsonW (N := 2) (torusPlaquettes 4 4) β x μ ν 1 1) : M1BoxPositivity :=
  fun β hβ x μ ν h I J hI hJ =>
    lt_of_lt_of_le (pow_pos (hbase β hβ x μ ν h) _) (hC β hβ x μ ν h I J hI hJ)
