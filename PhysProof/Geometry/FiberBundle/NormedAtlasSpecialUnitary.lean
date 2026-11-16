/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Geometry.FiberBundle.NormedAtlasLegacyShape
import PhysProof.Analysis.Matrix.DeterminantDerivative
import PhysProof.Util.AssertPureKernel

/-!
# `SU(n)` membership of the glued horizontal lift on a matrix transport atlas

`NormedBaseAtlas.lean` glues chart-by-chart solutions of the horizontal ODE
`ġ = -A(γ) γ' g` into a unique horizontal section over every covered `C¹` path
(`NormedTransportAtlas.existsUnique_horizontal`), with structure group `unitary 𝔸`.
At `𝔸 := Matrix n n ℂ` under the L2 operator norm this is `U(n)`
(`UnitaryMatrixAtlas.un_existsUnique` in `NormedAtlasLegacyShape.lean`). On these
atlas types, `SU(n)` was reached only inside one chart, for one `su(2)` example
(`su2_stay`). Coefficient-grade `SU(n)`-stay for every finite `n`, in a single
trivialisation on one time interval `[0, T]` under the row-sum norm, already exists
as `MatrixHorizontalLift.exists_matrixLift_mem_specialUnitaryGroup` (with the
norm-free `matrixLift_det_one`). What this module adds is the atlas grade: several
charts glued along a path, with frame changes at the seams.

This module proves that the glued lift stays in `SU(n)` in every chart, also across
chart seams, for every finite `n`, under two hypotheses on the atlas:

* `TracelessForms B`: every chart form is traceless on its domain. The forms are
  already anti-Hermitian (a field of `OpenBaseConnection`), so this says they are
  `su(n)`-valued.
* `DetOneChanges B`: every frame change has determinant one on its overlap, so the
  transitions are `SU(n)`-valued.

## Main results (namespace `SpecialUnitaryAtlas`)

* `det_eq_of_horizontal`: inside one chart window `[c, d]`, a solution of the chart
  ODE with traceless coefficient has constant determinant (Liouville, through the
  in-house `MatrixDeterminantDerivative.hasDerivWithinAt_det_of_mulLeft`). This is
  `MatrixHorizontalLift.matrixLift_det_conserved` re-run on `[c, d]` instead of
  `[0, T]`, with the bridge from the matrix-norm derivative of the atlas ODE to the
  entrywise derivative Liouville needs (`entry`).
* `coord_det_eq`: at a seam, the determinant of the chart coordinate does not depend
  on the chart (`coord_change` and `Matrix.det_mul`).
* `chain_det_eq`, `isHorizontal_det_eq`, `gluedLift_det_eq`: determinant
  conservation along a whole horizontal section, read in any chart at the start and
  any chart at the end, by induction over a finite chart itinerary.
* `IsDetOne`, `isDetOne_iff_exists`, `isHorizontal_isDetOne`: the determinant-one
  condition is a chart-independent predicate on fibre points, and horizontal
  sections preserve it.
* `isHorizontal_mem_specialUnitaryGroup` and `su_existsUnique`: the `SU(n)`
  counterpart of `un_existsUnique`. From a determinant-one start, the unique
  horizontal lift lies in `Matrix.specialUnitaryGroup n ℂ` in every chart that
  contains the base point, at every time. `su_existsUnique` keeps the `∃!` shape of
  `un_existsUnique` with an `SU(n)` conjunct inside, so its uniqueness ranges over
  sections that are also in `SU(n)`; `su_existsUnique_horizontal` states uniqueness
  among all horizontal sections and `SU(n)` membership of every one of them.
* `trace_fderiv_mul_star_eq_zero`, `trace_gaugeForm`, `ofFrames_tracelessForms`,
  `ofFrames_detOneChanges`: a unitary frame with constant determinant has traceless
  Maurer–Cartan term `tr(du · u*) = 0` (Liouville run backwards along a line), so an
  atlas built by `NormedTransportAtlas.ofFrames` from a traceless global form and
  determinant-one frames satisfies both hypotheses.

## Examples and controls

* `SU2SeamExample`: a two-chart `SU(2)` atlas over `ℝ⁴`. The global form is the
  nonzero, noncommuting, traceless `su(2)` four-form `UnitaryMatrixAtlas.connection`;
  the lower chart uses the identity frame and the upper chart the rotating frame
  `u(x) = cos x₀ · 1 + sin x₀ · iσ_z = diag(e^{ix₀}, e^{-ix₀})`. The frame change
  is nonconstant on the overlap (`change_nonconstant`), the four-coordinate path is
  covered but lies in no single chart (`covers`, `no_single_chart`), and from every
  `SU(2)` start the unique lift stays in `SU(2)` in both charts
  (`su2_seam_existsUnique`). `det_across_seam` reads the determinant in the lower
  chart at `t = 0` and in the upper chart at `t = 1`.
* `TraceMutant` (drop `TracelessForms`): the form `v ↦ v₀ · i·1`, anti-Hermitian
  with trace `2i v₀`, on a one-chart atlas whose frame change is the identity. Every
  horizontal section leaves `SU(2)` at some time (`leaves_specialUnitaryGroup`), and
  the one from `1 ∈ SU(2)` exists (`leaves_from_one`).
* `DetMutant` (drop `DetOneChanges`): the traceless `su(2)` form with the constant
  frame change `diag(-1, 1)` of determinant `-1`. Every other hypothesis of
  `isHorizontal_mem_specialUnitaryGroup` holds (`tracelessForms`, `covers`,
  `hypotheses_inhabited`), but for every section there is a time and a chart in
  which it is not in `SU(2)` (`conclusion_fails`), because the two chart
  determinants differ by a sign on the overlap (`coord_det`).
* `StartMutant` (drop the determinant-one start): on the `SU(2)` seam atlas, with
  both atlas hypotheses in force, the horizontal section from
  `diag(-1, 1) ∈ U(2) \ SU(2)` is not in `SU(2)` at `t = 0` (`drop_start_refuted`).

## What this does not prove

* It closes no sorry and edits no existing declaration. It does not touch the legacy
  `horizontalLift_exists_unconditional` or `horizontalLift_unique`. It is additive
  evidence for option (B) of the open decision s920-horizontal-lift-restatement.
* The structure group of the atlas stays `U(n)`. The `SU(n)` statements are read
  through the `U(n)` coordinates: `IsDetOne` is a chart-independent predicate on the
  `U(n)` fibres, not a separate atlas with `SU(n)`-valued fibres.
* The matrix norm is the scoped L2 operator norm, as in `un_existsUnique`. The
  determinant statements themselves are entrywise and do not depend on the norm, but
  the atlas type needs one normed structure on `Matrix n n ℂ`.
* The base is a real normed space, not a manifold; forms and frames are analytic
  (`ContDiffOn ℝ ⊤`). Paths are `C¹` on a compact interval.
* The general theorems hold for every finite `n`; the only atlas built is `SU(2)`.
  No atlas with `n ≥ 3` is constructed here (the `Fin 3` `example` checks only that
  the instances resolve).
* `TracelessForms` and `DetOneChanges` are atlas-wide. Only their values along the
  path and at the seam points are used; weaker path-level forms are not stated.
-/
set_option autoImplicit false
noncomputable section
open Set

namespace PhysProof.UnitaryBundleLift

namespace SpecialUnitaryAtlas
open scoped Matrix.Norms.L2Operator

/-! ## Determinant conservation on a matrix transport atlas -/

section Generic
variable {n : Type*} [Fintype n] [DecidableEq n]

/-- Entry extraction as a continuous real-linear map on `Matrix n n ℂ` with the L2
operator norm (its topology is the product topology). This is the bridge from the
matrix-valued derivative of the atlas ODE to the entrywise derivative that the
Liouville formula takes. -/
def entry (i j : n) : Matrix n n ℂ →L[ℝ] ℂ :=
  ⟨Matrix.entryLinearMap ℝ ℂ i j, (continuous_apply j).comp (continuous_apply i)⟩

omit [Fintype n] [DecidableEq n] in
@[simp] theorem entry_apply (i j : n) (M : Matrix n n ℂ) : entry i j M = M i j := rfl

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]

/-- **Liouville on a chart window.** If the pulled-back coefficient `A(γ t) γ'(t)` is
traceless on `[c, d)`, every solution of the chart ODE `ġ = -A(γ) γ' g` on `[c, d]`
has constant determinant there. Same mechanism as
`MatrixHorizontalLift.matrixLift_det_conserved` (`d/dt det g = tr(-A) det g = 0` and
mean-value constancy), on a window that need not start at `0`. -/
theorem det_eq_of_horizontal (P : OpenBaseConnection E (Matrix n n ℂ)) {c d : ℝ}
    (γ : BaseIntervalPath E c d)
    (htr : ∀ t ∈ Ico c d, Matrix.trace (P.along γ t) = 0)
    {g : ℝ → Matrix n n ℂ} (hg : P.Horizontal γ g) :
    ∀ t ∈ Icc c d, (g t).det = (g c).det := by
  have hcont : ContinuousOn g (Icc c d) := HasDerivWithinAt.continuousOn hg
  refine constant_of_has_deriv_right_zero
    (MatrixDeterminantDerivative.continuousOn_det g (Icc c d)
      (fun i j => (entry i j).continuous.comp_continuousOn hcont)) ?_
  intro t ht
  have hentry : ∀ i j, HasDerivWithinAt (fun τ => g τ i j)
      (((-(P.along γ t)) * g t) i j) (Ici t) t := by
    intro i j
    have h := (entry i j).hasFDerivAt.comp_hasDerivWithinAt t
      ((hg t (Ico_subset_Icc_self ht)).mono_of_mem_nhdsWithin (Icc_mem_nhdsGE_of_mem ht))
    rw [neg_mul]
    exact h
  have h := MatrixDeterminantDerivative.hasDerivWithinAt_det_of_mulLeft
    (𝕜 := ℝ) g (-(P.along γ t)) (Ici t) t hentry
  rwa [Matrix.trace_neg, htr t ht, neg_zero, zero_mul] at h

variable {F : E → Type*} {ι : Type*}

/-- Every chart form is traceless on its chart domain. Together with the
anti-Hermitian field of `OpenBaseConnection`, the forms are `su(n)`-valued. -/
def TracelessForms (B : NormedTransportAtlas E (Matrix n n ℂ) F ι) : Prop :=
  ∀ i, ∀ x ∈ (B.connection i).domain, ∀ v, Matrix.trace ((B.connection i).form x v) = 0

/-- Every frame change has determinant one on its overlap: the transitions are
`SU(n)`-valued. -/
def DetOneChanges (B : NormedTransportAtlas E (Matrix n n ℂ) F ι) : Prop :=
  ∀ i j, ∀ x ∈ (B.connection i).domain ∩ (B.connection j).domain,
    ((B.change i j).val x).det = 1

/-- The determinant-one condition on a fibre point: `z` has determinant one in every
chart whose domain contains `x`. Under `DetOneChanges` one chart suffices
(`isDetOne_iff_exists`). -/
def IsDetOne (B : NormedTransportAtlas E (Matrix n n ℂ) F ι) (x : E) (z : F x) : Prop :=
  ∀ i, x ∈ (B.connection i).domain → ((B.coord i x z : Matrix n n ℂ)).det = 1

variable (B : NormedTransportAtlas E (Matrix n n ℂ) F ι)

/-- **Seam step.** With determinant-one frame changes, the determinant of a fibre
point's chart coordinate is the same in every chart containing the base point. -/
theorem coord_det_eq (hB : DetOneChanges B) {i j : ι} {x : E}
    (hx : x ∈ (B.connection i).domain ∩ (B.connection j).domain) (z : F x) :
    ((B.coord j x z : Matrix n n ℂ)).det = ((B.coord i x z : Matrix n n ℂ)).det := by
  rw [B.coord_change i j x hx z, Matrix.det_mul, hB i j x hx, one_mul]

/-- The determinant-one condition is chart-independent: one chart at `x` decides it. -/
theorem isDetOne_iff_exists (hB : DetOneChanges B) {x : E} {i : ι}
    (hi : x ∈ (B.connection i).domain) (z : F x) :
    IsDetOne B x z ↔ ((B.coord i x z : Matrix n n ℂ)).det = 1 :=
  ⟨fun h => h i hi, fun h _ hj => (coord_det_eq B hB ⟨hi, hj⟩ z).trans h⟩

/-- **Window step.** Along one chart piece `[c, d]` of a horizontal section, the
determinant of the coordinate in the piece's chart is the same at both ends. -/
theorem piece_det_eq (htr : TracelessForms B) {a b : ℝ} {γ : BaseIntervalPath E a b}
    {f : (t : Icc a b) → F (γ.pos t)} (hf : B.IsHorizontal γ f) {c d : ℝ}
    (p : B.Piece γ c d) (hc : c ∈ Icc a b) (hd : d ∈ Icc a b) :
    ((B.coord p.chart (γ.pos d) (f ⟨d, hd⟩) : Matrix n n ℂ)).det =
      ((B.coord p.chart (γ.pos c) (f ⟨c, hc⟩) : Matrix n n ℂ)).det := by
  obtain ⟨g, hg, heq⟩ := hf p
  have h1 : ((B.coord p.chart (γ.pos d) (f ⟨d, hd⟩) : Matrix n n ℂ)) = g d :=
    heq d ⟨p.ordered, le_rfl⟩
  have h2 : ((B.coord p.chart (γ.pos c) (f ⟨c, hc⟩) : Matrix n n ℂ)) = g c :=
    heq c ⟨le_rfl, p.ordered⟩
  rw [h1, h2]
  exact det_eq_of_horizontal _ _
    (fun t ht => htr _ _ (p.contains t (Ico_subset_Icc_self ht)) _) hg d ⟨p.ordered, le_rfl⟩

/-- **Determinant conservation along an itinerary.** For a horizontal section and a
finite chart itinerary from `c` to `d`, the determinant of the coordinate at `d` in
any chart `j` containing `γ d` equals the determinant at `c` in any chart `i`
containing `γ c`. Induction on the itinerary: the window step inside each piece, the
seam step at each chart switch. -/
theorem chain_det_eq (htr : TracelessForms B) (hB : DetOneChanges B) {a b : ℝ}
    {γ : BaseIntervalPath E a b} {f : (t : Icc a b) → F (γ.pos t)} (hf : B.IsHorizontal γ f)
    {c d : ℝ} (q : B.Itinerary γ c d) :
    ∀ (hc : c ∈ Icc a b) (hd : d ∈ Icc a b) (i j : ι),
      γ.pos c ∈ (B.connection i).domain → γ.pos d ∈ (B.connection j).domain →
      ((B.coord j (γ.pos d) (f ⟨d, hd⟩) : Matrix n n ℂ)).det =
        ((B.coord i (γ.pos c) (f ⟨c, hc⟩) : Matrix n n ℂ)).det := by
  induction q with
  | nil =>
    intro hc hd i j hi hj
    exact coord_det_eq B hB ⟨hi, hj⟩ _
  | @cons c e d p q ih =>
    intro hc hd i j hi hj
    have he : e ∈ Icc a b := ⟨p.lower.trans p.ordered, p.upper⟩
    have hpe : γ.pos e ∈ (B.connection p.chart).domain := p.contains e ⟨p.ordered, le_rfl⟩
    have hpc : γ.pos c ∈ (B.connection p.chart).domain := p.contains c ⟨le_rfl, p.ordered⟩
    rw [ih he hd p.chart j hpe hj, piece_det_eq B htr hf p hc he,
      coord_det_eq B hB ⟨hi, hpc⟩]

/-- **Determinant conservation across chart seams** for every horizontal section over
a covered path: the coordinate determinant at time `t`, read in any chart at `γ t`,
equals the coordinate determinant at the start, read in any chart at `γ a`. -/
theorem isHorizontal_det_eq (htr : TracelessForms B) (hB : DetOneChanges B) {a b : ℝ}
    (hab : a ≤ b) (γ : BaseIntervalPath E a b) (hcover : B.Covers γ)
    {f : (t : Icc a b) → F (γ.pos t)} (hf : B.IsHorizontal γ f) (t : Icc a b) (i j : ι)
    (hi : γ.pos a ∈ (B.connection i).domain) (hj : γ.pos t ∈ (B.connection j).domain) :
    ((B.coord j (γ.pos t) (f t) : Matrix n n ℂ)).det =
      ((B.coord i (γ.pos a) (f ⟨a, le_rfl, hab⟩) : Matrix n n ℂ)).det := by
  obtain ⟨q⟩ := B.exists_itinerary γ hab hcover
  obtain ⟨r⟩ := q.exists_prefix t t.2.1 t.2.2
  exact chain_det_eq B htr hB hf r ⟨le_rfl, hab⟩ t.2 i j hi hj

/-- **The glued lift conserves the determinant.** For every itinerary `q` (no cover
hypothesis: the itinerary supplies the charts), `gluedLift` keeps the coordinate
determinant of its starting point, read in any charts at both ends. -/
theorem gluedLift_det_eq (htr : TracelessForms B) (hB : DetOneChanges B) {a b : ℝ}
    (γ : BaseIntervalPath E a b) (q : B.Itinerary γ a b) (z : F (γ.pos a)) (t : Icc a b)
    (i j : ι) (hi : γ.pos a ∈ (B.connection i).domain)
    (hj : γ.pos t ∈ (B.connection j).domain) :
    ((B.coord j (γ.pos t) (B.gluedLift γ q z t) : Matrix n n ℂ)).det =
      ((B.coord i (γ.pos a) z : Matrix n n ℂ)).det := by
  obtain ⟨r⟩ := q.exists_prefix t t.2.1 t.2.2
  have h := chain_det_eq B htr hB (B.gluedLift_horizontal γ q z) r ⟨le_rfl, q.ordered⟩ t.2
    i j hi hj
  rwa [B.gluedLift_initial γ q z] at h

/-- Horizontal sections over a covered path preserve the chart-independent
determinant-one condition. -/
theorem isHorizontal_isDetOne (htr : TracelessForms B) (hB : DetOneChanges B) {a b : ℝ}
    (hab : a ≤ b) (γ : BaseIntervalPath E a b) (hcover : B.Covers γ)
    {f : (t : Icc a b) → F (γ.pos t)} (hf : B.IsHorizontal γ f)
    (h0 : IsDetOne B (γ.pos a) (f ⟨a, le_rfl, hab⟩)) (t : Icc a b) :
    IsDetOne B (γ.pos t) (f t) := by
  obtain ⟨i, hi⟩ := hcover a ⟨le_rfl, hab⟩
  intro j hj
  rw [isHorizontal_det_eq B htr hB hab γ hcover hf t i j hi hj]
  exact h0 i hi

/-- **`SU(n)` membership of every horizontal section.** Over a covered path, a
horizontal section whose start has determinant one in some chart lies in
`Matrix.specialUnitaryGroup n ℂ` in every chart containing the base point, at every
time. The unitary half is the codomain of the coordinates; the determinant half is
`isHorizontal_det_eq`. -/
theorem isHorizontal_mem_specialUnitaryGroup (htr : TracelessForms B) (hB : DetOneChanges B)
    {a b : ℝ} (hab : a ≤ b) (γ : BaseIntervalPath E a b) (hcover : B.Covers γ)
    {f : (t : Icc a b) → F (γ.pos t)} (hf : B.IsHorizontal γ f)
    (h0 : ∃ i, γ.pos a ∈ (B.connection i).domain ∧
      ((B.coord i (γ.pos a) (f ⟨a, le_rfl, hab⟩) : Matrix n n ℂ)).det = 1)
    (t : Icc a b) (j : ι) (hj : γ.pos t ∈ (B.connection j).domain) :
    ((B.coord j (γ.pos t) (f t) : Matrix n n ℂ)) ∈ Matrix.specialUnitaryGroup n ℂ := by
  obtain ⟨i, hi, h1⟩ := h0
  exact Matrix.mem_specialUnitaryGroup_iff.mpr ⟨(B.coord j (γ.pos t) (f t)).2,
    (isHorizontal_det_eq B htr hB hab γ hcover hf t i j hi hj).trans h1⟩

/-- **`SU(n)` existence and uniqueness** (the `SU(n)` counterpart of
`UnitaryMatrixAtlas.un_existsUnique`). Over a covered path in an atlas with traceless
forms and determinant-one frame changes, from a start of determinant one there is
exactly one horizontal section with that start that lies in `SU(n)` in every chart
at every time. Uniqueness among all horizontal sections, `SU(n)` or not, is
`un_existsUnique`; `isHorizontal_mem_specialUnitaryGroup` shows that every one of
them is in `SU(n)`, so the `SU(n)` clause excludes no horizontal section. The two
facts are packaged in one statement as `su_existsUnique_horizontal`. -/
theorem su_existsUnique (htr : TracelessForms B) (hB : DetOneChanges B) {a b : ℝ}
    (hab : a ≤ b) (γ : BaseIntervalPath E a b) (hcover : B.Covers γ) (z : F (γ.pos a))
    (hz : ∃ i, γ.pos a ∈ (B.connection i).domain ∧
      ((B.coord i (γ.pos a) z : Matrix n n ℂ)).det = 1) :
    ∃! f : (t : Icc a b) → F (γ.pos t), (B.IsHorizontal γ f ∧ f ⟨a, le_rfl, hab⟩ = z) ∧
      ∀ (t : Icc a b) (j : ι), γ.pos t ∈ (B.connection j).domain →
        ((B.coord j (γ.pos t) (f t) : Matrix n n ℂ)) ∈ Matrix.specialUnitaryGroup n ℂ := by
  obtain ⟨f, hf, huniq⟩ := B.existsUnique_horizontal γ hab hcover z
  refine ⟨f, ⟨hf, isHorizontal_mem_specialUnitaryGroup B htr hB hab γ hcover hf.1 ?_⟩,
    fun f' hf' => huniq f' hf'.1⟩
  obtain ⟨i, hi, h1⟩ := hz
  exact ⟨i, hi, by rw [hf.2]; exact h1⟩

/-- **Uniqueness among all horizontal sections, and every one in `SU(n)`.** Over a
covered path in an atlas with traceless forms and determinant-one frame changes,
from a start `z` of determinant one: there is exactly one horizontal section with
start `z`, where uniqueness ranges over all horizontal sections, `SU(n)` or not
(`NormedTransportAtlas.existsUnique_horizontal`); and every horizontal section with
start `z` lies in `Matrix.specialUnitaryGroup n ℂ` in every chart containing the base
point, at every time (`isHorizontal_mem_specialUnitaryGroup`). The first conjunct
uses only the cover; the trace, frame-change and determinant hypotheses act in the
second. -/
theorem su_existsUnique_horizontal (htr : TracelessForms B) (hB : DetOneChanges B)
    {a b : ℝ} (hab : a ≤ b) (γ : BaseIntervalPath E a b) (hcover : B.Covers γ)
    (z : F (γ.pos a))
    (hz : ∃ i, γ.pos a ∈ (B.connection i).domain ∧
      ((B.coord i (γ.pos a) z : Matrix n n ℂ)).det = 1) :
    (∃! f : (t : Icc a b) → F (γ.pos t), B.IsHorizontal γ f ∧ f ⟨a, le_rfl, hab⟩ = z) ∧
      ∀ f : (t : Icc a b) → F (γ.pos t), B.IsHorizontal γ f → f ⟨a, le_rfl, hab⟩ = z →
        ∀ (t : Icc a b) (j : ι), γ.pos t ∈ (B.connection j).domain →
          ((B.coord j (γ.pos t) (f t) : Matrix n n ℂ)) ∈
            Matrix.specialUnitaryGroup n ℂ := by
  refine ⟨B.existsUnique_horizontal γ hab hcover z, fun f hf hfz t j hj => ?_⟩
  obtain ⟨i, hi, h1⟩ := hz
  exact isHorizontal_mem_specialUnitaryGroup B htr hB hab γ hcover hf
    ⟨i, hi, by rw [hfz]; exact h1⟩ t j hj

end Generic

/-! ## Atlases built from frames: when both hypotheses hold automatically -/

section Frames
variable {n : Type*} [Fintype n] [DecidableEq n]
  {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]

/-- **A frame of constant determinant has traceless Maurer–Cartan term.** If
`det (u y)` does not depend on `y`, then `tr (du_x(v) · u(x)*) = 0`. Proof: Liouville
along the line `τ ↦ u(x + τ v)`, whose derivative at `0` is
`(du_x(v) u(x)*) · u(x)`. The determinant is constant, so
`0 = tr (du_x(v) u(x)*) · det u(x)`, and `det u(x) ≠ 0` because `u(x)` is unitary. -/
theorem trace_fderiv_mul_star_eq_zero (u : BaseUnitaryFrame E (Matrix n n ℂ)) (x : E)
    (hdet : ∀ y, (u.val y).det = (u.val x).det) (v : E) :
    Matrix.trace (fderiv ℝ u.val x v * star (u.val x)) = 0 := by
  set X := fderiv ℝ u.val x v * star (u.val x) with hXdef
  let g : ℝ → Matrix n n ℂ := fun τ => u.val (x + τ • v)
  have hline : HasDerivAt (fun τ : ℝ => x + τ • v) v 0 := by
    simpa using ((hasDerivAt_id (0 : ℝ)).smul_const v).const_add x
  have hg : HasDerivAt g (fderiv ℝ u.val x v) 0 := by
    have h := (u.hasFDerivAt (x + (0 : ℝ) • v)).comp_hasDerivAt (0 : ℝ) hline
    rw [zero_smul, add_zero] at h
    exact h
  have hg0 : g 0 = u.val x := by simp [g]
  have hX : fderiv ℝ u.val x v = X * g 0 := by
    rw [hg0, hXdef, mul_assoc, Unitary.star_mul_self_of_mem (u.mem_unitary x), mul_one]
  have hentry : ∀ i j, HasDerivAt (fun τ => g τ i j) ((X * g 0) i j) 0 := by
    intro i j
    rw [← hX]
    exact (entry i j).hasFDerivAt.comp_hasDerivAt 0 hg
  have h := MatrixDeterminantDerivative.hasDerivAt_det_of_mulLeft (𝕜 := ℝ) g X 0 hentry
  have hconst : (fun τ => (g τ).det) = fun _ => (u.val x).det := funext fun τ => hdet _
  rw [hconst, hg0] at h
  have h0 := h.unique (hasDerivAt_const (0 : ℝ) (u.val x).det)
  have hne : (u.val x).det ≠ 0 := by
    have h1 : (u.val x).det * (star (u.val x)).det = 1 := by
      rw [← Matrix.det_mul, Unitary.mul_star_self_of_mem (u.mem_unitary x), Matrix.det_one]
    exact left_ne_zero_of_mul_eq_one h1
  exact (mul_eq_zero.mp h0).resolve_right hne

/-- A gauge transformation by a frame of constant determinant preserves the trace
of the connection form. -/
theorem trace_gaugeForm (u : BaseUnitaryFrame E (Matrix n n ℂ))
    (P : OpenBaseConnection E (Matrix n n ℂ)) (x : E)
    (hdet : ∀ y, (u.val y).det = (u.val x).det) (v : E) :
    Matrix.trace (u.gaugeForm P x v) = Matrix.trace (P.form x v) := by
  rw [BaseUnitaryFrame.gaugeForm_apply, sub_mul, Matrix.trace_sub,
    trace_fderiv_mul_star_eq_zero u x hdet v, sub_zero, mul_assoc, Matrix.trace_mul_comm,
    mul_assoc, Unitary.star_mul_self_of_mem (u.mem_unitary x), mul_one]

variable {ι : Type*}

/-- An `ofFrames` atlas built from a traceless global form and frames of constant
determinant has traceless chart forms. -/
theorem ofFrames_tracelessForms (P : OpenBaseConnection E (Matrix n n ℂ))
    (hP : P.domain = univ) (hPtr : ∀ x v, Matrix.trace (P.form x v) = 0)
    (u : ι → BaseUnitaryFrame E (Matrix n n ℂ))
    (hu : ∀ i x y, ((u i).val x).det = ((u i).val y).det)
    (U : ι → Set E) (hU : ∀ i, IsOpen (U i)) :
    TracelessForms (NormedTransportAtlas.ofFrames P hP u U hU) := by
  intro i x _ v
  change Matrix.trace ((u i).gaugeForm P x v) = 0
  rw [trace_gaugeForm (u i) P x (fun y => hu i y x), hPtr]

/-- The frame changes of an `ofFrames` atlas are `u_j · u_i*`, with determinant
`det u_j · conj (det u_i)`. -/
theorem ofFrames_change_det (P : OpenBaseConnection E (Matrix n n ℂ))
    (hP : P.domain = univ) (u : ι → BaseUnitaryFrame E (Matrix n n ℂ))
    (U : ι → Set E) (hU : ∀ i, IsOpen (U i)) (i j : ι) (x : E) :
    (((NormedTransportAtlas.ofFrames P hP u U hU).change i j).val x).det =
      ((u j).val x).det * star ((u i).val x).det := by
  change ((u j).val x * star ((u i).val x)).det = _
  rw [Matrix.det_mul, Matrix.star_eq_conjTranspose, Matrix.det_conjTranspose]

/-- An `ofFrames` atlas built from determinant-one frames has determinant-one frame
changes. -/
theorem ofFrames_detOneChanges (P : OpenBaseConnection E (Matrix n n ℂ))
    (hP : P.domain = univ) (u : ι → BaseUnitaryFrame E (Matrix n n ℂ))
    (hu : ∀ i x, ((u i).val x).det = 1)
    (U : ι → Set E) (hU : ∀ i, IsOpen (U i)) :
    DetOneChanges (NormedTransportAtlas.ofFrames P hP u U hU) := by
  intro i j x _
  rw [ofFrames_change_det, hu, hu, star_one, one_mul]

end Frames

/-- Instance check: the `SU(n)` theorem applies at `n = 3` (no `SU(3)` atlas is built
here). -/
example {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] {F : E → Type*} {ι : Type*}
    (B : NormedTransportAtlas E (Matrix (Fin 3) (Fin 3) ℂ) F ι) (htr : TracelessForms B)
    (hB : DetOneChanges B) (γ : BaseIntervalPath E 0 1) (hcover : B.Covers γ)
    (z : F (γ.pos 0)) (hz : ∃ i, γ.pos 0 ∈ (B.connection i).domain ∧
      ((B.coord i (γ.pos 0) z : Matrix (Fin 3) (Fin 3) ℂ)).det = 1) :
    ∃! f : (t : Icc (0 : ℝ) 1) → F (γ.pos t),
      (B.IsHorizontal γ f ∧ f ⟨0, le_rfl, zero_le_one⟩ = z) ∧
      ∀ (t : Icc (0 : ℝ) 1) (j : ι), γ.pos t ∈ (B.connection j).domain →
        ((B.coord j (γ.pos t) (f t) : Matrix (Fin 3) (Fin 3) ℂ)) ∈
          Matrix.specialUnitaryGroup (Fin 3) ℂ :=
  su_existsUnique B htr hB zero_le_one γ hcover z hz

/-! ## A two-chart `SU(2)` atlas over `ℝ⁴` with a nonconstant frame change -/

namespace SU2SeamExample
open UnitaryMatrixAtlas

/-- The base `ℝ⁴ = Fin 4 → ℝ`. -/
abbrev Base := NormedBaseExample.Base

theorem Z_mul_Z : Z * Z = -1 := by
  ext i j; fin_cases i <;> fin_cases j <;> simp [Z, Matrix.mul_apply, Fin.sum_univ_two]

/-- The rotating frame `u(x) = cos x₀ · 1 + sin x₀ · iσ_z = diag(e^{ix₀}, e^{-ix₀})`. -/
def rotVal (x : Base) : M2 := Real.cos (x 0) • (1 : M2) + Real.sin (x 0) • Z

theorem star_rotVal (x : Base) :
    star (rotVal x) = Real.cos (x 0) • (1 : M2) - Real.sin (x 0) • Z := by
  simp [rotVal, star_add, star_smul, Z_anti, sub_eq_add_neg]

theorem rotVal_mem_unitary (x : Base) : rotVal x ∈ unitary M2 := by
  have hcs := Real.cos_sq_add_sin_sq (x 0)
  rw [Unitary.mem_iff, star_rotVal]
  constructor
  · simp only [rotVal, sub_mul, mul_add, smul_mul_smul_comm, one_mul, mul_one, Z_mul_Z]
    match_scalars <;> nlinarith
  · simp only [rotVal, add_mul, mul_sub, smul_mul_smul_comm, one_mul, mul_one, Z_mul_Z]
    match_scalars <;> nlinarith

theorem rotVal_det (x : Base) : (rotVal x).det = 1 := by
  rw [Matrix.det_fin_two]
  simp [rotVal, Z, -Complex.ofReal_cos, -Complex.ofReal_sin]
  apply Complex.ext <;> simp [-Complex.ofReal_cos, -Complex.ofReal_sin] <;>
    nlinarith [Real.cos_sq_add_sin_sq (x 0)]

theorem rotVal_smooth : ContDiff ℝ ⊤ rotVal := by
  unfold rotVal
  fun_prop

/-- The rotating `SU(2)` frame as a `BaseUnitaryFrame`. -/
def rotFrame : BaseUnitaryFrame Base M2 := ⟨rotVal, rotVal_mem_unitary, rotVal_smooth⟩

/-- Lower chart: identity frame. Upper chart: the rotating frame. -/
def frames : Bool → BaseUnitaryFrame Base M2
  | false => .identity
  | true => rotFrame

theorem frames_det (i : Bool) (x : Base) : ((frames i).val x).det = 1 := by
  cases i
  · exact Matrix.det_one
  · exact rotVal_det x

/-- The two-chart `SU(2)` atlas over `ℝ⁴`: the traceless `su(2)` four-form, regauged
by `frames` on the two half-spaces `x₀ < 3/4` and `x₀ > 1/4`. -/
def atlas : NormedTransportAtlas Base M2 (fun _ => unitary M2) Bool :=
  .ofFrames UnitaryMatrixAtlas.connection rfl frames FourDimAtlasExample.domain
    FourDimAtlasExample.domain_open

theorem connection_traceless (x v : Base) :
    Matrix.trace (UnitaryMatrixAtlas.connection.form x v) = 0 := by
  simp [UnitaryMatrixAtlas.connection, Matrix.trace_sum, Matrix.trace_smul, generator_trace]

theorem tracelessForms : TracelessForms atlas :=
  ofFrames_tracelessForms _ rfl connection_traceless frames
    (fun i x y => by rw [frames_det, frames_det]) _ _

theorem detOneChanges : DetOneChanges atlas :=
  ofFrames_detOneChanges _ rfl frames frames_det _ _

theorem covers : atlas.Covers NormedBaseExample.path := by
  intro t _
  by_cases h : t < 3 / 4
  · exact ⟨false, by change t ^ 1 < 3 / 4; linarith⟩
  · exact ⟨true, by change 1 / 4 < t ^ 1; linarith⟩

/-- Neither chart contains the whole four-coordinate path, so every horizontal
section crosses a seam. -/
theorem no_single_chart (i : Bool) :
    ¬ (atlas.connection i).Contains NormedBaseExample.path := by
  intro h
  cases i
  · have := h (show (1 : ℝ) ∈ Icc 0 1 by norm_num)
    norm_num [atlas, NormedTransportAtlas.ofFrames, OpenBaseConnection.onDomain,
      NormedBaseExample.path, FourDimAtlasExample.domain] at this
  · have := h (show (0 : ℝ) ∈ Icc 0 1 by norm_num)
    norm_num [atlas, NormedTransportAtlas.ofFrames, OpenBaseConnection.onDomain,
      NormedBaseExample.path, FourDimAtlasExample.domain] at this

theorem change_val (x : Base) : (atlas.change false true).val x = rotVal x := by
  change rotVal x * star (1 : M2) = rotVal x
  rw [star_one, mul_one]

/-- The frame change from the lower to the upper chart is nonconstant on the
overlap: it differs at the two overlap points with all coordinates `1/3` and `1/2`. -/
theorem change_nonconstant :
    (fun _ => 1 / 3 : Base) ∈ (atlas.connection false).domain ∩ (atlas.connection true).domain ∧
    (fun _ => 1 / 2 : Base) ∈ (atlas.connection false).domain ∩ (atlas.connection true).domain ∧
    (atlas.change false true).val (fun _ => 1 / 3) ≠
      (atlas.change false true).val (fun _ => 1 / 2) := by
  refine ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ?_⟩
  · change (1 / 3 : ℝ) < 3 / 4; norm_num
  · change (1 / 4 : ℝ) < 1 / 3; norm_num
  · change (1 / 2 : ℝ) < 3 / 4; norm_num
  · change (1 / 4 : ℝ) < 1 / 2; norm_num
  rw [change_val, change_val]
  intro h
  have h00 := congrArg (fun M : M2 => (M 0 0).im) h
  simp [rotVal, Z, -Complex.ofReal_cos, -Complex.ofReal_sin] at h00
  have hlt : Real.sin (1 / 3) < Real.sin (1 / 2) :=
    Real.sin_lt_sin_of_lt_of_le_pi_div_two (by linarith [Real.pi_gt_three])
      (by linarith [Real.pi_gt_three]) (by norm_num)
  linarith

/-- An `SU(2)` start, read in the lower chart at `path.pos 0`. -/
theorem start_det (z : unitary M2) (hz : (z : M2).det = 1) :
    ∃ i, NormedBaseExample.path.pos 0 ∈ (atlas.connection i).domain ∧
      ((atlas.coord i (NormedBaseExample.path.pos 0) z : M2)).det = 1 :=
  ⟨false, by change (0 : ℝ) ^ 1 < 3 / 4; norm_num,
    by change ((1 : M2) * (z : M2)).det = 1; rw [one_mul, hz]⟩

/-- **`SU(2)` across a seam.** On the two-chart atlas, from every `SU(2)` start the
unique horizontal lift along the four-coordinate path lies in `SU(2)` in both charts
at every time. -/
theorem su2_seam_existsUnique (z : unitary M2) (hz : (z : M2).det = 1) :
    ∃! f : (t : Icc (0 : ℝ) 1) → unitary M2,
      (atlas.IsHorizontal NormedBaseExample.path f ∧ f ⟨0, le_rfl, zero_le_one⟩ = z) ∧
      ∀ (t : Icc (0 : ℝ) 1) (j : Bool),
        NormedBaseExample.path.pos t ∈ (atlas.connection j).domain →
        ((atlas.coord j (NormedBaseExample.path.pos t) (f t) : M2)) ∈
          Matrix.specialUnitaryGroup (Fin 2) ℂ :=
  su_existsUnique atlas tracelessForms detOneChanges zero_le_one _ covers z (start_det z hz)

/-- The determinant of the glued lift, read in the upper chart at `t = 1` (which
only the upper chart contains), equals the starting determinant read in the lower
chart at `t = 0` (which only the lower chart contains). -/
theorem det_across_seam (q : atlas.Itinerary NormedBaseExample.path 0 1) (z : unitary M2) :
    ((atlas.coord true (NormedBaseExample.path.pos 1)
        (atlas.gluedLift NormedBaseExample.path q z ⟨1, zero_le_one, le_rfl⟩) : M2)).det =
      ((atlas.coord false (NormedBaseExample.path.pos 0) z : M2)).det := by
  have h0 : NormedBaseExample.path.pos 0 ∈ (atlas.connection false).domain := by
    change (0 : ℝ) ^ 1 < 3 / 4; norm_num
  have h1 : NormedBaseExample.path.pos 1 ∈ (atlas.connection true).domain := by
    change (1 / 4 : ℝ) < 1 ^ 1; norm_num
  exact gluedLift_det_eq atlas tracelessForms detOneChanges NormedBaseExample.path q z
    ⟨1, zero_le_one, le_rfl⟩ false true h0 h1

example : Nonempty (atlas.Itinerary NormedBaseExample.path 0 1) :=
  atlas.exists_itinerary NormedBaseExample.path zero_le_one covers

/-- The identity start: the unique lift from `1 ∈ SU(2)` stays in `SU(2)`. -/
example : ∃! f : (t : Icc (0 : ℝ) 1) → unitary M2,
    (atlas.IsHorizontal NormedBaseExample.path f ∧ f ⟨0, le_rfl, zero_le_one⟩ = 1) ∧
    ∀ (t : Icc (0 : ℝ) 1) (j : Bool),
      NormedBaseExample.path.pos t ∈ (atlas.connection j).domain →
      ((atlas.coord j (NormedBaseExample.path.pos t) (f t) : M2)) ∈
        Matrix.specialUnitaryGroup (Fin 2) ℂ :=
  su2_seam_existsUnique 1 Matrix.det_one

/-- The packaged form on the seam atlas: uniqueness among all horizontal sections
from an `SU(2)` start, and every one of them in `SU(2)` in both charts. -/
example (z : unitary M2) (hz : (z : M2).det = 1) :
    (∃! f : (t : Icc (0 : ℝ) 1) → unitary M2,
      atlas.IsHorizontal NormedBaseExample.path f ∧ f ⟨0, le_rfl, zero_le_one⟩ = z) ∧
    ∀ f : (t : Icc (0 : ℝ) 1) → unitary M2, atlas.IsHorizontal NormedBaseExample.path f →
      f ⟨0, le_rfl, zero_le_one⟩ = z → ∀ (t : Icc (0 : ℝ) 1) (j : Bool),
        NormedBaseExample.path.pos t ∈ (atlas.connection j).domain →
        ((atlas.coord j (NormedBaseExample.path.pos t) (f t) : M2)) ∈
          Matrix.specialUnitaryGroup (Fin 2) ℂ :=
  su_existsUnique_horizontal atlas tracelessForms detOneChanges zero_le_one _ covers z
    (start_det z hz)

end SU2SeamExample

/-! ## Mutant: a form with nonzero trace leaves `SU(2)` -/

namespace TraceMutant
open UnitaryMatrixAtlas

/-- The base `ℝ⁴ = Fin 4 → ℝ`. -/
abbrev Base := NormedBaseExample.Base

/-- `i · 1`: anti-Hermitian with trace `2i`, a `u(1)` direction outside `su(2)`. -/
def phase : M2 := Complex.I • (1 : M2)

theorem phase_anti : star phase = -phase := by
  simp [phase, star_smul]

theorem phase_trace : Matrix.trace phase = 2 * Complex.I := by
  simp [phase, Matrix.trace_smul, Matrix.trace_one]
  ring

/-- The form `v ↦ v₀ · i·1`. -/
def form (_x : Base) : Base →L[ℝ] M2 := (ContinuousLinearMap.proj 0).smulRight phase

/-- The global `u(2)` connection with form `v ↦ v₀ · i·1`: anti-Hermitian, analytic,
not traceless. -/
def connection : OpenBaseConnection Base M2 where
  domain := univ
  isOpen_domain := isOpen_univ
  form := form
  smooth := contDiffOn_const
  anti := by
    intro x _ v
    simp [form, star_smul, phase_anti]

/-- One chart, identity frame: the frame change is the identity, so `DetOneChanges`
holds and only the trace hypothesis fails. -/
def atlas : NormedTransportAtlas Base M2 (fun _ => unitary M2) Unit :=
  .ofFrames connection rfl (fun _ => BaseUnitaryFrame.identity) (fun _ => univ)
    (fun _ => isOpen_univ)

theorem detOneChanges : DetOneChanges atlas :=
  ofFrames_detOneChanges _ rfl _ (fun _ _ => Matrix.det_one) _ _

theorem chart_trace (x v : Base) :
    Matrix.trace ((atlas.connection ()).form x v) = (v 0 : ℂ) * (2 * Complex.I) := by
  change Matrix.trace ((BaseUnitaryFrame.identity : BaseUnitaryFrame Base M2).gaugeForm
    connection x v) = _
  rw [trace_gaugeForm _ _ x (fun _ => rfl)]
  change Matrix.trace ((v 0) • phase) = _
  rw [Matrix.trace_smul, phase_trace, Complex.real_smul]

theorem not_tracelessForms : ¬ TracelessForms atlas := by
  intro h
  have h1 := h () 0 (mem_univ _) (Pi.single 0 1)
  rw [chart_trace] at h1
  simp at h1

/-- **Mutant control.** Without `TracelessForms`, the conclusion fails: every
horizontal section over the four-coordinate path is outside `SU(2)` at some time.
If it stayed in `SU(2)`, its determinant would be constant on `[0, 1]`, but Liouville
gives the derivative `tr(-A) det g = -2i` at `t = 0`. -/
theorem leaves_specialUnitaryGroup (f : (t : Icc (0 : ℝ) 1) → unitary M2)
    (hf : atlas.IsHorizontal NormedBaseExample.path f) :
    ∃ t : Icc (0 : ℝ) 1, ((atlas.coord () (NormedBaseExample.path.pos t) (f t) : M2)) ∉
      Matrix.specialUnitaryGroup (Fin 2) ℂ := by
  by_contra hcon
  push Not at hcon
  let p : atlas.Piece NormedBaseExample.path 0 1 :=
    { lower := le_rfl, upper := le_rfl, ordered := zero_le_one, chart := (),
      contains := fun _ _ => mem_univ _ }
  obtain ⟨g, hg, heq⟩ := hf p
  have hdet : ∀ t ∈ Icc (0 : ℝ) 1, (g t).det = 1 := by
    intro t ht
    rw [← heq t ht]
    exact (Matrix.mem_specialUnitaryGroup_iff.mp (hcon ⟨t, ht⟩)).2
  have h0mem : (0 : ℝ) ∈ Icc (0 : ℝ) 1 := ⟨le_rfl, zero_le_one⟩
  set A := (atlas.connection ()).along (NormedBaseExample.path.restrict p.subset) 0 with hAdef
  have hentry : ∀ i j, HasDerivWithinAt (fun τ => g τ i j) (((-A) * g 0) i j) (Icc 0 1) 0 := by
    intro i j
    have h := (entry i j).hasFDerivAt.comp_hasDerivWithinAt (0 : ℝ) (hg 0 h0mem)
    rw [neg_mul]
    exact h
  have h1 := MatrixDeterminantDerivative.hasDerivWithinAt_det_of_mulLeft (𝕜 := ℝ) g (-A)
    (Icc 0 1) 0 hentry
  have h2 : HasDerivWithinAt (fun τ => (g τ).det) 0 (Icc (0 : ℝ) 1) 0 :=
    (hasDerivWithinAt_const (0 : ℝ) (Icc (0 : ℝ) 1) (1 : ℂ)).congr_of_mem
      (fun t ht => hdet t ht) h0mem
  have hu := (uniqueDiffOn_Icc zero_lt_one 0 h0mem).eq_deriv _ h1 h2
  rw [hdet 0 h0mem, mul_one, Matrix.trace_neg, neg_eq_zero] at hu
  have hA : Matrix.trace A = 2 * Complex.I := by
    rw [hAdef, OpenBaseConnection.along, chart_trace]
    simp [NormedBaseExample.path, BaseIntervalPath.restrict]
  rw [hA] at hu
  simp at hu

/-- Non-vacuity of the mutant: the horizontal section from `1 ∈ SU(2)` exists, starts
in `SU(2)`, and leaves it. -/
theorem leaves_from_one :
    ∃ f : (t : Icc (0 : ℝ) 1) → unitary M2,
      atlas.IsHorizontal NormedBaseExample.path f ∧ f ⟨0, le_rfl, zero_le_one⟩ = 1 ∧
      ((atlas.coord () (NormedBaseExample.path.pos 0) (f ⟨0, le_rfl, zero_le_one⟩) : M2)) ∈
        Matrix.specialUnitaryGroup (Fin 2) ℂ ∧
      ∃ t : Icc (0 : ℝ) 1, ((atlas.coord () (NormedBaseExample.path.pos t) (f t) : M2)) ∉
        Matrix.specialUnitaryGroup (Fin 2) ℂ := by
  obtain ⟨f, hf, h0⟩ := (atlas.existsUnique_horizontal NormedBaseExample.path zero_le_one
    (fun _ _ => ⟨(), mem_univ _⟩) 1).exists
  refine ⟨f, hf, h0, ?_, leaves_specialUnitaryGroup f hf⟩
  rw [h0]
  change (1 : M2) * (1 : M2) ∈ Matrix.specialUnitaryGroup (Fin 2) ℂ
  rw [one_mul]
  exact one_mem _

end TraceMutant

/-! ## Mutant: a determinant `-1` frame change makes `SU(2)` chart-dependent -/

namespace DetMutant
open UnitaryMatrixAtlas

/-- The base `ℝ⁴ = Fin 4 → ℝ`. -/
abbrev Base := NormedBaseExample.Base

/-- `diag(-1, 1)`: unitary with determinant `-1`. -/
def flip : M2 := !![-1, 0; 0, 1]

theorem flip_mem_unitary : flip ∈ unitary M2 := by
  rw [Unitary.mem_iff]
  constructor <;>
  · ext i j; fin_cases i <;> fin_cases j <;>
      simp [flip, Matrix.mul_apply, Fin.sum_univ_two, Matrix.star_apply]

theorem flip_det : flip.det = -1 := by
  simp [flip, Matrix.det_fin_two_of]

/-- The constant frame `diag(-1, 1)`. -/
def flipFrame : BaseUnitaryFrame Base M2 :=
  ⟨fun _ => flip, fun _ => flip_mem_unitary, contDiff_const⟩

/-- Lower chart: identity frame. Upper chart: the constant frame `diag(-1, 1)`. -/
def frames : Bool → BaseUnitaryFrame Base M2
  | false => .identity
  | true => flipFrame

/-- The traceless `su(2)` four-form on the two half-spaces, with frame change
`diag(-1, 1)`. -/
def atlas : NormedTransportAtlas Base M2 (fun _ => unitary M2) Bool :=
  .ofFrames UnitaryMatrixAtlas.connection rfl frames FourDimAtlasExample.domain
    FourDimAtlasExample.domain_open

theorem tracelessForms : TracelessForms atlas :=
  ofFrames_tracelessForms _ rfl SU2SeamExample.connection_traceless frames
    (fun i x y => by cases i <;> rfl) _ _

theorem covers : atlas.Covers NormedBaseExample.path := by
  intro t _
  by_cases h : t < 3 / 4
  · exact ⟨false, by change t ^ 1 < 3 / 4; linarith⟩
  · exact ⟨true, by change 1 / 4 < t ^ 1; linarith⟩

theorem coord_det (x : Base) (z : unitary M2) :
    ((atlas.coord true x z : M2)).det = -((atlas.coord false x z : M2)).det := by
  change (flip * (z : M2)).det = -((1 : M2) * (z : M2)).det
  rw [Matrix.det_mul, flip_det, one_mul, neg_one_mul]

theorem not_detOneChanges : ¬ DetOneChanges atlas := by
  intro h
  have hx : (fun _ => 1 / 2 : Base) ∈
      (atlas.connection false).domain ∩ (atlas.connection true).domain :=
    ⟨by change (1 / 2 : ℝ) < 3 / 4; norm_num, by change (1 / 4 : ℝ) < 1 / 2; norm_num⟩
  have h1 := h false true _ hx
  change (flip * star (1 : M2)).det = 1 at h1
  rw [star_one, mul_one, flip_det] at h1
  norm_num at h1

/-- **Mutant control.** Without `DetOneChanges`, the conclusion of
`isHorizontal_mem_specialUnitaryGroup` fails for every section: at `t = 1/2`, where
both charts contain the path, the two chart determinants differ by a sign. -/
theorem conclusion_fails (f : (t : Icc (0 : ℝ) 1) → unitary M2) :
    ∃ (t : Icc (0 : ℝ) 1) (j : Bool),
      NormedBaseExample.path.pos t ∈ (atlas.connection j).domain ∧
      ((atlas.coord j (NormedBaseExample.path.pos t) (f t) : M2)) ∉
        Matrix.specialUnitaryGroup (Fin 2) ℂ := by
  let t : Icc (0 : ℝ) 1 := ⟨1 / 2, by norm_num, by norm_num⟩
  have hf : NormedBaseExample.path.pos t ∈ (atlas.connection false).domain := by
    change (1 / 2 : ℝ) ^ 1 < 3 / 4; norm_num
  have ht : NormedBaseExample.path.pos t ∈ (atlas.connection true).domain := by
    change (1 / 4 : ℝ) < (1 / 2) ^ 1; norm_num
  by_cases h : ((atlas.coord false (NormedBaseExample.path.pos t) (f t) : M2)) ∈
      Matrix.specialUnitaryGroup (Fin 2) ℂ
  · refine ⟨t, true, ht, fun h' => ?_⟩
    have h1 := (Matrix.mem_specialUnitaryGroup_iff.mp h).2
    have h2 := (Matrix.mem_specialUnitaryGroup_iff.mp h').2
    rw [coord_det, h1] at h2
    norm_num at h2
  · exact ⟨t, false, hf, h⟩

/-- The other hypotheses of `isHorizontal_mem_specialUnitaryGroup` are inhabited on
the mutant: a horizontal section exists from every start, and with an `SU(2)` start
it has determinant one in the lower chart at `t = 0`. -/
theorem hypotheses_inhabited (z : unitary M2) (hz : (z : M2).det = 1) :
    ∃ f : (t : Icc (0 : ℝ) 1) → unitary M2,
      atlas.IsHorizontal NormedBaseExample.path f ∧ f ⟨0, le_rfl, zero_le_one⟩ = z ∧
      NormedBaseExample.path.pos 0 ∈ (atlas.connection false).domain ∧
      ((atlas.coord false (NormedBaseExample.path.pos 0)
        (f ⟨0, le_rfl, zero_le_one⟩) : M2)).det = 1 := by
  obtain ⟨f, hf, h0⟩ := (atlas.existsUnique_horizontal NormedBaseExample.path zero_le_one
    covers z).exists
  refine ⟨f, hf, h0, by change (0 : ℝ) ^ 1 < 3 / 4; norm_num, ?_⟩
  rw [h0]
  change ((1 : M2) * (z : M2)).det = 1
  rw [one_mul, hz]

end DetMutant

/-! ## Mutant: a start outside `SU(2)` on the seam atlas -/

namespace StartMutant
open UnitaryMatrixAtlas

/-- **The determinant-one start is needed.** On the `SU(2)` seam atlas, where
`TracelessForms` and `DetOneChanges` both hold and the path is covered, the second
conjunct of `su_existsUnique_horizontal` without its start hypothesis is false: from
the start `diag(-1, 1) ∈ U(2) \ SU(2)` the horizontal section exists, and at `t = 0`
in the lower chart its coordinate has determinant `-1`. -/
theorem drop_start_refuted : ¬ ∀ (z : unitary M2),
    ∀ f : (t : Icc (0 : ℝ) 1) → unitary M2,
      SU2SeamExample.atlas.IsHorizontal NormedBaseExample.path f →
      f ⟨0, le_rfl, zero_le_one⟩ = z → ∀ (t : Icc (0 : ℝ) 1) (j : Bool),
        NormedBaseExample.path.pos t ∈ (SU2SeamExample.atlas.connection j).domain →
        ((SU2SeamExample.atlas.coord j (NormedBaseExample.path.pos t) (f t) : M2)) ∈
          Matrix.specialUnitaryGroup (Fin 2) ℂ := by
  intro h
  let z : unitary M2 := ⟨DetMutant.flip, DetMutant.flip_mem_unitary⟩
  obtain ⟨f, hf, -⟩ := SU2SeamExample.atlas.existsUnique_horizontal NormedBaseExample.path
    zero_le_one SU2SeamExample.covers z
  have h0 : NormedBaseExample.path.pos ((⟨0, le_rfl, zero_le_one⟩ : Icc (0 : ℝ) 1) : ℝ) ∈
      (SU2SeamExample.atlas.connection false).domain := by
    change (0 : ℝ) ^ 1 < 3 / 4; norm_num
  have hmem := h z f hf.1 hf.2 ⟨0, le_rfl, zero_le_one⟩ false h0
  rw [hf.2] at hmem
  have hdet := (Matrix.mem_specialUnitaryGroup_iff.mp hmem).2
  change ((1 : M2) * DetMutant.flip).det = 1 at hdet
  rw [one_mul, DetMutant.flip_det] at hdet
  norm_num at hdet

end StartMutant

end SpecialUnitaryAtlas

open SpecialUnitaryAtlas

#check @det_eq_of_horizontal
#check @coord_det_eq
#check @chain_det_eq
#check @isHorizontal_det_eq
#check @gluedLift_det_eq
#check @isHorizontal_isDetOne
#check @isHorizontal_mem_specialUnitaryGroup
#check @su_existsUnique
#check @su_existsUnique_horizontal
#check @trace_fderiv_mul_star_eq_zero
#check @ofFrames_tracelessForms
#check @ofFrames_detOneChanges
#check @SU2SeamExample.su2_seam_existsUnique
#check @SU2SeamExample.det_across_seam
#check @SU2SeamExample.change_nonconstant
#check @TraceMutant.leaves_specialUnitaryGroup
#check @DetMutant.conclusion_fails
#check @StartMutant.drop_start_refuted

assert_pure_kernel SpecialUnitaryAtlas.entry_apply
assert_pure_kernel SpecialUnitaryAtlas.det_eq_of_horizontal
assert_pure_kernel SpecialUnitaryAtlas.coord_det_eq
assert_pure_kernel SpecialUnitaryAtlas.isDetOne_iff_exists
assert_pure_kernel SpecialUnitaryAtlas.piece_det_eq
assert_pure_kernel SpecialUnitaryAtlas.chain_det_eq
assert_pure_kernel SpecialUnitaryAtlas.isHorizontal_det_eq
assert_pure_kernel SpecialUnitaryAtlas.gluedLift_det_eq
assert_pure_kernel SpecialUnitaryAtlas.isHorizontal_isDetOne
assert_pure_kernel SpecialUnitaryAtlas.isHorizontal_mem_specialUnitaryGroup
assert_pure_kernel SpecialUnitaryAtlas.su_existsUnique
assert_pure_kernel SpecialUnitaryAtlas.su_existsUnique_horizontal
assert_pure_kernel SpecialUnitaryAtlas.trace_fderiv_mul_star_eq_zero
assert_pure_kernel SpecialUnitaryAtlas.trace_gaugeForm
assert_pure_kernel SpecialUnitaryAtlas.ofFrames_tracelessForms
assert_pure_kernel SpecialUnitaryAtlas.ofFrames_change_det
assert_pure_kernel SpecialUnitaryAtlas.ofFrames_detOneChanges
assert_pure_kernel SpecialUnitaryAtlas.SU2SeamExample.Z_mul_Z
assert_pure_kernel SpecialUnitaryAtlas.SU2SeamExample.star_rotVal
assert_pure_kernel SpecialUnitaryAtlas.SU2SeamExample.rotVal_mem_unitary
assert_pure_kernel SpecialUnitaryAtlas.SU2SeamExample.rotVal_det
assert_pure_kernel SpecialUnitaryAtlas.SU2SeamExample.rotVal_smooth
assert_pure_kernel SpecialUnitaryAtlas.SU2SeamExample.frames_det
assert_pure_kernel SpecialUnitaryAtlas.SU2SeamExample.connection_traceless
assert_pure_kernel SpecialUnitaryAtlas.SU2SeamExample.tracelessForms
assert_pure_kernel SpecialUnitaryAtlas.SU2SeamExample.detOneChanges
assert_pure_kernel SpecialUnitaryAtlas.SU2SeamExample.covers
assert_pure_kernel SpecialUnitaryAtlas.SU2SeamExample.no_single_chart
assert_pure_kernel SpecialUnitaryAtlas.SU2SeamExample.change_val
assert_pure_kernel SpecialUnitaryAtlas.SU2SeamExample.change_nonconstant
assert_pure_kernel SpecialUnitaryAtlas.SU2SeamExample.start_det
assert_pure_kernel SpecialUnitaryAtlas.SU2SeamExample.su2_seam_existsUnique
assert_pure_kernel SpecialUnitaryAtlas.SU2SeamExample.det_across_seam
assert_pure_kernel SpecialUnitaryAtlas.TraceMutant.phase_anti
assert_pure_kernel SpecialUnitaryAtlas.TraceMutant.phase_trace
assert_pure_kernel SpecialUnitaryAtlas.TraceMutant.detOneChanges
assert_pure_kernel SpecialUnitaryAtlas.TraceMutant.chart_trace
assert_pure_kernel SpecialUnitaryAtlas.TraceMutant.not_tracelessForms
assert_pure_kernel SpecialUnitaryAtlas.TraceMutant.leaves_specialUnitaryGroup
assert_pure_kernel SpecialUnitaryAtlas.TraceMutant.leaves_from_one
assert_pure_kernel SpecialUnitaryAtlas.DetMutant.flip_mem_unitary
assert_pure_kernel SpecialUnitaryAtlas.DetMutant.flip_det
assert_pure_kernel SpecialUnitaryAtlas.DetMutant.tracelessForms
assert_pure_kernel SpecialUnitaryAtlas.DetMutant.covers
assert_pure_kernel SpecialUnitaryAtlas.DetMutant.coord_det
assert_pure_kernel SpecialUnitaryAtlas.DetMutant.not_detOneChanges
assert_pure_kernel SpecialUnitaryAtlas.DetMutant.conclusion_fails
assert_pure_kernel SpecialUnitaryAtlas.DetMutant.hypotheses_inhabited
assert_pure_kernel SpecialUnitaryAtlas.StartMutant.drop_start_refuted

end PhysProof.UnitaryBundleLift
