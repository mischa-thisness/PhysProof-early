# claude-hl-bundle-bridge-2026-11-07: bundle-to-atlas bridge with an equivariant unique horizontal lift

Worker: Claude (claude/claude-hl-bundle-bridge-2026-11-07), base `ef1273f8925a327a336a40fbf26621847334c5a2`.
Spec: `/home/mischa/projects/PhysProof-scratch/claude-loop-2026-11-07/specs/claude-hl-bundle-bridge-2026-11-07.md`.
I followed the REVISED unit. The source probes are `check_bundle_witness.lean` and
`check_bundle_atlas_bridge.lean` in `.../probes/horizontalLift_bundle_bridge/`.

## What landed

One new module, `PhysProof/Geometry/FiberBundle/BundleAtlasBridge.lean` (839 lines). It imports
only `NormedBaseAtlas`, `LocalTriviality` and `NormedBaseBundle`. It does not import or depend on
`HorizontalLiftReplacement` or `NormedAtlasHolonomy`.

Results:
- No `sorry`, no `axiom`, no edit to any existing file.
- 37 `assert_no_sorry` and 37 `assert_pure_kernel` guards in the file.
- `#print axioms` gives `[propext, Classical.choice, Quot.sound]` for all 38 new declarations
  (see `build-receipt.json`).
- The wrapper build of the module succeeded with 0 warnings and 0 errors.
- None of the four honesty detectors names a new declaration (`detectors.txt`).

## Declarations (file:line in `PhysProof/Geometry/FiberBundle/BundleAtlasBridge.lean`)

### Namespace `PhysProof.LocallyTrivialPrincipalBundle` (star coordinates)

| line | declaration | plain statement |
|---|---|---|
| 108 | `starTrans` | The bundle's own transition in star coordinates, `star (g_ij x)`. |
| 113 | `fibreSmul` | The left action restricted to a fibre `{p // π p = x}`. |
| 120 | `starChartEquiv` | On a patch, `z ↦ star (c_i z)` is a bijection from the fibre to `unitary 𝔸`. |
| 141 | `starCoordEquiv` | The same coordinate made total. Off the patch it uses a classically chosen covering chart, and that branch is never read. |
| 148 | `starCoordEquiv_of_mem` | On the patch, the total coordinate is the star chart coordinate. |
| 157 | `star_coord_smul` | `star c_i (h • p) = star c_i (p) * star h`: the left action becomes right multiplication. |
| 163 | `starChartEquiv_smul` | The same identity, on a fibre chart. |
| 171 | `starCoordEquiv_smul` | The same identity for the total coordinate, on both branches: the convention check that s927 asks for. |
| 186 | `commute_of_unstarred_left_law` | Mutant control, general form: if the UN-starred coordinate obeyed a left law `c_j = val * c_i` on a fibre, the transition would commute with every unitary. |

### Namespace `PhysProof.UnitaryBundleLift`

| line | declaration | plain statement |
|---|---|---|
| 228 | `BundleConnection` | Local potentials on each patch, plus real-analytic (order `ω`) star transitions, satisfying the inhomogeneous gauge law `A_j = (s A_i − ds) s*` against the bundle's OWN transitions. |
| 248 | `BundleConnection.toAtlas` | The bridge: a bundle connection is a `NormedTransportAtlas` on the fibres `{p // π p = x}`. |
| 273 | `BundleConnection.toAtlas_covers` | Every base path is covered, because the patches cover `E`. |
| 285 | `BundleConnection.IsHorizontalP` | P-valued horizontality: on every chart window inside `baseSet i`, the star chart coordinate of the lift solves `ġ = −A_i(γ)(γ′) g`. |
| 297 | `BundleConnection.isHorizontalP_iff` | `IsHorizontalP` is equivalent to atlas `IsHorizontal` of the fibre-valued section. |
| 329 | `BundleConnection.existsUnique_horizontalP` | On any `[a, b]` with `a ≤ b`, from any `p₀` over `γ a`, there is exactly one lift that covers `γ` and is horizontal. |
| 345 | `BundleConnection.horizontalP_unique` | Two horizontal lifts with the same start are equal on `[a, b]`. |
| 359 | `BundleConnection.IsHorizontalP.smul` | Right-equivariance of horizontality: if `l` is horizontal, so is `t ↦ h • l t`. |
| 384 | `BundleConnection.IsHorizontalP.continuous` | Every horizontal lift is a continuous map `Icc a b → P`. |
| 454 | `BundleConnection.horizontalLift_existsUnique_bundle` | The legacy-shaped corrected statement on `[0, 1]`: `∃! l, (∀ t, proj (l t) = γ.pos t) ∧ IsHorizontalP A γ l ∧ l 0 = p₀`. |
| 462 | `BundleConnection.horizontalLift_exists_bundle` | The existence half. |
| 472 | `BundleConnection.horizontalLift_unique_bundle` | The uniqueness half. |
| 483 | `BundleConnection.horizontalLift_smul_bundle` | Equivariance of the unique lift: the lift from `h • p₀` is `h • (the lift from p₀)` (Kobayashi–Nomizu I, Prop. II.3.1(b)). |

### Namespace `PhysProof.UnitaryBundleLift.BundleAtlasWitness` (non-vacuity witness)

| line | declaration | plain statement |
|---|---|---|
| 507 | `leftAct` (scoped instance) | The left action on `E × unitary 𝔸`. It is `scoped`, following the CrossChartWitness precedent, to avoid a `Prod.mulAction` diamond. |
| 518 | `trivB` | The product principal bundle `E × unitary 𝔸 → E`, with `division_continuous`. |
| 542, 545 | `uU`, `uU_continuous` | A frame as a continuous map into `unitary 𝔸`. |
| 549 | `frameChart` | The frame-twisted chart `(x, w) ↦ (x, w · u(x)⁻¹)`. |
| 571 | `frameLTB` | The locally trivial frame bundle over an open cover. |
| 583 | `starTrans_frame` | Its own star transition is `u_j · u_i*`, the frame change of `NormedTransportAtlas.ofFrames`. |
| 596 | `frameConnection` | The `ofFrames` potentials as a `BundleConnection` on `frameLTB`. |
| 618 | `domain_cover` | The two half-spaces of `FourDimAtlasExample` cover `ℝ⁴`. |
| 628 | `fourDimBundle` | `ℝ⁴ × SU(2)`, with the identity chart on `{x₀ < 3/4}` and the rotating chart `cos x₀ + sin x₀ i` on `{1/4 < x₀}`. |
| 635 | `fourDimConnection` | The four-coordinate quaternion form, gauged by the two frames. |
| 643 | `fourDim_lift_existsUnique` | Non-vacuity headline: on `t ↦ (t, t², t³, t⁴)` there is exactly one lift from every start over `γ 0`. |
| 653 | `fourDim_starTrans_eq` | The bundle's own transition equals `FourDimAtlasExample.cocycle.trans false true`. |
| 660 | `fourDim_starTrans_nonconstant` | That transition takes two different values on the overlap. |
| 672 | `fourDim_no_single_chart` | The path lies in neither chart alone. |
| 681 | `fourDim_unstarred_no_left_law` | Mutant control: the UN-starred coordinate admits no left-transition law on the 4D overlap. |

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
target, because the types differ (above). It supplies the interface that decisions
s920-horizontal-lift-restatement (D1) and s927-unitary-manifold-bridge (D2) ask about, with the
left-action/right-multiplication convention proved (`starCoordEquiv_smul`) and the lift's
equivariance proved (`horizontalLift_smul_bundle`).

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
4. **Decision records**: append followups (not edits) to s920-horizontal-lift-restatement and
   s927-unitary-manifold-bridge. They should say that the chartwise bundle interface now exists,
   with its convention and equivariance proved, so D2 can be answered against a compiled
   interface. Re-point versus freeze (D3) stays with Mischa.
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
