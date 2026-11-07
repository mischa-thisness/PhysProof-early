# claude-hl-atlas-2026-11-07: transport, right equivariance and holonomy on the normed-base atlas

Worker branch `claude/claude-hl-atlas-2026-11-07`, base `ef1273f8925a327a336a40fbf26621847334c5a2`.
Spec: `/home/mischa/projects/PhysProof-scratch/claude-loop-2026-11-07/specs/claude-hl-atlas-2026-11-07.md`
(the adversarial review's revised units were followed where they differ from the original units,
inside the two claimed paths).

## What landed

Two new leaf modules. Both build through `scripts/lake-build.sh` with exit 0 and no warnings in
either file. Every theorem in both files carries `assert_pure_kernel`. `#print axioms` on all 63
headline and supporting declarations gives `[propext, Classical.choice, Quot.sound]` and nothing
else (`build-receipt.json`). No `sorry`, no `axiom`, no edit to any existing file.

| File | Lines | Imports |
|---|---|---|
| `PhysProof/Geometry/FiberBundle/NormedAtlasHolonomy.lean` | 696 | `NormedBaseAtlas` |
| `PhysProof/Geometry/FiberBundle/HorizontalLiftReplacement.lean` | 507 | `NormedAtlasHolonomy`, `MatrixHorizontalLift` |

`transport_const` and `BaseIntervalPath.const` live in `NormedAtlasHolonomy.lean` only;
`HorizontalLiftReplacement.lean` imports them.

All names below are in namespace `PhysProof.UnitaryBundleLift`.

### NormedAtlasHolonomy.lean

The setting: `B : NormedTransportAtlas E 𝔸 F ι`, i.e. charts over a real normed space `E`, fibres
`F x ≃ unitary 𝔸`, analytic local connection forms, unitary transitions acting on the left.
In-tree theorem used throughout: `NormedTransportAtlas.existsUnique_horizontal`
(`NormedBaseAtlas.lean:526`).

| Line | Declaration | Plain statement |
|---|---|---|
| 87 | `BaseIntervalPath.const` | The constant path at `x`, with velocity `0`. |
| 103 | `OpenBaseConnection.horizontal_const` | Every constant curve solves the chart ODE along a constant path (the coefficient `A(x)(0)` vanishes). |
| 113 | `OpenBaseConnection.Horizontal.mul_const` | Right multiplication by a constant preserves the chart ODE. |
| 133 | `NormedTransportAtlas.isHorizontal_const` | The constant section over a constant path is horizontal. |
| 141 | `NormedTransportAtlas.transport` | Parallel transport: endpoint of the unique horizontal lift. |
| 146 | `NormedTransportAtlas.transport_spec` | Any horizontal section with the right start ends at `transport`. |
| 158 | `NormedTransportAtlas.transport_const` | Transport along a constant path is the identity. Counterpart of legacy `parallelTransport_const_loop`. |
| 167 | `NormedTransportAtlas.rmul` | The right action of `unitary 𝔸` on a fibre, read in chart `i`. |
| 173, 187 | `coord_rmul`, `rmul_indep` | The right action does not depend on the chart (transitions act on the left). |
| 195, 201 | `rmulSection`, `IsHorizontal.rmulSection` | Right-translating a horizontal section keeps it horizontal (K&N I, Ch. II §1, condition (b)). |
| 215 | `transport_rmul` | Transport commutes with the right action. The legacy family never stated this. |
| 237, 243 | `chartTransport`, `coord_transport` | Read in one chart, transport is left multiplication by one unitary. |
| 257, 263 | `loopHolonomySet`, `one_mem_loopHolonomySet` | Chart-read transports of covered C¹ loops at `x`; `1` belongs to it. Counterpart of legacy `holonomyGroup_one_mem`. Named a Set on purpose: product closure is not proved for single C¹ loops. |
| 280 | `transport_reverse_heq` | Global time reversal undoes transport. |
| 297–349 | `PathChain`, `.eval`, `.append`, `.reverse`, `.eval_append`, `.eval_rmul`, `.eval_reverse` | Piecewise-C¹ paths as finite chains of covered C¹ segments; transport along chains composes, is right-equivariant and is undone by reversal. |
| 363–391 | `chainHol`, `coord_chain_eval`, `chainHol_append`, `chainHol_nil`, `chainHol_reverse` | Holonomy of a loop chain in chart `i`; it is anti-multiplicative in the order of travel, `1` on the empty chain, and inverts under reversal. |
| 401, 412 | `holonomySubgroup`, `mem_holonomySubgroup` | The holonomy group of piecewise-C¹ loops at `x`, read in chart `i`, as a genuine `Subgroup (unitary 𝔸)`. |
| 417, 429 | `chartTransport_mem_holonomySubgroup`, `loopHolonomySet_subset_holonomySubgroup` | Single C¹ loops embed in it. |
| 497–552 | `QuaternionRectangleAtlas.transport_seg`, `rect`, `rect_hol`, `holonomy_nontrivial` | Non-degeneracy control (below). |
| 566, 572 | `FourDimHolonomyExample.one_mem_4d`, `transport_rmul_4d` | The family on `FourDimAtlasExample.atlas`, along a path no single chart contains. |
| 582–612 | `FourDimHolonomyExample.lmul`, `unitJ`, `mid`, `mid_mem`, `coord_val`, `coord_symm_val`, `lmul_chart_dependent` | Mutant control (below). |

### HorizontalLiftReplacement.lean

| Line | Declaration | Plain statement |
|---|---|---|
| 88 | `NormedTransportAtlas.CoversBase` | Every base point lies in some chart domain. |
| 94, 112 | `horizontal_exists_of_start`, `_unit` | Legacy shape of `horizontalLift_exists_unconditional`: over a covering atlas, every C¹ path has a horizontal section from every start. `.exists` of `existsUnique_horizontal`. |
| 103, 119 | `horizontal_eq_of_start`, `_unit` | Legacy shape of `horizontalLift_unique`: two horizontal sections with the same start agree everywhere. Uniqueness half of `existsUnique_horizontal`. |
| 130 | `horizontal_const_of_const` | Over a covering atlas a horizontal section over a constant path is constant, routed through `horizontal_eq_of_start` (the step the legacy `parallelTransport_const_loop` takes from `horizontalLift_unique`). |
| 139 | `gluedLift_const` | Glued transport along a constant path is the identity for every itinerary, with no cover hypothesis. |
| 147 | `horizontal_const_of_mem_chart` | Sharp form: a chart at the single base point suffices. |
| 160 | `itinerary_eval_const` | Itinerary evaluation along a constant path is the identity. |
| 172 | `AtlasLegacyShapeExample.fourDim_coversBase` | The two-chart `ℝ⁴` quaternion atlas satisfies `CoversBase`. |
| 209, 224 | `flipped_not_horizontal`, `flipped_control_inhabited` | Discriminating control (below). |
| 233–275 | `emptyAtlas`, `emptyAtlas_horizontal`, `jump`, `uniqueness_fails_without_cover`, `const_fails_without_chart` | Mutants (below). |
| 294 | `const_not_horizontal` | No-disguise control (below). |
| 314 | `fourDim_const_itinerary` | The itinerary hypothesis over a constant path is inhabited on the `ℝ⁴` atlas. |
| 343 | `UnitaryMatrixAtlas.un_existsUnique` | For every finite `n`, `existsUnique_horizontal` holds with structure group `U(n) = unitary (Matrix n n ℂ)` under the scoped L2 operator norm (the six instance checks are `example`s above it). |
| 356–425 | `X`, `Y`, `Z`, `generator`, `generator_anti`, `generator_trace`, `every_coefficient_nonzero`, `coefficients_noncommute`, `fourForm`, `connection`, `u2Atlas`, `u2_existsUnique` | A nonzero, noncommuting, traceless `su(2)` four-form over `ℝ⁴` (`iσx, iσy, iσz, iσx+iσy`) and its unique `U(2)` horizontal lift along the four-coordinate path. |
| 433–444 | `entryL2`, `along_trace`, `su2_stay` | Chart-level `SU(2)`-stay: the `U(2)` lift of that traceless form keeps determinant 1, through the norm-free in-tree `MatrixHorizontalLift.matrixLift_det_one`. |

## Non-vacuity and mutant controls

* **Non-degenerate holonomy** (`QuaternionRectangleAtlas.holonomy_nontrivial`): on the one-chart
  connection `A(v) = v₁ i + v₂ j` over `ℝ²` (non-flat, since `i` and `j` do not commute), the
  boundary of the `π/2 × π/2` square, as a four-segment `PathChain`, has holonomy `-1 ≠ 1`. So
  `holonomySubgroup` is not the trivial group in a model with curvature. `rect_hol` identifies the
  chain holonomy with the in-tree `rectHolonomy` product, and `transport_seg` computes straight-
  segment transport as `exp(-A(q - p))`.
* **Left-action mutant** (`FourDimHolonomyExample.lmul_chart_dependent`): the left action read
  in a chart by the same recipe as `rmul` gives different answers in the two charts of
  `FourDimAtlasExample.atlas` at the overlap point `x₀ = 1/2`, because the transition
  `cos(1/2) + sin(1/2) i` does not commute with `j` (the `k`-components differ by
  `2 cos(1/2) sin(1/2) > 0`). This is the hinge of `coord_rmul`: only the right action descends.
* **Cover mutants** (`uniqueness_fails_without_cover`, `const_fails_without_chart`): with an atlas
  whose only chart is empty, horizontality is vacuous, and both the legacy-shaped uniqueness and
  the constant-path theorem are FALSE. They show the cover cannot be dropped, not that
  `CoversBase` is minimal (the path-level `B.Covers γ` suffices, as `existsUnique_horizontal`
  already shows).
* **Discriminating control** (`flipped_not_horizontal`, `flipped_control_inhabited`): on the
  covering `ℝ⁴` atlas, negating a horizontal section at `t = 1` destroys horizontality, and
  horizontal sections exist from every start. Horizontality picks out sections in a model with
  more than one fibre point.
* **No-disguise control** (`const_not_horizontal`): over the non-constant four-coordinate path,
  no constant unitary curve is horizontal, so "horizontal over a constant path implies constant"
  is not the degenerate "every horizontal curve is constant" (the option-(A) failure mode).
* **Matrix control** (`u2_existsUnique`, `coefficients_noncommute`, `every_coefficient_nonzero`):
  the U(2) instance uses a nonzero noncommuting form, not the zero form.
* **Inhabited hypotheses**: `fourDim_coversBase`, `fourDim_const_itinerary`, `one_mem_4d`,
  `transport_rmul_4d` (the latter along a path that no single chart contains,
  `FourDimAtlasExample.no_single_chart`).

## What this does NOT prove

* It does not prove, close, edit or re-point `horizontalLift_exists_unconditional`
  (`Connection.lean:1598`) or `horizontalLift_unique` (`Connection.lean:1620`), nor their
  consumers `parallelTransport`, `parallelTransport_fiber`, `parallelTransport_const_loop`,
  `parallelTransport_same_fiber`, `holonomy`, `holonomy_spec`, `holonomyGroup`,
  `holonomyGroup_one_mem`. No count changes. As typed, both legacy markers depend on a
  `Classical.choose` velocity and an identity-on-coordinates connection form; they are not open
  mathematics, and nothing here bears on them except by supplying counterparts on corrected
  types.
* `horizontal_exists_of_start` and `horizontal_eq_of_start` add no new mathematics: they are the
  two halves of the in-tree `existsUnique_horizontal` under a stronger (bundle-level) cover. They
  fix the legacy shape for the decision; the path-level theorem is strictly stronger.
* Base: a real normed space, not a manifold (no `S⁴`, `T⁴`). Regularity: `ContDiffOn ℝ ⊤` is the
  analytic order `ω` on this toolchain (`example : (⊤ : WithTop ℕ∞) = ω := rfl` is in the file),
  not merely `C^∞`. Paths: C¹ on a compact interval; holonomy uses piecewise-C¹ chains.
* `holonomySubgroup`: not shown closed, a Lie subgroup, chart-independent up to conjugation, or
  related to curvature (no Ambrose–Singer). `loopHolonomySet` (single C¹ loops) is not shown
  closed under products; concatenating C¹ loops needs reparametrisation.
* `SU(n)`: reached only at chart level for the one `su(2)` example (`su2_stay`). `SU(n)`-valued
  fibres or `SU(n)` membership of the glued atlas lift are not built. Note for the record: the
  original unit text's "SU(N) existence not built" is false at coefficient grade
  (`MatrixHorizontalLift.exists_matrixLift_mem_specialUnitaryGroup`, row-sum norm, and
  `matrixLift_det_one`, norm-free, already exist). The unit quaternions already are `SU(2)`, so
  the matrix carrier adds the matrix presentation and `n ≥ 3`, not the first non-abelian case.

## Relation to open targets

Related open targets: `horizontalLift_exists_unconditional` and `horizontalLift_unique`, both
gated on Mischa's decision s920-horizontal-lift-restatement
(`JOURNAL/continuity/40289007-cc21-414d-a10f-99193ac9b092.json`) and DIRECTIVES s837 (statement
and count changes are gated). This work is additive evidence for option (B) of that decision:
every one of the 8 inventoried legacy consumers now has a pure-kernel counterpart on the
corrected types (`transport`/`transport_spec` for `parallelTransport`; the fibre lemmas
`parallelTransport_fiber`/`_same_fiber` become typing facts, since `transport` lands in
`F (γ.pos b)`; `transport_const` and `horizontal_const_of_const` for
`parallelTransport_const_loop`; `chartTransport`/`coord_transport` for `holonomy`/`holonomy_spec`;
`loopHolonomySet`/`holonomySubgroup` and `one_mem_loopHolonomySet` for
`holonomyGroup`/`holonomyGroup_one_mem`), and the pair is presented jointly in the legacy shape.
It does not close either target: the targets are statements about the legacy `ConnectionForm`,
`TangentData` and `HorizontalPath` types, which this work does not touch, and migration is a
statement change only Mischa can approve.

## Integrator requests

1. Root imports for `PhysProof.lean` (for example after
   `import PhysProof.Geometry.FiberBundle.NormedBaseBundle`, line 262 at base):
   ```
   import PhysProof.Geometry.FiberBundle.NormedAtlasHolonomy
   import PhysProof.Geometry.FiberBundle.HorizontalLiftReplacement
   ```
2. Module name. The claimed path fixed the name `HorizontalLiftReplacement.lean`. The adversarial
   review recommends a neutral name (for example `NormedAtlasLegacyShape.lean`), because
   "Replacement" asserts a migration that only Mischa can decide. The module docstring says the
   name is historical and that nothing is replaced. A rename at integration (plus the import line
   in item 1) would remove the mismatch.
3. Glossary / new-module-review entries for both modules: transport, right equivariance,
   holonomy subgroup (piecewise-C¹), legacy-shaped pair, U(n) carrier; controls as listed above.
4. Optional docs note (not done here, outside the claim): under "Geometry consumer inventory" in
   `docs/STATEMENT-REPAIR-PROTOTYPES.md`, name the compiled counterparts listed in "Relation to
   open targets". `statement-repairs.json` should stay at specification-review.
5. Decision packet: the queued question for s920-horizontal-lift-restatement still offers option
   (A), which is certified degenerate (any velocity-only repair keeping the legacy
   `ConnectionForm` closes uniqueness degenerately and refutes existence), and asks for a bridge
   that exists. A refreshed packet should cite the declarations above as the concrete option-(B)
   surface. Not filed from this worker.
6. Not built (follow-ups): a `LocallyTrivialPrincipalBundle` bridge to the legacy `P`/`proj`
   types (spec unit 2); `SU(n)` at atlas level; chart-change conjugacy of `holonomySubgroup`;
   `C^∞` (rather than analytic) inputs.

## Evidence files

* `build-receipt.json`: base SHA, sha256 of both files, toolchain, exact build commands, exit
  codes, last lines of the build output, and `#print axioms` for all 63 declarations.
* `detectors.txt`: the four honesty detectors (conditional-form, axiom-discharge,
  exfalso-vacuous, unused-hypothesis), their scan scope, and 0 findings naming either new file or
  any new declaration.
