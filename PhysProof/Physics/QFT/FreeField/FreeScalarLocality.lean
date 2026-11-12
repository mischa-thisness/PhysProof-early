import PhysProof.Physics.QFT.FreeField.PauliJordanCausalSupport
import PhysProof.Physics.QFT.FreeField.ScalarField

/-!
# Constructed free-scalar operator locality

Compose the actual Pauli–Jordan support theorem with the finite-particle CCR
criterion. The statement below reproduces the complete operator-locality
specification, including both `Unit` labels and the finite-particle domain.

With the acyclic extraction of `ScalarMassShell`, `ScalarField.lean` now proves
spacelike locality directly in the pure Lean kernel and retires the former
private locality axiom; this module preserves the public standalone theorem
`freeScalarField_locality_constructed` and the compact-support bump control.
-/

noncomputable section

namespace PhysProof

/-- Smeared free scalar fields commute on the finite-particle domain when their
real Schwartz test functions have spacelike-separated nonzero points. -/
theorem freeScalarField_locality_constructed (m : ℝ) (hm : 0 < m) :
    ∀ (_α _β : Unit) (f g : SchwartzSpace4),
      (∀ (x y : EuclideanSpace ℝ (Fin 4)),
        f.toFun x ≠ 0 → g.toFun y ≠ 0 →
        lorentzInner (WithLp.equiv 2 (Fin 4 → ℝ) x - WithLp.equiv 2 (Fin 4 → ℝ) y)
                     (WithLp.equiv 2 (Fin 4 → ℝ) x - WithLp.equiv 2 (Fin 4 → ℝ) y) > 0) →
      ∀ (x : ScalarFockSpace m hm), x ∈ scalarFPDomain m hm →
        segalFieldFn m hm f (segalFieldFn m hm g x) =
        segalFieldFn m hm g (segalFieldFn m hm f x) := by
  apply (freeScalarField_locality_iff_im_massShell_inner_eq_zero m hm).mpr
  intro f g hsep
  exact PauliJordan.im_massShell_inner_eq_zero_of_spacelike m hm f g hsep

#check freeScalarField_locality_constructed

example (f g : SchwartzSpace4)
    (hsep : ∀ (x y : EuclideanSpace ℝ (Fin 4)),
      f.toFun x ≠ 0 → g.toFun y ≠ 0 →
      lorentzInner (WithLp.equiv 2 (Fin 4 → ℝ) x - WithLp.equiv 2 (Fin 4 → ℝ) y)
                   (WithLp.equiv 2 (Fin 4 → ℝ) x - WithLp.equiv 2 (Fin 4 → ℝ) y) > 0)
    (x : ScalarFockSpace 1 one_pos) (hx : x ∈ scalarFPDomain 1 one_pos) :
    segalFieldFn 1 one_pos f (segalFieldFn 1 one_pos g x) =
      segalFieldFn 1 one_pos g (segalFieldFn 1 one_pos f x) :=
  freeScalarField_locality_constructed 1 one_pos () () f g hsep x hx

/-- Two actual nonzero compact spacetime bumps satisfy the all-pairs separation
premise, and their fields commute on the actual nonzero finite-particle vacuum. -/
theorem freeScalarField_locality_compact_control (m : ℝ) (hm : 0 < m) :
    ∃ f g : SchwartzSpace4,
      HasCompactSupport (f : PauliJordan.Position → ℝ) ∧
      HasCompactSupport (g : PauliJordan.Position → ℝ) ∧
      f 0 = 1 ∧ g (EuclideanSpace.single (1 : Fin 4) (4 : ℝ)) = 1 ∧
      (∀ x y : PauliJordan.Position, f x ≠ 0 → g y ≠ 0 →
        lorentzInner (WithLp.ofLp x - WithLp.ofLp y)
          (WithLp.ofLp x - WithLp.ofLp y) > 0) ∧
      BoseFockSpace.vacuum (OneParticleSpace m hm) ≠ 0 ∧
      segalFieldFn m hm f (segalFieldFn m hm g
        (BoseFockSpace.vacuum (OneParticleSpace m hm))) =
      segalFieldFn m hm g (segalFieldFn m hm f
        (BoseFockSpace.vacuum (OneParticleSpace m hm))) := by
  let c : PauliJordan.Position := EuclideanSpace.single (1 : Fin 4) (4 : ℝ)
  let b : ContDiffBump (0 : PauliJordan.Position) := ⟨1 / 2, 1, by norm_num, by norm_num⟩
  let d : ContDiffBump c := ⟨1 / 2, 1, by norm_num, by norm_num⟩
  let f : SchwartzSpace4 := b.hasCompactSupport.toSchwartzMap b.contDiff
  let g : SchwartzSpace4 := d.hasCompactSupport.toSchwartzMap d.contDiff
  have hf : f 0 = 1 := b.one_of_mem_closedBall (by simp [b, Metric.mem_closedBall])
  have hg : g c = 1 := d.one_of_mem_closedBall (by simp [d, Metric.mem_closedBall])
  have hsep (x y : PauliJordan.Position) (hx : f x ≠ 0) (hy : g y ≠ 0) :
      lorentzInner (WithLp.ofLp x - WithLp.ofLp y)
        (WithLp.ofLp x - WithLp.ofLp y) > 0 := by
    have hdx : ‖x‖ < 1 := by
      have hmem : x ∈ Function.support b := hx
      rw [b.support_eq] at hmem
      simpa [b, Metric.mem_ball, dist_zero_right] using hmem
    have hdy : ‖y - c‖ < 1 := by
      have hmem : y ∈ Function.support d := hy
      rw [d.support_eq] at hmem
      simpa [d, Metric.mem_ball, dist_eq_norm] using hmem
    have hx0 : |x 0| < 1 := by
      simpa [Real.norm_eq_abs] using (PiLp.norm_apply_le x (0 : Fin 4)).trans_lt hdx
    have hx1 : |x 1| < 1 := by
      simpa [Real.norm_eq_abs] using (PiLp.norm_apply_le x (1 : Fin 4)).trans_lt hdx
    have hy0 : |y 0| < 1 := by
      simpa [c, Real.norm_eq_abs] using
        (PiLp.norm_apply_le (y - c) (0 : Fin 4)).trans_lt hdy
    have hy1 : |y 1 - 4| < 1 := by
      simpa [c, Real.norm_eq_abs] using
        (PiLp.norm_apply_le (y - c) (1 : Fin 4)).trans_lt hdy
    have ht : |x 0 - y 0| < 2 := by
      rw [abs_lt]
      constructor <;> linarith [(abs_lt.mp hx0).1, (abs_lt.mp hx0).2,
        (abs_lt.mp hy0).1, (abs_lt.mp hy0).2]
    have ht2 : (x 0 - y 0) ^ 2 < 4 := by
      have hs := (sq_lt_sq₀ (abs_nonneg (x 0 - y 0)) (by norm_num : (0 : ℝ) ≤ 2)).2 ht
      nlinarith only [hs, sq_abs (x 0 - y 0)]
    have hx2 : 4 < (x 1 - y 1) ^ 2 := by
      have hlt : x 1 - y 1 < -2 := by
        linarith [(abs_lt.mp hx1).2, (abs_lt.mp hy1).1]
      nlinarith [sq_nonneg (x 1 - y 1 + 2)]
    change lorentzInner (WithLp.ofLp (x - y)) (WithLp.ofLp (x - y)) > 0
    rw [PauliJordan.lorentzSquare_coordinates]
    change -(x 0 - y 0) ^ 2 + (x 1 - y 1) ^ 2 +
      (x 2 - y 2) ^ 2 + (x 3 - y 3) ^ 2 > 0
    nlinarith [sq_nonneg (x 2 - y 2), sq_nonneg (x 3 - y 3)]
  have hv : BoseFockSpace.vacuum (OneParticleSpace m hm) ≠ 0 := by
    intro hz
    have hn := BoseFockSpace.vacuum_norm (OneParticleSpace m hm)
    rw [hz, norm_zero] at hn
    norm_num at hn
  refine ⟨f, g, b.hasCompactSupport, d.hasCompactSupport, hf, hg, hsep, hv, ?_⟩
  exact freeScalarField_locality_constructed m hm () () f g hsep _
    (BoseFockSpace.vacuum_mem_finiteParticle (OneParticleSpace m hm))

#check freeScalarField_locality_compact_control

assert_pure_kernel freeScalarField_locality_constructed
assert_pure_kernel freeScalarField_locality_compact_control
#print axioms freeScalarField_locality_constructed
#print axioms freeScalarField_locality_compact_control

end PhysProof
