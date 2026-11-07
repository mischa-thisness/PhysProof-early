import ZeroMomentumGeometry

/-!
# The vacuum of the zero-momentum model and its uniqueness under the whole cover

Read-only review file, not part of the build.
-/

noncomputable section
open MeasureTheory Set Filter Matrix
open scoped ENNReal Topology

namespace PhysProof
open private sl2cToLorentzMatrix_mulVec from PhysProof.Physics.QFT.Axioms.PoincareGroup

namespace WightmanTie.ZeroMomentumModel
open MeasurableMapPVMOnL2 UnboundedOperator MassShellLorentz

abbrev HH : Type := Lp ℂ 2 meas

theorem meas_singleton_zero : meas {0} = 1 := by
  simp [meas]

theorem meas_singleton_ne_top : meas {(0 : X)} ≠ ⊤ := by
  rw [meas_singleton_zero]
  exact ENNReal.one_ne_top

/-- The vacuum: the indicator of the atom. -/
def vac : HH := indicatorConstLp 2 (measurableSet_singleton (0 : X)) meas_singleton_ne_top (1 : ℂ)

theorem vac_coeFn : (vac : X → ℂ) =ᵐ[meas] ({0} : Set X).indicator fun _ => (1 : ℂ) :=
  indicatorConstLp_coeFn

theorem vac_norm : ‖vac‖ = 1 := by
  rw [vac, norm_indicatorConstLp (by norm_num) (by norm_num)]
  simp [Measure.real, meas_singleton_zero]

/-- A cover element moves the origin only to the origin. -/
theorem Tmap_eq_zero_iff (g : PoincareCover) (p : X) : Tmap g p = 0 ↔ p = 0 := by
  constructor
  · intro h
    have := inv_mulVec_mulVec (dual g) p
    change (dual g)⁻¹.val *ᵥ Tmap g p = p at this
    rw [h, Matrix.mulVec_zero] at this
    exact this.symm
  · rintro rfl
    exact Matrix.mulVec_zero _

theorem phase_at_zero {Δ : ℝ} (hΔ : 0 < Δ) (a : X) : phaseSymbol (freq Δ a) 1 0 = 1 := by
  unfold phaseSymbol freq
  rw [q_of_not_mem (zero_not_mem_band hΔ), dotProduct_zero]
  simp

/-- **The vacuum is invariant under the whole cover.** -/
theorem U_vac {Δ : ℝ} (hΔ : 0 < Δ) (g : PoincareCover) : U Δ g vac = vac := by
  apply Lp.ext
  have h3 := (measurePreserving_Tmap g).quasiMeasurePreserving.ae_eq_comp vac_coeFn
  filter_upwards [U_coeFn Δ g vac, vac_coeFn, h3] with p hp1 hp2 hp3
  rw [hp1, hp2]
  have hp3' : vac (Tmap g p) = ({0} : Set X).indicator (fun _ => (1 : ℂ)) (Tmap g p) := hp3
  rw [hp3']
  by_cases h0 : p = 0
  · subst h0
    rw [Set.indicator_of_mem (by simp [(Tmap_eq_zero_iff g 0).mpr rfl]),
      Set.indicator_of_mem (by simp), phase_at_zero hΔ, one_mul]
  · have h1 : Tmap g p ≠ 0 := fun h => h0 ((Tmap_eq_zero_iff g p).mp h)
    rw [Set.indicator_of_notMem (by simpa using h1), Set.indicator_of_notMem (by simpa using h0),
      mul_zero]

/-! ## A boost, and its wandering sets -/

/-- `diag(2, 1/2)` in `SL(2,ℂ)`. -/
def A₀ : SL2C := ⟨!![(2 : ℂ), 0; 0, (1 / 2 : ℂ)], by
  rw [Matrix.det_fin_two_of]
  norm_num⟩

/-- The null covector picked out by the boost. -/
def φ (p : X) : ℝ := p 0 + p 3

def nullVec : X := ![1, 0, 0, 1]

theorem φ_eq (p : X) : φ p = nullVec ⬝ᵥ p := by
  simp [φ, nullVec, dotProduct, Fin.sum_univ_four]

/-- `Λ(A₀)` doubles the null vector twice. -/
theorem boost_nullVec : (sl2c_to_lorentz A₀).val *ᵥ nullVec = (4 : ℝ) • nullVec := by
  change sl2cToLorentzMatrix A₀ *ᵥ nullVec = _
  rw [sl2cToLorentzMatrix_mulVec]
  funext i
  fin_cases i <;>
  simp [fromHermitian2, sl2cAct, toHermitian2, nullVec, A₀, Matrix.mul_apply, Fin.sum_univ_two,
    Matrix.conjTranspose] <;>
  norm_num

def g₀ : PoincareCover := ((0 : X), A₀)

/-- The covector scales by `4` under the dual action of the boost. -/
theorem φ_Tmap (p : X) : φ (Tmap g₀ p) = 4 * φ p := by
  change φ ((sl2c_to_lorentz A₀).val.transpose *ᵥ p) = _
  rw [φ_eq, Matrix.dotProduct_mulVec, Matrix.vecMul_transpose, boost_nullVec, φ_eq, smul_dotProduct,
    smul_eq_mul]

/-- The band of points with `|φ|` in a power-of-four interval. -/
def W (n : ℤ) : Set X := {p | |φ p| ∈ Ico ((4 : ℝ) ^ n) ((4 : ℝ) ^ (n + 1))}

theorem measurable_φ : Measurable φ := by
  unfold φ
  exact (measurable_pi_apply 0).add (measurable_pi_apply 3)

theorem measurableSet_W (n : ℤ) : MeasurableSet (W n) :=
  (measurable_φ.abs) measurableSet_Ico

theorem W_disjoint {k n : ℤ} (hkn : k ≠ n) : Disjoint (W k) (W n) := by
  rw [Set.disjoint_left]
  rintro p ⟨hk1, hk2⟩ ⟨hn1, hn2⟩
  have h4 : (1 : ℝ) < 4 := by norm_num
  rcases lt_or_gt_of_ne hkn with h | h
  · have : (4 : ℝ) ^ (k + 1) ≤ 4 ^ n := zpow_le_zpow_right₀ h4.le (by omega)
    linarith
  · have : (4 : ℝ) ^ (n + 1) ≤ 4 ^ k := zpow_le_zpow_right₀ h4.le (by omega)
    linarith

theorem Tmap_preimage_W (n : ℤ) : Tmap g₀ ⁻¹' W (n + 1) = W n := by
  ext p
  simp only [mem_preimage, W, mem_ofPred_eq, φ_Tmap, abs_mul, mem_Ico]
  have h4 : (0 : ℝ) < 4 := by norm_num
  have h44 : |(4 : ℝ)| = 4 := abs_of_pos h4
  rw [h44, zpow_add_one₀ h4.ne', zpow_add_one₀ h4.ne', zpow_add_one₀ h4.ne']
  constructor
  · rintro ⟨h1, h2⟩
    constructor <;> nlinarith
  · rintro ⟨h1, h2⟩
    constructor <;> nlinarith

/-- A measure-preserving map, an invariant density and a wandering sequence of sets: the density has
no mass on the sets. -/
theorem wander {α : Type*} [MeasurableSpace α] {μ : Measure α} {T : α → α}
    (hT : MeasurePreserving T μ μ) {g : α → ℝ≥0∞} (hg : Measurable g)
    (hfin : ∫⁻ x, g x ∂μ ≠ ⊤) (hinv : ∀ᵐ x ∂μ, g (T x) = g x)
    {S : ℕ → Set α} (hS : ∀ n, MeasurableSet (S n)) (hd : Pairwise (Function.onFun Disjoint S))
    (hpre : ∀ n, T ⁻¹' S (n + 1) = S n) : ∫⁻ x in S 0, g x ∂μ = 0 := by
  by_contra hne
  have hstep : ∀ n, ∫⁻ x in S (n + 1), g x ∂μ = ∫⁻ x in S n, g x ∂μ := by
    intro n
    rw [← hT.setLIntegral_comp_preimage (hS (n + 1)) hg, hpre n]
    exact lintegral_congr_ae (ae_restrict_of_ae hinv)
  have hall : ∀ n, ∫⁻ x in S n, g x ∂μ = ∫⁻ x in S 0, g x ∂μ := by
    intro n
    induction n with
    | zero => rfl
    | succ n ih => rw [hstep, ih]
  have hsum := lintegral_iUnion (μ := μ) hS hd g
  have htop : ∑' n, ∫⁻ x in S n, g x ∂μ = ⊤ := by
    simp_rw [hall]
    exact ENNReal.tsum_const_eq_top_of_ne_zero hne
  rw [htop] at hsum
  apply hfin
  exact top_le_iff.mp (hsum ▸ setLIntegral_le_lintegral _ _)

/-- The hyperplane `φ = 0` is Lebesgue null. -/
theorem volume_φ_zero : (volume : Measure X) {p | φ p = 0} = 0 := by
  let ℓ : X →ₗ[ℝ] ℝ :=
    (LinearMap.proj (R := ℝ) (φ := fun _ : Fin 4 => ℝ) 0) +
      (LinearMap.proj (R := ℝ) (φ := fun _ : Fin 4 => ℝ) 3)
  have hker : LinearMap.ker ℓ ≠ ⊤ := by
    intro h
    have hm : (Pi.single 0 1 : X) ∈ LinearMap.ker ℓ := by rw [h]; trivial
    have : ℓ (Pi.single 0 1) = 0 := hm
    simp [ℓ] at this
  have hset : {p : X | φ p = 0} = (LinearMap.ker ℓ : Set X) := by
    ext p
    simp [φ, ℓ, LinearMap.mem_ker]
  rw [hset]
  exact Measure.addHaar_submodule volume _ hker

/-- **A vector fixed by the boost is carried by the atom.** -/
theorem eq_on_atom_of_boost_fixed {Δ : ℝ} (ψ : HH) (hψ : U Δ g₀ ψ = ψ) :
    ∀ᵐ p ∂meas, p ≠ 0 → ψ p = 0 := by
  -- the density
  let g : X → ℝ≥0∞ := fun p => ‖‖ψ p‖ ^ 2‖ₑ
  have hg : Measurable g :=
    (((Lp.stronglyMeasurable ψ).norm.pow 2).measurable).enorm
  have hint : Integrable (fun p => ‖ψ p‖ ^ 2) meas := (Lp.memLp ψ).integrable_norm_pow two_ne_zero
  have hfin : ∫⁻ p, g p ∂meas ≠ ⊤ := hint.2.ne
  have hphase : ∀ p, phaseSymbol (freq Δ g₀.1) 1 p = 1 := by
    intro p
    have : freq Δ g₀.1 p = 0 := by
      change (0 : X) ⬝ᵥ q Δ p = 0
      exact zero_dotProduct _
    unfold phaseSymbol
    rw [this]
    simp
  have hinv : ∀ᵐ p ∂meas, g (Tmap g₀ p) = g p := by
    have h := U_coeFn Δ g₀ ψ
    rw [hψ] at h
    filter_upwards [h] with p hp
    rw [hphase, one_mul] at hp
    simp only [g]
    rw [← hp]
  -- zero on each band
  have hzero : ∀ k : ℤ, ∫⁻ p in W k, g p ∂meas = 0 := by
    intro k
    have := wander (measurePreserving_Tmap g₀) hg hfin hinv (S := fun n : ℕ => W (k + n))
      (fun n => measurableSet_W _)
      (by
        intro i j hij
        apply W_disjoint
        intro h
        exact hij (by omega))
      (by
        intro n
        have : k + ((n + 1 : ℕ) : ℤ) = (k + n) + 1 := by push_cast; ring
        simp only [this]
        exact Tmap_preimage_W _)
    simpa using this
  have hzero_ae : ∀ k : ℤ, ∀ᵐ p ∂meas, p ∈ W k → g p = 0 := fun k =>
    (setLIntegral_eq_zero_iff (measurableSet_W k) hg).mp (hzero k)
  have hall := ae_all_iff.mpr hzero_ae
  -- the hyperplane off the origin is null
  have hnull : meas ({p | φ p = 0} \ {0}) = 0 := by
    have hv : (volume : Measure X) ({p | φ p = 0} \ {0}) = 0 :=
      measure_mono_null sdiff_subset volume_φ_zero
    have hmeas : MeasurableSet ({p : X | φ p = 0} \ {0}) :=
      (measurable_φ (measurableSet_singleton 0)).diff (measurableSet_singleton 0)
    simp [meas, hv, Measure.dirac_apply' _ hmeas]
  have hoff : ∀ᵐ p ∂meas, ¬ (φ p = 0 ∧ p ≠ 0) := by
    rw [ae_iff]
    refine measure_mono_null ?_ hnull
    intro p hp
    simp only [mem_ofPred_eq, not_not] at hp
    exact ⟨hp.1, hp.2⟩
  filter_upwards [hall, hoff] with p hp1 hp2 hp0
  have hφ : φ p ≠ 0 := fun h => hp2 ⟨h, hp0⟩
  have habs : 0 < |φ p| := abs_pos.mpr hφ
  obtain ⟨n, hn⟩ := exists_mem_Ico_zpow habs (by norm_num : (1 : ℝ) < 4)
  have hg0 := hp1 n hn
  simp only [g, enorm_eq_zero] at hg0
  have : ‖ψ p‖ = 0 := by
    have := pow_eq_zero_iff (two_ne_zero) |>.mp hg0
    exact this
  exact norm_eq_zero.mp this

/-- **`vacuum_unique` holds in the model.** The boost alone already forces it. -/
theorem vacuum_unique_model {Δ : ℝ} (ψ : HH) (h : ∀ g : PoincareCover, U Δ g ψ = ψ) :
    ∃ c : ℂ, ψ = c • vac := by
  refine ⟨ψ 0, ?_⟩
  apply Lp.ext
  filter_upwards [eq_on_atom_of_boost_fixed ψ (h g₀), vac_coeFn, Lp.coeFn_smul (ψ 0) vac]
    with p hp1 hp2 hp3
  rw [hp3, Pi.smul_apply, hp2]
  by_cases h0 : p = 0
  · subst h0
    simp
  · rw [hp1 h0, Set.indicator_of_notMem (by simpa using h0), smul_zero]

#print axioms U_vac
#print axioms boost_nullVec
#print axioms φ_Tmap
#print axioms wander
#print axioms eq_on_atom_of_boost_fixed
#print axioms vacuum_unique_model

end WightmanTie.ZeroMomentumModel
end PhysProof
