import PhysProof.Physics.QFT.FreeField.SegalFieldLocalSeries

/-!
# Strong commutation of the actual Segal groups

The finite-core CCR and symmetry identify mixed matrix coefficients. Two
separate norm-summable Stone-orbit series justify the double-sum interchange;
density then proves local commutation on all of Fock space. The uniform analytic
radius and the actual group law extend it to every pair of real times.
No invariance of the finite-particle core under exponentials is used.
-/

noncomputable section

namespace PhysProof.BoseFockSpace

open UnboundedOperator

variable {h : Type*} [NormedAddCommGroup h] [InnerProductSpace ℂ h] [CompleteSpace h]

/-- Every finite iterate remains in the original finite-particle domain. -/
theorem iteratedSegalField_mem (f : h) {Ψ : BoseFockSpace h}
    (hΨ : Ψ ∈ finiteParticle h) (n : ℕ) :
    iteratedSegalField f Ψ n ∈ finiteParticle h := by
  induction n with
  | zero => exact hΨ
  | succ n ih => exact segalField_preserve_finiteParticles f ih

theorem iteratedSegalField_shift (f : h) (Ψ : BoseFockSpace h) (n : ℕ) :
    iteratedSegalField f (segalField f Ψ) n = iteratedSegalField f Ψ (n + 1) := by
  induction n with
  | zero => rfl
  | succ n ih => simp only [iteratedSegalField, ih]

/-- Symmetry can be iterated because all intermediate vectors remain in the core. -/
theorem iteratedSegalField_symmetric (f : h) {Φ Ψ : BoseFockSpace h}
    (hΦ : Φ ∈ finiteParticle h) (hΨ : Ψ ∈ finiteParticle h) (n : ℕ) :
    @inner ℂ (BoseFockSpace h) _ (iteratedSegalField f Φ n) Ψ =
      @inner ℂ (BoseFockSpace h) _ Φ (iteratedSegalField f Ψ n) := by
  induction n generalizing Ψ with
  | zero => rfl
  | succ n ih =>
    rw [iteratedSegalField, segalField_symmetric f (iteratedSegalField_mem f hΦ n) hΨ,
      ih (segalField_preserve_finiteParticles f hΨ), iteratedSegalField_shift]

/-- The earned core CCR moves one field through any finite power of the other. -/
theorem segalField_iterated_comm (f g : h)
    (hfg : @inner ℂ h _ f g = @inner ℂ h _ g f) {Ψ : BoseFockSpace h}
    (hΨ : Ψ ∈ finiteParticle h) (n : ℕ) :
    segalField f (iteratedSegalField g Ψ n) =
      iteratedSegalField g (segalField f Ψ) n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [iteratedSegalField, segalField_comm_of_inner_eq f g hfg
      (iteratedSegalField_mem g hΨ n), ih, iteratedSegalField]

/-- Finite coefficient identity needed by the two absolutely convergent series. -/
theorem iteratedSegalField_mixed_inner (f g : h)
    (hfg : @inner ℂ h _ f g = @inner ℂ h _ g f) {Φ Ψ : BoseFockSpace h}
    (hΦ : Φ ∈ finiteParticle h) (hΨ : Ψ ∈ finiteParticle h) (m n : ℕ) :
    @inner ℂ (BoseFockSpace h) _ (iteratedSegalField f Φ m) (iteratedSegalField g Ψ n) =
      @inner ℂ (BoseFockSpace h) _ (iteratedSegalField g Φ n) (iteratedSegalField f Ψ m) := by
  induction m generalizing Ψ with
  | zero => exact (iteratedSegalField_symmetric g hΦ hΨ n).symm
  | succ m ih =>
    rw [iteratedSegalField, segalField_symmetric f (iteratedSegalField_mem f hΦ m)
      (iteratedSegalField_mem g hΨ n), segalField_iterated_comm f g hfg hΨ,
      ih (segalField_preserve_finiteParticles f hΨ), iteratedSegalField_shift]

/-- Absolute summability of each actual finite-core Stone series. -/
theorem segalUnitaryGroup_series_norm_summable (f : h) (Ψ : BoseFockSpace h)
    (hΨ : Ψ ∈ finiteParticle h) (t : ℝ) (ht : |t| < segalAnalyticRadius f / 2) :
    Summable (fun n : ℕ => ‖((Complex.I * (t : ℂ)) ^ n / (n.factorial : ℂ)) •
      iteratedSegalField f Ψ n‖) :=
  (segalClosureAnalyticOrbit f Ψ hΨ).summable_norm_unitary_smul t
    (ht.trans (half_lt_self (segalAnalyticRadius_pos f)))

private theorem summable_inner_prod_of_norm {a b : ℕ → BoseFockSpace h}
    (ha : Summable (fun n => ‖a n‖)) (hb : Summable (fun n => ‖b n‖)) :
    Summable (fun p : ℕ × ℕ => @inner ℂ (BoseFockSpace h) _ (a p.1) (b p.2)) := by
  refine Summable.of_norm_bounded
    (ha.mul_of_nonneg hb (fun _ => norm_nonneg _) (fun _ => norm_nonneg _)) ?_
  exact fun p => norm_inner_le_norm (a p.1) (b p.2)

private theorem conj_negative_time_coefficient (s : ℝ) (n : ℕ) :
    starRingEnd ℂ ((Complex.I * ((-s : ℝ) : ℂ)) ^ n / (n.factorial : ℂ)) =
      (Complex.I * (s : ℂ)) ^ n / (n.factorial : ℂ) := by
  simp only [map_div₀, map_pow, map_mul, Complex.ofReal_neg, map_neg,
    Complex.conj_I, Complex.conj_ofReal, map_natCast, neg_mul_neg]

private theorem inner_eq_double_tsum {a b : ℕ → BoseFockSpace h}
    {x y : BoseFockSpace h} (ha : HasSum a x) (hb : HasSum b y) :
    @inner ℂ (BoseFockSpace h) _ x y =
      ∑' m, ∑' n, @inner ℂ (BoseFockSpace h) _ (a m) (b n) := by
  rw [← ha.tsum_eq, ← hb.tsum_eq]
  exact (AnalyticOrbit.inner_tsum_x ha.summable).trans
    (tsum_congr (fun _ => AnalyticOrbit.inner_x_tsum hb.summable))

@[simp] private theorem fock_inner_smul_right (x y : BoseFockSpace h) (r : ℂ) :
    inner ℂ x (r • y) = r * inner ℂ x y :=
  inner_smul_right (𝕜 := ℂ) (E := BoseFockSpace h) x y r

@[simp] private theorem fock_inner_smul_left (x y : BoseFockSpace h) (r : ℂ) :
    inner ℂ (r • x) y = starRingEnd ℂ r * inner ℂ x y :=
  inner_smul_left (𝕜 := ℂ) (E := BoseFockSpace h) x y r

private theorem weighted_inner_swap (x y z w : BoseFockSpace h)
    (he : @inner ℂ (BoseFockSpace h) _ x y = @inner ℂ (BoseFockSpace h) _ z w)
    (s t : ℝ) (m n : ℕ) :
    @inner ℂ (BoseFockSpace h) _
        (((Complex.I * ((-s : ℝ) : ℂ)) ^ m / (m.factorial : ℂ)) • x)
        (((Complex.I * (t : ℂ)) ^ n / (n.factorial : ℂ)) • y) =
      @inner ℂ (BoseFockSpace h) _
        (((Complex.I * ((-t : ℝ) : ℂ)) ^ n / (n.factorial : ℂ)) • z)
        (((Complex.I * (s : ℂ)) ^ m / (m.factorial : ℂ)) • w) := by
  simp only [fock_inner_smul_left, fock_inner_smul_right, conj_negative_time_coefficient]
  rw [he]
  ring

private theorem inner_eq_of_series_swap {a b c d : ℕ → BoseFockSpace h}
    {x y z w : BoseFockSpace h} (ha : HasSum a x) (hb : HasSum b y)
    (hc : HasSum c z) (hd : HasSum d w)
    (hab : Summable (fun p : ℕ × ℕ => @inner ℂ (BoseFockSpace h) _ (a p.1) (b p.2)))
    (hterm : ∀ m n, @inner ℂ (BoseFockSpace h) _ (a m) (b n) =
      @inner ℂ (BoseFockSpace h) _ (c n) (d m)) :
    @inner ℂ (BoseFockSpace h) _ x y = @inner ℂ (BoseFockSpace h) _ z w := by
  calc
    _ = ∑' m, ∑' n, @inner ℂ (BoseFockSpace h) _ (a m) (b n) :=
      inner_eq_double_tsum ha hb
    _ = ∑' n, ∑' m, @inner ℂ (BoseFockSpace h) _ (a m) (b n) := hab.tsum_comm.symm
    _ = ∑' n, ∑' m, @inner ℂ (BoseFockSpace h) _ (c n) (d m) :=
      tsum_congr (fun n => tsum_congr (fun m => hterm m n))
    _ = _ := (inner_eq_double_tsum hc hd).symm

/-- Local matrix coefficients agree after a justified exchange of two separate series. -/
theorem segalUnitaryGroup_mixed_inner_local (f g : h)
    (hfg : @inner ℂ h _ f g = @inner ℂ h _ g f) {Φ Ψ : BoseFockSpace h}
    (hΦ : Φ ∈ finiteParticle h) (hΨ : Ψ ∈ finiteParticle h)
    (s t : ℝ) (hs : |s| < segalAnalyticRadius f / 2)
    (ht : |t| < segalAnalyticRadius g / 2) :
    @inner ℂ (BoseFockSpace h) _ (((segalUnitaryGroup f).U (-s)).toClm Φ)
        (((segalUnitaryGroup g).U t).toClm Ψ) =
      @inner ℂ (BoseFockSpace h) _ (((segalUnitaryGroup g).U (-t)).toClm Φ)
        (((segalUnitaryGroup f).U s).toClm Ψ) := by
  let a := fun m : ℕ => ((Complex.I * ((-s : ℝ) : ℂ)) ^ m / (m.factorial : ℂ)) •
    iteratedSegalField f Φ m
  let b := fun n : ℕ => ((Complex.I * (t : ℂ)) ^ n / (n.factorial : ℂ)) •
    iteratedSegalField g Ψ n
  let c := fun n : ℕ => ((Complex.I * ((-t : ℝ) : ℂ)) ^ n / (n.factorial : ℂ)) •
    iteratedSegalField g Φ n
  let d := fun m : ℕ => ((Complex.I * (s : ℂ)) ^ m / (m.factorial : ℂ)) •
    iteratedSegalField f Ψ m
  have hns : |-s| < segalAnalyticRadius f / 2 := by simpa only [abs_neg] using hs
  have hnt : |-t| < segalAnalyticRadius g / 2 := by simpa only [abs_neg] using ht
  have ha : HasSum a (((segalUnitaryGroup f).U (-s)).toClm Φ) :=
    segalUnitaryGroup_hasSum f Φ hΦ (-s) hns
  have hb : HasSum b (((segalUnitaryGroup g).U t).toClm Ψ) :=
    segalUnitaryGroup_hasSum g Ψ hΨ t ht
  have hc : HasSum c (((segalUnitaryGroup g).U (-t)).toClm Φ) :=
    segalUnitaryGroup_hasSum g Φ hΦ (-t) hnt
  have hd : HasSum d (((segalUnitaryGroup f).U s).toClm Ψ) :=
    segalUnitaryGroup_hasSum f Ψ hΨ s hs
  have hab : Summable (fun p : ℕ × ℕ => @inner ℂ (BoseFockSpace h) _ (a p.1) (b p.2)) :=
    summable_inner_prod_of_norm (segalUnitaryGroup_series_norm_summable f Φ hΦ (-s) hns)
      (segalUnitaryGroup_series_norm_summable g Ψ hΨ t ht)
  apply inner_eq_of_series_swap ha hb hc hd hab
  intro m n
  exact weighted_inner_swap _ _ _ _ (iteratedSegalField_mixed_inner f g hfg hΦ hΨ m n)
    s t m n

/-- Local commutation on all Fock vectors, earned by two uses of core density. -/
theorem segalUnitaryGroup_commute_local (f g : h)
    (hfg : @inner ℂ h _ f g = @inner ℂ h _ g f)
    (s t : ℝ) (hs : |s| < segalAnalyticRadius f / 2)
    (ht : |t| < segalAnalyticRadius g / 2) (Ψ : BoseFockSpace h) :
    ((segalUnitaryGroup f).U s).toClm (((segalUnitaryGroup g).U t).toClm Ψ) =
      ((segalUnitaryGroup g).U t).toClm (((segalUnitaryGroup f).U s).toClm Ψ) := by
  have hcore (Ψ : BoseFockSpace h) (hΨ : Ψ ∈ finiteParticle h) :
      ((segalUnitaryGroup f).U s).toClm (((segalUnitaryGroup g).U t).toClm Ψ) =
        ((segalUnitaryGroup g).U t).toClm (((segalUnitaryGroup f).U s).toClm Ψ) := by
    apply (finiteParticle_dense h).eq_of_inner_right ℂ
    intro Φ hΦ
    have hm := segalUnitaryGroup_mixed_inner_local f g hfg hΦ hΨ s t hs ht
    have h1 := (segalUnitaryGroup f).inner_unitaryGroup_neg (-s) Φ (((segalUnitaryGroup g).U t).toClm Ψ)
    have h2 := (segalUnitaryGroup g).inner_unitaryGroup_neg (-t) Φ (((segalUnitaryGroup f).U s).toClm Ψ)
    rw [neg_neg] at h1 h2
    exact h1.symm.trans (hm.trans h2)
  have he : ((segalUnitaryGroup f).U s).toClm.comp ((segalUnitaryGroup g).U t).toClm =
      ((segalUnitaryGroup g).U t).toClm.comp ((segalUnitaryGroup f).U s).toClm := by
    apply ContinuousLinearMap.ext_on (s := (finiteParticle h : Set (BoseFockSpace h)))
    · rw [Submodule.span_eq]
      exact finiteParticle_dense h
    · exact hcore
  exact congrArg (fun L : BoseFockSpace h →L[ℂ] BoseFockSpace h => L Ψ) he

/-- Finite subdivision uses only the actual group law on the whole Hilbert space. -/
theorem segalUnitaryGroup_iterate (f : h) (s : ℝ) (n : ℕ) (Ψ : BoseFockSpace h) :
    (fun Φ => ((segalUnitaryGroup f).U s).toClm Φ)^[n] Ψ =
      ((segalUnitaryGroup f).U ((n : ℝ) * s)).toClm Ψ := by
  induction n with
  | zero => simp only [Function.iterate_zero_apply, Nat.cast_zero, zero_mul, segalUnitaryGroup_zero]
  | succ n ih =>
    rw [Function.iterate_succ_apply', ih, ← segalUnitaryGroup_add]
    congr 3
    push_cast
    ring

/-- Actual Segal groups commute at all real times when the core commutator vanishes. -/
theorem segalUnitaryGroup_commute_of_inner_eq (f g : h)
    (hfg : @inner ℂ h _ f g = @inner ℂ h _ g f) (s t : ℝ) (Ψ : BoseFockSpace h) :
    ((segalUnitaryGroup f).U s).toClm (((segalUnitaryGroup g).U t).toClm Ψ) =
      ((segalUnitaryGroup g).U t).toClm (((segalUnitaryGroup f).U s).toClm Ψ) := by
  have hrf := half_pos (segalAnalyticRadius_pos f)
  have hrg := half_pos (segalAnalyticRadius_pos g)
  obtain ⟨n, hn⟩ := exists_nat_gt (|s| / (segalAnalyticRadius f / 2))
  obtain ⟨m, hm⟩ := exists_nat_gt (|t| / (segalAnalyticRadius g / 2))
  have hn0 : (0 : ℝ) < n := lt_of_le_of_lt (div_nonneg (abs_nonneg s) hrf.le) hn
  have hm0 : (0 : ℝ) < m := lt_of_le_of_lt (div_nonneg (abs_nonneg t) hrg.le) hm
  have hs : |s / (n : ℝ)| < segalAnalyticRadius f / 2 := by
    rw [abs_div, abs_of_pos hn0, div_lt_iff₀ hn0]
    simpa only [mul_comm] using (div_lt_iff₀ hrf).mp hn
  have ht : |t / (m : ℝ)| < segalAnalyticRadius g / 2 := by
    rw [abs_div, abs_of_pos hm0, div_lt_iff₀ hm0]
    simpa only [mul_comm] using (div_lt_iff₀ hrg).mp hm
  have hc : Function.Commute
      (fun Φ => ((segalUnitaryGroup f).U (s / n)).toClm Φ)
      (fun Φ => ((segalUnitaryGroup g).U (t / m)).toClm Φ) :=
    fun Φ => segalUnitaryGroup_commute_local f g hfg (s / n) (t / m) hs ht Φ
  have he := hc.iterate_iterate n m Ψ
  simpa only [segalUnitaryGroup_iterate, mul_div_cancel₀ _ (ne_of_gt hn0),
    mul_div_cancel₀ _ (ne_of_gt hm0)] using he

/-- Imaginary-inner-product form used by the proved spacelike-support criterion. -/
theorem segalUnitaryGroup_commute (f g : h) (hfg : (@inner ℂ h _ f g).im = 0)
    (s t : ℝ) (Ψ : BoseFockSpace h) :
    ((segalUnitaryGroup f).U s).toClm (((segalUnitaryGroup g).U t).toClm Ψ) =
      ((segalUnitaryGroup g).U t).toClm (((segalUnitaryGroup f).U s).toClm Ψ) := by
  apply segalUnitaryGroup_commute_of_inner_eq f g ?_ s t Ψ
  calc
    @inner ℂ h _ f g = starRingEnd ℂ (@inner ℂ h _ f g) := by
      apply Complex.ext
      · rfl
      · change (@inner ℂ h _ f g).im = -(@inner ℂ h _ f g).im
        rw [hfg, neg_zero]
    _ = @inner ℂ h _ g f := inner_conj_symm g f

/-- Zero smearing is a direct control on arbitrary vectors and arbitrary real times. -/
theorem segalUnitaryGroup_zero_commute (g : h) (s t : ℝ) (Ψ : BoseFockSpace h) :
    ((segalUnitaryGroup (0 : h)).U s).toClm (((segalUnitaryGroup g).U t).toClm Ψ) =
      ((segalUnitaryGroup g).U t).toClm (((segalUnitaryGroup (0 : h)).U s).toClm Ψ) := by
  simp only [segalUnitaryGroup_zero_smearing]

/-- Two distinct orthogonal unit modes commute, while each group genuinely moves the vacuum. -/
theorem segalUnitaryGroup_orthogonal_control :
    ∃ f g : EuclideanSpace ℂ (Fin 2), ‖f‖ = 1 ∧ ‖g‖ = 1 ∧ f ≠ g ∧
      @inner ℂ (EuclideanSpace ℂ (Fin 2)) _ f g = 0 ∧
      (∀ s t : ℝ, ∀ Ψ : BoseFockSpace (EuclideanSpace ℂ (Fin 2)),
        ((segalUnitaryGroup f).U s).toClm (((segalUnitaryGroup g).U t).toClm Ψ) =
          ((segalUnitaryGroup g).U t).toClm (((segalUnitaryGroup f).U s).toClm Ψ)) ∧
      (∃ s : ℝ, s ≠ 0 ∧ |s| < segalAnalyticRadius f / 2 ∧
        ((segalUnitaryGroup f).U s).toClm (vacuum _) ≠ vacuum _) ∧
      (∃ t : ℝ, t ≠ 0 ∧ |t| < segalAnalyticRadius g / 2 ∧
        ((segalUnitaryGroup g).U t).toClm (vacuum _) ≠ vacuum _) := by
  let f : EuclideanSpace ℂ (Fin 2) := EuclideanSpace.single 0 1
  let g : EuclideanSpace ℂ (Fin 2) := EuclideanSpace.single 1 1
  have hf : ‖f‖ = 1 := by simp [f]
  have hg : ‖g‖ = 1 := by simp [g]
  have hf0 : f ≠ 0 := by intro he; simp [he] at hf
  have hg0 : g ≠ 0 := by intro he; simp [he] at hg
  have hne : f ≠ g := by
    intro he
    have hx := congrArg (fun v : EuclideanSpace ℂ (Fin 2) => v 0) he
    norm_num [f, g, PiLp.single_apply] at hx
  have hfg : @inner ℂ (EuclideanSpace ℂ (Fin 2)) _ f g = 0 := by
    norm_num [f, g, EuclideanSpace.inner_single_left, PiLp.single_apply]
  exact ⟨f, g, hf, hg, hne, hfg,
    fun s t Ψ => segalUnitaryGroup_commute f g (by rw [hfg]; rfl) s t Ψ,
    segalUnitaryGroup_moves_vacuum_local f hf0, segalUnitaryGroup_moves_vacuum_local g hg0⟩

#check @segalUnitaryGroup_commute

example (f : ℂ) (s t : ℝ) (Ψ : BoseFockSpace ℂ) :
    ((segalUnitaryGroup (0 : ℂ)).U s).toClm (((segalUnitaryGroup f).U t).toClm Ψ) =
      ((segalUnitaryGroup f).U t).toClm Ψ := by
  rw [segalUnitaryGroup_zero_smearing]

assert_pure_kernel iteratedSegalField_mem
assert_pure_kernel iteratedSegalField_shift
assert_pure_kernel iteratedSegalField_symmetric
assert_pure_kernel segalField_iterated_comm
assert_pure_kernel iteratedSegalField_mixed_inner
assert_pure_kernel segalUnitaryGroup_series_norm_summable
assert_pure_kernel segalUnitaryGroup_mixed_inner_local
assert_pure_kernel segalUnitaryGroup_commute_local
assert_pure_kernel segalUnitaryGroup_iterate
assert_pure_kernel segalUnitaryGroup_commute_of_inner_eq
assert_pure_kernel segalUnitaryGroup_commute
assert_pure_kernel segalUnitaryGroup_zero_commute
assert_pure_kernel segalUnitaryGroup_orthogonal_control

#print axioms iteratedSegalField_mixed_inner
#print axioms segalUnitaryGroup_mixed_inner_local
#print axioms segalUnitaryGroup_commute
#print axioms segalUnitaryGroup_orthogonal_control

end PhysProof.BoseFockSpace
