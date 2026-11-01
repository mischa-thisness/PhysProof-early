import PhysProof.Physics.QFT.FreeField.FreeScalarNormControlledApproximation

/-!
# Removing the bounded-region restriction for the actual free-scalar vacuum

This is a conditional restriction-removal theorem. A geometry-independent
bounded-region covariance estimate remains an explicit, unproved premise.
The actual vector state and earned norm-controlled finite-vector approximation
extend that estimate to arbitrary regions with fixed prefactor sixteen and
unchanged distance/rate. No unconditional HK mass gap or generic OS result is claimed.
-/

noncomputable section
open Set Filter NormedSpace
open scoped Topology

namespace PhysProof.FreeScalarUniformCovarianceTransfer
open BoseFockSpace FreeScalarNormControlledApproximation FreeScalarVacuumAlgebraNet

/-- The truncated correlation of the actual completed Fock vacuum. -/
def vacuumCovariance (m : ℝ) (hm : 0 < m) (A B : Op m hm) : ℂ :=
  @inner ℂ (ScalarFockSpace m hm) _ (vacuum (OneParticleSpace m hm))
      (A (B (vacuum (OneParticleSpace m hm)))) -
    @inner ℂ (ScalarFockSpace m hm) _ (vacuum (OneParticleSpace m hm))
      (A (vacuum (OneParticleSpace m hm))) *
    @inner ℂ (ScalarFockSpace m hm) _ (vacuum (OneParticleSpace m hm))
      (B (vacuum (OneParticleSpace m hm)))

/-- Exact agreement with the public net's embedded operators and vacuum functional. -/
theorem vacuumCovariance_eq_public (m : ℝ) (hm : 0 < m) (O V : Set MinkowskiSpace)
    (A : regionAlgebra m hm O) (B : regionAlgebra m hm V) :
    vacuumCovariance m hm A B =
      vacuumState m hm (embed m hm O A * embed m hm V B) -
        vacuumState m hm (embed m hm O A) * vacuumState m hm (embed m hm V B) := rfl

/-- The operator of the exact stored public theory, with its concrete subtype exposed once. -/
def theoryOperator (m : ℝ) (hm : 0 < m) (O : Set MinkowskiSpace)
    (A : (theory m hm).net.algebra O) : Op m hm :=
  (show regionAlgebra m hm O from A).val

/-- The stored theory operator belongs to the actual region algebra. -/
theorem theoryOperator_mem (m : ℝ) (hm : 0 < m) (O : Set MinkowskiSpace)
    (A : (theory m hm).net.algebra O) : theoryOperator m hm O A ∈ regionAlgebra m hm O :=
  (show regionAlgebra m hm O from A).property

/-- Exact public embedding norm, without any spacetime-norm isometry assertion.
This is a tautology of construction: theoryOperator exposes the stored subtype operator;
the analytic content is the independently proved restriction-removal estimate below. -/
theorem theory_embed_norm (m : ℝ) (hm : 0 < m) (O : Set MinkowskiSpace)
    (A : (theory m hm).net.algebra O) :
    ‖(theory m hm).net.embed O A‖ = ‖theoryOperator m hm O A‖ := rfl

/-- The stored theory's vacuum covariance is the actual vector-state covariance.
This is a tautology of construction: the two definitions expose the same actual vector state;
the covariance limit and restriction-removal estimate below carry the analytic content. -/
theorem theory_covariance (m : ℝ) (hm : 0 < m) (O V : Set MinkowskiSpace)
    (A : (theory m hm).net.algebra O) (B : (theory m hm).net.algebra V) :
    ‖(theory m hm).vacuum ((theory m hm).net.embed O A * (theory m hm).net.embed V B) -
      (theory m hm).vacuum ((theory m hm).net.embed O A) *
        (theory m hm).vacuum ((theory m hm).net.embed V B)‖ =
      ‖vacuumCovariance m hm (theoryOperator m hm O A) (theoryOperator m hm V B)‖ := rfl

/-- The product coefficient needs only the adjoint and forward vacuum images. -/
theorem vacuumCovariance_eq_inner_star (m : ℝ) (hm : 0 < m) (A B : Op m hm) :
    vacuumCovariance m hm A B =
      @inner ℂ (ScalarFockSpace m hm) _ (star A (vacuum (OneParticleSpace m hm)))
        (B (vacuum (OneParticleSpace m hm))) -
      @inner ℂ (ScalarFockSpace m hm) _ (vacuum (OneParticleSpace m hm))
        (A (vacuum (OneParticleSpace m hm))) *
      @inner ℂ (ScalarFockSpace m hm) _ (vacuum (OneParticleSpace m hm))
        (B (vacuum (OneParticleSpace m hm))) := by
  rw [vacuumCovariance, ContinuousLinearMap.star_eq_adjoint]
  congr 1
  exact (ContinuousLinearMap.adjoint_inner_left A _ _).symm

set_option backward.isDefEq.respectTransparency false in
/-- Bounded subregions in the public Minkowski coordinates, with the same operator bound. -/
theorem bounded_region_approximation (m : ℝ) (hm : 0 < m) (O : Set MinkowskiSpace)
    (A : Op m hm) (hA : A ∈ regionAlgebra m hm O)
    (F : Finset (ScalarFockSpace m hm)) {ε : ℝ} (hε : 0 < ε) :
    ∃ W : Set MinkowskiSpace, Bornology.IsBounded W ∧ W ⊆ O ∧
      ∃ B : Op m hm, B ∈ regionAlgebra m hm W ∧ ‖B‖ ≤ 4 * ‖A‖ ∧
        ∀ v ∈ F, ‖(B - A) v‖ < ε ∧ ‖(star B - star A) v‖ < ε := by
  obtain ⟨V, hVb, hVO, B, hB, hBn, herr⟩ :=
    bounded_operator_approximation m hm (WithLp.ofLp ⁻¹' O) A hA F hε
  let e := PiLp.continuousLinearEquiv 2 ℝ (fun _ : Fin 4 => ℝ)
  have hWb : Bornology.IsBounded (WithLp.ofLp '' V : Set MinkowskiSpace) :=
    e.toContinuousLinearMap.lipschitz.isBounded_image hVb
  refine ⟨WithLp.ofLp '' V, hWb, ?_, B, ?_, hBn, herr⟩
  · rintro x ⟨y, hy, rfl⟩
    exact hVO hy
  · have hsub : V ⊆ WithLp.ofLp ⁻¹' (WithLp.ofLp '' V) :=
      fun x hx => Set.mem_image_of_mem WithLp.ofLp hx
    change B ∈ FreeScalarLocalAlgebras.algebra m hm (WithLp.ofLp ⁻¹' (WithLp.ofLp '' V))
    exact FreeScalarLocalAlgebras.isotony m hm hsub hB

set_option backward.isDefEq.respectTransparency false in
/-- A sequence is selected for the two specified vacuum images only. No common strong sequence
on every Fock vector is inferred. -/
theorem vacuum_approximation_sequence (m : ℝ) (hm : 0 < m) (O : Set MinkowskiSpace)
    (A : Op m hm) (hA : A ∈ regionAlgebra m hm O) :
    ∃ W : ℕ → Set MinkowskiSpace, ∃ B : ℕ → Op m hm,
      (∀ n, Bornology.IsBounded (W n) ∧ W n ⊆ O ∧
        B n ∈ regionAlgebra m hm (W n) ∧ ‖B n‖ ≤ 4 * ‖A‖) ∧
      Tendsto (fun n => B n (vacuum (OneParticleSpace m hm))) atTop
        (𝓝 (A (vacuum (OneParticleSpace m hm)))) ∧
      Tendsto (fun n => star (B n) (vacuum (OneParticleSpace m hm))) atTop
        (𝓝 (star A (vacuum (OneParticleSpace m hm)))) := by
  classical
  let Ω : ScalarFockSpace m hm := vacuum (OneParticleSpace m hm)
  have heps : Tendsto (fun n : ℕ => (1 : ℝ) / (n + 1)) atTop (𝓝 0) :=
    tendsto_one_div_add_atTop_nhds_zero_nat
  have happ (n : ℕ) := bounded_region_approximation m hm O A hA {Ω}
    (show 0 < (1 : ℝ) / (n + 1) by positivity)
  choose W hWb hWO B hB hBn hclose using happ
  refine ⟨W, B, fun n => ⟨hWb n, hWO n, hB n, hBn n⟩, ?_, ?_⟩
  · apply Metric.tendsto_nhds.mpr
    intro ε hε
    filter_upwards [Metric.tendsto_nhds.mp heps ε hε] with n hn
    have hc := (hclose n Ω (Finset.mem_singleton_self Ω)).1
    rw [ContinuousLinearMap.sub_apply, ← dist_eq_norm] at hc
    have hn' : (1 : ℝ) / (n + 1) < ε := by
      simpa only [Real.dist_eq, sub_zero, abs_of_pos (by positivity : 0 < (1 : ℝ) / (n + 1))]
        using hn
    exact hc.trans hn'
  · apply Metric.tendsto_nhds.mpr
    intro ε hε
    filter_upwards [Metric.tendsto_nhds.mp heps ε hε] with n hn
    have hc := (hclose n Ω (Finset.mem_singleton_self Ω)).2
    rw [ContinuousLinearMap.sub_apply, ← dist_eq_norm] at hc
    have hn' : (1 : ℝ) / (n + 1) < ε := by
      simpa only [Real.dist_eq, sub_zero, abs_of_pos (by positivity : 0 < (1 : ℝ) / (n + 1))]
        using hn
    exact hc.trans hn'

/-- Continuity is proved for the actual vector state, not assumed for arbitrary states. -/
theorem vacuumCovariance_tendsto (m : ℝ) (hm : 0 < m) {α : Type*} {l : Filter α}
    (A B : α → Op m hm) (A₀ B₀ : Op m hm)
    (hA : Tendsto (fun a => A a (vacuum (OneParticleSpace m hm))) l
      (𝓝 (A₀ (vacuum (OneParticleSpace m hm)))))
    (hAs : Tendsto (fun a => star (A a) (vacuum (OneParticleSpace m hm))) l
      (𝓝 (star A₀ (vacuum (OneParticleSpace m hm)))))
    (hB : Tendsto (fun a => B a (vacuum (OneParticleSpace m hm))) l
      (𝓝 (B₀ (vacuum (OneParticleSpace m hm))))) :
    Tendsto (fun a => vacuumCovariance m hm (A a) (B a)) l
      (𝓝 (vacuumCovariance m hm A₀ B₀)) := by
  simp only [vacuumCovariance_eq_inner_star]
  exact (hAs.inner hB).sub ((tendsto_const_nhds.inner hA).mul (tendsto_const_nhds.inner hB))

/-- The still-unproved geometry-independent premise is restricted to bounded regions.
The coefficient C precedes every region, operator and distance quantifier. -/
def BoundedCovarianceEstimate (m : ℝ) (hm : 0 < m) (Δ C : ℝ) : Prop :=
  ∀ O V : Set MinkowskiSpace, Bornology.IsBounded O → Bornology.IsBounded V →
    ∀ A : regionAlgebra m hm O, ∀ B : regionAlgebra m hm V,
      V ⊆ causalComplement O → ∀ d : ℝ, 0 < d →
      (∀ x ∈ O, ∀ y ∈ V, lorentzInner (x - y) (x - y) ≥ d ^ 2) →
      ‖vacuumCovariance m hm A B‖ ≤ C * ‖(A : Op m hm)‖ * ‖(B : Op m hm)‖ *
        Real.exp (-Δ * d)

set_option backward.isDefEq.respectTransparency false in
/-- Genuine restriction removal: the bounded-region estimate earns an arbitrary-region estimate
with exactly factor16 and the same distance and exponential rate.
This does not prove its premise. -/
theorem uniform_covariance_of_bounded (m : ℝ) (hm : 0 < m) (Δ C : ℝ) (hC : 0 ≤ C)
    (hbounded : BoundedCovarianceEstimate m hm Δ C)
    (O V : Set MinkowskiSpace) (A : regionAlgebra m hm O) (B : regionAlgebra m hm V)
    (hlocal : V ⊆ causalComplement O) (d : ℝ) (hd : 0 < d)
    (hsep : ∀ x ∈ O, ∀ y ∈ V, lorentzInner (x - y) (x - y) ≥ d ^ 2) :
    ‖vacuumCovariance m hm A B‖ ≤ (16 * C) * ‖(A : Op m hm)‖ * ‖(B : Op m hm)‖ *
      Real.exp (-Δ * d) := by
  obtain ⟨On, An, hAn, ha, has⟩ := vacuum_approximation_sequence m hm O A A.property
  obtain ⟨Vn, Bn, hBn, hb, _⟩ := vacuum_approximation_sequence m hm V B B.property
  have hlimit := vacuumCovariance_tendsto m hm An Bn A B ha has hb
  apply le_of_tendsto hlimit.norm
  apply Eventually.of_forall
  intro n
  have hlocn : Vn n ⊆ causalComplement (On n) := by
    intro y hy x hx
    exact hlocal ((hBn n).2.1 hy) x ((hAn n).2.1 hx)
  have hsepn : ∀ x ∈ On n, ∀ y ∈ Vn n,
      lorentzInner (x - y) (x - y) ≥ d ^ 2 :=
    fun x hx y hy => hsep x ((hAn n).2.1 hx) y ((hBn n).2.1 hy)
  have hh := hbounded (On n) (Vn n) (hAn n).1 (hBn n).1
    ⟨An n, (hAn n).2.2.1⟩ ⟨Bn n, (hBn n).2.2.1⟩ hlocn d hd hsepn
  calc
    _ ≤ C * ‖An n‖ * ‖Bn n‖ * Real.exp (-Δ * d) := hh
    _ ≤ C * (4 * ‖(A : Op m hm)‖) * (4 * ‖(B : Op m hm)‖) *
        Real.exp (-Δ * d) := by
      gcongr
      · exact (hAn n).2.2.2
      · exact (hBn n).2.2.2
    _ = _ := by ring

/-- The full bound in the original stored theory's exact operator, state and norm interfaces. -/
theorem public_uniform_covariance_of_bounded (m : ℝ) (hm : 0 < m) (Δ C : ℝ)
    (hC : 0 ≤ C) (hbounded : BoundedCovarianceEstimate m hm Δ C)
    (O V : Set MinkowskiSpace) (A : (theory m hm).net.algebra O)
    (B : (theory m hm).net.algebra V) (hlocal : V ⊆ causalComplement O)
    (d : ℝ) (hd : 0 < d)
    (hsep : ∀ x ∈ O, ∀ y ∈ V, lorentzInner (x - y) (x - y) ≥ d ^ 2) :
    ‖(theory m hm).vacuum ((theory m hm).net.embed O A * (theory m hm).net.embed V B) -
      (theory m hm).vacuum ((theory m hm).net.embed O A) *
        (theory m hm).vacuum ((theory m hm).net.embed V B)‖ ≤
      (16 * C) * ‖(theory m hm).net.embed O A‖ * ‖(theory m hm).net.embed V B‖ *
        Real.exp (-Δ * d) := by
  rw [theory_covariance, theory_embed_norm, theory_embed_norm]
  exact uniform_covariance_of_bounded m hm Δ C hC hbounded O V
    ⟨theoryOperator m hm O A, theoryOperator_mem m hm O A⟩
    ⟨theoryOperator m hm V B, theoryOperator_mem m hm V B⟩ hlocal d hd hsep

set_option backward.isDefEq.respectTransparency false in
/-- Conditional interface reduction for the actual public theory. The bounded-region premise
remains explicit; no unconditional mass gap or axiom retirement is asserted. -/
theorem hasMassGap_of_bounded_estimate (m : ℝ) (hm : 0 < m) (Δ C : ℝ)
    (hΔ : 0 < Δ) (hC : 0 < C) (hbounded : BoundedCovarianceEstimate m hm Δ C) :
    (theory m hm).hasMassGap Δ := by
  refine ⟨hΔ, 16 * C, mul_pos (by norm_num) hC, ?_⟩
  exact fun O V A B hlocal d hd hsep =>
    public_uniform_covariance_of_bounded m hm Δ C hC.le hbounded O V A B hlocal d hd hsep

/-- Completed-region bounded covariance estimate: the conditional bounded-region
clustering premise where Lorentz separation is measured between the causal completions
`causalCompletion O` and `causalCompletion V` rather than the uncompleted regions `O, V`.
Unlike `BoundedCovarianceEstimate` (whose uncompleted separation premise is triggered by
the thin finite tubes `tubeSequence n` in `FreeScalarFiniteTubeGeometry.lean`), this
premise measures separation on `causalCompletion O` and `causalCompletion V` while
remaining an explicit conditional assumption. -/
def CausallyCompleteBoundedCovarianceEstimate (m : ℝ) (hm : 0 < m) (Δ C : ℝ) : Prop :=
  ∀ O V : Set MinkowskiSpace, Bornology.IsBounded O → Bornology.IsBounded V →
    ∀ A : regionAlgebra m hm O, ∀ B : regionAlgebra m hm V,
      V ⊆ causalComplement O → ∀ d : ℝ, 0 < d →
      (∀ x ∈ causalCompletion O, ∀ y ∈ causalCompletion V,
        lorentzInner (x - y) (x - y) ≥ d ^ 2) →
      ‖vacuumCovariance m hm A B‖ ≤ C * ‖(A : Op m hm)‖ * ‖(B : Op m hm)‖ *
        Real.exp (-Δ * d)

set_option backward.isDefEq.respectTransparency false in
/-- Restriction removal for `CausallyCompleteBoundedCovarianceEstimate`: monotonicity of
`causalCompletion` (`On n ⊆ O → causalCompletion (On n) ⊆ causalCompletion O`) transfers
completed-region separation from `O, V` to the bounded approximant subregions `On n, Vn n`
with the same factor `16 * C`, distance `d`, and rate `Δ`. -/
theorem causallyComplete_uniform_covariance_of_bounded (m : ℝ) (hm : 0 < m) (Δ C : ℝ) (hC : 0 ≤ C)
    (hbounded : CausallyCompleteBoundedCovarianceEstimate m hm Δ C)
    (O V : Set MinkowskiSpace) (A : regionAlgebra m hm O) (B : regionAlgebra m hm V)
    (hlocal : V ⊆ causalComplement O) (d : ℝ) (hd : 0 < d)
    (hsep : ∀ x ∈ causalCompletion O, ∀ y ∈ causalCompletion V,
      lorentzInner (x - y) (x - y) ≥ d ^ 2) :
    ‖vacuumCovariance m hm A B‖ ≤ (16 * C) * ‖(A : Op m hm)‖ * ‖(B : Op m hm)‖ *
      Real.exp (-Δ * d) := by
  obtain ⟨On, An, hAn, ha, has⟩ := vacuum_approximation_sequence m hm O A A.property
  obtain ⟨Vn, Bn, hBn, hb, _⟩ := vacuum_approximation_sequence m hm V B B.property
  have hlimit := vacuumCovariance_tendsto m hm An Bn A B ha has hb
  apply le_of_tendsto hlimit.norm
  apply Eventually.of_forall
  intro n
  have hlocn : Vn n ⊆ causalComplement (On n) := by
    intro y hy x hx
    exact hlocal ((hBn n).2.1 hy) x ((hAn n).2.1 hx)
  have hsepn : ∀ x ∈ causalCompletion (On n), ∀ y ∈ causalCompletion (Vn n),
      lorentzInner (x - y) (x - y) ≥ d ^ 2 :=
    fun x hx y hy =>
      hsep x (causalCompletion_mono (hAn n).2.1 hx) y (causalCompletion_mono (hBn n).2.1 hy)
  have hh := hbounded (On n) (Vn n) (hAn n).1 (hBn n).1
    ⟨An n, (hAn n).2.2.1⟩ ⟨Bn n, (hBn n).2.2.1⟩ hlocn d hd hsepn
  calc
    _ ≤ C * ‖An n‖ * ‖Bn n‖ * Real.exp (-Δ * d) := hh
    _ ≤ C * (4 * ‖(A : Op m hm)‖) * (4 * ‖(B : Op m hm)‖) *
        Real.exp (-Δ * d) := by
      gcongr
      · exact (hAn n).2.2.2
      · exact (hBn n).2.2.2
    _ = _ := by ring

/-- Completed-region restriction removal in the stored public theory's exact interfaces. -/
theorem public_causallyComplete_uniform_covariance_of_bounded (m : ℝ) (hm : 0 < m) (Δ C : ℝ)
    (hC : 0 ≤ C) (hbounded : CausallyCompleteBoundedCovarianceEstimate m hm Δ C)
    (O V : Set MinkowskiSpace) (A : (theory m hm).net.algebra O)
    (B : (theory m hm).net.algebra V) (hlocal : V ⊆ causalComplement O)
    (d : ℝ) (hd : 0 < d)
    (hsep : ∀ x ∈ causalCompletion O, ∀ y ∈ causalCompletion V,
      lorentzInner (x - y) (x - y) ≥ d ^ 2) :
    ‖(theory m hm).vacuum ((theory m hm).net.embed O A * (theory m hm).net.embed V B) -
      (theory m hm).vacuum ((theory m hm).net.embed O A) *
        (theory m hm).vacuum ((theory m hm).net.embed V B)‖ ≤
      (16 * C) * ‖(theory m hm).net.embed O A‖ * ‖(theory m hm).net.embed V B‖ *
        Real.exp (-Δ * d) := by
  rw [theory_covariance, theory_embed_norm, theory_embed_norm]
  exact causallyComplete_uniform_covariance_of_bounded m hm Δ C hC hbounded O V
    ⟨theoryOperator m hm O A, theoryOperator_mem m hm O A⟩
    ⟨theoryOperator m hm V B, theoryOperator_mem m hm V B⟩ hlocal d hd hsep

set_option backward.isDefEq.respectTransparency false in
/-- Conditional interface reduction from `CausallyCompleteBoundedCovarianceEstimate` to
`(theory m hm).hasCausallyCompleteMassGap Δ`. The completed-region bounded estimate
remains an explicit conditional premise; no unconditional mass gap is claimed. -/
theorem hasCausallyCompleteMassGap_of_bounded_estimate (m : ℝ) (hm : 0 < m) (Δ C : ℝ)
    (hΔ : 0 < Δ) (hC : 0 < C)
    (hbounded : CausallyCompleteBoundedCovarianceEstimate m hm Δ C) :
    (theory m hm).hasCausallyCompleteMassGap Δ := by
  refine ⟨hΔ, 16 * C, mul_pos (by norm_num) hC, ?_⟩
  exact fun O V A B hlocal d hd hsep =>
    public_causallyComplete_uniform_covariance_of_bounded m hm Δ C hC.le hbounded
      O V A B hlocal d hd hsep

/-- Zero operands have exactly zero actual truncated covariance.
This is a tautology of construction from the vector-state formula, serving only as a zero control;
the positive-variance limit control below supplies a genuine nonzero observable. -/
theorem zero_covariance_control (m : ℝ) (hm : 0 < m) (A : Op m hm) :
    vacuumCovariance m hm 0 A = 0 ∧ vacuumCovariance m hm A 0 = 0 := by
  simp only [vacuumCovariance]
  set v : ScalarFockSpace m hm := vacuum (OneParticleSpace m hm)
  simp

/-- The normalized vacuum makes both identity-operand covariances exactly zero. -/
theorem identity_covariance_control (m : ℝ) (hm : 0 < m) (A : Op m hm) :
    vacuumCovariance m hm 1 A = 0 ∧ vacuumCovariance m hm A 1 = 0 := by
  have hn : ‖(vacuum (OneParticleSpace m hm) : ScalarFockSpace m hm)‖ = 1 := vacuum_norm _
  simp only [vacuumCovariance]
  set v : ScalarFockSpace m hm := vacuum (OneParticleSpace m hm)
  have hvv : @inner ℂ (ScalarFockSpace m hm) _ v v = 1 := by
    have h : @inner ℂ (ScalarFockSpace m hm) _ v v = ((‖v‖ : ℝ) : ℂ) ^ 2 :=
      inner_self_eq_norm_sq_to_K v
    rw [h, show ‖v‖ = 1 from hn]
    simp
  simp only [ContinuousLinearMap.one_apply, hvv]
  simp

set_option backward.isDefEq.respectTransparency false in
/-- A genuine centered local mode has positive variance. The newly constructed bounded-region
approximants preserve its covariance in the limit and have eventually positive variance.
This is a same-observable control, not an assertion of nonzero separated cross-correlation. -/
theorem positive_variance_limit_control (m : ℝ) (hm : 0 < m) :
    ∃ A : Op m hm, A ∈ regionAlgebra m hm Set.univ ∧
      0 < (vacuumCovariance m hm (star A) A).re ∧
      ∃ W : ℕ → Set MinkowskiSpace, ∃ B : ℕ → Op m hm,
        (∀ n, Bornology.IsBounded (W n) ∧ W n ⊆ Set.univ ∧
          B n ∈ regionAlgebra m hm (W n) ∧ ‖B n‖ ≤ 4 * ‖A‖) ∧
        Tendsto (fun n => vacuumCovariance m hm (star (B n)) (B n)) atTop
          (𝓝 (vacuumCovariance m hm (star A) A)) ∧
        ∀ᶠ n in atTop, 0 < (vacuumCovariance m hm (star (B n)) (B n)).re := by
  obtain ⟨A, hA0, hAp, _⟩ := FreeScalarCompactLocalMode.local_observable_control m hm
  have hpos : 0 < (vacuumCovariance m hm (star (A : Op m hm)) A).re := by
    have he : vacuumCovariance m hm (star (A : Op m hm)) A =
        vacuumState m hm (star (embed m hm _ A) * embed m hm _ A) -
          vacuumState m hm (embed m hm _ (star A)) * vacuumState m hm (embed m hm _ A) := rfl
    rw [he, hA0, mul_zero, sub_zero]
    exact hAp
  have hmem : (A : Op m hm) ∈ regionAlgebra m hm Set.univ :=
    FreeScalarLocalAlgebras.isotony m hm (Set.preimage_mono (Set.subset_univ _)) A.property
  obtain ⟨W, B, hB, ha, has⟩ := vacuum_approximation_sequence m hm Set.univ A hmem
  have hss : Tendsto (fun n => star (star (B n)) (vacuum (OneParticleSpace m hm))) atTop
      (𝓝 (star (star (A : Op m hm)) (vacuum (OneParticleSpace m hm)))) := by
    simpa only [star_star] using ha
  have hcv := vacuumCovariance_tendsto m hm (fun n => star (B n)) B (star (A : Op m hm))
    A has hss ha
  have hreal : Tendsto (fun n => (vacuumCovariance m hm (star (B n)) (B n)).re) atTop
      (𝓝 (vacuumCovariance m hm (star (A : Op m hm)) A).re) :=
    Complex.continuous_re.continuousAt.tendsto.comp hcv
  exact ⟨A, hmem, hpos, W, B, hB, hcv, hreal.eventually (isOpen_Ioi.mem_nhds hpos)⟩

#check @uniform_covariance_of_bounded
#check @hasMassGap_of_bounded_estimate
#check @causallyComplete_uniform_covariance_of_bounded
#check @hasCausallyCompleteMassGap_of_bounded_estimate
assert_pure_kernel vacuumCovariance
assert_pure_kernel vacuumCovariance_eq_public
assert_pure_kernel theoryOperator
assert_pure_kernel theoryOperator_mem
assert_pure_kernel theory_embed_norm
assert_pure_kernel theory_covariance
assert_pure_kernel vacuumCovariance_eq_inner_star
assert_pure_kernel bounded_region_approximation
assert_pure_kernel vacuum_approximation_sequence
assert_pure_kernel vacuumCovariance_tendsto
assert_pure_kernel BoundedCovarianceEstimate
assert_pure_kernel uniform_covariance_of_bounded
assert_pure_kernel public_uniform_covariance_of_bounded
assert_pure_kernel hasMassGap_of_bounded_estimate
assert_pure_kernel CausallyCompleteBoundedCovarianceEstimate
assert_pure_kernel causallyComplete_uniform_covariance_of_bounded
assert_pure_kernel public_causallyComplete_uniform_covariance_of_bounded
assert_pure_kernel hasCausallyCompleteMassGap_of_bounded_estimate
assert_pure_kernel zero_covariance_control
assert_pure_kernel identity_covariance_control
assert_pure_kernel positive_variance_limit_control
#print axioms bounded_region_approximation
#print axioms vacuum_approximation_sequence
#print axioms vacuumCovariance_tendsto
#print axioms uniform_covariance_of_bounded
#print axioms theory_embed_norm
#print axioms public_uniform_covariance_of_bounded
#print axioms hasMassGap_of_bounded_estimate
#print axioms causallyComplete_uniform_covariance_of_bounded
#print axioms public_causallyComplete_uniform_covariance_of_bounded
#print axioms hasCausallyCompleteMassGap_of_bounded_estimate
#print axioms positive_variance_limit_control

end PhysProof.FreeScalarUniformCovarianceTransfer
