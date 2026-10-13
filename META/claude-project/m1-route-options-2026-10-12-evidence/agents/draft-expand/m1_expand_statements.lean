import PhysProof.Physics.QFT.Constructive.WilsonTorusSymmetry
import PhysProof.Physics.QFT.Constructive.LatticeGaugeTheory

open PhysProof PhysProof.LatticeRectangle PhysProof.WilsonPlaquetteGraph PhysProof.WilsonGibbs

def M1MissingTheorem : Prop :=
  ∀ (β : ℝ), 0 < β → ∀ (x : Site 4 4) (μ ν : Fin 4), μ ≠ ν →
    ∀ I J : ℕ, 0 < wilsonW (N := 2) (torusPlaquettes 4 4) β x μ ν I J

/-- The doubly wrapped 5x5 rectangle on the side-4 torus is negative at small positive coupling
(leading coefficient -(β/2)^7 / 512, computed by hand and by Monte Carlo; not yet a Lean theorem). -/
def WrappedFiveNegative : Prop :=
  ∃ β₀ : ℝ, 0 < β₀ ∧ ∀ β : ℝ, 0 < β → β ≤ β₀ →
    wilsonW (N := 2) (torusPlaquettes 4 4) β 0 0 1 5 5 < 0

/-- Any single negative wrapped value refutes the missing theorem. -/
theorem not_M1MissingTheorem_of_wrapped (h : WrappedFiveNegative) : ¬ M1MissingTheorem := by
  intro hM
  obtain ⟨β₀, hβ₀, hneg⟩ := h
  have h1 := hneg β₀ hβ₀ le_rfl
  have h2 := hM β₀ hβ₀ 0 0 1 (by decide) 5 5
  linarith

/-- What a small-coupling expansion can honestly reach on the side-4 torus: unwrapped rectangles,
with an explicit small-coupling window visible in the statement. -/
def M1UnwrappedSmallBeta : Prop :=
  ∃ β₀ : ℝ, 0 < β₀ ∧ ∀ β : ℝ, 0 < β → β ≤ β₀ →
    ∀ (x : Site 4 4) (μ ν : Fin 4), μ ≠ ν → ∀ I J : ℕ, I < 4 → J < 4 →
      0 < wilsonW (N := 2) (torusPlaquettes 4 4) β x μ ν I J

/-- The general-side obstruction: on every periodic side L ≥ 4 the (L+1)x(L+1) loop is negative
at small coupling (leading coefficient -(β/2)^(2L-1) * 2^(-(2L+1))). -/
def WrappedNegativeEverySide : Prop :=
  ∀ L : ℕ, 4 ≤ L → ∃ (_ : NeZero L), ∃ β₀ : ℝ, 0 < β₀ ∧ ∀ β : ℝ, 0 < β → β ≤ β₀ →
    wilsonW (N := 2) (torusPlaquettes 4 L) β 0 0 1 (L + 1) (L + 1) < 0

#check @not_M1MissingTheorem_of_wrapped
#print axioms not_M1MissingTheorem_of_wrapped
