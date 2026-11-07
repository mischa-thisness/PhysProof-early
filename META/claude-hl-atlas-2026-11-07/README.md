# claude-hl-atlas-2026-11-07: transport, right equivariance and holonomy on the normed-base atlas

Worker branch `claude/claude-hl-atlas-2026-11-07`, base `ef1273f8925a327a336a40fbf26621847334c5a2`.
Spec: `/home/mischa/projects/PhysProof-scratch/claude-loop-2026-11-07/specs/claude-hl-atlas-2026-11-07.md`
(the adversarial review's revised units were followed where they differ from the original units,
inside the two claimed paths).

Commits: `8b1335c9c` (first submission), `fc6090417` (fix round) and a round-2 commit on top (none
amended). The fix round answers two blocking review findings, and round 2 answers the round-1
recheck notes; see "Fix round" and "Round 2" at the end.

## What landed

Two new modules. `NormedAtlasHolonomy` imports `NormedBaseAtlas`; `HorizontalLiftReplacement`
imports `NormedAtlasHolonomy` and `MatrixHorizontalLift`. Only `HorizontalLiftReplacement` is a
leaf. Both build through `scripts/lake-build.sh` with exit 0 and no warning or error lines for
either file. No linter is switched off: the earlier section-wide
`set_option linter.unusedSectionVars false` is gone, and the six theorems that do not use
`[StarModule ℝ 𝔸] [ContinuousStar 𝔸]` carry `omit ... in`. No declaration in either file carries
`@[nolint]`: round 2 removed the one suppression together with the declaration it sat on
(`covers_seg`, see "Round 2").

Every theorem in both files (40 + 37) is under `assert_pure_kernel`. The count is taken in the Lean
environment (theorem constants of each module that have source declaration ranges) and agrees with a
source regex that allows a leading attribute such as `@[simp]`. `#print axioms` on 69 headline
and supporting declarations gives `[propext, Classical.choice, Quot.sound]` and nothing else. An
environment scan over every constant the two modules add (153 + 89, of which 87 + 51 are
user-facing; the rest are compiler and equation auxiliaries) finds no axiom outside those three
and no `sorryAx` (`build-receipt.json`). No `sorry`, no `axiom`, no edit to any existing file.

A scratch copy of the base `PhysProof.lean` with the two root imports added compiles with exit 0,
and the root `#lint only vacuousDecl sorryInDef barePropField impossibleInstance synTaut
checkUnivs in PhysProof` reports `Found 0 errors in 38644 declarations ... All linting checks
passed!` with no suppression in either file (base root: 38529 declarations, 0 errors). The same
holds with the module renamed to `NormedAtlasLegacyShape`. In round 1 a top-level `covers_seg`
without `@[nolint vacuousDecl]` made this lint fail (negated control); round 2 removed that
declaration instead of suppressing the finding. Details are in `build-receipt.json`, under
`root_lint`.

| File | Lines | Imports |
|---|---|---|
| `PhysProof/Geometry/FiberBundle/NormedAtlasHolonomy.lean` | 703 | `NormedBaseAtlas` |
| `PhysProof/Geometry/FiberBundle/HorizontalLiftReplacement.lean` (rename requested, see integrator request 2) | 604 | `NormedAtlasHolonomy`, `MatrixHorizontalLift` |

`transport_const` and `BaseIntervalPath.const` live in `NormedAtlasHolonomy.lean` only; the second
file imports them.

All names below are in namespace `PhysProof.UnitaryBundleLift`.

### NormedAtlasHolonomy.lean

The setting: `B : NormedTransportAtlas E 𝔸 F ι`. It has charts over a real normed space `E`, fibres
with `coord i x : F x ≃ unitary 𝔸` (`NormedBaseAtlas.lean:286`), analytic local connection forms,
and unitary transitions that act on the left. The in-tree theorem used throughout is
`NormedTransportAtlas.existsUnique_horizontal` (`NormedBaseAtlas.lean:526`).

| Line | Declaration | Plain statement |
|---|---|---|
| 89, 95 | `BaseIntervalPath.const`, `const_pos` | The constant path at `x`, with velocity `0`. |
| 105 | `OpenBaseConnection.horizontal_const` | Along a constant path every constant curve solves the chart ODE, because the coefficient `A(x)(0)` is zero. |
| 115 | `OpenBaseConnection.Horizontal.mul_const` | Right multiplication by a constant preserves the chart ODE. |
| 135 | `NormedTransportAtlas.isHorizontal_const` | The constant section over a constant path is horizontal. |
| 143 | `NormedTransportAtlas.transport` | Parallel transport: endpoint of the unique horizontal lift. |
| 148 | `NormedTransportAtlas.transport_spec` | Any horizontal section with the right start ends at `transport`. |
| 160 | `NormedTransportAtlas.transport_const` | Transport along a constant path is the identity. Counterpart of legacy `parallelTransport_const_loop`. |
| 169 | `NormedTransportAtlas.rmul` | The right action of `unitary 𝔸` on a fibre, read in chart `i`. |
| 176, 191 | `coord_rmul`, `rmul_indep` | The right action does not depend on the chart, because transitions act on the left. |
| 199, 206 | `rmulSection`, `IsHorizontal.rmulSection` | Right-translating a horizontal section keeps it horizontal (K&N I, Ch. II §1, condition (b)). |
| 220 | `transport_rmul` | Transport commutes with the right action. The legacy family never stated this. |
| 242, 248 | `chartTransport`, `coord_transport` | Read in one chart, transport is left multiplication by one unitary. |
| 262, 268 | `loopHolonomySet`, `one_mem_loopHolonomySet` | The chart-read transports of covered C¹ loops at `x`, and `1` belongs to them. Counterpart of legacy `holonomyGroup_one_mem`. It is named a Set on purpose: product closure is not proved for single C¹ loops. |
| 277, 282 | `coord_cast`, `rmul_cast` | Transport of fibre points along an equality of base points (helpers). |
| 287 | `transport_reverse_heq` | Global time reversal undoes transport. |
| 304–356 | `PathChain`, `.eval`, `.append`, `.reverse`, `.eval_append`, `.eval_rmul`, `.eval_reverse` | Piecewise-C¹ paths are finite chains of covered C¹ segments. Transport along chains composes, is right-equivariant and is undone by reversal. |
| 370–398 | `chainHol`, `coord_chain_eval`, `chainHol_append`, `chainHol_nil`, `chainHol_reverse` | The holonomy of a loop chain in chart `i`. It is anti-multiplicative in the order of travel, equals `1` on the empty chain, and inverts under reversal. |
| 408, 419 | `holonomySubgroup`, `mem_holonomySubgroup` | The holonomy group of piecewise-C¹ loops at `x`, read in chart `i`, as a genuine `Subgroup (unitary 𝔸)`. |
| 424, 436 | `chartTransport_mem_holonomySubgroup`, `loopHolonomySet_subset_holonomySubgroup` | Single C¹ loops embed in it. |
| 450–500 | `QuaternionRectangleAtlas.Pl`, `A`, `A_apply`, `conn`, `atlas`, `form_eq`, `coord_val`, `coord_symm_val`, `seg`, `seg_start`, `seg_end` | The one-chart `(i, j)` quaternion connection on `ℝ²` and straight segments. |
| 503–559 | `QuaternionRectangleAtlas.transport_seg`, `rect`, `rect_hol`, `holonomy_nontrivial` | Non-degeneracy control (below). Each of the four segments of `rect` carries its cover proof inline, `show atlas.Covers _ from fun _ _ => ⟨(), mem_univ _⟩` (the only chart's domain is `univ`). |
| 573, 579 | `FourDimHolonomyExample.one_mem_4d`, `transport_rmul_4d` | The family on `FourDimAtlasExample.atlas`. `one_mem_4d` is the constant loop at `path.pos 0`, which the lower chart contains. `transport_rmul_4d` runs along the four-coordinate path, which no single chart contains. |
| 589–619 | `FourDimHolonomyExample.lmul`, `unitJ`, `mid`, `mid_mem`, `coord_val`, `coord_symm_val`, `lmul_chart_dependent` | Mutant control (below). |

### HorizontalLiftReplacement.lean

| Line | Declaration | Plain statement |
|---|---|---|
| 96 | `NormedTransportAtlas.CoversBase` | Every base point lies in some chart domain. |
| 102, 120 | `horizontal_exists_of_start`, `_unit` | Legacy shape of `horizontalLift_exists_unconditional`: over a covering atlas, every C¹ path has a horizontal section from every start. This is `.exists` of `existsUnique_horizontal`. |
| 111, 127 | `horizontal_eq_of_start`, `_unit` | Legacy shape of `horizontalLift_unique`: two horizontal sections with the same start agree everywhere. This is the uniqueness half of `existsUnique_horizontal`. |
| 138 | `horizontal_const_of_const` | Over a covering atlas a horizontal section over a constant path is constant. The proof goes through `horizontal_eq_of_start`, the same step the legacy `parallelTransport_const_loop` takes from `horizontalLift_unique`. |
| 147 | `gluedLift_const` | Glued transport along a constant path is the identity for every itinerary, with no cover hypothesis. |
| 155 | `horizontal_const_of_mem_chart` | Sharp form: a chart at the single base point suffices. |
| 168 | `itinerary_eval_const` | Itinerary evaluation along a constant path is the identity. |
| 180 | `AtlasLegacyShapeExample.fourDim_coversBase` | The two-chart `ℝ⁴` quaternion atlas satisfies `CoversBase`. |
| 200–232 | `unitary_ne_neg`, `flipAtOne`, `flipped_not_horizontal`, `flipped_control_inhabited` | Discriminating control (below). |
| 241–283 | `emptyAtlas`, `emptyAtlas_horizontal`, `jump`, `jump_zero`, `jump_one`, `one_ne_neg_one`, `uniqueness_fails_without_cover`, `const_fails_without_chart` | Mutants (below). |
| 292, 302 | `along_one_imI`, `const_not_horizontal` | Chart-level no-disguise control (below). |
| 323–394 | `form_false`, `along_half_imI`, `lowerPiece`, `const_section_not_horizontal`, `horizontal_lift_not_const` | Atlas-level no-disguise control (below, new in the fix round). |
| 402 | `fourDim_const_itinerary` | The itinerary hypothesis over a constant path is inhabited on the `ℝ⁴` atlas. |
| 433 | `UnitaryMatrixAtlas.un_existsUnique` | `existsUnique_horizontal` at `𝔸 := Matrix n n ℂ` for every finite `n`, with structure group `U(n) = unitary (Matrix n n ℂ)`, under the scoped L2 operator norm. Its content is that the six instances resolve (they are checked as `example`s above it), so the carrier admits `n ≥ 3`. No atlas with `n ≥ 3` is built. |
| 443–515 | `M2`, `X`, `Y`, `Z`, `generator`, `X_anti`, `Y_anti`, `Z_anti`, `generator_anti`, `generator_trace`, `every_coefficient_nonzero`, `coefficients_noncommute`, `fourForm`, `connection`, `u2Atlas`, `u2_existsUnique` | A nonzero, noncommuting, traceless `su(2)` four-form over `ℝ⁴` (`iσx, iσy, iσz, iσx+iσy`) and its unique `U(2)` horizontal lift along the four-coordinate path. |
| 523–535 | `entryL2`, `along_trace`, `su2_stay` | Chart-level `SU(2)`-stay: the `U(2)` lift of that traceless form keeps determinant 1, through the norm-free in-tree `MatrixHorizontalLift.matrixLift_det_one`. `su2_stay` states existence only. Uniqueness of the chart-level lift is `OpenBaseConnection.horizontal_unique` and is not restated. |

## Non-vacuity and mutant controls

* **Non-degenerate holonomy** (`QuaternionRectangleAtlas.holonomy_nontrivial`). Take the one-chart
  connection `A(v) = v₁ i + v₂ j` over `ℝ²`. It is non-flat, since `i` and `j` do not commute. The
  boundary of the `π/2 × π/2` square, as a four-segment `PathChain`, has holonomy `-1 ≠ 1`, so
  `holonomySubgroup` is not the trivial group in a model with curvature. `rect_hol` identifies the
  chain holonomy with the in-tree `rectHolonomy` product, and `transport_seg` computes straight-
  segment transport as `exp(-A(q - p))`.
* **Left-action mutant** (`FourDimHolonomyExample.lmul_chart_dependent`). Read the left action in
  a chart by the same recipe as `rmul`. At the overlap point `x₀ = 1/2` the two charts of
  `FourDimAtlasExample.atlas` then give different answers, because the transition
  `cos(1/2) + sin(1/2) i` does not commute with `j` (the `k`-components differ by
  `2 cos(1/2) sin(1/2) > 0`). This is the hinge of `coord_rmul`: only the right action descends.
* **Cover mutants** (`uniqueness_fails_without_cover`, `const_fails_without_chart`). Take an atlas
  whose only chart is empty. Horizontality is then vacuous, and both the legacy-shaped uniqueness
  and the constant-path theorem are FALSE. This shows the cover cannot be dropped. It does not
  show that `CoversBase` is minimal; the path-level `B.Covers γ` suffices, as
  `existsUnique_horizontal` already shows.
* **Discriminating control** (`flipped_not_horizontal`, `flipped_control_inhabited`). On the
  covering `ℝ⁴` atlas, negating a horizontal section at `t = 1` destroys horizontality, and
  horizontal sections exist from every start. So horizontality picks out sections in a model with
  more than one fibre point.
* **No-disguise controls**. These check that "horizontal over a constant path implies constant" is
  not the degenerate "every horizontal curve is constant" (the option-(A) failure mode).
  - Chart level, `const_not_horizontal`: over the non-constant four-coordinate path, no constant
    unitary curve solves `NormedBaseExample.connection.Horizontal`.
  - Atlas level, `const_section_not_horizontal`, new in the fix round: on
    `FourDimAtlasExample.atlas` (two charts, and no single chart contains the path) no constant
    section is `IsHorizontal`. This is the setting of `horizontal_const_of_const`. Read in the lower
    chart on `[0, 1/2]`, a constant section has zero derivative. The coefficient `A(γ(1/2))γ'(1/2)`
    has `i`-component `5/8` (`along_half_imI`), so the ODE would need a nonzero derivative.
  - `horizontal_lift_not_const`: from every start, the horizontal section of
    `FourDimAtlasExample.unique_lift` exists and is not the constant section.
* **Matrix control** (`u2_existsUnique`, `coefficients_noncommute`, `every_coefficient_nonzero`):
  the U(2) instance uses a nonzero noncommuting form, not the zero form.
* **Inhabited hypotheses**: `fourDim_coversBase`, `fourDim_const_itinerary`, `one_mem_4d` (a
  constant loop inside the lower chart), and `transport_rmul_4d` (along a path that no single
  chart contains, `FourDimAtlasExample.no_single_chart`).
* **Root-lint negated control** (fix round, on the round-1 source). With the
  `@[nolint vacuousDecl]` line removed from the then top-level `covers_seg`, the root-copy lint
  failed on `covers_seg` (`build-receipt.json`, `root_lint.round1_mutant_without_nolint`). This is
  why round 2 removed the declaration: the root lint now passes with no suppression.

## What this does NOT prove

* It does not prove, close, edit or re-point `horizontalLift_exists_unconditional`
  (`Connection.lean:1598`) or `horizontalLift_unique` (`Connection.lean:1620`). The same holds for
  their consumers `parallelTransport`, `parallelTransport_fiber`, `parallelTransport_const_loop`,
  `parallelTransport_same_fiber`, `holonomy`, `holonomy_spec`, `holonomyGroup` and
  `holonomyGroup_one_mem`. No count changes. As typed, both legacy markers depend on a
  `Classical.choose` velocity and an identity-on-coordinates connection form, so they are not open
  mathematics. Nothing here bears on them except by supplying counterparts on corrected types.
* `horizontal_exists_of_start` and `horizontal_eq_of_start` add no new mathematics. They are the
  two halves of the in-tree `existsUnique_horizontal` under a stronger, bundle-level cover. They
  fix the legacy shape for the decision; the path-level theorem is strictly stronger.
* Action convention. The legacy family is typed with a left `MulAction G P` (`g • p`;
  `Connection.lean` reads it in prose as `R_g`, with `ω(g • p, ·) = Ad(g⁻¹) ω(p, ·)`). The
  counterparts here use an explicit right action (`rmul`, `z · h`), and the mutant
  `lmul_chart_dependent` shows a left action read in charts does not descend. The spec lists the
  left/right convention review as OPEN. Any migration has to reconcile the two conventions; this
  work does not.
* Base: a real normed space, not a manifold (no `S⁴`, `T⁴`). Regularity: `ContDiffOn ℝ ⊤` is the
  analytic order `ω` on this toolchain (`example : (⊤ : WithTop ℕ∞) = ω := rfl` is in the file),
  not merely `C^∞`. Paths: C¹ on a compact interval; holonomy uses piecewise-C¹ chains.
* `holonomySubgroup`: not shown closed, a Lie subgroup, chart-independent up to conjugation, or
  related to curvature (no Ambrose–Singer). `loopHolonomySet` (single C¹ loops) is not shown
  closed under products, because concatenating C¹ loops needs reparametrisation.
* `SU(n)`: reached only at chart level, for the one `su(2)` example (`su2_stay`). `SU(n)`-valued
  fibres and `SU(n)` membership of the glued atlas lift are not built. `un_existsUnique` shows only
  that the `Matrix n n ℂ` carrier admits every `n`, including `n ≥ 3`; no atlas with `n ≥ 3` is
  constructed. The unit quaternions already are `SU(2)`, so the matrix carrier is not the first
  non-abelian case. Note for the record: the original unit text says "SU(N) existence not built",
  which is false at coefficient grade.
  `MatrixHorizontalLift.exists_matrixLift_mem_specialUnitaryGroup` (row-sum norm) and
  `matrixLift_det_one` (norm-free) already exist.

## Relation to open targets

The related open targets are `horizontalLift_exists_unconditional` and `horizontalLift_unique`.
Both are gated on Mischa's decision s920-horizontal-lift-restatement
(`JOURNAL/continuity/40289007-cc21-414d-a10f-99193ac9b092.json`) and on DIRECTIVES s837 (statement
and count changes are gated). This work is additive evidence for option (B) of that decision.
Each of the 8 inventoried legacy consumers now has a pure-kernel counterpart on the corrected
types:

* `parallelTransport`: `transport` and `transport_spec`.
* `parallelTransport_fiber` and `parallelTransport_same_fiber`: these become typing facts, since
  `transport` lands in `F (γ.pos b)`.
* `parallelTransport_const_loop`: `transport_const` and `horizontal_const_of_const`.
* `holonomy` and `holonomy_spec`: `chartTransport` and `coord_transport`.
* `holonomyGroup` and `holonomyGroup_one_mem`: `loopHolonomySet`, `holonomySubgroup` and
  `one_mem_loopHolonomySet`.

The pair is also presented jointly in the legacy shape. This does not close either target. The
targets are statements about the legacy `ConnectionForm`, `TangentData` and `HorizontalPath` types,
which this work does not touch, and migration is a statement change that only Mischa can approve.

## Integrator requests

1. **Root imports for `PhysProof.lean`.** Add them after
   `import PhysProof.Geometry.FiberBundle.NormedBaseBundle` (line 262 at base), after the rename
   in item 2:
   ```
   import PhysProof.Geometry.FiberBundle.NormedAtlasHolonomy
   import PhysProof.Geometry.FiberBundle.NormedAtlasLegacyShape
   ```
   If the rename is declined, the second line is
   `import PhysProof.Geometry.FiberBundle.HorizontalLiftReplacement`. The root-copy lint passes
   with either line (`build-receipt.json`, `root_lint.current_name` and `root_lint.renamed`).
   `bash scripts/check-orphans.sh` exits 1 on this branch and lists both new modules as orphaned
   (1203 modules, 1201 reachable from the root). That is expected: it turns green only once these
   two imports land.
2. **Precondition of integration: rename the module to a neutral path.** The coordination claim
   fixed the path `PhysProof/Geometry/FiberBundle/HorizontalLiftReplacement.lean`, taken from the
   original triage proposal. The worker cannot amend the claim (it may not run `coordination.py`)
   and may not create files outside the claim. The spec's revised unit asks for a neutral name,
   because "Replacement" in a module name asserts a migration that is still Mischa's open decision
   s920. The module docstring now says this. It no longer calls the name "historical", which was
   inaccurate because the file is new in `8b1335c9c`. No other file imports the module, and no
   declaration name depends on the file name. To rename:
   ```
   git mv PhysProof/Geometry/FiberBundle/HorizontalLiftReplacement.lean \
          PhysProof/Geometry/FiberBundle/NormedAtlasLegacyShape.lean
   ```
   Then drop the last sentence of the module docstring (lines 21–24: "The module path was fixed
   ... precondition of integration."), and replace `HorizontalLiftReplacement` by
   `NormedAtlasLegacyShape` in this README and in `build-receipt.json`. A copy renamed exactly this
   way, with the docstring unchanged, compiles with exit 0 under `--root` in a scratch symlink
   mirror, and the root-copy lint with the renamed import passes (`root_lint.renamed`). Please also
   update the claim registry row to the new path.
3. Glossary and new-module-review entries for both modules: transport, right equivariance, holonomy
   subgroup (piecewise-C¹), legacy-shaped pair, U(n) carrier. The controls are as listed above.
4. Optional docs note (not done here, because it is outside the claim): under "Geometry consumer
   inventory" in `docs/STATEMENT-REPAIR-PROTOTYPES.md`, name the compiled counterparts listed in
   "Relation to open targets". `statement-repairs.json` should stay at specification-review.
5. **Decision packet.** The queued question for s920-horizontal-lift-restatement is stale in two
   ways, and a refreshed packet should cite the declarations above as the concrete option-(B)
   surface. The packet is not filed from this worker.
   - It still offers option (A), which is certified degenerate:
     - In tree: `META/s920-wall-reverify/horizontalLift_unique/skeptic2/S2Indep.lean:290`,
       `exists_schema_iff_zero`. For every velocity family `V`, the legacy existence schema holds
       iff `V ≡ 0`.
     - Not in tree, scratch probe
       `/home/mischa/projects/PhysProof-scratch/claude-loop-2026-11-07/probes/horizontalLift_unique/check_optionA.lean`,
       `optionA_degenerate`. Under any kernel-constant (genuine-derivative-like) velocity, legacy
       uniqueness holds degenerately and legacy existence is false. It uses the standard three
       axioms plus `LieAlgValued1FormIsSmooth.placeholder`, which is needed only to build a
       concrete legacy `ConnectionForm`.
   - It asks for option (B)'s chart-by-chart uniqueness bridge, which exists.
     `OpenBaseConnection.horizontal_unique` (`NormedBaseTransport.lean:101`) is proved from the
     Gronwall brick `horizontalLift_Icc_unique_of_linear` (`HorizontalLiftPicard.lean:1485`), and
     it is glued over the atlas as `NormedTransportAtlas.existsUnique_horizontal`
     (`NormedBaseAtlas.lean:526`).
   - The manifold-interface side, s927-unitary-manifold-bridge, has an answer at concrete scope:
     `JOURNAL/continuity/s931-codex-concrete-manifold-bridge-answer.json`. The carryforward lists
     s927 as in CONFLICT, so reconcile it before citing it as settled.
6. Not built (follow-ups): a `LocallyTrivialPrincipalBundle` bridge to the legacy `P`/`proj` types
   (spec unit 2); `SU(n)` at atlas level; an atlas with `n ≥ 3`; chart-change conjugacy of
   `holonomySubgroup`; `C^∞` (rather than analytic) inputs; the left/right action reconciliation.
7. **sorry-db-guard WARN (not caused by this branch).** The pre-commit sorry-db-guard warns that the
   normalized catalogue hash would change (`6e7751d1 -> 5b158b5a`). That drift already exists at
   base. The committed `.sorry-db` is unchanged on the branch and its normalized hash is `6e7751d1`
   at both `ef1273f89` and HEAD. The round-1 recheck's `sorry-scan` of a scratch archive of
   `ef1273f89` gives `5b158b5a`, the same as its scan of the round-1 HEAD, and the two scan outputs
   differ only in the `generated` timestamp (`review-build/round2/sorrydb.{base,head}.json`). The
   branch changes no catalogue entry, and the new files contain no `sorry`. Refreshing the
   catalogue (`bash scripts/sorry-scan.sh && python3 scripts/classify-proof-kind.py`) is base
   upkeep for the integrator, not a consequence of this merge.
8. For later environment scans: Lean generates the `PathChain` compiler auxiliaries
   (`PathChain.ctorIdx._impl` with `implemented_by`, and `eval/append/reverse._unsafe_rec`). They
   are not source tokens and carry only the standard three axioms (environment scan in
   `build-receipt.json`).

## Fix round (after review of `8b1335c9c`)

1. **Module name** (blocking 1). The worker cannot amend the claim, so the rename is the explicit
   integration precondition in request 2. Lines 19–24 of the module docstring were rewritten
   truthfully. They no longer say "historical"; they say nothing is replaced, edited or closed,
   that the path came from the claim and the triage proposal, and that a neutral rename is
   requested. The renamed copy was compiled and root-linted (request 2).
2. **Root `#lint` vacuousDecl on `covers_seg`** (blocking 2). `@[nolint vacuousDecl]` now sits
   directly above `QuaternionRectangleAtlas.covers_seg`
   (`NormedAtlasHolonomy.lean:508`). Its docstring says why: after unfolding, the body is
   `∀ t ∈ Icc 0 1, ∃ _ : Unit, _ ∈ univ`, and `_ ∈ univ` reduces to `True`, because the only
   chart's domain is `univ`. The `assert_pure_kernel` guard on `covers_seg` is kept. `rect` is
   unchanged; inlining the cover proof was not attempted, following the review. The root-copy lint
   now passes (0 errors in 38645 declarations), and the negated control fails as expected.
   *Superseded in round 2:* the declaration, its suppression and its guard were removed, and the
   cover proof is now inlined in `rect` (see "Round 2").
3. Non-blocking items addressed:
   - The header of `NormedAtlasHolonomy.lean` now separates `one_mem_4d` (a constant loop inside
     one chart) from `transport_rmul_4d` (the no-single-chart path).
   - `unusedSectionVars` is no longer disabled; `omit` is used instead.
   - An atlas-level no-disguise control was added.
   - The `su2_stay` and `un_existsUnique` docstrings and the `n ≥ 3` wording are now accurate.
   - The left/right action note, the references for request 5 and the corrected leaf-module
     wording were added.
   - The detectors were re-run after the final source edits (`detectors.txt`).
   - The root-copy lint is now part of the receipt.

## Round 2 (2026-11-07 UTC, after the recheck of `fc6090417`)

1. **No new suppression.** `QuaternionRectangleAtlas.covers_seg` is no longer a declaration. Its
   only use was the four cover arguments of `rect`, and each now carries the proof inline as
   `show atlas.Covers _ from fun _ _ => ⟨(), mem_univ _⟩`. The `show` gives the proof the stated
   type `atlas.Covers (seg p q)`, the type of `transport_seg`'s cover hypothesis. A first attempt
   with the bare lambda compiled `rect`, but `simp only [..., transport_seg]` in `rect_hol` no
   longer rewrote, and `rect_hol` and `holonomy_nontrivial` then failed `assert_pure_kernel` on
   `sorryAx` (wrapper exit 1, log `round2/build_NAH.log` under the scratch run directory
   `/home/mischa/projects/PhysProof-scratch/claude-loop-2026-11-07/runs/claude-hl-atlas-2026-11-07/`).
   Neither the statement nor the proof of `rect_hol` or `holonomy_nontrivial` changed. The guard
   `assert_pure_kernel QuaternionRectangleAtlas.covers_seg` went with its declaration. It is
   replaced by `assert_pure_kernel QuaternionRectangleAtlas.rect`, so the axiom closure of the
   inlined proofs stays guarded, through `rect`. `bash scripts/nolint-audit.sh --check` now
   reports `13 current, 13 registered` and `No new suppressions`, and the set of `@[nolint]`
   lines under `PhysProof/` (the audit's own scan) is identical to base. No `.nolint-registry`
   change is needed. The root-copy lint gives 0 errors in 38644 declarations, with the current
   name and with the rename.
2. **Theorem counts.** 40 + 37 (round 1 had 41 + 37 with `covers_seg`). The earlier "39 + 36"
   came from a `^theorem` regex that missed `@[simp] theorem const_pos`, `A_apply` and
   `fourForm_apply`. The count now comes from the Lean environment, and every counted theorem is
   named by an `assert_pure_kernel` line (declaration-to-guard cross-check: 0 unguarded, and 0
   guards naming a missing constant). `NormedAtlasHolonomy` has 44 guards: the 40 theorems plus the
   defs `BaseIntervalPath.const`, `NormedTransportAtlas.transport`,
   `NormedTransportAtlas.holonomySubgroup` and `QuaternionRectangleAtlas.rect`.
   `HorizontalLiftReplacement` has 37, one per theorem.
3. Integrator request 7 now says the sorry-db-guard drift exists at base. Request 1 now says that
   orphan-check turns green only once the root imports land. The rename stays a precondition in
   request 2, because it is outside the claim.
4. `HorizontalLiftReplacement.lean` is byte-unchanged in round 2. It was rebuilt against the new
   `NormedAtlasHolonomy` olean.

## Integration note (2026-11-07)

The integrator renamed `PhysProof/Geometry/FiberBundle/HorizontalLiftReplacement.lean` to
`PhysProof/Geometry/FiberBundle/NormedAtlasLegacyShape.lean` (integrator request 2) and dropped the
module-docstring sentence about the rename. No declaration changed. References above to the old
path describe the branch as submitted at 32e10cbe7.
