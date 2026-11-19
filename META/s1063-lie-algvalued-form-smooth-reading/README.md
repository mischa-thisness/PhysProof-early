# s1063: the 1-form and 2-form smoothness placeholders cannot be read as continuity while their axioms stand

**Task:** `claude-lie-algvalued-form-placeholder-reading-2026-11-19` (session 1062 loop, wave 3;
Claude Code worker (Opus 5.5)). Base `1b787c6a0`.
**Kind:** META evidence. No in-tree statement, axiom, sorry or count changes. Root import: none.
**Informs decision:** no continuity record holds an open decision on these axioms. A search of
`JOURNAL/continuity/*.json` (main at `32349eeb4`) for `LieAlgValued`, `IsSmooth`,
`lie-rep-smooth`, `smooth-retirement` and "smoothness placeholder" found nothing. The s1062
package for the sibling `LieGroupRepIsSmooth` proposed the id
**`s1062-lie-rep-smooth-retirement-route`**, which is not recorded either. This package bears on
the same question for the two form placeholders. Proposed id for the integrator to record:
**`s1063-lie-form-smooth-retirement-route`**, or one decision covering all three Mathlib-debt
smoothness placeholders (`mathlibDebtItems` lists them together, `MathLibDebt.lean:622-624`).
Retirement itself stays Mischa's decision.

## The question

The two axioms are live entries of `activeMathlibDebtItems` (`MathLibDebt.lean:2061-2062`):

* `Connection.lean:179`: `opaque LieAlgValued1FormIsSmooth (G) … (P) … (_apply : P → TangentData P → LieAlgebraOf G) : Prop`;
  `Connection.lean:187`: `axiom LieAlgValued1FormIsSmooth.placeholder (apply) : LieAlgValued1FormIsSmooth G P apply`,
  for EVERY topological group `G`, every topological space `P` and every map `apply`;
  `Connection.lean:223`: the `smooth` field of `LieAlgValued1Form`, whose default is that axiom.
* `Curvature.lean:261`: `opaque LieAlgValued2FormIsSmooth … (_apply : P → TangentData P → TangentData P → LieAlgebraOf G) : Prop`;
  `Curvature.lean:274`: the axiom, again for every `apply`;
  `Curvature.lean:309`: the `smooth` field of `LieAlgValued2Form`.

The docstrings give one retirement route: "unfold this `opaque` into `Smooth (uncurry apply)`
and replace the axiom with a proof" (`Connection.lean:177-178`), and for 2-forms
`Smooth (fun p u v => apply p u v)` (`Curvature.lean:233-234`). The s1062 README (lines
180-186) flagged that a step function would already break a continuity reading of these
siblings, with no choice needed, and said this was not kernel-checked. This package checks it.

**Finding.** Fix any topological group `G` (the opaque's binders `[Group G]
[TopologicalSpace G] [IsTopologicalGroup G]`), any base `P` that is not discrete, any family of
tangent vectors `v : P → TangentData P` and any coordinate `n`. Then every reading of either
opaque that entails continuity of the coefficient `p ↦ (apply p (v p)).coords n` (for 2-forms,
`p ↦ (apply p (u p) (v p)).coords n`) makes the axiom's statement at that `G` and `P` false. So
the docstring route cannot keep the axiom. The witness needs nothing exotic:
`LieAlgebraOf G` is a record `coords : ℕ → ℝ` that never uses `G`, so the indicator form
`ω_p(v) := 1_U(p)` of a non-open set `U` is a legal `apply`, and its coefficient is
discontinuous. On `P = ℝ` this is the step `θ(p) = [0 ≤ p]`.

Two scope facts follow from the same definitions:

* **Uniform in `G`.** Unlike s1062, where a reading with content only on compact groups
  stayed outside the kernel results, here the group plays no role. The refutation holds at
  every topological group, compact, trivial or not.
* **Exactly the non-discrete bases.** `form1_coeffContinuity_iff_discrete`: every 1-form has a
  continuous coefficient along `v` at coordinate `n` iff `P` is discrete (same for 2-forms).
  On a discrete base (a 0-dimensional manifold) the continuity reading is vacuous, so the
  axiom survives it there. Every manifold of positive dimension is non-discrete.

## What is proved

File: `LieFormContinuityReading.lean` (namespace `PhysProof.S1063LieFormSmooth`, 74
declarations). Exactly 61 of them are pure kernel: `#print axioms` shows only `propext`,
`Classical.choice` and `Quot.sound`, and each has an `assert_pure_kernel` guard. The remaining
13 use a project axiom. They are disclosed below, and each is pinned by a `#guard_msgs` check
on its `#print axioms` output. The file imports `PhysProof.Util.AssertPureKernel`, not
`AxiomCarriers` or `AssertNativeCount`. Besides `Curvature`, it imports the in-tree modules
`CrossChartLift` (for `CrossChartWitness.trivBundle`) and `HorizontalLiftGap` (for
`canonicalConnection`), both used only in Part F.

| Declaration | Statement (informal) |
|---|---|
| `ind`, `ind_preimage_Ioi_half` | `1_U : P → ℝ`; its preimage of `(1/2, ∞)` is `U`. |
| `ind_not_continuous` (engine) | If `U` is not open, `1_U` is not continuous. |
| `step`, `step_eq_ind`, `not_isOpen_Ici_zero`, `step_not_continuous` | `θ(p) = if 0 ≤ p then 1 else 0` equals `1_{[0,∞)}`; `[0, ∞)` is not open in `ℝ` (closed, proper, nonempty, `ℝ` connected); `θ` is not continuous. |
| `indForm1`, `stepForm1`, `stepForm1_coords_zero`, `stepForm1_eq_indForm1` | The 1-forms `ω_p(v) = 1_U(p)` and `ω_p(v) = θ(p)` in every coordinate, for every `v`. `stepForm1` has `coords 0 = if 0 ≤ p then 1 else 0` by `rfl`. Exact type of the axiom's `apply`. |
| `linIndForm1`, `linIndForm1_linear` | `ω_p(v) = 1_U(p) · v` satisfies the in-tree `linear_in_coords` field. |
| **`stepForm1_coeff_not_continuous`** (target 1) | For every fixed `v0`, `p ↦ (stepForm1 G p v0).coords 0` is not continuous. |
| `indForm1_coeff_not_continuous`, `linIndForm1_coeff_not_continuous` | For non-open `U`: every coefficient of `indForm1` along any family `v` is discontinuous; that of `linIndForm1` along any `v` with `(v p).coords n = 1` is too. |
| **`form1_reading_entailing_continuity_false`** (target 2) | At `P = ℝ`: for every `G`, every fixed `v0` and EVERY predicate `Q` with `Q apply → Continuous (fun p => (apply p v0).coords 0)`, `¬ ∀ apply, Q apply`. The hypothesis is satisfiable (by continuity itself). |
| `form1_reading_false_of_not_isOpen` | The same at every base with a non-open set, every family `v`, every coordinate `n`. |
| `form1_coeffContinuity_iff_discrete` | `(∀ apply, Continuous (fun p => (apply p (v p)).coords n)) ↔ DiscreteTopology P`. |
| `linear_form1_reading_false_of_not_isOpen`, `linear_form1_reading_false` | The axiom's shape restricted to fibre-linear `apply`, read as continuity along a family with `(v p).coords n = 1` (at `ℝ`: the field `p ↦ ⟨p, fun _ => 1⟩`), is false. |
| `form1_not_continuous_uncurry_of_coeff`, `stepForm1_uncurry_not_continuous` | For ANY topologies on `TangentData P` and `LieAlgebraOf G` (the tree and Mathlib supply none) in which `x ↦ x.coords n` is continuous, a discontinuous coefficient at a fixed `v0` forbids continuity of `Function.uncurry apply`: the docstring's `Smooth (uncurry apply)` for any smoothness notion that implies continuity. |
| `stepForm1_uncurry_continuous_indiscrete`, `coords_not_continuous_indiscrete` (control) | Into the indiscrete topology `⊤` everything is continuous (the s346 iter-20 vacuity remark); hence the readout is not `⊤`-continuous, so `heval` is load-bearing. |
| **`opaque1_entailing_continuity_incompatible`** (target 3, pure kernel) | For the in-tree opaque at `P = ℝ`, every `G`, every `v0`: "it entails continuity of `p ↦ (apply p v0).coords 0`" and "it holds for every `apply`" are jointly refutable. Proved without the axiom. |
| `opaque1_entailing_continuity_incompatible_of_not_discrete` | The same at every non-discrete `P`, every family `v`, every `n`. |
| `indForm2`, `stepForm2`, `stepForm2_coords_zero`, `coordVec`, `areaIndForm2`, `areaIndForm2_antisymm`, `areaIndForm2_bilinear_left`, `areaIndForm2_coeff_coordVec` | 2-form witnesses. `areaIndForm2 G U p u v = 1_U(p) (u₀ v₁ - u₁ v₀)` satisfies both in-tree fields (`antisymm`, `bilinear_left`); on the coordinate vectors `coordVec 0 p`, `coordVec 1 p` its coefficient is `1_U(p)`. |
| **`stepForm2_coeff_not_continuous`** (target 1), `indForm2_coeff_not_continuous`, `areaIndForm2_coeff_not_continuous` | 2-form coefficient discontinuity. |
| **`form2_reading_entailing_continuity_false`** (target 2), `form2_reading_false_of_not_isOpen`, `form2_coeffContinuity_iff_discrete`, `antisymm_form2_reading_false_of_not_isOpen`, `form2_not_continuous_uncurry_of_coeff` | 2-form analogues of the five 1-form rows above. |
| **`opaque2_entailing_continuity_incompatible`** (target 3, pure kernel), `opaque2_entailing_continuity_incompatible_of_not_discrete` | 2-form analogues for the in-tree opaque `LieAlgValued2FormIsSmooth`. |
| `constForm1`, `constForm2`, `constForm1_coeff_continuous`, `constForm2_coeff_continuous`, `indForm1_univ` | Twins: a constant form has continuous coefficients; `indForm1 G univ = constForm1 G 1`. |
| `step_continuous_indiscrete`, `step_continuous_discrete_base` | Twins: `θ` is continuous into indiscrete `ℝ`, and out of discrete `ℝ`. |
| `nat_form1_coeff_continuous`, `linIndForm1_zero_field_coeff_continuous` | Twins: on the discrete base `ℕ` every coefficient is continuous; along the zero vector field the fibre-linear form's coefficient is `0`. |
| `stepForm1_not_linear`, `stepForm2_not_antisymm` | Twins: the constant step forms violate the in-tree structure fields, so the structure inhabitants use `linIndForm1` and `areaIndForm2`. |
| `ind_preimage_Iio_half`, `ind_not_continuous_of_not_isClosed` (engine, closed-set dual), `not_isClosed_Ioi_zero` | The preimage of `(-∞, 1/2)` under `1_U` is `Uᶜ`; so if `U` is not closed, `1_U` is not continuous; `(0, ∞)` is not closed in `ℝ`. This is what lets an OPEN patch carry a jump (Part F). |
| `constSection` | The constant gauge `x ↦ (x, 1)` over any `U ⊆ ℝ` in the in-tree trivial bundle `CrossChartWitness.trivBundle`, as an in-tree `PrincipalBundle.LocalSection`. |

Concrete instances (inline `example`s): the step coefficient at `G = Multiplicative ℝ`, its
values `1` at `p = 0` and `0` at `p = -1`, the two opaque-level incompatibilities at
`G = Multiplicative ℝ`, the antisymmetric restricted shape at `ℝ`, and `¬ DiscreteTopology ℝ`.

**These thirteen use a project axiom (disclosed and pinned):**

| Declaration | Axiom | Statement |
|---|---|---|
| `placeholder1_does_not_entail_continuity` | `PhysProof.LieAlgValued1FormIsSmooth.placeholder` | In the current environment the 1-form opaque does not entail continuity of the coefficient at `v0` (`P = ℝ`, every `G`). |
| `discontinuousLieAlgValued1Form` | same | An inhabitant of the in-tree `LieAlgValued1Form G ℝ`, built from `linIndForm1 G [0, ∞)`. Its `smooth` field is the structure default, the axiom. |
| `lieAlgValued1Form_discontinuous_exists` | same | That inhabitant's coefficient along `p ↦ ⟨p, fun _ => 1⟩` is discontinuous. |
| `placeholder2_does_not_entail_continuity` | `PhysProof.LieAlgValued2FormIsSmooth.placeholder` | The 2-form analogue. |
| `discontinuousLieAlgValued2Form` | same | An inhabitant of the in-tree `LieAlgValued2Form G ℝ`, built from `areaIndForm2 G [0, ∞)`. |
| `lieAlgValued2Form_discontinuous_exists` | same | Its coefficient on `coordVec 0 p`, `coordVec 1 p` is discontinuous. |
| `curvatureForm_apply_eq_zero`, `curvatureForm_coeff_continuous` (Part E) | `PhysProof.LieAlgValued2FormIsSmooth.placeholder`, through the definition of `CurvatureForm` only | With the zero bracket placeholder, the in-tree `CurvatureForm PB ω` is identically zero, so every coefficient along any families of tangent vectors is continuous, for every bundle and connection. (The in-tree `CurvatureForm.is_horizontal` docstring already says this in prose; that theorem proves it under a verticality hypothesis it does not use.) |
| `localFieldStrength_apply_eq_zero`, `localFieldStrength_coeff_continuous` (Part E) | same, through the definition of `localFieldStrength` | The in-tree `localFieldStrength PB ω U σ` is identically zero on and off `U`, for every bundle, connection, set `U` (open or not) and section, so every coefficient is continuous. Its "zero off `U`" branch has the indicator shape, but its value on `U` is also `0`, so the shape is latent. |
| `localGaugePotential_trivBundle_coeff_eq` (Part F) | `PhysProof.LieAlgValued1FormIsSmooth.placeholder`, through the definitions of `localGaugePotential` and `canonicalConnection` | For every `G` and `U ⊆ ℝ`: the coefficient of the in-tree `ConnectionForm.localGaugePotential` of the in-tree `HorizontalLiftGap.canonicalConnection` on `trivBundle`, in the gauge `constSection G U`, along the tangent vector with all coordinates `1`, is `1_U`. |
| **`localGaugePotential_trivBundle_coeff_not_continuous`** (Part F) | same | A live in-tree discontinuity: over the OPEN half-line `U = (0, ∞)` that coefficient jumps at `0`. Its `smooth` field is the axiom. |
| `localGaugePotential_trivBundle_univ_coeff_continuous` (Part F, twin of M8) | same | In the global gauge (`U = univ`) the same coefficient is the constant `1`, so the jump comes from the patch boundary. |

In each of the seven Part E/F rows the axiom does no work in the proof (each proof is `rfl`, a
case split ending in `rfl` or `simp`, or a rewrite by those); `#print axioms` lists it because
the in-tree definitions fill their `smooth` fields with it.

### The mechanism in one paragraph

The opaque takes `apply` as data and the axiom quantifies over all of it. Nothing in the
type `P → TangentData P → LieAlgebraOf G` constrains how `apply` depends on the base point,
because `LieAlgebraOf G` is a bare coordinate record. So "`apply` is smooth" cannot be a
theorem about every `apply`, unless "smooth" says nothing about how values vary with `p`.
The cheapest witness is a jump: `θ(p)` is `0` just left of `0` and `1` at `0`, and the
preimage of `(1/2, ∞)` is `[0, ∞)`, which is not open. In general the preimage is `U`, so an
indicator of any non-open set works. Only a discrete base, where every set is open, admits
no such jump.

## What it means for the retirement (options for Mischa, prose, not checked here)

1. **The docstring route cannot keep the axioms.** Defining either opaque as smoothness,
   continuity, or anything else that entails continuity of one coordinate coefficient at a
   non-discrete base turns the axiom into a false statement there. Kept as an axiom, it would
   make the environment inconsistent. The "proof" the docstrings promise does not exist.
2. **What an honest retirement can do instead.** (a) Remove the axioms and make `smooth` a
   genuine field with no default. Every constructor of `LieAlgValued1Form` /
   `LieAlgValued2Form` then has to prove it. The in-tree constructors include (the list is not
   exhaustive: the 1-form `smooth` field has a default, so any constructor that omits it uses
   the axiom too) `maurerCartan` (`Connection.lean:373`), `localGaugePotential`
   (`Connection.lean:529`), `canonicalForm` (`HorizontalLiftGap.lean:120`), the form inside
   `gaugeActionOnConnection` (`GaugeTransformation.lean:438`), `LieAlgValued2Form.zero`
   (`Curvature.lean:332`), the `Neg` instance (`Curvature.lean:342`), `CurvatureForm`
   (`Curvature.lean:371`) and `localFieldStrength` (`Curvature.lean:474`). Checked here:
   `CurvatureForm` and `localFieldStrength` are identically zero, so they would pass a
   coefficient-continuity reading (Part E); `localGaugePotential` would FAIL it for at least
   one in-tree input (Part F), so under option (a) its definition, not only its proof, would
   have to change (for example to a form on the subtype `U`). The others are not checked. (b) Keep the opaques with no content (the current state). That is consistent,
   but the `smooth` fields then certify nothing. (c) The route this package refutes is
   "define the opaque as smoothness and prove the axiom". It is refuted for every definition
   with continuity content at some non-discrete base. (d) The charter plan
   (`MathLibDebt.lean:631-650`) re-types `TangentData` onto Mathlib's `TangentSpace` and
   replaces the Prop with a `ContMDiff` predicate. That is option (a) under new types. If it
   also keeps an axiom over all maps, the same objection applies by inspection (not checked).
3. **The tree builds one live form of the refuted shape, and one latent one** (kernel-checked,
   Parts E and F). `localGaugePotential` (`Connection.lean:529-544`) and `localFieldStrength`
   (`Curvature.lean:474`) are both defined on all of `M` as "pull back through the section on
   `U`, `0` off `U`", the indicator shape. They differ in what sits on `U`:
   * `localFieldStrength` is **latent**. While `LieAlgebraOf.bracket` is the zero placeholder
     and `CurvatureForm` has no `dω` term, its value on `U` is also `0`, so it is the zero form
     and every coefficient is continuous (`localFieldStrength_coeff_continuous`, for every
     bundle, connection, `U` and section). It would become a live instance only once a `dω`
     term or a non-zero bracket lands. (An earlier version of this README and a live-feed event
     said it "would generally fail at the boundary of `U`"; that was wrong for the current tree.)
   * `localGaugePotential` is **live**. With the in-tree `trivBundle`, `canonicalConnection` and
     the constant gauge over the open patch `(0, ∞)`, its coefficient along a unit-coordinate
     tangent vector is `1_{(0,∞)}`, which jumps at `0`
     (`localGaugePotential_trivBundle_coeff_not_continuous`), while the axiom supplies its
     `smooth` field. In general it is discontinuous at boundary points of `U` where the
     pulled-back coefficients do not tend to `0` (prose; only the instance above is checked).
   In textbook geometry a local gauge potential is a form on `U` only; the jump comes from the
   in-tree extension by zero, not from the connection or the gauge (in the global gauge the
   coefficient is constant, `localGaugePotential_trivBundle_univ_coeff_continuous`).
4. **Physically.** A gauge potential `A_μ(x)` whose components jump across a wall is a
   legitimate value of the in-tree type `LieAlgValued1Form G ℝ`
   (`discontinuousLieAlgValued1Form`), and the axiom supplies its `smooth` field. Read as
   smoothness, the axiom would say every such configuration is a smooth field, which is false. With the opaque
   left opaque, the axiom says nothing of the kind and stays consistent. What a jump does to
   the field strength is not formalized here, and no source is cited for it. Heuristically
   (uncited): a jump only in the component normal to the wall is pure gauge in the
   distributional sense (`A = θ(x) c dx = d(x θ(x) c)` for a constant `c`, so `F = 0`), so a
   jump alone does not force curvature on the wall; only tangential jumps would. On a genuine
   1-dimensional base every 2-form vanishes, so the 1-form witnesses on `ℝ` carry no curvature.
   (The in-tree `TangentData ℝ` has coordinates `ℕ → ℝ`, so the in-tree 2-form type on `ℝ` does
   not enforce that; `areaIndForm2` is a non-zero in-tree 2-form on `ℝ`.)

## What is NOT proved

* **The current axioms are not shown inconsistent.** With the opaques left opaque, the
  environment has the model `LieAlgValued1FormIsSmooth := True`,
  `LieAlgValued2FormIsSmooth := True`, which validates both axioms. Only the route that gives
  an opaque continuity content AND keeps its axiom is refuted. The model argument is
  metatheoretic, not kernel-checked.
* **Choice.** "No choice needed" is about the mathematics: the step and indicator functions
  exist in ZF, using excluded middle and no axiom of choice, so no Hamel basis or Zorn's lemma is
  involved (contrast s1062). It is not a claim about `#print axioms`. Every declaration still
  lists `Classical.choice`, because Mathlib's real numbers, their decidable order and
  `Set.indicator` go through it.
* **No smooth-manifold structure is used.** `TangentData` and `LieAlgebraOf` carry no
  topology in the tree, so the docstring's `Smooth (uncurry apply)` cannot be stated as
  written. It is addressed through its consequence, continuity, for every pair of topologies
  in which the coordinate readout is continuous. `ContMDiff` is not stated.
* **Restricted classes.** Readings with content only for connection forms on `P`
  (equivariance, reproduction of fundamental vector fields) or only for curvature forms of a
  connection are outside every theorem here. Part F does not refute them either:
  `localGaugePotential` is a form on the base `M`, not a connection form, and Part E shows the
  current curvature forms are zero. The restricted shapes that ARE covered are fibre-linear
  1-forms and antisymmetric, left-additive 2-forms. The only `ConnectionForm` instantiated is
  `canonicalConnection` on `trivBundle` (Part F); Part E quantifies over all bundles and
  connections but uses only that `CurvatureForm` ignores its connection.
* **Part F is one instance.** It exhibits one live discontinuous `localGaugePotential` (the
  in-tree trivial bundle, the in-tree canonical connection, the constant gauge over `(0, ∞)`).
  It does not characterise which bundles, connections and sections give one. Its patch is open
  and its gauge is the restriction of a global section, so neither is wild; the jump is the
  in-tree extension by zero. It is evidence about the in-tree definition, not a claim that a
  smooth gauge field in physics jumps.
* **Part E depends on the current placeholders.** `CurvatureForm` and `localFieldStrength`
  are zero only because `LieAlgebraOf.bracket` returns zero and no `dω` term exists. Once either
  changes, Part E's statements may become false and `localFieldStrength` may become live.
* **Discrete bases.** On a discrete base the continuity reading is vacuous
  (`form1_coeffContinuity_iff_discrete`), so nothing is refuted there.
* No in-tree statement, axiom, sorry or count changes.

## Negative controls (`controls/`, each expected to FAIL; not part of the evidence build)

| Mutant | Change | Observed failure | Twin (negation, proved in main file) |
|---|---|---|---|
| `M1OpenSet` | engine at the open set `univ` (constant form `1`) | `unsolved goals v0 : TangentData ℝ ⊢ False` (the side goal `¬ IsOpen univ`, simplified) | `constForm1_coeff_continuous`, `indForm1_univ` |
| `M2IndiscreteCodomain` | drop `heval` by taking `⊤` on `LieAlgebraOf G` | `` `fun_prop` was unable to prove `Continuous fun x ↦ x.coords 0` `` | `stepForm1_uncurry_continuous_indiscrete`; the open goal itself is refuted by `coords_not_continuous_indiscrete` |
| `M3DiscreteBase` | general-base refutation on discrete `ℕ`, `U = {0}` | `unsolved goals ⊢ False` (the side goal `¬ IsOpen {0}`, simplified) | `nat_form1_coeff_continuous` |
| `M4GuardInstrument` | `assert_pure_kernel` on an axiom user | `assert_pure_kernel failed: … depends on non-standard axiom(s) [PhysProof.LieAlgValued2FormIsSmooth.placeholder]` | (instrument; no twin) |
| `M5GuardMsgsPin` | pin an axiom user's report to the pure-kernel list | `❌️ Docstring on #guard_msgs does not match generated message: … + PhysProof.LieAlgValued1FormIsSmooth.placeholder]` | (instrument; no twin) |
| `M6ConstantStepAntisymm` | claim the constant step 2-form is antisymmetric | `unsolved goals case pos … h✝ : 0 ≤ p ⊢ False` (the goal `1 = -1`, simplified) | `stepForm2_not_antisymm` |
| `M7ZeroVectorField` | fibre-linear form along the zero field (drop `(v p).coords n = 1`) | `unsolved goals ⊢ False` (the side goal `∀ p, 0 = 1`, simplified) | `linIndForm1_zero_field_coeff_continuous` |
| `M8GlobalGauge` | Part F in the global gauge `U = univ` instead of the open patch `(0, ∞)` | `unsolved goals ⊢ False` (the side goal `¬ IsClosed univ`, simplified) | `localGaugePotential_trivBundle_univ_coeff_continuous` |

M1, M3, M6, M7 and M8 each fail at the mathematically false step (the dropped hypothesis is
simplified to `False`), not on a type error. The main file proves the negation of each
mutant's statement. M2's failing output names an automation failure (`fun_prop` has no lemma
for `LieAlgebraOf.coords`). The mutant is unprovable by any tactic all the same: its open goal
is refuted by `coords_not_continuous_indiscrete`, and its statement by
`stepForm1_uncurry_continuous_indiscrete`. M4 and M5 are instrument checks rather than false
claims. They show that the 61 `assert_pure_kernel` guards and the 13 `#guard_msgs` pins detect
the project axioms.

Instrument note: `#print axioms` run inside `namespace PhysProof.…` or under `open PhysProof`
prints the axiom as `LieAlgValued1FormIsSmooth.placeholder`, without the `PhysProof.` prefix.
The `#guard_msgs` pins therefore sit after the closing `end`, where names print in full.

## Reproduce

```
/home/mischa/projects/PhysProof-scratch/loop-2026-11-15/lean-check.sh <worktree> \
  META/s1063-lie-algvalued-form-smooth-reading/LieFormContinuityReading.lean --olean
# then each control (expected exit 1):
/home/mischa/projects/PhysProof-scratch/loop-2026-11-15/lean-check.sh <worktree> \
  META/s1063-lie-algvalued-form-smooth-reading/controls/M1OpenSet.lean
```
