import PhysProof.Physics.Quantum.CoulombDomain

/-!
# Green identities for the Coulomb test domain

Complex conjugation is real-linear, so Mathlib's bilinear Schwartz integration
by parts applies directly to the complex inner-product pairing. Two applications
give symmetry of a second directional derivative. The diagonal identity relates
the squared gradient integral to the Laplacian pairing needed by a relative-bound
argument. No self-adjoint extension is assumed or constructed here.

PLAIN: Integration by parts moves a derivative from one test function to the
other. Moving it twice cancels the two minus signs. On the diagonal this turns
a squared gradient into an energy pairing.
PLG confidence: 96 — Schwartz decay supplies the missing boundary terms.
-/
noncomputable section
namespace PhysProof.HydrogenForm
open MeasureTheory CoulombAtom LineDeriv
open scoped LineDeriv ComplexConjugate

/-- Complex inner-product multiplication, regarded as a real bilinear map. -/
def conjugatePairing : ℂ →L[ℝ] ℂ →L[ℝ] ℂ :=
  (ContinuousLinearMap.mul ℝ ℂ).comp Complex.conjCLE.toContinuousLinearMap

@[simp] theorem conjugatePairing_apply (z w : ℂ) :
    conjugatePairing z w = star z * w := rfl

/-- A directional derivative is skew-symmetric on Schwartz test functions. -/
theorem schwartz_partial_integration (f g : SchwartzMap Space ℂ) (v : Space) :
    (∫ x, star (f x) * (∂_{v} g) x) =
      -(∫ x, star ((∂_{v} f) x) * g x) :=
  SchwartzMap.integral_bilinear_lineDerivOp_right_eq_neg_left
    (μ := volume) f g conjugatePairing v

/-- Two integrations by parts make the second derivative symmetric. -/
theorem schwartz_second_green (f g : SchwartzMap Space ℂ) (v : Space) :
    (∫ x, star ((∂_{v} (∂_{v} f)) x) * g x) =
      (∫ x, star (f x) * (∂_{v} (∂_{v} g)) x) := by
  have h₁ := schwartz_partial_integration (∂_{v} f) g v
  have h₂ := schwartz_partial_integration f (∂_{v} g) v
  calc
    (∫ x, star ((∂_{v} (∂_{v} f)) x) * g x) =
        -(∫ x, star ((∂_{v} f) x) * (∂_{v} g) x) := by rw [h₁, neg_neg]
    _ = (∫ x, star (f x) * (∂_{v} (∂_{v} g)) x) := h₂.symm

/-- The gradient norm integral is the negative second-derivative pairing. -/
theorem schwartz_gradient_energy (f : SchwartzMap Space ℂ) (v : Space) :
    ((∫ x, ‖(∂_{v} f) x‖ ^ 2 : ℝ) : ℂ) =
      -(∫ x, star (f x) * (∂_{v} (∂_{v} f)) x) := by
  have h := schwartz_partial_integration f (∂_{v} f) v
  have he : (∫ x, star ((∂_{v} f) x) * (∂_{v} f) x) =
      ((∫ x, ‖(∂_{v} f) x‖ ^ 2 : ℝ) : ℂ) := by
    change (∫ x, (starRingEnd ℂ) ((∂_{v} f) x) * (∂_{v} f) x) = _
    simp only [← Complex.normSq_eq_conj_mul_self, Complex.normSq_eq_norm_sq,
      integral_complex_ofReal]
  rw [he] at h
  rw [h, neg_neg]

#check schwartz_second_green
#check schwartz_gradient_energy
example (f : SchwartzMap Space ℂ) :
    ((∫ x, ‖(∂_{EuclideanSpace.single (0 : Fin 3) (1 : ℝ)} f) x‖ ^ 2 : ℝ) : ℂ) =
      -(∫ x, star (f x) *
        (∂_{EuclideanSpace.single (0 : Fin 3) (1 : ℝ)}
          (∂_{EuclideanSpace.single (0 : Fin 3) (1 : ℝ)} f)) x) :=
  schwartz_gradient_energy f _
assert_pure_kernel conjugatePairing
assert_pure_kernel schwartz_partial_integration
assert_pure_kernel schwartz_second_green
assert_pure_kernel schwartz_gradient_energy
end PhysProof.HydrogenForm
