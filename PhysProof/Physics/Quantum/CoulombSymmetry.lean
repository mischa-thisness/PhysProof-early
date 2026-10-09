import PhysProof.Physics.Quantum.CoulombSchwartzOperator
import PhysProof.Physics.Quantum.CoulombGreen

/-!
# Symmetry of the concrete Coulomb Schwartz restriction

The kinetic part is a finite sum of second Schwartz derivatives. Green's
identity makes it symmetric. The potential is real multiplication and is
symmetric on the already proved L² test domain. Combining these facts proves
symmetry of the actual dense restriction, without assuming a self-adjoint
extension or identifying a maximal operator domain.

PLAIN: Moving two derivatives between test functions preserves the pairing,
and multiplication by a real potential does too. Their sum therefore gives
the same result from either side of an inner-product measurement.
PLG confidence: 92 — symmetry alone does not establish self-adjointness.
-/
noncomputable section
namespace PhysProof.HydrogenForm
open MeasureTheory CoulombAtom LineDeriv
open scoped LineDeriv InnerProductSpace

/-- The free kinetic action stays within Schwartz space. -/
def kineticTest (f : SchwartzMap Space ℂ) : SchwartzMap Space ℂ :=
  -(1 / 2 : ℂ) • ∑ a : Fin 3,
    ∂_{EuclideanSpace.single a (1 : ℝ)} (∂_{EuclideanSpace.single a (1 : ℝ)} f)

/-- The positive-sign Coulomb multiplier as an L² test output. -/
def potentialTest (Z : ℝ) (f : SchwartzMap Space ℂ) : CoulombHilbert :=
  (coulombPotential_memLp Z f).toLp (fun x => (Z / ‖x‖ : ℝ) • f x)

/-- The constructed action is exactly kinetic energy minus the Coulomb multiplier. -/
theorem coulombTestAction_decompose (Z : ℝ) (f : SchwartzMap Space ℂ) :
    coulombTestAction Z f = schwartzEmbedding (kineticTest f) - potentialTest Z f := by
  apply Lp.ext
  filter_upwards [coulombTestAction_ae Z f, (kineticTest f).coeFn_toLp 2 volume,
    (coulombPotential_memLp Z f).coeFn_toLp,
    Lp.coeFn_sub (schwartzEmbedding (kineticTest f)) (potentialTest Z f)]
    with x ha hk hv hs
  rw [ha, hs, Pi.sub_apply]
  change coulombAction Z f x =
    ((kineticTest f).toLp 2 volume : Space → ℂ) x -
      ((coulombPotential_memLp Z f).toLp _ : Space → ℂ) x
  rw [hk, hv]
  simp only [coulombAction, kineticTest, second_lineDeriv_eq, SchwartzMap.smul_apply,
    SchwartzMap.sum_apply, smul_eq_mul]

/-- The free kinetic action is symmetric on the embedded Schwartz domain. -/
theorem kineticTest_symmetric (f g : SchwartzMap Space ℂ) :
    ⟪schwartzEmbedding (kineticTest f), schwartzEmbedding g⟫_ℂ =
      ⟪schwartzEmbedding f, schwartzEmbedding (kineticTest g)⟫_ℂ := by
  simp only [kineticTest, map_smul, map_sum, inner_smul_left, inner_smul_right,
    sum_inner, inner_sum]
  have hc : (starRingEnd ℂ) (-(1 / 2 : ℂ)) = -(1 / 2 : ℂ) := by
    rw [show -(1 / 2 : ℂ) = ((-(1 / 2 : ℝ) : ℝ) : ℂ) by push_cast; rfl]
    exact Complex.conj_ofReal _
  rw [hc]
  congr 1
  apply Finset.sum_congr rfl
  intro a _
  change inner ℂ
      ((∂_{EuclideanSpace.single a (1 : ℝ)}
        (∂_{EuclideanSpace.single a (1 : ℝ)} f) : SchwartzMap Space ℂ).toLp 2 volume)
      (g.toLp 2 volume) =
    inner ℂ (f.toLp 2 volume)
      ((∂_{EuclideanSpace.single a (1 : ℝ)}
        (∂_{EuclideanSpace.single a (1 : ℝ)} g) : SchwartzMap Space ℂ).toLp 2 volume)
  simp only [SchwartzMap.inner_toL2_toL2_eq, RCLike.inner_apply']
  exact schwartz_second_green f g _

/-- Real multiplication is symmetric on the Coulomb test domain. -/
theorem potentialTest_symmetric (Z : ℝ) (f g : SchwartzMap Space ℂ) :
    ⟪potentialTest Z f, schwartzEmbedding g⟫_ℂ =
      ⟪schwartzEmbedding f, potentialTest Z g⟫_ℂ := by
  rw [L2.inner_def, L2.inner_def]
  apply integral_congr_ae
  filter_upwards [(coulombPotential_memLp Z f).coeFn_toLp,
    (coulombPotential_memLp Z g).coeFn_toLp,
    f.coeFn_toLp 2 volume, g.coeFn_toLp 2 volume] with x hf hg hfe hge
  change inner ℂ (((coulombPotential_memLp Z f).toLp _ : Space → ℂ) x)
      ((g.toLp 2 volume : Space → ℂ) x) =
    inner ℂ ((f.toLp 2 volume : Space → ℂ) x)
      (((coulombPotential_memLp Z g).toLp _ : Space → ℂ) x)
  rw [hf, hg, hfe, hge]
  simp only [Complex.real_smul, RCLike.inner_apply', map_mul, Complex.conj_ofReal]
  ring

/-- The full fixed Coulomb action is symmetric on Schwartz test inputs. -/
theorem coulombTestAction_symmetric (Z : ℝ) (f g : SchwartzMap Space ℂ) :
    ⟪coulombTestAction Z f, schwartzEmbedding g⟫_ℂ =
      ⟪schwartzEmbedding f, coulombTestAction Z g⟫_ℂ := by
  rw [coulombTestAction_decompose, coulombTestAction_decompose, inner_sub_left,
    inner_sub_right, kineticTest_symmetric, potentialTest_symmetric]

/-- The constructed densely defined restriction is a symmetric unbounded operator. -/
theorem coulombSchwartzOperator_isSymmetric (Z : ℝ) :
    (coulombSchwartzOperator Z).IsSymmetric := by
  intro x y
  obtain ⟨f, rfl⟩ := schwartzDomainEquiv.surjective x
  obtain ⟨g, rfl⟩ := schwartzDomainEquiv.surjective y
  rw [coulombSchwartzOperator_apply, coulombSchwartzOperator_apply]
  exact coulombTestAction_symmetric Z f g

#check coulombSchwartzOperator_isSymmetric
example : (coulombSchwartzOperator 1).IsSymmetric :=
  coulombSchwartzOperator_isSymmetric 1
assert_pure_kernel coulombTestAction_decompose
assert_pure_kernel kineticTest_symmetric
assert_pure_kernel potentialTest_symmetric
assert_pure_kernel coulombTestAction_symmetric
assert_pure_kernel coulombSchwartzOperator_isSymmetric
end PhysProof.HydrogenForm
