import PhysProof.Physics.QFT.FreeField.FreeScalarCPTWitness
import PhysProof.Physics.QFT.HKClustering.WightmanFreeRealization
import PhysProof.Physics.QFT.FreeField.FreeScalarTranslationSpectrum
import PhysProof.Analysis.SpectralTheory.BoundedBorelIntegration
import PhysProof.Util.AssertPureKernel

/-!
# The CPT conclusion for the repo's own free scalar Wightman theory

`cpt_theorem` (`Axioms/CPTTheorem.lean`) is stated in conditional form: it takes a `CPTOperator`
with vacuum invariance, domain preservation and translation intertwining as hypotheses and returns
them. This module discharges those hypotheses on `freeScalarField m hm`, the repo's `WightmanTheory`
for the free massive scalar, with the constructed mass-shell Fock antiunitary
`FreeScalarCPT.operator`. The bridge is `WightmanTie.freeWightman_rep_eq`: the theory's
`poincareRep` is the explicit second-quantized family `FockAntiunitary.poincare`, which the witness
module reverses. So `cpt_theorem`, `cpt_implies_equal_masses` and `cpt_preserves_mass_gap` fire on a
nontrivial model, with closure `[propext, Classical.choice, Quot.sound]`.

Proved here:

* `cpt_conclusion_freeScalarField`: the exact conclusion type of `cpt_theorem` at
  `qft := freeScalarField m hm`, obtained by applying `cpt_theorem` to the concrete operator.
* `cpt_translation_intertwining_freeScalarField`: the conclusion of `cpt_implies_equal_masses` at
  this theory. It is named for what its type states, a translation intertwining; no mass equality
  is proved (see the last bullet below).
* `cpt_theorem_hypotheses_satisfiable_freeScalarField`: the concrete operator meets all three
  hypotheses (the third is also the `h_intertwine` of `cpt_implies_equal_masses`) on a theory that
  is nontrivial (`isNontrivial`), has mass gap `2πm`, and whose translations move a vector of the
  common domain.
* `cpt_poincare`: the reversal law `Θ U(a, A) = U(-a, A) Θ` on all of `H`, for the full cover; this
  is stronger than the domain-restricted translation law that `cpt_theorem` states.
* `cpt_field`: `Θ φ(f) = φ(f ∘ (-·)) Θ` for the theory's own `fieldMap` on real test functions.
* `cpt_window_freeScalarField`: `cpt_preserves_mass_gap` at `Δ = 2πm` with a NONZERO window vector
  of the common domain, for every `ε > 0`. The vector comes from sharpness of the gap
  (`window_proj_ne_zero`), not from an explicit wave packet.

Normalization: the gap is `2πm`, not `m`. In the repo's convention the time translation acts on the
one-particle space with frequency `2πω(p)`, `ω(p) = √(m² + |p|²)` (`massShellCoordinateFrequency`
carries the factor `2π`), so the spectrum of `P₀` above the vacuum starts at `2πm`. The parameter
`m` is therefore not the gap of `P₀`: `hasMassGap Δ` holds exactly for `0 < Δ ≤ 2πm`
(`WightmanTie.freeWightman_hasMassGap_iff`), and `Δ = m` lies strictly inside the gap.

Controls: `naive_intertwine_false` (the same operator does NOT commute with translations; the sign
flip is load-bearing), `window_at_mass_parameter_zero` (at `Δ = m` with `m + ε < 2πm` the window
projection is zero, so the only window vector is `0`; that instance would be vacuous).

Not proved here, and not changed by this module:

* The CPT theorem for a general Wightman theory. The witness is the mass-shell complex conjugation
  lifted to Fock space, built for this one model; it is not produced by Jost's analytic
  continuation or by reconstruction. `cpt_theorem_unconditional`,
  `cpt_implies_equal_masses_unconditional` and `jost_cpt_theorem` stay axiom-backed
  (`wightman_forward_tube_analyticity_axiom`, `wightman_reconstruction_antiunitary_axiom`); no
  reclassification follows.
* `WightmanReconstructionAntiunitaryProperty` for this theory is deliberately not targeted: its
  Jost conjunct would go through the degenerate forward-tube witness
  (`WightmanForwardTubeProperty` scope note, s919), and proving it would certify nothing.
* No mass or `M²` equality is stated; `cpt_implies_equal_masses` concludes an intertwining only.
  The window theorem concerns the energy marginal `P₀`, not the mass operator.
-/

noncomputable section

namespace PhysProof.FreeScalarCPTWightman

open BoseFockSpace

variable (m : ℝ) (hm : 0 < m)

/-! ## The representation and the witness -/

/-- The theory's representation is the explicit Fock family that the witness reverses. -/
theorem poincareRep_eq (g : PoincareCover) :
    (freeScalarField m hm).poincareRep g = FockAntiunitary.poincare m hm g :=
  WightmanTie.freeWightman_rep_eq m hm g

theorem poincareRep_apply (g : PoincareCover) (x : ScalarFockSpace m hm) :
    (freeScalarField m hm).poincareRep g x = FockAntiunitary.poincare m hm g x :=
  congrArg (fun T => T x) (poincareRep_eq m hm g)

/-- Hypothesis 1 of `cpt_theorem`: the witness fixes the theory's vacuum. -/
theorem cpt_vacuum :
    (FreeScalarCPT.operator m hm).toFun (freeScalarField m hm).vacuum =
      (freeScalarField m hm).vacuum :=
  FreeScalarCPT.vacuum_fixed m hm

/-- Hypothesis 2 of `cpt_theorem`: the witness maps the theory's common domain (the
finite-particle subspace) into itself. -/
theorem cpt_domain :
    ∀ (v : ScalarFockSpace m hm), v ∈ (freeScalarField m hm).commonDomain →
      (FreeScalarCPT.operator m hm).toFun v ∈ (freeScalarField m hm).commonDomain :=
  fun v hv => (FreeScalarCPT.domain_iff m hm v).mpr hv

/-- **The reversal law for the theory's own representation, on all of `H`.** The translation part
is reversed and the `SL(2,ℂ)` part is kept. -/
theorem cpt_poincare (g : PoincareCover) (v : ScalarFockSpace m hm) :
    (FreeScalarCPT.operator m hm).toFun ((freeScalarField m hm).poincareRep g v) =
      (freeScalarField m hm).poincareRep (-g.1, g.2) ((FreeScalarCPT.operator m hm).toFun v) :=
  (congrArg (FreeScalarCPT.operator m hm).toFun (poincareRep_apply m hm g v)).trans
    ((FreeScalarCPT.poincare_reversal m hm g v).trans
      (poincareRep_apply m hm (-g.1, g.2) _).symm)

/-- Hypothesis 3 of `cpt_theorem`, and the `h_intertwine` of `cpt_implies_equal_masses`. The
domain premise is not used: `cpt_poincare` holds on all of `H`. -/
theorem cpt_intertwine :
    ∀ (a : MinkowskiSpace) (v : ScalarFockSpace m hm), v ∈ (freeScalarField m hm).commonDomain →
      (FreeScalarCPT.operator m hm).toFun ((freeScalarField m hm).poincareRep (a, 1) v) =
      (freeScalarField m hm).poincareRep ((-a : MinkowskiSpace), 1)
        ((FreeScalarCPT.operator m hm).toFun v) :=
  fun a v _ => cpt_poincare m hm (a, 1) v

/-- **The field law on the theory's own `fieldMap`.** For a real test function `f`,
`Θ φ(f) x = φ(f ∘ (-·)) (Θ x)` on the common domain. `cpt_theorem` does not state a field law;
this is the scalar case of Streater–Wightman's `Θ φ(f) Θ⁻¹ = φ(f_CPT)` with `f` real. -/
theorem cpt_field (f : SchwartzSpace4) (x : (freeScalarField m hm).commonDomain) :
    (FreeScalarCPT.operator m hm).toFun
        ((freeScalarField m hm).fieldMap () f x : ScalarFockSpace m hm) =
      ((freeScalarField m hm).fieldMap () (PauliJordan.reflect f)
        ⟨(FreeScalarCPT.operator m hm).toFun x, cpt_domain m hm x x.2⟩ : ScalarFockSpace m hm) :=
  FreeScalarCPT.field_reflection m hm f x.2

/-! ## `cpt_theorem` and `cpt_implies_equal_masses` on the free theory -/

/-- **The CPT conclusion for the actual `freeScalarField`.** This is the conclusion type of
`cpt_theorem` at `qft := freeScalarField m hm`, obtained by applying `cpt_theorem` to the
constructed operator and the three hypotheses proved above. No hypothesis is carried. -/
theorem cpt_conclusion_freeScalarField :
    ∃ (Θ : CPTOperator (ScalarFockSpace m hm)),
      Θ.toFun (freeScalarField m hm).vacuum = (freeScalarField m hm).vacuum ∧
      (∀ (v : ScalarFockSpace m hm), v ∈ (freeScalarField m hm).commonDomain →
        Θ.toFun v ∈ (freeScalarField m hm).commonDomain) ∧
      (∀ (a : MinkowskiSpace) (v : ScalarFockSpace m hm),
        v ∈ (freeScalarField m hm).commonDomain →
        Θ.toFun ((freeScalarField m hm).poincareRep (a, 1) v) =
        (freeScalarField m hm).poincareRep ((-a : MinkowskiSpace), 1) (Θ.toFun v)) :=
  cpt_theorem (freeScalarField m hm) (FreeScalarCPT.operator m hm)
    (cpt_vacuum m hm) (cpt_domain m hm) (cpt_intertwine m hm)

/-- The declared type is literally `cpt_theorem`'s conclusion at this theory and operator. -/
example : type_of% (cpt_conclusion_freeScalarField m hm) =
    type_of% (cpt_theorem (freeScalarField m hm) (FreeScalarCPT.operator m hm)
      (cpt_vacuum m hm) (cpt_domain m hm) (cpt_intertwine m hm)) := rfl

/-- The conclusion of `cpt_implies_equal_masses` for the actual theory, obtained by applying it to
the constructed operator. The name states what the type says: a translation intertwining. Despite
the upstream name, no mass or `M²` equality is stated or proved. -/
theorem cpt_translation_intertwining_freeScalarField :
    ∃ (Θ : CPTOperator (ScalarFockSpace m hm)),
      ∀ (a : MinkowskiSpace) (v : ScalarFockSpace m hm),
        v ∈ (freeScalarField m hm).commonDomain →
        Θ.toFun ((freeScalarField m hm).poincareRep (a, 1) v) =
        (freeScalarField m hm).poincareRep ((-a : MinkowskiSpace), 1) (Θ.toFun v) :=
  cpt_implies_equal_masses (freeScalarField m hm) (FreeScalarCPT.operator m hm)
    (cpt_intertwine m hm)

/-- Translations of the explicit family compose additively. This is the same `PoincareCover`
multiplication argument as `FreeScalarFutureTubeCorrelation.translation_add` (stated there in CLM
form through `poincare_translation`); that module is not imported here, so the step is repeated on
the bare family `FockAntiunitary.poincare`. -/
theorem poincare_translation_comp (x y : MinkowskiSpace) (Ψ : ScalarFockSpace m hm) :
    FockAntiunitary.poincare m hm (x, 1) (FockAntiunitary.poincare m hm (y, 1) Ψ) =
      FockAntiunitary.poincare m hm (x + y, 1) Ψ := by
  have he : (⟨x, (1 : SL2C)⟩ * ⟨y, 1⟩ : PoincareCover) = (x + y, 1) := by
    change (⟨x + lorentzAction (sl2c_to_lorentz 1) y, (1 : SL2C) * 1⟩ : PoincareCover) = _
    simp [lorentzAction, map_one, RestrictedLorentzGroup.one_val, Matrix.one_mulVec]
  have h := FockAntiunitary.poincare_mul m hm (x, 1) (y, 1)
  rw [he] at h
  rw [h]
  rfl

/-- **Satisfiability on a nontrivial model.** The constructed operator meets the three hypotheses
of `cpt_theorem` (the third is the `h_intertwine` of `cpt_implies_equal_masses`) on a theory with a
field that is not a multiple of the vacuum, with mass gap `2πm`, and whose time translation moves
a nonzero vector of the common domain. So the conditional-form theorems are not vacuous here. -/
theorem cpt_theorem_hypotheses_satisfiable_freeScalarField :
    (freeScalarField m hm).isNontrivial ∧
    (freeScalarField m hm).hasMassGap (2 * Real.pi * m) ∧
    (∃ (a : MinkowskiSpace) (v : ScalarFockSpace m hm),
      v ≠ 0 ∧ v ∈ (freeScalarField m hm).commonDomain ∧
        (freeScalarField m hm).poincareRep (a, 1) v ≠ v) ∧
    (FreeScalarCPT.operator m hm).toFun (freeScalarField m hm).vacuum =
      (freeScalarField m hm).vacuum ∧
    (∀ (v : ScalarFockSpace m hm), v ∈ (freeScalarField m hm).commonDomain →
      (FreeScalarCPT.operator m hm).toFun v ∈ (freeScalarField m hm).commonDomain) ∧
    (∀ (a : MinkowskiSpace) (v : ScalarFockSpace m hm),
      v ∈ (freeScalarField m hm).commonDomain →
      (FreeScalarCPT.operator m hm).toFun ((freeScalarField m hm).poincareRep (a, 1) v) =
      (freeScalarField m hm).poincareRep ((-a : MinkowskiSpace), 1)
        ((FreeScalarCPT.operator m hm).toFun v)) := by
  obtain ⟨_, Ψ, hΨ0, hΨD, hmove, _⟩ := FreeScalarTranslationSpectrum.temporal_motion_control m hm
  refine ⟨WightmanTie.freeWightman_isNontrivial m hm, WightmanTie.freeWightman_hasMassGap m hm,
    ⟨Pi.single 0 (1 / (2 * m)), Ψ, hΨ0, hΨD, ?_⟩, cpt_vacuum m hm, cpt_domain m hm,
    cpt_intertwine m hm⟩
  exact fun h => hmove ((poincareRep_apply m hm _ Ψ).symm.trans h)

/-! ## Negative control: the reversal is load-bearing -/

/-- **The naive law fails.** The same operator does not commute with translations on the common
domain: `Θ U(a) = U(a) Θ` together with the true `Θ U(a) = U(-a) Θ` would make `U(2a)` fix
`Θ v`, and the time translation by `1/(2m)` moves an actual finite-particle vector. -/
theorem naive_intertwine_false :
    ¬ ∀ (a : MinkowskiSpace) (v : ScalarFockSpace m hm),
      v ∈ (freeScalarField m hm).commonDomain →
      (FreeScalarCPT.operator m hm).toFun ((freeScalarField m hm).poincareRep (a, 1) v) =
      (freeScalarField m hm).poincareRep (a, 1) ((FreeScalarCPT.operator m hm).toFun v) := by
  intro hnaive
  obtain ⟨_, Ψ, _, hΨD, hmove, _⟩ := FreeScalarTranslationSpectrum.temporal_motion_control m hm
  set Θ := FreeScalarCPT.operator m hm with hΘ
  set a : MinkowskiSpace := Pi.single 0 (1 / (2 * m) / 2) with ha
  have hvD : Θ.toFun Ψ ∈ (freeScalarField m hm).commonDomain := cpt_domain m hm Ψ hΨD
  have hn := hnaive a (Θ.toFun Ψ) hvD
  rw [cpt_intertwine m hm a _ hvD, Θ.involution Ψ] at hn
  have hn' : FockAntiunitary.poincare m hm (-a, 1) Ψ = FockAntiunitary.poincare m hm (a, 1) Ψ :=
    (poincareRep_apply m hm _ Ψ).symm.trans (hn.trans (poincareRep_apply m hm _ Ψ))
  have h2 := congrArg (FockAntiunitary.poincare m hm (a, 1)) hn'
  rw [poincare_translation_comp, poincare_translation_comp, add_neg_cancel] at h2
  have hz : FockAntiunitary.poincare m hm ((0 : MinkowskiSpace), (1 : SL2C)) Ψ = Ψ :=
    congrArg (fun T => T Ψ) (FockAntiunitary.poincare_one m hm)
  have haa : a + a = Pi.single 0 (1 / (2 * m)) := by
    rw [ha, ← Pi.single_add, add_halves]
  rw [hz, haa] at h2
  exact hmove h2.symm

/-! ## `cpt_preserves_mass_gap` at `Δ = 2πm`, with a nonzero window vector -/

/-- The theory's energy PVM is the explicit marginal of the joint momentum PVM. -/
theorem pvm_eq :
    (freeScalarField m hm).spectralMeasureH.pvm = FredenhagenFreeNet.energyPVM m hm :=
  WightmanTie.freeWightman_pvm_eq m hm

theorem pvm_hasGap :
    (freeScalarField m hm).spectralMeasureH.pvm.HasGap (2 * Real.pi * m) :=
  WightmanTie.freeWightman_hasMassGap m hm

/-- Two disjoint null sets have null union (from `proj_pair_add`). -/
theorem proj_union_zero {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H] (E : BorelPVM H) {S T : Set ℝ}
    (hS : MeasurableSet S) (hT : MeasurableSet T) (hST : Disjoint S T)
    (h0S : E.proj S hS = OrthogonalProjection.zero)
    (h0T : E.proj T hT = OrthogonalProjection.zero) :
    E.proj (S ∪ T) (hS.union hT) = OrthogonalProjection.zero := by
  apply DirectSumBorelPVM.projection_ext
  ext x
  rw [E.proj_pair_add hS hT hST x, h0S, h0T]
  simp [OrthogonalProjection.zero]

/-- **No upper gap at `2πm`.** Every window `[2πm, 2πm + ε]` has a nonzero spectral projection:
otherwise `HasGap (2πm + ε)` would hold, which `freeWightman_hasMassGap_iff` excludes. -/
theorem window_proj_ne_zero {ε : ℝ} (hε : 0 < ε) :
    (freeScalarField m hm).spectralMeasureH.pvm.proj
      (Set.Icc (2 * Real.pi * m) (2 * Real.pi * m + ε)) measurableSet_Icc ≠
      OrthogonalProjection.zero := by
  intro hW
  set E := (freeScalarField m hm).spectralMeasureH.pvm with hE
  set M := 2 * Real.pi * m with hMdef
  have hM : 0 < M := by positivity
  obtain ⟨_, hlow, hhigh⟩ := pvm_hasGap m hm
  have hgap' : E.HasGap (M + ε) := by
    refine ⟨by linarith, ?_, ?_⟩
    · intro S hS hsub
      have hA : E.proj (S ∩ Set.Iio M) (hS.inter measurableSet_Iio) =
          OrthogonalProjection.zero :=
        hlow _ _ (fun x hx => ⟨(hsub hx.1).1, hx.2⟩)
      have hB : E.proj (S ∩ Set.Ici M) (hS.inter measurableSet_Ici) =
          OrthogonalProjection.zero :=
        BorelPVM.proj_subset_zero E _ measurableSet_Icc
          (fun x hx => ⟨hx.2, (hsub hx.1).2.le⟩) hW
      have hdisj : Disjoint (S ∩ Set.Iio M) (S ∩ Set.Ici M) :=
        Set.disjoint_left.mpr (fun x hx hx' =>
          (not_le.mpr (Set.mem_Iio.mp hx.2)) (Set.mem_Ici.mp hx'.2))
      have hU := proj_union_zero E _ _ hdisj hA hB
      have hSU : S ∩ Set.Iio M ∪ S ∩ Set.Ici M = S := by
        rw [← Set.inter_union_distrib_left, Set.Iio_union_Ici, Set.inter_univ]
      rwa [E.proj_congr hSU _ hS] at hU
    · intro hzero
      apply hhigh
      have hIoi : E.proj (Set.Ioi (M + ε)) measurableSet_Ioi = OrthogonalProjection.zero :=
        BorelPVM.proj_subset_zero E _ measurableSet_Ici Set.Ioi_subset_Ici_self hzero
      have hdisj : Disjoint (Set.Icc M (M + ε)) (Set.Ioi (M + ε)) :=
        Set.disjoint_left.mpr (fun x hx hx' => (not_lt.mpr hx.2) hx')
      have hU := proj_union_zero E _ _ hdisj hW hIoi
      rwa [E.proj_congr (Set.Icc_union_Ioi_eq_Ici (by linarith)) _ measurableSet_Ici] at hU
  have := (WightmanTie.freeWightman_hasMassGap_iff m hm).mp hgap'
  linarith [this.2]

/-- The energy projections act sector by sector, so they keep the finite-particle domain. -/
theorem energyPVM_mem_domain (S : Set ℝ) (hS : MeasurableSet S)
    {w : ScalarFockSpace m hm} (hw : w ∈ scalarFPDomain m hm) :
    ((FredenhagenFreeNet.energyPVM m hm).proj S hS).toClm w ∈ scalarFPDomain m hm := by
  obtain ⟨N, hN⟩ := hw
  refine ⟨N, fun n hn => ?_⟩
  change (((ScalarJointSpectralConstruction.sectorPVM m n).marginalPVMB 0).proj S hS).toClm
    (w.1 n) = 0
  rw [hN n hn]
  exact map_zero _

/-- **A nonzero window vector in the common domain.** For every `ε > 0` some nonzero
finite-particle vector is fixed by `E([2πm, 2πm + ε])`. -/
theorem window_vector_exists {ε : ℝ} (hε : 0 < ε) :
    ∃ v : ScalarFockSpace m hm, v ≠ 0 ∧ v ∈ (freeScalarField m hm).commonDomain ∧
      ((freeScalarField m hm).spectralMeasureH.pvm.proj
        (Set.Icc (2 * Real.pi * m) (2 * Real.pi * m + ε)) measurableSet_Icc).toClm v = v := by
  have hne := window_proj_ne_zero m hm hε
  rw [pvm_eq] at hne ⊢
  set P := (FredenhagenFreeNet.energyPVM m hm).proj
    (Set.Icc (2 * Real.pi * m) (2 * Real.pi * m + ε)) measurableSet_Icc with hP
  have hex : ∃ w ∈ scalarFPDomain m hm, P.toClm w ≠ 0 := by
    by_contra hcon
    push Not at hcon
    apply hne
    apply DirectSumBorelPVM.projection_ext
    have hfun : (P.toClm : ScalarFockSpace m hm → ScalarFockSpace m hm) = fun _ => 0 :=
      Continuous.ext_on (BoseFockSpace.finiteParticle_dense (OneParticleSpace m hm))
        P.toClm.continuous continuous_const (fun w hw => hcon w hw)
    ext w
    exact congrFun hfun w
  obtain ⟨w, hw, hPw⟩ := hex
  exact ⟨P.toClm w, hPw, energyPVM_mem_domain m hm _ _ hw, P.apply_apply w⟩

/-- **`cpt_preserves_mass_gap` on the free theory at `Δ = 2πm`, non-vacuously.** For every
`ε > 0` there is a nonzero window vector of the common domain, and the constructed operator maps it
into the domain, isometrically, and back into the window `[2πm, 2πm + ε]` of `P₀`. -/
theorem cpt_window_freeScalarField {ε : ℝ} (hε : 0 < ε) :
    ∃ v : ScalarFockSpace m hm, v ≠ 0 ∧ v ∈ (freeScalarField m hm).commonDomain ∧
      ((freeScalarField m hm).spectralMeasureH.pvm.proj
        (Set.Icc (2 * Real.pi * m) (2 * Real.pi * m + ε)) measurableSet_Icc).toClm v = v ∧
      (FreeScalarCPT.operator m hm).toFun v ∈ (freeScalarField m hm).commonDomain ∧
      ‖(FreeScalarCPT.operator m hm).toFun v‖ = ‖v‖ ∧
      ((freeScalarField m hm).spectralMeasureH.pvm.proj
        (Set.Icc (2 * Real.pi * m) (2 * Real.pi * m + ε)) measurableSet_Icc).toClm
          ((FreeScalarCPT.operator m hm).toFun v) = (FreeScalarCPT.operator m hm).toFun v := by
  obtain ⟨v, hv0, hvD, hvs⟩ := window_vector_exists m hm hε
  exact ⟨v, hv0, hvD, hvs, cpt_preserves_mass_gap (freeScalarField m hm) (2 * Real.pi * m)
    (pvm_hasGap m hm) (FreeScalarCPT.operator m hm) (cpt_intertwine m hm) (cpt_domain m hm)
    ε hε v hvD hvs⟩

/-! ## Negative control: `Δ = m` gives an empty window -/

/-- The premise `_hgap` of `cpt_preserves_mass_gap` also holds at `Δ = m`, since `m ≤ 2πm`. -/
theorem hasMassGap_mass_parameter : (freeScalarField m hm).hasMassGap m :=
  (WightmanTie.freeWightman_hasMassGap_iff m hm).mpr ⟨hm, by nlinarith [Real.pi_gt_three]⟩

/-- **At `Δ = m` the window is empty.** `hasMassGap m` holds (`hasMassGap_mass_parameter`), but
for `m + ε < 2πm` the window `[m, m + ε]` lies in the spectral gap, so its projection is zero. -/
theorem window_at_mass_parameter_empty {ε : ℝ} (hsmall : m + ε < 2 * Real.pi * m) :
    (freeScalarField m hm).spectralMeasureH.pvm.proj (Set.Icc m (m + ε)) measurableSet_Icc =
      OrthogonalProjection.zero :=
  (pvm_hasGap m hm).2.1 _ _ (fun _ hx => ⟨lt_of_lt_of_le hm hx.1, lt_of_le_of_lt hx.2 hsmall⟩)

/-- So the `Δ = m` instance of `cpt_preserves_mass_gap` applies only to `v = 0`. -/
theorem window_at_mass_parameter_zero {ε : ℝ} (hsmall : m + ε < 2 * Real.pi * m)
    (v : ScalarFockSpace m hm)
    (hv : ((freeScalarField m hm).spectralMeasureH.pvm.proj (Set.Icc m (m + ε))
      measurableSet_Icc).toClm v = v) : v = 0 := by
  rw [window_at_mass_parameter_empty m hm hsmall] at hv
  exact hv.symm

/-! ## Concrete instances -/

example : ∃ (Θ : CPTOperator (ScalarFockSpace 1 one_pos)),
    Θ.toFun (freeScalarField 1 one_pos).vacuum = (freeScalarField 1 one_pos).vacuum ∧
    (∀ (v : ScalarFockSpace 1 one_pos), v ∈ (freeScalarField 1 one_pos).commonDomain →
      Θ.toFun v ∈ (freeScalarField 1 one_pos).commonDomain) ∧
    (∀ (a : MinkowskiSpace) (v : ScalarFockSpace 1 one_pos),
      v ∈ (freeScalarField 1 one_pos).commonDomain →
      Θ.toFun ((freeScalarField 1 one_pos).poincareRep (a, 1) v) =
      (freeScalarField 1 one_pos).poincareRep ((-a : MinkowskiSpace), 1) (Θ.toFun v)) :=
  cpt_conclusion_freeScalarField 1 one_pos

/-- At `m = 1`, `ε = 1`: a nonzero window vector in `[2π, 2π + 1]`, carried into it by `Θ`. -/
example : ∃ v : ScalarFockSpace 1 one_pos, v ≠ 0 ∧
    ((freeScalarField 1 one_pos).spectralMeasureH.pvm.proj
      (Set.Icc (2 * Real.pi * 1) (2 * Real.pi * 1 + 1)) measurableSet_Icc).toClm
        ((FreeScalarCPT.operator 1 one_pos).toFun v) =
      (FreeScalarCPT.operator 1 one_pos).toFun v := by
  obtain ⟨v, hv0, _, _, _, _, hw⟩ := cpt_window_freeScalarField 1 one_pos one_pos
  exact ⟨v, hv0, hw⟩

/-- At `m = 1`, `ε = 1`: `1 + 1 < 2π`, so the `Δ = 1` window is empty. -/
example : (freeScalarField 1 one_pos).spectralMeasureH.pvm.proj (Set.Icc 1 (1 + 1))
    measurableSet_Icc = OrthogonalProjection.zero :=
  window_at_mass_parameter_empty 1 one_pos (by nlinarith [Real.pi_gt_three])

#check @cpt_conclusion_freeScalarField
#check @cpt_theorem_hypotheses_satisfiable_freeScalarField
#check @cpt_translation_intertwining_freeScalarField
#check @cpt_window_freeScalarField
#check @naive_intertwine_false

assert_pure_kernel poincareRep_eq
assert_pure_kernel poincareRep_apply
assert_pure_kernel cpt_vacuum
assert_pure_kernel cpt_domain
assert_pure_kernel cpt_poincare
assert_pure_kernel cpt_intertwine
assert_pure_kernel cpt_field
assert_pure_kernel cpt_conclusion_freeScalarField
assert_pure_kernel cpt_translation_intertwining_freeScalarField
assert_pure_kernel poincare_translation_comp
assert_pure_kernel cpt_theorem_hypotheses_satisfiable_freeScalarField
assert_pure_kernel naive_intertwine_false
assert_pure_kernel pvm_eq
assert_pure_kernel pvm_hasGap
assert_pure_kernel proj_union_zero
assert_pure_kernel window_proj_ne_zero
assert_pure_kernel energyPVM_mem_domain
assert_pure_kernel window_vector_exists
assert_pure_kernel cpt_window_freeScalarField
assert_pure_kernel hasMassGap_mass_parameter
assert_pure_kernel window_at_mass_parameter_empty
assert_pure_kernel window_at_mass_parameter_zero

#print axioms cpt_conclusion_freeScalarField
#print axioms cpt_theorem_hypotheses_satisfiable_freeScalarField
#print axioms cpt_translation_intertwining_freeScalarField
#print axioms cpt_poincare
#print axioms cpt_field
#print axioms naive_intertwine_false
#print axioms cpt_window_freeScalarField
#print axioms window_at_mass_parameter_zero

end PhysProof.FreeScalarCPTWightman
