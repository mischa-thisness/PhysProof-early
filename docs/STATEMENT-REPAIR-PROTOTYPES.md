# Statement repair prototypes and migration inventory

> **Design & prototype ledger (Codex, session 920 continuation, 2026-10-07).** Records statement-repair prototypes (`PlanarPathLift.lean`, `LocalPicardChartLift.lean`, `ContinuumLimitOSWitness.lean`) and the consumer migration inventory alongside [`docs/STATEMENT-REPAIRS.md`](STATEMENT-REPAIRS.md). Kept under live path/name verification (`check-doc-freshness.py`).

Codex, session 920 continuation, 2026-10-07. The owner approved proceeding with
both next deliverables in `STATEMENT-REPAIRS.md`. These are replacement design
inputs, not public theorem migrations or closures of the three open statements.

## Horizontal lifts

### Initial bounded prototype (2026-10-07)

`PhysProof/Geometry/FiberBundle/PlanarPathLift.lean` uses the existing nonabelian
unitary solver instead of duplicating the older additive model.

- `BoundedC1Path` carries two coordinates, continuous velocities, actual
  `HasDerivAt` proofs, and a global bound on both velocity components.
- `PlanarConnection.along` is `vx • A₁(γ) + vy • A₂(γ)`. Boundedness,
  continuity and anti-Hermitian closure are proved from the inputs.
- `HorizontalAlong` requires `HasDerivWithinAt g (−A(γ)γ' * g)` at every
  point of `[0,T]`. `total_hasDerivWithinAt` proves the actual tangent of the
  total-space curve `t ↦ (γ(t),g(t))`; projection to γ is definitional.
- `exists_horizontalAlong` gives a lift from `1` for every `T > 0`, unitary
  everywhere on the interval. `horizontalAlong_unique` gives equality on
  that same interval for any two solutions agreeing initially. The bounded
  coefficient permits the existing global interval solver; local existence
  is not being promoted to global existence without an extension hypothesis.
- The inhabited example is the circle `(sin t, cos t)` on `[0,π]` in the
  quaternion unitary group. Its constant component fields are proved smooth;
  the existing `quatI_not_commute_quatJ` proves the components do not commute.
  Its pulled-back coefficient is `cos(t)i − sin(t)j`, not a selected zero
  velocity. The circle's endpoints differ. The derivative and horizontality
  come from the same path and solver.
- `not_horizontalAlong_of_ne` rejects any changed interior value in a competing
  lift from the same start. Differentiability plus ODE uniqueness is the reason
  the old jumping-path construction fails here.

All named result guards use `assert_pure_kernel`: no custom smoothness or ODE
axioms. The initial theorem hypotheses are **stronger and narrower than the desired
public principal-bundle theorem**: a single global planar trivialization,
bounded coefficients and velocity, initial value `1`, and the unitary group of a
complete real normed star algebra. Smoothness is proved for the concrete example,
not silently attributed to every `PlanarConnection`.

### Finite-interval extension (2026-10-08)

The owner approved the next bounded deliverable: arbitrary unitary initial values
and finite-interval bounds. The extension is additive in `PlanarPathLift.lean`.

- `C1PathOn T` requires actual within-interval derivatives of both coordinates,
  with continuous velocities on `[0,T]`. It imposes no conditions away from
  that interval and no global velocity bound.
- `ContinuousPlanarConnection` carries continuous anti-Hermitian component fields
  without a global field bound. `along_bounded` derives a bound for the actual
  pulled-back coefficient from continuity and compactness of `[0,T]`.
- `ContinuousPlanarConnection.exists_horizontalAlong_from` constructs a lift
  from **any** `a : unitary 𝔸` for `0 ≤ T`, including the singleton interval.
  The existing linear ODE existence theorem takes the derived interval bound;
  the conservation theorem keeps the solution unitary throughout the interval.
- `horizontalAlong_unique`, `total_hasDerivWithinAt`, and
  `not_horizontalAlong_of_ne` retain the same interval and actual derivative.
  Uniqueness is equality on `[0,T]`, not equality of unconstrained representatives
  outside it.
- `BoundedC1Path.onInterval` and `PlanarConnection.toContinuous` preserve the old
  horizontal equation definitionally. `PlanarConnection.exists_horizontalAlong_from`
  exposes arbitrary starts through the original bounded interface as well.
- The new example uses the parabola `(t²,t)`, fields `A₁(x,y)=xi`, `A₂(x,y)=yj`,
  and initial quaternion `i`. Both fields are genuinely smooth and are
  noncommuting at `(1,1)`. The coefficient is `2t³i+tj`. Lean proves that the
  first velocity component and first field have no global bound, so this is
  a strict expansion of the old input class. Inline examples cover horizons
  `1` and `0`, a nonidentity initial value, and the original circle from `j`.

The new headline results and controls have `assert_pure_kernel` guards. This
still uses one global planar trivialization in a complete real normed star
algebra. It does not supply a smooth principal connection or chart covariance.
The old public connection statements and their regression remain unchanged.

The next step after this finite-interval milestone was the smooth connection
form and change-of-frame law, developed below. Review the common
existence/uniqueness signature before replacing either legacy statement, then
migrate the transport/holonomy family together. Freeze the old types with their
counterexample when migration happens.

### Smooth forms and unitary frame changes (2026-10-08)

`SmoothPlanarConnection.lean` adds actual smooth component fields and the
continuous linear one-form
`ω_(x,g)(v,w) = star(g) * (A_x(v) * g + w)` in an ambient planar trivialization.
The unitary subtype is the fibre; tangent vectors are ambient vectors satisfying
the differentiated unitary constraint. The source proves, rather than assumes:

- Joint smoothness in the point and tangent vector, anti-Hermitian values on
  constrained tangent vectors, and the equivalence between the form's kernel
  and the solved horizontal ODE.
- Vertical reproduction and right equivariance. The vertical vector is obtained
  by differentiating `g * exp(t • ξ)`; this actual curve stays unitary for an
  anti-Hermitian generator. Right multiplication's actual Fréchet derivative
  is also checked.
- For a smooth unitary frame `u`, the transformed base form is
  `(u * A(v) - Du(v)) * star(u)`. Its anti-Hermitian property follows by
  differentiating `u * star(u) = 1`; its smoothness follows from the actual
  Fréchet derivative of the smooth frame.
- `form_gauge` evaluates the new form on the product-rule tangent and obtains
  the old form exactly. `horizontalAlong_gauge_iff` proves both directions of
  horizontality, using the inverse frame. Successive transformations compose
  in the noncommutative order of the fibre coordinates.
- `exists_compatible_lifts` constructs lifts independently in both frames from
  corresponding arbitrary unitary starts. Uniqueness then proves equality
  after changing coordinates on the whole finite interval.

The moving quaternion frame is `cos(x) + sin(x)i`. Its actual derivative at the
origin in the first coordinate is `i`. Transforming the nonconstant linear
connection gives first coefficient `-i` there, while conjugation without the
derivative term gives zero. This negative control detects omission of the
inhomogeneous term. An inline case uses the parabolic path and initial value `j`.
All headline results and the negative control have pure-kernel guards.

This establishes smooth connection-form laws and compatibility **within planar
trivializations with globally defined smooth unitary frame changes**. It does
not install a manifold/tangent-bundle structure on the unitary subtype, construct
an atlas on an arbitrary principal bundle, or glue path segments across chart
domains. Open-domain frames, a manifold-level bridge and compatible finite-cover
assembly remain the next geometric obligations. The legacy statements and their
regression remain unchanged; no public admission is closed by this prototype.

### Open-chart gluing (2026-10-09, session 927)

The approved continuation now supplies finite-cover assembly in the planar
atlas interface. `OpenPlanarTransport.lean` permits connection forms smooth only
on their open domains and paths with actual continuous derivatives on `[a,b]`.
Compactness supplies each coefficient bound; the existing linear ODE solver
constructs unitary lifts from arbitrary starts, including singleton windows.
`OpenFrameChange.lean` requires the genuine derivative gauge law only on overlaps.
Its product-rule proof compares independently solved local transports.

`FiniteTransport.lean` proves an elementary dependent-fibre assembly theorem:
local agreement on the same window, restriction, the split law and singleton
identity imply agreement for **any two finite chronological itineraries**.
The recursion cuts the longer first window and decreases the sum of itinerary
lengths. Repeated times are permitted. The analytic atlas discharges these
local laws rather than assuming agreement of global transports.

`ChartedPathTransport.lean` uses Mathlib's open-cover subdivision theorem to
construct an itinerary from a cover of the actual path. No global chart or
externally supplied subdivision is required. `GluedHorizontalLift.lean` then
constructs the whole curve in its varying fibres: in every chart-contained
closed window its coordinates agree with an actual ODE solution, including
windows crossing the chosen seams. `existsUnique_horizontal` proves existence
and uniqueness from every starting fibre point.

`PlanarAtlasExamples.lean` inhabits the interface with the nonconstant quaternion
connection and a moving frame. Two overlapping half-planes cover the parabola
`(t²,t)`, but neither contains the entire path; switching at `1/3` or `2/3`
gives equal transport. Negative controls detect reversed quaternion multiplication
and omission of the frame derivative at a point inside the overlap. Headline
results, constructions and controls carry `assert_pure_kernel` guards.

Remaining scope: the base is the plane, fibre coordinates are unitary values in
a complete real normed star algebra, and local representatives are total functions
with laws only on their domains. This does not yet install a manifold structure
on the unitary subtype or a total-space bundle, generalize base charts to arbitrary
manifolds, prove reparameterization/reversal laws, or migrate the legacy public
connection/holonomy types. The old admissions and regression remain intact.

### Local reversal and reversible itineraries (2026-10-09, session 928)

The continuation proves the actual time-reflected derivative, reversal of a
horizontal ODE solution, and both inverse laws for chart-contained transport.
`OpenPlanarConnection.transportEquiv` exposes the inverse as reverse-path
transport. `Piece.equiv` translates this equivalence into the actual endpoint
fibres; every finite itinerary is bijective, including the existing two-chart
quaternion example. The new results have pure-kernel dependency guards, a full
8,936-job local build, and successful scoped replay of the three changed modules.
Whole-project startup replay timed out at 900 seconds and remains unverified.

This advances the reversal item in the session-927 scope above. A theorem
explicitly identifying a whole reversed atlas path with the inverse itinerary,
general reparameterization, and the manifold bridge remain open. No legacy
statement migrated. See [the attributed journal](../JOURNAL/session-928-horizontal-lift-reversal.md)
and [local validation scope](../META/s928-horizontal-lift-reversal/validation.json).

### Global reversal followup — 2026-10-09

`GluedHorizontalLift.lean` now reverses the entire fibre-valued lift, rather
than only proving local inverse maps. Reflecting every chart window and using
the actual derivative chain rule proves `IsHorizontal.reverse`; uniqueness
then identifies any independently assembled return itinerary with this
reversed lift. The endpoint identities explicitly retain the varying fibre
types. The checked quaternion open cover supplies a return itinerary whose
evaluation undoes the outward map for every initial unitary value.

The source and three-module scoped replay passed alongside an 8,936-job full
cached worktree build. The [dated construction account](../JOURNAL/global-horizontal-lift-reversal-2026-10-09.md)
and [receipt](../META/global-horizontal-lift-reversal-2026-10-09/validation.json)
identify the exact scope. General reparameterization, the manifold bridge and
the separately reviewed legacy migration remain open.

### Monotone clock changes — 2026-10-09

`PathReparameterization.lean` constructs a path using a clock's actual
continuous derivative and proves the chartwise lift follows that clock.
Monotonicity and the intermediate value theorem supply an old chart window
for each new one, so zero clock speed causes no inverse-derivative problem.
Endpoint-preserving clocks give the same transport for arbitrary independently
chosen itineraries, with dependent fibre equality recorded explicitly.

The inhabited quaternion example uses `(t³+1)/2` on `[-1,1]`, whose speed is
zero at the interior point zero. It checks endpoint invariance and rejects the
velocity obtained by omitting the clock-speed factor. A full cached build passed
8,937 jobs; fresh scoped replay passed for both changed modules. See the
[construction account](../JOURNAL/planar-clock-change-2026-10-09.md) and
[source-bound receipt](../META/planar-clock-change-2026-10-09/validation.json).
This advances monotone reparameterization within the planar atlas. The general
manifold interface and separately reviewed legacy migration remain open.

### Backtracking clocks — 2026-10-09

The same-day extension removes monotonicity through new theorems, leaving the
earlier API intact. Every continuous clock image on a compact chart window is
the interval between attained extrema. This lets `IsHorizontal.reparam_of_clock`
pull back the old derivative equation even when the clock changes direction.
`itinerary_clock` preserves endpoint transport for any endpoint-preserving
differentiable clock in the old time interval.

The checked clock `t(4t−3)²` traverses `[0,1]` outward, backward, then outward
again. Its failure of monotonicity and negative midpoint speed are explicit
pure-kernel controls. The complete lift and endpoint result retain actual
dependent fibres; the quaternion example has a freshly constructed itinerary.
The [followup receipt](../META/planar-clock-change-2026-10-09/backtracking/validation.json)
records the 8,937-job full cached build and fresh two-module scoped replay.
This identifies retracings of one path, not transport along different paths.
The smooth manifold interface and reviewed legacy migration remain open.

### Quaternion sphere tangent model — 2026-10-09

`QuaternionSphere.lean` identifies unitary quaternions with their unit sphere,
equips the latter with Mathlib's analytic manifold charts and a noncommutative
Lie-group structure, and proves that the inclusion differential has exactly the
ambient differentiated-unitarity constraint as its range. Its injectivity gives
a unique genuine tangent representative of each horizontal ambient velocity.
The restricted connection form is anti-Hermitian and recovers skew generators
on genuine vertical tangents with ambient value `g * ξ`.

The [construction account](../JOURNAL/quaternion-sphere-bridge-2026-10-09.md)
and [source-bound receipt](../META/quaternion-sphere-bridge-2026-10-09/validation.json)
record a full cached build and fresh one-module replay. This is an inhabited
nonabelian tangent model. Smoothness on the total tangent bundle, manifold
differentials for chart changes/right actions, and the assembled lift's manifold
derivative remain open. The legacy migration is still a separate reviewed change.

### Sphere right-action followup — 2026-10-09

`QuaternionSphereAction.lean` proves that the actual manifold derivative of
right multiplication becomes right multiplication of ambient tangent vectors
under the sphere inclusion differential. This establishes the connection form's
right equivariance on genuine manifold tangents. Its full cached build and
two-module replay are recorded in the
[followup receipt](../META/quaternion-sphere-bridge-2026-10-09/right-action/validation.json).
Moving left-frame derivatives, total tangent-bundle smoothness, and the assembled
lift's manifold derivative remain separate obligations.

### Geometry consumer inventory

The reproducible elaborated-type/body census is
`META/s920-statement-repairs/ConsumerInventory.lean`, with its JSON output beside
it. It resolves each root, traverses all PhysProof declarations imported by the
root module, and includes opaque bodies and generated declarations. It is a
migration inventory, not a claim that a dependent theorem is genuine.

| Legacy root | Direct consumers | Additional transitive consumers |
| --- | --- | --- |
| `horizontalLift_exists_unconditional` | `parallelTransport`, `parallelTransport_fiber`, `parallelTransport_const_loop` | `parallelTransport_same_fiber`, `holonomy`, `holonomy._proof_1`, `holonomy_spec`, `holonomyGroup`, `holonomyGroup_one_mem` |
| `horizontalLift_unique` | `parallelTransport_const_loop` | `holonomyGroup_one_mem` |

These are all in `Connection.lean`. Migration must replace the path and
connection types in the whole transport/holonomy family together. In particular,
`parallelTransport_const_loop` and `holonomyGroup_one_mem` currently reach both
open statements. The new prototype does not repair that dependency by name reuse.

## Schwartz test functions

`PhysProof/Physics/QFT/Axioms/SchwartzTestFunctions.lean` proposes:

```lean
Configuration n := EuclideanSpace ℝ (Fin (4 * n))
Test n := SchwartzMap (Configuration n) ℝ
Functional n := Test n →L[ℝ] ℝ
```

Real scalars match the current interface. `translate a` is the continuous linear
map `f(x) ↦ f(x−a)`; its inverse is translation by `−a`. A continuous linear
coordinate equivalence has a continuous pullback on the same space. Translations
here allow every configuration displacement, so simultaneous spacetime
translation is a special case.

Lebesgue integration is a continuous translation-invariant functional. The actual
normalized smooth compactly supported `unitBump` has integral `1`, including at
orders 1 and 2. Thus `integral_ne_zero` is a nontriviality witness.
`unitBump_not_coboundary` proves it is never `f − translate a f` for a Schwartz
`f`. The pointwise theorem `antiderivative_not_schwartz` shows any all-functions
antiderivative for that witness cannot be represented by a Schwartz function.
Every result has a pure-kernel guard. The old collapse proof remains intact.

The proposed zero-order contract is `∀ f : Test 0, S 0 f = f 0`, evaluation on
the unique configuration. This does not smuggle a constant Schwartz function
into a positive-dimensional space. `Normalized` states that contract; no full
normalized OS family is claimed by the integration example.

### Prototype extensions s960–967 (2026-10-17; wording corrected 2026-10-19)

Sections 8–11 of `SchwartzTestFunctions.lean` (sessions 963–967, following the
block-translation, time-reflection, permutation and spatial-parity helpers of
sessions 960–962) specify, for a single fixed order `n` and a single real bilinear
form `B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ`, a reflection-twisted pairing on the
positive-time subspace `positiveTimeSubmodule n`, the single-order bilinear
positivity predicate `IsOSReflectionPositive B`, its null-submodule quotient
`OSPreHilbert B hB` with inner product, spatial-parity (`osSpaceReflect`) and
permutation (`osPermute`) quotient lifts, and a forward Euclidean time-translation
semigroup `osTimeTranslate B hB htrans t ht` satisfying three-point and multi-step
log-convexity. Companion module
`PhysProof/Physics/QFT/Axioms/SchwartzPositiveControls.lean` (2026-10-17) proves
that the factorized witness `reflectedProductForm L` in `SchwartzTestFunctions.lean`
has quotient dimension at most `1` for every `L`
(`rank_osPreHilbert_reflectedProductForm_le_one`) and identity time evolution
wherever `osTimeTranslate` is defined on it, that is, when `L` is invariant under
all block (spacetime) translations (`isBlockTranslateInvariant_reflectedProductForm_iff`,
`osTimeTranslate_reflectedProductForm_eq_id`), constructs a positive-time
`shiftedBump` certifying nontriviality of `OSPreHilbert (reflectedProductForm (integral n))`
at every order `n`, refutes exponential decay for `reflectedProductForm (integral n)`
at every `n` (`reflectedProductForm_integral_not_exponential_decay`), and builds
a rank-one time-kernel form `timeKernelForm` on `Test 1` with `T(t) = e^{-t} • id`
(a toy control, not a mass-gap model).

The per-order bilinear `IsOSReflectionPositive` adopted at s963 has **not** been
reviewed against "Remaining OS specification" item 3 below (the reflected
tensor-product quadratic form across orders, paired via a Schwinger functional),
and no acceptance item of decision `s920-ostheory-test-function-restatement`
changed.

### Remaining OS specification

The domain defect is repaired in the prototype, not the full physics interface.
Before migration, resolve the following together:

1. Real scalar fields can retain the present real-linear convention. Charged or
   complex fields require complex test functions and an antilinear involution;
   do not replace complex reflection positivity by a real bilinear form silently.
2. For `n` points, the Euclidean action must use the same spacetime rotation and
   translation in every block. Time reflection negates coordinate `4k` in each
   block and preserves the other three. Prove this map and permutations preserve
   the Schwartz space; a generic linear pullback is infrastructure, not those
   covariance axioms.
3. Reflection positivity needs the positive-time Schwartz subspace and the
   reflected tensor-product quadratic form, including conjugation if complex.
   Clustering must quantify over separated test functions in this domain.
4. A mass-gap condition must involve a nonzero connected two-point function with
   a stated decay bound or the reconstructed Hamiltonian spectrum. Integration
   alone is not a clustered OS theory, an interacting QFT, or a gapped example.
   Supply an inhabited full OS model and both satisfying and failing mass-gap
   controls before migrating reconstruction.

### QFT consumer inventory

The JSON census enumerates exact direct and transitive declaration names,
including generated structure fields/recursors. It supplements the source audit:

| Source family | Joint migration obligations |
| --- | --- |
| `Axioms/OsterwalderSchrader.lean` | `SchwingerFunction`, `OSTheory`, all-functions covariance/reflection/symmetry/clustering, trivial witness and both mass-gap predicates |
| `Axioms/Reconstruction.lean` | `toReflectionPositive`, Hilbert space and time semigroup, Hamiltonian, OS/Wightman conversion, two-point tie, `os_reconstruction_with_mass_gap_and_nontriviality_axiom`; the current input does not construct the intended nontrivial theory |
| `Constructive/ThermodynamicLimit.lean` | `FiniteVolumeSchwingerFamily`, limit functionals, OS preservation, `InfiniteVolumeLimitData`, `LimitKernelWeakStarProperty`, representation/decay and limit-construction assumptions |
| `Constructive/WickRotation.lean` | `WickRotation`, `WickTwoPointCompatible` and its placeholder; match Schwartz test domains on both sides |
| `Targets/MassGapFromOS.lean` | `ymSchwingerFunction`, `ymOSTheory`, covariance/positivity/clustering/decay claims and OS reconstruction wrappers |
| `Targets/MassGapFromLattice.lean` | The unconditional lattice-to-Wightman bridges consuming an OS witness; preserve which inputs actually produce a correlation and gap |
| `Targets/YangMillsMassGap.lean` | Transitive target claims such as `yang_mills_3d_mass_gap_unconditional`; do not count a renamed witness as a construction |
| `Analysis/FunctionalIntegral/ReflectionPositivity.lean` | Audit the receiving positive-function/form interface when replacing `toReflectionPositive`; source references alone are not proof dependencies |
| `Axioms/OSTheoryCollapse.lean` | Preserve the regression over frozen legacy definitions at migration; do not attempt to make a noncollapsing replacement satisfy it |

The initial root-environment census scanned 34,247 declarations: existence has
3 direct / 9 transitive consumers, uniqueness 1 / 2, `OSTheory` 143 / 154, and
`SchwingerFunction` 37 / 203. These are dated observations including generated
names, not theorem counts or size floors. Re-run the census after a migration.

## Verification boundary

The initial combined full build passed 8,872 jobs, including both legacy
regressions and new pure-kernel guards. Exact source receipts and subsequent
integration/replay results belong in the session journal and META receipt.
No old sorry was removed and no new axiom or sorry was introduced. Compiler
success and pure-kernel dependency guards are distinct from a fresh environment
replay. The capsule fix's browser fixture and normal dashboard smoke pass;
the original continuity geometry suite exposed a pre-existing 106px toolbar
height at 1440px in the starting checkout.

### Quaternion moving-frame and total-smoothness followup — 2026-10-09

The isolated `QuaternionSphereFrame.lean` and `QuaternionSphereSmooth.lean`
continuation proves moving left-frame covariance using the actual product
manifold differential, including its base derivative term, and smoothness of
the connection evaluation on the genuine total tangent bundle. The rotating
frame's nonzero derivative is a concrete control. The full cached build passed
8,941 jobs and all six linters; fresh two-module replay passed. See the
[technical account](../JOURNAL/quaternion-sphere-smoothness-2026-10-09.md) and
[source-bound receipt](../META/quaternion-sphere-bridge-2026-10-09/smoothness/validation.json).
Main integration, the assembled interval curve's manifold derivative and the
separately reviewed legacy migration remain pending at this checkpoint.

### Actual interval manifold lifts followup — 2026-10-09

`QuaternionSphereCurve.lean` proves existence from every initial sphere point
and uniqueness on a nondegenerate compact interval using the actual manifold
derivative and the smooth connection form's kernel. Its stereographic-chart
lemma requires only within-set differentiability; no exterior smooth extension
is assumed. The reverse implication derives the ODE from manifold horizontality.
A singleton counterexample records why the derivative identification needs
`a < b`. See the [technical account](../JOURNAL/quaternion-sphere-curve-2026-10-09.md)
and [validation receipt](../META/quaternion-sphere-bridge-2026-10-09/curve/validation.json).
The full cached worktree build and fresh one-module replay pass. Main integration,
the identification with atlas assembly and legacy migration remain pending at
this checkpoint.

### Atlas-assembled manifold lift followup — 2026-10-09

`QuaternionAtlasLift.lean` now identifies the existing `gluedLift` with a
genuine manifold horizontal curve for every smooth-frame atlas of the concrete
quaternion product bundle. The result includes seams and endpoints on a
nondegenerate interval, and the two-chart parabola instantiates it. See the
[technical account](../JOURNAL/quaternion-atlas-manifold-lift-2026-10-09.md) and
[source-bound receipt](../META/quaternion-sphere-bridge-2026-10-09/atlas/validation.json).
The full 8,943-job cached worktree build, six linters and fresh one-module replay
pass. Main integration is pending. This advances the assembled-curve gap in the
earlier checkpoints without changing legacy statements or claiming arbitrary
principal-bundle existence.

### Smooth total-bundle geometry (2026-10-09, session 931)

`QuaternionBundleGeometry.lean` constructs frame diffeomorphisms over the plane,
their genuine total tangent maps, a smooth right action that is free and
transitive on each fibre, and a smooth division map. The connection transforms
under the actual frame and right-action tangent maps. Left frames commute with
the right action without reversing quaternion multiplication. Nine pure-kernel
guards and a rotating-frame example pass.

The full isolated build passes 8,944 jobs and six linters; fresh one-module
replay succeeds. See `JOURNAL/quaternion-bundle-geometry-2026-10-09.md` and its
receipt. These facts concern the concrete quaternion product bundle, not a
new general principal-bundle structure or a legacy signature migration.

### Real normed base transport (2026-10-09)

`NormedBaseTransport.lean` constructs unitary interval ODE transport for a
smooth anti-Hermitian continuous-linear one-form on an open subset of any
real normed space. Existence, uniqueness and the total coordinate derivative
are proved. The original planar connection embeds definitionally; a
four-dimensional quaternion example uses every coordinate and contains
noncommuting coefficients. Eleven pure-kernel guards, the full 8,945-job
worktree build, six linters and fresh one-module replay pass. See the
[technical account](../JOURNAL/normed-base-transport-2026-10-09.md) and
[source-bound receipt](../META/normed-base-transport-2026-10-09/validation.json).
Main integration, the corresponding actual quaternion-sphere manifold
bridge over a general base, and legacy migration remain pending.

### Actual manifold lifts over the normed base (2026-10-09)

`QuaternionBaseManifold.lean` gives the locally smooth total tangent form
on `E × S³`, its unique horizontal tangent, and the equivalence of actual
manifold horizontality with the coordinate ODE. It constructs lifts from
every initial sphere point on nondegenerate compact intervals, including
endpoint derivatives, and proves interval uniqueness. A proper open half-space
contains the active four-coordinate noncommutative example; changed interior
values are rejected. Fourteen pure-kernel guards, the full 8,946-job cached
worktree build and fresh one-module replay pass. See the
[technical account](../JOURNAL/quaternion-base-manifold-2026-10-09.md) and
[source-bound receipt](../META/normed-base-transport-2026-10-09/manifold/validation.json).
General-base moving frames, arbitrary manifold atlases, main integration and
legacy migration remain pending at this checkpoint.

### Moving normed-base frames (2026-10-09)

`NormedBaseFrame.lean` constructs smooth gauge-transformed open-domain forms
using the actual frame derivative. For quaternion fibres, the frame is a
genuine total-space diffeomorphism, its tangent map satisfies covariance, and
actual manifold horizontal curves are preserved. A moving four-dimensional
frame contributes the proved nonzero quaternion tangent `i`. Thirteen
pure-kernel guards, a full 8,947-job worktree build, six linters and fresh
one-module replay pass. See the
[technical account](../JOURNAL/normed-base-frame-2026-10-09.md) and
[source-bound receipt](../META/normed-base-transport-2026-10-09/frame/validation.json).
Main integration, arbitrary manifold atlas construction and legacy migration
remain pending at this checkpoint.

### Normed-base connection and action laws (2026-10-09)

`NormedBaseGeometry.lean` proves frame composition/inversion and two-way
horizontality covariance, together with the quaternion product manifold's
smooth right action, actual tangent equivariance, fibre torsor property,
smooth division and unique vertical generator reproduction. Fifteen
pure-kernel guards, a full 8,948-job worktree build, six linters and fresh
one-module replay pass. See the
[technical account](../JOURNAL/normed-base-geometry-2026-10-09.md) and
[source-bound receipt](../META/normed-base-transport-2026-10-09/geometry/validation.json).
Main integration, general manifold atlas assembly and legacy migration remain
pending; no legacy admission is closed.

### Actual base pullback and regularity clarification (2026-10-09)

`NormedBasePullback.lean` constructs connection pullback via the actual base
derivative, chain-rule path velocity, and genuine product-manifold tangent map.
Its identity/composition and horizontal-equivalence laws are checked, including
a four-coordinate shear with a nonzero off-diagonal coefficient contribution.
Eleven pure-kernel guards, a full 8,949-job worktree build, six linters and fresh
one-module replay pass. See the
[technical account](../JOURNAL/normed-base-pullback-2026-10-09.md) and
[source-bound receipt](../META/normed-base-transport-2026-10-09/pullback/validation.json).

Regularity clarification for the preceding prototypes: the pinned Mathlib's
`⊤ : WithTop ℕ∞` denotes analytic order `ω`, whereas `∞` denotes smooth order.
The connection/frame/base-map inputs currently use the stronger analytic
condition. Smoothness of their total tangent forms follows from it; no result
for all merely smooth inputs is claimed. Main integration, arbitrary manifold
atlases and legacy migration remain pending at this checkpoint.
