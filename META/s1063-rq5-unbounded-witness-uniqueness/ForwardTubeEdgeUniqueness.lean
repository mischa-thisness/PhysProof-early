import META.«s1063-rq5-unbounded-witness-uniqueness».upstream.ForwardTubeTieFreeField
import PhysProof.Physics.QFT.FreeField.FreeScalarLocalityDomainExtension
import PhysProof.Util.AssertPureKernel

/-!
# The forward-tube tie pins its witness with no growth bound (RQ-5 evidence)

**Status: META evidence, not in the build.** This file lives in
`META/s1063-rq5-unbounded-witness-uniqueness/`. It changes no in-tree statement, retires no
axiom and relabels nothing. It informs the open owner decision
`s919-degenerate-restatement-queue`, item RQ-5
(`META/s919-scope/repair/degenerate-relabel/FOLLOWUPS.md` §5), without deciding it.

**What it builds on.** The candidate `ForwardTubeTieCandidate` and its witness predicate
`TieWitness` are a worker's proposal for RQ-5 from session 1062, not the owner's RQ-5 text.
They are imported unchanged from `upstream/ForwardTubeTieFreeField.lean`, a byte-for-byte copy
of the merged `META/s1062-rq5-forward-tube-tie/ForwardTubeTieFreeField.lean` (sha256
`448468b6…cc879a6`; the copy lets the single-file checker compile it into this worktree's
overlay). A `TieWitness qft α β f g F` is an `F : ℂ⁴ → ℂ` that is analytic on the tube
`cptTube = {ζ | 0 < Im ζ₀ ∧ lorentzInner (Im ζ) (Im ζ) < 0}`, continuous on `closure cptTube`,
and equal at every real point `x` to the connected smeared two-point function
`⟨φ_α(f)Ω, U(x,1) φ_β(g)Ω⟩ - ⟨φ_α(f)Ω, Ω⟩⟨Ω, φ_β(g)Ω⟩`.

**What session 1062 left open.** Its README (lines 89-92) recorded that two witnesses were
shown to agree inside the tube only under a norm bound (`TieWitness.eqOn_of_bounded`, by
Phragmén–Lindelöf), so the zero-field theory's witnesses were shown to vanish only on `ℝ⁴`.
That limitation was not a gap in the tree. `FreeScalarLocalityDomainExtension.
eqOn_closedFutureTube_of_real` (in the tree since `d0b9d7d88`, 2026-10-26, and root-imported
since `873f94ee9`, 2026-11-01) already proves closed-tube uniqueness from real boundary values
with no bound. On each complex line through a tube point
it glues the difference of the two functions to `0` across the real axis
(`RealCenteredBallGluing.upper_boundary_unique`, which rests on the Morera-type gluing
`RealAxisGluing.analyticOnNhd_glue`) and applies the identity theorem. This file transports
that theorem to the candidate's tube.

## Proved here (all sorry-free, closure `[propext, Classical.choice, Quot.sound]`)

* `cptTube_eq_futureTube`: `cptTube = FreeScalarFutureTubeCorrelation.futureTube`, the tube
  `{z | ‖Im z⃗‖ < Im z₀}` with the Euclidean spatial norm. `closure_cptTube_eq`:
  `closure cptTube = closedFutureTube`.
* `eqOn_closure_of_real_of_differentiableOn` and `eqOn_closure_of_real_unbounded`: two
  functions that are complex differentiable (respectively analytic) on `cptTube`, continuous
  on `closure cptTube`, and equal at every real point, are equal on `closure cptTube`. There is
  no norm or growth hypothesis.
* `TieWitness.eqOn_unbounded`: any two witnesses for the same `(qft, α, β, f, g)` agree on the
  closed tube, for every `WightmanTheory`. This drops both bound hypotheses of
  `TieWitness.eqOn_of_bounded`.
* `zeroField_witness_zero`: every witness for the zero-field theory vanishes on the whole closed
  tube (session 1062 had this on `ℝ⁴` for all witnesses, and inside the tube only for bounded
  ones). `zeroField_witness_ne_s919_value`: so no zero-field witness takes the s919 value
  `‖Ω‖² = 1` at any point of the closed tube.
* `free_witness_eq_correlation`: on the free massive scalar, every witness equals
  `FreeScalarFutureTubeCorrelation.correlation m hm (φ(f)Ω) (φ(g)Ω)` on the closed tube.
  `free_witness_norm_le`: hence every free-field witness obeys the bound
  `‖F z‖ ≤ ‖φ(f)Ω‖ ‖φ(g)Ω‖` of `ForwardTubeTieBounded`, without assuming it.
  `freeScalarField_tie_unique`: the free tie has a witness, and every witness agrees with it on
  the closed tube.
* `eqOn_closure_of_real_off_point`: agreement at every real point except one already suffices,
  because continuity on the closure fills in the missing point.

## Controls

* `negative_energy_wave_unique`, `negative_energy_no_bounded_continuation`: the
  negative-energy wave `exp(-i z₀)` is nonzero everywhere, and every function that is analytic
  on the tube, continuous on the closure and equal to `exp(-i x₀)` at real points equals it on
  the closed tube. It is unbounded on the tube, so no function analytic on the tube and
  continuous and bounded on the closure has boundary values `exp(-i x₀)`. Uniqueness pins `F`;
  it does not make `F` bounded and does not encode the sign of the energy. The bound of
  `ForwardTubeTieBounded` separates the two signs on this example:
  `positive_energy_wave_bounded` shows that `exp(i z₀)` continues `exp(i x₀)` with `‖·‖ ≤ 1` on
  the closed tube.
* `unbounded_uniqueness_needs_closure_continuity`: if continuity is asked only on the open
  tube, uniqueness is false (the constant `1` and the function that is `1` on `ℝ⁴`, `0` on the
  tube). This is the uniqueness form of session 1062's `tie_without_closure_degenerate`.
  `controls/MutantDropClosure.lean` (must fail) leaves exactly the dropped clause unsolved.
* `one_point_defect_control`: for a function analytic on the tube and continuous on the
  closure, changing its value at one real point keeps analyticity on the tube but destroys
  continuity on the closure, and the changed function is not equal to the original on the
  closed tube. `controls/MutantOnePointDefect.lean` (must
  fail) claims the changed zero-field function is `0` on the closed tube and leaves the false
  goals `ContinuousOn … (closure cptTube)` and `0 = 1` unsolved.

## Not proved here

* The candidate for a general `WightmanTheory` (existence of a witness). That still needs the
  joint-calculus identity `U(x,1) = ∫ exp(i q·x) dE(q)`, which the tree lacks; see the session
  1062 README. Uniqueness here is unconditional, existence is proved only for the free field and
  the zero-field theory.
* Boundedness of witnesses for a general theory. `TieWitness.eqOn_unbounded` says a witness is
  unique, not that it is bounded or carries the spectral condition (`negative_energy_*`).
* Nothing about `smearedWightmanFunction`, tempered distributions, n-point functions or the
  difference-variable form of the RQ-5 text. No change to `WightmanForwardTubeProperty`,
  `wightman_forward_tube_analyticity_axiom` or their consumers.
-/

noncomputable section
open Set Filter
open scoped Topology

namespace PhysProof.ForwardTubeTie

open ForwardConeLaplace (realPoint)

/-! ## The two tubes are one set -/

/-- **The CPT tube is the free-scalar future tube.** `0 < Im ζ₀` and
`lorentzInner (Im ζ) (Im ζ) < 0` hold together exactly when `‖Im ζ⃗‖ < Im ζ₀` for the Euclidean
norm of the spatial part, since `-lorentzInner y y = y₀² - ‖y⃗‖²`
(`FreeScalarMassiveJointSupport.lorentz_eq_time_spatial`). -/
theorem cptTube_eq_futureTube : cptTube = FreeScalarFutureTubeCorrelation.futureTube := by
  ext z
  have he := FreeScalarMassiveJointSupport.lorentz_eq_time_spatial (fun i => (z i).im)
  have hn := norm_nonneg (FreeScalarMassiveJointSupport.spatialPart (fun i => (z i).im))
  change (0 < (z 0).im ∧ lorentzInner (fun μ => (z μ).im) (fun μ => (z μ).im) < 0) ↔
    0 < (z 0).im - ‖FreeScalarMassiveJointSupport.spatialPart (fun i => (z i).im)‖
  constructor
  · rintro ⟨h0, h1⟩
    nlinarith
  · intro h
    refine ⟨by linarith, ?_⟩
    nlinarith

/-- **The closure of the CPT tube is the closed future tube** `{z | ‖Im z⃗‖ ≤ Im z₀}`. One
inclusion is session 1062's `closure_cptTube_subset`; the other is
`FreeScalarLocalityDomainExtension.closedFutureTube_subset_closure`. -/
theorem closure_cptTube_eq :
    closure cptTube = FreeScalarFutureTubeCorrelation.closedFutureTube := by
  refine Subset.antisymm closure_cptTube_subset ?_
  rw [cptTube_eq_futureTube]
  exact FreeScalarLocalityDomainExtension.closedFutureTube_subset_closure

/-! ## Uniqueness from real boundary values, with no bound -/

/-- **Closed-tube uniqueness from real boundary values, no growth bound (differentiable
form).** Two functions that are complex differentiable on `cptTube`, continuous on
`closure cptTube` and equal at every real point are equal on `closure cptTube`. This is
`FreeScalarLocalityDomainExtension.eqOn_closedFutureTube_of_real`, moved across
`cptTube_eq_futureTube` and `closure_cptTube_eq`; `realPoint x` and
`FreeScalarFutureTubeCorrelation.ofRealSpace x` are the same vector by definition. -/
theorem eqOn_closure_of_real_of_differentiableOn {F₁ F₂ : (Fin 4 → ℂ) → ℂ}
    (hd₁ : DifferentiableOn ℂ F₁ cptTube) (hd₂ : DifferentiableOn ℂ F₂ cptTube)
    (hc₁ : ContinuousOn F₁ (closure cptTube)) (hc₂ : ContinuousOn F₂ (closure cptTube))
    (hb : ∀ x : MinkowskiSpace, F₁ (realPoint x) = F₂ (realPoint x)) :
    EqOn F₁ F₂ (closure cptTube) := by
  rw [closure_cptTube_eq] at hc₁ hc₂ ⊢
  rw [cptTube_eq_futureTube] at hd₁ hd₂
  exact FreeScalarLocalityDomainExtension.eqOn_closedFutureTube_of_real hc₁ hc₂ hd₁ hd₂ hb

/-- **Closed-tube uniqueness from real boundary values, no growth bound.** Two functions
analytic on `cptTube`, continuous on `closure cptTube` and equal at every real point are equal
on `closure cptTube`. Compare session 1062's `eqOn_of_bounded`, which also asked for norm
bounds `M₁, M₂` on the closed tube. -/
theorem eqOn_closure_of_real_unbounded {F₁ F₂ : (Fin 4 → ℂ) → ℂ}
    (ha₁ : AnalyticOn ℂ F₁ cptTube) (ha₂ : AnalyticOn ℂ F₂ cptTube)
    (hc₁ : ContinuousOn F₁ (closure cptTube)) (hc₂ : ContinuousOn F₂ (closure cptTube))
    (hb : ∀ x : MinkowskiSpace, F₁ (realPoint x) = F₂ (realPoint x)) :
    EqOn F₁ F₂ (closure cptTube) :=
  eqOn_closure_of_real_of_differentiableOn ha₁.differentiableOn ha₂.differentiableOn hc₁ hc₂ hb

/-- Two functions continuous on the closed tube that agree at every real point except `x₀`
also agree at `x₀`: the real points other than `x₀` are dense in `ℝ⁴`, and real points lie in
the closed tube. -/
theorem eq_at_real_of_eq_off_point {F₁ F₂ : (Fin 4 → ℂ) → ℂ}
    (hc₁ : ContinuousOn F₁ (closure cptTube)) (hc₂ : ContinuousOn F₂ (closure cptTube))
    (x₀ : MinkowskiSpace) (hb : ∀ x : MinkowskiSpace, x ≠ x₀ → F₁ (realPoint x) = F₂ (realPoint x)) :
    F₁ (realPoint x₀) = F₂ (realPoint x₀) := by
  have h₁ : Continuous (F₁ ∘ realPoint) :=
    hc₁.comp_continuous ForwardConeLaplace.continuous_realPoint realPoint_mem_closure
  have h₂ : Continuous (F₂ ∘ realPoint) :=
    hc₂.comp_continuous ForwardConeLaplace.continuous_realPoint realPoint_mem_closure
  exact congrFun (Continuous.ext_on (dense_compl_singleton x₀) h₁ h₂ fun x hx => hb x hx) x₀

/-- **Uniqueness from boundary agreement off one point.** As
`eqOn_closure_of_real_unbounded`, with agreement required only at real points `x ≠ x₀`. -/
theorem eqOn_closure_of_real_off_point {F₁ F₂ : (Fin 4 → ℂ) → ℂ}
    (ha₁ : AnalyticOn ℂ F₁ cptTube) (ha₂ : AnalyticOn ℂ F₂ cptTube)
    (hc₁ : ContinuousOn F₁ (closure cptTube)) (hc₂ : ContinuousOn F₂ (closure cptTube))
    (x₀ : MinkowskiSpace) (hb : ∀ x : MinkowskiSpace, x ≠ x₀ → F₁ (realPoint x) = F₂ (realPoint x)) :
    EqOn F₁ F₂ (closure cptTube) := by
  refine eqOn_closure_of_real_unbounded ha₁ ha₂ hc₁ hc₂ fun x => ?_
  by_cases hx : x = x₀
  · subst hx
    exact eq_at_real_of_eq_off_point hc₁ hc₂ x hb
  · exact hb x hx

section General

variable {FI : Type*} [Fintype FI] [DecidableEq FI]
  {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- **Two witnesses for the same data agree on the closed tube, with no bound.** For every
`WightmanTheory qft`, field components `α, β` and Schwartz functions `f, g`, any two
`TieWitness qft α β f g` functions are equal on `closure cptTube`. This removes both bound
hypotheses of session 1062's `TieWitness.eqOn_of_bounded`. It is a uniqueness statement:
it does not assert that a witness exists for `qft`. -/
theorem TieWitness.eqOn_unbounded {qft : WightmanTheory FI H} {α β : FI}
    {f g : SchwartzSpace4} {F₁ F₂ : (Fin 4 → ℂ) → ℂ}
    (h₁ : TieWitness qft α β f g F₁) (h₂ : TieWitness qft α β f g F₂) :
    EqOn F₁ F₂ (closure cptTube) :=
  eqOn_closure_of_real_unbounded h₁.1 h₂.1 h₁.2.1 h₂.2.1
    (fun x => (h₁.2.2 x).trans (h₂.2.2 x).symm)

/-- **Zero field: every witness vanishes on the whole closed tube**, with no bound. Session
1062 proved this on `ℝ⁴` (`zeroField_witness_edge_zero`) and, for bounded witnesses, on the
closed tube (`zeroField_bounded_witness_zero`). -/
theorem zeroField_witness_zero (qft : WightmanTheory FI H) {α β : FI}
    {f g : SchwartzSpace4} {F : (Fin 4 → ℂ) → ℂ} (h : TieWitness (zeroField qft) α β f g F) :
    ∀ z ∈ closure cptTube, F z = 0 := by
  have h0 : TieWitness (zeroField qft) α β f g (fun _ => 0) :=
    ⟨analyticOn_const, continuousOn_const,
      fun x => (zeroField_connectedTwoPoint qft α β f g x).symm⟩
  exact fun z hz => h.eqOn_unbounded h0 hz

/-- No zero-field witness takes the s919 value `‖Ω‖² = 1` at any point of the closed tube
(the open tube included). Session 1062 had this only at real points
(`zeroField_s919_constant_fails`). -/
theorem zeroField_witness_ne_s919_value (qft : WightmanTheory FI H) {α β : FI}
    {f g : SchwartzSpace4} {F : (Fin 4 → ℂ) → ℂ} (h : TieWitness (zeroField qft) α β f g F) :
    ∀ z ∈ closure cptTube, F z ≠ (‖qft.vacuum‖ : ℂ) ^ 2 := by
  intro z hz
  rw [zeroField_witness_zero qft h z hz, qft.vacuum_norm]
  norm_num

end General

/-! ## Controls -/

/-- **Control: uniqueness does not encode the sign of the energy.** The negative-energy wave
`exp(-i z₀)` is nonzero at every point, and every function analytic on the tube, continuous on
its closure and equal to `exp(-i x₀)` at real points equals it on the closed tube. Session
1062's `negative_energy_wave_control` shows this function is unbounded on the tube. -/
theorem negative_energy_wave_unique :
    (∀ z : Fin 4 → ℂ, Complex.exp (-(Complex.I * z 0)) ≠ 0) ∧
    ∀ F : (Fin 4 → ℂ) → ℂ, AnalyticOn ℂ F cptTube → ContinuousOn F (closure cptTube) →
      (∀ x : MinkowskiSpace, F (realPoint x) = Complex.exp (-(Complex.I * (x 0 : ℂ)))) →
      EqOn F (fun z => Complex.exp (-(Complex.I * z 0))) (closure cptTube) := by
  obtain ⟨ha, hcont, -, -⟩ := negative_energy_wave_control
  exact ⟨fun z => Complex.exp_ne_zero _, fun F hF hc hb =>
    eqOn_closure_of_real_unbounded hF ha hc hcont.continuousOn fun x => hb x⟩

/-- **Control: the boundary datum `exp(-i x₀)` has no bounded continuation.** No function is
analytic on the tube, continuous and bounded on its closure, and equal to `exp(-i x₀)` at real
points: by `negative_energy_wave_unique` it would equal the unbounded `exp(-i z₀)`. So the
bound of `ForwardTubeTieBounded` is a genuine extra condition on the boundary data, which
uniqueness alone does not supply. -/
theorem negative_energy_no_bounded_continuation :
    ¬ ∃ F : (Fin 4 → ℂ) → ℂ, AnalyticOn ℂ F cptTube ∧ ContinuousOn F (closure cptTube) ∧
      (∀ x : MinkowskiSpace, F (realPoint x) = Complex.exp (-(Complex.I * (x 0 : ℂ)))) ∧
      ∃ C : ℝ, ∀ z ∈ closure cptTube, ‖F z‖ ≤ C := by
  rintro ⟨F, ha, hc, hb, C, hC⟩
  obtain ⟨-, -, -, hunb⟩ := negative_energy_wave_control
  obtain ⟨-, huniq⟩ := negative_energy_wave_unique
  refine hunb ⟨C, fun z hz => ?_⟩
  have he : F z = Complex.exp (-(Complex.I * z 0)) := huniq F ha hc hb (subset_closure hz)
  rw [← he]
  exact hC z (subset_closure hz)

/-- **Contrast: the positive-energy wave is bounded.** `exp(i z₀)` is analytic on the tube,
continuous, of modulus one at real points, and of modulus at most one on the closed tube,
because `Im z₀ ≥ 0` there. -/
theorem positive_energy_wave_bounded :
    AnalyticOn ℂ (fun z : Fin 4 → ℂ => Complex.exp (Complex.I * z 0)) cptTube ∧
    Continuous (fun z : Fin 4 → ℂ => Complex.exp (Complex.I * z 0)) ∧
    (∀ x : MinkowskiSpace, ‖Complex.exp (Complex.I * realPoint x 0)‖ = 1) ∧
    ∀ z ∈ closure cptTube, ‖Complex.exp (Complex.I * z 0)‖ ≤ 1 := by
  refine ⟨fun z _ => ?_, by fun_prop, fun x => ?_, fun z hz => ?_⟩
  · apply AnalyticAt.analyticWithinAt
    exact (analyticAt_const.mul
      ((ContinuousLinearMap.proj (R := ℂ) (φ := fun _ : Fin 4 => ℂ) 0).analyticAt z)).cexp
  · rw [Complex.norm_exp]
    simp [realPoint]
  · have h : 0 ≤ FreeScalarFutureTubeCorrelation.margin z := closure_cptTube_subset hz
    simp only [FreeScalarFutureTubeCorrelation.margin,
      FreeScalarFutureTubeCorrelation.imagPart] at h
    have hn := norm_nonneg (FreeScalarMassiveJointSupport.spatialPart
      (FreeScalarFutureTubeCorrelation.imagPart z))
    rw [Complex.norm_exp, Real.exp_le_one_iff]
    have hre : (Complex.I * z 0).re = -(z 0).im := by simp
    rw [hre]
    linarith

/-- **Control: continuity on the closure is load-bearing for uniqueness.** With continuity
asked only on the open tube, the uniqueness statement is false: the constant `1` and the
function that is `1` at points with `Im z₀ = 0` and `0` elsewhere are both analytic and
continuous on the tube and agree at every real point, but differ at `(i, 0, 0, 0)`. -/
theorem unbounded_uniqueness_needs_closure_continuity :
    ¬ ∀ F₁ F₂ : (Fin 4 → ℂ) → ℂ, AnalyticOn ℂ F₁ cptTube → AnalyticOn ℂ F₂ cptTube →
      ContinuousOn F₁ cptTube → ContinuousOn F₂ cptTube →
      (∀ x : MinkowskiSpace, F₁ (realPoint x) = F₂ (realPoint x)) →
      EqOn F₁ F₂ (closure cptTube) := by
  intro hmut
  classical
  let F₂ : (Fin 4 → ℂ) → ℂ := fun z => if (z 0).im = 0 then 1 else 0
  have hz : ∀ z ∈ cptTube, F₂ z = 0 := fun z hz =>
    ite_eq_right_iff.mpr (fun h => absurd h hz.1.ne')
  have hT : ForwardConeLaplace.timeI ∈ cptTube := by
    rw [cptTube_eq_forwardTube]
    exact ForwardConeLaplace.timeI_mem_forwardTube
  have h := hmut (fun _ => 1) F₂ analyticOn_const ((analyticOn_const (v := (0 : ℂ))).congr hz)
    continuousOn_const (continuousOn_const.congr hz)
    (fun x => by simp only [F₂, realPoint, Complex.ofReal_im, ite_true])
    (subset_closure hT)
  rw [hz _ hT] at h
  exact one_ne_zero h

/-- **Control: a one-point change of boundary data is caught.** Let `F` be analytic on the
tube and continuous on its closure, and let `F'` be `F` with its value at the real point `x₀`
raised by `1`. Then `F'` is still analytic on the tube and agrees with `F` at every other real
point, but `F'` is not continuous on the closed tube and is not equal to `F` there. So a
witness cannot differ from another at a single boundary point, and the uniqueness theorem
cannot be applied to such a pair. (`Function.update` uses classical decidable equality.) -/
theorem one_point_defect_control {F : (Fin 4 → ℂ) → ℂ} (ha : AnalyticOn ℂ F cptTube)
    (hc : ContinuousOn F (closure cptTube)) (x₀ : MinkowskiSpace) :
    letI := Classical.decEq (Fin 4 → ℂ)
    AnalyticOn ℂ (Function.update F (realPoint x₀) (F (realPoint x₀) + 1)) cptTube ∧
    (∀ x : MinkowskiSpace, x ≠ x₀ →
      Function.update F (realPoint x₀) (F (realPoint x₀) + 1) (realPoint x) = F (realPoint x)) ∧
    Function.update F (realPoint x₀) (F (realPoint x₀) + 1) (realPoint x₀) ≠ F (realPoint x₀) ∧
    ¬ ContinuousOn (Function.update F (realPoint x₀) (F (realPoint x₀) + 1)) (closure cptTube) ∧
    ¬ EqOn F (Function.update F (realPoint x₀) (F (realPoint x₀) + 1)) (closure cptTube) := by
  let _ : DecidableEq (Fin 4 → ℂ) := Classical.decEq _
  set F' := Function.update F (realPoint x₀) (F (realPoint x₀) + 1) with hF'
  have hinj : ∀ x : MinkowskiSpace, x ≠ x₀ → realPoint x ≠ realPoint x₀ := fun x hx he =>
    hx (funext fun i => Complex.ofReal_injective (congrFun he i))
  have hoff : ∀ x : MinkowskiSpace, x ≠ x₀ → F' (realPoint x) = F (realPoint x) := fun x hx =>
    Function.update_of_ne (hinj x hx) _ _
  have hat : F' (realPoint x₀) ≠ F (realPoint x₀) := by
    rw [hF', Function.update_self]
    intro h
    have h1 : (1 : ℂ) = 0 := by linear_combination h
    exact one_ne_zero h1
  have hA : AnalyticOn ℂ F' cptTube := ha.congr fun z hz =>
    Function.update_of_ne (by rintro rfl; exact realPoint_not_mem_cptTube x₀ hz) _ _
  refine ⟨hA, hoff, hat, fun hc' => hat ?_, fun he => hat (he (realPoint_mem_closure x₀)).symm⟩
  exact eq_at_real_of_eq_off_point hc' hc x₀ hoff

/-! ## The free massive scalar -/

section Free

open FreeScalarMassiveJointSupport FreeScalarFutureTubeCorrelation

set_option allowUnsafeReducibility true in
attribute [local reducible] BoseFockSpace ScalarFockSpace

variable (m : ℝ) (hm : 0 < m)

/-- **The tie pins `F` for the free field, with no bound:** every witness for the free massive
scalar equals the free correlation `correlation m hm (φ(f)Ω) (φ(g)Ω)` on the closed tube.
Session 1062 proved this for bounded witnesses (`free_bounded_witness_eq_correlation`). -/
theorem free_witness_eq_correlation (f g : SchwartzSpace4) {F : (Fin 4 → ℂ) → ℂ}
    (h : TieWitness (freeScalarField m hm) () () f g F) :
    EqOn F (correlation m hm (smearedVacuum (freeScalarField m hm) () f)
      (smearedVacuum (freeScalarField m hm) () g)) (closure cptTube) :=
  h.eqOn_unbounded ⟨correlation_analyticOn m hm _ _, correlation_continuousOn m hm _ _,
    fun x => (free_connectedTwoPoint_eq m hm f g x).symm⟩

/-- **On the free field the bound comes for free:** every witness satisfies
`‖F z‖ ≤ ‖φ(f)Ω‖ ‖φ(g)Ω‖` on the closed tube, the bound of `ForwardTubeTieBounded`, because it
equals the free correlation (`free_witness_eq_correlation`, `correlation_norm_le`). This is a
statement about the free field only. -/
theorem free_witness_norm_le (f g : SchwartzSpace4) {F : (Fin 4 → ℂ) → ℂ}
    (h : TieWitness (freeScalarField m hm) () () f g F) :
    ∀ z ∈ closure cptTube, ‖F z‖ ≤
      ‖smearedVacuum (freeScalarField m hm) () f‖ * ‖smearedVacuum (freeScalarField m hm) () g‖ := by
  intro z hz
  rw [free_witness_eq_correlation m hm f g h hz]
  exact correlation_norm_le m hm _ _ hz

/-- **The free tie has exactly one witness on the closed tube:** for all `f, g` there is a
witness, and every witness agrees with it on `closure cptTube`. -/
theorem freeScalarField_tie_unique (f g : SchwartzSpace4) :
    ∃ F : (Fin 4 → ℂ) → ℂ, TieWitness (freeScalarField m hm) () () f g F ∧
      ∀ F' : (Fin 4 → ℂ) → ℂ, TieWitness (freeScalarField m hm) () () f g F' →
        EqOn F' F (closure cptTube) := by
  obtain ⟨F, hF⟩ := freeScalarField_tie m hm () () f g
  exact ⟨F, hF, fun F' hF' => hF'.eqOn_unbounded hF⟩

end Free

/-! ## Checks on concrete cases -/

#check @cptTube_eq_futureTube
#check @closure_cptTube_eq
#check @eqOn_closure_of_real_unbounded
#check @TieWitness.eqOn_unbounded
#check @zeroField_witness_zero
#check @free_witness_eq_correlation

/-- Session 1062's bounded uniqueness is now a special case: the bounds are not used. -/
example {FI : Type*} [Fintype FI] [DecidableEq FI]
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    {qft : WightmanTheory FI H} {α β : FI} {f g : SchwartzSpace4} {F₁ F₂ : (Fin 4 → ℂ) → ℂ}
    (h₁ : TieWitness qft α β f g F₁) (h₂ : TieWitness qft α β f g F₂)
    {M₁ M₂ : ℝ} (_ : ∀ z ∈ closure cptTube, ‖F₁ z‖ ≤ M₁)
    (_ : ∀ z ∈ closure cptTube, ‖F₂ z‖ ≤ M₂) :
    EqOn F₁ F₂ (closure cptTube) :=
  h₁.eqOn_unbounded h₂

/-- The zero-field version of the free theory at mass `1`: every witness, bounded or not,
vanishes at `(i, 0, 0, 0)`. (Session 1062's version of this example needed a bound `‖F‖ ≤ 7`.) -/
example : ∀ F : (Fin 4 → ℂ) → ℂ,
    TieWitness (zeroField (freeScalarField 1 one_pos)) () () 0 0 F →
    F ForwardConeLaplace.timeI = 0 := by
  intro F hF
  refine zeroField_witness_zero _ hF _ (subset_closure ?_)
  rw [cptTube_eq_forwardTube]
  exact ForwardConeLaplace.timeI_mem_forwardTube

/-- The free theory at mass `1`: every witness equals the free correlation at `(i, 0, 0, 0)`. -/
example (f g : SchwartzSpace4) (F : (Fin 4 → ℂ) → ℂ)
    (hF : TieWitness (freeScalarField 1 one_pos) () () f g F) :
    F ForwardConeLaplace.timeI = FreeScalarFutureTubeCorrelation.correlation 1 one_pos
      (smearedVacuum (freeScalarField 1 one_pos) () f)
      (smearedVacuum (freeScalarField 1 one_pos) () g) ForwardConeLaplace.timeI := by
  refine free_witness_eq_correlation 1 one_pos f g hF (subset_closure ?_)
  rw [cptTube_eq_forwardTube]
  exact ForwardConeLaplace.timeI_mem_forwardTube

/-- `(i, 0, 0, 0)` is in the free-scalar future tube, and the real origin is in the closed
future tube but not in the open one: the identification of the tubes on concrete points. -/
example : ForwardConeLaplace.timeI ∈ FreeScalarFutureTubeCorrelation.futureTube ∧
    realPoint 0 ∈ FreeScalarFutureTubeCorrelation.closedFutureTube ∧
    realPoint 0 ∉ FreeScalarFutureTubeCorrelation.futureTube := by
  rw [← cptTube_eq_futureTube, ← closure_cptTube_eq]
  refine ⟨?_, realPoint_mem_closure 0, realPoint_not_mem_cptTube 0⟩
  rw [cptTube_eq_forwardTube]
  exact ForwardConeLaplace.timeI_mem_forwardTube

/-- Mutant refuted in-file: "a function analytic on the tube and continuous on its closure,
with boundary values `exp(-i x₀)`, can be bounded". -/
example (hmut : ∃ F : (Fin 4 → ℂ) → ℂ, AnalyticOn ℂ F cptTube ∧
    ContinuousOn F (closure cptTube) ∧
    (∀ x : MinkowskiSpace, F (realPoint x) = Complex.exp (-(Complex.I * (x 0 : ℂ)))) ∧
    ∃ C : ℝ, ∀ z ∈ closure cptTube, ‖F z‖ ≤ C) : False :=
  negative_energy_no_bounded_continuation hmut

/-! ## Kernel guards -/

assert_pure_kernel cptTube_eq_futureTube
assert_pure_kernel closure_cptTube_eq
assert_pure_kernel eqOn_closure_of_real_of_differentiableOn
assert_pure_kernel eqOn_closure_of_real_unbounded
assert_pure_kernel eq_at_real_of_eq_off_point
assert_pure_kernel eqOn_closure_of_real_off_point
assert_pure_kernel TieWitness.eqOn_unbounded
assert_pure_kernel zeroField_witness_zero
assert_pure_kernel zeroField_witness_ne_s919_value
assert_pure_kernel negative_energy_wave_unique
assert_pure_kernel negative_energy_no_bounded_continuation
assert_pure_kernel positive_energy_wave_bounded
assert_pure_kernel unbounded_uniqueness_needs_closure_continuity
assert_pure_kernel one_point_defect_control
assert_pure_kernel free_witness_eq_correlation
assert_pure_kernel free_witness_norm_le
assert_pure_kernel freeScalarField_tie_unique

#print axioms cptTube_eq_futureTube
#print axioms closure_cptTube_eq
#print axioms eqOn_closure_of_real_of_differentiableOn
#print axioms eqOn_closure_of_real_unbounded
#print axioms eq_at_real_of_eq_off_point
#print axioms eqOn_closure_of_real_off_point
#print axioms TieWitness.eqOn_unbounded
#print axioms zeroField_witness_zero
#print axioms zeroField_witness_ne_s919_value
#print axioms negative_energy_wave_unique
#print axioms negative_energy_no_bounded_continuation
#print axioms positive_energy_wave_bounded
#print axioms unbounded_uniqueness_needs_closure_continuity
#print axioms one_point_defect_control
#print axioms free_witness_eq_correlation
#print axioms free_witness_norm_le
#print axioms freeScalarField_tie_unique

end PhysProof.ForwardTubeTie
