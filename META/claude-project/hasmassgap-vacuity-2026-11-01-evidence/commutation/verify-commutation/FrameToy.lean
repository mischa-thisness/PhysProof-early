import Relations

/-! Read-only review probe, 2026-11-04. Not part of the build.

**Without the group law, the lab form does not imply the all-directions form.** A two-level system with
a true spectral gap, vacuum `e₀`, time translations acting by the phase `e^{it}` on `e₁`. Every other
cover element acts trivially, which `HKTheory` allows because it states no group law. Local algebras
are scalars. The lab premise forces the one spectral coefficient to vanish, the same mechanism as
Fredenhagen's boundary match in miniature. Along a boosted direction the action is the identity, so
the premise fires on a variance-one element. -/

noncomputable section
open Set ComplexConjugate
open scoped ComplexOrder
namespace PhysProof.Commutation.Toy
open FreeScalarLocalityBoundaryMatching FreeScalarLorentzFrameClustering

abbrev G : Type := CStarMatrix (Fin 2) (Fin 2) ℂ

example : CStarAlgebra G := inferInstance

/-- The diagonal phase. -/
def u (θ : ℝ) : Fin 2 → ℂ := ![1, Complex.exp ((θ : ℂ) * Complex.I)]

theorem u_mul_conj (θ : ℝ) (k : Fin 2) : u θ k * conj (u θ k) = 1 := by
  fin_cases k
  · simp [u]
  · simp only [u, Fin.mk_one, Matrix.cons_val_one, Matrix.cons_val_fin_one]
    rw [Complex.mul_conj, Complex.normSq_eq_norm_sq, Complex.norm_exp_ofReal_mul_I]
    simp

theorem conj_mul_u (θ : ℝ) (k : Fin 2) : conj (u θ k) * u θ k = 1 := by
  rw [mul_comm, u_mul_conj]

/-- Conjugation by the diagonal phase, as a star homomorphism of the two by two matrices. -/
def phaseConj (θ : ℝ) : G →⋆ₐ[ℂ] G where
  toFun x := CStarMatrix.ofMatrix (fun i j => u θ i * x i j * conj (u θ j))
  map_one' := by
    apply CStarMatrix.ext
    intro i j
    change u θ i * (1 : G) i j * conj (u θ j) = (1 : G) i j
    by_cases h : i = j
    · subst h
      rw [CStarMatrix.one_apply_eq, mul_one, u_mul_conj]
    · rw [CStarMatrix.one_apply_ne h]; simp
  map_mul' x y := by
    apply CStarMatrix.ext
    intro i j
    change u θ i * (x * y) i j * conj (u θ j) =
      ∑ k, (u θ i * x i k * conj (u θ k)) * (u θ k * y k j * conj (u θ j))
    have hxy : (x * y) i j = ∑ k, x i k * y k j := rfl
    rw [hxy, Finset.mul_sum, Finset.sum_mul]
    refine Finset.sum_congr rfl fun k _ => ?_
    have := conj_mul_u θ k
    linear_combination (-(u θ i * x i k * y k j * conj (u θ j))) * this
  map_zero' := by
    apply CStarMatrix.ext
    intro i j
    change u θ i * (0 : G) i j * conj (u θ j) = 0
    rw [CStarMatrix.zero_apply]; simp
  map_add' x y := by
    apply CStarMatrix.ext
    intro i j
    change u θ i * (x i j + y i j) * conj (u θ j) =
      u θ i * x i j * conj (u θ j) + u θ i * y i j * conj (u θ j)
    ring
  commutes' c := by
    apply CStarMatrix.ext
    intro i j
    have he : (algebraMap ℂ G c) i j = c * (1 : G) i j := by
      rw [Algebra.algebraMap_eq_smul_one]; rfl
    change u θ i * (algebraMap ℂ G c) i j * conj (u θ j) = (algebraMap ℂ G c) i j
    rw [he]
    by_cases h : i = j
    · subst h
      rw [CStarMatrix.one_apply_eq, mul_one]
      have := u_mul_conj θ i
      linear_combination c * this
    · rw [CStarMatrix.one_apply_ne h]; simp
  map_star' x := by
    apply CStarMatrix.ext
    intro i j
    change u θ i * (star x) i j * conj (u θ j) =
      star (u θ j * x j i * conj (u θ i))
    rw [CStarMatrix.star_apply]
    simp only [star_mul', Complex.star_def, Complex.conj_conj]
    ring

@[simp] theorem phaseConj_apply (θ : ℝ) (x : G) (i j : Fin 2) :
    (phaseConj θ x) i j = u θ i * x i j * conj (u θ j) := rfl

/-- The vacuum: the (0,0) entry. -/
def ω : G →L[ℂ] ℂ where
  toFun x := x 0 0
  map_add' _ _ := rfl
  map_smul' _ _ := rfl
  cont := by
    have hb : ∀ x : G, ‖x 0 0‖ ≤ 1 * ‖x‖ := by
      intro x
      rw [one_mul]
      exact CStarMatrix.norm_entry_le_norm
    exact AddMonoidHomClass.continuous_of_bound
      (⟨⟨fun x : G => x 0 0, rfl⟩, fun _ _ => rfl⟩ : G →+ ℂ) 1 hb

theorem ω_apply (x : G) : ω x = x 0 0 := rfl

theorem mul_apply_zero (x y : G) : (x * y) 0 0 = x 0 0 * y 0 0 + x 0 1 * y 1 0 := by
  have h : (x * y) 0 0 = ∑ k, x 0 k * y k 0 := rfl
  rw [h, Fin.sum_univ_two]

/-- The truncated correlation of the two-level vacuum is exactly the spectral coefficient. -/
theorem truncated_eq (a b : G) : ω (a * b) - ω a * ω b = a 0 1 * b 1 0 := by
  simp only [ω_apply, mul_apply_zero]
  ring

theorem ω_positive (x : G) : 0 ≤ (ω (star x * x)).re := by
  rw [ω_apply, mul_apply_zero, CStarMatrix.star_apply, CStarMatrix.star_apply]
  simp only [Complex.add_re, Complex.star_def, ← Complex.normSq_eq_conj_mul_self, Complex.ofReal_re]
  exact add_nonneg (Complex.normSq_nonneg _) (Complex.normSq_nonneg _)

theorem ω_one : ω 1 = 1 := by
  rw [ω_apply]; exact CStarMatrix.one_apply_eq 0

theorem ω_phaseConj (θ : ℝ) (x : G) : ω (phaseConj θ x) = ω x := by
  simp only [ω_apply, phaseConj_apply]
  simp [u]

/-- The time component of a cover element, when it is a pure time translation; otherwise zero. -/
def phase (g : PoincareCover) : ℝ :=
  open Classical in if g = timeElement (g.1 0) then g.1 0 else 0

theorem phase_time (t : ℝ) : phase (timeElement t) = t := by
  have h0 : (timeElement t).1 0 = t := by
    change (Pi.single 0 t : MinkowskiSpace) 0 = t
    simp
  unfold phase
  rw [h0]
  simp

/-- A boost direction, spatial part nonzero. -/
def boostDir : MinkowskiSpace := ![5 / 4, 3 / 4, 0, 0]

theorem boostDir_unit : lorentzInner boostDir boostDir = -1 := by
  rw [lorentzInner_apply]
  norm_num [boostDir]

theorem phase_boost (t : ℝ) : phase (dirElement boostDir t) = 0 := by
  unfold phase
  split_ifs with h
  · have h1 : (dirElement boostDir t).1 1 = t * (3 / 4) := by
      change (t • boostDir) 1 = _
      simp [boostDir]
    have h2 : (dirElement boostDir t).1 1 = 0 := by
      have h3 := congrArg (fun g : PoincareCover => g.1 1) h
      simp only [timeElement] at h3
      rw [h3]
      simp
    have ht : t = 0 := by
      rw [h1] at h2
      linarith
    subst ht
    change (((0 : ℝ) • boostDir : MinkowskiSpace)) 0 = 0
    simp
  · rfl

/-! ### The theory -/

def toyNet : LocalAlgebraNet.{0, 0} where
  algebra := fun _ => ℂ
  algebraInst := fun _ => inferInstance
  inclusion := fun _ _ _ => StarAlgHom.id ℂ ℂ
  globalAlgebra := G
  globalInst := inferInstance
  embed := fun _ => StarAlgHom.ofId ℂ G
  embed_compatible := fun _ _ _ _ => rfl

/-- A two-level theory. Its action is a function of `g` with no group law. -/
def toyHK : HKTheory.{0, 0} where
  net := toyNet
  locality := fun _ _ _ a₁ _ => Algebra.commutes (R := ℂ) (A := G) a₁ _
  poincareAction := fun g => phaseConj (phase g)
  action_compatible := fun g _ a => ⟨a, (phaseConj (phase g)).commutes a⟩
  vacuum := ω
  vacuum_positive := ω_positive
  vacuum_normalized := ω_one
  vacuum_invariant := fun g x => ω_phaseConj (phase g) x
  spectralCondition := fun _ x => ω_phaseConj _ x

/-- The lab form holds at every positive rate: the premise kills the spectral coefficient. -/
theorem toy_clustering {Δ : ℝ} (hΔ : 0 < Δ) : HasCommutationClustering toyHK Δ := by
  refine ⟨hΔ, 1, one_pos, fun (a b : G) r hr hc => ?_⟩
  -- the (0,0) entry of the commutator at time `s`
  have hentry : ∀ s : ℝ, |s| < r →
      conj (u s 1) * (a 0 1 * b 1 0) = u s 1 * (b 0 1 * a 1 0) := by
    intro s hs
    have hcomm : phaseConj s a * b = b * phaseConj s a := by
      have := (hc s hs).eq
      change phaseConj (phase (timeElement s)) a * b = b * phaseConj (phase (timeElement s)) a at this
      rwa [phase_time] at this
    have h00 := congrFun (congrFun hcomm 0) 0
    rw [mul_apply_zero, mul_apply_zero] at h00
    simp only [phaseConj_apply, u, Matrix.cons_val_zero, map_one, one_mul, mul_one,
      Matrix.cons_val_one, Matrix.cons_val_fin_one] at h00 ⊢
    linear_combination h00
  -- two times give the vanishing of the coefficient
  set s := min (r / 2) 1 with hsdef
  have hs0 : 0 < s := lt_min (by positivity) one_pos
  have hsr : |s| < r := by
    rw [abs_of_pos hs0]
    exact lt_of_le_of_lt (min_le_left _ _) (by linarith)
  have hs1 : s ≤ 1 := min_le_right _ _
  have h0 := hentry 0 (by simpa using hr)
  have hs := hentry s hsr
  simp only [u, Matrix.cons_val_one, Matrix.cons_val_fin_one, Complex.ofReal_zero, zero_mul,
    Complex.exp_zero, map_one, one_mul] at h0
  simp only [u, Matrix.cons_val_one, Matrix.cons_val_fin_one] at hs
  rw [← h0] at hs
  have hE : Complex.exp ((s : ℂ) * Complex.I) * conj (Complex.exp ((s : ℂ) * Complex.I)) = 1 := by
    have := u_mul_conj s 1
    simpa only [u, Matrix.cons_val_one, Matrix.cons_val_fin_one] using this
  have hne : Complex.exp (2 * ((s : ℂ) * Complex.I)) ≠ 1 := by
    intro hex
    rw [Complex.exp_eq_one_iff] at hex
    obtain ⟨n, hn⟩ := hex
    have him := congrArg Complex.im hn
    simp only [Complex.mul_im, Complex.ofReal_re, Complex.ofReal_im, Complex.I_re, Complex.I_im,
      Complex.intCast_re, Complex.intCast_im, Complex.mul_re] at him
    norm_num at him
    have hpi := Real.pi_gt_three
    have hn0 : n ≠ 0 := by
      rintro rfl
      simp at him
      linarith
    have hn1 : (1 : ℝ) ≤ |(n : ℝ)| := by exact_mod_cast Int.one_le_abs hn0
    have hab : 2 * s = |(n : ℝ)| * (2 * Real.pi) := by
      have := congrArg abs him
      rw [abs_of_pos (by positivity : 0 < 2 * s), abs_mul, abs_of_pos (by positivity : 0 < 2 * Real.pi)] at this
      exact this
    nlinarith
  have hX : a 0 1 * b 1 0 = 0 := by
    set X := a 0 1 * b 1 0 with hXdef
    set e := Complex.exp ((s : ℂ) * Complex.I) with hedef
    have h2 : (e * e - 1) * X = 0 := by
      have hee : e * conj e = 1 := hE
      linear_combination (-e) * hs + X * hee
    have hee' : e * e ≠ 1 := by
      rw [hedef, ← Complex.exp_add, ← two_mul]
      exact hne
    exact (mul_eq_zero.1 h2).resolve_left (sub_ne_zero.2 hee')
  have h0' : ω (a * b) - ω a * ω b = 0 := by rw [truncated_eq, hX]
  change ‖ω (a * b) - ω a * ω b‖ ≤ 1 * ‖a‖ * ‖b‖ * Real.exp (-Δ * r)
  rw [h0', norm_zero]
  positivity

/-- The variance-one element: the off-diagonal flip. -/
def flip : G := CStarMatrix.ofMatrix !![0, 1; 1, 0]

/-- The all-directions form fails at every rate: along the boost the action is the identity. -/
theorem toy_not_directional (Δ : ℝ) : ¬ HasDirectionalCommutationClustering toyHK Δ := by
  rintro ⟨hΔ, C, hC, hb⟩
  set K := C * ‖flip‖ * ‖flip‖ with hK
  have hK0 : 0 ≤ K := by positivity
  have hid (t : ℝ) (x : G) : toyHK.poincareAction (dirElement boostDir t) x = x := by
    change phaseConj (phase (dirElement boostDir t)) x = x
    rw [phase_boost]
    apply CStarMatrix.ext
    intro i j
    rw [phaseConj_apply]
    fin_cases i <;> fin_cases j <;> simp [u]
  have key := hb boostDir boostDir_unit flip flip (K / Δ + 1 / Δ) (by positivity) (fun t _ => by
    rw [hid]
    exact Commute.refl _)
  have htrunc : ω (flip * flip) - ω flip * ω flip = 1 := by
    rw [truncated_eq]
    simp [flip, CStarMatrix.ofMatrix_apply]
  change ‖ω (flip * flip) - ω flip * ω flip‖ ≤
    C * ‖flip‖ * ‖flip‖ * Real.exp (-Δ * (K / Δ + 1 / Δ)) at key
  rw [htrunc, norm_one] at key
  have hexp : Real.exp (-Δ * (K / Δ + 1 / Δ)) = Real.exp (-(K + 1)) := by
    congr 1; field_simp
  rw [hexp, ← hK] at key
  have hlt := mul_exp_neg_lt_one (C := K + 1)
  have hle : K * Real.exp (-(K + 1)) ≤ (K + 1) * Real.exp (-(K + 1)) := by
    apply mul_le_mul_of_nonneg_right (by linarith) (Real.exp_pos _).le
  linarith

/-- **Without the group law the lab form does not imply the all-directions form.** -/
theorem lab_not_imp_directional {Δ : ℝ} (hΔ : 0 < Δ) :
    HasCommutationClustering toyHK Δ ∧ ¬ HasDirectionalCommutationClustering toyHK Δ :=
  ⟨toy_clustering hΔ, toy_not_directional Δ⟩

/-- Consistent with `directional_of_lab`: the toy has no group law. -/
theorem toy_no_groupLaw : ¬ HasGroupLaw toyHK := fun hg => by
  obtain ⟨hl, hnd⟩ := lab_not_imp_directional (Δ := 1) one_pos
  exact hnd (directional_of_lab _ hg hl)

#print axioms toy_clustering
#print axioms toy_not_directional
#print axioms lab_not_imp_directional
#print axioms toy_no_groupLaw

end PhysProof.Commutation.Toy
