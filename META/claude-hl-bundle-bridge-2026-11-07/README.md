# claude-hl-bundle-bridge-2026-11-07: bundle-to-atlas bridge with an equivariant unique horizontal lift

Worker: Claude (claude/claude-hl-bundle-bridge-2026-11-07), base `ef1273f8925a327a336a40fbf26621847334c5a2`.
Spec: `/home/mischa/projects/PhysProof-scratch/claude-loop-2026-11-07/specs/claude-hl-bundle-bridge-2026-11-07.md`.
I followed the REVISED unit. The source probes are `check_bundle_witness.lean` and
`check_bundle_atlas_bridge.lean` in `.../probes/horizontalLift_bundle_bridge/`.

## What landed

One new module, `PhysProof/Geometry/FiberBundle/BundleAtlasBridge.lean` (846 lines). It imports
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
- The wrapper build of the module succeeded with 0 warnings and 0 errors.
- None of the four honesty detectors names a new declaration (`detectors.txt`).

## Declarations (file:line in `PhysProof/Geometry/FiberBundle/BundleAtlasBridge.lean`)

### Namespace `PhysProof.LocallyTrivialPrincipalBundle` (star coordinates)

| line | declaration | plain statement |
|---|---|---|
| 109 | `starTrans` | The bundle's own transition in star coordinates, `star (g_ij x)`. |
| 114 | `fibreSmul` | The left action restricted to a fibre `{p // π p = x}`. |
| 121 | `starChartEquiv` | On a patch, `z ↦ star (c_i z)` is a bijection from the fibre to `unitary 𝔸`. |
| 143 | `starCoordEquiv` | The same coordinate made total. Off the patch it uses a classically chosen covering chart. `starCoordEquiv_smul` proves the action law on that branch too, but no result's truth depends on the branch's value. |
| 150 | `starCoordEquiv_of_mem` | On the patch, the total coordinate is the star chart coordinate. |
| 159 | `star_coord_smul` | `star c_i (h • p) = star c_i (p) * star h`: the left action becomes right multiplication. |
| 165 | `starChartEquiv_smul` | The same identity, on a fibre chart. |
| 173 | `starCoordEquiv_smul` | The same identity for the total coordinate, on both branches: the convention check that s927 asks for. |
| 189 | `commute_of_unstarred_left_law` | Mutant control, general form: if the UN-starred coordinate obeyed a left law `c_j = val * c_i` on a fibre, the transition would commute with every unitary. |

### Namespace `PhysProof.UnitaryBundleLift`

| line | declaration | plain statement |
|---|---|---|
| 232 | `BundleConnection` | Local potentials on each patch, plus real-analytic (order `ω`) star transitions, satisfying the inhomogeneous gauge law `A_j = (s A_i − ds) s*` against the bundle's OWN transitions. |
| 252 | `BundleConnection.toAtlas` | The bridge: a bundle connection is a `NormedTransportAtlas` on the fibres `{p // π p = x}`. |
| 277 | `BundleConnection.toAtlas_covers` | Every base path is covered, because the patches cover `E`. |
| 289 | `BundleConnection.IsHorizontalP` | P-valued horizontality: on every chart window inside `baseSet i`, the star chart coordinate of the lift solves `ġ = −A_i(γ)(γ′) g`. |
| 301 | `BundleConnection.isHorizontalP_iff` | `IsHorizontalP` is equivalent to atlas `IsHorizontal` of the fibre-valued section. |
| 333 | `BundleConnection.existsUnique_horizontalP` | On any `[a, b]` with `a ≤ b`, from any `p₀` over `γ a`, there is exactly one lift that covers `γ` and is horizontal. |
| 349 | `BundleConnection.horizontalP_unique` | Two horizontal lifts with the same start are equal on `[a, b]`. |
| 363 | `BundleConnection.IsHorizontalP.smul` | Right-equivariance of horizontality: if `l` is horizontal, so is `t ↦ h • l t`. |
| 388 | `BundleConnection.IsHorizontalP.continuous` | Every horizontal lift is a continuous map `Icc a b → P`. |
| 458 | `BundleConnection.horizontalLift_existsUnique_bundle` | The legacy-shaped corrected statement on `[0, 1]`: `∃! l, (∀ t, proj (l t) = γ.pos t) ∧ IsHorizontalP A γ l ∧ l 0 = p₀`. |
| 466 | `BundleConnection.horizontalLift_exists_bundle` | The existence half. |
| 477 | `BundleConnection.horizontalLift_unique_bundle` | The uniqueness half: the counterpart of `horizontalLift_unique`, which is consumed directly only by `parallelTransport_const_loop` (and transitively by `holonomyGroup_one_mem`); `parallelTransport` uses only the existence half. |
| 488 | `BundleConnection.horizontalLift_smul_bundle` | Equivariance of the unique lift: the lift from `h • p₀` is `h • (the lift from p₀)` (Kobayashi–Nomizu I, §II.3, Prop. 3.1 and the remark on `R_a` that follows). |

### Namespace `PhysProof.UnitaryBundleLift.BundleAtlasWitness` (non-vacuity witness)

| line | declaration | plain statement |
|---|---|---|
| 512 | `leftAct` (scoped instance) | The left action on `E × unitary 𝔸`. It is `scoped`, following the CrossChartWitness precedent, to avoid a `Prod.mulAction` diamond. |
| 523 | `trivB` | The product principal bundle `E × unitary 𝔸 → E`, with `division_continuous`. |
| 547, 550 | `uU`, `uU_continuous` | A frame as a continuous map into `unitary 𝔸`. |
| 554 | `frameChart` | The frame-twisted chart `(x, w) ↦ (x, w · u(x)⁻¹)`. |
| 576 | `frameLTB` | The locally trivial frame bundle over an open cover. |
| 588 | `starTrans_frame` | Its own star transition is `u_j · u_i*`, the frame change of `NormedTransportAtlas.ofFrames`. |
| 601 | `frameConnection` | The `ofFrames` potentials as a `BundleConnection` on `frameLTB`. |
| 623 | `domain_cover` | The two half-spaces of `FourDimAtlasExample` cover `ℝ⁴`. |
| 633 | `fourDimBundle` | `ℝ⁴ × SU(2)`, with the identity chart on `{x₀ < 3/4}` and the rotating chart `cos x₀ + sin x₀ i` on `{1/4 < x₀}`. |
| 640 | `fourDimConnection` | The four-coordinate quaternion form, gauged by the two frames. |
| 648 | `fourDim_lift_existsUnique` | Non-vacuity headline: on `t ↦ (t, t², t³, t⁴)` there is exactly one lift from every start over `γ 0`. |
| 658 | `fourDim_starTrans_eq` | The bundle's own transition equals `FourDimAtlasExample.cocycle.trans false true`. |
| 665 | `fourDim_starTrans_nonconstant` | That transition takes two different values on the overlap. |
| 677 | `fourDim_no_single_chart` | The path lies in neither chart alone. |
| 686 | `fourDim_unstarred_no_left_law` | Mutant control: the UN-starred coordinate admits no left-transition law on the 4D overlap. |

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
- `IsHorizontalP.continuous` shows that horizontal lifts are continuous. The pointwise
  fibre-choice lifts that satisfy the legacy schema are therefore not horizontal here.
- No conditional form: the only hypotheses of the headline are the structure `BundleConnection`,
  a `BaseIntervalPath` and the start condition. There is no "if a lift exists" premise. The
  witness inhabits `BundleConnection` concretely.

## Mutant control (must fail, and does)

`fourDim_unstarred_no_left_law` (via `commute_of_unstarred_left_law`) treats the star in the
bridge as the mutation point. Suppose the plain chart coordinate `c_i` were used as
`NormedTransportAtlas.coord`. `coord_change` would then need a left law `c_true = val · c_false`.
On the 4D overlap at `x = (1/2, 1/2, 1/2, 1/2)` that forces the transition `cos(1/2) − sin(1/2) i`
to commute with `j`, which is false: the `imK` component gives `sin(1/2) = −sin(1/2)`. The star
convention is therefore load-bearing. The probe's other natural mutant, dropping the inhomogeneous
`−ds s*` term, is already covered in-tree by `FourDimAtlasExample.conjugation_alone_wrong_4d`,
and the bridge's `law` field is that same law.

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
s931-codex-concrete-manifold-bridge-answer already marks s927 answered at the concrete `E × S³`
scope. What this module adds on that side is the left-action/right-multiplication convention
(`starCoordEquiv_smul`) and the lift's equivariance (`horizontalLift_smul_bundle`), both proved,
for an arbitrary locally trivial `unitary 𝔸`-bundle over a real normed base.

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
   It imports no unreleased module, and no module imports it.
2. **New-module review / glossary entries** for: `BundleConnection` (Čech-form unitary bundle
   connection, analytic data), `BundleConnection.toAtlas` (bundle-to-atlas bridge, star
   convention), `horizontalLift_existsUnique_bundle` (corrected legacy-shaped `∃!` lift, which
   does NOT discharge the legacy sorry), `horizontalLift_smul_bundle` (equivariance), and
   `fourDimBundle` (4D SU(2) two-chart witness).
3. **docs/STATEMENT-REPAIR-PROTOTYPES.md**: proposed new subsection under "Horizontal lifts":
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
   wanted: a chartwise candidate interface beside the s931 answer at `E × S³` scope; it does not
   answer s927's manifold/tangent question. Re-point versus freeze (D3) stays with Mischa. When
   the consumer mapping is used for D3, note that `horizontalLift_unique` is consumed directly
   only by `parallelTransport_const_loop` (META/s920-statement-repairs/consumers.json).
5. **`.sorry-db` refresh**: no sorry token was added or removed. The pre-commit sorry-db-guard
   WARNed that a fresh scan would change the catalogue (normalized sha256 6e7751d1 → 5b158b5a).
   This is the new module's declarations entering the scan, not a new open item. `.sorry-db` is
   outside my claimed paths, so the integrator's scan+classify at close-out should refresh it.

## Evidence files

- `build-receipt.json`: base SHA, sha256 of the new file, toolchain, the exact build command,
  exit code, tail of the build output, and `#print axioms` for all 38 declarations.
- `detectors.txt`: commands and results for conditional-form, axiom-discharge, exfalso and
  unused-hyp, on the full tree and on a control root with planted mutants.
- Scratch, outside the repo: `/home/mischa/projects/PhysProof-scratch/claude-loop-2026-11-07/runs/claude-hl-bundle-bridge-2026-11-07/`
  holds `check_axioms_bridge.lean`/`.out`, `final-build.log`, `final-build.full.log`,
  `detroot/`, the detector JSONs and `cont_test.lean`.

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
