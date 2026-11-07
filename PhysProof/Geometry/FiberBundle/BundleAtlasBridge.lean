/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Geometry.FiberBundle.NormedBaseAtlas
import PhysProof.Geometry.FiberBundle.LocalTriviality
import PhysProof.Geometry.FiberBundle.NormedBaseBundle

/-!
# Bundle-to-atlas bridge: equivariant unique horizontal lifts on a locally trivial bundle

**Physics and mathematics.** A gauge field with structure group `unitary 𝔸` is, in a
local trivialization `φ_i` of a principal bundle `P → E`, a skew-adjoint `𝔸`-valued
one-form `A_i` on the patch `U_i`. On an overlap, two local descriptions are related by the
bundle's own transition function, and the potentials obey the inhomogeneous gauge law
`A_j = (s A_i − ds) s*`, where `s` is the transition written to act on the left (in this
file `s = star g_ij`, see below). A lift of a base path `γ` starting at
`p₀ ∈ π⁻¹(γ 0)` is horizontal exactly when, in every chart, its fibre coordinate (here the
star chart coordinate) solves the parallel-transport ODE `ġ = −A(γ)(γ′) g`.
Kobayashi–Nomizu, *Foundations of Differential Geometry* I, §II.3, Prop. 3.1 states that the
horizontal lift exists and is unique; the remark on `R_a` that follows it gives
right-equivariance, `R_a` maps the lift from `p₀` to the lift from `p₀ a`. Nakahara,
*Geometry, Topology and Physics* (2nd ed.), §10.1.3, gives the local-potential form and its
compatibility condition on overlaps.

This module connects the project's two existing pictures of that statement.

* `PhysProof.LocallyTrivialPrincipalBundle` (LocalTriviality.lean): the total space `P`,
  projection, a LEFT action of `G` with left-multiplied chart coordinate
  `c_i(g • p) = g * c_i(p)`, and transitions acting on the RIGHT,
  `c_j(p) = c_i(p) * g_ij(π p)`.
* `UnitaryBundleLift.NormedTransportAtlas` (NormedBaseAtlas.lean): fibres `F x ≃ unitary 𝔸`,
  local connections, and transition frames acting on the LEFT,
  `coord_j = change_ij * coord_i`. Its theorem `existsUnique_horizontal` (pure kernel)
  proves global existence and uniqueness of glued horizontal lifts.

The star coordinate `z ↦ star (c_i z)` swaps the side: by `star_mul`,
`star c_j = star g_ij * star c_i`. So a bundle connection given chartwise against the
bundle's OWN transitions (`BundleConnection`) is a normed transport atlas on the fibres
`{p // π p = x}` (`BundleConnection.toAtlas`). The atlas theorem then transfers to a
`P`-valued statement in the shape of the legacy pair (`horizontalLift_existsUnique_bundle`,
`horizontalLift_exists_bundle`, `horizontalLift_unique_bundle`). Right-equivariance is
proved as well (`horizontalLift_smul_bundle`). The left action on `P` becomes right
multiplication by `star h` in star coordinates (`starCoordEquiv_smul`), and the ODE is
invariant under constant right multiplication.
Every horizontal lift is a continuous curve in `P`
(`BundleConnection.IsHorizontalP.continuous`). So discontinuous pointwise fibre choices,
the kind of lift that makes the legacy existence schema true at the zero velocity assignment
(`HorizontalLiftChoice.exists_true_at_zero`), are not horizontal here.

**Witness.** `BundleAtlasWitness.frameLTB` is the product bundle `E × unitary 𝔸` with
frame-twisted charts. `BundleAtlasWitness.fourDimBundle` is its two-chart instance over
`ℝ⁴` with the rotating quaternion (`SU(2)`) frame of `FourDimAtlasExample`. On it:

* the bundle's own transition is the in-tree cocycle and is nonconstant on the overlap
  (`fourDim_starTrans_eq`, `fourDim_starTrans_nonconstant`);
* the four-coordinate path lies in neither chart alone (`fourDim_no_single_chart`);
* exactly one horizontal lift exists from every start over `γ 0`
  (`fourDim_lift_existsUnique`).

A convention mutant must fail, and does: the UN-starred coordinate admits no
left-transition law on this bundle (`fourDim_unstarred_no_left_law`, via the general
`commute_of_unstarred_left_law`).

**Regularity.** `OpenBaseConnection.smooth` and `OpenBaseFrameChange.smooth` use
`ContDiffOn ℝ ⊤`, and in the pinned Mathlib `⊤ : WithTop ℕ∞` is the ANALYTIC order `ω`,
not the smooth order `∞`. `BundleConnection.trans_smooth` is therefore stated with `ω`.
Every result here assumes real-analytic potentials and real-analytic transitions in star
coordinates. See the regularity clarification in docs/STATEMENT-REPAIR-PROTOTYPES.md
("Actual base pullback and regularity clarification").

**What this does not prove.**
* It does not close, retire or re-point `horizontalLift_exists_unconditional` or
  `horizontalLift_unique` (Connection.lean). Those are stated for an arbitrary topological
  group `G`, an arbitrary topological base `M`, the legacy `ConnectionForm` and a bare
  `γ : Icc 0 1 → M`. Here `G := unitary 𝔸`, the base is a real normed space `E`, the
  connection is a `BundleConnection` and the path is a `BaseIntervalPath` with an actual
  continuous velocity. Re-pointing the legacy `parallelTransport`/holonomy family to these
  types would change their signatures, and that is the owner's decision (DIRECTIVES s837;
  decisions s920-horizontal-lift-restatement and s927-unitary-manifold-bridge).
* The base is a whole normed space, which is contractible, so every bundle here is
  topologically trivial. Several charts encode gauge only; no instanton-type topology is
  covered.
* `BundleConnection` is the Čech form of a connection (local potentials and the gauge law).
  `P` carries no manifold structure here, so this is not a connection one-form on the total
  space; the smooth total-space picture is `QuaternionBase` over `E × S³`
  (QuaternionBaseManifold.lean, NormedBaseGeometry.lean, NormedBaseBundle.lean).
* Merely smooth (`C^∞`) or `C¹` data are not covered (see Regularity).
-/
set_option autoImplicit false
noncomputable section
open Set Topology
open scoped ContDiff

namespace PhysProof

namespace LocallyTrivialPrincipalBundle

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  {𝔸 : Type*} [NormedRing 𝔸] [NormedAlgebra ℝ 𝔸] [StarRing 𝔸] [StarModule ℝ 𝔸]
  [ContinuousStar 𝔸]
  {P : Type*} [TopologicalSpace P] [MulAction (unitary 𝔸) P] {ι : Type*}
  (LTB : LocallyTrivialPrincipalBundle (unitary 𝔸) P E ι)

/-- **The bundle's own transition in star coordinates**,
`starTrans i j x = star (g_ij x) ∈ 𝔸`.

Because `c_j = c_i * g_ij` (`coord_eq_coord_mul_transition`) and `star` reverses products,
the star coordinates obey `star c_j = starTrans i j * star c_i`: the transition acts on the
LEFT, as `NormedTransportAtlas.coord_change` requires. No regularity is asserted here; it is
the field `UnitaryBundleLift.BundleConnection.trans_smooth`. -/
def starTrans (i j : ι) (x : E) : 𝔸 :=
  ((star (LTB.transition i j x) : unitary 𝔸) : 𝔸)

/-- The left action restricted to a fibre `{p // π p = x}` (fibres are preserved by
`action_preserves_fiber`). -/
def fibreSmul {x : E} (h : unitary 𝔸) (z : {p : P // LTB.proj p = x}) :
    {p : P // LTB.proj p = x} :=
  ⟨h • z.1, (LTB.action_preserves_fiber z.1 h).trans z.2⟩

/-- **Fibre chart in star coordinates** over a point `x` of the patch `baseSet i`:
`z ↦ star (c_i z)`, a bijection `{p // π p = x} ≃ unitary 𝔸` with inverse
`g ↦ φ_i⁻¹ (x, star g)`. -/
def starChartEquiv (i : ι) (x : E) (hx : x ∈ LTB.baseSet i) :
    {p : P // LTB.proj p = x} ≃ unitary 𝔸 where
  toFun z := star ((LTB.triv i).coord z.1)
  invFun g := ⟨(LTB.triv i).invFun (x, star g), (LTB.triv i).proj_invFun x hx _⟩
  left_inv z := by
    obtain ⟨p, hp⟩ := z
    apply Subtype.ext
    have hpU : LTB.proj p ∈ LTB.baseSet i := hp ▸ hx
    have h1 : ((LTB.triv i).toFun p).1 = x := ((LTB.triv i).proj_toFun p hpU).trans hp
    change (LTB.triv i).invFun (x, star (star ((LTB.triv i).toFun p).2)) = p
    rw [star_star, ← h1]
    exact (LTB.triv i).left_inv p hpU
  right_inv g := by
    change star ((LTB.triv i).toFun ((LTB.triv i).invFun (x, star g))).2 = g
    rw [(LTB.triv i).right_inv x hx, star_star]

open Classical in
/-- **Total fibre coordinate attached to chart `i`.** On `baseSet i` it is the star chart
coordinate. Off `baseSet i` it uses a classically chosen covering chart. That branch only
makes the coordinate total, as `NormedTransportAtlas.coord` requires. `starCoordEquiv_smul`
proves the action law on that branch too, but no result's truth depends on the branch's
value, because every atlas statement is guarded by membership in the chart domain. -/
def starCoordEquiv (i : ι) (x : E) : {p : P // LTB.proj p = x} ≃ unitary 𝔸 :=
  if hx : x ∈ LTB.baseSet i then LTB.starChartEquiv i x hx
  else LTB.starChartEquiv (LTB.exists_mem_baseSet x).choose x
    (LTB.exists_mem_baseSet x).choose_spec

omit [NormedSpace ℝ E] [NormedAlgebra ℝ 𝔸] [StarModule ℝ 𝔸] in
/-- On the patch, the total fibre coordinate is the star chart coordinate. -/
theorem starCoordEquiv_of_mem {i : ι} {x : E} (hx : x ∈ LTB.baseSet i)
    (z : {p : P // LTB.proj p = x}) :
    LTB.starCoordEquiv i x z = star ((LTB.triv i).coord z.1) := by
  simp only [starCoordEquiv, hx, ↓reduceDIte]; rfl

omit [NormedSpace ℝ E] [NormedAlgebra ℝ 𝔸] [StarModule ℝ 𝔸] in
/-- **Left action becomes right multiplication in star coordinates**:
`star c_i (h • p) = star c_i (p) * star h`. It follows from `coord_smul`
(`c_i (h • p) = h * c_i p`) and `star_mul`. -/
theorem star_coord_smul (i : ι) (h : unitary 𝔸) {p : P} (hp : LTB.proj p ∈ LTB.baseSet i) :
    star ((LTB.triv i).coord (h • p)) = star ((LTB.triv i).coord p) * star h := by
  rw [(LTB.triv i).coord_smul h hp, star_mul]

omit [NormedSpace ℝ E] [NormedAlgebra ℝ 𝔸] [StarModule ℝ 𝔸] in
/-- The star chart coordinate turns the left action into right multiplication by `star h`. -/
theorem starChartEquiv_smul (i : ι) (x : E) (hx : x ∈ LTB.baseSet i) (h : unitary 𝔸)
    (z : {p : P // LTB.proj p = x}) :
    LTB.starChartEquiv i x hx (LTB.fibreSmul h z) = LTB.starChartEquiv i x hx z * star h :=
  LTB.star_coord_smul i h (z.2.symm ▸ hx)

omit [NormedSpace ℝ E] [NormedAlgebra ℝ 𝔸] [StarModule ℝ 𝔸] in
/-- **Convention check required by decision s927**: on every fibre, and for both branches of
the total coordinate, the left action is right multiplication by `star h`. -/
theorem starCoordEquiv_smul (i : ι) (x : E) (h : unitary 𝔸) (z : {p : P // LTB.proj p = x}) :
    LTB.starCoordEquiv i x (LTB.fibreSmul h z) = LTB.starCoordEquiv i x z * star h := by
  unfold starCoordEquiv
  split_ifs with hx
  · exact LTB.starChartEquiv_smul i x hx h z
  · exact LTB.starChartEquiv_smul _ x _ h z

omit [NormedSpace ℝ E] [NormedAlgebra ℝ 𝔸] [StarModule ℝ 𝔸] in
/-- **Mutant control, general form.** Suppose the UN-starred chart coordinate obeyed a
left-transition law `c_j = val * c_i` on the whole fibre over `x`, the shape
`NormedTransportAtlas.coord_change` asks for. Then the bundle transition `g_ij x` would
commute with every unitary. Wherever `g_ij x` is non-central, as on the 4D witness
(`fourDim_unstarred_no_left_law`), the law therefore fails, so the `star` in the bridge is
load-bearing, not cosmetic. (Where `g_ij x` is central, for instance `g_ij x = 1`, the law
can hold even in a non-abelian group.) It says nothing about whether a non-central
transition can occur; the 4D witness supplies one. -/
theorem commute_of_unstarred_left_law {i j : ι} {x : E} (hi : x ∈ LTB.baseSet i)
    (hj : x ∈ LTB.baseSet j) (val : 𝔸)
    (hval : ∀ p : P, LTB.proj p = x →
      ((LTB.triv j).coord p : 𝔸) = val * ((LTB.triv i).coord p : 𝔸))
    (g : unitary 𝔸) : Commute (g : 𝔸) (LTB.transition i j x : 𝔸) := by
  obtain ⟨p1, hp1, hc1⟩ := LTB.exists_mem_fiber_with_coord i hi 1
  obtain ⟨p2, hp2, hc2⟩ := LTB.exists_mem_fiber_with_coord i hi g
  have e1 := hval p1 hp1
  have e2 := hval p2 hp2
  rw [LTB.coord_eq_coord_mul_transition (by rw [hp1]; exact hi) (by rw [hp1]; exact hj),
    hc1, hp1] at e1
  rw [LTB.coord_eq_coord_mul_transition (by rw [hp2]; exact hi) (by rw [hp2]; exact hj),
    hc2, hp2] at e2
  simp only [one_mul, Submonoid.coe_mul, OneMemClass.coe_one, mul_one] at e1 e2
  rw [← e1] at e2
  exact e2

end LocallyTrivialPrincipalBundle

namespace UnitaryBundleLift

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  {𝔸 : Type*} [NormedRing 𝔸] [NormedAlgebra ℝ 𝔸] [StarRing 𝔸] [StarModule ℝ 𝔸]
  [ContinuousStar 𝔸]
  {P : Type*} [TopologicalSpace P] [MulAction (unitary 𝔸) P] {ι : Type*}

/-- **A connection on a locally trivial `unitary 𝔸`-bundle over a real normed base, in Čech
form.** It consists of local potentials `conn i` (skew-adjoint `𝔸`-valued one-forms) on each
patch, compatible with the bundle's OWN transition functions through the inhomogeneous gauge
law `A_j = (s A_i − ds) s*`, where `s = starTrans i j`. This is the law of
`OpenBaseFrameChange` (Nakahara §10.1.3, the compatibility condition on local connection
forms, with transitions written in star coordinates).

**Regularity: analytic, not smooth.** `trans_smooth` is stated at order `ω`, and
`OpenBaseConnection.smooth` uses `ContDiffOn ℝ ⊤`, which in the pinned Mathlib also IS `ω`.
So the potentials and the star-coordinate transitions must be real-analytic on their
domains. See docs/STATEMENT-REPAIR-PROTOTYPES.md, "Actual base pullback and regularity
clarification".

**What this is not.** It is not a connection one-form on the total space `P`, which carries
no manifold structure here. It is also not matched to the legacy `ConnectionForm`
(Connection.lean): for every connection, at each point `q` that form returns the coordinates
`c` of every tangent vector `⟨q, c⟩` unchanged (`HorizontalLiftChoice.form_apply_self`), so
its horizontality condition does not depend on the connection
(`HorizontalLiftChoice.horizontal_iff`). -/
structure BundleConnection (LTB : LocallyTrivialPrincipalBundle (unitary 𝔸) P E ι) where
  /-- The local potential on each patch. -/
  conn : ι → OpenBaseConnection E 𝔸
  /-- Each potential lives exactly on its patch. -/
  domain_eq : ∀ i, (conn i).domain = LTB.baseSet i
  /-- The star-coordinate transitions are real-analytic (order `ω`) on overlaps. -/
  trans_smooth : ∀ i j, ContDiffOn ℝ ω (LTB.starTrans i j) (LTB.baseSet i ∩ LTB.baseSet j)
  /-- The inhomogeneous gauge law against the bundle's own transitions. -/
  law : ∀ i j, ∀ x ∈ LTB.baseSet i ∩ LTB.baseSet j, ∀ v,
    (conn j).form x v = (LTB.starTrans i j x * (conn i).form x v
      - fderiv ℝ (LTB.starTrans i j) x v) * star (LTB.starTrans i j x)

namespace BundleConnection

variable {LTB : LocallyTrivialPrincipalBundle (unitary 𝔸) P E ι}

/-- **The bridge.** A bundle connection is a normed transport atlas on the fibres
`{p // π p = x}`, with the star chart coordinates and the bundle's own transitions in star
coordinates as frame changes. The left-transition law `coord_change` is
`coord_eq_coord_mul_transition` after `star_mul`. -/
def toAtlas (A : BundleConnection LTB) :
    NormedTransportAtlas E 𝔸 (fun x => {p : P // LTB.proj p = x}) ι where
  connection := A.conn
  coord := LTB.starCoordEquiv
  change := fun i j => {
    val := LTB.starTrans i j
    smooth := by rw [A.domain_eq i, A.domain_eq j]; exact A.trans_smooth i j
    mem_unitary := fun x _ => (star (LTB.transition i j x)).2
    law := fun x hx v => by
      rw [A.domain_eq i, A.domain_eq j] at hx
      exact A.law i j x hx v }
  coord_change := fun i j x hx z => by
    rw [A.domain_eq i, A.domain_eq j] at hx
    obtain ⟨p, hp⟩ := z
    have hi : LTB.proj p ∈ LTB.baseSet i := hp ▸ hx.1
    have hj : LTB.proj p ∈ LTB.baseSet j := hp ▸ hx.2
    rw [LTB.starCoordEquiv_of_mem hx.1, LTB.starCoordEquiv_of_mem hx.2]
    change ((star ((LTB.triv j).coord p) : unitary 𝔸) : 𝔸) =
      LTB.starTrans i j x * ((star ((LTB.triv i).coord p) : unitary 𝔸) : 𝔸)
    rw [LTB.coord_eq_coord_mul_transition hi hj, hp, star_mul]
    rfl

omit [StarModule ℝ 𝔸] in
/-- Every base path is covered by the bridged atlas, because the patches cover `E`
(`LocallyTrivialPrincipalBundle.cover`). -/
theorem toAtlas_covers (A : BundleConnection LTB) {a b : ℝ} (γ : BaseIntervalPath E a b) :
    A.toAtlas.Covers γ := by
  intro t _
  obtain ⟨i, hi⟩ := LTB.exists_mem_baseSet (γ.pos t)
  exact ⟨i, by change γ.pos t ∈ (A.conn i).domain; rw [A.domain_eq]; exact hi⟩

/-- **`P`-valued horizontality, stated against the bundle's charts directly.** Take any chart
`i` and any window `[c, d] ⊆ [a, b]` on which `γ` stays in `baseSet i`. There the star chart
coordinate `t ↦ star (c_i (l t))` must agree with a genuine solution of the chart ODE
`ġ = −A_i(γ)(γ′) g` (`OpenBaseConnection.Horizontal`, actual derivative, no exterior
regularity). Neither the classical branch of `starCoordEquiv` nor any subdivision enters
this definition. -/
def IsHorizontalP (A : BundleConnection LTB) {a b : ℝ} (γ : BaseIntervalPath E a b)
    (l : Icc a b → P) : Prop :=
  ∀ (i : ι) {c d : ℝ} (hac : a ≤ c) (hdb : d ≤ b) (_hcd : c ≤ d),
    (∀ t ∈ Icc c d, γ.pos t ∈ LTB.baseSet i) →
    ∃ g : ℝ → 𝔸, (A.conn i).Horizontal (γ.restrict (Icc_subset_Icc hac hdb)) g ∧
      ∀ t (ht : t ∈ Icc c d),
        ((star ((LTB.triv i).coord (l ⟨t, Icc_subset_Icc hac hdb ht⟩)) : unitary 𝔸) : 𝔸) = g t

omit [StarModule ℝ 𝔸] in
/-- **Bridge for horizontality**: for a lift over `γ`, chart-level `P`-valued horizontality
is exactly atlas horizontality (`NormedTransportAtlas.IsHorizontal`) of the fibre-valued
section `t ↦ ⟨l t, _⟩` in the bridged atlas. -/
theorem isHorizontalP_iff (A : BundleConnection LTB) {a b : ℝ} (γ : BaseIntervalPath E a b)
    (l : Icc a b → P) (hl : ∀ t, LTB.proj (l t) = γ.pos t) :
    A.IsHorizontalP γ l ↔ A.toAtlas.IsHorizontal γ (fun t => ⟨l t, hl t⟩) := by
  constructor
  · intro h c d p
    have hdom : ∀ t ∈ Icc c d, γ.pos t ∈ LTB.baseSet p.chart := fun t ht => by
      have := p.contains t ht
      change γ.pos t ∈ (A.conn p.chart).domain at this
      rwa [A.domain_eq] at this
    obtain ⟨g, hg, heq⟩ := h p.chart p.lower p.upper p.ordered hdom
    refine ⟨g, hg, fun t ht => ?_⟩
    change (LTB.starCoordEquiv p.chart (γ.pos t) ⟨l _, hl _⟩ : 𝔸) = g t
    rw [LTB.starCoordEquiv_of_mem (hdom t ht)]
    exact heq t ht
  · intro h i c d hac hdb hcd hdom
    let p : A.toAtlas.Piece γ c d := {
      lower := hac, upper := hdb, ordered := hcd, chart := i
      contains := fun t ht => by
        change γ.pos t ∈ (A.conn i).domain; rw [A.domain_eq]; exact hdom t ht }
    obtain ⟨g, hg, heq⟩ := h p
    refine ⟨g, hg, fun t ht => ?_⟩
    have := heq t ht
    change (LTB.starCoordEquiv i (γ.pos t) ⟨l _, hl _⟩ : 𝔸) = g t at this
    rwa [LTB.starCoordEquiv_of_mem (hdom t ht)] at this

/-- **Global existence and uniqueness of the `P`-valued horizontal lift** on any compact
interval `[a, b]`, from any starting point over `γ a`. It is the bridged instance of
`NormedTransportAtlas.existsUnique_horizontal`; compactness supplies the finite chart
itinerary and the gluing is subdivision-independent.

It does not say the lift is a smooth curve in `P`, since `P` has no manifold structure here,
and it does not cover non-analytic data. -/
theorem existsUnique_horizontalP [CompleteSpace 𝔸] (A : BundleConnection LTB) {a b : ℝ}
    (γ : BaseIntervalPath E a b) (hab : a ≤ b) (p₀ : P) (hp₀ : LTB.proj p₀ = γ.pos a) :
    ∃! l : Icc a b → P, (∀ t, LTB.proj (l t) = γ.pos t) ∧
      A.IsHorizontalP γ l ∧ l ⟨a, le_rfl, hab⟩ = p₀ := by
  obtain ⟨f, ⟨hf, hf0⟩, huniq⟩ :=
    A.toAtlas.existsUnique_horizontal γ hab (A.toAtlas_covers γ) ⟨p₀, hp₀⟩
  have hl : ∀ t, LTB.proj (f t).1 = γ.pos t := fun t => (f t).2
  refine ⟨fun t => (f t).1, ⟨hl, (A.isHorizontalP_iff γ _ hl).2 hf,
    congrArg Subtype.val hf0⟩, ?_⟩
  rintro l' ⟨hl', hh', h0'⟩
  have := huniq (fun t => ⟨l' t, hl' t⟩) ⟨(A.isHorizontalP_iff γ l' hl').1 hh', Subtype.ext h0'⟩
  funext t
  exact congrArg Subtype.val (congrFun this t)

/-- **Uniqueness on `[a, b]`**: two horizontal lifts of `γ` that start at the same point
agree everywhere. -/
theorem horizontalP_unique [CompleteSpace 𝔸] (A : BundleConnection LTB) {a b : ℝ}
    (γ : BaseIntervalPath E a b) (hab : a ≤ b) {l₁ l₂ : Icc a b → P}
    (hl₁ : ∀ t, LTB.proj (l₁ t) = γ.pos t) (hh₁ : A.IsHorizontalP γ l₁)
    (hl₂ : ∀ t, LTB.proj (l₂ t) = γ.pos t) (hh₂ : A.IsHorizontalP γ l₂)
    (h0 : l₁ ⟨a, le_rfl, hab⟩ = l₂ ⟨a, le_rfl, hab⟩) : l₁ = l₂ :=
  (A.existsUnique_horizontalP γ hab (l₁ ⟨a, le_rfl, hab⟩) (hl₁ _)).unique
    ⟨hl₁, hh₁, rfl⟩ ⟨hl₂, hh₂, h0.symm⟩

omit [StarModule ℝ 𝔸] in
/-- **Right-equivariance of horizontality** (Kobayashi–Nomizu I, §II.3, Prop. 3.1 and the
remark on `R_a` that follows, in the left-action convention of `LocalTriviality`). If `l` is a
horizontal lift of `γ`, so is `t ↦ h • l t`. In star coordinates the left action is right
multiplication by `star h` (`star_coord_smul`), and right multiplication by a constant
preserves solutions of `ġ = −A g` (`HasDerivWithinAt.mul_const`). -/
theorem IsHorizontalP.smul (A : BundleConnection LTB) {a b : ℝ} {γ : BaseIntervalPath E a b}
    {l : Icc a b → P} (hl : ∀ t, LTB.proj (l t) = γ.pos t) (hh : A.IsHorizontalP γ l)
    (h : unitary 𝔸) : A.IsHorizontalP γ (fun t => h • l t) := by
  intro i c d hac hdb hcd hdom
  obtain ⟨g, hg, heq⟩ := hh i hac hdb hcd hdom
  refine ⟨fun t => g t * ((star h : unitary 𝔸) : 𝔸), fun t ht => ?_, fun t ht => ?_⟩
  · have hd := (hg t ht).mul_const ((star h : unitary 𝔸) : 𝔸)
    simpa only [neg_mul, mul_assoc] using hd
  · have hmem : LTB.proj (l ⟨t, Icc_subset_Icc hac hdb ht⟩) ∈ LTB.baseSet i := by
      rw [hl]; exact hdom t ht
    change ((star ((LTB.triv i).coord (h • l ⟨t, _⟩)) : unitary 𝔸) : 𝔸) = _
    rw [LTB.star_coord_smul i h hmem, Submonoid.coe_mul, heq t ht]

omit [StarModule ℝ 𝔸] in
/-- **Horizontal lifts are continuous curves in `P`.** Near each time `t`, the path stays in
one patch `baseSet i`. There the lift is recovered from its chart coordinate,
`l s = φ_i⁻¹ (γ s, c_i (l s))`. On that window `star (c_i (l s))` is a solution of the chart ODE,
hence continuous, and the inverse chart is continuous on `baseSet i × G`. This bears on the
second half of docs/STATEMENT-REPAIRS.md §1, acceptance item 3: the corrected horizontality
excludes jumping lifts (discontinuous pointwise fibre choices) for a mathematical reason,
since the lift is forced through ODE solutions.

What it does not do: it does not reproduce the old inconsistency over the frozen legacy types
(the first half of that item, which lives in HorizontalLiftChoice.lean). It shows topological
continuity only. `P` carries no manifold structure here, so no smoothness of `l` is claimed. -/
theorem IsHorizontalP.continuous (A : BundleConnection LTB) {a b : ℝ}
    {γ : BaseIntervalPath E a b} {l : Icc a b → P} (hl : ∀ t, LTB.proj (l t) = γ.pos t)
    (hh : A.IsHorizontalP γ l) : Continuous l := by
  rw [continuous_iff_continuousAt]
  intro t
  obtain ⟨i, hi⟩ := LTB.exists_mem_baseSet (γ.pos t)
  have hγ : Continuous (fun s : Icc a b => γ.pos s) := γ.continuousOn.domRestrict
  have hS : IsOpen {s : Icc a b | γ.pos s ∈ LTB.baseSet i} := (LTB.open_baseSet i).preimage hγ
  obtain ⟨ε, hε, hball⟩ := Metric.isOpen_iff.mp hS t hi
  have hac : a ≤ max a ((t : ℝ) - ε / 2) := le_max_left _ _
  have hdb : min b ((t : ℝ) + ε / 2) ≤ b := min_le_left _ _
  have hct : max a ((t : ℝ) - ε / 2) ≤ t := max_le t.2.1 (by linarith)
  have htd : (t : ℝ) ≤ min b ((t : ℝ) + ε / 2) := le_min t.2.2 (by linarith)
  have hdom : ∀ s ∈ Icc (max a ((t : ℝ) - ε / 2)) (min b ((t : ℝ) + ε / 2)),
      γ.pos s ∈ LTB.baseSet i := by
    intro s hs
    have hsab : s ∈ Icc a b := ⟨hac.trans hs.1, hs.2.trans hdb⟩
    have h1 := le_max_right a ((t : ℝ) - ε / 2)
    have h2 := min_le_right b ((t : ℝ) + ε / 2)
    have hd : dist (⟨s, hsab⟩ : Icc a b) t < ε := by
      rw [Subtype.dist_eq, Real.dist_eq, abs_lt]
      constructor <;> linarith [hs.1, hs.2]
    exact hball hd
  obtain ⟨g, hg, heq⟩ := hh i hac hdb (hct.trans htd) hdom
  let W : Set (Icc a b) := {s | (s : ℝ) ∈ Icc (max a ((t : ℝ) - ε / 2)) (min b ((t : ℝ) + ε / 2))}
  have htW : t ∈ W := ⟨hct, htd⟩
  have hWn : W ∈ 𝓝 t := by
    refine Filter.mem_of_superset (Metric.ball_mem_nhds t (half_pos hε)) ?_
    intro s hs
    rw [Metric.mem_ball, Subtype.dist_eq, Real.dist_eq, abs_lt] at hs
    exact ⟨max_le s.2.1 (by linarith [hs.1]), le_min s.2.2 (by linarith [hs.2])⟩
  have hgc : ContinuousOn g (Icc (max a ((t : ℝ) - ε / 2)) (min b ((t : ℝ) + ε / 2))) :=
    fun s hs => (hg s hs).continuousWithinAt
  let u : Icc a b → unitary 𝔸 := fun s => (LTB.triv i).coord (l s)
  have hu_eq : ∀ s ∈ W, ((u s : unitary 𝔸) : 𝔸) = star (g s) := by
    intro s hs
    have h := heq (s : ℝ) hs
    have h' : star ((u s : unitary 𝔸) : 𝔸) = g s := by
      rw [← Unitary.coe_star]; exact h
    rw [← h', star_star]
  have hgW : ContinuousWithinAt (fun s : Icc a b => star (g s)) W t :=
    ((hgc _ htW).comp continuous_subtype_val.continuousWithinAt (fun s hs => hs)).star
  have hu𝔸 : ContinuousWithinAt (fun s => ((u s : unitary 𝔸) : 𝔸)) W t :=
    hgW.congr hu_eq (hu_eq t htW)
  have hu : ContinuousWithinAt u W t :=
    (Topology.IsEmbedding.subtypeVal.isInducing.continuousWithinAt_iff).mpr hu𝔸
  have hpair : ContinuousWithinAt (fun s : Icc a b => (γ.pos s, u s)) W t :=
    hγ.continuousWithinAt.prodMk hu
  have hF : ContinuousWithinAt (fun s : Icc a b => (LTB.triv i).invFun (γ.pos s, u s)) W t :=
    ((LTB.triv i).continuousOn_invFun _ ⟨hi, mem_univ _⟩).comp hpair
      (fun s hs => ⟨hdom _ hs, mem_univ _⟩)
  have hrec : ∀ s ∈ W, l s = (LTB.triv i).invFun (γ.pos s, u s) := by
    intro s hs
    have hsU : LTB.proj (l s) ∈ LTB.baseSet i := by rw [hl]; exact hdom _ hs
    have htf : (LTB.triv i).toFun (l s) = (γ.pos s, u s) :=
      Prod.ext (((LTB.triv i).proj_toFun _ hsU).trans (hl s)) rfl
    rw [← htf, (LTB.triv i).left_inv _ hsU]
  exact (hF.congr hrec (hrec t htW)).continuousAt hWn

/-! ### The corrected pair in the legacy shape on `[0, 1]` -/

/-- **Corrected horizontal lift, legacy shape.** For a complete `𝔸`, every real-analytic
bundle connection on a locally trivial `unitary 𝔸`-bundle over a real normed base, every `C¹`
base path `γ : [0, 1] → E` and every `p₀ ∈ π⁻¹(γ 0)`, there is EXACTLY ONE `P`-valued lift
that covers `γ`, is horizontal and starts at `p₀`.

**Relation to the open target.** This sits beside
`horizontalLift_exists_unconditional`/`horizontalLift_unique` (Connection.lean) and
mirrors them. It does not discharge either, because the types differ (see the module
docstring, "What this does not prove"). -/
theorem horizontalLift_existsUnique_bundle [CompleteSpace 𝔸] (A : BundleConnection LTB)
    (γ : BaseIntervalPath E 0 1) (p₀ : P) (hp₀ : LTB.proj p₀ = γ.pos 0) :
    ∃! l : Icc (0 : ℝ) 1 → P, (∀ t, LTB.proj (l t) = γ.pos t) ∧
      A.IsHorizontalP γ l ∧ l ⟨0, le_rfl, zero_le_one⟩ = p₀ :=
  A.existsUnique_horizontalP γ zero_le_one p₀ hp₀

/-- **Existence half** of `horizontalLift_existsUnique_bundle`: the corrected counterpart of
`horizontalLift_exists_unconditional`. It is not a proof of that legacy statement. -/
theorem horizontalLift_exists_bundle [CompleteSpace 𝔸] (A : BundleConnection LTB)
    (γ : BaseIntervalPath E 0 1) (p₀ : P) (hp₀ : LTB.proj p₀ = γ.pos 0) :
    ∃ l : Icc (0 : ℝ) 1 → P, (∀ t, LTB.proj (l t) = γ.pos t) ∧
      A.IsHorizontalP γ l ∧ l ⟨0, le_rfl, zero_le_one⟩ = p₀ :=
  (A.horizontalLift_existsUnique_bundle γ p₀ hp₀).exists

/-- **Uniqueness half**: two horizontal lifts with the same start agree everywhere. This is
the corrected counterpart of `horizontalLift_unique`, the half consumed directly by
`parallelTransport_const_loop` (and transitively by `holonomyGroup_one_mem`) in the legacy
file; `parallelTransport` itself uses only the existence half. It is not a proof of that
legacy statement. -/
theorem horizontalLift_unique_bundle [CompleteSpace 𝔸] (A : BundleConnection LTB)
    (γ : BaseIntervalPath E 0 1) {l₁ l₂ : Icc (0 : ℝ) 1 → P}
    (hl₁ : ∀ t, LTB.proj (l₁ t) = γ.pos t) (hh₁ : A.IsHorizontalP γ l₁)
    (hl₂ : ∀ t, LTB.proj (l₂ t) = γ.pos t) (hh₂ : A.IsHorizontalP γ l₂)
    (h0 : l₁ ⟨0, le_rfl, zero_le_one⟩ = l₂ ⟨0, le_rfl, zero_le_one⟩) : l₁ = l₂ :=
  A.horizontalP_unique γ zero_le_one hl₁ hh₁ hl₂ hh₂ h0

/-- **Equivariance of the unique lift** (Kobayashi–Nomizu I, §II.3, Prop. 3.1 and the remark
on `R_a` that follows). If `l` is the horizontal lift from `p₀` and `l'` is the horizontal lift
from `h • p₀`, then `l' = h • l` pointwise. In the left-action convention of
`LocalTriviality`, the structure group acts on lifts by the same left action. -/
theorem horizontalLift_smul_bundle [CompleteSpace 𝔸] (A : BundleConnection LTB)
    (γ : BaseIntervalPath E 0 1) (h : unitary 𝔸) {l l' : Icc (0 : ℝ) 1 → P}
    (hl : ∀ t, LTB.proj (l t) = γ.pos t) (hh : A.IsHorizontalP γ l)
    (hl' : ∀ t, LTB.proj (l' t) = γ.pos t) (hh' : A.IsHorizontalP γ l')
    (h0 : l' ⟨0, le_rfl, zero_le_one⟩ = h • l ⟨0, le_rfl, zero_le_one⟩) :
    l' = fun t => h • l t :=
  A.horizontalLift_unique_bundle γ hl' hh'
    (fun t => (LTB.action_preserves_fiber (l t) h).trans (hl t)) (IsHorizontalP.smul A hl hh h) h0

end BundleConnection

/-! ## Witness: the product bundle `E × unitary 𝔸` with frame-twisted charts -/

namespace BundleAtlasWitness

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  {𝔸 : Type*} [NormedRing 𝔸] [NormedAlgebra ℝ 𝔸] [StarRing 𝔸] [StarModule ℝ 𝔸]
  [ContinuousStar 𝔸]

/-- The left action of `unitary 𝔸` on the product `E × unitary 𝔸`, `g • (x, u) = (x, g u)`.

It is `scoped`, following the `CrossChartWitness` precedent (CrossChartLift.lean): a global
instance on a product type risks a diamond with Mathlib's `Prod.mulAction` in downstream
files. A consumer opts in with `open scoped PhysProof.UnitaryBundleLift.BundleAtlasWitness`. -/
scoped instance leftAct : MulAction (unitary 𝔸) (E × unitary 𝔸) where
  smul g p := (p.1, g * p.2)
  one_smul p := by
    change ((p.1, 1 * p.2) : E × unitary 𝔸) = p
    simp
  mul_smul g h p := by
    change ((p.1, g * h * p.2) : E × unitary 𝔸) = (p.1, g * (h * p.2))
    simp [mul_assoc]

/-- The trivial principal `unitary 𝔸`-bundle `E × unitary 𝔸 → E`, including the
`division_continuous` field. -/
def trivB : PrincipalBundle (unitary 𝔸) (E × unitary 𝔸) E where
  proj := Prod.fst
  proj_continuous := continuous_fst
  proj_surjective := fun x => ⟨(x, 1), rfl⟩
  action_continuous := by
    change Continuous fun gp : unitary 𝔸 × (E × unitary 𝔸) =>
      ((gp.2.1, gp.1 * gp.2.2) : E × unitary 𝔸)
    exact continuous_snd.fst.prodMk (continuous_fst.mul continuous_snd.snd)
  action_preserves_fiber := fun _ _ => rfl
  action_free := fun p g hg => by
    have h2 : g * p.2 = p.2 := congrArg Prod.snd hg
    have h3 : g * p.2 = 1 * p.2 := by rw [h2, one_mul]
    exact mul_right_cancel h3
  action_transitive := fun p q hpq => ⟨q.2 * p.2⁻¹, by
    have h1 : p.1 = q.1 := hpq
    change ((p.1, q.2 * p.2⁻¹ * p.2) : E × unitary 𝔸) = q
    rw [inv_mul_cancel_right, h1]⟩
  division_continuous := ⟨fun pq => pq.2.2 * pq.1.2⁻¹,
    (continuous_snd.snd.mul continuous_fst.snd.inv).continuousOn, fun p q hpq => by
      have h1 : p.1 = q.1 := hpq
      change ((p.1, q.2 * p.2⁻¹ * p.2) : E × unitary 𝔸) = q
      rw [inv_mul_cancel_right, h1]⟩

/-- A base unitary frame, viewed as a map into the group `unitary 𝔸`. -/
def uU (u : BaseUnitaryFrame E 𝔸) (x : E) : unitary 𝔸 := ⟨u.val x, u.mem_unitary x⟩

omit [StarModule ℝ 𝔸] [ContinuousStar 𝔸] in
/-- A base unitary frame is continuous as a map into the group `unitary 𝔸`. -/
theorem uU_continuous (u : BaseUnitaryFrame E 𝔸) : Continuous (uU u) :=
  u.smooth.continuous.subtype_mk _

/-- The frame-twisted chart `(x, w) ↦ (x, w · u(x)⁻¹)` over an open `U ⊆ E`. -/
def frameChart (u : BaseUnitaryFrame E 𝔸) (U : Set E) (hU : IsOpen U) :
    (trivB (E := E) (𝔸 := 𝔸)).LocalTrivialization U where
  toFun p := (p.1, p.2 * (uU u p.1)⁻¹)
  invFun q := (q.1, q.2 * uU u q.1)
  open_baseSet := hU
  proj_toFun := fun _ _ => rfl
  proj_invFun := fun _ _ _ => rfl
  left_inv := fun p _ => by simp
  right_inv := fun _ _ _ => by simp
  continuousOn_toFun := (continuous_fst.prodMk
    (continuous_snd.mul ((uU_continuous u).comp continuous_fst).inv)).continuousOn
  continuousOn_invFun := (continuous_fst.prodMk
    (continuous_snd.mul ((uU_continuous u).comp continuous_fst))).continuousOn
  equivariant := fun g p _ => by
    change ((p.1, g * p.2 * (uU u p.1)⁻¹) : E × unitary 𝔸) = (p.1, g * (p.2 * (uU u p.1)⁻¹))
    simp [mul_assoc]

variable {ι : Type*}

/-- **The frame-twisted product bundle**: `E × unitary 𝔸 → E` with chart `i` over `U i`
given by the frame `u i`. It is globally trivial; the charts differ by the gauge
transitions `u_i u_j⁻¹`. -/
def frameLTB (u : ι → BaseUnitaryFrame E 𝔸) (U : ι → Set E) (hU : ∀ i, IsOpen (U i))
    (hcov : ⋃ i, U i = univ) :
    LocallyTrivialPrincipalBundle (unitary 𝔸) (E × unitary 𝔸) E ι where
  toPrincipalBundle := trivB
  baseSet := U
  open_baseSet := hU
  cover := hcov
  triv := fun i => frameChart (u i) (U i) (hU i)

omit [StarModule ℝ 𝔸] in
/-- The frame bundle's own star-coordinate transition is `u_j · u_i*`, the frame change of
`NormedTransportAtlas.ofFrames`. -/
theorem starTrans_frame (u : ι → BaseUnitaryFrame E 𝔸) (U : ι → Set E)
    (hU : ∀ i, IsOpen (U i)) (hcov : ⋃ i, U i = univ) (i j : ι) (x : E) :
    (frameLTB u U hU hcov).starTrans i j x = (u j).val x * star ((u i).val x) := by
  have h : (frameLTB u U hU hcov).transition i j x = uU (u i) x * (uU (u j) x)⁻¹ := by
    change 1 * uU (u i) x * (uU (u j) x)⁻¹ = _
    rw [one_mul]
  rw [LocallyTrivialPrincipalBundle.starTrans, h, ← Unitary.star_eq_inv, star_mul, star_star,
    Submonoid.coe_mul, Unitary.coe_star]
  rfl

/-- **The frame connection**: the potentials `(u i).gauge P0`, restricted to `U i`, of
`NormedTransportAtlas.ofFrames`. The gauge law against the bundle's own transitions is the
law of `ofFrames`, transported through `starTrans_frame`. -/
def frameConnection (P0 : OpenBaseConnection E 𝔸) (hP : P0.domain = univ)
    (u : ι → BaseUnitaryFrame E 𝔸) (U : ι → Set E) (hU : ∀ i, IsOpen (U i))
    (hcov : ⋃ i, U i = univ) : BundleConnection (frameLTB u U hU hcov) where
  conn := (NormedTransportAtlas.ofFrames P0 hP u U hU).connection
  domain_eq := fun _ => rfl
  trans_smooth := fun i j => by
    have h : (frameLTB u U hU hcov).starTrans i j =
        ((NormedTransportAtlas.ofFrames P0 hP u U hU).change i j).val :=
      funext (starTrans_frame u U hU hcov i j)
    rw [h]; exact ((NormedTransportAtlas.ofFrames P0 hP u U hU).change i j).smooth
  law := fun i j x hx v => by
    have h : (frameLTB u U hU hcov).starTrans i j =
        ((NormedTransportAtlas.ofFrames P0 hP u U hU).change i j).val :=
      funext (starTrans_frame u U hU hcov i j)
    rw [h]; exact ((NormedTransportAtlas.ofFrames P0 hP u U hU).change i j).law x hx v

/-! ### The 4D non-abelian two-chart instance (`SU(2) ≅ S³` over `ℝ⁴`) -/

section FourD
open FourDimAtlasExample

/-- The two half-spaces of `FourDimAtlasExample` cover `ℝ⁴`. -/
theorem domain_cover :
    ⋃ i, FourDimAtlasExample.domain i = (univ : Set NormedBaseExample.Base) := by
  ext x
  simp only [mem_iUnion, mem_univ, iff_true]
  by_cases h : x 0 < 3 / 4
  · exact ⟨false, h⟩
  · exact ⟨true, by change 1 / 4 < x 0; linarith [not_lt.mp h]⟩

/-- **The 4D witness bundle**: `ℝ⁴ × SU(2) → ℝ⁴` with the identity frame on `{x₀ < 3/4}` and
the rotating quaternion frame `cos x₀ + sin x₀ i` on `{1/4 < x₀}`. -/
abbrev fourDimBundle :
    LocallyTrivialPrincipalBundle (unitary (Quaternion ℝ))
      (NormedBaseExample.Base × unitary (Quaternion ℝ)) NormedBaseExample.Base Bool :=
  frameLTB FourDimAtlasExample.frames FourDimAtlasExample.domain domain_open domain_cover

/-- The 4D witness connection: the four-coordinate quaternion form `NormedBaseExample.connection`
gauged by the two frames. -/
def fourDimConnection : BundleConnection fourDimBundle :=
  frameConnection NormedBaseExample.connection rfl FourDimAtlasExample.frames
    FourDimAtlasExample.domain domain_open domain_cover

/-- **Non-vacuity, inhabited headline.** On the 4D two-chart quaternion bundle, the
four-coordinate path `t ↦ (t, t², t³, t⁴)` has exactly one horizontal lift from every
starting point over `γ 0`. Uniqueness on a fibre with more than one point is itself a check
that `IsHorizontalP` is not vacuous. -/
theorem fourDim_lift_existsUnique (p₀ : NormedBaseExample.Base × unitary (Quaternion ℝ))
    (hp₀ : p₀.1 = NormedBaseExample.path.pos 0) :
    ∃! l : Icc (0 : ℝ) 1 → NormedBaseExample.Base × unitary (Quaternion ℝ),
      (∀ t, fourDimBundle.proj (l t) = NormedBaseExample.path.pos t) ∧
        fourDimConnection.IsHorizontalP NormedBaseExample.path l ∧
          l ⟨0, le_rfl, zero_le_one⟩ = p₀ :=
  fourDimConnection.horizontalLift_existsUnique_bundle NormedBaseExample.path p₀ hp₀

/-- The 4D bundle's OWN transition, in star coordinates, is the in-tree non-abelian cocycle
`FourDimAtlasExample.cocycle`. -/
theorem fourDim_starTrans_eq (x : NormedBaseExample.Base) :
    fourDimBundle.starTrans false true x = (cocycle).trans false true x := by
  rw [starTrans_frame, cocycle, NormedBundleCocycle.ofFrames_trans]

/-- **Non-degeneracy: the transition is nonconstant on the overlap**, via
`FourDimAtlasExample.cocycle_nonconstant_on_overlap`. The two charts are not related by a
constant gauge. -/
theorem fourDim_starTrans_nonconstant :
    ∃ x y : NormedBaseExample.Base,
      x ∈ fourDimBundle.baseSet false ∩ fourDimBundle.baseSet true ∧
      y ∈ fourDimBundle.baseSet false ∩ fourDimBundle.baseSet true ∧
      fourDimBundle.starTrans false true x ≠ fourDimBundle.starTrans false true y := by
  obtain ⟨x, y, hx, hy, hne⟩ := cocycle_nonconstant_on_overlap
  refine ⟨x, y, hx, hy, ?_⟩
  rwa [fourDim_starTrans_eq, fourDim_starTrans_eq]

/-- **Non-degeneracy: no single chart contains the path**, so the lift genuinely crosses
the seam (`FourDimAtlasExample.no_single_chart`, transported along the definitional
equality of the bridged potentials). -/
theorem fourDim_no_single_chart (i : Bool) :
    ¬ (fourDimConnection.conn i).Contains NormedBaseExample.path :=
  FourDimAtlasExample.no_single_chart i

/-- **Mutant control (star convention).** On the 4D bundle, the UN-starred chart coordinate
admits NO left-transition law `c_true = val · c_false` over the overlap. So it cannot serve
as `NormedTransportAtlas.coord`, and the `star` in `starCoordEquiv` is load-bearing against
the un-starred mutant. The transition at `x = (1/2, 1/2, 1/2, 1/2)` is
`cos(1/2) − sin(1/2) i`, which does not commute with `j`. -/
theorem fourDim_unstarred_no_left_law :
    ¬ ∃ val : NormedBaseExample.Base → Quaternion ℝ,
      ∀ x ∈ fourDimBundle.baseSet false ∩ fourDimBundle.baseSet true,
        ∀ p, fourDimBundle.proj p = x →
          (((fourDimBundle.triv true).coord p : unitary (Quaternion ℝ)) : Quaternion ℝ) =
            val x * ((fourDimBundle.triv false).coord p : Quaternion ℝ) := by
  rintro ⟨val, hval⟩
  have hx : (fun _ => (1 / 2 : ℝ) : NormedBaseExample.Base) ∈
      fourDimBundle.baseSet false ∩ fourDimBundle.baseSet true := by
    refine ⟨?_, ?_⟩
    · change (1 / 2 : ℝ) < 3 / 4; norm_num
    · change (1 / 4 : ℝ) < 1 / 2; norm_num
  have hc := LocallyTrivialPrincipalBundle.commute_of_unstarred_left_law fourDimBundle
    hx.1 hx.2 (val _) (fun p hp => hval _ hx p hp) ⟨quatJ, quatJ_mem_unitary⟩
  have hT : ((fourDimBundle.transition false true (fun _ => (1 / 2 : ℝ)) :
      unitary (Quaternion ℝ)) : Quaternion ℝ) =
        star (QuaternionBase.movingFourFrame.val (fun _ => (1 / 2 : ℝ))) := by
    have h := fourDim_starTrans_eq (fun _ => (1 / 2 : ℝ))
    rw [cocycle_trans_false_true] at h
    have h' : star ((fourDimBundle.transition false true (fun _ => (1 / 2 : ℝ)) :
        unitary (Quaternion ℝ)) : Quaternion ℝ) =
          QuaternionBase.movingFourFrame.val (fun _ => (1 / 2 : ℝ)) := by
      rw [← Unitary.coe_star]; exact h
    rw [← h', star_star]
  rw [hT] at hc
  have hk := congrArg (fun q : Quaternion ℝ => q.imK) hc.eq
  simp [QuaternionBase.movingFourFrame, SmoothUnitaryFrame.rotating, quatI, quatJ] at hk
  have hs : 0 < Real.sin (1 / 2) :=
    Real.sin_pos_of_pos_of_lt_pi (by norm_num) (by linarith [Real.pi_gt_three])
  linarith

end FourD

end BundleAtlasWitness

/-! ## Inline checks -/

#check @LocallyTrivialPrincipalBundle.starTrans
#check @LocallyTrivialPrincipalBundle.starCoordEquiv_smul
#check @LocallyTrivialPrincipalBundle.commute_of_unstarred_left_law
#check @BundleConnection
#check @BundleConnection.toAtlas
#check @BundleConnection.isHorizontalP_iff
#check @BundleConnection.existsUnique_horizontalP
#check @BundleConnection.horizontalLift_existsUnique_bundle
#check @BundleConnection.horizontalLift_exists_bundle
#check @BundleConnection.horizontalLift_unique_bundle
#check @BundleConnection.horizontalLift_smul_bundle
#check @BundleConnection.IsHorizontalP.continuous
#check @BundleAtlasWitness.fourDim_lift_existsUnique
#check @BundleAtlasWitness.fourDim_unstarred_no_left_law

open BundleAtlasWitness in
/-- Instantiation: existence from the identity fibre point over `γ 0` on the 4D bundle. -/
example : ∃ l : Icc (0 : ℝ) 1 → NormedBaseExample.Base × unitary (Quaternion ℝ),
    (∀ t, fourDimBundle.proj (l t) = NormedBaseExample.path.pos t) ∧
      fourDimConnection.IsHorizontalP NormedBaseExample.path l ∧
        l ⟨0, le_rfl, zero_le_one⟩ = (NormedBaseExample.path.pos 0, 1) :=
  fourDimConnection.horizontalLift_exists_bundle NormedBaseExample.path _ rfl

open BundleAtlasWitness in
/-- Instantiation: every horizontal lift on the 4D bundle is continuous. -/
example {l : Icc (0 : ℝ) 1 → NormedBaseExample.Base × unitary (Quaternion ℝ)}
    (hl : ∀ t, fourDimBundle.proj (l t) = NormedBaseExample.path.pos t)
    (hh : fourDimConnection.IsHorizontalP NormedBaseExample.path l) : Continuous l :=
  BundleConnection.IsHorizontalP.continuous fourDimConnection hl hh

open BundleAtlasWitness in
open scoped BundleAtlasWitness in
/-- Instantiation: equivariance on the 4D bundle, moving the start by the quaternion `j`. -/
example {l l' : Icc (0 : ℝ) 1 → NormedBaseExample.Base × unitary (Quaternion ℝ)}
    (hl : ∀ t, fourDimBundle.proj (l t) = NormedBaseExample.path.pos t)
    (hh : fourDimConnection.IsHorizontalP NormedBaseExample.path l)
    (hl' : ∀ t, fourDimBundle.proj (l' t) = NormedBaseExample.path.pos t)
    (hh' : fourDimConnection.IsHorizontalP NormedBaseExample.path l')
    (h0 : l' ⟨0, le_rfl, zero_le_one⟩ =
      (⟨quatJ, quatJ_mem_unitary⟩ : unitary (Quaternion ℝ)) • l ⟨0, le_rfl, zero_le_one⟩) :
    l' = fun t => (⟨quatJ, quatJ_mem_unitary⟩ : unitary (Quaternion ℝ)) • l t :=
  fourDimConnection.horizontalLift_smul_bundle NormedBaseExample.path _ hl hh hl' hh' h0

assert_no_sorry LocallyTrivialPrincipalBundle.starTrans
assert_no_sorry LocallyTrivialPrincipalBundle.fibreSmul
assert_no_sorry LocallyTrivialPrincipalBundle.starChartEquiv
assert_no_sorry LocallyTrivialPrincipalBundle.starCoordEquiv
assert_no_sorry LocallyTrivialPrincipalBundle.starCoordEquiv_of_mem
assert_no_sorry LocallyTrivialPrincipalBundle.star_coord_smul
assert_no_sorry LocallyTrivialPrincipalBundle.starChartEquiv_smul
assert_no_sorry LocallyTrivialPrincipalBundle.starCoordEquiv_smul
assert_no_sorry LocallyTrivialPrincipalBundle.commute_of_unstarred_left_law
assert_no_sorry BundleConnection
assert_no_sorry BundleConnection.toAtlas
assert_no_sorry BundleConnection.toAtlas_covers
assert_no_sorry BundleConnection.isHorizontalP_iff
assert_no_sorry BundleConnection.existsUnique_horizontalP
assert_no_sorry BundleConnection.horizontalP_unique
assert_no_sorry BundleConnection.IsHorizontalP.smul
assert_no_sorry BundleConnection.IsHorizontalP.continuous
assert_no_sorry BundleConnection.horizontalLift_existsUnique_bundle
assert_no_sorry BundleConnection.horizontalLift_exists_bundle
assert_no_sorry BundleConnection.horizontalLift_unique_bundle
assert_no_sorry BundleConnection.horizontalLift_smul_bundle
assert_no_sorry BundleConnection.IsHorizontalP
assert_no_sorry BundleAtlasWitness.leftAct
assert_no_sorry BundleAtlasWitness.uU
assert_no_sorry BundleAtlasWitness.uU_continuous
assert_no_sorry BundleAtlasWitness.fourDimBundle
assert_no_sorry BundleAtlasWitness.trivB
assert_no_sorry BundleAtlasWitness.frameChart
assert_no_sorry BundleAtlasWitness.frameLTB
assert_no_sorry BundleAtlasWitness.starTrans_frame
assert_no_sorry BundleAtlasWitness.frameConnection
assert_no_sorry BundleAtlasWitness.domain_cover
assert_no_sorry BundleAtlasWitness.fourDimConnection
assert_no_sorry BundleAtlasWitness.fourDim_lift_existsUnique
assert_no_sorry BundleAtlasWitness.fourDim_starTrans_eq
assert_no_sorry BundleAtlasWitness.fourDim_starTrans_nonconstant
assert_no_sorry BundleAtlasWitness.fourDim_no_single_chart
assert_no_sorry BundleAtlasWitness.fourDim_unstarred_no_left_law

assert_pure_kernel LocallyTrivialPrincipalBundle.starTrans
assert_pure_kernel LocallyTrivialPrincipalBundle.fibreSmul
assert_pure_kernel LocallyTrivialPrincipalBundle.starChartEquiv
assert_pure_kernel LocallyTrivialPrincipalBundle.starCoordEquiv
assert_pure_kernel LocallyTrivialPrincipalBundle.starCoordEquiv_of_mem
assert_pure_kernel LocallyTrivialPrincipalBundle.star_coord_smul
assert_pure_kernel LocallyTrivialPrincipalBundle.starChartEquiv_smul
assert_pure_kernel LocallyTrivialPrincipalBundle.starCoordEquiv_smul
assert_pure_kernel LocallyTrivialPrincipalBundle.commute_of_unstarred_left_law
assert_pure_kernel BundleConnection
assert_pure_kernel BundleConnection.toAtlas
assert_pure_kernel BundleConnection.toAtlas_covers
assert_pure_kernel BundleConnection.isHorizontalP_iff
assert_pure_kernel BundleConnection.existsUnique_horizontalP
assert_pure_kernel BundleConnection.horizontalP_unique
assert_pure_kernel BundleConnection.IsHorizontalP.smul
assert_pure_kernel BundleConnection.IsHorizontalP.continuous
assert_pure_kernel BundleConnection.horizontalLift_existsUnique_bundle
assert_pure_kernel BundleConnection.horizontalLift_exists_bundle
assert_pure_kernel BundleConnection.horizontalLift_unique_bundle
assert_pure_kernel BundleConnection.horizontalLift_smul_bundle
assert_pure_kernel BundleConnection.IsHorizontalP
assert_pure_kernel BundleAtlasWitness.leftAct
assert_pure_kernel BundleAtlasWitness.uU
assert_pure_kernel BundleAtlasWitness.uU_continuous
assert_pure_kernel BundleAtlasWitness.fourDimBundle
assert_pure_kernel BundleAtlasWitness.trivB
assert_pure_kernel BundleAtlasWitness.frameChart
assert_pure_kernel BundleAtlasWitness.frameLTB
assert_pure_kernel BundleAtlasWitness.starTrans_frame
assert_pure_kernel BundleAtlasWitness.frameConnection
assert_pure_kernel BundleAtlasWitness.domain_cover
assert_pure_kernel BundleAtlasWitness.fourDimConnection
assert_pure_kernel BundleAtlasWitness.fourDim_lift_existsUnique
assert_pure_kernel BundleAtlasWitness.fourDim_starTrans_eq
assert_pure_kernel BundleAtlasWitness.fourDim_starTrans_nonconstant
assert_pure_kernel BundleAtlasWitness.fourDim_no_single_chart
assert_pure_kernel BundleAtlasWitness.fourDim_unstarred_no_left_law

end UnitaryBundleLift

end PhysProof
