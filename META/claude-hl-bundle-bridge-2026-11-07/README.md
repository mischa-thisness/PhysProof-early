# claude-hl-bundle-bridge-2026-11-07: bundle-to-atlas bridge with an equivariant unique horizontal lift

Worker: Claude (claude/claude-hl-bundle-bridge-2026-11-07), base `ef1273f8925a327a336a40fbf26621847334c5a2`.
Spec: `/home/mischa/projects/PhysProof-scratch/claude-loop-2026-11-07/specs/claude-hl-bundle-bridge-2026-11-07.md`.
I followed the REVISED unit. The source probes are `check_bundle_witness.lean` and
`check_bundle_atlas_bridge.lean` in `.../probes/horizontalLift_bundle_bridge/`.

## What landed

One new module, `PhysProof/Geometry/FiberBundle/BundleAtlasBridge.lean` (852 lines). It imports
only `NormedBaseAtlas`, `LocalTriviality` and `NormedBaseBundle`. Neither
`HorizontalLiftReplacement` nor `NormedAtlasHolonomy` exists in this checkout (base `ef1273f89`),
so "does not depend on them" holds trivially. The substantive fact is that the transitive
`PhysProof` import closure of the new module (28 modules besides itself, computed from the
`import` lines) contains neither of them, and contains no `PhysProof.Geometry.FiberBundle.Connection`,
Haag–Kastler or OS module.

Results:
- No `sorry`, no `axiom`, no edit to any existing file.
- 38 `assert_no_sorry` and 38 `assert_pure_kernel` guards in the file, one pair per new
  declaration in the receipt (the `BundleConnection` structure pair was added in fix round 1).
- `#print axioms` gives `[propext, Classical.choice, Quot.sound]` for all 38 new declarations
  (see `build-receipt.json`).
- The wrapper build of the module succeeded with 0 errors and 0 warnings in the new file
  (the log's warnings are all in pre-existing upstream modules).
- None of the four honesty detectors names a new declaration (`detectors.txt`).

## Declarations (file:line in `PhysProof/Geometry/FiberBundle/BundleAtlasBridge.lean`)

### Namespace `PhysProof.LocallyTrivialPrincipalBundle` (star coordinates)

| line | declaration | plain statement |
|---|---|---|
| 112 | `starTrans` | The bundle's own transition in star coordinates, `star (g_ij x)`. |
| 117 | `fibreSmul` | The left action restricted to a fibre `{p // π p = x}`. |
| 124 | `starChartEquiv` | On a patch, `z ↦ star (c_i z)` is a bijection from the fibre to `unitary 𝔸`. |
| 146 | `starCoordEquiv` | The same coordinate made total. Off the patch it uses a classically chosen covering chart. `starCoordEquiv_smul` proves the action law on that branch too, but no result's truth depends on the branch's value. |
| 153 | `starCoordEquiv_of_mem` | On the patch, the total coordinate is the star chart coordinate. |
| 162 | `star_coord_smul` | `star c_i (h • p) = star c_i (p) * star h`: the left action becomes right multiplication. |
| 168 | `starChartEquiv_smul` | The same identity, on a fibre chart. |
| 176 | `starCoordEquiv_smul` | The same identity for the total coordinate, on both branches: the convention check that s927 asks for. |
| 192 | `commute_of_unstarred_left_law` | Mutant control, general form: if the UN-starred coordinate obeyed a left law `c_j = val * c_i` on a fibre, the transition would commute with every unitary. |

### Namespace `PhysProof.UnitaryBundleLift`

| line | declaration | plain statement |
|---|---|---|
| 237 | `BundleConnection` | Local potentials on each patch, plus real-analytic (order `ω`) star transitions, satisfying the inhomogeneous gauge law `A_j = (s A_i − ds) s*` against the bundle's OWN transitions. |
| 257 | `BundleConnection.toAtlas` | The bridge: a bundle connection is a `NormedTransportAtlas` on the fibres `{p // π p = x}`. |
| 282 | `BundleConnection.toAtlas_covers` | Every base path is covered, because the patches cover `E`. |
| 294 | `BundleConnection.IsHorizontalP` | P-valued horizontality: on every chart window inside `baseSet i`, the star chart coordinate of the lift solves `ġ = −A_i(γ)(γ′) g`. |
| 306 | `BundleConnection.isHorizontalP_iff` | `IsHorizontalP` is equivalent to atlas `IsHorizontal` of the fibre-valued section. |
| 338 | `BundleConnection.existsUnique_horizontalP` | On any `[a, b]` with `a ≤ b`, from any `p₀` over `γ a`, there is exactly one lift that covers `γ` and is horizontal. |
| 354 | `BundleConnection.horizontalP_unique` | Two horizontal lifts with the same start are equal on `[a, b]`. |
| 368 | `BundleConnection.IsHorizontalP.smul` | Right-equivariance of horizontality: if `l` is horizontal, so is `t ↦ h • l t`. |
| 393 | `BundleConnection.IsHorizontalP.continuous` | Every horizontal lift is a continuous map `Icc a b → P`. |
| 463 | `BundleConnection.horizontalLift_existsUnique_bundle` | The legacy-shaped corrected statement on `[0, 1]`: `∃! l, (∀ t, proj (l t) = γ.pos t) ∧ IsHorizontalP A γ l ∧ l 0 = p₀`. |
| 471 | `BundleConnection.horizontalLift_exists_bundle` | The existence half. |
| 482 | `BundleConnection.horizontalLift_unique_bundle` | The uniqueness half: the counterpart of `horizontalLift_unique`, which is consumed directly only by `parallelTransport_const_loop` (and transitively by `holonomyGroup_one_mem`); `parallelTransport` uses only the existence half. |
| 493 | `BundleConnection.horizontalLift_smul_bundle` | Equivariance of the unique lift: the lift from `h • p₀` is `h • (the lift from p₀)` (Kobayashi–Nomizu I, §II.3, Prop. 3.1 and the remark on `R_a` that follows). |

### Namespace `PhysProof.UnitaryBundleLift.BundleAtlasWitness` (non-vacuity witness)

| line | declaration | plain statement |
|---|---|---|
| 517 | `leftAct` (scoped instance) | The left action on `E × unitary 𝔸`. It is `scoped`, following the CrossChartWitness precedent, to avoid a `Prod.mulAction` diamond. |
| 528 | `trivB` | The product principal bundle `E × unitary 𝔸 → E`, with `division_continuous`. |
| 552, 556 | `uU`, `uU_continuous` | A frame as a continuous map into `unitary 𝔸`. |
| 560 | `frameChart` | The frame-twisted chart `(x, w) ↦ (x, w · u(x)⁻¹)`. |
| 582 | `frameLTB` | The locally trivial frame bundle over an open cover. |
| 594 | `starTrans_frame` | Its own star transition is `u_j · u_i*`, the frame change of `NormedTransportAtlas.ofFrames`. |
| 607 | `frameConnection` | The `ofFrames` potentials as a `BundleConnection` on `frameLTB`. |
| 629 | `domain_cover` | The two half-spaces of `FourDimAtlasExample` cover `ℝ⁴`. |
| 639 | `fourDimBundle` | `ℝ⁴ × SU(2)`, with the identity chart on `{x₀ < 3/4}` and the rotating chart `cos x₀ + sin x₀ i` on `{1/4 < x₀}`. |
| 646 | `fourDimConnection` | The four-coordinate quaternion form, gauged by the two frames. |
| 654 | `fourDim_lift_existsUnique` | Non-vacuity headline: on `t ↦ (t, t², t³, t⁴)` there is exactly one lift from every start over `γ 0`. |
| 664 | `fourDim_starTrans_eq` | The bundle's own transition equals `FourDimAtlasExample.cocycle.trans false true`. |
| 671 | `fourDim_starTrans_nonconstant` | That transition takes two different values on the overlap. |
| 683 | `fourDim_no_single_chart` | The path lies in neither chart alone. |
| 692 | `fourDim_unstarred_no_left_law` | Mutant control: the UN-starred coordinate admits no left-transition law on the 4D overlap. |

The file also contains 14 `#check` lines and 3 `example` instantiations on the 4D bundle:
existence from `(γ 0, 1)`, continuity of every lift, and equivariance under the quaternion `j`.

## Non-vacuity controls

- `fourDim_lift_existsUnique` is an inhabited instance of the headline. The group is non-abelian
  (quaternion `SU(2)`). It has two charts, and neither contains the path
  (`fourDim_no_single_chart`), so the lift genuinely crosses a seam. The transition on the
  overlap is the bundle's own, and it is nonconstant (`fourDim_starTrans_nonconstant`, from the
  in-tree `cocycle_nonconstant_on_overlap`). This is not the degenerate model: in the zero model
  the legacy schema holds only because the velocity choice is identically zero
  (`HorizontalLiftChoice.exists_true_at_zero`).
- The `∃!` is itself a vacuity check. Every fibre here has more than one point, so a vacuous
  `IsHorizontalP` would break uniqueness.
- `IsHorizontalP.continuous` shows that horizontal lifts are continuous. Discontinuous
  pointwise fibre-choice lifts, the kind that satisfy the legacy schema at the zero velocity
  assignment, are therefore not horizontal here.
- No conditional form: besides the typeclass assumptions on `E`, `𝔸` and `P` (including
  `[CompleteSpace 𝔸]`), the only hypotheses of the headline are the structure
  `BundleConnection`, a `BaseIntervalPath` and the start condition. There is no "if a lift
  exists" premise. The witness inhabits `BundleConnection` concretely, with `𝔸 = Quaternion ℝ`.

## Mutant control (must fail, and does)

`fourDim_unstarred_no_left_law` (via `commute_of_unstarred_left_law`) treats the star in the
bridge as the mutation point. Suppose the plain chart coordinate `c_i` were used as
`NormedTransportAtlas.coord`. `coord_change` would then need a left law `c_true = val · c_false`.
On the 4D overlap at `x = (1/2, 1/2, 1/2, 1/2)` that forces the transition `cos(1/2) − sin(1/2) i`
to commute with `j`, which is false: the `imK` component gives `sin(1/2) = −sin(1/2)`. The star
convention is therefore load-bearing. The probe's other natural mutant drops the inhomogeneous
`−ds s*` term. Its in-tree control, `FourDimAtlasExample.conjugation_alone_wrong_4d`
(NormedBaseAtlas.lean:714), evaluates the two chart forms at the origin `x = 0`. The origin is
not in the overlap, because `0 ∉ {1/4 < x₀}`, so that theorem tests the gauge formula off the
overlap, not the law that `BundleConnection.law` requires on it. A scratch control outside the
tree covers the overlap point: `rv2_homogeneous_law_fails` (written by the round-2 reviewer,
recompiled in the fix round, pure kernel; `round2fix/homog_overlap_control.lean`) shows that the
conjugation-only law fails for `fourDimConnection` at `x = (1/2, 1/2, 1/2, 1/2)`. It is not part
of this branch.

## What this does NOT prove

- It does not close, retire or re-point `horizontalLift_exists_unconditional`
  (Connection.lean:1598) or `horizontalLift_unique` (Connection.lean:1620). Both stay as they
  are, and the public open count is unchanged. Those statements take an arbitrary topological
  group `G`, an arbitrary topological base `M`, the legacy `ConnectionForm` and a bare
  `γ : Icc 0 1 → M`. This file fixes `G := unitary 𝔸` and a real normed base `E`, and takes a
  `BundleConnection` and a `BaseIntervalPath`. `LocallyTrivialPrincipalBundle` only extends
  `PrincipalBundle`, so re-pointing `parallelTransport` and the holonomy family to these types
  would change their signatures: a DIRECTIVES s837 statement change, which is Mischa's decision.
- Regularity: the data must be ANALYTIC. `OpenBaseConnection.smooth` uses `ContDiffOn ℝ ⊤`, and
  in the pinned Mathlib `⊤ = ω`; `BundleConnection.trans_smooth` is written with `ω`. Smooth
  (`C^∞`) or `C¹` data are not covered.
- The base is a whole normed space, which is contractible, so every bundle here is topologically
  trivial. The several charts encode gauge, not topology, and no instanton-type nontriviality is
  covered.
- `BundleConnection` is the chartwise Čech form of a connection. `P` carries no manifold
  structure, so this is not a smooth connection one-form on the total space, and the lifts are
  shown continuous, not smooth. The smooth total-space picture is `QuaternionBase` on `E × S³`.
- The optional "general manifold base / general Lie group / SU(N) det-1" generality (spec OPEN
  item 5) is not attempted.

## Relation to the open target

Target: `horizontalLift_exists_unconditional` (Connection.lean:1598). It is a statement finding:
as typed, it is true only in the degenerate zero-velocity model (META S2-5,
`existsSchema_forces_zero`).

This unit is spec unit 2 (REVISED). It puts the corrected `∃!` statement, already proved at
atlas grade as `NormedTransportAtlas.existsUnique_horizontal`, onto the bundle type
`LocallyTrivialPrincipalBundle (unitary 𝔸) P E ι` with a `P`-valued lift, in the legacy shape.
It also adds the existence/uniqueness split pair and right-equivariance. It does not close the
target, because the types differ (above). For decision s920-horizontal-lift-restatement (D1) it
supplies a compiled corrected statement on the bundle type. For s927-unitary-manifold-bridge
(D2) it is only a chartwise candidate interface: s927 asks for a manifold/tangent interface to a
smooth total-space connection, which this module explicitly is not, and followup
s931-codex-concrete-manifold-bridge-answer already marks s927 answered at a concrete scope: base
the plane `ℝ × ℝ`, total space the plane times the quaternion unit sphere
(META/s931-manifold-integration/migration-review.md). The in-tree `QuaternionBase` on `E × S³`
over a normed base (QuaternionBaseManifold.lean) is not the scope s931 names. What this module
adds on that side is the left-action/right-multiplication convention (`starCoordEquiv_smul`)
and the lift's equivariance (`horizontalLift_smul_bundle`), both proved, for an arbitrary
locally trivial `unitary 𝔸`-bundle over a real normed base.

## Dropped or not done

- Nothing from the REVISED unit was dropped.
- The optional `lift_continuousOn` landed in a stronger form, as global continuity
  (`IsHorizontalP.continuous`).
- The docs entry in `docs/STATEMENT-REPAIR-PROTOTYPES.md` (revised item 9) is outside my claimed
  paths. It is requested from the integrator below, with proposed text.

## Integrator requests

1. **Root import** in `PhysProof.lean`, next to the other normed-base FiberBundle imports (for
   example after line 262, `import PhysProof.Geometry.FiberBundle.NormedBaseBundle`):
   ```
   import PhysProof.Geometry.FiberBundle.BundleAtlasBridge
   ```
   It imports no unreleased module, and no module imports it. Until it lands, the module is
   invisible to root-level gates, including the environment-wide `#lint` at PhysProof.lean:1767.
   One gate goes red meanwhile: `make orphan-check` (`scripts/check-orphans.sh`, in
   `INTEGRITY_CHECKS` at Makefile:408 and a prerequisite of `make audit` at Makefile:757)
   exits 1 naming this module: "ORPHANED (1)", 1202 modules, 1201 reachable. It is green at base `ef1273f89`
   (1201 modules, all reachable; `round2fix/orphans_base.out`). So `make integrity` and
   `make audit` stay red until this import lands.
   The round-1 recheck reports that a scratch file importing all 990 current root imports plus
   this module loads with exit 0 and no duplicate-declaration error
   (`review-build/r1_rootclash.lean`).
2. **New-module review / glossary entries.** The gate is `make glossary-coverage`
   (`python3 scripts/check-glossary-coverage.py --gate`, in `INTEGRITY_CHECKS`). On this branch
   it reports `HARD new-module-review: PhysProof/Geometry/FiberBundle/BundleAtlasBridge.lean`.
   That finding clears when the path `PhysProof/Geometry/FiberBundle/BundleAtlasBridge.lean`
   is added to the `module_inventory` array of `dashboard/src/data/glossary-coverage.json`
   (key at :1793; the array is sorted, so the entry goes between
   `.../BracketExtraction.lean` at :2196 and `.../BundleHorizontalLift.lean` at :2197). Until
   then the gate stays red for this module. It is also red at base for unrelated reasons:
   334 HARD findings without this module, 335 with it (`round2fix/glossary_gate_branch.out`,
   `round2fix/glossary_counterfactual.out`). Suggested glossary entries: `BundleConnection`
   (Čech-form unitary bundle connection, analytic data), `BundleConnection.toAtlas`
   (bundle-to-atlas bridge, star convention), `horizontalLift_existsUnique_bundle` (corrected
   legacy-shaped `∃!` lift, which does NOT discharge the legacy sorry),
   `horizontalLift_smul_bundle` (equivariance), and `fourDimBundle` (4D SU(2) two-chart
   witness).
3. **docs/STATEMENT-REPAIR-PROTOTYPES.md**. Land request 1 first: the file's header says it is
   kept under live path/name verification (`check-doc-freshness.py`), and the names below
   should be in the root build before the doc cites them. Proposed new dated subsection under
   "## Horizontal lifts" (:9), immediately before that section's last subsection,
   "### Geometry consumer inventory" (:263). The normed-base followups this module builds on
   sit later in the file, at :450-522 after "## Verification boundary" (:385), so appending
   after :522 is the other reasonable place.
   > ### Bundle-to-atlas bridge (2026-11-07)
   > `BundleAtlasBridge.lean` turns a `LocallyTrivialPrincipalBundle (unitary 𝔸) P E ι` with a
   > chartwise connection (`BundleConnection`: local potentials and the inhomogeneous gauge law
   > against the bundle's own transitions) into a `NormedTransportAtlas` on the fibres. Star
   > coordinates move the transitions from the right to the left. It proves a `P`-valued `∃!`
   > horizontal lift in the legacy shape (`horizontalLift_existsUnique_bundle`, with split
   > existence and uniqueness halves), right-equivariance (`horizontalLift_smul_bundle`) and
   > continuity of lifts. All are pure kernel. The witness is the two-chart `ℝ⁴ × SU(2)` bundle,
   > with a nonconstant transition and no single chart containing the path. A star-convention
   > mutant fails. Scope: real-analytic potentials and transitions (`⊤ = ω`); the base is a whole
   > normed space, so the bundles are topologically trivial and the charts encode gauge only; a
   > chartwise Čech connection, not a total-space connection one-form. The legacy declarations
   > are untouched and the open count is unchanged.
4. **Decision records**: append followups (not edits). To s920-horizontal-lift-restatement: a
   compiled chartwise corrected `∃!` statement on `LocallyTrivialPrincipalBundle (unitary 𝔸)`
   now exists, with convention and equivariance proved. To s927-unitary-manifold-bridge, only if
   wanted: a chartwise candidate interface beside the s931 answer (base `ℝ × ℝ`, total space the
   plane times the quaternion unit sphere); it does not answer s927's manifold/tangent
   question. Re-point versus freeze (D3) stays with Mischa. When the consumer mapping is used
   for D3, note that `horizontalLift_unique` is consumed directly only by
   `parallelTransport_const_loop` (transitively also by `holonomyGroup_one_mem`), and that
   `parallelTransport` uses only the existence half (META/s920-statement-repairs/consumers.json).
5. **`.sorry-db` refresh**: no sorry token was added or removed. The pre-commit sorry-db-guard
   WARNed that a fresh scan would change the catalogue (normalized sha256 6e7751d1 → 5b158b5a).
   The WARN is pre-existing drift: a scan of base `ef1273f89` without this module gives the
   same 6e7751d1 → 5b158b5a. The fresh scan has no BundleAtlasBridge entry. The difference is
   classifier-only fields on 40 existing records plus stats provenance. The 40 records are all
   8 open and all 32 permanent records. They include the two legacy Connection.lean targets,
   `horizontalLift_exists_unconditional` and `horizontalLift_unique`. Each loses
   `proof_form_kind`, `proof_evidence_status` and `proof_evidence_extra_axioms`. The stats
   change `done` 650 → 664 and four provenance keys: `done_proof_form_raw`,
   `done_evidence_status`, `done_scanner_raw` and `done_source`. No record is added or removed
   (866 both ways). The fresh scans of base and branch are identical apart from the `generated`
   timestamp, so the drift the WARN reports is the same with or without this branch. The guard
   only WARNs and does not block the commit. This branch adds nothing to `.sorry-db`, and the
   usual scan+classify at close-out applies. Evidence: `round2fix/sorrydb_branch_fresh.json` (my scan of this
   branch), the reviewer's `round2-review-honesty/sorrydb_base_fresh.json` (a `git archive`
   of base), and `round2fix/sorrydb_diff.py`.
6. **Squash message, if the commits are squashed**: the first commit's message
   (`9e2141295`, message lines 10-11) cites "Kobayashi-Nomizu I, Prop. II.3.1(b)". That
   proposition has no part (b). The squash message should read "Kobayashi-Nomizu I, §II.3,
   Prop. 3.1 and the remark on R_a that follows", as the source and this README do. The second
   commit's message (`ca1448960`, message lines 28-29) says s931 answered s927 "at the concrete
   E x S3 scope". That is false: s931's scope is base `ℝ × ℝ`
   (META/s931-manifold-integration/migration-review.md:7). The squash message should say
   "base ℝ × ℝ (plane times quaternion unit sphere)" instead of "E x S3 scope". History is
   not rewritten on this branch.
7. **Joint build with the sibling branch** `claude/claude-hl-atlas-2026-11-07`. When checked
   again on 2026-11-07 its head was `32e10cbe7` (earlier `fc6090417`; the step between them
   touches only NormedAtlasHolonomy.lean and that branch's META). It adds
   HorizontalLiftReplacement.lean and NormedAtlasHolonomy.lean. Both branches open namespace
   `PhysProof.UnitaryBundleLift`. The sibling's declarations sit in other sub-namespaces
   (`NormedTransportAtlas`, `AtlasLegacyShapeExample`, `UnitaryMatrixAtlas`,
   `QuaternionRectangleAtlas`, `FourDimHolonomyExample`, `BaseIntervalPath`,
   `OpenBaseConnection`). A comparison of declared short names at `32e10cbe7` found no overlap
   (`round2fix/sib_short.txt`, `round2fix/my_short.txt`). The integrator should use the live
   head and build the two together once both land.

## Evidence files

- `build-receipt.json`: base SHA, sha256 of the new and changed files, toolchain, the exact
  build command, exit code, tail of the build output, and `#print axioms` for all 38
  declarations. It records the latest (round-2) build; earlier rounds are listed below.
- `detectors.txt`: commands and results for conditional-form, axiom-discharge, exfalso and
  unused-hyp, on the full tree and on a control root with planted mutants (runs 1 to 4).
- Scratch, outside the repo, under
  `/home/mischa/projects/PhysProof-scratch/claude-loop-2026-11-07/runs/claude-hl-bundle-bridge-2026-11-07/`:
  - round 0 (commit `9e2141295`): `final-build.log`, `final-build.full.log`, `final-build.exit`,
    `check_axioms_bridge.lean`/`.out`, `detroot/` (control root), the `detect-*.json` and
    `ctl-detect-*.json` detector outputs, `cont_test.lean`;
  - fix round 1 (commit `ca1448960`): `build-fix1.log`, `check_axioms_bridge_fix1.out`, the
    `fix1-detect-*.json` detector outputs;
  - round-1 recheck (reviewer, no git writes): `review-build/r1_*`;
  - round 2: `round2/build-round2.log`, `round2/check_axioms_round2.lean`/`.out`, the
    `round2/r2-detect-*.json` detector outputs;
  - round-2 review (reviewer, no git writes): `round2-review-build/`, `round2-review-honesty/`;
  - round-2 fix (commit on top of `6b7e2556f`): `round2fix/build-round2fix.log`,
    `round2fix/check_axioms_round2fix.lean`/`.out`, the `round2fix/r2f-detect-*.json` detector
    outputs, `round2fix/orphans_branch.out` and `orphans_base.out`,
    `round2fix/glossary_gate_branch.out` and `glossary_counterfactual.out` (with
    `glossary_base_counterfactual.py`), `round2fix/sorrydb_branch_fresh.json` with
    `sorrydb_diff.py`, `round2fix/homog_overlap_control.lean`/`.out`, and
    `round2fix/sib_short.txt`/`my_short.txt`.

## Fix round 1 (new commit on top of `9e2141295`)

Blocking defect fixed: the `horizontalLift_unique_bundle` docstring claimed `horizontalLift_unique`
is consumed by `parallelTransport`. It is not: `parallelTransport` (Connection.lean:1672-1679) uses
only `(horizontalLift_exists_unconditional ...).choose`. The only direct consumer is
`parallelTransport_const_loop` (Connection.lean:1822), and `holonomyGroup_one_mem` consumes it
transitively. I checked this against `META/s920-statement-repairs/consumers.json`
(root `horizontalLift_unique`: direct `[parallelTransport_const_loop]`, transitive
`[holonomyGroup_one_mem, parallelTransport_const_loop]`). The docstring now says exactly that.

Non-blocking notes also applied (docstrings and guards only; no statement or proof changed):
- `commute_of_unstarred_left_law`: the law fails wherever `g_ij x` is non-central, as on the 4D
  witness; a central transition such as `1` can satisfy it even in a non-abelian group.
- Kobayashi–Nomizu citations now read "§II.3, Prop. 3.1 and the remark on `R_a` that follows";
  the module docstring no longer says Prop. 3.1 itself states equivariance.
- `BundleConnection` cites Nakahara §10.1.3 (the local compatibility condition) instead of §10.3.
- `starCoordEquiv`: "nothing reads it" replaced by "no result's truth depends on the branch's value".
- `assert_no_sorry BundleConnection` and `assert_pure_kernel BundleConnection` added.
- README: the s927 relation and the HorizontalLiftReplacement/NormedAtlasHolonomy note reworded.

Rebuilt through the wrapper (exit 0, 0 errors, 0 warnings in the new file); `#print axioms` for
all 38 declarations is byte-identical to the first round; the four detectors were rerun on the
full tree with the same totals and no finding in the new file. Receipts refreshed.

## Round 2 (2026-11-07, new commit on top of `ca1448960`)

Docstrings and evidence only. A comment-stripping comparison of the Lean source against
`ca1448960` shows the code is unchanged; no statement, proof or guard changed. The file grows
from 846 to 852 lines, and the declaration table above is renumbered and checked line by line.

Docstring precision fixes in `BundleAtlasBridge.lean`:
- Module docstring: the gauge law is written `A_j = (s A_i − ds) s*` with `s` the left-acting
  transition (`s = star g_ij` here), instead of an unexplained `g`. Potentials are
  `𝔸`-valued, not "matrix-valued". Nakahara is cited as §10.1.3, matching the
  `BundleConnection` docstring, instead of the range §10.1–10.3. The witness bullet says
  "exactly one horizontal lift from every start over `γ 0`". The `QuaternionBase` citation adds
  QuaternionBaseManifold.lean, where `Total E = E × QuaternionSphere` is defined.
- `BundleConnection`: the legacy-`ConnectionForm` remark now cites `form_apply_self` (the form
  returns the coordinates of every tangent vector `⟨q, c⟩` unchanged) as well as
  `horizontal_iff`.
- `IsHorizontalP.continuous`: "jumping lifts (discontinuous pointwise fibre choices)".
- `horizontalLift_existsUnique_bundle`: states the `[CompleteSpace 𝔸]` assumption in prose.
- `uU_continuous`: docstring added. `frameConnection`: the `ofFrames` potentials are restricted
  to `U i`.

README fixes:
- s931 scope corrected. s931 answers s927 for base `ℝ × ℝ` (plane times quaternion unit
  sphere), not for `E × S³`. This changes "Relation to the open target" and integrator
  request 4.
- "No conditional form" now names the typeclass assumptions, including `[CompleteSpace 𝔸]`.
- The continuity bullet is limited to discontinuous fibre-choice lifts.
- The build line says 0 warnings in the new file, rather than 0 warnings in the log.
- Evidence files are labelled by round, and the fix-round log `build-fix1.log` is listed.
- Integrator request 1 carries the recheck's root-import probe. Requests 6 (squash message)
  and 7 (joint build with the sibling branch) are new.

Rebuilt through the wrapper: exit 0, `Built PhysProof.Geometry.FiberBundle.BundleAtlasBridge`,
0 errors, and 0 warnings in the new file. `#print axioms` was rerun on the rebuilt olean: all 38
declarations give `[propext, Classical.choice, Quot.sound]`, byte-identical to fix round 1. The
four detectors were rerun on the full tree with the same totals and no finding in the new file
(`build-receipt.json`, `detectors.txt` run 4).


## Round 2 fix (2026-11-07, new commit on top of `6b7e2556f`)

The round-2 review found three blocking defects, all in this README's integrator requests. Each
was checked before it was corrected:
- Request 5 (`.sorry-db`) named the wrong cause for the sorry-db-guard WARN. I ran a fresh
  `sorry-scan.sh` of this branch into a scratch file. Its normalized hash is 5b158b5a, and it
  has no BundleAtlasBridge entry. It equals the reviewer's scan of base `ef1273f89` apart from
  the `generated` timestamp. The diff against `.sorry-db` touches only classifier fields on the
  40 open and permanent records and the `done` provenance in stats. The request now says this.
  The 40 records are 8 open and 32 permanent, not all permanent as the review's proposed
  wording had it.
- Request 1 (root import) now names the gate that the missing import turns red:
  `make orphan-check`, which exits 1 on this branch and 0 at base, so `make integrity` and
  `make audit` are red too.
- Request 2 (glossary) now names `make glossary-coverage`, its `new-module-review` finding, and
  the `module_inventory` entry that clears it. The gate gives 335 HARD findings with this
  module and 334 with the module taken out of the inventory. The branch adds only this module
  and META, so the second figure stands for base.

Non-blocking notes applied:
- Lean docstrings (2 edits, line count unchanged at 852, code unchanged). The module docstring
  now says "discontinuous pointwise fibre choices", matching `IsHorizontalP.continuous` and
  this README. `fourDim_unstarred_no_left_law` now says the `star` is "load-bearing against the
  un-starred mutant" instead of "necessary".
- Mutant control section: the in-tree control for dropping `−ds s*` is at the origin, which is
  outside the overlap. The overlap check is cited as a scratch control (recompiled, pure
  kernel), not as part of this branch.
- Request 3 gives the place in docs/STATEMENT-REPAIR-PROTOTYPES.md and the order (1 before 3).
- Request 6 also covers the "E x S3 scope" wording in `ca1448960`'s message.
- Request 7 cites the sibling's new head `32e10cbe7`. I compared short names again there and
  found no overlap.

Rebuilt through the wrapper: exit 0, `Built PhysProof.Geometry.FiberBundle.BundleAtlasBridge`,
0 errors and 0 warnings in the new file (its 14 log lines are the `#check` infos).
`#print axioms` was rerun on the rebuilt olean. All 38 declarations give
`[propext, Classical.choice, Quot.sound]`, and the output is byte-identical to round 2. The
four detectors were rerun on the full tree. Their outputs equal round 2's apart from
timestamps, and none names a new declaration (`detectors.txt` run 5).
