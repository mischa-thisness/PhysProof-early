import PhysProof.Physics.QFT.FreeField.FreeScalarFiniteTubeCovarianceReduction

/-! Lens-4 read-only probes: the recorded falsifier of decision
`s1026-hasmassgap-causally-complete-disposition`. -/

set_option autoImplicit false
open PhysProof Filter

namespace Lens4F
open FreeScalarCompactLocalMode FreeScalarSeparatedCovarianceNonzero

/-- Reading A of the falsifier, in full generality. If the completions of both families
contain a fixed point (`x₀`, `y₀`), then all-pairs separation is capped at the interval of
that fixed pair, for every n. No geometry is used. -/
theorem separation_capped {O V : ℕ → Set MinkowskiSpace} {x₀ y₀ : MinkowskiSpace}
    (hO : ∀ n, x₀ ∈ causalCompletion (O n)) (hV : ∀ n, y₀ ∈ causalCompletion (V n))
    {d : ℕ → ℝ}
    (hsep : ∀ n, ∀ x ∈ causalCompletion (O n), ∀ y ∈ causalCompletion (V n),
      lorentzInner (x - y) (x - y) ≥ d n ^ 2) (n : ℕ) :
    d n ^ 2 ≤ lorentzInner (x₀ - y₀) (x₀ - y₀) :=
  hsep n x₀ (hO n) y₀ (hV n)

/-- Hence `d n → ∞` is impossible: Reading A can never fire. -/
theorem falsifier_cannot_fire {O V : ℕ → Set MinkowskiSpace} {B₁ B₂ : Set MinkowskiSpace}
    (hB₁ : B₁.Nonempty) (hB₂ : B₂.Nonempty)
    (hO : ∀ n, B₁ ⊆ causalCompletion (O n)) (hV : ∀ n, B₂ ⊆ causalCompletion (V n))
    {d : ℕ → ℝ}
    (hsep : ∀ n, ∀ x ∈ causalCompletion (O n), ∀ y ∈ causalCompletion (V n),
      lorentzInner (x - y) (x - y) ≥ d n ^ 2) :
    ¬ Tendsto d atTop atTop := by
  intro hd
  obtain ⟨x₀, hx₀⟩ := hB₁
  obtain ⟨y₀, hy₀⟩ := hB₂
  set M := lorentzInner (x₀ - y₀) (x₀ - y₀) with hM
  obtain ⟨n, hn⟩ := (hd.eventually_ge_atTop (|M| + 1)).exists
  have hcap := separation_capped (fun n => hO n hx₀) (fun n => hV n hy₀) hsep n
  have h1 : (0 : ℝ) ≤ |M| := abs_nonneg M
  have h2 : M ≤ |M| := le_abs_self M
  nlinarith

/-- The project's own pair, `box` and `separatedBox`: any family whose completions enclose
them has separation at most 24. -/
theorem separation_le_576 {O V : ℕ → Set MinkowskiSpace}
    (hO : ∀ n, box ⊆ causalCompletion (O n)) (hV : ∀ n, separatedBox ⊆ causalCompletion (V n))
    {d : ℕ → ℝ}
    (hsep : ∀ n, ∀ x ∈ causalCompletion (O n), ∀ y ∈ causalCompletion (V n),
      lorentzInner (x - y) (x - y) ≥ d n ^ 2) (n : ℕ) :
    d n ^ 2 ≤ 576 := by
  have hmem : separatedCenter ∈ separatedBox := by
    rw [separatedBox_eq_ball]
    exact Metric.mem_ball_self (by norm_num)
  have h576 := (FreeScalarFiniteTubeCovarianceReduction.causalCompletion_tubeSequence_fixed_pair_576 0).2.2
  have h := separation_capped (fun n => hO n zero_mem_box) (fun n => hV n hmem) hsep n
  rwa [h576] at h

/-! Reading B: only the `V` side encloses a fixed region, and `O n` moves freely. The
geometry then fires at once, with wedges, and nothing is refuted because the falsifier
asks for no lower bound on any covariance. -/

/-- Asymmetric wedge separation (the in-tree lemma is the symmetric case). -/
theorem wedge_pair_sep {a b : ℝ} (ha : 0 ≤ a) (hb : 0 ≤ b) :
    leftWedge (-a) ⊆ causalComplement (rightWedge b) ∧
    ∀ x ∈ causalCompletion (rightWedge b), ∀ y ∈ causalCompletion (leftWedge (-a)),
      lorentzInner (x - y) (x - y) ≥ (a + b) ^ 2 := by
  rw [causalCompletion_rightWedge, causalCompletion_leftWedge]
  refine ⟨?_, ?_⟩
  · intro y hy x hx
    rw [lorentzInner_self_eq]
    simp only [Pi.sub_apply]
    have hx' := abs_lt.mp (show |x 0| < x 1 - b from hx)
    have hy' := abs_lt.mp (show |y 0| < -a - y 1 from hy)
    nlinarith [sq_nonneg (y 2 - x 2), sq_nonneg (y 3 - x 3)]
  · intro x hx y hy
    rw [lorentzInner_self_eq]
    simp only [Pi.sub_apply]
    have hx' := abs_lt.mp (show |x 0| < x 1 - b from hx)
    have hy' := abs_lt.mp (show |y 0| < -a - y 1 from hy)
    nlinarith [sq_nonneg (x 2 - y 2), sq_nonneg (x 3 - y 3)]

/-- Reading B fires: `V n = rightWedge 0` is fixed, `O n = leftWedge (-n)` recedes, and
all-pairs completed separation is at least `n`. (Unbounded wedges for brevity; the
bounded `leftDoubleCone`/`rightDoubleCone` sit inside them by in-tree lemmas.) -/
example (n : ℕ) :
    leftWedge (-(n : ℝ)) ⊆ causalComplement (rightWedge 0) ∧
    ∀ x ∈ causalCompletion (rightWedge 0), ∀ y ∈ causalCompletion (leftWedge (-(n : ℝ))),
      lorentzInner (x - y) (x - y) ≥ ((n : ℝ) + 0) ^ 2 :=
  wedge_pair_sep (Nat.cast_nonneg n) le_rfl

end Lens4F

#print axioms Lens4F.separation_capped
#print axioms Lens4F.falsifier_cannot_fire
#print axioms Lens4F.separation_le_576
#print axioms Lens4F.wedge_pair_sep
