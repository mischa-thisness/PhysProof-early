import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.Analysis.SpecialFunctions.Gaussian.FourierTransform

/-! Shared definitions for the Gaussian-transmutation route to `OneParticleTubeDensity`.
No analysis here; compiled with no sorry. -/

noncomputable section
open MeasureTheory

namespace PhysProof.DensityRoute

/-- Spatial Euclidean three-space, definitionally the repo's `Momentum`. -/
abbrev E3 := EuclideanSpace ℝ (Fin 3)

/-- **The Gaussian transmutation law.** A space Gaussian about `c` at time `t` and the time
Gaussian at the point `c` give the same number, up to the explicit scalar `(π/l) exp(κ/l)`. For a
Klein-Gordon solution of Fourier mass `m`, `κ = π² m²`. -/
def GaussianTransmutation (κ : ℝ) (u : ℝ → E3 → ℝ) : Prop :=
  ∀ (t : ℝ) (c : E3) (l : ℝ), 0 < l →
    ∫ x : E3, Real.exp (-l * ‖x - c‖ ^ 2) * u t x =
      (Real.pi / (2 * l)) * Real.exp (κ / l) * ∫ τ : ℝ, Real.exp (-l * τ ^ 2) * u (t + τ) c

end PhysProof.DensityRoute
