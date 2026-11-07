import PhysProof.Physics.QFT.FreeField.FreeScalarFiniteTubeCovarianceReduction
import PhysProof.Physics.QFT.FreeField.FreeScalarCompactSmearingApproximation
import PhysProof.Physics.QFT.FreeField.SegalSmearingStrongContinuity

/-! lens1 probe, not part of the build. Reduces `¬ hasMassGap` to one named statement:
real-linear closure density in the ONE-PARTICLE space, with explicit Weyl-form witness. -/

noncomputable section
open Set Filter
open scoped Topology
namespace PhysProof.Lens1
open BoseFockSpace FreeScalarVacuumAlgebraNet FreeScalarNormControlledApproximation
open FreeScalarUniformCovarianceTransfer FreeScalarFiniteTubeGeometry
open FreeScalarCompactLocalMode FreeScalarSeparatedCovarianceNonzero
open FreeScalarFiniteTubeCovarianceReduction FreeScalarLocalAlgebras
open FreeScalarSubregionClustering FreeScalarLorentzFrameClustering
open FreeScalarTubeBoundaryGluing FreeScalarLocalityBoundaryMatching

variable (m : ℝ) (hm : 0 < m)

/-- The open premise, in the exact Lean form, with REAL closure only: no complex scalars,
closure of real tests' mass-shell images in L²(massShellMeasure). -/
def RealTubeDensity : Prop :=
  ∀ g : SchwartzSpace4, Function.support g ⊆ WithLp.ofLp ⁻¹' separatedBox →
    ∀ n : ℕ, massShellRestriction m hm g ∈
      closure (localizedOneParticle m hm (WithLp.ofLp ⁻¹' tubeSequence n))

/-- The actual Weyl unitary, typed as an operator on the scalar Fock space. -/
def W (v : OneParticleSpace m hm) (t : ℝ) : Op m hm := ((segalUnitaryGroup v).U t).toClm

theorem norm_W_le (v : OneParticleSpace m hm) (t : ℝ) : ‖W m hm v t‖ ≤ 1 := by
  apply ContinuousLinearMap.opNorm_le_bound _ (by norm_num)
  intro Ψ
  rw [one_mul]
  exact (segalUnitaryGroup_norm v t Ψ).le

/-- Density + Segal strong continuity discharges `TubeVacuumApproximation` for a Weyl-minus-scalar
operator at K = 1 + ‖c‖. The approximants are honest elements of the NORM-closed tube algebra. -/
theorem tubeApprox_of_density (v : OneParticleSpace m hm) (t : ℝ) (c : ℂ)
    (hv : ∀ n : ℕ, v ∈ closure (localizedOneParticle m hm (WithLp.ofLp ⁻¹' tubeSequence n))) :
    TubeVacuumApproximation m hm (W m hm v t - c • (1 : Op m hm)) (1 + ‖c‖) := by
  intro n ε hε
  let Ω : ScalarFockSpace m hm := vacuum (OneParticleSpace m hm)
  have hc := (SegalSmearingStrongContinuity.continuous_smearing (h := OneParticleSpace m hm) t Ω).continuousAt (x := v)
  obtain ⟨δ, hδ, hball⟩ := Metric.continuousAt_iff'.mp hc ε hε |> Metric.eventually_nhds_iff.mp
  obtain ⟨w, hwK, hwd⟩ := Metric.mem_closure_iff.mp (hv n) δ hδ
  obtain ⟨f, hf, rfl⟩ := hwK
  have hmem : W m hm (massShellRestriction m hm f) t ∈ regionAlgebra m hm (tubeSequence n) :=
    generator_mem m hm _ f hf t
  refine ⟨⟨W m hm (massShellRestriction m hm f) t - c • (1 : Op m hm),
    (regionAlgebra m hm (tubeSequence n)).sub_mem hmem
      ((regionAlgebra m hm (tubeSequence n)).smul_mem (regionAlgebra m hm (tubeSequence n)).one_mem c)⟩, ?_, ?_⟩
  · refine (norm_sub_le _ _).trans ?_
    refine add_le_add (norm_W_le m hm _ t) ?_
    rw [norm_smul]
    have h1 : ‖(1 : Op m hm)‖ ≤ 1 := by
      apply ContinuousLinearMap.opNorm_le_bound _ (by norm_num)
      intro Ψ; simp
    exact (mul_le_mul_of_nonneg_left h1 (norm_nonneg c)).trans_eq (mul_one _)
  · have hd := hball (by rw [dist_comm]; exact hwd)
    rw [dist_eq_norm] at hd
    have he : ((W m hm (massShellRestriction m hm f) t - c • (1 : Op m hm)) -
        (W m hm v t - c • (1 : Op m hm))) Ω =
        W m hm (massShellRestriction m hm f) t Ω - W m hm v t Ω := by
      rw [sub_sub_sub_cancel_right]; rfl
    show ‖((W m hm (massShellRestriction m hm f) t - c • (1 : Op m hm)) -
        (W m hm v t - c • (1 : Op m hm))) Ω‖ < ε
    rw [he]
    exact hd

set_option allowUnsafeReducibility true in
attribute [local reducible] BoseFockSpace ScalarFockSpace

/-- `local_observable_control` with its Weyl form exposed: it is `U - c`. -/
theorem local_observable_weyl :
    ∃ (f : SchwartzSpace4) (t : ℝ) (c : ℂ) (C : regionAlgebra m hm box),
      Function.support f ⊆ WithLp.ofLp ⁻¹' box ∧
      (C : Op m hm) = W m hm (massShellRestriction m hm f) t - c • (1 : Op m hm) ∧
      vacuumState m hm (embed m hm box C) = 0 ∧
      0 < (vacuumState m hm (star (embed m hm box C) * embed m hm box C)).re := by
  let f := test (massShellEmbed m hm 0)
  let v := massShellRestriction m hm f
  let Ω := vacuum (OneParticleSpace m hm)
  obtain ⟨t, _, _, ht⟩ := segalUnitaryGroup_offDiagonal_control v (massShell_test_ne_zero m hm)
  let U : regionAlgebra m hm box :=
    ⟨((segalUnitaryGroup v).U t).toClm,
      FreeScalarLocalAlgebras.generator_mem m hm _ f (test_support _) t⟩
  let c := vacuumState m hm (embed m hm box U)
  let A : regionAlgebra m hm box := U - c • 1
  have hemb : embed m hm box A = embed m hm box U - c • 1 := by
    apply Subtype.ext; rfl
  have hA : vacuumState m hm (embed m hm box A) = 0 := by
    rw [hemb, map_sub, (vacuumState m hm).map_smul, vacuumState_one,
      smul_eq_mul, mul_one, sub_self]
  have h0 : inner ℂ (segalField v Ω) Ω = 0 := segalField_vacuum_inner_zero v
  have hoff : inner ℂ (segalField v Ω)
      ((A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) Ω) ≠ 0 := by
    have he : (A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) Ω =
        ((segalUnitaryGroup v).U t).toClm Ω - c • Ω := rfl
    rw [he, inner_sub_right, inner_smul_right, h0, mul_zero, sub_zero]
    exact ht
  have hne : (A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) Ω ≠ 0 := by
    intro h
    exact hoff (by rw [h]; exact inner_zero_right _)
  refine ⟨f, t, c, A, test_support _, rfl, hA, ?_⟩
  rw [vacuumState_star_mul, Complex.ofReal_re, embed_coe]
  exact sq_pos_of_pos (norm_pos_iff.mpr hne)

/-- The Lean witness of `separated_box_nonzero_control`, restated so that `D` is visibly
a Weyl unitary minus a scalar and its test has support in `separatedBox`. -/
theorem weyl_witness :
    ∃ (g : SchwartzSpace4) (t : ℝ) (c : ℂ),
      Function.support g ⊆ WithLp.ofLp ⁻¹' separatedBox ∧
      ∃ (A : regionAlgebra m hm box) (D : regionAlgebra m hm separatedBox),
        (D : Op m hm) = W m hm (massShellRestriction m hm g) t - c • (1 : Op m hm) ∧
        vacuumCovariance m hm A D ≠ 0 := by
  obtain ⟨f, t, c, C, hf, hCform, hC, hp⟩ := local_observable_weyl m hm
  obtain ⟨x, hx, hnz⟩ := centered_nonzero_on_open m hm box_bounded C hC hp Metric.isOpen_ball
    separatedNeighborhood_nonempty separatedNeighborhood_subset_interior
  let γ : PoincareCover := translationElement x
  let g := poincareActTestFn γ f
  have hg : Function.support g ⊆ WithLp.ofLp ⁻¹' separatedBox := by
    change Function.support (poincareActTestFn γ f) ⊆ _
    rw [support_poincareActTestFn]
    have h1 : poincareRegion γ (Function.support f) ⊆ poincareRegion γ (WithLp.ofLp ⁻¹' box) :=
      Set.image_mono hf
    rw [poincareRegion_preimage] at h1
    exact h1.trans (Set.preimage_mono (shifted_box_subset hx))
  let D : regionAlgebra m hm separatedBox :=
    inclusion m hm (shifted_box_subset hx) (transform m hm γ box C)
  have he : embed m hm separatedBox D = action m hm γ (embed m hm box C) := by
    dsimp only [D]
    rw [embed_inclusion, embed_transform]
  have hD : (D : Op m hm) = W m hm (massShellRestriction m hm g) t - c • (1 : Op m hm) := by
    have hD0 : (D : Op m hm) = conjugation m hm γ (C : Op m hm) := rfl
    rw [hD0, hCform, map_sub, map_smul, map_one]
    congr 1
    have hc := secondQuantizationEquiv_conj_segalUnitaryGroup (poincareOneParticleEquiv m hm γ)
      (massShellRestriction m hm f) t
    have hr : poincareOneParticleEquiv m hm γ (massShellRestriction m hm f) =
        massShellRestriction m hm g := FockAntiunitary.poincareOneParticle_restriction m hm γ f
    rw [hr] at hc
    exact hc
  refine ⟨g, t, c, hg, star C, D, hD, ?_⟩
  have hi := vacuumState_invariant m hm γ (embed m hm box C)
  have hne : localCovariance m hm box separatedBox (star C) D ≠ 0 := by
    simpa only [localCovariance, he, hi] using hnz
  simpa only [vacuumCovariance_eq_public, localCovariance] using! hne

/-- **The reduction.** `RealTubeDensity` is the ONLY unformalized input: given it, the actual
free scalar net has no `hasMassGap` at any `Δ`. -/
theorem not_hasMassGap_of_realTubeDensity (hd : RealTubeDensity m hm) (Δ : ℝ) :
    ¬ (theory m hm).hasMassGap Δ := by
  intro hgap
  obtain ⟨hΔ, C₀, hC₀, hb⟩ := hgap
  obtain ⟨g, t, c, hg, A, D, hD, hne⟩ := weyl_witness m hm
  have happ : TubeVacuumApproximation m hm D (1 + ‖c‖) := by
    rw [hD]
    exact tubeApprox_of_density m hm _ t c (hd g hg)
  have hbounded : BoundedCovarianceEstimate m hm Δ C₀ :=
    fun O V _ _ a b hl d hdp hs => hb O V a b hl d hdp hs
  exact no_bounded_estimate_of_tube_approximation m hm A D hne (1 + ‖c‖) (by positivity) happ
    Δ C₀ hΔ hC₀.le hbounded

#print axioms tubeApprox_of_density
#print axioms weyl_witness
#print axioms not_hasMassGap_of_realTubeDensity
end PhysProof.Lens1
