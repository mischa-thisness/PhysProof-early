import PhysProof.Foundations.ComputableAnalysis.NeuralApproximation
import Mathlib.Topology.ContinuousMap.StoneWeierstrass

set_option autoImplicit false

/-!
# s919 axiom sweep (analysis-debt): `multivariate_continuous_to_shallow_relu_uat_axiom` is provable

Route (no measure theory, no Hahn–Banach): trigonometric ridge functions.

1. On a compact `K ⊂ ℝⁿ`, the linear span of the ridge cosines `x ↦ cos (w·x + c)` is a
   subalgebra (`cos a · cos b = ½ cos (a+b) + ½ cos (a−b)`; `cos (0·x + 0) = 1`) that
   separates points, so it is uniformly dense in `C(K, ℝ)` (Stone–Weierstrass, Mathlib).
2. Each ridge cosine is a continuous function of the scalar `w·x`, which ranges over a
   compact interval; the project's proved scalar UAT
   (`universal_approximation_scalar_unconditional`) approximates it by a 1-input ReLU net,
   and composing the first layer with `x ↦ w·x` gives an `n`-input ReLU net.
3. Shallow ReLU nets on `K` are closed under sums (concatenate hidden layers), scalar
   multiples, constants and uniform limits.
-/

namespace S919UAT

open PhysProof

variable {n : ℕ}

/-- The shallow ReLU network of the axiom's statement. -/
noncomputable def netEval {m : ℕ} (W₁ : Matrix (Fin m) (Fin n) ℝ) (b₁ : Fin m → ℝ)
    (w₂ : Fin m → ℝ) (b₂ : ℝ) (x : Fin n → ℝ) : ℝ :=
  (∑ j : Fin m, w₂ j * relu (∑ l : Fin n, W₁ j l * x l + b₁ j)) + b₂

/-- `g` is uniformly approximable on `K` by shallow ReLU nets. -/
def Approx (K : Set (Fin n → ℝ)) (g : (Fin n → ℝ) → ℝ) : Prop :=
  ∀ ε : ℝ, 0 < ε → ∃ (m : ℕ) (W₁ : Matrix (Fin m) (Fin n) ℝ) (b₁ : Fin m → ℝ)
    (w₂ : Fin m → ℝ) (b₂ : ℝ), ∀ x ∈ K, |netEval W₁ b₁ w₂ b₂ x - g x| ≤ ε

theorem approx_const (K : Set (Fin n → ℝ)) (c : ℝ) : Approx K (fun _ => c) := by
  intro ε hε
  refine ⟨0, 0, 0, 0, c, fun x _ => ?_⟩
  simp [netEval, hε.le]

theorem approx_add {K : Set (Fin n → ℝ)} {g h : (Fin n → ℝ) → ℝ} (hg : Approx K g)
    (hh : Approx K h) : Approx K (fun x => g x + h x) := by
  intro ε hε
  obtain ⟨m₁, W₁, b₁, w₁, c₁, h₁⟩ := hg (ε / 2) (by linarith)
  obtain ⟨m₂, W₂, b₂, w₂, c₂, h₂⟩ := hh (ε / 2) (by linarith)
  refine ⟨m₁ + m₂, fun j l => Fin.addCases (fun j => W₁ j l) (fun j => W₂ j l) j,
    fun j => Fin.addCases b₁ b₂ j, fun j => Fin.addCases w₁ w₂ j, c₁ + c₂, ?_⟩
  intro x hx
  have e : netEval (fun j l => Fin.addCases (fun j => W₁ j l) (fun j => W₂ j l) j)
      (fun j => Fin.addCases b₁ b₂ j) (fun j => Fin.addCases w₁ w₂ j) (c₁ + c₂) x
      = netEval W₁ b₁ w₁ c₁ x + netEval W₂ b₂ w₂ c₂ x := by
    simp only [netEval, Fin.sum_univ_add, Fin.addCases_left, Fin.addCases_right]
    ring
  rw [e]
  have := h₁ x hx
  have := h₂ x hx
  calc |netEval W₁ b₁ w₁ c₁ x + netEval W₂ b₂ w₂ c₂ x - (g x + h x)|
      = |(netEval W₁ b₁ w₁ c₁ x - g x) + (netEval W₂ b₂ w₂ c₂ x - h x)| := by ring_nf
    _ ≤ |netEval W₁ b₁ w₁ c₁ x - g x| + |netEval W₂ b₂ w₂ c₂ x - h x| := abs_add_le _ _
    _ ≤ ε := by linarith

theorem approx_smul {K : Set (Fin n → ℝ)} {g : (Fin n → ℝ) → ℝ} (c : ℝ) (hg : Approx K g) :
    Approx K (fun x => c * g x) := by
  intro ε hε
  have hpos : 0 < |c| + 1 := by positivity
  obtain ⟨m, W₁, b₁, w₂, b₂, h⟩ := hg (ε / (|c| + 1)) (div_pos hε hpos)
  refine ⟨m, W₁, b₁, fun j => c * w₂ j, c * b₂, fun x hx => ?_⟩
  have e : netEval W₁ b₁ (fun j => c * w₂ j) (c * b₂) x = c * netEval W₁ b₁ w₂ b₂ x := by
    simp only [netEval, mul_add, Finset.mul_sum, mul_assoc]
  rw [e, ← mul_sub, abs_mul]
  have h1 := h x hx
  have h2 : |c| * |netEval W₁ b₁ w₂ b₂ x - g x| ≤ |c| * (ε / (|c| + 1)) :=
    mul_le_mul_of_nonneg_left h1 (abs_nonneg c)
  have h3 : |c| * (ε / (|c| + 1)) ≤ ε := by
    rw [mul_div_assoc', div_le_iff₀ hpos]
    nlinarith [abs_nonneg c]
  linarith

theorem approx_of_near {K : Set (Fin n → ℝ)} {g : (Fin n → ℝ) → ℝ}
    (h : ∀ δ : ℝ, 0 < δ → ∃ g', Approx K g' ∧ ∀ x ∈ K, |g' x - g x| ≤ δ) : Approx K g := by
  intro ε hε
  obtain ⟨g', hg', hclose⟩ := h (ε / 2) (by linarith)
  obtain ⟨m, W₁, b₁, w₂, b₂, hn⟩ := hg' (ε / 2) (by linarith)
  refine ⟨m, W₁, b₁, w₂, b₂, fun x hx => ?_⟩
  have := hn x hx
  have := hclose x hx
  calc |netEval W₁ b₁ w₂ b₂ x - g x|
      = |(netEval W₁ b₁ w₂ b₂ x - g' x) + (g' x - g x)| := by ring_nf
    _ ≤ |netEval W₁ b₁ w₂ b₂ x - g' x| + |g' x - g x| := abs_add_le _ _
    _ ≤ ε := by linarith

/-- Ridge functions of a continuous scalar profile are approximable (scalar UAT, lifted). -/
theorem approx_ridge {K : Set (Fin n → ℝ)} (hK : IsCompact K) (φ : ℝ → ℝ) (hφ : Continuous φ)
    (w : Fin n → ℝ) : Approx K (fun x => φ (∑ l, w l * x l)) := by
  intro ε hε
  have hcont : Continuous (fun x : Fin n → ℝ => ∑ l, w l * x l) := by fun_prop
  obtain ⟨R, hR⟩ : ∃ R : ℝ, ∀ x ∈ K, |∑ l, w l * x l| ≤ R := by
    obtain ⟨R, hR⟩ := (hK.image hcont).isBounded.subset_closedBall 0
    exact ⟨R, fun x hx => by
      have := hR ⟨x, hx, rfl⟩
      simpa [Metric.mem_closedBall, Real.dist_eq] using this⟩
  have hab : -(|R| + 1) < |R| + 1 := by
    have := abs_nonneg R; linarith
  obtain ⟨m, W₁, b₁, W₂, b₂, happ⟩ :=
    universal_approximation_scalar_unconditional hab φ hφ.continuousOn ε hε
  refine ⟨m, fun j l => W₁ j 0 * w l, b₁, fun j => W₂ 0 j, b₂ 0, fun x hx => ?_⟩
  set t := ∑ l, w l * x l with ht
  have htmem : t ∈ Set.Icc (-(|R| + 1)) (|R| + 1) := by
    have h1 := hR x hx
    have h2 := le_abs_self R
    constructor
    · have := neg_abs_le t; rw [← ht] at h1; linarith
    · have := le_abs_self t; rw [← ht] at h1; linarith
  have h := happ t htmem
  have e : netEval (fun j l => W₁ j 0 * w l) b₁ (fun j => W₂ 0 j) (b₂ 0) x
      = reluMLP W₁ b₁ W₂ b₂ (fun _ => t) 0 := by
    simp only [netEval, reluMLP, Fin.sum_univ_one]
    congr 1
    refine Finset.sum_congr rfl fun j _ => ?_
    congr 2
    rw [ht, Finset.mul_sum]
    refine congrArg (· + b₁ j) (Finset.sum_congr rfl fun l _ => ?_)
    ring
  rw [e]
  exact h

/-! ### Stone–Weierstrass on `K` with ridge cosines -/

section SW

variable (K : Set (Fin n → ℝ))

/-- The ridge cosine `x ↦ cos (w·x + c)` on `K`. -/
noncomputable def cosRidge (p : (Fin n → ℝ) × ℝ) : C(K, ℝ) :=
  ⟨fun x => Real.cos (∑ l, p.1 l * (x : Fin n → ℝ) l + p.2),
    Real.continuous_cos.comp ((continuous_finset_sum _ fun l _ =>
      continuous_const.mul ((continuous_apply l).comp continuous_subtype_val)).add
        continuous_const)⟩

theorem cosRidge_apply (p : (Fin n → ℝ) × ℝ) (x : K) :
    cosRidge K p x = Real.cos (∑ l, p.1 l * (x : Fin n → ℝ) l + p.2) := rfl

theorem cosRidge_mul (p q : (Fin n → ℝ) × ℝ) :
    cosRidge K p * cosRidge K q
      = (1 / 2 : ℝ) • cosRidge K (p.1 + q.1, p.2 + q.2)
        + (1 / 2 : ℝ) • cosRidge K (p.1 - q.1, p.2 - q.2) := by
  ext x
  have key : ∀ a b : ℝ, Real.cos a * Real.cos b
      = 1 / 2 * Real.cos (a + b) + 1 / 2 * Real.cos (a - b) := by
    intro a b; rw [Real.cos_add, Real.cos_sub]; ring
  have hs : ∑ l, (p.1 + q.1) l * (x : Fin n → ℝ) l + (p.2 + q.2)
      = (∑ l, p.1 l * (x : Fin n → ℝ) l + p.2) + (∑ l, q.1 l * (x : Fin n → ℝ) l + q.2) := by
    simp only [Pi.add_apply, add_mul, Finset.sum_add_distrib]; ring
  have hd : ∑ l, (p.1 - q.1) l * (x : Fin n → ℝ) l + (p.2 - q.2)
      = (∑ l, p.1 l * (x : Fin n → ℝ) l + p.2) - (∑ l, q.1 l * (x : Fin n → ℝ) l + q.2) := by
    simp only [Pi.sub_apply, sub_mul, Finset.sum_sub_distrib]; ring
  show Real.cos (∑ l, p.1 l * (x : Fin n → ℝ) l + p.2)
      * Real.cos (∑ l, q.1 l * (x : Fin n → ℝ) l + q.2)
    = (1 / 2 : ℝ) * Real.cos (∑ l, (p.1 + q.1) l * (x : Fin n → ℝ) l + (p.2 + q.2))
      + (1 / 2 : ℝ) * Real.cos (∑ l, (p.1 - q.1) l * (x : Fin n → ℝ) l + (p.2 - q.2))
  rw [hs, hd, key]

/-- The span of the ridge cosines. -/
noncomputable def ridgeSpan : Submodule ℝ C(K, ℝ) :=
  Submodule.span ℝ (Set.range (cosRidge K))

theorem one_mem_ridgeSpan : (1 : C(K, ℝ)) ∈ ridgeSpan K := by
  have : cosRidge K (0, 0) = 1 := by
    ext x; simp [cosRidge_apply]
  rw [← this]
  exact Submodule.subset_span ⟨_, rfl⟩

theorem mul_mem_ridgeSpan (f g : C(K, ℝ)) (hf : f ∈ ridgeSpan K) (hg : g ∈ ridgeSpan K) :
    f * g ∈ ridgeSpan K := by
  have hmul : f * g ∈ ridgeSpan K * ridgeSpan K := Submodule.mul_mem_mul hf hg
  rw [ridgeSpan, Submodule.span_mul_span] at hmul
  refine (Submodule.span_le.mpr ?_) hmul
  rintro z ⟨u, ⟨p, rfl⟩, v, ⟨q, rfl⟩, rfl⟩
  show cosRidge K p * cosRidge K q ∈ ridgeSpan K
  rw [cosRidge_mul]
  exact Submodule.add_mem _
    (Submodule.smul_mem _ _ (Submodule.subset_span ⟨_, rfl⟩))
    (Submodule.smul_mem _ _ (Submodule.subset_span ⟨_, rfl⟩))

/-- The ridge-cosine subalgebra. -/
noncomputable def ridgeAlg : Subalgebra ℝ C(K, ℝ) :=
  (ridgeSpan K).toSubalgebra (one_mem_ridgeSpan K) (mul_mem_ridgeSpan K)

theorem ridgeAlg_separatesPoints : (ridgeAlg K).SeparatesPoints := by
  intro x y hxy
  have hne : (x : Fin n → ℝ) ≠ y := fun h => hxy (Subtype.ext h)
  obtain ⟨i, hi⟩ := Function.ne_iff.mp hne
  set d := (x : Fin n → ℝ) i - (y : Fin n → ℝ) i with hd
  have hd0 : d ≠ 0 := sub_ne_zero.mpr hi
  set p : (Fin n → ℝ) × ℝ := (Pi.single i (1 / d), Real.pi / 2 - (y : Fin n → ℝ) i / d)
  refine ⟨cosRidge K p, ⟨cosRidge K p, Submodule.subset_span ⟨p, rfl⟩, rfl⟩, ?_⟩
  have hsum : ∀ z : K, ∑ l, p.1 l * (z : Fin n → ℝ) l = (1 / d) * (z : Fin n → ℝ) i := by
    intro z
    simp only [p, Pi.single_apply]
    rw [Finset.sum_eq_single i]
    · simp
    · intro b _ hb; simp [hb]
    · simp
  show cosRidge K p x ≠ cosRidge K p y
  rw [cosRidge_apply, cosRidge_apply, hsum, hsum]
  have hx : 1 / d * (x : Fin n → ℝ) i + p.2 = 1 + Real.pi / 2 := by
    simp only [p]
    field_simp
    rw [hd]
    ring
  have hy : 1 / d * (y : Fin n → ℝ) i + p.2 = Real.pi / 2 := by
    simp only [p]
    field_simp
    ring
  rw [hx, hy, Real.cos_pi_div_two, Real.cos_add_pi_div_two]
  have : 0 < Real.sin 1 := Real.sin_pos_of_pos_of_lt_pi one_pos
    (lt_trans (by norm_num) Real.pi_gt_three)
  linarith

/-- Every element of the ridge span is approximable (on `K`). -/
theorem approx_of_mem_ridgeSpan (hK : IsCompact K) (g : C(K, ℝ)) (hg : g ∈ ridgeSpan K) :
    ∃ G : (Fin n → ℝ) → ℝ, Approx K G ∧ ∀ x : K, G x = g x := by
  induction hg using Submodule.span_induction with
  | mem g hg =>
    obtain ⟨p, rfl⟩ := hg
    refine ⟨fun x => Real.cos (∑ l, p.1 l * x l + p.2), ?_, fun x => rfl⟩
    exact approx_ridge hK (fun t => Real.cos (t + p.2)) (by fun_prop) p.1
  | zero =>
    exact ⟨fun _ => 0, approx_const K 0, fun x => rfl⟩
  | add f g _ _ hf hg =>
    obtain ⟨F, hF, hFe⟩ := hf
    obtain ⟨G, hG, hGe⟩ := hg
    exact ⟨fun x => F x + G x, approx_add hF hG, fun x => by simp [hFe, hGe]⟩
  | smul c g _ hg =>
    obtain ⟨G, hG, hGe⟩ := hg
    exact ⟨fun x => c * G x, approx_smul c hG, fun x => by simp [hGe]⟩

end SW

/-- **The axiom's statement, proved.** -/
theorem multivariate_continuous_to_shallow_relu_uat_proved
    (n : ℕ) (f : (Fin n → ℝ) → ℝ) (_hf : Continuous f)
    (K : Set (Fin n → ℝ)) (_hK : IsCompact K)
    (ε : ℝ) (_hε : 0 < ε) :
    ∃ (m : ℕ) (W₁ : Matrix (Fin m) (Fin n) ℝ) (b₁ : Fin m → ℝ)
      (w₂ : Fin m → ℝ) (b₂ : ℝ),
      ∀ x ∈ K,
        |(∑ j : Fin m, w₂ j * relu (∑ l : Fin n, W₁ j l * x l + b₁ j))
          + b₂ - f x| ≤ ε := by
  haveI : CompactSpace K := isCompact_iff_compactSpace.mp _hK
  have hA : Approx K f := by
    apply approx_of_near
    intro δ hδ
    obtain ⟨g, hg⟩ := ContinuousMap.exists_mem_subalgebra_near_continuous_of_separatesPoints
      (ridgeAlg K) (ridgeAlg_separatesPoints K) (fun x : K => f x) (by fun_prop) δ hδ
    obtain ⟨G, hG, hGe⟩ := approx_of_mem_ridgeSpan K _hK g g.2
    refine ⟨G, hG, fun x hx => ?_⟩
    have := hg ⟨x, hx⟩
    rw [Real.norm_eq_abs] at this
    rw [hGe ⟨x, hx⟩]
    exact this.le
  exact hA ε _hε

end S919UAT

/-- Exact-statement tie. -/
theorem s919_multivariate_uat_exact :
    type_of% @PhysProof.multivariate_continuous_to_shallow_relu_uat_axiom :=
  @S919UAT.multivariate_continuous_to_shallow_relu_uat_proved

#print axioms S919UAT.multivariate_continuous_to_shallow_relu_uat_proved
#print axioms s919_multivariate_uat_exact
#print axioms PhysProof.universal_approximation_scalar_unconditional

/-! ### Independent verifier checks (s919 analysis-debt-verify) -/

/- Verbatim copy of the axiom's statement (copied from
NeuralApproximation.lean:694-702), stated inside `namespace PhysProof`
so `relu` resolves exactly as in the source. -/
namespace PhysProof
def S919VerbatimUAT : Prop :=
  ∀ (n : ℕ) (f : (Fin n → ℝ) → ℝ) (_hf : Continuous f)
    (K : Set (Fin n → ℝ)) (_hK : IsCompact K)
    (ε : ℝ) (_hε : 0 < ε),
    ∃ (m : ℕ) (W₁ : Matrix (Fin m) (Fin n) ℝ) (b₁ : Fin m → ℝ)
      (w₂ : Fin m → ℝ) (b₂ : ℝ),
      ∀ x ∈ K,
        |(∑ j : Fin m, w₂ j * relu (∑ l : Fin n, W₁ j l * x l + b₁ j))
          + b₂ - f x| ≤ ε
end PhysProof

/-- The verbatim copy is checked against the original axiom (both directions by defeq). -/
example : PhysProof.S919VerbatimUAT := @PhysProof.multivariate_continuous_to_shallow_relu_uat_axiom
example : PhysProof.S919VerbatimUAT = type_of% @PhysProof.multivariate_continuous_to_shallow_relu_uat_axiom := rfl

/-- The scout's theorem proves the verbatim copy. -/
theorem s919v_verbatim_proved : PhysProof.S919VerbatimUAT :=
  @S919UAT.multivariate_continuous_to_shallow_relu_uat_proved

/-- Fully-applied exact tie with the axiom's own binder names. -/
theorem s919v_exact_applied
    (n : ℕ) (f : (Fin n → ℝ) → ℝ) (hf : Continuous f)
    (K : Set (Fin n → ℝ)) (hK : IsCompact K) (ε : ℝ) (hε : 0 < ε) :
    type_of% (PhysProof.multivariate_continuous_to_shallow_relu_uat_axiom n f hf K hK ε hε) :=
  S919UAT.multivariate_continuous_to_shallow_relu_uat_proved n f hf K hK ε hε

/-- Non-degeneracy sanity: the statement is not vacuous — a nonempty compact
K, nonzero n, continuous nonlinear f instantiate it. -/
example : ∃ (m : ℕ) (W₁ : Matrix (Fin m) (Fin 2) ℝ) (b₁ : Fin m → ℝ)
      (w₂ : Fin m → ℝ) (b₂ : ℝ),
      ∀ x ∈ Metric.closedBall (0 : Fin 2 → ℝ) 1,
        |(∑ j : Fin m, w₂ j * PhysProof.relu (∑ l : Fin 2, W₁ j l * x l + b₁ j))
          + b₂ - (x 0 * x 1)| ≤ 1/1000 :=
  S919UAT.multivariate_continuous_to_shallow_relu_uat_proved 2 (fun x => x 0 * x 1)
    (by fun_prop) _ (isCompact_closedBall _ _) _ (by norm_num)

#print axioms s919v_verbatim_proved
#print axioms s919v_exact_applied
#print axioms S919UAT.approx_ridge
#print axioms S919UAT.ridgeAlg_separatesPoints
