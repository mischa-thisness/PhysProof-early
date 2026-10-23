import PhysProof.Algebra.LieGroup.OctonionAutomorphism
import Mathlib.Analysis.Normed.Module.FiniteDimension

/-!
# Norm preservation and compactness of real octonion automorphisms

Every octonion satisfies a quadratic identity whose coefficients are its real
part and squared norm. An algebra automorphism fixes real scalar octonions.
For a nonscalar octonion, independence from the unit makes the quadratic
coefficients unique, so every automorphism preserves both quantities.

The quadratic norm bounds the operator and its inverse in the ambient product
norm. Product preservation is closed; the closed inverse-graph embedding of
units into pairs of endomorphisms then proves compactness.

These results concern the concrete octonion automorphism group. They assume no
compactness, connectedness or simplicity axiom for G₂. Connectedness and
simplicity remain separate construction obligations.
-/

noncomputable section

open scoped Quaternion

namespace PhysProof.Octonion

/-- The intrinsic quadratic equation of every real octonion. -/
theorem quadratic_identity (x : Space) :
    mul x x = (2 * x.1.re) • x - normSq x • one := by
  ext <;> simp [mul, normSq, one, Quaternion.normSq_def'] <;> ring

/-- A nonscalar octonion and the unit have unique real linear coefficients. -/
theorem scalar_coefficients_zero (x : Space) (hx : ¬ ∃ r : ℝ, x = r • one)
    (a b : ℝ) (h : a • x = b • one) : a = 0 ∧ b = 0 := by
  have ha : a = 0 := by
    by_contra hn
    apply hx
    refine ⟨a⁻¹ * b, ?_⟩
    have hh := congrArg (fun y : Space => a⁻¹ • y) h
    simpa [smul_smul, hn] using hh
  refine ⟨ha, ?_⟩
  have hb := congrArg (fun y : Space => y.1.re) h
  simpa [ha, one] using hb.symm

/-- Real part and squared norm are determined by the algebra structure. -/
theorem equiv_re_normSq (g : Aut) (x : Space) :
    (equiv g x).1.re = x.1.re ∧ normSq (equiv g x) = normSq x := by
  by_cases hx : ∃ r : ℝ, x = r • one
  · obtain ⟨r, rfl⟩ := hx
    simp
  · have hy : ¬ ∃ r : ℝ, equiv g x = r • one := by
      rintro ⟨r, hr⟩
      apply hx
      refine ⟨r, (equiv g).injective ?_⟩
      simpa using hr
    have h : (2 * (equiv g x).1.re) • equiv g x - normSq (equiv g x) • one =
        (2 * x.1.re) • equiv g x - normSq x • one := by
      rw [← quadratic_identity, ← equiv_mul, quadratic_identity]
      simp
    have hc : (2 * (equiv g x).1.re - 2 * x.1.re) • equiv g x =
        (normSq (equiv g x) - normSq x) • one := by
      rw [sub_smul, sub_smul]
      calc
        _ = ((2 * (equiv g x).1.re) • equiv g x - normSq (equiv g x) • one) -
            ((2 * x.1.re) • equiv g x - normSq x • one) +
            (normSq (equiv g x) • one - normSq x • one) := by abel
        _ = _ := by rw [h]; abel
    obtain ⟨ha, hb⟩ := scalar_coefficients_zero (equiv g x) hy _ _ hc
    constructor <;> linarith

@[simp] theorem equiv_re (g : Aut) (x : Space) : (equiv g x).1.re = x.1.re :=
  (equiv_re_normSq g x).1

@[simp] theorem equiv_normSq (g : Aut) (x : Space) : normSq (equiv g x) = normSq x :=
  (equiv_re_normSq g x).2

/-- The ambient product carries the maximum norm. Its comparison with the
octonion quadratic norm gives a uniform bound for every automorphism. -/
theorem equiv_norm_le (g : Aut) (x : Space) : ‖equiv g x‖ ≤ 2 * ‖x‖ := by
  have h := equiv_normSq g x
  simp only [normSq, Quaternion.normSq_eq_norm_mul_self] at h
  have h1 := mul_self_le_mul_self (norm_nonneg x.1) (norm_fst_le x)
  have h2 := mul_self_le_mul_self (norm_nonneg x.2) (norm_snd_le x)
  rw [norm_prod_le_iff]
  constructor <;> nlinarith [norm_nonneg x, norm_nonneg (equiv g x).1,
    norm_nonneg (equiv g x).2, sq_nonneg ‖(equiv g x).1‖,
    sq_nonneg ‖(equiv g x).2‖]

theorem aut_opNorm_le (g : Aut) : ‖(g.val : Space →L[ℝ] Space)‖ ≤ 2 :=
  ContinuousLinearMap.opNorm_le_bound _ (by norm_num) (equiv_norm_le g)

/-- The explicitly defined octonion multiplication is continuous. -/
theorem continuous_mul : Continuous (fun p : Space × Space => mul p.1 p.2) := by
  unfold mul
  fun_prop

/-- Product preservation is closed in the topology on invertible endomorphisms. -/
theorem isClosed_automorphismSubgroup :
    IsClosed (automorphismSubgroup : Set (Space →L[ℝ] Space)ˣ) := by
  change IsClosed {u : (Space →L[ℝ] Space)ˣ | ∀ x y,
    (u : Space →L[ℝ] Space) (mul x y) =
      mul ((u : Space →L[ℝ] Space) x) ((u : Space →L[ℝ] Space) y)}
  simp only [Set.setOf_forall]
  refine isClosed_iInter fun x => isClosed_iInter fun y => ?_
  exact isClosed_eq (Units.continuous_val.clm_apply continuous_const)
    (continuous_mul.comp ((Units.continuous_val.clm_apply continuous_const).prodMk
      (Units.continuous_val.clm_apply continuous_const)))

/-- Both an automorphism and its inverse lie in one fixed operator ball.
The inverse-graph embedding of units turns this into compactness. -/
theorem isCompact_automorphismSubgroup :
    IsCompact (automorphismSubgroup : Set (Space →L[ℝ] Space)ˣ) := by
  let B : Set (Space →L[ℝ] Space) := Metric.closedBall 0 2
  have hB : IsCompact B := isCompact_closedBall _ _
  have hK : IsCompact (B ×ˢ (MulOpposite.op '' B)) :=
    hB.prod (hB.image MulOpposite.continuous_op)
  have hp := Units.isClosedEmbedding_embedProduct.isCompact_preimage hK
  refine hp.of_isClosed_subset isClosed_automorphismSubgroup ?_
  intro u hu
  change (u.val, MulOpposite.op u.inv) ∈ B ×ˢ (MulOpposite.op '' B)
  constructor
  · simpa [B, Metric.mem_closedBall, dist_zero_right] using aut_opNorm_le ⟨u, hu⟩
  · refine ⟨u.inv, ?_, rfl⟩
    simpa [B, Metric.mem_closedBall, dist_zero_right] using
      aut_opNorm_le ((⟨u, hu⟩ : Aut)⁻¹)

/-- Compactness of the concrete octonion automorphism group, without any
classification, connectedness or simplicity assumption. -/
instance instCompactSpaceAut : CompactSpace Aut :=
  isCompact_iff_compactSpace.mp isCompact_automorphismSubgroup

#check quadratic_identity
#check equiv_normSq
#check instCompactSpaceAut

example (x : Space) : normSq (equiv cycleAut x) = normSq x := equiv_normSq cycleAut x
example (x : Space) : normSq (equiv halfTurnAut x) = normSq x := equiv_normSq halfTurnAut x

end PhysProof.Octonion

assert_pure_kernel PhysProof.Octonion.quadratic_identity
assert_pure_kernel PhysProof.Octonion.scalar_coefficients_zero
assert_pure_kernel PhysProof.Octonion.equiv_re_normSq
assert_pure_kernel PhysProof.Octonion.equiv_normSq
assert_pure_kernel PhysProof.Octonion.aut_opNorm_le
assert_pure_kernel PhysProof.Octonion.isClosed_automorphismSubgroup
assert_pure_kernel PhysProof.Octonion.instCompactSpaceAut
#print axioms PhysProof.Octonion.equiv_normSq
#print axioms PhysProof.Octonion.instCompactSpaceAut
