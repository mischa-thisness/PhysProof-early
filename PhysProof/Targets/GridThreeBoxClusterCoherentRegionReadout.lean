import PhysProof.Targets.GridThreeBoxClusterCoherentRegionClassification

/-!
# Perfect binary readout on the coherent pair's distinguishing regions

For the actual normalized coherent plus/minus vectors, choose the bit at F
when available, otherwise G, otherwise the Bell phase on HK. The last branch
uses the actual absence of F and G; its two restricted labels then coincide
between the two coherent sectors. Positive effects on the entire local space,
including unused configurations, earn a normalized binary POVM.

Actual Born laws give perfect equal-prior discrimination exactly when the
region contains F, G, or both H and K. This is fixed-pair classical readout,
not a claim that every measurement is informative, a projective family on all
regions, coherent recovery, or general quantum error correction.

The private Gram/remainder and trace calculations adapt the reviewed
original-pair RegionReadout proof. That leaf is not imported or required.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators ComplexOrder Matrix RealInnerProductSpace
namespace PhysProof.GridAreaLaw
open GridQuantumState
open PhysProof.QuantumDarwinism.FiniteQuantumRecordDiscrimination

private abbrev eligible (A : Finset (Vertex 3)) : Prop :=
  (1, 2) ∈ A ∨ (1, 1) ∈ A ∨ ((0, 1) ∈ A ∧ (0, 0) ∈ A)
private abbrev d (A : Finset (Vertex 3)) := RegionConfiguration 2 A
private abbrev c := threeBoxClusterConfiguration
private abbrev b (i : Fin 4) := productGround (c i)
private abbrev r : ℂ := (Real.sqrt (1 / 2 : ℝ) : ℂ)
private def u (A : Finset (Vertex 3)) (i : Fin 4) : d A := fun v => c i v.val
private abbrev e (A : Finset (Vertex 3)) (i : Fin 4) : d A → ℂ := Pi.single (u A i) 1
private def sparse (A : Finset (Vertex 3)) : Matrix (d A) (d A) ℂ :=
  Matrix.single (u A 1) (u A 0) 1 + Matrix.single (u A 0) (u A 1) 1
private def bitPhase (A : Finset (Vertex 3)) (t : Vertex 3) (ht : t ∈ A) :
    Matrix (d A) (d A) ℂ :=
  Matrix.diagonal (fun x => if x ⟨t, ht⟩ = 0 then 1 else -1)
private def Q (A : Finset (Vertex 3)) : Matrix (d A) (d A) ℂ := by
  classical
  exact if hF : (1, 2) ∈ A then bitPhase A (1, 2) hF
    else if hG : (1, 1) ∈ A then bitPhase A (1, 1) hG else sparse A

private theorem bit_positive (A : Finset (Vertex 3)) (t : Vertex 3) (ht : t ∈ A) :
    (1 + bitPhase A t ht).PosSemidef ∧ (1 - bitPhase A t ht).PosSemidef := by
  have hp : 1 + bitPhase A t ht = Matrix.diagonal
      (fun x : d A => 1 + if x ⟨t, ht⟩ = 0 then (1 : ℂ) else -1) := by
    ext x y
    by_cases hxy : x = y
    · subst y; simp [bitPhase]
    · simp [bitPhase, hxy]
  have hm : 1 - bitPhase A t ht = Matrix.diagonal
      (fun x : d A => 1 - if x ⟨t, ht⟩ = 0 then (1 : ℂ) else -1) := by
    ext x y
    by_cases hxy : x = y
    · subst y; simp [bitPhase]
    · simp [bitPhase, hxy]
  constructor
  · rw [hp]
    apply Matrix.posSemidef_diagonal_iff.mpr
    intro x
    split_ifs <;> norm_num
  · rw [hm]
    apply Matrix.posSemidef_diagonal_iff.mpr
    intro x
    split_ifs <;> norm_num

private theorem two_labels_ne (A : Finset (Vertex 3)) (hH : (0, 1) ∈ A) :
    u A 0 ≠ u A 1 := by
  intro h
  have hc : c 0 (0, 1) ≠ c 1 (0, 1) := by decide
  exact hc (congrFun h ⟨(0, 1), hH⟩)

private def remainder (A : Finset (Vertex 3)) : Matrix (d A) (d A) ℂ :=
  Matrix.diagonal (fun x => if x = u A 0 ∨ x = u A 1 then 0 else 1)

private theorem remainder_positive (A : Finset (Vertex 3)) :
    (remainder A).PosSemidef := by
  apply Matrix.posSemidef_diagonal_iff.mpr
  intro x
  split_ifs <;> norm_num

private theorem diagonal_decomposition (A : Finset (Vertex 3)) (hn : u A 0 ≠ u A 1) :
    Matrix.single (u A 0) (u A 0) (1 : ℂ) + Matrix.single (u A 1) (u A 1) 1 +
      remainder A = 1 := by
  have hv : (fun x : d A => Pi.single (u A 0) (1 : ℂ) x + Pi.single (u A 1) 1 x +
      (if x = u A 0 ∨ x = u A 1 then 0 else 1)) = fun _ : d A => (1 : ℂ) := by
    funext x
    by_cases h0 : x = u A 0
    · subst x; norm_num [Pi.single_apply, hn, Ne.symm hn]
    by_cases h1 : x = u A 1
    · subst x; norm_num [Pi.single_apply, hn, Ne.symm hn]
    simp [h0, h1]
  ext x y
  by_cases hxy : x = y
  · subst y
    simpa only [Matrix.add_apply, Matrix.single_apply, and_self, remainder,
      Matrix.diagonal_apply_eq, Matrix.one_apply_eq, Pi.single_apply, eq_comm]
      using congrFun hv x
  · have hs (i : Fin 4) : ¬ (u A i = x ∧ u A i = y) := by
      rintro ⟨hx, hy⟩
      exact hxy (hx.symm.trans hy)
    simp [hs, remainder, hxy]

private theorem star_e (A : Finset (Vertex 3)) (i : Fin 4) : star (e A i) = e A i := by
  funext x
  simp [e, Pi.single_apply]

private theorem sparse_positive (A : Finset (Vertex 3)) (hn : u A 0 ≠ u A 1) :
    (1 + sparse A).PosSemidef ∧ (1 - sparse A).PosSemidef := by
  have hp : 1 + sparse A =
      Matrix.vecMulVec (e A 0 + e A 1) (star (e A 0 + e A 1)) + remainder A := by
    simp only [star_add, star_e, Matrix.add_vecMulVec, Matrix.vecMulVec_add]
    simp only [e, ← Matrix.single_eq_single_vecMulVec_single]
    rw [← diagonal_decomposition A hn]
    unfold sparse
    abel
  have hm : 1 - sparse A =
      Matrix.vecMulVec (e A 0 - e A 1) (star (e A 0 - e A 1)) + remainder A := by
    simp only [star_sub, star_e, Matrix.sub_vecMulVec, Matrix.vecMulVec_sub]
    simp only [e, ← Matrix.single_eq_single_vecMulVec_single]
    rw [← diagonal_decomposition A hn]
    unfold sparse
    abel
  constructor
  · rw [hp]
    exact (Matrix.posSemidef_vecMulVec_self_star _).add (remainder_positive A)
  · rw [hm]
    exact (Matrix.posSemidef_vecMulVec_self_star _).add (remainder_positive A)

private theorem Q_positive (A : Finset (Vertex 3)) (hA : eligible A) :
    (1 + Q A).PosSemidef ∧ (1 - Q A).PosSemidef := by
  classical
  by_cases hF : (1, 2) ∈ A
  · simpa only [Q, dite_eq_left hF] using bit_positive A (1, 2) hF
  by_cases hG : (1, 1) ∈ A
  · simpa only [Q, dite_eq_right hF, dite_eq_left hG] using bit_positive A (1, 1) hG
  have hHK : (0, 1) ∈ A ∧ (0, 0) ∈ A := by tauto
  simpa only [Q, dite_eq_right hF, dite_eq_right hG] using
    sparse_positive A (two_labels_ne A hHK.1)

private theorem half_nonneg : (0 : ℂ) ≤ 1 / 2 := by
  norm_num [Complex.nonneg_iff]
private def plusEffect (A : Finset (Vertex 3)) (hA : eligible A) : HermitianMat (d A) ℂ :=
  ⟨(1 / 2 : ℂ) • (1 + Q A), ((Q_positive A hA).1.smul half_nonneg).1⟩
private theorem minus_effect_matrix (A : Finset (Vertex 3)) (hA : eligible A) :
    (1 - plusEffect A hA).mat = (1 / 2 : ℂ) • (1 - Q A) := by
  change (1 : Matrix (d A) (d A) ℂ) - (1 / 2 : ℂ) • (1 + Q A) = _
  ext x y
  simp only [Matrix.sub_apply, Matrix.add_apply, Matrix.smul_apply, smul_eq_mul]
  ring
private theorem plusEffect_bounds (A : Finset (Vertex 3)) (hA : eligible A) :
    0 ≤ plusEffect A hA ∧ plusEffect A hA ≤ 1 := by
  constructor
  · exact HermitianMat.zero_le_iff.mpr ((Q_positive A hA).1.smul half_nonneg)
  · apply sub_nonneg.mp
    apply HermitianMat.zero_le_iff.mpr
    rw [minus_effect_matrix A hA]
    exact (Q_positive A hA).2.smul half_nonneg

/-- Actual binary POVM choosing F, otherwise G, otherwise the coherent HK phase. -/
def threeBoxClusterCoherentRegionReadout (A : Finset (Vertex 3))
    (hA : (1, 2) ∈ A ∨ (1, 1) ∈ A ∨ ((0, 1) ∈ A ∧ (0, 0) ∈ A)) :
    POVM (Fin 2) (RegionConfiguration 2 A) :=
  effectPOVM (plusEffect A hA) (plusEffect_bounds A hA).1 (plusEffect_bounds A hA).2

private theorem cluster_superposition :
    threeBoxClusterState = (1 / 2 : ℂ) • (b 0 + b 1 + b 2 - b 3) := by
  ext x
  change (∑ i : Fin 4, (if x = c i then (1 : ℂ) else 0) *
    (if i = 3 then -(1 / 2) else 1 / 2)) = _
  simp [Fin.sum_univ_four, b, productGround, PiLp.single_apply]
  split_ifs <;> ring

private theorem coherent_superposition :
    threeBoxClusterCoherentPlus = r • (b 0 + b 1) ∧
      threeBoxClusterCoherentMinus = r • (b 2 - b 3) := by
  rw [threeBoxClusterCoherentPlus, threeBoxClusterCoherentMinus,
    cluster_superposition, threeBoxClusterPartner]
  constructor <;> module

private theorem basis_energy (T : Operator 3 2) (i j : Fin 4) :
    inner ℂ (b i) (asMap T (b j)) = T (c i) (c j) := by
  simp [b, productGround, EuclideanSpace.inner_single_left, asMap_apply, PiLp.single_apply]

private theorem coherent_energies (T : Operator 3 2) :
    inner ℂ threeBoxClusterCoherentPlus (asMap T threeBoxClusterCoherentPlus) =
        (1 / 2 : ℂ) * (T (c 0) (c 0) + T (c 0) (c 1) + T (c 1) (c 0) + T (c 1) (c 1)) ∧
      inner ℂ threeBoxClusterCoherentMinus (asMap T threeBoxClusterCoherentMinus) =
        (1 / 2 : ℂ) * (T (c 2) (c 2) - T (c 2) (c 3) - T (c 3) (c 2) + T (c 3) (c 3)) := by
  have hr : r ^ 2 = (1 / 2 : ℂ) := by
    rw [← Complex.ofReal_pow, Real.sq_sqrt (by norm_num)]
    norm_num
  have hs : starRingEnd ℂ r = r := by simp [r]
  rw [coherent_superposition.1, coherent_superposition.2]
  constructor <;>
    simp only [map_smul, map_add, map_sub, inner_smul_left, inner_smul_right,
      inner_add_left, inner_add_right, inner_sub_left, inner_sub_right, basis_energy, hs] <;>
    ring_nf <;> simp only [hr] <;> ring

private theorem bit_expectations (A : Finset (Vertex 3)) (t : Vertex 3) (ht : t ∈ A)
    (htFG : t = (1, 2) ∨ t = (1, 1)) :
    inner ℂ threeBoxClusterCoherentPlus
        (asMap (liftLocal A (bitPhase A t ht)) threeBoxClusterCoherentPlus) = 1 ∧
      inner ℂ threeBoxClusterCoherentMinus
        (asMap (liftLocal A (bitPhase A t ht)) threeBoxClusterCoherentMinus) = -1 := by
  have hi : Function.Injective c := by decide
  have hb (i : Fin 4) : c i t = if i < 2 then 0 else 1 := by
    rcases htFG with rfl | rfl <;> fin_cases i <;> rfl
  have he (i j : Fin 4) : liftLocal A (bitPhase A t ht) (c i) (c j) =
      if i = j then (if i < 2 then (1 : ℂ) else -1) else 0 := by
    simp only [bitPhase, liftLocal_diagonal, Matrix.diagonal_apply, hi.eq_iff]
    fin_cases i <;> fin_cases j <;> norm_num [hb]
  have hp := coherent_energies (liftLocal A (bitPhase A t ht))
  norm_num [he] at hp
  exact hp

private theorem sparse_expectations (A : Finset (Vertex 3))
    (hF : (1, 2) ∉ A) (hG : (1, 1) ∉ A) (hH : (0, 1) ∈ A) (hK : (0, 0) ∈ A) :
    inner ℂ threeBoxClusterCoherentPlus
        (asMap (liftLocal A (sparse A)) threeBoxClusterCoherentPlus) = 1 ∧
      inner ℂ threeBoxClusterCoherentMinus
        (asMap (liftLocal A (sparse A)) threeBoxClusterCoherentMinus) = -1 := by
  have h20 : u A 2 = u A 0 := by
    have hc : ∀ v : Vertex 3, v ≠ (1, 2) → v ≠ (1, 1) → c 2 v = c 0 v := by decide
    funext v
    exact hc v.val (fun h => hF (h ▸ v.property)) (fun h => hG (h ▸ v.property))
  have h31 : u A 3 = u A 1 := by
    have hc : ∀ v : Vertex 3, v ≠ (1, 2) → v ≠ (1, 1) → c 3 v = c 1 v := by decide
    funext v
    exact hc v.val (fun h => hF (h ▸ v.property)) (fun h => hG (h ▸ v.property))
  have hnot (v : Vertex 3) (hv : v ∉ A) : v ≠ (0, 1) ∧ v ≠ (0, 0) := by
    constructor <;> intro h <;> subst v
    · exact hv hH
    · exact hv hK
  have h01 : ∀ v, v ∉ A → c 0 v = c 1 v := by
    have hc : ∀ v : Vertex 3, v ≠ (0, 1) → v ≠ (0, 0) → c 0 v = c 1 v := by decide
    exact fun v hv => hc v (hnot v hv).1 (hnot v hv).2
  have h23 : ∀ v, v ∉ A → c 2 v = c 3 v := by
    have hc : ∀ v : Vertex 3, v ≠ (0, 1) → v ≠ (0, 0) → c 2 v = c 3 v := by decide
    exact fun v hv => hc v (hnot v hv).1 (hnot v hv).2
  have he (i j : Fin 4) (hij : ∀ v, v ∉ A → c i v = c j v) :
      liftLocal A (sparse A) (c i) (c j) = (sparse A) (u A i) (u A j) := by
    exact ite_eq_left hij
  have hp := coherent_energies (liftLocal A (sparse A))
  rw [he 0 0 (fun _ _ => rfl), he 0 1 h01, he 1 0 (fun v hv => (h01 v hv).symm),
    he 1 1 (fun _ _ => rfl), he 2 2 (fun _ _ => rfl), he 2 3 h23,
    he 3 2 (fun v hv => (h23 v hv).symm), he 3 3 (fun _ _ => rfl)] at hp
  have hn := two_labels_ne A hH
  norm_num [sparse, Matrix.single_apply, h20, h31, hn, Ne.symm hn] at hp
  simpa only [sparse, liftLocal_add] using hp

private theorem Q_expectations (A : Finset (Vertex 3)) (hA : eligible A) :
    inner ℂ threeBoxClusterCoherentPlus
        (asMap (liftLocal A (Q A)) threeBoxClusterCoherentPlus) = 1 ∧
      inner ℂ threeBoxClusterCoherentMinus
        (asMap (liftLocal A (Q A)) threeBoxClusterCoherentMinus) = -1 := by
  classical
  by_cases hF : (1, 2) ∈ A
  · simpa only [Q, dite_eq_left hF] using bit_expectations A (1, 2) hF (Or.inl rfl)
  by_cases hG : (1, 1) ∈ A
  · simpa only [Q, dite_eq_right hF, dite_eq_left hG] using
      bit_expectations A (1, 1) hG (Or.inr rfl)
  have hHK : (0, 1) ∈ A ∧ (0, 0) ∈ A := by tauto
  simpa only [Q, dite_eq_right hF, dite_eq_right hG] using
    sparse_expectations A hF hG hHK.1 hHK.2

private theorem effects (A : Finset (Vertex 3)) (hA : eligible A) :
    ((threeBoxClusterCoherentRegionReadout A hA).mats 0).mat = (1 / 2 : ℂ) • (1 + Q A) ∧
      ((threeBoxClusterCoherentRegionReadout A hA).mats 1).mat = (1 / 2 : ℂ) • (1 - Q A) :=
  ⟨rfl, minus_effect_matrix A hA⟩

private theorem born_pair (A : Finset (Vertex 3)) (hA : eligible A) (ρ : MState (d A)) :
    ((threeBoxClusterCoherentRegionReadout A hA).measure ρ 0 : ℝ) =
        (1 + ((Q A) * ρ.m).trace.re) / 2 ∧
      ((threeBoxClusterCoherentRegionReadout A hA).measure ρ 1 : ℝ) =
        (1 - ((Q A) * ρ.m).trace.re) / 2 := by
  have ht : ρ.m.trace.re = 1 := ρ.tr
  constructor
  · change ⟪(threeBoxClusterCoherentRegionReadout A hA).mats 0, ρ.M⟫ = _
    rw [HermitianMat.inner_eq_re_trace, (effects A hA).1]
    simp only [Matrix.smul_mul, Matrix.add_mul, one_mul, Matrix.trace_smul,
      Matrix.trace_add, smul_eq_mul]
    norm_num [Complex.mul_re, ht]
    ring
  · change ⟪(threeBoxClusterCoherentRegionReadout A hA).mats 1, ρ.M⟫ = _
    rw [HermitianMat.inner_eq_re_trace, (effects A hA).2]
    simp only [Matrix.smul_mul, Matrix.sub_mul, one_mul, Matrix.trace_smul,
      Matrix.trace_sub, smul_eq_mul]
    norm_num [Complex.mul_re, ht]
    ring

/-- All four actual deterministic Born laws and equal-prior success one. -/
theorem threeBoxClusterCoherentRegionReadout_perfect (A : Finset (Vertex 3))
    (hA : (1, 2) ∈ A ∨ (1, 1) ∈ A ∨ ((0, 1) ∈ A ∧ (0, 0) ∈ A)) :
    let ρ := reducedMState threeBoxClusterCoherentPlus threeBoxClusterCoherent_norm_orthogonal.1 A
    let σ := reducedMState threeBoxClusterCoherentMinus
      threeBoxClusterCoherent_norm_orthogonal.2.1 A
    ((threeBoxClusterCoherentRegionReadout A hA).measure ρ 0 : ℝ) = 1 ∧
      ((threeBoxClusterCoherentRegionReadout A hA).measure ρ 1 : ℝ) = 0 ∧
      ((threeBoxClusterCoherentRegionReadout A hA).measure σ 0 : ℝ) = 0 ∧
      ((threeBoxClusterCoherentRegionReadout A hA).measure σ 1 : ℝ) = 1 ∧
      binarySuccess ρ σ (threeBoxClusterCoherentRegionReadout A hA) = 1 := by
  dsimp only
  have hp := born_pair A hA
    (reducedMState threeBoxClusterCoherentPlus threeBoxClusterCoherent_norm_orthogonal.1 A)
  have hm := born_pair A hA
    (reducedMState threeBoxClusterCoherentMinus threeBoxClusterCoherent_norm_orthogonal.2.1 A)
  simp only [reducedMState_matrix, ← inner_liftLocal_eq_trace_reducedDensity,
    (Q_expectations A hA).1] at hp
  simp only [reducedMState_matrix, ← inner_liftLocal_eq_trace_reducedDensity,
    (Q_expectations A hA).2] at hm
  norm_num at hp hm
  exact ⟨hp.1, hp.2, hm.1, hm.2, by simp [binarySuccess, hp.1, hm.2]⟩

/-- Perfect binary discrimination exists exactly on the classified coherent regions. -/
theorem threeBoxClusterCoherent_perfect_region_readout_iff (A : Finset (Vertex 3)) :
    let ρ := reducedMState threeBoxClusterCoherentPlus threeBoxClusterCoherent_norm_orthogonal.1 A
    let σ := reducedMState threeBoxClusterCoherentMinus
      threeBoxClusterCoherent_norm_orthogonal.2.1 A
    (∃ Λ : POVM (Fin 2) (RegionConfiguration 2 A),
      (Λ.measure ρ 0 : ℝ) = 1 ∧ (Λ.measure σ 1 : ℝ) = 1) ↔
      (1, 2) ∈ A ∨ (1, 1) ∈ A ∨ ((0, 1) ∈ A ∧ (0, 0) ∈ A) := by
  dsimp only
  constructor
  · rintro ⟨Λ, h0, h1⟩
    apply (threeBoxClusterCoherent_reducedDensity_ne_iff A).mp
    intro heq
    have hm : reducedMState threeBoxClusterCoherentPlus
        threeBoxClusterCoherent_norm_orthogonal.1 A =
        reducedMState threeBoxClusterCoherentMinus threeBoxClusterCoherent_norm_orthogonal.2.1 A :=
      MState.ext_m heq
    have hs : binarySuccess
        (reducedMState threeBoxClusterCoherentPlus threeBoxClusterCoherent_norm_orthogonal.1 A)
        (reducedMState threeBoxClusterCoherentMinus threeBoxClusterCoherent_norm_orthogonal.2.1 A)
        Λ = 1 := by simp [binarySuccess, h0, h1]
    rw [← hm] at hs
    have hh := (identical_control
      (reducedMState threeBoxClusterCoherentPlus threeBoxClusterCoherent_norm_orthogonal.1 A)).2.2 Λ
    linarith
  · intro hA
    have hp := threeBoxClusterCoherentRegionReadout_perfect A hA
    exact ⟨threeBoxClusterCoherentRegionReadout A hA, hp.1, hp.2.2.2.1⟩

-- Each branch is instantiated on its smallest distinguishing region.
example : binarySuccess
    (reducedMState threeBoxClusterCoherentPlus threeBoxClusterCoherent_norm_orthogonal.1 {(1, 2)})
    (reducedMState threeBoxClusterCoherentMinus
      threeBoxClusterCoherent_norm_orthogonal.2.1 {(1, 2)})
    (threeBoxClusterCoherentRegionReadout {(1, 2)} (by decide)) = 1 :=
  (threeBoxClusterCoherentRegionReadout_perfect _ (by decide)).2.2.2.2

example : binarySuccess
    (reducedMState threeBoxClusterCoherentPlus threeBoxClusterCoherent_norm_orthogonal.1 {(1, 1)})
    (reducedMState threeBoxClusterCoherentMinus
      threeBoxClusterCoherent_norm_orthogonal.2.1 {(1, 1)})
    (threeBoxClusterCoherentRegionReadout {(1, 1)} (by decide)) = 1 :=
  (threeBoxClusterCoherentRegionReadout_perfect _ (by decide)).2.2.2.2

private abbrev HK : Finset (Vertex 3) := {(0, 1), (0, 0)}
example : binarySuccess
    (reducedMState threeBoxClusterCoherentPlus threeBoxClusterCoherent_norm_orthogonal.1 HK)
    (reducedMState threeBoxClusterCoherentMinus threeBoxClusterCoherent_norm_orthogonal.2.1 HK)
    (threeBoxClusterCoherentRegionReadout HK (by decide)) = 1 :=
  (threeBoxClusterCoherentRegionReadout_perfect _ (by decide)).2.2.2.2

-- Every binary strategy fails on the actual six-site complement of F,G,H.
example :
    let A : Finset (Vertex 3) := {(1, 2), (1, 1), (0, 1)}ᶜ
    A.card = 6 ∧ ∀ Λ : POVM (Fin 2) (RegionConfiguration 2 A),
      binarySuccess
        (reducedMState threeBoxClusterCoherentPlus threeBoxClusterCoherent_norm_orthogonal.1 A)
        (reducedMState threeBoxClusterCoherentMinus threeBoxClusterCoherent_norm_orthogonal.2.1 A)
        Λ = 1 / 2 := by
  dsimp only
  refine ⟨by decide, ?_⟩
  intro Λ
  have heq : reducedDensity threeBoxClusterCoherentPlus {(1, 2), (1, 1), (0, 1)}ᶜ =
      reducedDensity threeBoxClusterCoherentMinus {(1, 2), (1, 1), (0, 1)}ᶜ := by
    by_contra h
    have hc := (threeBoxClusterCoherent_reducedDensity_ne_iff _).mp h
    norm_num at hc
  have hm : reducedMState threeBoxClusterCoherentPlus
      threeBoxClusterCoherent_norm_orthogonal.1 {(1, 2), (1, 1), (0, 1)}ᶜ =
      reducedMState threeBoxClusterCoherentMinus
        threeBoxClusterCoherent_norm_orthogonal.2.1 {(1, 2), (1, 1), (0, 1)}ᶜ :=
    MState.ext_m heq
  rw [← hm]
  exact (identical_control _).2.2 Λ

private def unused : d HK := fun v => if v.val = (0, 0) then 1 else 0
-- The unused HK pattern 01 receives one half from each effect, not a projective law.
example :
    ((threeBoxClusterCoherentRegionReadout HK (by decide)).measure
      (MState.pure (Ket.basis unused)) 0 : ℝ) = 1 / 2 ∧
    ((threeBoxClusterCoherentRegionReadout HK (by decide)).measure
      (MState.pure (Ket.basis unused)) 1 : ℝ) = 1 / 2 := by
  have hu : unused ≠ u HK 0 ∧ unused ≠ u HK 1 := by decide
  have hρ : (MState.pure (Ket.basis unused)).m = Matrix.single unused unused (1 : ℂ) := by
    ext x y
    rw [MState.pure_apply]
    simp only [Ket.apply, Ket.basis]
    by_cases hx : unused = x <;> by_cases hy : unused = y <;>
      simp [Matrix.single_apply, hx, hy]
  have hp := born_pair HK (by decide) (MState.pure (Ket.basis unused))
  rw [hρ, Matrix.trace_mul_single] at hp
  simpa [Q, HK, sparse, Matrix.single_apply, hu.1, hu.2, eq_comm] using hp

#check threeBoxClusterCoherentRegionReadout
#check threeBoxClusterCoherentRegionReadout_perfect
#check threeBoxClusterCoherent_perfect_region_readout_iff
assert_pure_kernel threeBoxClusterCoherentRegionReadout
assert_pure_kernel threeBoxClusterCoherentRegionReadout_perfect
assert_pure_kernel threeBoxClusterCoherent_perfect_region_readout_iff
#print axioms threeBoxClusterCoherentRegionReadout
#print axioms threeBoxClusterCoherentRegionReadout_perfect
#print axioms threeBoxClusterCoherent_perfect_region_readout_iff
end PhysProof.GridAreaLaw
