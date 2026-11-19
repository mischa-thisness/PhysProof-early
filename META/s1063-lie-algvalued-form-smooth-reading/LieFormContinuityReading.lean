import PhysProof.Geometry.FiberBundle.Curvature
import PhysProof.Geometry.FiberBundle.CrossChartLift
import PhysProof.Geometry.FiberBundle.HorizontalLiftGap
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Instances.Real.Lemmas
import Mathlib.Topology.Order
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

/-!
# s1063: the 1-form and 2-form smoothness placeholders cannot be read as continuity while their axioms stand

META evidence for the retirement of two Mathlib-debt placeholder pairs:

* `PhysProof.LieAlgValued1FormIsSmooth` (an `opaque` Prop,
  `PhysProof/Geometry/FiberBundle/Connection.lean:179`) and
  `PhysProof.LieAlgValued1FormIsSmooth.placeholder` (an `axiom` proving it for EVERY
  `apply : P → TangentData P → LieAlgebraOf G`, line 187), the default proof of the `smooth`
  field of `LieAlgValued1Form` (line 223);
* `PhysProof.LieAlgValued2FormIsSmooth` (`Curvature.lean:261`) and
  `PhysProof.LieAlgValued2FormIsSmooth.placeholder` (an `axiom` proving it for EVERY
  `apply : P → TangentData P → TangentData P → LieAlgebraOf G`, line 274), which supplies the
  `smooth` field of `LieAlgValued2Form` (line 309).

The docstrings give one retirement route for both: "unfold this `opaque` into
`Smooth (uncurry apply)` and replace the axiom with a proof" (Connection.lean:177-178; the
2-form docstring, Curvature.lean:233-234, says `Smooth (fun p u v => apply p u v)`). This
file shows that every reading of either opaque that entails continuity of a coordinate
coefficient `p ↦ (apply p (v p)).coords n` (for one fixed choice of tangent vectors `v` and
coordinate `n`) at a non-discrete base `P` makes the axiom's statement FALSE there. The
witness is elementary: `LieAlgebraOf G` is a bare record of coordinates `ℕ → ℝ` that does not
depend on `G`, so `ω_p(v) := 1_U(p)` (the indicator of a non-open set `U`, for instance the
step `θ(p) = [0 ≤ p]` on `ℝ`) is a legal `apply`, and its coefficient is discontinuous. No
Hamel basis is needed (unlike the s1062 package for `LieGroupRepIsSmooth`).

Scope of that conclusion. The refutation is uniform in `G`: it holds for EVERY topological
group `G` (the opaque's binders `[Group G] [TopologicalSpace G] [IsTopologicalGroup G]`),
compact or not, because `LieAlgebraOf G` never uses `G`. It is not uniform in the
base: on a DISCRETE base every coefficient is continuous, so a continuity reading is vacuous
there (`form1_coeffContinuity_iff_discrete`, `form2_coeffContinuity_iff_discrete`). A reading
that gives the opaque content only for some restricted class of `apply` beyond those treated
here (fibre-linear 1-forms; antisymmetric, left-additive 2-forms), for instance only for
connection forms of a principal bundle or curvature forms, is not covered.

## What is proved

All declarations below except the thirteen listed under "uses the project axioms" are pure kernel
(`#print axioms` ⊆ `propext, Classical.choice, Quot.sound`) and carry an
`assert_pure_kernel` guard.

* **Part A (discontinuous coefficients).** `ind U = 1_U : P → ℝ`. `ind_not_continuous`: if
  `U` is not open, `1_U` is not continuous (its preimage of `(1/2, ∞)` is `U`).
  `step p = if 0 ≤ p then 1 else 0` on `ℝ`; `step_eq_ind : step = 1_{[0,∞)}`;
  `not_isOpen_Ici_zero` (`[0, ∞)` is closed, and `ℝ` is connected);
  `step_not_continuous`.
* **Part B (1-forms).** `indForm1 G U p v = ⟨fun _ => 1_U p⟩` (every coordinate, every `v`);
  `stepForm1 G p v = ⟨fun _ => if 0 ≤ p then 1 else 0⟩` on `P = ℝ`;
  `linIndForm1 G U p v = ⟨fun n => 1_U p * v.coords n⟩`, which satisfies the fibre-linearity
  field of the in-tree `LieAlgValued1Form` (`linIndForm1_linear`). Coefficient discontinuity
  for each (`indForm1_coeff_not_continuous`, `stepForm1_coeff_not_continuous`,
  `linIndForm1_coeff_not_continuous`).
  - `form1_reading_entailing_continuity_false`: at `P = ℝ`, for every topological group `G`,
    every fixed `v0 : TangentData ℝ` and every predicate `Q` on `apply` with
    `Q apply → Continuous (fun p => (apply p v0).coords 0)`, `¬ ∀ apply, Q apply`.
  - `form1_reading_false_of_not_isOpen`: the same at every base `P` with a non-open set,
    every family `v : P → TangentData P` and every coordinate `n`.
  - `form1_coeffContinuity_iff_discrete`: `(∀ apply, Continuous (fun p => (apply p (v p)).coords n))
    ↔ DiscreteTopology P`.
  - `linear_form1_reading_false_of_not_isOpen`: the axiom's shape restricted to fibre-linear
    `apply` (the in-tree `linear_in_coords` condition), read as continuity of the coefficient
    along a family `v` with `(v p).coords n = 1`, is false at every non-discrete `P`.
  - `form1_not_continuous_uncurry_of_coeff`: for ANY topologies on `TangentData P` and on
    `LieAlgebraOf G` (Mathlib and the tree supply none) in which `x ↦ x.coords n` is
    continuous, a discontinuous coefficient at a fixed `v0` forbids continuity of
    `Function.uncurry apply` (the docstring's `Smooth (uncurry apply)` entails that continuity
    for any smoothness notion that implies continuity). Control:
    `stepForm1_uncurry_continuous_indiscrete` and `coords_not_continuous_indiscrete`.
  - `opaque1_entailing_continuity_incompatible` (pure kernel, at `P = ℝ`, every `G`) and
    `opaque1_entailing_continuity_incompatible_of_not_discrete` (every non-discrete `P`): for
    the in-tree opaque, "it entails continuity of the coefficient" and "it holds for every
    `apply`" (the axiom's statement there) are jointly refutable. Proved without the axiom.
* **Part C (2-forms).** The same with two tangent arguments: `indForm2`, `stepForm2`, and the
  antisymmetric, left-additive `areaIndForm2 G U p u v = ⟨fun _ => 1_U p * (u₀ v₁ - u₁ v₀)⟩`
  (`areaIndForm2_antisymm`, `areaIndForm2_bilinear_left`, the two fields of the in-tree
  `LieAlgValued2Form`), evaluated on the coordinate vectors `coordVec 0 p`, `coordVec 1 p`.
  `form2_reading_entailing_continuity_false`, `form2_reading_false_of_not_isOpen`,
  `form2_coeffContinuity_iff_discrete`, `antisymm_form2_reading_false_of_not_isOpen`,
  `form2_not_continuous_uncurry_of_coeff`, `opaque2_entailing_continuity_incompatible`,
  `opaque2_entailing_continuity_incompatible_of_not_discrete`.
* **Part D (twins of the negative controls).** `constForm1_coeff_continuous`,
  `constForm2_coeff_continuous` (a constant form has continuous coefficients);
  `step_continuous_indiscrete` (into the indiscrete topology on `ℝ` the step is continuous);
  `step_continuous_discrete_base` (out of the discrete topology on `ℝ` it is continuous);
  `nat_form1_coeff_continuous` (on the discrete base `ℕ` every coefficient is continuous);
  `stepForm1_not_linear`, `stepForm2_not_antisymm` (the constant step forms violate the
  in-tree structure fields, so the structure inhabitants need `linIndForm1`/`areaIndForm2`);
  `linIndForm1_zero_field_coeff_continuous` (along the zero vector field a fibre-linear form
  has coefficient `0`, so the unit-coordinate hypothesis is load-bearing).
* **Uses the project axioms (disclosed; pinned by `#guard_msgs` on `#print axioms`, not by
  `assert_pure_kernel`).** `placeholder1_does_not_entail_continuity`,
  `discontinuousLieAlgValued1Form`, `lieAlgValued1Form_discontinuous_exists` use
  `PhysProof.LieAlgValued1FormIsSmooth.placeholder`; `placeholder2_does_not_entail_continuity`,
  `discontinuousLieAlgValued2Form`, `lieAlgValued2Form_discontinuous_exists` use
  `PhysProof.LieAlgValued2FormIsSmooth.placeholder`. In the current environment the opaques do
  not entail continuity, and the in-tree structures have inhabitants with discontinuous
  coefficients.
* **Part E (the in-tree curvature forms; uses `LieAlgValued2FormIsSmooth.placeholder`, through
  the definitions only; pinned).** `curvatureForm_apply_eq_zero`,
  `localFieldStrength_apply_eq_zero`: with the zero bracket placeholder, `CurvatureForm` and
  `localFieldStrength` are identically zero (on and off `U`), so
  `curvatureForm_coeff_continuous` and `localFieldStrength_coeff_continuous` hold for every
  bundle, connection, set `U` and section. The "zero off `U`" shape of `localFieldStrength` is
  therefore latent, not a live discontinuity, until a `dω` term or a non-zero bracket lands.
* **Part F (a live in-tree instance; uses `LieAlgValued1FormIsSmooth.placeholder`, through the
  definitions only; pinned).** Pure-kernel engine `ind_not_continuous_of_not_isClosed` (an
  indicator of a non-closed set is not continuous) with `not_isClosed_Ioi_zero`.
  `localGaugePotential_trivBundle_coeff_not_continuous`: for every topological group `G`, the
  in-tree `ConnectionForm.localGaugePotential` of the in-tree
  `HorizontalLiftGap.canonicalConnection` on the in-tree `CrossChartWitness.trivBundle`, in the
  constant gauge `constSection` over the OPEN half-line `(0, ∞)`, has a coefficient (along the
  tangent vector with all coordinates `1`) that equals `1_{(0,∞)}` and jumps at `0`; its
  `smooth` field is the axiom. Twin: `localGaugePotential_trivBundle_univ_coeff_continuous`
  (in the global gauge the coefficient is the constant `1`).

## What is NOT proved

* Nothing here says the current axioms are inconsistent. With the opaques left opaque, the
  environment has the model `LieAlgValued1FormIsSmooth := True`,
  `LieAlgValued2FormIsSmooth := True`, which validates both axioms. Only the route that gives
  an opaque content AND keeps its axiom is refuted. The model argument is metatheoretic, not
  kernel-checked.
* "No choice needed" is a statement about the mathematics, not about `#print axioms`: the step
  and indicator functions exist in ZF (they need excluded middle, not the axiom of choice).
  In Lean the theorems still list `Classical.choice`, because Mathlib's real numbers, their
  decidable order and `Set.indicator` go through it.
* No smooth-manifold structure is used. `ℝ` is a manifold, but `TangentData` and
  `LieAlgebraOf` carry no topology in the tree, so `Smooth (uncurry apply)` cannot even be
  stated; it is addressed through its consequence, continuity, for every pair of topologies in
  which the coordinate readout is continuous. `ContMDiff` is not stated.
* Part F's patch `(0, ∞)` is open and its gauge `x ↦ (x, 1)` is the restriction of the global
  section, so neither is wild; the jump comes from `localGaugePotential` extending by zero off
  `U`, which is the in-tree definition. A textbook local gauge potential is a form on `U` only.
  Part F is evidence about the in-tree definition, not a claim that a smooth gauge field in
  physics jumps. A reading with content only for connection forms on `P` is not refuted by
  Part F either, since `localGaugePotential` is a form on the base `M`, not a connection form.
* Readings with content only for a restricted class of `apply` (connection forms with
  equivariance and reproduction of fundamental fields; curvature forms of a connection), or
  only on discrete bases, are outside every theorem here. No in-tree `ConnectionForm` is
  instantiated beyond `canonicalConnection` on `trivBundle` (Part F); Part E quantifies over all
  of them but only uses that `CurvatureForm` ignores its connection. Part F exhibits one live
  discontinuous `localGaugePotential`; it does not characterise which bundles, connections and
  sections give one.
* No in-tree statement, axiom, sorry or count changes.
-/

noncomputable section

namespace PhysProof.S1063LieFormSmooth

/-! ## Part A: discontinuous coefficients -/

section Coefficient

variable {P : Type*}

/-- The indicator coefficient `1_U : P → ℝ` of a set `U` (value `1` on `U`, `0` off it). -/
def ind (U : Set P) : P → ℝ := U.indicator (fun _ => (1 : ℝ))

/-- The preimage of `(1/2, ∞)` under `1_U` is `U`. -/
theorem ind_preimage_Ioi_half (U : Set P) : ind U ⁻¹' Set.Ioi (1 / 2 : ℝ) = U := by
  ext p
  by_cases hp : p ∈ U
  · simp only [Set.mem_preimage, ind, Set.indicator_of_mem hp, Set.mem_Ioi, hp, iff_true]
    norm_num
  · simp only [Set.mem_preimage, ind, Set.indicator_of_notMem hp, Set.mem_Ioi, hp, iff_false]
    norm_num

variable [TopologicalSpace P]

/-- **Engine.** If `U` is not open, the indicator `1_U` is not continuous. -/
theorem ind_not_continuous (U : Set P) (hU : ¬ IsOpen U) : ¬ Continuous (ind U) := by
  intro h
  apply hU
  rw [← ind_preimage_Ioi_half U]
  exact isOpen_Ioi.preimage h

end Coefficient

/-- The step function on `ℝ`: `θ(p) = 1` for `0 ≤ p` and `θ(p) = 0` for `p < 0`. -/
def step (p : ℝ) : ℝ := if 0 ≤ p then 1 else 0

theorem step_eq_ind : step = ind (Set.Ici (0 : ℝ)) := by
  funext p; by_cases hp : 0 ≤ p <;> simp [step, ind, hp]

/-- `[0, ∞)` is not open in `ℝ`: it is closed, nonempty and not everything, and `ℝ` is
connected. -/
theorem not_isOpen_Ici_zero : ¬ IsOpen (Set.Ici (0 : ℝ)) := by
  intro h
  have hc : IsClopen (Set.Ici (0 : ℝ)) := ⟨isClosed_Ici, h⟩
  rcases isClopen_iff.mp hc with he | hu
  · have h0 : (0 : ℝ) ∈ Set.Ici (0 : ℝ) := le_refl (0 : ℝ)
    rw [he] at h0; exact h0
  · have h1 : (-1 : ℝ) ∈ Set.Ici (0 : ℝ) := by rw [hu]; trivial
    norm_num at h1

/-- The step function is not continuous (standard topologies on both sides). -/
theorem step_not_continuous : ¬ Continuous step := by
  rw [step_eq_ind]; exact ind_not_continuous _ not_isOpen_Ici_zero

/-! ## Part B: Lie-algebra-valued 1-forms -/

section Forms1

variable (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
variable {P : Type*} [TopologicalSpace P]

/-- The 1-form `ω_p(v) := 1_U(p)` in every coordinate, for every tangent vector `v`. It has
the exact type `P → TangentData P → LieAlgebraOf G` that `LieAlgValued1FormIsSmooth` and its
axiom take. -/
def indForm1 (U : Set P) : P → TangentData P → LieAlgebraOf G :=
  fun p _ => ⟨fun _ => ind U p⟩

/-- The fibre-linear 1-form `ω_p(v) := 1_U(p) · v` (coordinate-wise). -/
def linIndForm1 (U : Set P) : P → TangentData P → LieAlgebraOf G :=
  fun p v => ⟨fun n => ind U p * v.coords n⟩

/-- `linIndForm1` satisfies the `linear_in_coords` field of the in-tree `LieAlgValued1Form`. -/
theorem linIndForm1_linear (U : Set P) (p : P) (u v : TangentData P) :
    (linIndForm1 G U p ⟨p, fun n => u.coords n + v.coords n⟩).coords =
      fun n => (linIndForm1 G U p u).coords n + (linIndForm1 G U p v).coords n := by
  funext n; simp only [linIndForm1, mul_add]

/-- For a non-open `U`, every coordinate coefficient of `indForm1 G U`, along ANY family of
tangent vectors `v`, is discontinuous. -/
theorem indForm1_coeff_not_continuous (U : Set P) (hU : ¬ IsOpen U)
    (v : P → TangentData P) (n : ℕ) :
    ¬ Continuous (fun p => (indForm1 G U p (v p)).coords n) :=
  ind_not_continuous U hU

theorem linIndForm1_coeff_eq (U : Set P) (v : P → TangentData P) (n : ℕ)
    (hv : ∀ p, (v p).coords n = 1) :
    (fun p => (linIndForm1 G U p (v p)).coords n) = ind U := by
  funext p; simp [linIndForm1, hv]

/-- For a non-open `U`, the coefficient of the fibre-linear `linIndForm1 G U` along any family
`v` with `(v p).coords n = 1` is discontinuous. -/
theorem linIndForm1_coeff_not_continuous (U : Set P) (hU : ¬ IsOpen U)
    (v : P → TangentData P) (n : ℕ) (hv : ∀ p, (v p).coords n = 1) :
    ¬ Continuous (fun p => (linIndForm1 G U p (v p)).coords n) := by
  rw [linIndForm1_coeff_eq G U v n hv]; exact ind_not_continuous U hU

/-- The step 1-form on `P = ℝ`: every coordinate is `if 0 ≤ p then 1 else 0`, for every
tangent vector. -/
def stepForm1 : ℝ → TangentData ℝ → LieAlgebraOf G :=
  fun p _ => ⟨fun _ => if 0 ≤ p then 1 else 0⟩

theorem stepForm1_coords_zero (p : ℝ) (v : TangentData ℝ) :
    (stepForm1 G p v).coords 0 = if 0 ≤ p then 1 else 0 := rfl

theorem stepForm1_eq_indForm1 : stepForm1 G = indForm1 G (Set.Ici (0 : ℝ)) := by
  funext p v
  show (⟨fun _ => step p⟩ : LieAlgebraOf G) = ⟨fun _ => ind (Set.Ici (0 : ℝ)) p⟩
  rw [step_eq_ind]

/-- **Target 1 (1-forms).** For every fixed tangent vector `v0`, the coefficient
`p ↦ (stepForm1 G p v0).coords 0` is the step function, hence not continuous. -/
theorem stepForm1_coeff_not_continuous (v0 : TangentData ℝ) :
    ¬ Continuous (fun p => (stepForm1 G p v0).coords 0) :=
  step_not_continuous

/-- **Target 2 (1-forms), at `P = ℝ`.** For every topological group `G`, every fixed tangent
vector `v0 : TangentData ℝ` and EVERY predicate `Q` on 1-forms that entails continuity of the
coefficient `p ↦ (apply p v0).coords 0`, the axiom-shaped statement `∀ apply, Q apply` is
false. The hypothesis `hQ` is satisfiable (e.g. by `Q apply := Continuous (fun p => (apply p
v0).coords 0)`). -/
theorem form1_reading_entailing_continuity_false (v0 : TangentData ℝ)
    (Q : (ℝ → TangentData ℝ → LieAlgebraOf G) → Prop)
    (hQ : ∀ apply, Q apply → Continuous (fun p => (apply p v0).coords 0)) :
    ¬ ∀ apply, Q apply :=
  fun h => stepForm1_coeff_not_continuous G v0 (hQ _ (h _))

/-- **Target 2 (1-forms), every base with a non-open set.** For every topological space `P`
with a non-open subset, every family of tangent vectors `v : P → TangentData P`, every
coordinate `n`, and every predicate `Q` entailing continuity of
`p ↦ (apply p (v p)).coords n`, `¬ ∀ apply, Q apply`. -/
theorem form1_reading_false_of_not_isOpen (U : Set P) (hU : ¬ IsOpen U)
    (v : P → TangentData P) (n : ℕ)
    (Q : (P → TangentData P → LieAlgebraOf G) → Prop)
    (hQ : ∀ apply, Q apply → Continuous (fun p => (apply p (v p)).coords n)) :
    ¬ ∀ apply, Q apply :=
  fun h => indForm1_coeff_not_continuous G U hU v n (hQ _ (h _))

/-- **Exactly where the continuity reading has content.** For every base `P`, family `v` and
coordinate `n`: every 1-form has a continuous coefficient `p ↦ (apply p (v p)).coords n` iff
`P` is discrete. So the continuity reading of the axiom is false at every non-discrete base
and vacuous at every discrete one. -/
theorem form1_coeffContinuity_iff_discrete (v : P → TangentData P) (n : ℕ) :
    (∀ apply : P → TangentData P → LieAlgebraOf G,
        Continuous (fun p => (apply p (v p)).coords n)) ↔ DiscreteTopology P := by
  constructor
  · intro h
    rw [discreteTopology_iff_forall_isOpen]
    intro U
    by_contra hU
    exact indForm1_coeff_not_continuous G U hU v n (h _)
  · intro _ _
    exact continuous_of_discreteTopology

/-- **Fibre-linearity does not rescue it.** The axiom's shape restricted to 1-forms satisfying
the in-tree `linear_in_coords` condition, with the conclusion read as continuity of the
coefficient along a family `v` with `(v p).coords n = 1`, is false at every base with a
non-open set. -/
theorem linear_form1_reading_false_of_not_isOpen (U : Set P) (hU : ¬ IsOpen U)
    (v : P → TangentData P) (n : ℕ) (hv : ∀ p, (v p).coords n = 1) :
    ¬ ∀ apply : P → TangentData P → LieAlgebraOf G,
        (∀ (p : P) (u w : TangentData P),
          (apply p ⟨p, fun k => u.coords k + w.coords k⟩).coords =
            fun k => (apply p u).coords k + (apply p w).coords k) →
        Continuous (fun p => (apply p (v p)).coords n) :=
  fun h => linIndForm1_coeff_not_continuous G U hU v n hv
    (h (linIndForm1 G U) (linIndForm1_linear G U))

/-- The same at `P = ℝ`, along the constant coordinate field `p ↦ ⟨p, fun _ => 1⟩`
(the physicist's component `ω_0(p) = ω_p(∂)` for that field). -/
theorem linear_form1_reading_false :
    ¬ ∀ apply : ℝ → TangentData ℝ → LieAlgebraOf G,
        (∀ (p : ℝ) (u w : TangentData ℝ),
          (apply p ⟨p, fun k => u.coords k + w.coords k⟩).coords =
            fun k => (apply p u).coords k + (apply p w).coords k) →
        Continuous (fun p => (apply p ⟨p, fun _ => 1⟩).coords 0) :=
  linear_form1_reading_false_of_not_isOpen G (Set.Ici (0 : ℝ)) not_isOpen_Ici_zero
    (fun p => ⟨p, fun _ => 1⟩) 0 (fun _ => rfl)

/-- **The docstring's `Smooth (uncurry apply)`.** For ANY topologies on `TangentData P` and on
`LieAlgebraOf G` (none exists in Mathlib or in the tree, so they are explicit instance
arguments) in which the coordinate readout `x ↦ x.coords n` is continuous, a 1-form whose
coefficient at a fixed `v0` is discontinuous has a discontinuous `Function.uncurry apply`. -/
theorem form1_not_continuous_uncurry_of_coeff
    [TopologicalSpace (TangentData P)] [TopologicalSpace (LieAlgebraOf G)] (n : ℕ)
    (heval : Continuous (fun x : LieAlgebraOf G => x.coords n))
    (apply : P → TangentData P → LieAlgebraOf G) (v0 : TangentData P)
    (h : ¬ Continuous (fun p => (apply p v0).coords n)) :
    ¬ Continuous (Function.uncurry apply) := by
  intro hc
  apply h
  have hsec : Continuous (fun p : P => (p, v0)) := continuous_id.prodMk continuous_const
  exact heval.comp (hc.comp hsec)

/-- `stepForm1` is discontinuous after uncurrying, in every such pair of topologies. -/
theorem stepForm1_uncurry_not_continuous
    (τT : TopologicalSpace (TangentData ℝ)) [TopologicalSpace (LieAlgebraOf G)] (n : ℕ)
    (heval : Continuous (fun x : LieAlgebraOf G => x.coords n)) :
    ¬ Continuous (Function.uncurry (stepForm1 G)) := by
  rw [stepForm1_eq_indForm1]
  exact form1_not_continuous_uncurry_of_coeff G n heval _ ⟨0, fun _ => 0⟩
    (indForm1_coeff_not_continuous G _ not_isOpen_Ici_zero (fun _ => ⟨0, fun _ => 0⟩) n)

/-- Control: into the indiscrete topology `⊤` on `LieAlgebraOf G` every map is continuous,
`stepForm1` included (the s346 iter-20 "vacuously true via the indiscrete topology" remark,
made concrete). -/
theorem stepForm1_uncurry_continuous_indiscrete (τT : TopologicalSpace (TangentData ℝ)) :
    @Continuous (ℝ × TangentData ℝ) (LieAlgebraOf G) _ ⊤ (Function.uncurry (stepForm1 G)) :=
  continuous_top

/-- Corollary: under `⊤` the coordinate readout is not continuous, so the hypothesis `heval`
is load-bearing and is genuinely violated by `⊤`. -/
theorem coords_not_continuous_indiscrete (n : ℕ) :
    ¬ @Continuous (LieAlgebraOf G) ℝ ⊤ _ (fun x : LieAlgebraOf G => x.coords n) := by
  intro h
  let τL : TopologicalSpace (LieAlgebraOf G) := ⊤
  exact stepForm1_uncurry_not_continuous G ⊥ n h (stepForm1_uncurry_continuous_indiscrete G ⊥)

/-- **Target 3 (1-forms): the in-tree opaque (pure kernel).** At `P = ℝ`, for every
topological group `G` and every fixed `v0`, "the opaque `LieAlgValued1FormIsSmooth` entails
continuity of the coefficient `p ↦ (apply p v0).coords 0`" and "it holds for every `apply`"
(the statement of `LieAlgValued1FormIsSmooth.placeholder` there) cannot both hold. Does not
use the axiom. -/
theorem opaque1_entailing_continuity_incompatible (v0 : TangentData ℝ) :
    ¬ ((∀ apply : ℝ → TangentData ℝ → LieAlgebraOf G,
          LieAlgValued1FormIsSmooth G ℝ apply → Continuous (fun p => (apply p v0).coords 0)) ∧
       (∀ apply : ℝ → TangentData ℝ → LieAlgebraOf G, LieAlgValued1FormIsSmooth G ℝ apply)) :=
  fun ⟨hent, hall⟩ => form1_reading_entailing_continuity_false G v0 _ hent hall

/-- The same at every non-discrete base `P`, every family `v` and every coordinate `n`. Does not
use the axiom. -/
theorem opaque1_entailing_continuity_incompatible_of_not_discrete
    (hP : ¬ DiscreteTopology P) (v : P → TangentData P) (n : ℕ) :
    ¬ ((∀ apply : P → TangentData P → LieAlgebraOf G,
          LieAlgValued1FormIsSmooth G P apply →
            Continuous (fun p => (apply p (v p)).coords n)) ∧
       (∀ apply : P → TangentData P → LieAlgebraOf G, LieAlgValued1FormIsSmooth G P apply)) :=
  fun ⟨hent, hall⟩ =>
    hP ((form1_coeffContinuity_iff_discrete G v n).mp fun apply => hent apply (hall apply))

/-- **Uses the project axiom `PhysProof.LieAlgValued1FormIsSmooth.placeholder` (disclosed).**
In the current environment the opaque does not entail continuity of the coefficient at `v0`,
at `P = ℝ`, for any topological group `G`. -/
theorem placeholder1_does_not_entail_continuity (v0 : TangentData ℝ) :
    ¬ ∀ apply : ℝ → TangentData ℝ → LieAlgebraOf G,
        LieAlgValued1FormIsSmooth G ℝ apply → Continuous (fun p => (apply p v0).coords 0) :=
  fun hent => opaque1_entailing_continuity_incompatible G v0
    ⟨hent, fun apply => LieAlgValued1FormIsSmooth.placeholder apply⟩

/-- **Uses the project axiom `PhysProof.LieAlgValued1FormIsSmooth.placeholder` (disclosed).** An
inhabitant of the in-tree `LieAlgValued1Form G ℝ` built from the fibre-linear step form
`linIndForm1 G [0, ∞)`; its `smooth` field is the structure's default, the axiom. -/
def discontinuousLieAlgValued1Form : LieAlgValued1Form G ℝ where
  apply := linIndForm1 G (Set.Ici (0 : ℝ))
  linear_in_coords := linIndForm1_linear G _

/-- **Uses the project axiom `PhysProof.LieAlgValued1FormIsSmooth.placeholder` (disclosed).** The
in-tree `LieAlgValued1Form G ℝ` has an inhabitant whose coefficient along the constant
coordinate field `p ↦ ⟨p, fun _ => 1⟩` is discontinuous, for every topological group `G`. -/
theorem lieAlgValued1Form_discontinuous_exists :
    ∃ ω : LieAlgValued1Form G ℝ, ¬ Continuous (fun p => (ω.apply p ⟨p, fun _ => 1⟩).coords 0) :=
  ⟨discontinuousLieAlgValued1Form G,
    linIndForm1_coeff_not_continuous G _ not_isOpen_Ici_zero (fun p => ⟨p, fun _ => 1⟩) 0
      (fun _ => rfl)⟩

end Forms1

/-! ## Part C: Lie-algebra-valued 2-forms -/

section Forms2

variable (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
variable {P : Type*} [TopologicalSpace P]

/-- The 2-form `F_p(u, v) := 1_U(p)` in every coordinate, for every pair of tangent vectors. It
has the exact type `P → TangentData P → TangentData P → LieAlgebraOf G` that
`LieAlgValued2FormIsSmooth` and its axiom take. -/
def indForm2 (U : Set P) : P → TangentData P → TangentData P → LieAlgebraOf G :=
  fun p _ _ => ⟨fun _ => ind U p⟩

/-- The step 2-form on `P = ℝ`: every coordinate is `if 0 ≤ p then 1 else 0`. -/
def stepForm2 : ℝ → TangentData ℝ → TangentData ℝ → LieAlgebraOf G :=
  fun p _ _ => ⟨fun _ => if 0 ≤ p then 1 else 0⟩

theorem stepForm2_coords_zero (p : ℝ) (u v : TangentData ℝ) :
    (stepForm2 G p u v).coords 0 = if 0 ≤ p then 1 else 0 := rfl

/-- The `k`-th coordinate vector at `p`. -/
def coordVec (k : ℕ) (p : P) : TangentData P := ⟨p, fun i => if i = k then 1 else 0⟩

/-- The antisymmetric 2-form `F_p(u, v) := 1_U(p) · (u₀ v₁ - u₁ v₀)` in every coordinate. -/
def areaIndForm2 (U : Set P) : P → TangentData P → TangentData P → LieAlgebraOf G :=
  fun p u v => ⟨fun _ => ind U p * (u.coords 0 * v.coords 1 - u.coords 1 * v.coords 0)⟩

/-- `areaIndForm2` satisfies the `antisymm` field of the in-tree `LieAlgValued2Form`. -/
theorem areaIndForm2_antisymm (U : Set P) (p : P) (u v : TangentData P) :
    areaIndForm2 G U p u v = -(areaIndForm2 G U p v u) := by
  show (⟨fun _ => ind U p * (u.coords 0 * v.coords 1 - u.coords 1 * v.coords 0)⟩ :
      LieAlgebraOf G) =
    ⟨fun _ => -(ind U p * (v.coords 0 * u.coords 1 - v.coords 1 * u.coords 0))⟩
  congr 1; funext _; ring

/-- `areaIndForm2` satisfies the `bilinear_left` field of the in-tree `LieAlgValued2Form`. -/
theorem areaIndForm2_bilinear_left (U : Set P) (p : P) (u₁ u₂ v : TangentData P) :
    areaIndForm2 G U p ⟨u₁.basePoint, fun i => u₁.coords i + u₂.coords i⟩ v =
      areaIndForm2 G U p u₁ v + areaIndForm2 G U p u₂ v := by
  show (⟨fun _ => ind U p * ((u₁.coords 0 + u₂.coords 0) * v.coords 1 -
        (u₁.coords 1 + u₂.coords 1) * v.coords 0)⟩ : LieAlgebraOf G) =
    ⟨fun _ => ind U p * (u₁.coords 0 * v.coords 1 - u₁.coords 1 * v.coords 0) +
      ind U p * (u₂.coords 0 * v.coords 1 - u₂.coords 1 * v.coords 0)⟩
  congr 1; funext _; ring

theorem areaIndForm2_coeff_coordVec (U : Set P) (n : ℕ) :
    (fun p => (areaIndForm2 G U p (coordVec 0 p) (coordVec 1 p)).coords n) = ind U := by
  funext p; simp [areaIndForm2, coordVec]

/-- For a non-open `U`, every coordinate coefficient of `indForm2 G U`, along ANY two families
of tangent vectors, is discontinuous. -/
theorem indForm2_coeff_not_continuous (U : Set P) (hU : ¬ IsOpen U)
    (u v : P → TangentData P) (n : ℕ) :
    ¬ Continuous (fun p => (indForm2 G U p (u p) (v p)).coords n) :=
  ind_not_continuous U hU

theorem areaIndForm2_coeff_not_continuous (U : Set P) (hU : ¬ IsOpen U) (n : ℕ) :
    ¬ Continuous (fun p => (areaIndForm2 G U p (coordVec 0 p) (coordVec 1 p)).coords n) := by
  rw [areaIndForm2_coeff_coordVec G U n]; exact ind_not_continuous U hU

/-- **Target 1 (2-forms).** For every fixed pair `u0, v0`, the coefficient
`p ↦ (stepForm2 G p u0 v0).coords 0` is the step function, hence not continuous. -/
theorem stepForm2_coeff_not_continuous (u0 v0 : TangentData ℝ) :
    ¬ Continuous (fun p => (stepForm2 G p u0 v0).coords 0) :=
  step_not_continuous

/-- **Target 2 (2-forms), at `P = ℝ`.** For every topological group `G`, every fixed pair of
tangent vectors `u0, v0` and EVERY predicate `Q` on 2-forms entailing continuity of
`p ↦ (apply p u0 v0).coords 0`, `¬ ∀ apply, Q apply`. -/
theorem form2_reading_entailing_continuity_false (u0 v0 : TangentData ℝ)
    (Q : (ℝ → TangentData ℝ → TangentData ℝ → LieAlgebraOf G) → Prop)
    (hQ : ∀ apply, Q apply → Continuous (fun p => (apply p u0 v0).coords 0)) :
    ¬ ∀ apply, Q apply :=
  fun h => stepForm2_coeff_not_continuous G u0 v0 (hQ _ (h _))

/-- **Target 2 (2-forms), every base with a non-open set**, every two families of tangent
vectors and every coordinate. -/
theorem form2_reading_false_of_not_isOpen (U : Set P) (hU : ¬ IsOpen U)
    (u v : P → TangentData P) (n : ℕ)
    (Q : (P → TangentData P → TangentData P → LieAlgebraOf G) → Prop)
    (hQ : ∀ apply, Q apply → Continuous (fun p => (apply p (u p) (v p)).coords n)) :
    ¬ ∀ apply, Q apply :=
  fun h => indForm2_coeff_not_continuous G U hU u v n (hQ _ (h _))

/-- Every 2-form has a continuous coefficient `p ↦ (apply p (u p) (v p)).coords n` iff `P` is
discrete. -/
theorem form2_coeffContinuity_iff_discrete (u v : P → TangentData P) (n : ℕ) :
    (∀ apply : P → TangentData P → TangentData P → LieAlgebraOf G,
        Continuous (fun p => (apply p (u p) (v p)).coords n)) ↔ DiscreteTopology P := by
  constructor
  · intro h
    rw [discreteTopology_iff_forall_isOpen]
    intro U
    by_contra hU
    exact indForm2_coeff_not_continuous G U hU u v n (h _)
  · intro _ _
    exact continuous_of_discreteTopology

/-- **Antisymmetry and left additivity do not rescue it.** The axiom's shape restricted to
2-forms satisfying both in-tree structure conditions, read as continuity of the coefficient on
the coordinate vectors `coordVec 0 p`, `coordVec 1 p`, is false at every base with a non-open
set. -/
theorem antisymm_form2_reading_false_of_not_isOpen (U : Set P) (hU : ¬ IsOpen U) (n : ℕ) :
    ¬ ∀ apply : P → TangentData P → TangentData P → LieAlgebraOf G,
        (∀ (p : P) (u v : TangentData P), apply p u v = -(apply p v u)) →
        (∀ (p : P) (u₁ u₂ v : TangentData P),
          apply p ⟨u₁.basePoint, fun i => u₁.coords i + u₂.coords i⟩ v =
            apply p u₁ v + apply p u₂ v) →
        Continuous (fun p => (apply p (coordVec 0 p) (coordVec 1 p)).coords n) :=
  fun h => areaIndForm2_coeff_not_continuous G U hU n
    (h (areaIndForm2 G U) (areaIndForm2_antisymm G U) (areaIndForm2_bilinear_left G U))

/-- **The docstring's `Smooth (fun p u v => apply p u v)`.** For ANY topologies on
`TangentData P` and `LieAlgebraOf G` in which `x ↦ x.coords n` is continuous, a 2-form whose
coefficient at a fixed pair `u0, v0` is discontinuous is discontinuous as a map
`P × TangentData P × TangentData P → LieAlgebraOf G`. -/
theorem form2_not_continuous_uncurry_of_coeff
    [TopologicalSpace (TangentData P)] [TopologicalSpace (LieAlgebraOf G)] (n : ℕ)
    (heval : Continuous (fun x : LieAlgebraOf G => x.coords n))
    (apply : P → TangentData P → TangentData P → LieAlgebraOf G) (u0 v0 : TangentData P)
    (h : ¬ Continuous (fun p => (apply p u0 v0).coords n)) :
    ¬ Continuous (fun x : P × TangentData P × TangentData P => apply x.1 x.2.1 x.2.2) := by
  intro hc
  apply h
  have hsec : Continuous (fun p : P => (p, u0, v0)) :=
    continuous_id.prodMk (continuous_const.prodMk continuous_const)
  exact heval.comp (hc.comp hsec)

/-- **Target 3 (2-forms): the in-tree opaque (pure kernel).** At `P = ℝ`, for every
topological group `G` and every fixed pair `u0, v0`, "the opaque `LieAlgValued2FormIsSmooth`
entails continuity of `p ↦ (apply p u0 v0).coords 0`" and "it holds for every `apply`" (the
statement of `LieAlgValued2FormIsSmooth.placeholder` there) cannot both hold. Does not use
the axiom. -/
theorem opaque2_entailing_continuity_incompatible (u0 v0 : TangentData ℝ) :
    ¬ ((∀ apply : ℝ → TangentData ℝ → TangentData ℝ → LieAlgebraOf G,
          LieAlgValued2FormIsSmooth G ℝ apply →
            Continuous (fun p => (apply p u0 v0).coords 0)) ∧
       (∀ apply : ℝ → TangentData ℝ → TangentData ℝ → LieAlgebraOf G,
          LieAlgValued2FormIsSmooth G ℝ apply)) :=
  fun ⟨hent, hall⟩ => form2_reading_entailing_continuity_false G u0 v0 _ hent hall

/-- The same at every non-discrete base `P`, every two families and every coordinate. Does
not use the axiom. -/
theorem opaque2_entailing_continuity_incompatible_of_not_discrete
    (hP : ¬ DiscreteTopology P) (u v : P → TangentData P) (n : ℕ) :
    ¬ ((∀ apply : P → TangentData P → TangentData P → LieAlgebraOf G,
          LieAlgValued2FormIsSmooth G P apply →
            Continuous (fun p => (apply p (u p) (v p)).coords n)) ∧
       (∀ apply : P → TangentData P → TangentData P → LieAlgebraOf G,
          LieAlgValued2FormIsSmooth G P apply)) :=
  fun ⟨hent, hall⟩ =>
    hP ((form2_coeffContinuity_iff_discrete G u v n).mp fun apply => hent apply (hall apply))

/-- **Uses the project axiom `PhysProof.LieAlgValued2FormIsSmooth.placeholder` (disclosed).**
In the current environment the opaque does not entail continuity of the coefficient at
`u0, v0`, at `P = ℝ`, for any topological group `G`. -/
theorem placeholder2_does_not_entail_continuity (u0 v0 : TangentData ℝ) :
    ¬ ∀ apply : ℝ → TangentData ℝ → TangentData ℝ → LieAlgebraOf G,
        LieAlgValued2FormIsSmooth G ℝ apply → Continuous (fun p => (apply p u0 v0).coords 0) :=
  fun hent => opaque2_entailing_continuity_incompatible G u0 v0
    ⟨hent, fun apply => LieAlgValued2FormIsSmooth.placeholder apply⟩

/-- **Uses the project axiom `PhysProof.LieAlgValued2FormIsSmooth.placeholder` (disclosed).** An
inhabitant of the in-tree `LieAlgValued2Form G ℝ` built from the antisymmetric step form
`areaIndForm2 G [0, ∞)`; its `smooth` field is the axiom. -/
def discontinuousLieAlgValued2Form : LieAlgValued2Form G ℝ where
  apply := areaIndForm2 G (Set.Ici (0 : ℝ))
  antisymm := areaIndForm2_antisymm G _
  bilinear_left := areaIndForm2_bilinear_left G _
  smooth := LieAlgValued2FormIsSmooth.placeholder _

/-- **Uses the project axiom `PhysProof.LieAlgValued2FormIsSmooth.placeholder` (disclosed).** The
in-tree `LieAlgValued2Form G ℝ` has an inhabitant whose coefficient on the coordinate vectors
`coordVec 0 p`, `coordVec 1 p` is discontinuous, for every topological group `G`. -/
theorem lieAlgValued2Form_discontinuous_exists :
    ∃ F : LieAlgValued2Form G ℝ,
      ¬ Continuous (fun p => (F.apply p (coordVec 0 p) (coordVec 1 p)).coords 0) :=
  ⟨discontinuousLieAlgValued2Form G,
    areaIndForm2_coeff_not_continuous G _ not_isOpen_Ici_zero 0⟩

end Forms2

/-! ## Part D: twins of the negative controls -/

section Twins

variable (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
variable {P : Type*} [TopologicalSpace P]

/-- The constant 1-form with value `c` in every coordinate. -/
def constForm1 (c : ℝ) : P → TangentData P → LieAlgebraOf G := fun _ _ => ⟨fun _ => c⟩

/-- The constant 2-form with value `c` in every coordinate. -/
def constForm2 (c : ℝ) : P → TangentData P → TangentData P → LieAlgebraOf G :=
  fun _ _ _ => ⟨fun _ => c⟩

/-- Twin of mutant M1: a constant form has continuous coefficients (so the jump, not the
coordinate readout, is what breaks continuity). -/
theorem constForm1_coeff_continuous (c : ℝ) (v : P → TangentData P) (n : ℕ) :
    Continuous (fun p => (constForm1 G c p (v p)).coords n) := continuous_const

theorem constForm2_coeff_continuous (c : ℝ) (u v : P → TangentData P) (n : ℕ) :
    Continuous (fun p => (constForm2 G c p (u p) (v p)).coords n) := continuous_const

/-- `indForm1` of the open set `univ` is the constant form `1`. -/
theorem indForm1_univ : indForm1 G (Set.univ : Set P) = constForm1 G 1 := by
  funext p v
  show (⟨fun _ => ind Set.univ p⟩ : LieAlgebraOf G) = ⟨fun _ => 1⟩
  simp [ind]

/-- Twin of mutant M7: along the zero vector field the fibre-linear step form has coefficient
`0`, which is continuous (a fibre-linear form vanishes on the zero vector), so the hypothesis
`(v p).coords n = 1` of `linIndForm1_coeff_not_continuous` is load-bearing. -/
theorem linIndForm1_zero_field_coeff_continuous (U : Set P) (n : ℕ) :
    Continuous (fun p => (linIndForm1 G U p ⟨p, fun _ => 0⟩).coords n) := by
  simp only [linIndForm1, mul_zero]
  exact continuous_const

/-- Twin of mutant M3: on the discrete base `ℕ` every 1-form coefficient is continuous. -/
theorem nat_form1_coeff_continuous (v : ℕ → TangentData ℕ) (n : ℕ)
    (apply : ℕ → TangentData ℕ → LieAlgebraOf G) :
    Continuous (fun p => (apply p (v p)).coords n) :=
  (form1_coeffContinuity_iff_discrete G v n).mpr inferInstance apply

/-- Twin of the codomain-topology control: into the indiscrete topology on `ℝ` the step is
continuous. -/
theorem step_continuous_indiscrete : @Continuous ℝ ℝ _ ⊤ step := continuous_top

/-- Twin of the base-topology control: out of the discrete topology on `ℝ` the step is
continuous. -/
theorem step_continuous_discrete_base : @Continuous ℝ ℝ ⊥ _ step := continuous_bot

/-- Twin of mutant M6 (1-form side): the constant step form violates fibre-linearity, so the
in-tree structure needs `linIndForm1`. -/
theorem stepForm1_not_linear :
    ¬ ∀ (p : ℝ) (u v : TangentData ℝ),
        (stepForm1 G p ⟨p, fun n => u.coords n + v.coords n⟩).coords =
          fun n => (stepForm1 G p u).coords n + (stepForm1 G p v).coords n := by
  intro h
  have h0 := congrFun (h 0 ⟨0, fun _ => 0⟩ ⟨0, fun _ => 0⟩) 0
  simp only [stepForm1, le_refl, ↓reduceIte] at h0
  norm_num at h0

/-- Twin of mutant M6: the constant step 2-form is not antisymmetric, so the in-tree structure
needs `areaIndForm2`. -/
theorem stepForm2_not_antisymm :
    ¬ ∀ (p : ℝ) (u v : TangentData ℝ), stepForm2 G p u v = -(stepForm2 G p v u) := by
  intro h
  have h0 := congrArg (fun x : LieAlgebraOf G => x.coords 0)
    (h 0 ⟨0, fun _ => 0⟩ ⟨0, fun _ => 0⟩)
  change (if (0 : ℝ) ≤ 0 then (1 : ℝ) else 0) = -(if (0 : ℝ) ≤ 0 then (1 : ℝ) else 0) at h0
  norm_num at h0

end Twins

/-! ## Part E: the in-tree curvature forms are identically zero (the indicator shape is latent)

`localFieldStrength` (`Curvature.lean:474`) has the "pull back on `U`, `0` off `U`" shape of
Parts A-C. While `LieAlgebraOf.bracket` (`Curvature.lean:327`) is the zero placeholder and
`CurvatureForm` (`Curvature.lean:371`) carries only the bracket term (no `dω`), the value on
`U` is also `0`, so `localFieldStrength` is the zero form and every coefficient is constant.
The in-tree docstring of `CurvatureForm.is_horizontal` already says in prose that
`CurvatureForm` is identically zero, and that theorem proves it under a verticality hypothesis
it does not use. The statements below are the hypothesis-free versions.

All four use `PhysProof.LieAlgValued2FormIsSmooth.placeholder` (disclosed, pinned by
`#guard_msgs`). The axiom does no work in the proofs (each is `rfl`, a case split ending in
`rfl`, or a rewrite by one of those); it enters because `CurvatureForm` and
`localFieldStrength` fill their `smooth` fields with it, and `#print axioms` follows
definitions. -/

section InTree

variable {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
variable {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]

/-- **Uses the project axiom `PhysProof.LieAlgValued2FormIsSmooth.placeholder` (disclosed;
through the definition of `CurvatureForm`, not through the proof).** With the zero bracket
placeholder, the in-tree curvature form is identically zero, for every principal bundle,
connection form, point and pair of tangent vectors. -/
theorem curvatureForm_apply_eq_zero (PB : PrincipalBundle G P M)
    (ω : ConnectionForm G P M PB) (p : P) (u v : TangentData P) :
    (CurvatureForm PB ω).apply p u v = LieAlgebraOf.zero G := rfl

/-- **Uses the project axiom `PhysProof.LieAlgValued2FormIsSmooth.placeholder` (disclosed;
through the definition).** Every coefficient of the in-tree curvature form along any families
of tangent vectors is constant (`0`), hence continuous for the given topology on `P`. -/
theorem curvatureForm_coeff_continuous (PB : PrincipalBundle G P M)
    (ω : ConnectionForm G P M PB) (u v : P → TangentData P) (n : ℕ) :
    Continuous (fun p => ((CurvatureForm PB ω).apply p (u p) (v p)).coords n) := by
  simp only [curvatureForm_apply_eq_zero, LieAlgebraOf.zero]
  exact continuous_const

/-- **Uses the project axiom `PhysProof.LieAlgValued2FormIsSmooth.placeholder` (disclosed;
through the definition of `localFieldStrength`).** The in-tree local field strength is
identically zero, on `U` and off `U`, for every principal bundle, connection form, set `U` and
local section over `U`: its "zero off `U`" branch has the indicator shape of Parts A-C, but its
"on `U`" branch is the zero curvature form, so no jump occurs. -/
theorem localFieldStrength_apply_eq_zero (PB : PrincipalBundle G P M)
    (ω : ConnectionForm G P M PB) (U : Set M) (σ : PrincipalBundle.LocalSection PB U)
    (x : M) (u v : TangentData M) :
    (localFieldStrength PB ω U σ).apply x u v = LieAlgebraOf.zero G := by
  unfold localFieldStrength
  dsimp only
  split <;> rfl

/-- **Uses the project axiom `PhysProof.LieAlgValued2FormIsSmooth.placeholder` (disclosed;
through the definition).** Every coefficient of the in-tree local field strength along any
families of tangent vectors is continuous on `M`, whatever `U` is (open or not). So, while the
bracket placeholder stands and no `dω` term exists, `localFieldStrength` is NOT a live instance
of the discontinuity refuted in Parts A-C; it would become one only if its value on `U` stopped
being `0`. -/
theorem localFieldStrength_coeff_continuous (PB : PrincipalBundle G P M)
    (ω : ConnectionForm G P M PB) (U : Set M) (σ : PrincipalBundle.LocalSection PB U)
    (u v : M → TangentData M) (n : ℕ) :
    Continuous (fun x => ((localFieldStrength PB ω U σ).apply x (u x) (v x)).coords n) := by
  simp only [localFieldStrength_apply_eq_zero, LieAlgebraOf.zero]
  exact continuous_const

end InTree

/-! ## Part F: the in-tree local gauge potential is a LIVE instance of the jump

`ConnectionForm.localGaugePotential` (`Connection.lean:529-544`) is "pull the connection form
back through the section on `U`, `0` off `U`". Unlike the curvature (Part E), the value on `U`
is not zero in general. Built from three in-tree objects, the trivial bundle
`CrossChartWitness.trivBundle : PrincipalBundle G (ℝ × G) ℝ` (`CrossChartLift.lean:645`), the
connection `HorizontalLiftGap.canonicalConnection` (`HorizontalLiftGap.lean:136`), and the
constant gauge `σ(x) = (x, 1)` over the OPEN half-line `U = (0, ∞)`, its coefficient along a
unit-coordinate tangent vector is `1_{(0,∞)}`, which jumps at the boundary point `0`. The jump
comes from the extension by zero at `∂U`, not from the connection or the gauge: over
`U = univ` (the global gauge) the same coefficient is the constant `1`.

The engine here is the closed-set dual of `ind_not_continuous`: an indicator of a set that is
not CLOSED is not continuous (preimage of `(-∞, 1/2)` is `Uᶜ`). That is what makes an open
patch suffice. -/

section LiveGaugePotential

variable {P : Type*}

/-- The preimage of `(-∞, 1/2)` under `1_U` is the complement `Uᶜ`. -/
theorem ind_preimage_Iio_half (U : Set P) : ind U ⁻¹' Set.Iio (1 / 2 : ℝ) = Uᶜ := by
  ext p
  by_cases hp : p ∈ U
  · simp [ind, hp]; norm_num
  · simp [ind, hp]

/-- **Engine (closed-set dual).** If `U` is not closed, the indicator `1_U` is not continuous.
This covers open patches with a boundary, such as `(0, ∞) ⊆ ℝ`. -/
theorem ind_not_continuous_of_not_isClosed [TopologicalSpace P] (U : Set P)
    (hU : ¬ IsClosed U) : ¬ Continuous (ind U) := by
  intro h
  apply hU
  rw [← isOpen_compl_iff, ← ind_preimage_Iio_half U]
  exact isOpen_Iio.preimage h

/-- `(0, ∞)` is not closed in `ℝ`: it is open, nonempty and not everything, and `ℝ` is
connected. -/
theorem not_isClosed_Ioi_zero : ¬ IsClosed (Set.Ioi (0 : ℝ)) := by
  intro h
  have hc : IsClopen (Set.Ioi (0 : ℝ)) := ⟨h, isOpen_Ioi⟩
  rcases isClopen_iff.mp hc with he | hu
  · have h1 : (1 : ℝ) ∈ Set.Ioi (0 : ℝ) := Set.mem_Ioi.mpr one_pos
    rw [he] at h1; exact h1
  · have h0 : (0 : ℝ) ∈ Set.Ioi (0 : ℝ) := by rw [hu]; trivial
    exact lt_irrefl (0 : ℝ) (Set.mem_Ioi.mp h0)

open scoped PhysProof.CrossChartWitness

variable (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]

/-- The constant gauge `σ(x) = (x, 1)` over a set `U ⊆ ℝ` in the in-tree trivial bundle
`CrossChartWitness.trivBundle`. The in-tree `LocalSection` asks only that `σ(x)` lie over `x`. -/
def constSection (U : Set ℝ) :
    PrincipalBundle.LocalSection (CrossChartWitness.trivBundle (G := G)) U where
  toFun x _ := (x, 1)
  in_fiber _ _ := rfl

/-- **Uses the project axiom `PhysProof.LieAlgValued1FormIsSmooth.placeholder` (disclosed;
through the definitions of `localGaugePotential` and `canonicalConnection`, not through the
proof).** For every `U ⊆ ℝ`, the coefficient of the in-tree local gauge potential of the
canonical connection on the trivial bundle, in the constant gauge over `U`, along the tangent
vector with all coordinates `1`, is the indicator `1_U`. -/
theorem localGaugePotential_trivBundle_coeff_eq (U : Set ℝ) (x : ℝ) :
    ((ConnectionForm.localGaugePotential
        (HorizontalLiftGap.canonicalConnection (CrossChartWitness.trivBundle (G := G)))
        U (constSection G U)).apply x ⟨x, fun _ => 1⟩).coords 0 = ind U x := by
  by_cases hx : x ∈ U
  · simp [ConnectionForm.localGaugePotential, HorizontalLiftGap.canonicalConnection,
      HorizontalLiftGap.canonicalForm, ind, hx]
  · simp [ConnectionForm.localGaugePotential, ind, hx, LieAlgebraOf.zero]

/-- **Uses the project axiom `PhysProof.LieAlgValued1FormIsSmooth.placeholder` (disclosed;
through the definitions).** A live in-tree discontinuity, for every topological group `G`: the
in-tree `localGaugePotential` of the in-tree canonical connection on the in-tree trivial bundle,
in the constant gauge over the OPEN half-line `(0, ∞)`, has a coefficient that jumps at `0`. Its
`smooth` field is supplied by the axiom. Under any reading of `LieAlgValued1FormIsSmooth` that
entails this coefficient's continuity, the in-tree definition of `localGaugePotential` could not
be completed for this input. -/
theorem localGaugePotential_trivBundle_coeff_not_continuous :
    ¬ Continuous (fun x : ℝ => ((ConnectionForm.localGaugePotential
        (HorizontalLiftGap.canonicalConnection (CrossChartWitness.trivBundle (G := G)))
        (Set.Ioi (0 : ℝ)) (constSection G (Set.Ioi (0 : ℝ)))).apply x
          ⟨x, fun _ => 1⟩).coords 0) := by
  rw [show (fun x : ℝ => ((ConnectionForm.localGaugePotential
        (HorizontalLiftGap.canonicalConnection (CrossChartWitness.trivBundle (G := G)))
        (Set.Ioi (0 : ℝ)) (constSection G (Set.Ioi (0 : ℝ)))).apply x
          ⟨x, fun _ => 1⟩).coords 0) = ind (Set.Ioi (0 : ℝ)) from
      funext (localGaugePotential_trivBundle_coeff_eq G _)]
  exact ind_not_continuous_of_not_isClosed _ not_isClosed_Ioi_zero

/-- **Uses the project axiom `PhysProof.LieAlgValued1FormIsSmooth.placeholder` (disclosed;
through the definitions).** Twin of mutant M8: in the GLOBAL constant gauge (`U = univ`) the same
coefficient is the constant `1`, so it is continuous. The jump of
`localGaugePotential_trivBundle_coeff_not_continuous` comes from the boundary of the patch. -/
theorem localGaugePotential_trivBundle_univ_coeff_continuous :
    Continuous (fun x : ℝ => ((ConnectionForm.localGaugePotential
        (HorizontalLiftGap.canonicalConnection (CrossChartWitness.trivBundle (G := G)))
        Set.univ (constSection G Set.univ)).apply x ⟨x, fun _ => 1⟩).coords 0) := by
  rw [show (fun x : ℝ => ((ConnectionForm.localGaugePotential
        (HorizontalLiftGap.canonicalConnection (CrossChartWitness.trivBundle (G := G)))
        Set.univ (constSection G Set.univ)).apply x ⟨x, fun _ => 1⟩).coords 0)
        = ind (Set.univ : Set ℝ) from funext (localGaugePotential_trivBundle_coeff_eq G _)]
  simp only [ind, Set.indicator_univ]
  exact continuous_const

end LiveGaugePotential

end PhysProof.S1063LieFormSmooth

end

/-! ## Inline checks and concrete instances -/

#check @PhysProof.S1063LieFormSmooth.stepForm1_coeff_not_continuous
#check @PhysProof.S1063LieFormSmooth.form1_reading_entailing_continuity_false
#check @PhysProof.S1063LieFormSmooth.opaque1_entailing_continuity_incompatible
#check @PhysProof.S1063LieFormSmooth.opaque2_entailing_continuity_incompatible
#check @PhysProof.LieAlgValued1FormIsSmooth.placeholder
#check @PhysProof.S1063LieFormSmooth.localFieldStrength_coeff_continuous
#check @PhysProof.S1063LieFormSmooth.localGaugePotential_trivBundle_coeff_not_continuous
#check @PhysProof.LieAlgValued2FormIsSmooth.placeholder

/-- At the concrete topological group `Multiplicative ℝ` and the zero tangent vector at `0`. -/
example : ¬ Continuous (fun p =>
    (PhysProof.S1063LieFormSmooth.stepForm1 (Multiplicative ℝ) p ⟨0, fun _ => 0⟩).coords 0) :=
  PhysProof.S1063LieFormSmooth.stepForm1_coeff_not_continuous _ _

/-- The opaque-level incompatibility at `G = Multiplicative ℝ`, `v0 = ⟨1, fun _ => 1⟩`. -/
example : ¬ ((∀ apply : ℝ → PhysProof.TangentData ℝ → PhysProof.LieAlgebraOf (Multiplicative ℝ),
      PhysProof.LieAlgValued1FormIsSmooth (Multiplicative ℝ) ℝ apply →
        Continuous (fun p => (apply p ⟨1, fun _ => 1⟩).coords 0)) ∧
    (∀ apply : ℝ → PhysProof.TangentData ℝ → PhysProof.LieAlgebraOf (Multiplicative ℝ),
      PhysProof.LieAlgValued1FormIsSmooth (Multiplicative ℝ) ℝ apply)) :=
  PhysProof.S1063LieFormSmooth.opaque1_entailing_continuity_incompatible _ _

/-- The 2-form version at `G = Multiplicative ℝ`. -/
example : ¬ ((∀ apply : ℝ → PhysProof.TangentData ℝ → PhysProof.TangentData ℝ →
        PhysProof.LieAlgebraOf (Multiplicative ℝ),
      PhysProof.LieAlgValued2FormIsSmooth (Multiplicative ℝ) ℝ apply →
        Continuous (fun p => (apply p ⟨0, fun _ => 1⟩ ⟨0, fun _ => 0⟩).coords 0)) ∧
    (∀ apply : ℝ → PhysProof.TangentData ℝ → PhysProof.TangentData ℝ →
        PhysProof.LieAlgebraOf (Multiplicative ℝ),
      PhysProof.LieAlgValued2FormIsSmooth (Multiplicative ℝ) ℝ apply)) :=
  PhysProof.S1063LieFormSmooth.opaque2_entailing_continuity_incompatible _ _ _

/-- The antisymmetric, left-additive restricted shape at `P = ℝ`, `G = Multiplicative ℝ`. -/
example : ¬ ∀ apply : ℝ → PhysProof.TangentData ℝ → PhysProof.TangentData ℝ →
      PhysProof.LieAlgebraOf (Multiplicative ℝ),
    (∀ (p : ℝ) (u v : PhysProof.TangentData ℝ), apply p u v = -(apply p v u)) →
    (∀ (p : ℝ) (u₁ u₂ v : PhysProof.TangentData ℝ),
      apply p ⟨u₁.basePoint, fun i => u₁.coords i + u₂.coords i⟩ v =
        apply p u₁ v + apply p u₂ v) →
    Continuous (fun p => (apply p (PhysProof.S1063LieFormSmooth.coordVec 0 p)
      (PhysProof.S1063LieFormSmooth.coordVec 1 p)).coords 0) :=
  PhysProof.S1063LieFormSmooth.antisymm_form2_reading_false_of_not_isOpen _ _
    PhysProof.S1063LieFormSmooth.not_isOpen_Ici_zero 0

/-- The general-base theorem at the non-discrete base `ℝ` (it is not discrete because
`[0, ∞)` is not open). -/
example : ¬ DiscreteTopology ℝ := fun h =>
  PhysProof.S1063LieFormSmooth.not_isOpen_Ici_zero (@isOpen_discrete ℝ _ h _)

/-- The concrete coefficient values of the step form: `1` at `p = 0`, `0` at `p = -1`. -/
example : (PhysProof.S1063LieFormSmooth.stepForm1 (Multiplicative ℝ) 0 ⟨0, fun _ => 0⟩).coords 0
    = 1 := by simp [PhysProof.S1063LieFormSmooth.stepForm1]

example : (PhysProof.S1063LieFormSmooth.stepForm1 (Multiplicative ℝ) (-1) ⟨0, fun _ => 0⟩).coords 0
    = 0 := by norm_num [PhysProof.S1063LieFormSmooth.stepForm1]

/-! ## Kernel evidence -/

#print axioms PhysProof.S1063LieFormSmooth.ind
#print axioms PhysProof.S1063LieFormSmooth.ind_preimage_Ioi_half
#print axioms PhysProof.S1063LieFormSmooth.ind_not_continuous
#print axioms PhysProof.S1063LieFormSmooth.step
#print axioms PhysProof.S1063LieFormSmooth.step_eq_ind
#print axioms PhysProof.S1063LieFormSmooth.not_isOpen_Ici_zero
#print axioms PhysProof.S1063LieFormSmooth.step_not_continuous
#print axioms PhysProof.S1063LieFormSmooth.indForm1
#print axioms PhysProof.S1063LieFormSmooth.linIndForm1
#print axioms PhysProof.S1063LieFormSmooth.linIndForm1_linear
#print axioms PhysProof.S1063LieFormSmooth.indForm1_coeff_not_continuous
#print axioms PhysProof.S1063LieFormSmooth.linIndForm1_coeff_eq
#print axioms PhysProof.S1063LieFormSmooth.linIndForm1_coeff_not_continuous
#print axioms PhysProof.S1063LieFormSmooth.stepForm1
#print axioms PhysProof.S1063LieFormSmooth.stepForm1_coords_zero
#print axioms PhysProof.S1063LieFormSmooth.stepForm1_eq_indForm1
#print axioms PhysProof.S1063LieFormSmooth.stepForm1_coeff_not_continuous
#print axioms PhysProof.S1063LieFormSmooth.form1_reading_entailing_continuity_false
#print axioms PhysProof.S1063LieFormSmooth.form1_reading_false_of_not_isOpen
#print axioms PhysProof.S1063LieFormSmooth.form1_coeffContinuity_iff_discrete
#print axioms PhysProof.S1063LieFormSmooth.linear_form1_reading_false_of_not_isOpen
#print axioms PhysProof.S1063LieFormSmooth.linear_form1_reading_false
#print axioms PhysProof.S1063LieFormSmooth.form1_not_continuous_uncurry_of_coeff
#print axioms PhysProof.S1063LieFormSmooth.stepForm1_uncurry_not_continuous
#print axioms PhysProof.S1063LieFormSmooth.stepForm1_uncurry_continuous_indiscrete
#print axioms PhysProof.S1063LieFormSmooth.coords_not_continuous_indiscrete
#print axioms PhysProof.S1063LieFormSmooth.opaque1_entailing_continuity_incompatible
#print axioms PhysProof.S1063LieFormSmooth.opaque1_entailing_continuity_incompatible_of_not_discrete
#print axioms PhysProof.S1063LieFormSmooth.placeholder1_does_not_entail_continuity
#print axioms PhysProof.S1063LieFormSmooth.discontinuousLieAlgValued1Form
#print axioms PhysProof.S1063LieFormSmooth.lieAlgValued1Form_discontinuous_exists
#print axioms PhysProof.S1063LieFormSmooth.indForm2
#print axioms PhysProof.S1063LieFormSmooth.stepForm2
#print axioms PhysProof.S1063LieFormSmooth.stepForm2_coords_zero
#print axioms PhysProof.S1063LieFormSmooth.coordVec
#print axioms PhysProof.S1063LieFormSmooth.areaIndForm2
#print axioms PhysProof.S1063LieFormSmooth.areaIndForm2_antisymm
#print axioms PhysProof.S1063LieFormSmooth.areaIndForm2_bilinear_left
#print axioms PhysProof.S1063LieFormSmooth.areaIndForm2_coeff_coordVec
#print axioms PhysProof.S1063LieFormSmooth.indForm2_coeff_not_continuous
#print axioms PhysProof.S1063LieFormSmooth.areaIndForm2_coeff_not_continuous
#print axioms PhysProof.S1063LieFormSmooth.stepForm2_coeff_not_continuous
#print axioms PhysProof.S1063LieFormSmooth.form2_reading_entailing_continuity_false
#print axioms PhysProof.S1063LieFormSmooth.form2_reading_false_of_not_isOpen
#print axioms PhysProof.S1063LieFormSmooth.form2_coeffContinuity_iff_discrete
#print axioms PhysProof.S1063LieFormSmooth.antisymm_form2_reading_false_of_not_isOpen
#print axioms PhysProof.S1063LieFormSmooth.form2_not_continuous_uncurry_of_coeff
#print axioms PhysProof.S1063LieFormSmooth.opaque2_entailing_continuity_incompatible
#print axioms PhysProof.S1063LieFormSmooth.opaque2_entailing_continuity_incompatible_of_not_discrete
#print axioms PhysProof.S1063LieFormSmooth.placeholder2_does_not_entail_continuity
#print axioms PhysProof.S1063LieFormSmooth.discontinuousLieAlgValued2Form
#print axioms PhysProof.S1063LieFormSmooth.lieAlgValued2Form_discontinuous_exists
#print axioms PhysProof.S1063LieFormSmooth.constForm1
#print axioms PhysProof.S1063LieFormSmooth.constForm2
#print axioms PhysProof.S1063LieFormSmooth.constForm1_coeff_continuous
#print axioms PhysProof.S1063LieFormSmooth.constForm2_coeff_continuous
#print axioms PhysProof.S1063LieFormSmooth.indForm1_univ
#print axioms PhysProof.S1063LieFormSmooth.linIndForm1_zero_field_coeff_continuous
#print axioms PhysProof.S1063LieFormSmooth.nat_form1_coeff_continuous
#print axioms PhysProof.S1063LieFormSmooth.step_continuous_indiscrete
#print axioms PhysProof.S1063LieFormSmooth.step_continuous_discrete_base
#print axioms PhysProof.S1063LieFormSmooth.stepForm1_not_linear
#print axioms PhysProof.S1063LieFormSmooth.stepForm2_not_antisymm
#print axioms PhysProof.S1063LieFormSmooth.curvatureForm_apply_eq_zero
#print axioms PhysProof.S1063LieFormSmooth.curvatureForm_coeff_continuous
#print axioms PhysProof.S1063LieFormSmooth.localFieldStrength_apply_eq_zero
#print axioms PhysProof.S1063LieFormSmooth.localFieldStrength_coeff_continuous
#print axioms PhysProof.S1063LieFormSmooth.ind_preimage_Iio_half
#print axioms PhysProof.S1063LieFormSmooth.ind_not_continuous_of_not_isClosed
#print axioms PhysProof.S1063LieFormSmooth.not_isClosed_Ioi_zero
#print axioms PhysProof.S1063LieFormSmooth.constSection
#print axioms PhysProof.S1063LieFormSmooth.localGaugePotential_trivBundle_coeff_eq
#print axioms PhysProof.S1063LieFormSmooth.localGaugePotential_trivBundle_coeff_not_continuous
#print axioms PhysProof.S1063LieFormSmooth.localGaugePotential_trivBundle_univ_coeff_continuous

/-! ## Guards: pure kernel (fails the build if any project axiom or `sorry` enters) -/

assert_pure_kernel PhysProof.S1063LieFormSmooth.ind
assert_pure_kernel PhysProof.S1063LieFormSmooth.ind_preimage_Ioi_half
assert_pure_kernel PhysProof.S1063LieFormSmooth.ind_not_continuous
assert_pure_kernel PhysProof.S1063LieFormSmooth.step
assert_pure_kernel PhysProof.S1063LieFormSmooth.step_eq_ind
assert_pure_kernel PhysProof.S1063LieFormSmooth.not_isOpen_Ici_zero
assert_pure_kernel PhysProof.S1063LieFormSmooth.step_not_continuous
assert_pure_kernel PhysProof.S1063LieFormSmooth.indForm1
assert_pure_kernel PhysProof.S1063LieFormSmooth.linIndForm1
assert_pure_kernel PhysProof.S1063LieFormSmooth.linIndForm1_linear
assert_pure_kernel PhysProof.S1063LieFormSmooth.indForm1_coeff_not_continuous
assert_pure_kernel PhysProof.S1063LieFormSmooth.linIndForm1_coeff_eq
assert_pure_kernel PhysProof.S1063LieFormSmooth.linIndForm1_coeff_not_continuous
assert_pure_kernel PhysProof.S1063LieFormSmooth.stepForm1
assert_pure_kernel PhysProof.S1063LieFormSmooth.stepForm1_coords_zero
assert_pure_kernel PhysProof.S1063LieFormSmooth.stepForm1_eq_indForm1
assert_pure_kernel PhysProof.S1063LieFormSmooth.stepForm1_coeff_not_continuous
assert_pure_kernel PhysProof.S1063LieFormSmooth.form1_reading_entailing_continuity_false
assert_pure_kernel PhysProof.S1063LieFormSmooth.form1_reading_false_of_not_isOpen
assert_pure_kernel PhysProof.S1063LieFormSmooth.form1_coeffContinuity_iff_discrete
assert_pure_kernel PhysProof.S1063LieFormSmooth.linear_form1_reading_false_of_not_isOpen
assert_pure_kernel PhysProof.S1063LieFormSmooth.linear_form1_reading_false
assert_pure_kernel PhysProof.S1063LieFormSmooth.form1_not_continuous_uncurry_of_coeff
assert_pure_kernel PhysProof.S1063LieFormSmooth.stepForm1_uncurry_not_continuous
assert_pure_kernel PhysProof.S1063LieFormSmooth.stepForm1_uncurry_continuous_indiscrete
assert_pure_kernel PhysProof.S1063LieFormSmooth.coords_not_continuous_indiscrete
assert_pure_kernel PhysProof.S1063LieFormSmooth.opaque1_entailing_continuity_incompatible
assert_pure_kernel PhysProof.S1063LieFormSmooth.opaque1_entailing_continuity_incompatible_of_not_discrete
assert_pure_kernel PhysProof.S1063LieFormSmooth.indForm2
assert_pure_kernel PhysProof.S1063LieFormSmooth.stepForm2
assert_pure_kernel PhysProof.S1063LieFormSmooth.stepForm2_coords_zero
assert_pure_kernel PhysProof.S1063LieFormSmooth.coordVec
assert_pure_kernel PhysProof.S1063LieFormSmooth.areaIndForm2
assert_pure_kernel PhysProof.S1063LieFormSmooth.areaIndForm2_antisymm
assert_pure_kernel PhysProof.S1063LieFormSmooth.areaIndForm2_bilinear_left
assert_pure_kernel PhysProof.S1063LieFormSmooth.areaIndForm2_coeff_coordVec
assert_pure_kernel PhysProof.S1063LieFormSmooth.indForm2_coeff_not_continuous
assert_pure_kernel PhysProof.S1063LieFormSmooth.areaIndForm2_coeff_not_continuous
assert_pure_kernel PhysProof.S1063LieFormSmooth.stepForm2_coeff_not_continuous
assert_pure_kernel PhysProof.S1063LieFormSmooth.form2_reading_entailing_continuity_false
assert_pure_kernel PhysProof.S1063LieFormSmooth.form2_reading_false_of_not_isOpen
assert_pure_kernel PhysProof.S1063LieFormSmooth.form2_coeffContinuity_iff_discrete
assert_pure_kernel PhysProof.S1063LieFormSmooth.antisymm_form2_reading_false_of_not_isOpen
assert_pure_kernel PhysProof.S1063LieFormSmooth.form2_not_continuous_uncurry_of_coeff
assert_pure_kernel PhysProof.S1063LieFormSmooth.opaque2_entailing_continuity_incompatible
assert_pure_kernel PhysProof.S1063LieFormSmooth.opaque2_entailing_continuity_incompatible_of_not_discrete
assert_pure_kernel PhysProof.S1063LieFormSmooth.constForm1
assert_pure_kernel PhysProof.S1063LieFormSmooth.constForm2
assert_pure_kernel PhysProof.S1063LieFormSmooth.constForm1_coeff_continuous
assert_pure_kernel PhysProof.S1063LieFormSmooth.constForm2_coeff_continuous
assert_pure_kernel PhysProof.S1063LieFormSmooth.indForm1_univ
assert_pure_kernel PhysProof.S1063LieFormSmooth.linIndForm1_zero_field_coeff_continuous
assert_pure_kernel PhysProof.S1063LieFormSmooth.nat_form1_coeff_continuous
assert_pure_kernel PhysProof.S1063LieFormSmooth.step_continuous_indiscrete
assert_pure_kernel PhysProof.S1063LieFormSmooth.step_continuous_discrete_base
assert_pure_kernel PhysProof.S1063LieFormSmooth.stepForm1_not_linear
assert_pure_kernel PhysProof.S1063LieFormSmooth.stepForm2_not_antisymm
assert_pure_kernel PhysProof.S1063LieFormSmooth.ind_preimage_Iio_half
assert_pure_kernel PhysProof.S1063LieFormSmooth.ind_not_continuous_of_not_isClosed
assert_pure_kernel PhysProof.S1063LieFormSmooth.not_isClosed_Ioi_zero
assert_pure_kernel PhysProof.S1063LieFormSmooth.constSection

/-! ## Guards: the thirteen declarations that use a project axiom, pinned exactly.
If a further axiom entered, or the placeholder axiom left, these `#guard_msgs` would fail. -/

/--
info: 'PhysProof.S1063LieFormSmooth.placeholder1_does_not_entail_continuity' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 PhysProof.LieAlgValued1FormIsSmooth.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LieFormSmooth.placeholder1_does_not_entail_continuity

/--
info: 'PhysProof.S1063LieFormSmooth.discontinuousLieAlgValued1Form' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 PhysProof.LieAlgValued1FormIsSmooth.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LieFormSmooth.discontinuousLieAlgValued1Form

/--
info: 'PhysProof.S1063LieFormSmooth.lieAlgValued1Form_discontinuous_exists' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 PhysProof.LieAlgValued1FormIsSmooth.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LieFormSmooth.lieAlgValued1Form_discontinuous_exists

/--
info: 'PhysProof.S1063LieFormSmooth.placeholder2_does_not_entail_continuity' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 PhysProof.LieAlgValued2FormIsSmooth.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LieFormSmooth.placeholder2_does_not_entail_continuity

/--
info: 'PhysProof.S1063LieFormSmooth.discontinuousLieAlgValued2Form' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 PhysProof.LieAlgValued2FormIsSmooth.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LieFormSmooth.discontinuousLieAlgValued2Form

/--
info: 'PhysProof.S1063LieFormSmooth.lieAlgValued2Form_discontinuous_exists' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 PhysProof.LieAlgValued2FormIsSmooth.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LieFormSmooth.lieAlgValued2Form_discontinuous_exists

/--
info: 'PhysProof.S1063LieFormSmooth.curvatureForm_apply_eq_zero' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 PhysProof.LieAlgValued2FormIsSmooth.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LieFormSmooth.curvatureForm_apply_eq_zero

/--
info: 'PhysProof.S1063LieFormSmooth.curvatureForm_coeff_continuous' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 PhysProof.LieAlgValued2FormIsSmooth.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LieFormSmooth.curvatureForm_coeff_continuous

/--
info: 'PhysProof.S1063LieFormSmooth.localFieldStrength_apply_eq_zero' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 PhysProof.LieAlgValued2FormIsSmooth.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LieFormSmooth.localFieldStrength_apply_eq_zero

/--
info: 'PhysProof.S1063LieFormSmooth.localFieldStrength_coeff_continuous' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 PhysProof.LieAlgValued2FormIsSmooth.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LieFormSmooth.localFieldStrength_coeff_continuous

/--
info: 'PhysProof.S1063LieFormSmooth.localGaugePotential_trivBundle_coeff_eq' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 PhysProof.LieAlgValued1FormIsSmooth.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LieFormSmooth.localGaugePotential_trivBundle_coeff_eq

/--
info: 'PhysProof.S1063LieFormSmooth.localGaugePotential_trivBundle_coeff_not_continuous' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 PhysProof.LieAlgValued1FormIsSmooth.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LieFormSmooth.localGaugePotential_trivBundle_coeff_not_continuous

/--
info: 'PhysProof.S1063LieFormSmooth.localGaugePotential_trivBundle_univ_coeff_continuous' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 PhysProof.LieAlgValued1FormIsSmooth.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LieFormSmooth.localGaugePotential_trivBundle_univ_coeff_continuous
