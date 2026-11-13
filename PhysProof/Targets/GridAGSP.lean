/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Targets.GridAreaLaw
import PhysProof.Physics.Quantum.GridEdgeBell

/-!
# Dynamical spectral filters, cut Schmidt rank, and the AGSP area-law bridge

This module builds the pure-kernel dynamical and entanglement-rank bridge
connecting local gapped grid Hamiltonians (`IsGridHamiltonian`, `UniqueGround`,
`FullSystemGap`) to cut-factorized Approximate Ground State Projections (AGSPs)
and boundary-scaled von Neumann entropy (`GridAreaLaw.boundary`):

1. **Local grid Hamiltonian spectral ceiling**: from `IsGridHamiltonian J hv he`,
   the triangle inequality bounds `opNorm (Hamiltonian hv he)` by
   `(Fintype.card (Vertex L) + Fintype.card (Edge L)) * J` and explicitly by
   `(3 * L ^ 2) * J` (`card (Vertex L) = L ^ 2`, `card (Edge L) ≤ 2 * L ^ 2`),
   yielding quadratic-form and ground-energy ceilings.
2. **Spectral-gap polynomial filter contraction**: for a Hermitian Hamiltonian
   with `UniqueGround H Ω E₀`, `FullSystemGap H Ω E₀ Δ` (`0 < Δ`), and Rayleigh
   ceiling `E_max`, both the endpoint affine filter `spectralStepCLM` and the
   optimal shifted-center Richardson filter `richardsonFilterCLM` fix `Ω`,
   preserve `(ℂ ∙ Ω)ᗮ`, and contract every orthogonal state in `State L q` norm
   at rate `((E_max - E₀ - Δ) / (E_max - E₀ + Δ)) ^ m` via self-adjoint
   polarization on the invariant orthogonal complement.
3. **Cut Schmidt rank, `IsCutOperatorAGSP`, and rank-`D` entropy bound**:
   applying a `D`-term `(A, Aᶜ)` tensor-product operator (`HasCutSchmidtRankLe`)
   to a cut-product state produces a state whose `coefficientMatrix` factors
   through `Fin D` (`HasStateSchmidtRankLe`). Combining `Matrix.rank` bounds
   with `rank_eq_card_non_zero_eigs` and concave Jensen on `Real.negMulLog`
   yields `vonNeumannEntropy Ω A ≤ Real.log D` and the exact boundary-factored
   AGSP area law `vonNeumannEntropy Ω A ≤ Real.log d_cut * boundary A`.
4. **Controls on `L = 2, q = 2`**: explicit `-|0⟩⟨0|` onsite product model with
   `D = 1` exact AGSP, an entangled Bell dimer across `((0, 0), (0, 1))` tightly
   saturating `Real.log 2 ≤ Real.log 2` while refuting `D = 1`, and a negative
   control proving the zero Hamiltonian fails `FullSystemGap` for every `Δ > 0`.

**Honest scope relative to `UniformAreaLaw`**: `GridAreaLaw.uniform_area_law_unconditional`
remains open and unmodified. A global polynomial filter in `Hamiltonian hv he` uses
the bulk spectral ceiling `E_max = 3 * L ^ 2 * J`, so constant contraction requires
polynomial degree `m = O(L ^ 2 * J / Δ)`, and naive expansion of `H ^ m` includes
bulk terms whose cut rank grows with lattice volume rather than `exp(O(boundary A))`.
Closing `UniformAreaLaw` still requires 2D spatial Hamiltonian truncation and
multi-scale detectability coarse-graining (Arad–Kitaev–Landau–Vazirani;
Anshu–Arad–Vidick) to build boundary-localized AGSPs with lower-bounded product
overlap and controlled Fannes–Audenaert tail entropy.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators ComplexOrder Matrix Matrix.Norms.L2Operator
open Kronecker

namespace PhysProof.GridAreaLaw
open GridQuantumState

/-! ## 1. Local grid Hamiltonian spectral ceiling -/

/-- An `L × L` open square grid has `L ^ 2` vertices. -/
theorem card_vertex (L : ℕ) : Fintype.card (Vertex L) = L ^ 2 := by
  simp [Vertex, sq]

/-- Each forward-oriented grid edge is uniquely determined by its orientation bit
(vertical vs. horizontal) together with its source vertex. -/
def edgeDirSource {L : ℕ} (e : Edge L) : Bool × Vertex L :=
  (decide (e.val.1.1 = e.val.2.1), e.val.1)

theorem edgeDirSource_injective (L : ℕ) :
    Function.Injective (edgeDirSource (L := L)) := by
  intro e f hef
  have hb : decide (e.val.1.1 = e.val.2.1) = decide (f.val.1.1 = f.val.2.1) :=
    congrArg Prod.fst hef
  have hv : e.val.1 = f.val.1 := congrArg Prod.snd hef
  apply Subtype.ext
  apply Prod.ext hv
  rcases e.property with ⟨he₁, he₂⟩ | ⟨he₁, he₂⟩
  · have hne_e : e.val.1.1 ≠ e.val.2.1 := by
      intro h
      have := congrArg Fin.val h
      omega
    have hne_f : f.val.1.1 ≠ f.val.2.1 := by
      simpa [hne_e] using hb.symm
    rcases f.property with ⟨hf₁, hf₂⟩ | ⟨hf₁, _⟩
    · apply Prod.ext
      · apply Fin.ext
        have hv1 := congrArg (fun u : Vertex L => u.1.val) hv
        omega
      · exact he₂.symm.trans ((congrArg Prod.snd hv).trans hf₂)
    · exact (hne_f hf₁).elim
  · have h_f : f.val.1.1 = f.val.2.1 := by
      simpa [he₁] using hb.symm
    rcases f.property with ⟨hf₁, _⟩ | ⟨_, hf₂⟩
    · have := congrArg Fin.val h_f
      omega
    · apply Prod.ext
      · exact he₁.symm.trans ((congrArg Prod.fst hv).trans h_f)
      · apply Fin.ext
        have hv2 := congrArg (fun u : Vertex L => u.2.val) hv
        omega

/-- An `L × L` open square grid has at most `2 * L ^ 2` forward edges. -/
theorem card_edge_le (L : ℕ) : Fintype.card (Edge L) ≤ 2 * L ^ 2 := by
  calc
    Fintype.card (Edge L) ≤ Fintype.card (Bool × Vertex L) :=
      Fintype.card_le_of_injective edgeDirSource (edgeDirSource_injective L)
    _ = 2 * L ^ 2 := by simp [Vertex, sq]

/-- Triangle-inequality operator-norm ceiling for a local grid Hamiltonian in terms
of the exact vertex and edge counts. -/
theorem opNorm_hamiltonian_le_card {L q : ℕ} {J : ℝ}
    {hv : Vertex L → Operator L q} {he : Edge L → Operator L q}
    (hH : IsGridHamiltonian J hv he) :
    opNorm (Hamiltonian hv he) ≤
      ((Fintype.card (Vertex L) : ℝ) + Fintype.card (Edge L)) * J := by
  classical
  unfold opNorm Hamiltonian asMap
  rw [map_add, map_sum, map_sum]
  calc
    ‖(∑ x : Vertex L, Matrix.toEuclideanCLM (n := Configuration L q) (𝕜 := ℂ) (hv x)) +
        ∑ x : Edge L, Matrix.toEuclideanCLM (n := Configuration L q) (𝕜 := ℂ) (he x)‖
      ≤ ‖∑ x : Vertex L, Matrix.toEuclideanCLM (n := Configuration L q) (𝕜 := ℂ) (hv x)‖ +
          ‖∑ x : Edge L, Matrix.toEuclideanCLM (n := Configuration L q) (𝕜 := ℂ) (he x)‖ :=
        norm_add_le _ _
    _ ≤ (∑ x : Vertex L, opNorm (hv x)) + ∑ x : Edge L, opNorm (he x) :=
        add_le_add (norm_sum_le _ _) (norm_sum_le _ _)
    _ ≤ (∑ _x : Vertex L, J) + ∑ _x : Edge L, J :=
        add_le_add (Finset.sum_le_sum fun v _ => (hH.1 v).2)
          (Finset.sum_le_sum fun e _ => (hH.2.1 e).2)
    _ = ((Fintype.card (Vertex L) : ℝ) + Fintype.card (Edge L)) * J := by
        simp [add_mul]

/-- Explicit `3 * L ^ 2 * J` operator-norm ceiling for any local square-grid Hamiltonian. -/
theorem opNorm_hamiltonian_le {L q : ℕ} {J : ℝ}
    {hv : Vertex L → Operator L q} {he : Edge L → Operator L q}
    (hH : IsGridHamiltonian J hv he) :
    opNorm (Hamiltonian hv he) ≤ (3 * (L : ℝ) ^ 2) * J := by
  classical
  by_cases hL : L = 0
  · subst hL
    simp [Hamiltonian, opNorm, asMap]
  · have hpos : 0 < L := Nat.pos_of_ne_zero hL
    let v₀ : Vertex L := (⟨0, hpos⟩, ⟨0, hpos⟩)
    have hJ : 0 ≤ J := (norm_nonneg (asMap (hv v₀))).trans (hH.1 v₀).2
    have hcard : (Fintype.card (Vertex L) : ℝ) + Fintype.card (Edge L) ≤ 3 * (L : ℝ) ^ 2 := by
      have he_le : (Fintype.card (Edge L) : ℝ) ≤ 2 * (L : ℝ) ^ 2 := by
        exact_mod_cast card_edge_le L
      have hv_eq : (Fintype.card (Vertex L) : ℝ) = (L : ℝ) ^ 2 := by
        exact_mod_cast card_vertex L
      linarith
    exact (opNorm_hamiltonian_le_card hH).trans (mul_le_mul_of_nonneg_right hcard hJ)

/-- Cauchy–Schwarz upper bound on the real expectation quadratic form of any grid operator. -/
theorem abs_expectation_le_opNorm_mul_sq {L q : ℕ} (H : Operator L q) (ψ : State L q) :
    |(inner ℂ ψ (asMap H ψ)).re| ≤ opNorm H * ‖ψ‖ ^ 2 := by
  calc
    |(inner ℂ ψ (asMap H ψ)).re| ≤ ‖inner ℂ ψ (asMap H ψ)‖ := Complex.abs_re_le_norm _
    _ ≤ ‖ψ‖ * ‖asMap H ψ‖ := norm_inner_le_norm _ _
    _ ≤ ‖ψ‖ * (opNorm H * ‖ψ‖) :=
      mul_le_mul_of_nonneg_left ((asMap H).le_opNorm ψ) (norm_nonneg _)
    _ = opNorm H * ‖ψ‖ ^ 2 := by ring

/-- Quadratic-form bound specialized to a local grid Hamiltonian. -/
theorem abs_expectation_hamiltonian_le {L q : ℕ} {J : ℝ}
    {hv : Vertex L → Operator L q} {he : Edge L → Operator L q}
    (hH : IsGridHamiltonian J hv he) (ψ : State L q) :
    |(inner ℂ ψ (asMap (Hamiltonian hv he) ψ)).re| ≤
      opNorm (Hamiltonian hv he) * ‖ψ‖ ^ 2 ∧
    |(inner ℂ ψ (asMap (Hamiltonian hv he) ψ)).re| ≤
      (3 * (L : ℝ) ^ 2) * J * ‖ψ‖ ^ 2 := by
  have h1 := abs_expectation_le_opNorm_mul_sq (Hamiltonian hv he) ψ
  refine ⟨h1, h1.trans ?_⟩
  exact mul_le_mul_of_nonneg_right (opNorm_hamiltonian_le hH) (sq_nonneg ‖ψ‖)

/-- The ground-state energy of any operator with a normalized eigenstate is bounded
in magnitude (and hence from above) by `opNorm H`. -/
theorem groundEnergy_le_opNorm {L q : ℕ} {H : Operator L q} {Ω : State L q} {E₀ : ℝ}
    (hground : UniqueGround H Ω E₀) :
    |E₀| ≤ opNorm H ∧ E₀ ≤ opNorm H := by
  have hexp : (inner ℂ Ω (asMap H Ω)).re = E₀ := by
    rw [hground.2.1, inner_smul_right, inner_self_eq_norm_sq_to_K, hground.1]
    simp
  have habs : |E₀| ≤ opNorm H := by
    have h := abs_expectation_le_opNorm_mul_sq H Ω
    simpa [hexp, hground.1] using h
  exact ⟨habs, (le_abs_self E₀).trans habs⟩

/-! ## 2. Spectral-gap dynamical polynomial filter contraction -/

/-- Whenever a nonzero vector orthogonal to `Ω` exists, the spectral ceiling `E_max`
automatically lies at or above the excitation threshold `E₀ + Δ`. -/
theorem ground_add_gap_le_of_exists_orthogonal {L q : ℕ}
    {H : Operator L q} {Ω : State L q} {E₀ Δ E_max : ℝ}
    (hgap : FullSystemGap H Ω E₀ Δ)
    (hmax : ∀ ψ : State L q, (inner ℂ ψ (asMap H ψ)).re ≤ E_max * ‖ψ‖ ^ 2)
    (horth : ∃ ψ : State L q, ψ ≠ 0 ∧ inner ℂ Ω ψ = 0) :
    E₀ + Δ ≤ E_max := by
  obtain ⟨ψ, hne, hψ₀⟩ := horth
  have hpos : 0 < ‖ψ‖ ^ 2 := sq_pos_of_pos (norm_pos_iff.mpr hne)
  have hz : ‖inner ℂ Ω ψ‖ ^ 2 = 0 := by simp [hψ₀]
  have hlow := hgap ψ
  rw [hz] at hlow
  have hhigh := hmax ψ
  nlinarith

/-- Every grid of side `L ≥ 1` and onsite dimension `q ≥ 2` has at least two
orthogonal basis configurations, hence a nonzero state orthogonal to any `Ω`. -/
theorem exists_nonzero_orthogonal_grid {L q : ℕ} (hL : 1 ≤ L) (hq : 2 ≤ q)
    (Ω : State L q) :
    ∃ ψ : State L q, ψ ≠ 0 ∧ inner ℂ Ω ψ = 0 := by
  classical
  have hL0 : 0 < L := Nat.lt_of_lt_of_le Nat.zero_lt_one hL
  have hq0 : 0 < q := Nat.lt_of_lt_of_le Nat.zero_lt_two hq
  let c₀ : Configuration L q := fun _ => ⟨0, hq0⟩
  let c₁ : Configuration L q := fun _ => ⟨1, hq⟩
  have hc : c₀ ≠ c₁ := by
    intro h
    have hv := congrFun h (⟨0, hL0⟩, ⟨0, hL0⟩)
    simp [c₀, c₁] at hv
  let e₀ : State L q := PiLp.single 2 c₀ 1
  let e₁ : State L q := PiLp.single 2 c₁ 1
  by_cases h0 : inner ℂ Ω e₀ = 0
  · refine ⟨e₀, ?_, h0⟩
    intro he0
    have hn : ‖e₀‖ = 1 := by simp [e₀, PiLp.norm_single]
    simp [he0] at hn
  · let ψ : State L q := (inner ℂ Ω e₀) • e₁ - (inner ℂ Ω e₁) • e₀
    refine ⟨ψ, ?_, ?_⟩
    · intro hψ
      have hval := congrArg (fun f : State L q => f c₁) hψ
      change (inner ℂ Ω e₀) * e₁ c₁ - (inner ℂ Ω e₁) * e₀ c₁ = 0 at hval
      exact h0 (by simpa [e₀, e₁, hc] using hval)
    · rw [inner_sub_right, inner_smul_right, inner_smul_right]
      ring

/-- General affine spectral filter step `(c • 1 - asMap H) / (c - E₀)`. -/
def affineFilterStepCLM {L q : ℕ} (H : Operator L q) (c E₀ : ℝ) :
    State L q →L[ℂ] State L q :=
  (((c - E₀)⁻¹ : ℝ) : ℂ) • (((c : ℂ) • ContinuousLinearMap.id ℂ (State L q)) - asMap H)

/-- Endpoint rescaled spectral filter `(E_max • 1 - asMap H) / (E_max - E₀)`, mapping
spectrum in `[E₀ + Δ, E_max]` into `[0, 1 - Δ / (E_max - E₀)]`. -/
def spectralStepCLM {L q : ℕ} (H : Operator L q) (E₀ E_max : ℝ) :
    State L q →L[ℂ] State L q :=
  affineFilterStepCLM H E_max E₀

/-- Optimal Richardson / degree-1 Chebyshev center `(E_max + E₀ + Δ) / 2` balancing
the extreme excited eigenvalues `E₀ + Δ` and `E_max`. -/
def richardsonCenter (E₀ Δ E_max : ℝ) : ℝ :=
  (E_max + E₀ + Δ) / 2

/-- Optimal shifted-center spectral filter step with `c = (E_max + E₀ + Δ) / 2`. -/
def richardsonFilterCLM {L q : ℕ} (H : Operator L q) (E₀ Δ E_max : ℝ) :
    State L q →L[ℂ] State L q :=
  affineFilterStepCLM H (richardsonCenter E₀ Δ E_max) E₀

/-- Excited-space contraction factor `(E_max - E₀ - Δ) / (E_max - E₀ + Δ)` of
`richardsonFilterCLM`. -/
def richardsonRatio (E₀ Δ E_max : ℝ) : ℝ :=
  (E_max - E₀ - Δ) / (E_max - E₀ + Δ)

theorem richardsonRatio_bounds {E₀ Δ E_max : ℝ} (hΔ : 0 < Δ) (hceil : E₀ + Δ ≤ E_max) :
    0 ≤ richardsonRatio E₀ Δ E_max ∧ richardsonRatio E₀ Δ E_max < 1 := by
  unfold richardsonRatio
  have hden : 0 < E_max - E₀ + Δ := by linarith [hΔ, hceil]
  refine ⟨div_nonneg (by linarith [hceil]) hden.le, ?_⟩
  rw [div_lt_one hden]
  linarith [hΔ]

private theorem asMap_isSymmetric {L q : ℕ} {H : Operator L q} (hH : H.IsHermitian) :
    ∀ x y : State L q, inner ℂ (asMap H x) y = inner ℂ x (asMap H y) := by
  have hsym : (asMap H).toLinearMap.IsSymmetric := by
    simpa only [asMap, Matrix.coe_toEuclideanCLM_eq_toEuclideanLin] using
      (Matrix.isSymmetric_toEuclideanLin_iff.mpr hH)
  exact fun x y => hsym x y

private theorem affineFilterStepCLM_isSymmetric {L q : ℕ} {H : Operator L q}
    (hH : H.IsHermitian) (c E₀ : ℝ) :
    ∀ x y : State L q,
      inner ℂ (affineFilterStepCLM H c E₀ x) y =
        inner ℂ x (affineFilterStepCLM H c E₀ y) := by
  intro x y
  simp only [affineFilterStepCLM, smul_apply, sub_apply,
    ContinuousLinearMap.id_apply, inner_smul_left, inner_smul_right, inner_sub_left,
    inner_sub_right, Complex.conj_ofReal]
  rw [asMap_isSymmetric hH x y]

theorem affineFilterStepCLM_fixed_point {L q : ℕ} {H : Operator L q} {Ω : State L q}
    {c E₀ : ℝ} (heigen : asMap H Ω = (E₀ : ℂ) • Ω) (hc : c ≠ E₀) :
    affineFilterStepCLM H c E₀ Ω = Ω := by
  have hne : c - E₀ ≠ 0 := sub_ne_zero.mpr hc
  simp only [affineFilterStepCLM, smul_apply, sub_apply,
    ContinuousLinearMap.id_apply, heigen]
  rw [← sub_smul, smul_smul]
  have hscalar : (((c - E₀)⁻¹ : ℝ) : ℂ) * ((c : ℂ) - (E₀ : ℂ)) = 1 := by
    norm_cast
    exact inv_mul_cancel₀ hne
  rw [hscalar, one_smul]

/-- Powers of the endpoint spectral filter fix the ground state `Ω`. -/
theorem spectralStepCLM_pow_ground {L q : ℕ} {H : Operator L q} {Ω : State L q}
    {E₀ E_max : ℝ} (heigen : asMap H Ω = (E₀ : ℂ) • Ω) (hE : E₀ < E_max) (m : ℕ) :
    (spectralStepCLM H E₀ E_max ^ m) Ω = Ω := by
  induction m with
  | zero => simp
  | succ m ih =>
    rw [pow_succ']
    change spectralStepCLM H E₀ E_max ((spectralStepCLM H E₀ E_max ^ m) Ω) = Ω
    rw [ih]
    exact affineFilterStepCLM_fixed_point heigen (ne_of_gt hE)

/-- Powers of `richardsonFilterCLM` fix the ground state `Ω` (both as CLM power and
function iterate). -/
theorem richardsonFilterCLM_pow_ground {L q : ℕ} {H : Operator L q} {Ω : State L q}
    {E₀ Δ E_max : ℝ} (heigen : asMap H Ω = (E₀ : ℂ) • Ω)
    (hΔ : 0 < Δ) (hceil : E₀ + Δ ≤ E_max) (m : ℕ) :
    (richardsonFilterCLM H E₀ Δ E_max ^ m) Ω = Ω ∧
    (richardsonFilterCLM H E₀ Δ E_max)^[m] Ω = Ω := by
  have hc : richardsonCenter E₀ Δ E_max ≠ E₀ := by
    unfold richardsonCenter
    linarith [hΔ, hceil]
  have hstep : richardsonFilterCLM H E₀ Δ E_max Ω = Ω :=
    affineFilterStepCLM_fixed_point heigen hc
  induction m with
  | zero => simp
  | succ m ih =>
    refine ⟨?_, ?_⟩
    · rw [pow_succ']
      change richardsonFilterCLM H E₀ Δ E_max ((richardsonFilterCLM H E₀ Δ E_max ^ m) Ω) = Ω
      rw [ih.1, hstep]
    · rw [Function.iterate_succ_apply, hstep, ih.2]

/-- Any Hermitian affine step preserves `(ℂ ∙ Ω)ᗮ` whenever `Ω` is an `E₀`-eigenvector. -/
theorem affineFilterStepCLM_orthogonal_invariant {L q : ℕ} {H : Operator L q}
    {Ω ψ : State L q} {E₀ : ℝ} (c : ℝ) (hH : H.IsHermitian)
    (heigen : asMap H Ω = (E₀ : ℂ) • Ω) (horth : inner ℂ Ω ψ = 0) :
    inner ℂ Ω (affineFilterStepCLM H c E₀ ψ) = 0 := by
  have hHψ : inner ℂ Ω (asMap H ψ) = 0 := by
    rw [← asMap_isSymmetric hH Ω ψ, heigen, inner_smul_left, horth, mul_zero]
  simp [affineFilterStepCLM, horth, hHψ]

/-- Endpoint spectral filter orthogonal invariance. -/
theorem spectralStepCLM_orthogonal_invariant {L q : ℕ} {H : Operator L q}
    {Ω ψ : State L q} {E₀ E_max : ℝ} (hH : H.IsHermitian)
    (heigen : asMap H Ω = (E₀ : ℂ) • Ω) (horth : inner ℂ Ω ψ = 0) :
    inner ℂ Ω (spectralStepCLM H E₀ E_max ψ) = 0 :=
  affineFilterStepCLM_orthogonal_invariant E_max hH heigen horth

/-- Richardson filter orthogonal invariance under one step and arbitrary powers. -/
theorem richardsonFilterCLM_pow_orthogonal_invariant {L q : ℕ} {H : Operator L q}
    {Ω ψ : State L q} {E₀ Δ E_max : ℝ} (hH : H.IsHermitian)
    (heigen : asMap H Ω = (E₀ : ℂ) • Ω) (horth : inner ℂ Ω ψ = 0) (m : ℕ) :
    inner ℂ Ω ((richardsonFilterCLM H E₀ Δ E_max ^ m) ψ) = 0 := by
  induction m with
  | zero => simpa using horth
  | succ m ih =>
    rw [pow_succ']
    change inner ℂ Ω (richardsonFilterCLM H E₀ Δ E_max
      ((richardsonFilterCLM H E₀ Δ E_max ^ m) ψ)) = 0
    exact affineFilterStepCLM_orthogonal_invariant _ hH heigen ih

/-- Two-sided Rayleigh interval `[E₀ + Δ, E_max]` on the orthogonal complement `(ℂ ∙ Ω)ᗮ`. -/
theorem orthogonal_rayleigh_interval {L q : ℕ} {H : Operator L q} {Ω ψ : State L q}
    {E₀ Δ E_max : ℝ} (hgap : FullSystemGap H Ω E₀ Δ)
    (hmax : ∀ φ : State L q, (inner ℂ φ (asMap H φ)).re ≤ E_max * ‖φ‖ ^ 2)
    (horth : inner ℂ Ω ψ = 0) :
    (E₀ + Δ) * ‖ψ‖ ^ 2 ≤ (inner ℂ ψ (asMap H ψ)).re ∧
    (inner ℂ ψ (asMap H ψ)).re ≤ E_max * ‖ψ‖ ^ 2 := by
  have hz : ‖inner ℂ Ω ψ‖ ^ 2 = 0 := by simp [horth]
  have hg := hgap ψ
  rw [hz] at hg
  exact ⟨by linarith, hmax ψ⟩

/-- Polarization and parallelogram norm bound for a symmetric operator on an
invariant orthogonal subspace: a quadratic-form bound `|re ⟪φ, B φ⟫| ≤ R ‖φ‖²`
on `{φ | ⟪Ω, φ⟫ = 0}` implies the operator-norm bound `‖B ψ‖ ≤ R ‖ψ‖` there. -/
private theorem symmetric_norm_le_of_quad_on_orthogonal {L q : ℕ}
    (B : State L q →L[ℂ] State L q) (Ω : State L q) (R : ℝ) (hR : 0 ≤ R)
    (hsym : ∀ x y : State L q, inner ℂ (B x) y = inner ℂ x (B y))
    (hinv : ∀ x : State L q, inner ℂ Ω x = 0 → inner ℂ Ω (B x) = 0)
    (hquad : ∀ x : State L q, inner ℂ Ω x = 0 → |(inner ℂ x (B x)).re| ≤ R * ‖x‖ ^ 2)
    (ψ : State L q) (hψ : inner ℂ Ω ψ = 0) :
    ‖B ψ‖ ≤ R * ‖ψ‖ := by
  by_cases hBψ : B ψ = 0
  · rw [hBψ, norm_zero]
    exact mul_nonneg hR (norm_nonneg ψ)
  · have hBpos : 0 < ‖B ψ‖ := norm_pos_iff.mpr hBψ
    have hψ_ne : ψ ≠ 0 := by
      intro h0
      apply hBψ
      simp [h0]
    have hψpos : 0 < ‖ψ‖ := norm_pos_iff.mpr hψ_ne
    let s : ℝ := ‖ψ‖ / ‖B ψ‖
    have hs_nonneg : 0 ≤ s := div_nonneg hψpos.le hBpos.le
    let u : State L q := (s : ℂ) • B ψ
    have hu_orth : inner ℂ Ω u = 0 := by
      simp [u, hinv ψ hψ]
    have hadd_orth : inner ℂ Ω (u + ψ) = 0 := by
      rw [inner_add_right, hu_orth, hψ, add_zero]
    have hsub_orth : inner ℂ Ω (u - ψ) = 0 := by
      rw [inner_sub_right, hu_orth, hψ, sub_zero]
    have hvu : (inner ℂ ψ (B u)).re = (inner ℂ u (B ψ)).re := by
      have hc : inner ℂ ψ (B u) = starRingEnd ℂ (inner ℂ u (B ψ)) := by
        rw [← hsym ψ u, inner_conj_symm]
      rw [hc, Complex.conj_re]
    have hpol : 4 * (inner ℂ u (B ψ)).re =
        (inner ℂ (u + ψ) (B (u + ψ))).re - (inner ℂ (u - ψ) (B (u - ψ))).re := by
      simp only [map_add, map_sub, inner_add_left, inner_add_right, inner_sub_left,
        inner_sub_right, Complex.add_re, Complex.sub_re, hvu]
      ring
    have hq_add : (inner ℂ (u + ψ) (B (u + ψ))).re ≤ R * ‖u + ψ‖ ^ 2 :=
      (le_abs_self _).trans (hquad (u + ψ) hadd_orth)
    have hq_sub : -(inner ℂ (u - ψ) (B (u - ψ))).re ≤ R * ‖u - ψ‖ ^ 2 :=
      (neg_le_abs _).trans (hquad (u - ψ) hsub_orth)
    have hpar : ‖u + ψ‖ ^ 2 + ‖u - ψ‖ ^ 2 = 2 * (‖u‖ ^ 2 + ‖ψ‖ ^ 2) := by
      have hp := parallelogram_law_with_norm (𝕜 := ℂ) u ψ
      nlinarith [hp]
    have hu_norm : ‖u‖ = ‖ψ‖ := by
      rw [norm_smul, Complex.norm_real, Real.norm_of_nonneg hs_nonneg]
      exact div_mul_cancel₀ ‖ψ‖ (ne_of_gt hBpos)
    have huBψ : (inner ℂ u (B ψ)).re = ‖ψ‖ * ‖B ψ‖ := by
      have hbb : (inner ℂ (B ψ) (B ψ)).re = ‖B ψ‖ ^ 2 := by
        rw [inner_self_eq_norm_sq_to_K]
        norm_cast
      rw [show u = (s : ℂ) • B ψ from rfl, inner_smul_left, Complex.conj_ofReal,
        Complex.re_ofReal_mul, hbb, sq, ← mul_assoc, div_mul_cancel₀ _ (ne_of_gt hBpos)]
    rw [hu_norm] at hpar
    have hRpar : R * ‖u + ψ‖ ^ 2 + R * ‖u - ψ‖ ^ 2 = 4 * R * ‖ψ‖ ^ 2 := by
      linear_combination R * hpar
    have hcomb : 4 * (‖ψ‖ * ‖B ψ‖) ≤ 4 * R * ‖ψ‖ ^ 2 := by
      linarith [hpol, hq_add, hq_sub, hRpar, huBψ]
    nlinarith [hcomb, hψpos]

/-- Single-step operator-norm contraction of `richardsonFilterCLM` on `(ℂ ∙ Ω)ᗮ`. -/
theorem richardsonFilterCLM_norm_le_orthogonal {L q : ℕ} {H : Operator L q}
    {Ω ψ : State L q} {E₀ Δ E_max : ℝ}
    (hH : H.IsHermitian) (heigen : asMap H Ω = (E₀ : ℂ) • Ω)
    (hgap : FullSystemGap H Ω E₀ Δ) (hΔ : 0 < Δ)
    (hmax : ∀ φ : State L q, (inner ℂ φ (asMap H φ)).re ≤ E_max * ‖φ‖ ^ 2)
    (hceil : E₀ + Δ ≤ E_max) (horth : inner ℂ Ω ψ = 0) :
    ‖richardsonFilterCLM H E₀ Δ E_max ψ‖ ≤ richardsonRatio E₀ Δ E_max * ‖ψ‖ := by
  have hr := (richardsonRatio_bounds hΔ hceil).1
  apply symmetric_norm_le_of_quad_on_orthogonal (richardsonFilterCLM H E₀ Δ E_max) Ω
    (richardsonRatio E₀ Δ E_max) hr
    (affineFilterStepCLM_isSymmetric hH _ _)
    (fun x hx => affineFilterStepCLM_orthogonal_invariant _ hH heigen hx)
    ?_ ψ horth
  intro φ hφ
  obtain ⟨hlow, hhigh⟩ := orthogonal_rayleigh_interval hgap hmax hφ
  have hden_pos : 0 < richardsonCenter E₀ Δ E_max - E₀ := by
    unfold richardsonCenter
    linarith
  have hq : (inner ℂ φ (richardsonFilterCLM H E₀ Δ E_max φ)).re =
      (richardsonCenter E₀ Δ E_max - E₀)⁻¹ *
        (richardsonCenter E₀ Δ E_max * ‖φ‖ ^ 2 - (inner ℂ φ (asMap H φ)).re) := by
    simp only [richardsonFilterCLM, affineFilterStepCLM, smul_apply,
      sub_apply, ContinuousLinearMap.id_apply, inner_smul_right,
      inner_sub_right, inner_self_eq_norm_sq_to_K]
    change (((richardsonCenter E₀ Δ E_max - E₀)⁻¹ : ℝ) *
      ((richardsonCenter E₀ Δ E_max : ℂ) * (‖φ‖ : ℂ) ^ 2 - inner ℂ φ (asMap H φ))).re = _
    rw [Complex.re_ofReal_mul]
    congr 1
    norm_cast
  rw [hq, abs_mul, abs_of_pos (inv_pos.mpr hden_pos)]
  have habs : |richardsonCenter E₀ Δ E_max * ‖φ‖ ^ 2 - (inner ℂ φ (asMap H φ)).re| ≤
      ((E_max - E₀ - Δ) / 2) * ‖φ‖ ^ 2 := by
    rw [abs_le]
    unfold richardsonCenter
    constructor <;> linarith
  calc
    (richardsonCenter E₀ Δ E_max - E₀)⁻¹ *
        |richardsonCenter E₀ Δ E_max * ‖φ‖ ^ 2 - (inner ℂ φ (asMap H φ)).re|
      ≤ (richardsonCenter E₀ Δ E_max - E₀)⁻¹ * (((E_max - E₀ - Δ) / 2) * ‖φ‖ ^ 2) :=
        mul_le_mul_of_nonneg_left habs (inv_nonneg.mpr hden_pos.le)
    _ = richardsonRatio E₀ Δ E_max * ‖φ‖ ^ 2 := by
        have hden_eq : richardsonCenter E₀ Δ E_max - E₀ = (E_max - E₀ + Δ) / 2 := by
          unfold richardsonCenter
          ring
        have hrat : ((E_max - E₀ + Δ) / 2)⁻¹ * ((E_max - E₀ - Δ) / 2) =
            richardsonRatio E₀ Δ E_max := by
          unfold richardsonRatio
          rw [inv_eq_one_div, div_mul_div_comm, div_eq_div_iff (by linarith) (by linarith)]
          ring
        rw [hden_eq, ← mul_assoc, hrat]

/-- `m`-step exponential contraction of `richardsonFilterCLM` on `(ℂ ∙ Ω)ᗮ`. -/
theorem richardsonFilterCLM_pow_norm_le_orthogonal {L q : ℕ} {H : Operator L q}
    {Ω ψ : State L q} {E₀ Δ E_max : ℝ}
    (hH : H.IsHermitian) (heigen : asMap H Ω = (E₀ : ℂ) • Ω)
    (hgap : FullSystemGap H Ω E₀ Δ) (hΔ : 0 < Δ)
    (hmax : ∀ φ : State L q, (inner ℂ φ (asMap H φ)).re ≤ E_max * ‖φ‖ ^ 2)
    (hceil : E₀ + Δ ≤ E_max) (m : ℕ) (horth : inner ℂ Ω ψ = 0) :
    ‖(richardsonFilterCLM H E₀ Δ E_max ^ m) ψ‖ ≤
      (richardsonRatio E₀ Δ E_max) ^ m * ‖ψ‖ := by
  have hr := (richardsonRatio_bounds hΔ hceil).1
  induction m with
  | zero => simp
  | succ m ih =>
    rw [pow_succ']
    change ‖richardsonFilterCLM H E₀ Δ E_max ((richardsonFilterCLM H E₀ Δ E_max ^ m) ψ)‖ ≤
      (richardsonRatio E₀ Δ E_max) ^ (m + 1) * ‖ψ‖
    have hm_orth := richardsonFilterCLM_pow_orthogonal_invariant
      (Δ := Δ) (E_max := E_max) hH heigen horth m
    calc
      ‖richardsonFilterCLM H E₀ Δ E_max ((richardsonFilterCLM H E₀ Δ E_max ^ m) ψ)‖
        ≤ richardsonRatio E₀ Δ E_max * ‖(richardsonFilterCLM H E₀ Δ E_max ^ m) ψ‖ :=
          richardsonFilterCLM_norm_le_orthogonal hH heigen hgap hΔ hmax hceil hm_orth
      _ ≤ richardsonRatio E₀ Δ E_max * ((richardsonRatio E₀ Δ E_max) ^ m * ‖ψ‖) :=
          mul_le_mul_of_nonneg_left ih hr
      _ = (richardsonRatio E₀ Δ E_max) ^ (m + 1) * ‖ψ‖ := by
          rw [pow_succ']
          ring

/-- Quantitative ground-state projection error for ANY trial state `φ` under `m` steps
of `richardsonFilterCLM`. -/
theorem richardsonFilterCLM_ground_projection_error {L q : ℕ} {H : Operator L q}
    {Ω : State L q} {E₀ Δ E_max : ℝ}
    (hH : H.IsHermitian) (hground : UniqueGround H Ω E₀)
    (hgap : FullSystemGap H Ω E₀ Δ) (hΔ : 0 < Δ)
    (hmax : ∀ ψ : State L q, (inner ℂ ψ (asMap H ψ)).re ≤ E_max * ‖ψ‖ ^ 2)
    (hceil : E₀ + Δ ≤ E_max) (φ : State L q) (m : ℕ) :
    ‖(richardsonFilterCLM H E₀ Δ E_max ^ m) φ - (inner ℂ Ω φ) • Ω‖ ≤
      (richardsonRatio E₀ Δ E_max) ^ m * ‖φ - (inner ℂ Ω φ) • Ω‖ ∧
    0 ≤ richardsonRatio E₀ Δ E_max ∧ richardsonRatio E₀ Δ E_max < 1 := by
  let α : ℂ := inner ℂ Ω φ
  have horth : inner ℂ Ω (φ - α • Ω) = 0 := by
    rw [inner_sub_right, inner_smul_right, inner_self_eq_norm_sq_to_K, hground.1]
    simp [α]
  have hfix := (richardsonFilterCLM_pow_ground hground.2.1 hΔ hceil m).1
  have hdecomp : (richardsonFilterCLM H E₀ Δ E_max ^ m) φ - α • Ω =
      (richardsonFilterCLM H E₀ Δ E_max ^ m) (φ - α • Ω) := by
    rw [map_sub, map_smul, hfix]
  rw [hdecomp]
  exact ⟨richardsonFilterCLM_pow_norm_le_orthogonal hH hground.2.1 hgap hΔ hmax hceil m horth,
    richardsonRatio_bounds hΔ hceil⟩

/-- Grid-specialized ground-state filter convergence: for any `1 ≤ L`, `2 ≤ q`,
`IsGridHamiltonian J hv he`, `UniqueGround`, and `FullSystemGap` (`0 < Δ`), the bulk
spectral ceiling `E_max = 3 * L ^ 2 * J` automatically satisfies `E₀ + Δ ≤ E_max` and
contracts the orthogonal error exponentially. -/
theorem grid_richardson_projection_error {L q : ℕ} {J E₀ Δ : ℝ}
    {hv : Vertex L → Operator L q} {he : Edge L → Operator L q} {Ω : State L q}
    (hL : 1 ≤ L) (hq : 2 ≤ q) (hH : IsGridHamiltonian J hv he)
    (hground : UniqueGround (Hamiltonian hv he) Ω E₀)
    (hgap : FullSystemGap (Hamiltonian hv he) Ω E₀ Δ) (hΔ : 0 < Δ)
    (φ : State L q) (m : ℕ) :
    ‖(richardsonFilterCLM (Hamiltonian hv he) E₀ Δ ((3 * (L : ℝ) ^ 2) * J) ^ m) φ -
        (inner ℂ Ω φ) • Ω‖ ≤
      (richardsonRatio E₀ Δ ((3 * (L : ℝ) ^ 2) * J)) ^ m * ‖φ - (inner ℂ Ω φ) • Ω‖ ∧
    0 ≤ richardsonRatio E₀ Δ ((3 * (L : ℝ) ^ 2) * J) ∧
    richardsonRatio E₀ Δ ((3 * (L : ℝ) ^ 2) * J) < 1 := by
  have hmax : ∀ ψ : State L q,
      (inner ℂ ψ (asMap (Hamiltonian hv he) ψ)).re ≤ ((3 * (L : ℝ) ^ 2) * J) * ‖ψ‖ ^ 2 :=
    fun ψ => (le_abs_self _).trans (abs_expectation_hamiltonian_le hH ψ).2
  have hceil : E₀ + Δ ≤ (3 * (L : ℝ) ^ 2) * J :=
    ground_add_gap_le_of_exists_orthogonal hgap hmax (exists_nonzero_orthogonal_grid hL hq Ω)
  exact richardsonFilterCLM_ground_projection_error hH.2.2 hground hgap hΔ hmax hceil φ m

/-! ## 3. Cut Schmidt rank, `IsCutOperatorAGSP`, and boundary area law -/

/-- Lift a single tensor-product term `a ⊗ b` across the bipartition `(A, Aᶜ)` to a
global grid operator. -/
def liftCutProduct {L q : ℕ} (A : Finset (Vertex L))
    (a : Matrix (RegionConfiguration q A) (RegionConfiguration q A) ℂ)
    (b : Matrix (RegionConfiguration q Aᶜ) (RegionConfiguration q Aᶜ) ℂ) :
    Operator L q :=
  liftLocal A a * liftLocal Aᶜ b

/-- In split `(A, Aᶜ)` coordinates, `liftCutProduct A a b` is the exact Kronecker
product `a ⊗ₖ b`. -/
theorem splitOperator_liftCutProduct {L q : ℕ} (A : Finset (Vertex L))
    (a : Matrix (RegionConfiguration q A) (RegionConfiguration q A) ℂ)
    (b : Matrix (RegionConfiguration q Aᶜ) (RegionConfiguration q Aᶜ) ℂ) :
    splitOperator A (liftCutProduct A a b) = a ⊗ₖ b := by
  rw [liftCutProduct, splitOperator_mul, splitOperator_liftLocal, splitOperator_liftLocal_compl,
    ← Matrix.mul_kronecker_mul, Matrix.mul_one, Matrix.one_mul]

/-- A global operator `K` has cut operator Schmidt rank at most `D` across `(A, Aᶜ)`
when it decomposes as a sum of `D` tensor-product operators `aᵢ ⊗ bᵢ`. -/
def HasCutSchmidtRankLe {L q : ℕ} (A : Finset (Vertex L))
    (K : Operator L q) (D : ℕ) : Prop :=
  ∃ (a : Fin D → Matrix (RegionConfiguration q A) (RegionConfiguration q A) ℂ)
    (b : Fin D → Matrix (RegionConfiguration q Aᶜ) (RegionConfiguration q Aᶜ) ℂ),
    K = ∑ i : Fin D, liftCutProduct A (a i) (b i)

/-- A grid vector `ψ` has state Schmidt rank at most `D` across `(A, Aᶜ)` when its
`coefficientMatrix` factors through `Fin D`. -/
def HasStateSchmidtRankLe {L q : ℕ} (A : Finset (Vertex L))
    (ψ : State L q) (D : ℕ) : Prop :=
  ∃ (U : Matrix (RegionConfiguration q A) (Fin D) ℂ)
    (V : Matrix (Fin D) (RegionConfiguration q Aᶜ) ℂ),
    coefficientMatrix ψ A = U * V

/-- Equivalent rank-1 outer-product characterization of `HasStateSchmidtRankLe`. -/
theorem hasStateSchmidtRankLe_iff_sum_vecMulVec {L q : ℕ} (A : Finset (Vertex L))
    (ψ : State L q) (D : ℕ) :
    HasStateSchmidtRankLe A ψ D ↔
      ∃ (u : Fin D → RegionConfiguration q A → ℂ)
        (v : Fin D → RegionConfiguration q Aᶜ → ℂ),
        coefficientMatrix ψ A = ∑ i : Fin D, Matrix.vecMulVec (u i) (v i) := by
  constructor
  · rintro ⟨U, V, hUV⟩
    refine ⟨fun i x => U x i, fun i z => V i z, ?_⟩
    ext x z
    simp [hUV, Matrix.mul_apply, Matrix.sum_apply, Matrix.vecMulVec_apply]
  · rintro ⟨u, v, huv⟩
    let U : Matrix (RegionConfiguration q A) (Fin D) ℂ := Matrix.of (fun x i => u i x)
    let V : Matrix (Fin D) (RegionConfiguration q Aᶜ) ℂ := Matrix.of (fun i z => v i z)
    refine ⟨U, V, ?_⟩
    ext x z
    rw [huv, Matrix.sum_apply, Matrix.mul_apply]
    simp [U, V, Matrix.vecMulVec_apply]

/-- A `(D, δ)` Approximate Ground State Projection (AGSP) across cut `A` for ground
state `Ω`: cut operator Schmidt rank `≤ D`, exact ground-state invariance, and
orthogonal-complement shrinking factor `δ`. -/
def IsCutOperatorAGSP {L q : ℕ} (Ω : State L q) (A : Finset (Vertex L))
    (K : Operator L q) (D : ℕ) (δ : ℝ) : Prop :=
  HasCutSchmidtRankLe A K D ∧
  asMap K Ω = Ω ∧
  ∀ ψ : State L q, inner ℂ Ω ψ = 0 → ‖asMap K ψ‖ ≤ δ * ‖ψ‖

/-- Any operator realizing `m` steps of `richardsonFilterCLM` with cut Schmidt rank
at most `D` is automatically a `(D, r ^ m)`-AGSP. -/
theorem isCutOperatorAGSP_of_richardson {L q : ℕ} {H K : Operator L q}
    {Ω : State L q} {E₀ Δ E_max : ℝ} {A : Finset (Vertex L)} {D m : ℕ}
    (hH : H.IsHermitian) (heigen : asMap H Ω = (E₀ : ℂ) • Ω)
    (hgap : FullSystemGap H Ω E₀ Δ) (hΔ : 0 < Δ)
    (hmax : ∀ φ : State L q, (inner ℂ φ (asMap H φ)).re ≤ E_max * ‖φ‖ ^ 2)
    (hceil : E₀ + Δ ≤ E_max)
    (hK_map : asMap K = richardsonFilterCLM H E₀ Δ E_max ^ m)
    (hK_rank : HasCutSchmidtRankLe A K D) :
    IsCutOperatorAGSP Ω A K D ((richardsonRatio E₀ Δ E_max) ^ m) := by
  refine ⟨hK_rank, ?_, ?_⟩
  · rw [hK_map]
    exact (richardsonFilterCLM_pow_ground heigen hΔ hceil m).1
  · intro ψ horth
    rw [hK_map]
    exact richardsonFilterCLM_pow_norm_le_orthogonal hH heigen hgap hΔ hmax hceil m horth

theorem asMap_mul_apply {L q : ℕ} (M N : Operator L q) (ψ : State L q) :
    asMap (M * N) ψ = asMap M (asMap N ψ) := by
  apply WithLp.ofLp_injective
  change (M * N) *ᵥ ψ.ofLp = M *ᵥ (N *ᵥ ψ.ofLp)
  exact (Matrix.mulVec_mulVec ψ.ofLp M N).symm

/-- Action of `liftCutProduct A a b` on the bipartite `coefficientMatrix`. -/
theorem coefficientMatrix_liftCutProduct {L q : ℕ} (A : Finset (Vertex L))
    (a : Matrix (RegionConfiguration q A) (RegionConfiguration q A) ℂ)
    (b : Matrix (RegionConfiguration q Aᶜ) (RegionConfiguration q Aᶜ) ℂ)
    (Ω : State L q) :
    coefficientMatrix (asMap (liftCutProduct A a b) Ω) A =
      a * coefficientMatrix Ω A * b.transpose := by
  rw [liftCutProduct, asMap_mul_apply, coefficientMatrix_liftLocal,
    coefficientMatrix_liftLocal_compl, Matrix.mul_assoc]

/-- Scalar multiplication preserves `HasStateSchmidtRankLe`. -/
theorem hasStateSchmidtRankLe_smul {L q : ℕ} {A : Finset (Vertex L)}
    {ψ : State L q} {D : ℕ} (z : ℂ) (h : HasStateSchmidtRankLe A ψ D) :
    HasStateSchmidtRankLe A (z • ψ) D := by
  obtain ⟨U, V, hUV⟩ := h
  refine ⟨z • U, V, ?_⟩
  ext x z'
  have hc : coefficientMatrix (z • ψ) A x z' = z * coefficientMatrix ψ A x z' := rfl
  rw [hc, hUV, Matrix.smul_mul, Matrix.smul_apply, smul_eq_mul]

/-- Applying a rank-`D` cut operator to `regionProductState A ψ ξ` yields a state of
Schmidt rank at most `D` across `(A, Aᶜ)`. -/
theorem hasStateSchmidtRankLe_of_cutSchmidtRank_product {L q : ℕ}
    (A : Finset (Vertex L)) (K : Operator L q) (D : ℕ)
    (ψ : Ket (RegionConfiguration q A)) (ξ : Ket (RegionConfiguration q Aᶜ))
    (hK : HasCutSchmidtRankLe A K D) :
    HasStateSchmidtRankLe A (asMap K (regionProductState A ψ ξ)) D := by
  classical
  obtain ⟨a, b, rfl⟩ := hK
  let U : Matrix (RegionConfiguration q A) (Fin D) ℂ := fun x i => (a i *ᵥ ψ.vec) x
  let V : Matrix (Fin D) (RegionConfiguration q Aᶜ) ℂ := fun i z => (b i *ᵥ ξ.vec) z
  refine ⟨U, V, ?_⟩
  have hprod_coeff : coefficientMatrix (regionProductState A ψ ξ) A =
      Matrix.vecMulVec ψ.vec ξ.vec := by
    ext x z
    change (ψ.prod ξ).vec ((configurationEquiv A).symm (configurationEquiv A (x, z))) =
      ψ.vec x * ξ.vec z
    rw [Equiv.symm_apply_apply]
    rfl
  have hsum_apply (φ : State L q) :
      coefficientMatrix (asMap (∑ i : Fin D, liftCutProduct A (a i) (b i)) φ) A =
        ∑ i : Fin D, coefficientMatrix (asMap (liftCutProduct A (a i) (b i)) φ) A := by
    ext x z
    simp only [coefficientMatrix, asMap_apply, Matrix.sum_apply, Finset.sum_mul]
    exact Finset.sum_comm
  ext x z
  rw [hsum_apply, Matrix.sum_apply, Matrix.mul_apply]
  apply Finset.sum_congr rfl
  intro i _
  rw [coefficientMatrix_liftCutProduct, hprod_coeff]
  simp only [U, V, Matrix.mul_apply, Matrix.vecMulVec_apply, Matrix.transpose_apply,
    Matrix.mulVec, dotProduct]
  calc
    ∑ x', (∑ y', a i x y' * (ψ.vec y' * ξ.vec x')) * b i z x'
      = ∑ x', ∑ y', (a i x y' * ψ.vec y') * (b i z x' * ξ.vec x') := by
          apply Finset.sum_congr rfl
          intro x' _
          rw [Finset.sum_mul]
          apply Finset.sum_congr rfl
          intro y' _
          ring
    _ = (∑ y', a i x y' * ψ.vec y') * (∑ x', b i z x' * ξ.vec x') := by
          rw [Finset.sum_comm, ← Finset.sum_mul_sum]

/-- A normalized state cannot have Schmidt rank `0` across any cut. -/
theorem one_le_of_norm_eq_one_of_hasStateSchmidtRankLe {L q : ℕ}
    {A : Finset (Vertex L)} {Ω : State L q} {D : ℕ}
    (hΩ : ‖Ω‖ = 1) (hrank : HasStateSchmidtRankLe A Ω D) :
    1 ≤ D := by
  by_contra hD0
  have h0 : D = 0 := by omega
  subst h0
  obtain ⟨U, V, hUV⟩ := hrank
  have hcoeff0 : coefficientMatrix Ω A = 0 := by
    ext x z
    rw [hUV, Matrix.mul_apply]
    simp
  have htr := reducedDensity_trace_re Ω A
  rw [reducedDensity, hcoeff0] at htr
  simp [hΩ] at htr

/-- **Exact Matrix-Rank Von Neumann Entropy Bound**: for any normalized grid state `Ω`,
`vonNeumannEntropy Ω A` is bounded by `Real.log` of the rank of `coefficientMatrix Ω A`. -/
theorem vonNeumannEntropy_le_log_matrixRank {L q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A : Finset (Vertex L)) :
    vonNeumannEntropy Ω A ≤ Real.log (coefficientMatrix Ω A).rank := by
  classical
  let hM := reducedDensity_isHermitian Ω A
  let hpsd := reducedDensity_posSemidef Ω A
  let ev := hM.eigenvalues
  let S := Finset.univ.filter (fun i => ev i ≠ 0)
  have hev_nonneg : ∀ i, 0 ≤ ev i := fun i => hpsd.eigenvalues_nonneg i
  have hsum_all : ∑ i, ev i = 1 := by
    have htr_c : (reducedDensity Ω A).trace = ∑ i, (ev i : ℂ) := hM.trace_eq_sum_eigenvalues
    have htr_re := congrArg Complex.re htr_c
    rw [reducedDensity_trace_re Ω A, hΩ, one_pow, Complex.re_sum] at htr_re
    simpa using htr_re.symm
  have hsum_S : ∑ i ∈ S, ev i = 1 := by
    rw [← hsum_all]
    exact Finset.sum_filter_ne_zero _
  have hS_nonempty : S.Nonempty := by
    by_contra hemp
    rw [Finset.not_nonempty_iff_eq_empty] at hemp
    rw [hemp, Finset.sum_empty] at hsum_S
    norm_num at hsum_S
  have hS_pos : 0 < (S.card : ℝ) := by exact_mod_cast hS_nonempty.card_pos
  have hent_S : vonNeumannEntropy Ω A = ∑ i ∈ S, Real.negMulLog (ev i) := by
    unfold vonNeumannEntropy
    symm
    apply Finset.sum_subset (Finset.filter_subset _ _)
    intro i _ hi
    have hiz : ev i = 0 := by simpa [S] using hi
    simp [ev, hiz]
  have hjensen := Real.strictConcaveOn_negMulLog.concaveOn.le_map_sum
    (t := S) (w := fun _ => (S.card : ℝ)⁻¹) (p := ev)
    (fun _ _ => inv_nonneg.mpr hS_pos.le)
    (by simp [Finset.sum_const, nsmul_eq_mul, mul_inv_cancel₀ (ne_of_gt hS_pos)])
    (fun i _ => Set.mem_Ici.mpr (hev_nonneg i))
  simp only [smul_eq_mul, ← Finset.mul_sum, hsum_S, mul_one] at hjensen
  have hent_le_S : vonNeumannEntropy Ω A ≤ Real.log S.card := by
    rw [hent_S]
    have hmul := mul_le_mul_of_nonneg_left hjensen hS_pos.le
    rw [← mul_assoc, mul_inv_cancel₀ (ne_of_gt hS_pos), one_mul] at hmul
    have hrhs : (S.card : ℝ) * Real.negMulLog (S.card : ℝ)⁻¹ = Real.log S.card := by
      unfold Real.negMulLog
      rw [Real.log_inv]
      field_simp [ne_of_gt hS_pos]
    exact hmul.trans_eq hrhs
  have hS_eq_rank : S.card = (coefficientMatrix Ω A).rank := by
    have h1 : (reducedDensity Ω A).rank = Fintype.card {i // ev i ≠ 0} :=
      hM.rank_eq_card_non_zero_eigs
    have h2 : (reducedDensity Ω A).rank = (coefficientMatrix Ω A).rank :=
      Matrix.rank_self_mul_conjTranspose (coefficientMatrix Ω A)
    have h3 : Fintype.card {i // ev i ≠ 0} = S.card := Fintype.card_subtype (fun i => ev i ≠ 0)
    omega
  simpa only [hS_eq_rank] using hent_le_S

/-- **Exact Rank-`D` Von Neumann Entropy Bound**: any normalized state `Ω` whose
`coefficientMatrix Ω A` factors through `Fin D` (`HasStateSchmidtRankLe A Ω D`) has
`vonNeumannEntropy Ω A ≤ Real.log D` in pure kernel. -/
theorem vonNeumannEntropy_le_log_cutRank {L q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A : Finset (Vertex L)) (D : ℕ)
    (hrank : HasStateSchmidtRankLe A Ω D) :
    vonNeumannEntropy Ω A ≤ Real.log D := by
  obtain ⟨U, V, hUV⟩ := hrank
  have hmrank : (coefficientMatrix Ω A).rank ≤ D := by
    rw [hUV]
    exact (Matrix.rank_mul_le_left U V).trans
      ((Matrix.rank_le_card_width U).trans_eq (Fintype.card_fin D))
  have hpos_rank : 0 < ((coefficientMatrix Ω A).rank : ℝ) := by
    by_contra hle
    have hz : (coefficientMatrix Ω A).rank = 0 := by
      have : (coefficientMatrix Ω A).rank ≤ 0 := by exact_mod_cast not_lt.mp hle
      omega
    have hM := reducedDensity_isHermitian Ω A
    have hcard0 : Fintype.card {i // hM.eigenvalues i ≠ 0} = 0 := by
      rw [← hM.rank_eq_card_non_zero_eigs, reducedDensity, Matrix.rank_self_mul_conjTranspose, hz]
    have hall0 : ∀ i, hM.eigenvalues i = 0 := by
      intro i
      by_contra hne
      have : 0 < Fintype.card {j // hM.eigenvalues j ≠ 0} :=
        Fintype.card_pos_iff.mpr ⟨⟨i, hne⟩⟩
      omega
    have htr := congrArg Complex.re hM.trace_eq_sum_eigenvalues
    rw [reducedDensity_trace_re Ω A, hΩ, one_pow] at htr
    simp [hall0] at htr
  exact (vonNeumannEntropy_le_log_matrixRank Ω hΩ A).trans
    (Real.log_le_log hpos_rank (by exact_mod_cast hmrank))

/-- **Exact Boundary-Factored AGSP Area Law**: if an exact cut-factorized AGSP `K`
(`δ = 0`) of cut rank `D ≤ d_cut ^ k` with `(k : ℝ) ≤ boundary A` has nonzero
overlap on some cut-product state `regionProductState A ψ ξ`, then `Ω` obeys the
boundary area law `vonNeumannEntropy Ω A ≤ Real.log d_cut * boundary A`. -/
theorem area_law_of_exact_boundary_agsp {L q : ℕ}
    {Ω : State L q} {A : Finset (Vertex L)} {K : Operator L q}
    {D d_cut k : ℕ} {ψ : Ket (RegionConfiguration q A)}
    {ξ : Ket (RegionConfiguration q Aᶜ)}
    (hΩ : ‖Ω‖ = 1)
    (hagsp : IsCutOperatorAGSP Ω A K D 0)
    (hoverlap : inner ℂ Ω (regionProductState A ψ ξ) ≠ 0)
    (hD : D ≤ d_cut ^ k)
    (hk : (k : ℝ) ≤ boundary A) :
    vonNeumannEntropy Ω A ≤ Real.log d_cut * boundary A := by
  let φ := regionProductState A ψ ξ
  let α : ℂ := inner ℂ Ω φ
  have horth : inner ℂ Ω (φ - α • Ω) = 0 := by
    rw [inner_sub_right, inner_smul_right, inner_self_eq_norm_sq_to_K, hΩ]
    simp [α]
  have hk_kill : asMap K (φ - α • Ω) = 0 := by
    have hn := hagsp.2.2 (φ - α • Ω) horth
    simp only [ zero_mul, norm_le_zero_iff] at hn
    exact hn
  have hKφ : asMap K φ = α • Ω := by
    have hsub : asMap K φ - α • Ω = 0 := by
      rw [← hagsp.2.1, ← map_smul, ← map_sub]
      exact hk_kill
    exact sub_eq_zero.mp hsub
  have hΩ_eq : Ω = α⁻¹ • asMap K φ := by
    rw [hKφ, smul_smul, inv_mul_cancel₀ hoverlap, one_smul]
  have hrank_Ω : HasStateSchmidtRankLe A Ω D := by
    rw [hΩ_eq]
    exact hasStateSchmidtRankLe_smul α⁻¹
      (hasStateSchmidtRankLe_of_cutSchmidtRank_product A K D ψ ξ hagsp.1)
  have hD_pos : 1 ≤ D := one_le_of_norm_eq_one_of_hasStateSchmidtRankLe hΩ hrank_Ω
  have hent := vonNeumannEntropy_le_log_cutRank Ω hΩ A D hrank_Ω
  by_cases hd0 : d_cut = 0
  · subst hd0
    cases k with
    | zero =>
      have hD1 : D = 1 := by simp at hD; omega
      subst hD1
      simpa using hent
    | succ k' =>
      simp [pow_succ] at hD
      omega
  · have hd1 : 1 ≤ d_cut := Nat.pos_of_ne_zero hd0
    have hlog_nonneg : 0 ≤ Real.log d_cut := Real.log_nonneg (by exact_mod_cast hd1)
    have hlog_pow : Real.log D ≤ (k : ℝ) * Real.log d_cut := by
      calc
        Real.log D ≤ Real.log ((d_cut ^ k : ℕ) : ℝ) :=
          Real.log_le_log (by positivity) (by exact_mod_cast hD)
        _ = (k : ℝ) * Real.log d_cut := by simp [Real.log_pow]
    calc
      vonNeumannEntropy Ω A ≤ Real.log D := hent
      _ ≤ (k : ℝ) * Real.log d_cut := hlog_pow
      _ ≤ boundary A * Real.log d_cut := mul_le_mul_of_nonneg_right hk hlog_nonneg
      _ = Real.log d_cut * boundary A := mul_comm _ _

/-- Direct boundary area law for a state prepared as `Ω = asMap K (regionProductState A ψ ξ)`
by a cut-rank-`D` operator with `D ≤ d_cut ^ k` and `(k : ℝ) ≤ boundary A`. -/
theorem area_law_of_cut_prepared_state {L q : ℕ}
    {Ω : State L q} {A : Finset (Vertex L)} {K : Operator L q}
    {D d_cut k : ℕ} {ψ : Ket (RegionConfiguration q A)}
    {ξ : Ket (RegionConfiguration q Aᶜ)}
    (hΩ : ‖Ω‖ = 1) (hK : HasCutSchmidtRankLe A K D)
    (hprep : asMap K (regionProductState A ψ ξ) = Ω)
    (hD : D ≤ d_cut ^ k) (hk : (k : ℝ) ≤ boundary A) :
    vonNeumannEntropy Ω A ≤ Real.log d_cut * boundary A := by
  have hrank : HasStateSchmidtRankLe A Ω D := by
    rw [← hprep]
    exact hasStateSchmidtRankLe_of_cutSchmidtRank_product A K D ψ ξ hK
  have hD_pos : 1 ≤ D := one_le_of_norm_eq_one_of_hasStateSchmidtRankLe hΩ hrank
  have hent := vonNeumannEntropy_le_log_cutRank Ω hΩ A D hrank
  by_cases hd0 : d_cut = 0
  · subst hd0
    cases k with
    | zero =>
      have hD1 : D = 1 := by simp at hD; omega
      subst hD1
      simpa using hent
    | succ k' =>
      simp [pow_succ] at hD
      omega
  · have hd1 : 1 ≤ d_cut := Nat.pos_of_ne_zero hd0
    have hlog_nonneg : 0 ≤ Real.log d_cut := Real.log_nonneg (by exact_mod_cast hd1)
    calc
      vonNeumannEntropy Ω A ≤ Real.log D := hent
      _ ≤ Real.log ((d_cut ^ k : ℕ) : ℝ) :=
          Real.log_le_log (by positivity) (by exact_mod_cast hD)
      _ = (k : ℝ) * Real.log d_cut := by simp [Real.log_pow]
      _ ≤ boundary A * Real.log d_cut := mul_le_mul_of_nonneg_right hk hlog_nonneg
      _ = Real.log d_cut * boundary A := mul_comm _ _

/-! ## 4. Non-vacuous positive and negative controls (`L = 2, q = 2`) -/

/-- Onsite `-|0⟩⟨0|` term on `L = 2, q = 2` for Positive Control 1. -/
def negZeroProjectorOnsite (v : Vertex 2) : Operator 2 2 :=
  Matrix.diagonal (fun x => if x v = 0 then (-1 : ℂ) else 0)

/-- Local rank-1 projector onto the all-zero region configuration. -/
def zeroRegionProjector (S : Finset (Vertex 2)) :
    Matrix (RegionConfiguration 2 S) (RegionConfiguration 2 S) ℂ :=
  fun x y => if x = (fun _ => 0) ∧ y = (fun _ => 0) then 1 else 0

/-- Global rank-1 projector onto `allZeroState`, factored across `(A, Aᶜ)`. -/
def zeroCutProjector (A : Finset (Vertex 2)) : Operator 2 2 :=
  ∑ _i : Fin 1, liftCutProduct A (zeroRegionProjector A) (zeroRegionProjector Aᶜ)

private theorem boundary_nonneg {L : ℕ} (A : Finset (Vertex L)) : 0 ≤ boundary A := by
  unfold boundary Targets.HolographicEntropyCone.cut
  exact Finset.sum_nonneg fun _ _ =>
    Finset.sum_nonneg fun _ _ => by split_ifs <;> norm_num

private theorem negZeroHamiltonian_eq_sub_four :
    Hamiltonian negZeroProjectorOnsite (fun _ : Edge 2 => (0 : Operator 2 2)) =
      productHamiltonian (fun _ : Vertex 2 => (0 : Fin 2)) - (4 : ℂ) • 1 := by
  classical
  ext x y
  by_cases hxy : x = y
  · subst y
    have hcard : (Finset.univ : Finset (Vertex 2)).card = 4 := by decide
    simp only [Hamiltonian, negZeroProjectorOnsite, productHamiltonian, productOnsite,
      Matrix.add_apply, Matrix.sub_apply, Matrix.sum_apply, Matrix.smul_apply,
      Matrix.one_apply_eq, Matrix.zero_apply, Finset.sum_const_zero, add_zero,
      Matrix.diagonal_apply_eq, smul_eq_mul, mul_one]
    have hsum : (∑ v : Vertex 2, (if x v = 0 then (-1 : ℂ) else 0)) =
        (∑ v : Vertex 2, (if x v = 0 then (0 : ℂ) else 1)) - 4 := by
      have hpoint : ∀ v : Vertex 2,
          (if x v = 0 then (-1 : ℂ) else 0) = (if x v = 0 then (0 : ℂ) else 1) - 1 := by
        intro v
        split_ifs <;> norm_num
      simp_rw [hpoint, Finset.sum_sub_distrib, Finset.sum_const, hcard]
      norm_num
    exact hsum
  · simp [Hamiltonian, negZeroProjectorOnsite, productHamiltonian, productOnsite,
      Matrix.sum_apply, hxy]

private theorem asMap_zeroCutProjector_apply (A : Finset (Vertex 2)) (ψ : State 2 2) :
    asMap (zeroCutProjector A) ψ = (inner ℂ allZeroState ψ) • allZeroState := by
  classical
  have hK : zeroCutProjector A =
      fun x y => if x = (fun _ => 0) ∧ y = (fun _ => 0) then (1 : ℂ) else 0 := by
    apply splitOperator_injective A
    ext ⟨x, z⟩ ⟨y, w⟩
    simp only [zeroCutProjector, Finset.univ_unique, Fin.default_eq_zero, Finset.sum_singleton,
      splitOperator_liftCutProduct, Matrix.kroneckerMap_apply, zeroRegionProjector]
    have h00 : configurationEquiv (q := 2) A ((fun _ => 0), (fun _ => 0)) = (fun _ => 0) := by
      funext v
      simp [configurationEquiv, joinConfigurations]
    have hxz : joinConfigurations A x z = (fun _ => 0) ↔
        x = (fun _ => 0) ∧ z = (fun _ => 0) := by
      change configurationEquiv (q := 2) A (x, z) = _ ↔ _
      rw [← h00, (configurationEquiv (q := 2) A).injective.eq_iff, Prod.mk.injEq]
    have hyw : joinConfigurations A y w = (fun _ => 0) ↔
        y = (fun _ => 0) ∧ w = (fun _ => 0) := by
      change configurationEquiv (q := 2) A (y, w) = _ ↔ _
      rw [← h00, (configurationEquiv (q := 2) A).injective.eq_iff, Prod.mk.injEq]
    change _ = (if joinConfigurations A x z = (fun _ => 0) ∧
      joinConfigurations A y w = (fun _ => 0) then (1 : ℂ) else 0)
    simp only [hxz, hyw]
    by_cases hx : x = (fun _ => 0) <;> by_cases hy : y = (fun _ => 0) <;>
      by_cases hz : z = (fun _ => 0) <;> by_cases hw : w = (fun _ => 0) <;>
      simp [hx, hy, hz, hw]
  have hin : inner ℂ allZeroState ψ = ψ (fun _ => 0) := by
    simp [allZeroState, EuclideanSpace.inner_single_left]
  ext x
  rw [asMap_apply, hK, hin]
  by_cases hx : x = (fun _ => 0)
  · subst hx
    simp [allZeroState]
  · simp [allZeroState, hx]

/-- **Positive Control 1 (`L = 2, q = 2`)**: the local onsite `-|0⟩⟨0|` Hamiltonian
has `IsGridHamiltonian 1`, `UniqueGround` at `E₀ = -4`, `FullSystemGap` `Δ = 1`,
an exact `D = 1` cut-operator AGSP across every region `A`, and zero entanglement
entropy bounded by `C * boundary A` for every `C ≥ 0`. -/
theorem product_hamiltonian_agsp_control (A : Finset (Vertex 2)) (C : ℝ) (hC : 0 ≤ C) :
    IsGridHamiltonian 1 negZeroProjectorOnsite (fun _ => 0) ∧
    UniqueGround (Hamiltonian negZeroProjectorOnsite (fun _ => 0)) allZeroState (-4) ∧
    FullSystemGap (Hamiltonian negZeroProjectorOnsite (fun _ => 0)) allZeroState (-4) 1 ∧
    IsCutOperatorAGSP allZeroState A (zeroCutProjector A) 1 0 ∧
    vonNeumannEntropy allZeroState A = 0 ∧
    vonNeumannEntropy allZeroState A ≤ C * boundary A := by
  classical
  let c₀ : Configuration 2 2 := fun _ => 0
  have hall : allZeroState = productGround c₀ := rfl
  have hisGrid : IsGridHamiltonian 1 negZeroProjectorOnsite (fun _ => 0) := by
    refine ⟨fun v => ⟨?_, ?_⟩, ?_, ?_⟩
    · refine ⟨Matrix.diagonal (fun x =>
        if x ⟨v, Finset.mem_singleton_self v⟩ = 0 then (-1 : ℂ) else 0), ?_⟩
      rw [liftLocal_diagonal]
      rfl
    · rw [opNorm, asMap, Matrix.l2_opNorm_toEuclideanCLM, negZeroProjectorOnsite,
        Matrix.l2_opNorm_diagonal]
      apply (pi_norm_le_iff_of_nonneg zero_le_one).mpr
      intro x
      split_ifs <;> norm_num
    · exact (productHamiltonian_isGrid c₀).2.1
    · rw [negZeroHamiltonian_eq_sub_four]
      exact (productHamiltonian_isGrid c₀).2.2.sub
        (Matrix.isHermitian_one.smul (by simp [IsSelfAdjoint]))
  have hasMap_sub (ψ : State 2 2) :
      asMap (Hamiltonian negZeroProjectorOnsite (fun _ => 0)) ψ =
        asMap (productHamiltonian c₀) ψ - (4 : ℂ) • ψ := by
    rw [negZeroHamiltonian_eq_sub_four]
    apply WithLp.ofLp_injective
    change (productHamiltonian c₀ - (4 : ℂ) • 1) *ᵥ ψ.ofLp =
      productHamiltonian c₀ *ᵥ ψ.ofLp - (4 : ℂ) • ψ.ofLp
    simp [Matrix.sub_mulVec, Matrix.smul_mulVec]
  have hexp_sub (ψ : State 2 2) :
      (inner ℂ ψ (asMap (Hamiltonian negZeroProjectorOnsite (fun _ => 0)) ψ)).re =
        (inner ℂ ψ (asMap (productHamiltonian c₀) ψ)).re - 4 * ‖ψ‖ ^ 2 := by
    rw [hasMap_sub, inner_sub_right, inner_smul_right, inner_self_eq_norm_sq_to_K]
    change (inner ℂ ψ (asMap (productHamiltonian c₀) ψ)).re -
      ((4 : ℂ) * (‖ψ‖ : ℂ) ^ 2).re = _
    norm_cast
  have hpg := productHamiltonian_uniqueGround c₀
  have hug : UniqueGround (Hamiltonian negZeroProjectorOnsite (fun _ => 0))
      allZeroState (-4) := by
    rw [hall]
    refine ⟨hpg.1, ?_, ?_, ?_⟩
    · rw [hasMap_sub, productHamiltonian_ground, zero_sub]
      ext x
      simp
    · intro ψ
      have hl := hpg.2.2.1 ψ
      linarith [hexp_sub ψ]
    · intro ψ hnorm heig
      apply hpg.2.2.2 ψ hnorm
      rw [hasMap_sub] at heig
      have h0 : asMap (productHamiltonian c₀) ψ = 0 := by
        rw [sub_eq_iff_eq_add.mp heig, ← add_smul]
        norm_num
      simpa using h0
  have hgap : FullSystemGap (Hamiltonian negZeroProjectorOnsite (fun _ => 0))
      allZeroState (-4) 1 := by
    rw [hall]
    intro ψ
    have hg0 := productHamiltonian_gap c₀ ψ
    linarith [hexp_sub ψ]
  have hagsp : IsCutOperatorAGSP allZeroState A (zeroCutProjector A) 1 0 := by
    refine ⟨⟨fun _ => zeroRegionProjector A, fun _ => zeroRegionProjector Aᶜ, rfl⟩, ?_, ?_⟩
    · rw [asMap_zeroCutProjector_apply, inner_self_eq_norm_sq_to_K, allZeroState_norm]
      simp
    · intro ψ horth
      rw [asMap_zeroCutProjector_apply, horth, zero_smul, norm_zero, zero_mul]
  have hent0 : vonNeumannEntropy allZeroState A = 0 := by
    rw [hall, vonNeumannEntropy_productGround]
  exact ⟨hisGrid, hug, hgap, hagsp, hent0,
    hent0.trans_le (mul_nonneg hC (boundary_nonneg A))⟩

/-- Canonical horizontal edge `((0, 0), (0, 1))` on the `2 × 2` grid for Positive Control 2. -/
def originHorizEdge : Edge 2 :=
  ⟨((0, 0), (0, 1)), Or.inr ⟨rfl, rfl⟩⟩

/-- Entangled Bell dimer state `(|00⟩ + |11⟩) / √2 ⊗ |00⟩` on `L = 2, q = 2`. -/
def originBellDimer : State 2 2 :=
  edgeBellState originHorizEdge

/-- **Positive Control 2 (`L = 2, q = 2`, entangled boundary dimer)**: `originBellDimer`
is normalized, has Schmidt rank at most `2` across the corner cut `{(0, 0)}`, is NOT
of Schmidt rank `1` (`¬ HasStateSchmidtRankLe {(0, 0)} originBellDimer 1`), has strictly
positive entropy `Real.log 2 > 0`, and tightly saturates `vonNeumannEntropy_le_log_cutRank`
at `D = 2`. -/
theorem bell_dimer_cutRank_control :
    let A : Finset (Vertex 2) := {(0, 0)}
    ‖originBellDimer‖ = 1 ∧
    HasStateSchmidtRankLe A originBellDimer 2 ∧
    ¬ HasStateSchmidtRankLe A originBellDimer 1 ∧
    vonNeumannEntropy originBellDimer A = Real.log 2 ∧
    0 < vonNeumannEntropy originBellDimer A ∧
    vonNeumannEntropy originBellDimer A ≤ Real.log (2 : ℕ) := by
  dsimp only
  let A : Finset (Vertex 2) := {(0, 0)}
  have hnorm : ‖originBellDimer‖ = 1 := edgeBellState_norm originHorizEdge
  have hent : vonNeumannEntropy originBellDimer A = Real.log 2 :=
    edgeBellState_entropy_left originHorizEdge
  have hpos : 0 < vonNeumannEntropy originBellDimer A := by
    rw [hent]
    exact Real.log_pos (by norm_num)
  have hrank2 : HasStateSchmidtRankLe A originBellDimer 2 := by
    let v00 : {v : Vertex 2 // v ∈ A} := ⟨(0, 0), Finset.mem_singleton_self _⟩
    let U : Matrix (RegionConfiguration 2 A) (Fin 2) ℂ :=
      fun x i => if x v00 = i then 1 else 0
    let V : Matrix (Fin 2) (RegionConfiguration 2 Aᶜ) ℂ :=
      fun i z => coefficientMatrix originBellDimer A (fun _ => i) z
    refine ⟨U, V, ?_⟩
    ext x z
    rw [Matrix.mul_apply]
    dsimp only [U, V]
    rw [Finset.sum_eq_single (x v00)]
    · simp only [↓reduceIte, one_mul]
      have hx : (fun _ : {v : Vertex 2 // v ∈ A} => x v00) = x := by
        funext ⟨w, hw⟩
        have hw' : w = (0, 0) := Finset.mem_singleton.mp hw
        subst hw'
        rfl
      rw [hx]
    · intro b _ hb
      simp [hb.symm]
    · intro habs
      exact (habs (Finset.mem_univ _)).elim
  have hnot1 : ¬ HasStateSchmidtRankLe A originBellDimer 1 := by
    intro hr1
    have hle := vonNeumannEntropy_le_log_cutRank originBellDimer hnorm A 1 hr1
    simp only [Nat.cast_one, Real.log_one] at hle
    linarith
  exact ⟨hnorm, hrank2, hnot1, hent, hpos,
    vonNeumannEntropy_le_log_cutRank originBellDimer hnorm A 2 hrank2⟩

/-- **Negative Control (`zero_hamiltonian_not_gapped`)**: on any grid with `1 ≤ L` and
`2 ≤ q` (in particular `L = 2, q = 2`), the zero local Hamiltonian (`hv = 0, he = 0`)
fails `FullSystemGap` for every `Δ > 0`, and its affine spectral filter acts as the
identity with zero contraction on `(ℂ ∙ Ω)ᗮ`. -/
theorem zero_hamiltonian_not_gapped {L q : ℕ} (hL : 1 ≤ L) (hq : 2 ≤ q)
    (Ω : State L q) (Δ : ℝ) (hΔ : 0 < Δ) :
    ¬ FullSystemGap (Hamiltonian (fun _ : Vertex L => (0 : Operator L q))
        (fun _ : Edge L => (0 : Operator L q))) Ω 0 Δ := by
  intro hgap
  obtain ⟨ψ, hne, horth⟩ := exists_nonzero_orthogonal_grid hL hq Ω
  have hpos : 0 < ‖ψ‖ ^ 2 := sq_pos_of_pos (norm_pos_iff.mpr hne)
  have hg := hgap ψ
  have hH0 : Hamiltonian (fun _ : Vertex L => (0 : Operator L q))
      (fun _ : Edge L => (0 : Operator L q)) = 0 := by simp [Hamiltonian]
  have hz : ‖inner ℂ Ω ψ‖ ^ 2 = 0 := by simp [horth]
  rw [hH0, hz] at hg
  simp only [asMap, map_zero, zero_apply, inner_zero_right,
    Complex.zero_re] at hg
  nlinarith [hΔ, hpos, hg]

/-- Without a spectral gap (`H = 0`), every nonzero-centered affine filter step acts as
the identity on all of `State L q` and therefore cannot contract `(ℂ ∙ Ω)ᗮ`. -/
theorem zero_hamiltonian_filter_no_contraction {L q : ℕ} (c : ℝ) (hc : c ≠ 0)
    (ψ : State L q) :
    affineFilterStepCLM (Hamiltonian (fun _ : Vertex L => (0 : Operator L q))
      (fun _ : Edge L => (0 : Operator L q))) c 0 ψ = ψ := by
  have hH0 : Hamiltonian (fun _ : Vertex L => (0 : Operator L q))
      (fun _ : Edge L => (0 : Operator L q)) = 0 := by simp [Hamiltonian]
  rw [hH0]
  simp only [affineFilterStepCLM, sub_zero, asMap, map_zero,
    smul_apply, ContinuousLinearMap.id_apply, smul_smul]
  have h1 : ((c⁻¹ : ℝ) : ℂ) * (c : ℂ) = 1 := by
    norm_cast
    exact inv_mul_cancel₀ hc
  rw [h1, one_smul]

/-! ## Inline concrete instantiations and pure-kernel verification -/

example : Fintype.card (Edge 2) ≤ 8 := by
  simpa using card_edge_le 2

example : ¬ FullSystemGap (Hamiltonian (fun _ : Vertex 2 => (0 : Operator 2 2))
    (fun _ : Edge 2 => (0 : Operator 2 2))) allZeroState 0 1 :=
  zero_hamiltonian_not_gapped (by norm_num) (by norm_num) allZeroState 1 zero_lt_one

example : vonNeumannEntropy originBellDimer ({(0, 0)} : Finset (Vertex 2)) = Real.log 2 :=
  bell_dimer_cutRank_control.2.2.2.1

#check opNorm_hamiltonian_le_card
#check opNorm_hamiltonian_le
#check abs_expectation_le_opNorm_mul_sq
#check groundEnergy_le_opNorm
#check ground_add_gap_le_of_exists_orthogonal
#check spectralStepCLM_pow_ground
#check richardsonFilterCLM_pow_norm_le_orthogonal
#check richardsonFilterCLM_ground_projection_error
#check grid_richardson_projection_error
#check hasStateSchmidtRankLe_of_cutSchmidtRank_product
#check vonNeumannEntropy_le_log_matrixRank
#check vonNeumannEntropy_le_log_cutRank
#check area_law_of_exact_boundary_agsp
#check product_hamiltonian_agsp_control
#check bell_dimer_cutRank_control
#check zero_hamiltonian_not_gapped

assert_pure_kernel card_vertex
assert_pure_kernel edgeDirSource
assert_pure_kernel edgeDirSource_injective
assert_pure_kernel card_edge_le
assert_pure_kernel opNorm_hamiltonian_le_card
assert_pure_kernel opNorm_hamiltonian_le
assert_pure_kernel abs_expectation_le_opNorm_mul_sq
assert_pure_kernel abs_expectation_hamiltonian_le
assert_pure_kernel groundEnergy_le_opNorm
assert_pure_kernel ground_add_gap_le_of_exists_orthogonal
assert_pure_kernel exists_nonzero_orthogonal_grid
assert_pure_kernel affineFilterStepCLM
assert_pure_kernel spectralStepCLM
assert_pure_kernel richardsonCenter
assert_pure_kernel richardsonFilterCLM
assert_pure_kernel richardsonRatio
assert_pure_kernel richardsonRatio_bounds
assert_pure_kernel asMap_isSymmetric
assert_pure_kernel affineFilterStepCLM_isSymmetric
assert_pure_kernel affineFilterStepCLM_fixed_point
assert_pure_kernel spectralStepCLM_pow_ground
assert_pure_kernel richardsonFilterCLM_pow_ground
assert_pure_kernel affineFilterStepCLM_orthogonal_invariant
assert_pure_kernel spectralStepCLM_orthogonal_invariant
assert_pure_kernel richardsonFilterCLM_pow_orthogonal_invariant
assert_pure_kernel orthogonal_rayleigh_interval
assert_pure_kernel symmetric_norm_le_of_quad_on_orthogonal
assert_pure_kernel richardsonFilterCLM_norm_le_orthogonal
assert_pure_kernel richardsonFilterCLM_pow_norm_le_orthogonal
assert_pure_kernel richardsonFilterCLM_ground_projection_error
assert_pure_kernel grid_richardson_projection_error
assert_pure_kernel liftCutProduct
assert_pure_kernel splitOperator_liftCutProduct
assert_pure_kernel HasCutSchmidtRankLe
assert_pure_kernel HasStateSchmidtRankLe
assert_pure_kernel hasStateSchmidtRankLe_iff_sum_vecMulVec
assert_pure_kernel IsCutOperatorAGSP
assert_pure_kernel isCutOperatorAGSP_of_richardson
assert_pure_kernel asMap_mul_apply
assert_pure_kernel coefficientMatrix_liftCutProduct
assert_pure_kernel hasStateSchmidtRankLe_smul
assert_pure_kernel hasStateSchmidtRankLe_of_cutSchmidtRank_product
assert_pure_kernel one_le_of_norm_eq_one_of_hasStateSchmidtRankLe
assert_pure_kernel vonNeumannEntropy_le_log_matrixRank
assert_pure_kernel vonNeumannEntropy_le_log_cutRank
assert_pure_kernel area_law_of_exact_boundary_agsp
assert_pure_kernel area_law_of_cut_prepared_state
assert_pure_kernel negZeroProjectorOnsite
assert_pure_kernel zeroRegionProjector
assert_pure_kernel zeroCutProjector
assert_pure_kernel boundary_nonneg
assert_pure_kernel negZeroHamiltonian_eq_sub_four
assert_pure_kernel asMap_zeroCutProjector_apply
assert_pure_kernel product_hamiltonian_agsp_control
assert_pure_kernel originHorizEdge
assert_pure_kernel originBellDimer
assert_pure_kernel bell_dimer_cutRank_control
assert_pure_kernel zero_hamiltonian_not_gapped
assert_pure_kernel zero_hamiltonian_filter_no_contraction

#print axioms opNorm_hamiltonian_le
#print axioms richardsonFilterCLM_ground_projection_error
#print axioms vonNeumannEntropy_le_log_cutRank
#print axioms area_law_of_exact_boundary_agsp
#print axioms product_hamiltonian_agsp_control
#print axioms bell_dimer_cutRank_control
#print axioms zero_hamiltonian_not_gapped

end PhysProof.GridAreaLaw
