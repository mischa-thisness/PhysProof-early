import PhysProof.Physics.QFT.FreeField.FreeScalarFutureTubeCorrelation
import PhysProof.Physics.QFT.FreeField.FreeScalarCPTWightman
import PhysProof.Physics.QFT.FreeField.FreeScalarSpatialClustering
import PhysProof.Physics.QFT.Axioms.CPTTheorem
import PhysProof.Physics.QFT.Axioms.ForwardConeLaplaceW3
import PhysProof.Physics.QFT.Axioms.MinkowskiCausal
import Mathlib.Analysis.Complex.PhragmenLindelof
import PhysProof.Util.AssertPureKernel

/-!
# A candidate forward-tube tie, checked on the free field (RQ-5 evidence)

**Status: META evidence, not in the build.** This file lives in
`META/s1062-rq5-forward-tube-tie/`. It changes no in-tree statement, retires no axiom and
relabels nothing. It informs the open owner decision `s919-degenerate-restatement-queue`,
item RQ-5 (`META/s919-scope/repair/degenerate-relabel/FOLLOWUPS.md` §5).

**The problem.** `CPTTheorem.WightmanForwardTubeProperty qft` asks for some `F : ℂ⁴ → ℂ`,
analytic on the tube `{ζ | 0 < Im ζ₀ ∧ lorentzInner (Im ζ) (Im ζ) < 0}`, with
`F 0 = ‖Ω‖²`. Nothing ties `F` to `qft`, and the origin is outside the open tube, so the
constant `fun _ => ‖Ω‖²` proves it for every theory (s919; reproved here as
`s919_constant_witness`).

**The candidate (a worker's proposal, not the owner's RQ-5 text).**
`ForwardTubeTieCandidate qft` asks, for every pair of field components `α, β` and Schwartz
test functions `f, g`, for an `F : ℂ⁴ → ℂ` that is

* analytic (`AnalyticOn ℂ`, several variables) on the same literal tube `cptTube`;
* continuous on `closure cptTube`;
* equal, at every real point `x`, to the connected smeared two-point function
  `⟨φ_α(f)Ω, U(x,1) φ_β(g)Ω⟩ - ⟨φ_α(f)Ω, Ω⟩⟨Ω, φ_β(g)Ω⟩` (`connectedTwoPoint`).

Real points lie in `closure cptTube` and not in `cptTube` (`realPoint_mem_closure`,
`realPoint_not_mem_cptTube`), so the third clause pins the limit of `F` from inside the tube
(`TieWitness.tendsto_boundary`, `TieWitness.tendsto_time_approach`).
`ForwardTubeTieBounded` adds the bound `‖F z‖ ≤ ‖φ_α(f)Ω‖ ‖φ_β(g)Ω‖` on the closed tube.

The RQ-5 text in FOLLOWUPS asks for something different: distributional boundary values
`lim ∫ F(ξ + iεη) (f⋆g)(ξ) dξ = qft.smearedWightmanFunction 2 ![f, g]` in the difference
variable. The candidate here uses smeared vectors and the representation instead, and
subtracts the vacuum term. It is a pointwise statement about bounded vectors, not a
statement about tempered distributions.

## Proved here (all sorry-free, closure `[propext, Classical.choice, Quot.sound]`)

On the repo's free massive scalar `freeScalarField m hm`:

* `correlation_analyticOn`: `FreeScalarFutureTubeCorrelation.correlation m hm u v` is
  analytic in all four complex variables on `cptTube`, for all vectors `u, v`. The
  polarized correlation is four `ForwardConeLaplace.coneLaplace` transforms of the scalar
  spectral measures cut to the massive band, and that module's power series gives
  analyticity. `FreeScalarFutureTubeCorrelation` itself proves complex differentiability
  on its tube and analyticity along complex lines, and says it asserts no several-variable
  power-series certificate.
* `freeScalarField_tie`: `ForwardTubeTieCandidate (freeScalarField m hm)`, with
  `F := correlation m hm (φ(f)Ω) (φ(g)Ω)`.
* `freeScalarField_tieBounded`: the bounded variant.
* `free_bounded_witness_eq_correlation`: every bounded witness for the free field equals
  that correlation on the whole closed tube.

For every `WightmanTheory`:

* `TieWitness.eqOn_of_bounded`: two bounded witnesses for the same data agree on
  `closure cptTube`. Each tube point lies on a complex line `w ↦ Re z + w Im z` whose upper
  half-plane lies in the tube and whose real axis lies in `ℝ⁴`. Mathlib's right half-plane
  Phragmén–Lindelöf theorem, after a rotation, makes the difference vanish there.

## Controls

* `s919_constant_separates`: on the free theory, the s919 constant proves
  `WightmanForwardTubeProperty`, is analytic on the tube and is continuous on its closure,
  yet it is not a witness of the candidate. Only the boundary clause excludes it.
  `free_constant_fails`: no constant is a witness, because the connected function is
  nonzero at `x = 0` and tends to `0` at spatial infinity (`free_connected_not_constant`).
  `free_tie_witness_not_constant_on_tube`: no witness is even constant on the open tube.
* `zeroField qft` is `qft` with every field set to `0`; it is again a `WightmanTheory`.
  Every candidate witness for it vanishes on `ℝ⁴` and tends to `0` there from inside the
  tube (`zeroField_witness_edge_zero`), and the s919 constant is not a witness
  (`zeroField_s919_constant_fails`). Every bounded witness vanishes on the whole closed tube
  (`zeroField_bounded_witness_zero`).
* `tie_without_closure_degenerate`: if continuity is asked only on the open tube, the
  candidate holds for every theory with an `F` that is `0` on the tube. The closure clause
  is therefore load-bearing.
* `negative_energy_wave_control`: `exp(-i z₀)` (a negative-energy plane wave) is analytic on
  the tube and continuous everywhere, but unbounded on the tube. The unbounded candidate's
  regularity clauses do not see the sign of the energy; the bound does.

## Not proved here

* The candidate for a general `WightmanTheory`. That needs the joint-calculus identity
  `U(x,1) = ∫ exp(i q·x) dE(q)` for the theory's joint spectral measure; `WightmanTheory`
  ties `E` to the generators only componentwise, and no such lemma exists in the tree.
  Classically the candidate and its bounded variant hold for every Wightman theory (the
  spectral condition gives a finite cone-supported spectral measure for each vector pair).
* Uniqueness of unbounded witnesses. Classically the Schwarz reflection principle on each
  line gives it; Mathlib has no reflection principle, and Phragmén–Lindelöf needs a growth
  bound. So for the zero-field theory the unbounded candidate is shown to force `F = 0`
  only on `ℝ⁴`, the edge of the tube, not inside it.
* Nothing about `smearedWightmanFunction`, tempered distributions, n-point functions or
  the difference-variable form of RQ-5. The free field is one model; the zero-field theory
  is trivial (`zeroField_not_isNontrivial`).
* No retirement or relabelling of `wightman_forward_tube_analyticity_axiom`, and no change
  to `WightmanForwardTubeProperty` or its consumers.
-/

noncomputable section
open MeasureTheory Set Filter
open scoped Topology

namespace PhysProof.ForwardTubeTie

open ForwardConeLaplace (realPoint approach timeDir)

/-! ## The candidate, for an arbitrary Wightman theory -/

section General

variable {FI : Type*} [Fintype FI] [DecidableEq FI]
  {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- The literal open tube of the analytic conjunct of `WightmanForwardTubeProperty`:
`{ζ | 0 < Im ζ₀ ∧ lorentzInner (Im ζ) (Im ζ) < 0}`, the future tube in the project's
`(-,+,+,+)` convention. -/
def cptTube : Set (Fin 4 → ℂ) :=
  {ζ | 0 < (ζ 0).im ∧ lorentzInner (fun μ => (ζ μ).im) (fun μ => (ζ μ).im) < 0}

/-- `cptTube` is the coordinate tube of `ForwardConeLaplace` (`forwardTube_eq_lorentz`). -/
theorem cptTube_eq_forwardTube : cptTube = ForwardConeLaplace.forwardTube :=
  ForwardConeLaplaceW3.forwardTube_eq_lorentz.symm

theorem isOpen_cptTube : IsOpen cptTube := by
  rw [cptTube_eq_forwardTube]
  exact ForwardConeLaplace.isOpen_forwardTube

/-- The vector `φ_α(f)Ω` of `H`. -/
def smearedVacuum (qft : WightmanTheory FI H) (α : FI) (f : SchwartzSpace4) : H :=
  (qft.fieldMap α f ⟨qft.vacuum, qft.vacuum_in_domain⟩ : H)

/-- The connected smeared two-point function at the real translation `x`:
`⟨φ_α(f)Ω, U(x,1) φ_β(g)Ω⟩ - ⟨φ_α(f)Ω, Ω⟩⟨Ω, φ_β(g)Ω⟩`. The inner product is conjugate-linear
in its first slot. -/
def connectedTwoPoint (qft : WightmanTheory FI H) (α β : FI) (f g : SchwartzSpace4)
    (x : MinkowskiSpace) : ℂ :=
  inner ℂ (smearedVacuum qft α f) (qft.poincareRep (x, 1) (smearedVacuum qft β g)) -
    inner ℂ (smearedVacuum qft α f) qft.vacuum * inner ℂ qft.vacuum (smearedVacuum qft β g)

/-- `F` is a witness of the candidate for the data `α, β, f, g`: it is analytic on
`cptTube`, continuous on `closure cptTube`, and equals `connectedTwoPoint qft α β f g x` at
every real point `x`. -/
def TieWitness (qft : WightmanTheory FI H) (α β : FI) (f g : SchwartzSpace4)
    (F : (Fin 4 → ℂ) → ℂ) : Prop :=
  AnalyticOn ℂ F cptTube ∧ ContinuousOn F (closure cptTube) ∧
    ∀ x : MinkowskiSpace, F (realPoint x) = connectedTwoPoint qft α β f g x

/-- **The candidate tie (a worker's proposal for RQ-5, not the owner's text).** For all
field components `α, β` and Schwartz test functions `f, g` there is an `F : ℂ⁴ → ℂ`,
analytic on the CPT tube and continuous on its closure, whose value at every real point `x`
is `⟨φ_α(f)Ω, U(x,1) φ_β(g)Ω⟩ - ⟨φ_α(f)Ω, Ω⟩⟨Ω, φ_β(g)Ω⟩`. -/
def ForwardTubeTieCandidate (qft : WightmanTheory FI H) : Prop :=
  ∀ (α β : FI) (f g : SchwartzSpace4), ∃ F : (Fin 4 → ℂ) → ℂ, TieWitness qft α β f g F

/-- **The bounded variant.** As `ForwardTubeTieCandidate`, plus the bound
`‖F z‖ ≤ ‖φ_α(f)Ω‖ ‖φ_β(g)Ω‖` on the closed tube. Classically this bound is what the
spectral condition supplies: `U(z)` is a contraction for `Im z` in the closed forward cone. -/
def ForwardTubeTieBounded (qft : WightmanTheory FI H) : Prop :=
  ∀ (α β : FI) (f g : SchwartzSpace4), ∃ F : (Fin 4 → ℂ) → ℂ, TieWitness qft α β f g F ∧
    ∀ z ∈ closure cptTube, ‖F z‖ ≤ ‖smearedVacuum qft α f‖ * ‖smearedVacuum qft β g‖

theorem ForwardTubeTieBounded.toCandidate {qft : WightmanTheory FI H}
    (h : ForwardTubeTieBounded qft) : ForwardTubeTieCandidate qft :=
  fun α β f g => let ⟨F, hF, _⟩ := h α β f g; ⟨F, hF⟩

/-! ### Geometry: real points are boundary points of the tube -/

/-- A real point is not in the open tube. -/
theorem realPoint_not_mem_cptTube (x : MinkowskiSpace) : realPoint x ∉ cptTube := by
  intro h
  have h0 := h.1
  simp [realPoint] at h0

/-- `x + iε(1,0,0,0)` is in the open tube for `ε > 0`. -/
theorem approach_timeDir_mem_cptTube (x : MinkowskiSpace) {ε : ℝ} (hε : 0 < ε) :
    approach timeDir ε x ∈ cptTube := by
  rw [cptTube_eq_forwardTube, ForwardConeLaplace.mem_forwardTube_iff,
    ForwardConeLaplace.imPart_approach]
  simp [ForwardConeLaplace.margin, ForwardConeLaplace.spatialNorm, timeDir, hε]

/-- The time-direction approach converges to the real point from inside the tube. -/
theorem tendsto_approach_timeDir (x : MinkowskiSpace) :
    Tendsto (fun ε : ℝ => approach timeDir ε x) (𝓝[>] 0) (𝓝[cptTube] realPoint x) := by
  apply tendsto_nhdsWithin_iff.mpr
  refine ⟨?_, ?_⟩
  · have h := (ForwardConeLaplace.continuous_approach_eps timeDir x).tendsto 0
    rw [ForwardConeLaplace.approach_zero] at h
    exact h.mono_left nhdsWithin_le_nhds
  · exact eventually_nhdsWithin_of_forall fun ε hε => approach_timeDir_mem_cptTube x hε

/-- Every real point lies in the closure of the tube. -/
theorem realPoint_mem_closure (x : MinkowskiSpace) : realPoint x ∈ closure cptTube :=
  mem_closure_iff_nhdsWithin_neBot.mpr (tendsto_approach_timeDir x).neBot

/-! ### What a witness's boundary clause gives -/

/-- The boundary clause is a genuine boundary value: `F` tends to the connected two-point
function at `x` as the argument approaches `x` from inside the tube. -/
theorem TieWitness.tendsto_boundary {qft : WightmanTheory FI H} {α β : FI}
    {f g : SchwartzSpace4} {F : (Fin 4 → ℂ) → ℂ} (h : TieWitness qft α β f g F)
    (x : MinkowskiSpace) :
    Tendsto F (𝓝[cptTube] realPoint x) (𝓝 (connectedTwoPoint qft α β f g x)) := by
  have hc := h.2.1 _ (realPoint_mem_closure x)
  rw [← h.2.2 x]
  exact Filter.Tendsto.mono_left hc (nhdsWithin_mono _ subset_closure)

/-- The limit along `x + iε(1,0,0,0)`, `ε → 0⁺`. -/
theorem TieWitness.tendsto_time_approach {qft : WightmanTheory FI H} {α β : FI}
    {f g : SchwartzSpace4} {F : (Fin 4 → ℂ) → ℂ} (h : TieWitness qft α β f g F)
    (x : MinkowskiSpace) :
    Tendsto (fun ε : ℝ => F (approach timeDir ε x)) (𝓝[>] 0)
      (𝓝 (connectedTwoPoint qft α β f g x)) :=
  (h.tendsto_boundary x).comp (tendsto_approach_timeDir x)

/-- A witness that is constant on the open tube has that constant as every boundary value. -/
theorem TieWitness.edge_eq_of_tube_eq {qft : WightmanTheory FI H} {α β : FI}
    {f g : SchwartzSpace4} {F : (Fin 4 → ℂ) → ℂ} (h : TieWitness qft α β f g F)
    {c : ℂ} (hc : ∀ z ∈ cptTube, F z = c) (x : MinkowskiSpace) :
    connectedTwoPoint qft α β f g x = c := by
  have h1 := h.tendsto_boundary x
  have h2 : Tendsto F (𝓝[cptTube] realPoint x) (𝓝 c) :=
    tendsto_const_nhds.congr' (eventually_nhdsWithin_of_forall fun z hz => (hc z hz).symm)
  have := mem_closure_iff_nhdsWithin_neBot.mp (realPoint_mem_closure x)
  exact tendsto_nhds_unique h1 h2

/-! ### Uniqueness of bounded witnesses -/

/-- The complex line `w ↦ x + w y` through a real point `x` in a real direction `y`. -/
def line (x y : MinkowskiSpace) (w : ℂ) : Fin 4 → ℂ := fun μ => (x μ : ℂ) + w * (y μ : ℂ)

theorem line_im (x y : MinkowskiSpace) (w : ℂ) (μ : Fin 4) :
    (line x y w μ).im = w.im * y μ := by
  simp [line]

theorem differentiable_line (x y : MinkowskiSpace) : Differentiable ℂ (line x y) := by
  unfold line
  fun_prop

/-- Every point of `ℂ⁴` is `Re z + i Im z` on its own line. -/
theorem line_I (z : Fin 4 → ℂ) :
    line (fun μ => (z μ).re) (fun μ => (z μ).im) Complex.I = z := by
  funext μ
  simp only [line]
  rw [mul_comm]
  exact Complex.re_add_im (z μ)

theorem line_ofReal (x y : MinkowskiSpace) (t : ℝ) :
    line x y (t : ℂ) = realPoint (fun μ => x μ + t * y μ) := by
  funext μ
  simp [line, realPoint]

/-- For `y` in the open future cone, the upper half-plane of the line lies in the tube. -/
theorem line_mem_cptTube {x y : MinkowskiSpace} (hy : 0 < y 0 ∧ lorentzInner y y < 0)
    {w : ℂ} (hw : 0 < w.im) : line x y w ∈ cptTube := by
  have he : (fun μ => (line x y w μ).im) = fun μ => w.im * y μ := funext (line_im x y w)
  refine ⟨?_, ?_⟩
  · rw [line_im]
    exact mul_pos hw hy.1
  · rw [he, lorentzInner_apply]
    have h := hy.2
    rw [lorentzInner_apply] at h
    have hk : -(w.im * y 0 * (w.im * y 0)) + w.im * y 1 * (w.im * y 1) +
        w.im * y 2 * (w.im * y 2) + w.im * y 3 * (w.im * y 3) =
        w.im ^ 2 * (-(y 0 * y 0) + y 1 * y 1 + y 2 * y 2 + y 3 * y 3) := by ring
    rw [hk]
    exact mul_neg_of_pos_of_neg (by positivity) h

/-- The closed upper half-plane of the line lies in the closed tube. -/
theorem line_mem_closure {x y : MinkowskiSpace} (hy : 0 < y 0 ∧ lorentzInner y y < 0)
    {w : ℂ} (hw : 0 ≤ w.im) : line x y w ∈ closure cptTube := by
  rcases hw.lt_or_eq with h | h
  · exact subset_closure (line_mem_cptTube hy h)
  · have hw' : w = (w.re : ℂ) := Complex.ext rfl (by simp [← h])
    rw [hw', line_ofReal]
    exact realPoint_mem_closure _

/-- **Uniqueness of bounded boundary values on the tube.** Two functions analytic on
`cptTube`, continuous and bounded on its closure, that agree at every real point, agree on
the whole closed tube. Proof: on the line through `Re z` in the direction `Im z` the
difference is bounded, continuous on the closed upper half-plane and zero on the real axis;
rotated to the right half-plane, `PhragmenLindelof.right_half_plane_of_bounded_on_real`
bounds it by `0`. No unbounded version is claimed. -/
theorem eqOn_of_bounded {F₁ F₂ : (Fin 4 → ℂ) → ℂ}
    (ha₁ : AnalyticOn ℂ F₁ cptTube) (ha₂ : AnalyticOn ℂ F₂ cptTube)
    (hc₁ : ContinuousOn F₁ (closure cptTube)) (hc₂ : ContinuousOn F₂ (closure cptTube))
    (hb : ∀ x : MinkowskiSpace, F₁ (realPoint x) = F₂ (realPoint x))
    {M₁ M₂ : ℝ} (hM₁ : ∀ z ∈ closure cptTube, ‖F₁ z‖ ≤ M₁)
    (hM₂ : ∀ z ∈ closure cptTube, ‖F₂ z‖ ≤ M₂) :
    EqOn F₁ F₂ (closure cptTube) := by
  have hint : EqOn F₁ F₂ cptTube := by
    intro z hz
    set x : MinkowskiSpace := fun μ => (z μ).re
    set y : MinkowskiSpace := fun μ => (z μ).im
    have hy : 0 < y 0 ∧ lorentzInner y y < 0 := hz
    let D : (Fin 4 → ℂ) → ℂ := fun ζ => F₁ ζ - F₂ ζ
    let L : ℂ → Fin 4 → ℂ := fun s => line x y (Complex.I * s)
    let G : ℂ → ℂ := fun s => D (L s)
    have hLim : ∀ s : ℂ, (Complex.I * s).im = s.re := fun s => by simp
    have hLO : ∀ s : ℂ, 0 < s.re → L s ∈ cptTube := fun s hs =>
      line_mem_cptTube hy (by rw [hLim]; exact hs)
    have hLC : ∀ s : ℂ, 0 ≤ s.re → L s ∈ closure cptTube := fun s hs =>
      line_mem_closure hy (by rw [hLim]; exact hs)
    have hLd : Differentiable ℂ L :=
      (differentiable_line x y).comp (differentiable_id.const_mul _)
    have hDb : ∀ ζ ∈ closure cptTube, ‖D ζ‖ ≤ M₁ + M₂ := fun ζ hζ =>
      (norm_sub_le _ _).trans (add_le_add (hM₁ ζ hζ) (hM₂ ζ hζ))
    have hd : DiffContOnCl ℂ G {s : ℂ | 0 < s.re} := by
      refine ⟨fun s hs => ?_, ?_⟩
      · have h1 := ((isOpen_cptTube.analyticOn_iff_analyticOnNhd.mp ha₁) (L s)
          (hLO s hs)).differentiableAt
        have h2 := ((isOpen_cptTube.analyticOn_iff_analyticOnNhd.mp ha₂) (L s)
          (hLO s hs)).differentiableAt
        exact ((h1.sub h2).comp s (hLd s)).differentiableWithinAt
      · rw [Complex.closure_setOfPred_lt_re]
        exact (hc₁.sub hc₂).comp hLd.continuous.continuousOn (fun s hs => hLC s hs)
    have hexp : ∃ c < (2 : ℝ), ∃ B,
        G =O[Bornology.cobounded ℂ ⊓ 𝓟 {s : ℂ | 0 < s.re}]
          fun s => Real.exp (B * ‖s‖ ^ c) := by
      refine ⟨0, by norm_num, 0, ?_⟩
      refine Asymptotics.IsBigO.of_bound (M₁ + M₂) ?_
      refine eventually_inf_principal.2 (Eventually.of_forall fun s hs => ?_)
      simp only [zero_mul, Real.exp_zero, norm_one, mul_one]
      exact hDb _ (hLC s (le_of_lt hs))
    have hre : IsBoundedUnder (· ≤ ·) atTop fun t : ℝ => ‖G t‖ :=
      ⟨M₁ + M₂, eventually_map.2 ((eventually_ge_atTop 0).mono fun t ht =>
        hDb _ (hLC _ (by simpa using ht)))⟩
    have him : ∀ t : ℝ, ‖G (t * Complex.I)‖ ≤ 0 := by
      intro t
      have he : L (t * Complex.I) = realPoint (fun μ => x μ + (-t) * y μ) := by
        have : Complex.I * (t * Complex.I) = ((-t : ℝ) : ℂ) := by
          push_cast
          linear_combination (t : ℂ) * Complex.I_sq
        simp only [L, this, line_ofReal]
      simp only [G, D, he, hb, sub_self, norm_zero, le_refl]
    have key := PhragmenLindelof.right_half_plane_of_bounded_on_real hd hexp hre him
      (z := 1) (by norm_num)
    have hG1 : G 1 = F₁ z - F₂ z := by
      simp only [G, D, L, mul_one]
      rw [line_I]
    rw [hG1, norm_le_zero_iff, sub_eq_zero] at key
    exact key
  exact hint.of_subset_closure hc₁ hc₂ subset_closure le_rfl

/-- **Two bounded witnesses for the same data agree on the closed tube.** -/
theorem TieWitness.eqOn_of_bounded {qft : WightmanTheory FI H} {α β : FI}
    {f g : SchwartzSpace4} {F₁ F₂ : (Fin 4 → ℂ) → ℂ}
    (h₁ : TieWitness qft α β f g F₁) (h₂ : TieWitness qft α β f g F₂)
    {M₁ M₂ : ℝ} (hM₁ : ∀ z ∈ closure cptTube, ‖F₁ z‖ ≤ M₁)
    (hM₂ : ∀ z ∈ closure cptTube, ‖F₂ z‖ ≤ M₂) :
    EqOn F₁ F₂ (closure cptTube) :=
  ForwardTubeTie.eqOn_of_bounded h₁.1 h₂.1 h₁.2.1 h₂.2.1
    (fun x => (h₁.2.2 x).trans (h₂.2.2 x).symm) hM₁ hM₂

/-! ### Controls valid for every theory -/

/-- **Control: boundary agreement is load-bearing in `eqOn_of_bounded`.** The constants `0`
and `1` are analytic on the tube, continuous and bounded by `1` on its closure, and differ
there. -/
theorem eqOn_needs_boundary_agreement :
    AnalyticOn ℂ (fun _ : Fin 4 → ℂ => (0 : ℂ)) cptTube ∧
    AnalyticOn ℂ (fun _ : Fin 4 → ℂ => (1 : ℂ)) cptTube ∧
    (∀ z ∈ closure cptTube, ‖(fun _ : Fin 4 → ℂ => (0 : ℂ)) z‖ ≤ 1) ∧
    (∀ z ∈ closure cptTube, ‖(fun _ : Fin 4 → ℂ => (1 : ℂ)) z‖ ≤ 1) ∧
    ¬ EqOn (fun _ : Fin 4 → ℂ => (0 : ℂ)) (fun _ => 1) (closure cptTube) := by
  refine ⟨analyticOn_const, analyticOn_const, fun _ _ => by simp, fun _ _ => by simp, ?_⟩
  intro h
  have h0 := h (realPoint_mem_closure 0)
  simp at h0

/-- **The s919 witness, re-proved here for contrast.** The constant `‖Ω‖²` with
`ζ₀ = (i, 0, 0, 0)` proves `WightmanForwardTubeProperty qft` for every theory, using no
property of `qft` beyond its vacuum. This duplicates `META/s919-scope/axiom-sweep/qft-axioms/
ForwardTubeDegenerate.lean`; it is restated so the contrast below is checked in one file. -/
theorem s919_constant_witness (qft : WightmanTheory FI H) : WightmanForwardTubeProperty qft := by
  refine ⟨⟨ForwardConeLaplace.timeI, ?_⟩,
    ⟨fun _ => (‖qft.vacuum‖ : ℂ) ^ 2, analyticOn_const, rfl⟩⟩
  have h := ForwardConeLaplace.timeI_mem_forwardTube
  rw [ForwardConeLaplaceW3.forwardTube_eq_lorentz] at h
  exact h

/-- **Control: continuity on the closure is load-bearing.** Asking continuity only on the
open tube, the candidate holds for every theory, with an `F` that is `0` on the tube and
takes the boundary values by fiat at real points. -/
theorem tie_without_closure_degenerate (qft : WightmanTheory FI H) (α β : FI)
    (f g : SchwartzSpace4) :
    ∃ F : (Fin 4 → ℂ) → ℂ, AnalyticOn ℂ F cptTube ∧ ContinuousOn F cptTube ∧
      (∀ z ∈ cptTube, F z = 0) ∧
      ∀ x : MinkowskiSpace, F (realPoint x) = connectedTwoPoint qft α β f g x := by
  classical
  let F : (Fin 4 → ℂ) → ℂ := fun z =>
    if (z 0).im = 0 then connectedTwoPoint qft α β f g (fun μ => (z μ).re) else 0
  have hz : ∀ z ∈ cptTube, F z = 0 := fun z hz =>
    ite_eq_right_iff.mpr (fun h => absurd h hz.1.ne')
  refine ⟨F, (analyticOn_const (v := (0 : ℂ))).congr hz, continuousOn_const.congr hz, hz,
    fun x => ?_⟩
  simp only [F, realPoint, Complex.ofReal_im, ite_true, Complex.ofReal_re]

/-- **Control: the regularity clauses do not see the sign of the energy.** The
negative-energy plane wave `exp(-i z₀)` is analytic on the tube, continuous everywhere and
of modulus one at real points, but unbounded on the tube. The bound in
`ForwardTubeTieBounded` excludes it; the unbounded candidate's regularity clauses alone do
not. (This is a statement about functions, not about any `WightmanTheory`.) -/
theorem negative_energy_wave_control :
    AnalyticOn ℂ (fun z : Fin 4 → ℂ => Complex.exp (-(Complex.I * z 0))) cptTube ∧
    Continuous (fun z : Fin 4 → ℂ => Complex.exp (-(Complex.I * z 0))) ∧
    (∀ x : MinkowskiSpace, ‖Complex.exp (-(Complex.I * realPoint x 0))‖ = 1) ∧
    ¬ ∃ C : ℝ, ∀ z ∈ cptTube, ‖Complex.exp (-(Complex.I * z 0))‖ ≤ C := by
  refine ⟨fun z _ => ?_, by fun_prop, fun x => ?_, ?_⟩
  · apply AnalyticAt.analyticWithinAt
    exact ((analyticAt_const.mul
      ((ContinuousLinearMap.proj (R := ℂ) (φ := fun _ : Fin 4 => ℂ) 0).analyticAt z)).neg).cexp
  · rw [Complex.norm_exp]
    simp [realPoint]
  · rintro ⟨C, hC⟩
    have ht : (0 : ℝ) < max C 0 + 1 := by positivity
    have h := hC _ (approach_timeDir_mem_cptTube 0 ht)
    rw [Complex.norm_exp] at h
    have hre : (-(Complex.I * approach timeDir (max C 0 + 1) 0 0)).re = max C 0 + 1 := by
      simp [approach, timeDir]
    rw [hre] at h
    have h1 := Real.add_one_le_exp (max C 0 + 1)
    have h2 := le_max_left C 0
    linarith

/-! ### The zero-field theory -/

/-- `qft` with every field operator replaced by `0`. Every other field of the structure,
the spectral condition included, is `qft`'s; covariance and locality hold because both
sides are `0`. -/
def zeroField (qft : WightmanTheory FI H) : WightmanTheory FI H :=
  { qft with
    fieldMap := fun _ _ => 0
    covariance := fun g α f x => by simp
    locality := fun _ _ _ _ _ _ => rfl }

theorem zeroField_smearedVacuum (qft : WightmanTheory FI H) (α : FI) (f : SchwartzSpace4) :
    smearedVacuum (zeroField qft) α f = 0 := by
  change (((0 : qft.commonDomain →ₗ[ℂ] qft.commonDomain)
    ⟨qft.vacuum, qft.vacuum_in_domain⟩ : qft.commonDomain) : H) = 0
  rw [LinearMap.zero_apply]
  rfl

theorem zeroField_connectedTwoPoint (qft : WightmanTheory FI H) (α β : FI)
    (f g : SchwartzSpace4) (x : MinkowskiSpace) :
    connectedTwoPoint (zeroField qft) α β f g x = 0 := by
  simp [connectedTwoPoint, zeroField_smearedVacuum]

/-- The zero-field theory is trivial in the sense of `WightmanTheory.isNontrivial`. -/
theorem zeroField_not_isNontrivial (qft : WightmanTheory FI H) :
    ¬ (zeroField qft).isNontrivial := by
  rintro ⟨α, f, hf⟩
  refine hf ⟨0, Subtype.ext ?_⟩
  change (((0 : qft.commonDomain →ₗ[ℂ] qft.commonDomain)
    ⟨qft.vacuum, qft.vacuum_in_domain⟩ : qft.commonDomain) : H) = (0 : ℂ) • qft.vacuum
  rw [LinearMap.zero_apply, zero_smul]
  rfl

/-- The zero-field theory satisfies the bounded candidate (hence the candidate) with
`F = 0`. -/
theorem zeroField_tieBounded (qft : WightmanTheory FI H) :
    ForwardTubeTieBounded (zeroField qft) :=
  fun α β f g => ⟨fun _ => 0, ⟨analyticOn_const, continuousOn_const,
    fun x => (zeroField_connectedTwoPoint qft α β f g x).symm⟩,
    fun _ _ => by simp [zeroField_smearedVacuum]⟩

/-- **Zero field, unbounded candidate: every witness vanishes on `ℝ⁴`, the edge of the
tube, and tends to `0` there from inside the tube.** Vanishing inside the tube is not
claimed for unbounded witnesses (see the module docstring). -/
theorem zeroField_witness_edge_zero (qft : WightmanTheory FI H) {α β : FI}
    {f g : SchwartzSpace4} {F : (Fin 4 → ℂ) → ℂ} (h : TieWitness (zeroField qft) α β f g F)
    (x : MinkowskiSpace) :
    F (realPoint x) = 0 ∧ Tendsto F (𝓝[cptTube] realPoint x) (𝓝 0) := by
  refine ⟨(h.2.2 x).trans (zeroField_connectedTwoPoint qft α β f g x), ?_⟩
  simpa only [zeroField_connectedTwoPoint] using h.tendsto_boundary x

/-- **Zero field, bounded witnesses: `F = 0` on the whole closed tube**, for a bound `M` of
any size (by `TieWitness.eqOn_of_bounded` against the witness `0`). -/
theorem zeroField_bounded_witness_zero (qft : WightmanTheory FI H) {α β : FI}
    {f g : SchwartzSpace4} {F : (Fin 4 → ℂ) → ℂ} (h : TieWitness (zeroField qft) α β f g F)
    {M : ℝ} (hM : ∀ z ∈ closure cptTube, ‖F z‖ ≤ M) :
    ∀ z ∈ closure cptTube, F z = 0 := by
  have h0 : TieWitness (zeroField qft) α β f g (fun _ => 0) :=
    ⟨analyticOn_const, continuousOn_const,
      fun x => (zeroField_connectedTwoPoint qft α β f g x).symm⟩
  exact fun z hz => h.eqOn_of_bounded h0 hM (M₂ := 0) (fun _ _ => by simp) hz

/-- On the zero-field theory the s919 constant `‖Ω‖² = 1` is not a witness. -/
theorem zeroField_s919_constant_fails (qft : WightmanTheory FI H) (α β : FI)
    (f g : SchwartzSpace4) :
    ¬ TieWitness (zeroField qft) α β f g (fun _ => (‖qft.vacuum‖ : ℂ) ^ 2) := by
  intro h
  have h0 := (zeroField_witness_edge_zero qft h 0).1
  simp [qft.vacuum_norm] at h0

end General

/-! ## The free massive scalar -/

section Free

open FreeScalarMassiveJointSupport FreeScalarFutureTubeCorrelation

set_option allowUnsafeReducibility true in
attribute [local reducible] BoseFockSpace ScalarFockSpace

/-- The massive band lies in the closed forward cone of `ForwardConeLaplace`. -/
theorem massiveBand_subset_closedForwardCone (m : ℝ) :
    massiveBand m ⊆ ForwardConeLaplace.closedForwardCone := by
  intro q hq
  refine ⟨hq.1, ?_⟩
  rw [← ForwardConeLaplaceW3.lorentzInner_self_eq_minkowskiSq]
  have h := hq.2
  nlinarith [sq_nonneg (2 * Real.pi * m)]

/-- Integrating the cut symbol against a measure is the cone-Laplace transform of the
measure restricted to the massive band. (`tubeSymbol` and `ForwardConeLaplace.phase` have
the same all-plus phase `exp(i ∑ qᵢ zᵢ)`.) -/
theorem integral_cutSymbol_eq_coneLaplace (m : ℝ) (ν : Measure (Fin 4 → ℝ))
    (z : Fin 4 → ℂ) :
    ∫ q, cutSymbol m z q ∂ν =
      ForwardConeLaplace.coneLaplace (ν.restrict (massiveBand m)) z := by
  rw [cutSymbol, integral_indicator (measurableSet_massiveBand m)]
  rfl

theorem analyticOn_integral_cutSymbol (m : ℝ) (ν : Measure (Fin 4 → ℝ))
    [IsFiniteMeasure ν] :
    AnalyticOn ℂ (fun z => ∫ q, cutSymbol m z q ∂ν) cptTube := by
  simp_rw [integral_cutSymbol_eq_coneLaplace]
  rw [cptTube_eq_forwardTube]
  apply ForwardConeLaplace.analyticOn_coneLaplace
  exact (ae_restrict_mem (measurableSet_massiveBand m)).mono
    (fun q hq => massiveBand_subset_closedForwardCone m hq)

theorem cptTube_subset_closedFutureTube : cptTube ⊆ closedFutureTube := by
  intro z hz
  have h0 : 0 < (z 0).im := hz.1
  have h1 := hz.2
  have he := lorentz_eq_time_spatial (fun i => (z i).im)
  change 0 ≤ (z 0).im - ‖spatialPart (fun i => (z i).im)‖
  nlinarith [norm_nonneg (spatialPart (fun i => (z i).im))]

theorem isClosed_closedFutureTube : IsClosed closedFutureTube :=
  isClosed_le continuous_const continuous_margin

theorem closure_cptTube_subset : closure cptTube ⊆ closedFutureTube :=
  closure_minimal cptTube_subset_closedFutureTube isClosed_closedFutureTube

variable (m : ℝ) (hm : 0 < m)

/-- **Several-variable analyticity of the free correlation on the CPT tube**, for all
vectors `u, v` (no moment hypothesis). -/
theorem correlation_analyticOn (u v : ScalarFockSpace m hm) :
    AnalyticOn ℂ (correlation m hm u v) cptTube := by
  have h (w : ScalarFockSpace m hm) := analyticOn_integral_cutSymbol m
    (BorelPVM4.scalarMeasure (FreeScalarTranslationSpectrum.momentumPVM m hm) w)
  exact ((((h _).sub (h _)).add (((h _).sub (h _)).mul analyticOn_const))).div_const

theorem correlation_continuousOn (u v : ScalarFockSpace m hm) :
    ContinuousOn (correlation m hm u v) (closure cptTube) :=
  (continuousOn_iff_continuous_domRestrict.mpr (continuous_correlation m hm u v)).mono
    closure_cptTube_subset

theorem correlation_norm_le (u v : ScalarFockSpace m hm) {z : Fin 4 → ℂ}
    (hz : z ∈ closure cptTube) : ‖correlation m hm u v z‖ ≤ ‖u‖ * ‖v‖ := by
  have h := norm_correlation_le m hm u v (closure_cptTube_subset hz)
  have hk : 0 ≤ 2 * Real.pi * m := by positivity
  have he : Real.exp (-(2 * Real.pi * m) *
      Real.sqrt (-lorentzInner (imagPart z) (imagPart z))) ≤ 1 := by
    apply Real.exp_le_one_iff.mpr
    nlinarith [Real.sqrt_nonneg (-lorentzInner (imagPart z) (imagPart z))]
  have hu := FreeScalarEuclideanDecay.norm_centered_le m hm u
  have hv := FreeScalarEuclideanDecay.norm_centered_le m hm v
  calc ‖correlation m hm u v z‖
      ≤ Real.exp (-(2 * Real.pi * m) * Real.sqrt (-lorentzInner (imagPart z) (imagPart z))) *
        ‖FreeScalarEuclideanDecay.centered m hm u‖ *
        ‖FreeScalarEuclideanDecay.centered m hm v‖ := h
    _ ≤ 1 * ‖u‖ * ‖v‖ := by gcongr
    _ = ‖u‖ * ‖v‖ := by rw [one_mul]

set_option backward.isDefEq.respectTransparency false in
/-- At real points the free correlation of `φ(f)Ω, φ(g)Ω` is the theory's own connected
two-point function: `freeScalarField`'s `poincareRep (x,1)` is the Fock translation that
`correlation_real` uses. -/
theorem free_connectedTwoPoint_eq (f g : SchwartzSpace4) (x : MinkowskiSpace) :
    connectedTwoPoint (freeScalarField m hm) () () f g x =
      correlation m hm (smearedVacuum (freeScalarField m hm) () f)
        (smearedVacuum (freeScalarField m hm) () g) (realPoint x) := by
  rw [show realPoint x = ofRealSpace x from rfl, correlation_real, connectedTwoPoint,
    FreeScalarCPTWightman.poincareRep_eq, FreeScalarTranslationSpectrum.poincare_translation]
  rfl

/-- **The free massive scalar satisfies the candidate**, with
`F := FreeScalarFutureTubeCorrelation.correlation m hm (φ(f)Ω) (φ(g)Ω)`. -/
theorem freeScalarField_tie : ForwardTubeTieCandidate (freeScalarField m hm) := by
  rintro ⟨⟩ ⟨⟩ f g
  exact ⟨_, correlation_analyticOn m hm _ _, correlation_continuousOn m hm _ _,
    fun x => (free_connectedTwoPoint_eq m hm f g x).symm⟩

/-- **The free massive scalar satisfies the bounded candidate.** -/
theorem freeScalarField_tieBounded : ForwardTubeTieBounded (freeScalarField m hm) := by
  rintro ⟨⟩ ⟨⟩ f g
  exact ⟨_, ⟨correlation_analyticOn m hm _ _, correlation_continuousOn m hm _ _,
    fun x => (free_connectedTwoPoint_eq m hm f g x).symm⟩,
    fun z hz => correlation_norm_le m hm _ _ hz⟩

/-- **The tie pins `F` for the free field:** every bounded witness equals the free
correlation on the whole closed tube. -/
theorem free_bounded_witness_eq_correlation (f g : SchwartzSpace4) {F : (Fin 4 → ℂ) → ℂ}
    (h : TieWitness (freeScalarField m hm) () () f g F) {M : ℝ}
    (hM : ∀ z ∈ closure cptTube, ‖F z‖ ≤ M) :
    EqOn F (correlation m hm (smearedVacuum (freeScalarField m hm) () f)
      (smearedVacuum (freeScalarField m hm) () g)) (closure cptTube) :=
  h.eqOn_of_bounded ⟨correlation_analyticOn m hm _ _, correlation_continuousOn m hm _ _,
    fun x => (free_connectedTwoPoint_eq m hm f g x).symm⟩ hM
    (fun _ hz => correlation_norm_le m hm _ _ hz)

set_option backward.isDefEq.respectTransparency false in
/-- **The free connected two-point function is not constant.** For a test function with
nonzero mass-shell restriction it is `‖φ(f)Ω‖² ≠ 0` at `x = 0` and tends to `0` under
spatial translations to infinity (`FreeScalarSpatialClustering.spatial_weakMixing`). -/
theorem free_connected_not_constant :
    ∃ f : SchwartzSpace4, massShellRestriction m hm f ≠ 0 ∧
      connectedTwoPoint (freeScalarField m hm) () () f f 0 ≠ 0 ∧
      Tendsto (fun a : PauliJordan.Momentum => connectedTwoPoint (freeScalarField m hm) () () f f
        (FreeScalarSpatialClustering.spatialVector a)) (cocompact PauliJordan.Momentum) (𝓝 0) ∧
      ¬ ∃ c : ℂ, ∀ x : MinkowskiSpace, connectedTwoPoint (freeScalarField m hm) () () f f x = c := by
  obtain ⟨f, hf⟩ := massShellRestriction_nonzero m hm
  set ψ := smearedVacuum (freeScalarField m hm) () f with hψ
  have hvev : inner ℂ (freeScalarField m hm).vacuum ψ = 0 := segalFieldFn_vacuum_vev_zero m hm f
  have hnorm : ‖ψ‖ = ‖massShellRestriction m hm f‖ := segalFieldFn_vacuum_norm m hm f
  have hψ0 : ψ ≠ 0 := by
    intro h
    apply hf
    rw [← norm_eq_zero, ← hnorm, h, norm_zero]
  have h0 : connectedTwoPoint (freeScalarField m hm) () () f f 0 ≠ 0 := by
    have hg : ((0 : MinkowskiSpace), (1 : SL2C)) = (1 : PoincareCover) := rfl
    simp only [connectedTwoPoint, ← hψ, hvev, mul_zero, sub_zero]
    rw [hg, (freeScalarField m hm).poincareRep_one, one_apply_eq_self]
    exact inner_self_ne_zero.mpr hψ0
  have hlim : Tendsto (fun a : PauliJordan.Momentum =>
      connectedTwoPoint (freeScalarField m hm) () () f f
        (FreeScalarSpatialClustering.spatialVector a)) (cocompact PauliJordan.Momentum) (𝓝 0) := by
    have h := FreeScalarSpatialClustering.spatial_weakMixing m hm ψ ψ
    have he : ∀ a : PauliJordan.Momentum,
        connectedTwoPoint (freeScalarField m hm) () () f f
          (FreeScalarSpatialClustering.spatialVector a) =
        inner ℂ ψ (FreeScalarSpatialClustering.spatialOperator m hm a ψ) -
          inner ℂ ψ (BoseFockSpace.vacuum (OneParticleSpace m hm)) *
            inner ℂ (BoseFockSpace.vacuum (OneParticleSpace m hm)) ψ := by
      intro a
      simp only [connectedTwoPoint, ← hψ]
      rw [FreeScalarCPTWightman.poincareRep_apply]
      rfl
    simp_rw [he]
    simpa only [sub_self] using
      h.sub_const (inner ℂ ψ (BoseFockSpace.vacuum (OneParticleSpace m hm)) *
        inner ℂ (BoseFockSpace.vacuum (OneParticleSpace m hm)) ψ)
  refine ⟨f, hf, h0, hlim, ?_⟩
  rintro ⟨c, hc⟩
  have hc' : Tendsto (fun _ : PauliJordan.Momentum => c) (cocompact PauliJordan.Momentum)
      (𝓝 0) := by
    simpa only [hc] using hlim
  have hc0 : c = 0 := tendsto_nhds_unique tendsto_const_nhds hc'
  exact h0 ((hc 0).trans hc0)

/-- **Control: no constant is a witness on the free theory.** -/
theorem free_constant_fails :
    ∃ f : SchwartzSpace4, ∀ c : ℂ,
      ¬ TieWitness (freeScalarField m hm) () () f f (fun _ => c) := by
  obtain ⟨f, -, -, -, hnc⟩ := free_connected_not_constant m hm
  exact ⟨f, fun c hF => hnc ⟨c, fun x => (hF.2.2 x).symm⟩⟩

/-- **Control: no witness on the free theory is constant on the open tube**, so in particular
the degenerate `F` of `tie_without_closure_degenerate` (zero on the tube) is not one. -/
theorem free_tie_witness_not_constant_on_tube :
    ∃ f : SchwartzSpace4, ∀ F : (Fin 4 → ℂ) → ℂ,
      TieWitness (freeScalarField m hm) () () f f F → ∀ c : ℂ, ¬ ∀ z ∈ cptTube, F z = c := by
  obtain ⟨f, -, -, -, hnc⟩ := free_connected_not_constant m hm
  exact ⟨f, fun F hF c hc => hnc ⟨c, hF.edge_eq_of_tube_eq hc⟩⟩

/-- **The s919 constant separates the two statements on the free theory.** It proves
today's `WightmanForwardTubeProperty`, it is analytic on the tube and continuous on the
closure, and it is not a witness of the candidate: only the boundary tie excludes it. -/
theorem s919_constant_separates :
    WightmanForwardTubeProperty (freeScalarField m hm) ∧
    AnalyticOn ℂ (fun _ : Fin 4 → ℂ => (‖(freeScalarField m hm).vacuum‖ : ℂ) ^ 2) cptTube ∧
    ContinuousOn (fun _ : Fin 4 → ℂ => (‖(freeScalarField m hm).vacuum‖ : ℂ) ^ 2)
      (closure cptTube) ∧
    ∃ f : SchwartzSpace4, ¬ TieWitness (freeScalarField m hm) () () f f
      (fun _ => (‖(freeScalarField m hm).vacuum‖ : ℂ) ^ 2) := by
  obtain ⟨f, hf⟩ := free_constant_fails m hm
  exact ⟨s919_constant_witness _, analyticOn_const, continuousOn_const, f, hf _⟩

end Free

/-! ## Checks on concrete cases -/

#check @ForwardTubeTieCandidate
#check @ForwardTubeTieBounded
#check @freeScalarField_tie
#check @TieWitness.eqOn_of_bounded

/-- The candidate at mass `1`. -/
example : ForwardTubeTieCandidate (freeScalarField 1 one_pos) := freeScalarField_tie 1 one_pos

/-- At mass `1`, the free witness evaluated at the real origin is the theory's connected
two-point function at `x = 0`. -/
example (f g : SchwartzSpace4) :
    FreeScalarFutureTubeCorrelation.correlation 1 one_pos (smearedVacuum (freeScalarField 1 one_pos) () f)
        (smearedVacuum (freeScalarField 1 one_pos) () g) (realPoint 0) =
      connectedTwoPoint (freeScalarField 1 one_pos) () () f g 0 :=
  (free_connectedTwoPoint_eq 1 one_pos f g 0).symm

/-- `(i, 0, 0, 0)` is in the tube and the origin is in its closure but not in it. -/
example : ForwardConeLaplace.timeI ∈ cptTube ∧ realPoint 0 ∈ closure cptTube ∧
    realPoint 0 ∉ cptTube := by
  refine ⟨?_, realPoint_mem_closure 0, realPoint_not_mem_cptTube 0⟩
  rw [cptTube_eq_forwardTube]
  exact ForwardConeLaplace.timeI_mem_forwardTube

/-- Mutant refuted: "the s919 constant `1` is a witness for every `f` on the free theory". -/
example (hmut : ∀ f : SchwartzSpace4,
    TieWitness (freeScalarField 1 one_pos) () () f f (fun _ => 1)) : False := by
  obtain ⟨f, hf⟩ := free_constant_fails 1 one_pos
  exact hf 1 (hmut f)

/-- Mutant refuted: the degenerate `F` of `tie_without_closure_degenerate` (zero on the
tube) is not a witness of the candidate on the free theory. -/
example : ∃ f : SchwartzSpace4, ∀ F : (Fin 4 → ℂ) → ℂ,
    (∀ z ∈ cptTube, F z = 0) → ¬ TieWitness (freeScalarField 1 one_pos) () () f f F := by
  obtain ⟨f, hf⟩ := free_tie_witness_not_constant_on_tube 1 one_pos
  exact ⟨f, fun F hz hF => hf F hF 0 hz⟩

/-- The zero-field version of the free theory is a `WightmanTheory`; its bounded
witnesses vanish on the closed tube. -/
example : ∀ F : (Fin 4 → ℂ) → ℂ,
    TieWitness (zeroField (freeScalarField 1 one_pos)) () () 0 0 F →
    (∀ z ∈ closure cptTube, ‖F z‖ ≤ 7) → F ForwardConeLaplace.timeI = 0 := by
  intro F hF hM
  refine zeroField_bounded_witness_zero _ hF hM _ (subset_closure ?_)
  rw [cptTube_eq_forwardTube]
  exact ForwardConeLaplace.timeI_mem_forwardTube

/-! ## Kernel guards -/

assert_pure_kernel cptTube
assert_pure_kernel cptTube_eq_forwardTube
assert_pure_kernel isOpen_cptTube
assert_pure_kernel smearedVacuum
assert_pure_kernel connectedTwoPoint
assert_pure_kernel TieWitness
assert_pure_kernel ForwardTubeTieCandidate
assert_pure_kernel ForwardTubeTieBounded
assert_pure_kernel ForwardTubeTieBounded.toCandidate
assert_pure_kernel realPoint_not_mem_cptTube
assert_pure_kernel approach_timeDir_mem_cptTube
assert_pure_kernel tendsto_approach_timeDir
assert_pure_kernel realPoint_mem_closure
assert_pure_kernel TieWitness.tendsto_boundary
assert_pure_kernel TieWitness.tendsto_time_approach
assert_pure_kernel TieWitness.edge_eq_of_tube_eq
assert_pure_kernel line
assert_pure_kernel line_im
assert_pure_kernel differentiable_line
assert_pure_kernel line_I
assert_pure_kernel line_ofReal
assert_pure_kernel line_mem_cptTube
assert_pure_kernel line_mem_closure
assert_pure_kernel eqOn_of_bounded
assert_pure_kernel TieWitness.eqOn_of_bounded
assert_pure_kernel eqOn_needs_boundary_agreement
assert_pure_kernel s919_constant_witness
assert_pure_kernel tie_without_closure_degenerate
assert_pure_kernel negative_energy_wave_control
assert_pure_kernel zeroField
assert_pure_kernel zeroField_smearedVacuum
assert_pure_kernel zeroField_connectedTwoPoint
assert_pure_kernel zeroField_not_isNontrivial
assert_pure_kernel zeroField_tieBounded
assert_pure_kernel zeroField_witness_edge_zero
assert_pure_kernel zeroField_bounded_witness_zero
assert_pure_kernel zeroField_s919_constant_fails
assert_pure_kernel massiveBand_subset_closedForwardCone
assert_pure_kernel integral_cutSymbol_eq_coneLaplace
assert_pure_kernel analyticOn_integral_cutSymbol
assert_pure_kernel cptTube_subset_closedFutureTube
assert_pure_kernel isClosed_closedFutureTube
assert_pure_kernel closure_cptTube_subset
assert_pure_kernel correlation_analyticOn
assert_pure_kernel correlation_continuousOn
assert_pure_kernel correlation_norm_le
assert_pure_kernel free_connectedTwoPoint_eq
assert_pure_kernel freeScalarField_tie
assert_pure_kernel freeScalarField_tieBounded
assert_pure_kernel free_bounded_witness_eq_correlation
assert_pure_kernel free_connected_not_constant
assert_pure_kernel free_constant_fails
assert_pure_kernel free_tie_witness_not_constant_on_tube
assert_pure_kernel s919_constant_separates

#print axioms correlation_analyticOn
#print axioms freeScalarField_tie
#print axioms freeScalarField_tieBounded
#print axioms eqOn_of_bounded
#print axioms eqOn_needs_boundary_agreement
#print axioms free_bounded_witness_eq_correlation
#print axioms free_connected_not_constant
#print axioms s919_constant_separates
#print axioms tie_without_closure_degenerate
#print axioms negative_energy_wave_control
#print axioms zeroField_bounded_witness_zero
#print axioms zeroField_s919_constant_fails

end PhysProof.ForwardTubeTie
