import PhysProof.Physics.QFT.FreeField.TubeDensity.Defs
import PhysProof.Physics.QFT.Axioms.WightmanAxioms

/-! A continuous linear functional on Schwartz tests that kills every test with support in
a small closed ball about a point of `S` kills every compactly supported test with support in `S`. -/

noncomputable section
open MeasureTheory

namespace PhysProof.TubeDensity

abbrev E4 := EuclideanSpace ℝ (Fin 4)

/-- Induction on the finite set of centres. -/
theorem eq_zero_of_local_aux (L : SchwartzSpace4 →L[ℝ] ℝ)
    (S : Set E4) {r : ℝ} (hr : 0 < r)
    (hlocal : ∀ y ∈ S, ∀ f : SchwartzSpace4, tsupport f ⊆ Metric.closedBall y r → L f = 0)
    (t : Finset E4) (ht : ∀ y ∈ t, y ∈ S) :
    ∀ g : SchwartzSpace4, HasCompactSupport (g : E4 → ℝ) →
      tsupport g ⊆ ⋃ y ∈ t, Metric.ball y (r / 2) → L g = 0 := by
  classical
  induction t using Finset.induction_on with
  | empty =>
    intro g _ hsub
    have hempty : tsupport g = ∅ := by simpa using hsub
    have hz : g = 0 := by
      ext x
      by_contra hx
      have : x ∈ tsupport g := subset_tsupport g hx
      rw [hempty] at this
      exact this
    rw [hz, map_zero]
  | insert y t' _ ih =>
    intro g hgc hsub
    have hyS : y ∈ S := ht y (Finset.mem_insert_self _ _)
    have ht' : ∀ z ∈ t', z ∈ S := fun z hz => ht z (Finset.mem_insert_of_mem hz)
    let b : ContDiffBump y := ⟨r / 2, r, by positivity, by linarith⟩
    -- the local piece
    have hbg_smooth : ContDiff ℝ (⊤ : ℕ∞) (fun x => b x * g x) :=
      b.contDiff.mul (g.smooth ⊤)
    have hbg_compact : HasCompactSupport (fun x => b x * g x) :=
      hgc.mul_left
    let bg : SchwartzSpace4 := hbg_compact.toSchwartzMap hbg_smooth
    have hbg_apply : ∀ x, bg x = b x * g x := fun x => rfl
    have hbg_supp : tsupport bg ⊆ Metric.closedBall y r := by
      refine closure_minimal ?_ Metric.isClosed_closedBall
      intro x hx
      have hx' : b x * g x ≠ 0 := by simpa [hbg_apply] using hx
      have hbx : b x ≠ 0 := left_ne_zero_of_mul hx'
      have : x ∈ Function.support b := hbx
      rw [b.support_eq] at this
      exact Metric.ball_subset_closedBall this
    have hlocal_piece : L bg = 0 := hlocal y hyS bg hbg_supp
    -- the remainder
    let rest : SchwartzSpace4 := g - bg
    have hrest_apply : ∀ x, rest x = (1 - b x) * g x := fun x => by
      change g x - bg x = _
      rw [hbg_apply]
      ring
    have hrest_compact : HasCompactSupport (rest : E4 → ℝ) := by
      have h : (rest : E4 → ℝ) = fun x => (1 - b x) * g x := funext hrest_apply
      rw [h]
      exact hgc.mul_left
    have hclosed : IsClosed (tsupport g \ Metric.ball y (r / 2)) :=
      (isClosed_tsupport _).sdiff Metric.isOpen_ball
    have hrest_sub : tsupport rest ⊆ tsupport g \ Metric.ball y (r / 2) := by
      refine closure_minimal ?_ hclosed
      intro x hx
      have hx' : (1 - b x) * g x ≠ 0 := by simpa [hrest_apply] using hx
      refine ⟨subset_tsupport g (right_ne_zero_of_mul hx'), fun hball => ?_⟩
      have hone : b x = 1 := b.one_of_mem_closedBall (Metric.ball_subset_closedBall hball)
      apply hx'
      rw [hone]
      ring
    have hrest_cover : tsupport rest ⊆ ⋃ z ∈ t', Metric.ball z (r / 2) := by
      intro x hx
      obtain ⟨hxg, hxb⟩ := hrest_sub hx
      have := hsub hxg
      simp only [Finset.mem_insert, Set.iUnion_iUnion_eq_or_left, Set.mem_union, Set.mem_iUnion] at this
      rcases this with h | ⟨z, hz, hxz⟩
      · exact absurd h hxb
      · exact Set.mem_iUnion₂.mpr ⟨z, hz, hxz⟩
    have hrest_zero : L rest = 0 := ih ht' rest hrest_compact hrest_cover
    have hsplit : g = bg + rest := by
      ext x
      change g x = bg x + (g x - bg x)
      ring
    rw [hsplit, map_add, hlocal_piece, hrest_zero, add_zero]

theorem eq_zero_of_local (L : SchwartzSpace4 →L[ℝ] ℝ)
    (S : Set (EuclideanSpace ℝ (Fin 4))) {r : ℝ} (hr : 0 < r)
    (hlocal : ∀ y ∈ S, ∀ f : SchwartzSpace4, tsupport f ⊆ Metric.closedBall y r → L f = 0)
    (g : SchwartzSpace4) (hg : HasCompactSupport (g : EuclideanSpace ℝ (Fin 4) → ℝ))
    (hS : tsupport g ⊆ S) : L g = 0 := by
  have hK : IsCompact (tsupport g) := hg
  obtain ⟨t, ht, hcover⟩ := hK.elim_nhds_subcover (fun y => Metric.ball y (r / 2))
    (fun y _ => Metric.ball_mem_nhds y (by positivity))
  exact eq_zero_of_local_aux L S hr hlocal t (fun y hy => hS (ht y hy)) g hg hcover

#print axioms eq_zero_of_local

end PhysProof.TubeDensity
