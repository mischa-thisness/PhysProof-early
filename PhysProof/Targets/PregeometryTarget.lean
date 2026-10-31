/- @dashboard
id: pregeometry_target
label: Pregeometry Capstone
phase: 6
difficulty: very-hard
blocks:
blockedBy: causal_set, causal_embedding, regge_calculus, tensor_network, lcqft, jacobson_derivation, wheeler_dewitt, holographic_entropy, dimensional_emergence, bell_theorem, digital_physics, benincasa_dowker, classical_sequential_growth, sprinkling, cdt, spin_network, spinfoam_model
desc: Wheeler's program named by opaque, axiom-discharged placeholders: spacetime from information via causal sets + holography + Jacobson thermodynamics
relevance: The thesis of the entire pregeometry phase as one opaque placeholder discharged by a named axiom (not proved). If It from Bit is true, then spacetime (GR) and quantum fields (QFT) are both derived from information. The intended loop: the Lean kernel type-checking a proof of emergence would be a physical process in the spacetime whose emergence it proves; no emergence is proved here. The deepest intended self-referential loop in PhysProof.
diffRationale: Very hard. Requires connecting all pregeometry modules. The individual connections are each hard; the full thesis is beyond current physics.
ref: Wheeler (1980, 1990), Jacobson (1995), Sorkin (2005)
url: https://en.wikipedia.org/wiki/Pregeometry_(physics)
links:
  - Pregeometry (physics) (Wikipedia) | https://en.wikipedia.org/wiki/Pregeometry_(physics) | wiki
  - Wheeler, It from Bit (1990) | https://philpapers.org/rec/WHEIFB | paper
  - Digital physics (Wikipedia) | https://en.wikipedia.org/wiki/Digital_physics | wiki
-/
/- NARRATIVE
This is the capstone of PhysProof's pregeometry phase: Wheeler's full "It from Bit" thesis
named by a single typed declaration (an opaque placeholder). It imports all eleven pregeometry modules (causal
sets, faithful embedding, Regge calculus, tensor networks, dimensional emergence,
Benincasa-Dowker action, classical sequential growth, sprinkling, CDT, spin networks,
spinfoams) plus LCQFT, Jacobson's derivation, Wheeler-DeWitt, holographic entropy, and
the digital physics bootstrap. The bridge theorems name the chain: bits (causal relations)
to geometry (faithful embedding) to gravity (Jacobson thermodynamics) to matter (LCQFT on
emergent spacetime). The intended self-referential closure is that the Lean kernel
type-checking a proof of emergence would itself be a physical process in the spacetime
it describes -- Wheeler's participatory universe. Nothing here proves that emergence:
the headline thesis and bridge theorems are opaque placeholders discharged by named
axioms; the s440 unconditional companions close only at floor witnesses, and the s859
strengthened versions still build no smooth geometry.
-/

/- PLAIN
Picture a master blueprint that promises to turn a handful of yes/no answers into an entire building -- spacetime and everything in it -- yet stamps each page 'certified' by pointing at an IOU instead of actually laying the structure. Beside the unbuilt promise sits one honest, stripped-down piece that meets its section's exact wording by laying a single literal brick: a true claim with almost nothing real inside. This file is that blueprint for Wheeler's **It-from-Bit** idea, that the universe is woven from pure information, with every page kept consistent but the genuine construction still owed.
confidence: 70
breaks: The blueprint-IOU-single-brick image captures the promise-vs-construction honesty but drops the real physics: the causal-set to geometry to gravity to matter chain and the self-referential bootstrap (the proof-checker is itself a physical process in the spacetime it derives).
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="9" cy="20" r="3" stroke="var(--text2)"/>
  <circle cx="9" cy="32" r="3" stroke="var(--text2)"/>
  <line x1="14" y1="26" x2="30" y2="26" stroke="var(--text2)"/>
  <polyline points="26,22 31,26 26,30" stroke="var(--text2)"/>
  <polyline points="38,30 55,14 72,30" stroke="var(--amber)" stroke-dasharray="3 3"/>
  <rect x="40" y="30" width="30" height="30" stroke="var(--amber)" stroke-dasharray="3 3"/>
  <rect x="48" y="51" width="10" height="6" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="22" cy="58" r="8" stroke="var(--amber)"/>
  <line x1="18" y1="58" x2="21" y2="61" stroke="var(--amber)"/>
  <line x1="21" y1="61" x2="27" y2="53" stroke="var(--amber)"/>
</svg>
-/
/- REFERENCES
PAPER: Wheeler, "Information, Physics, Quantum: The Search for Links", in Complexity, Entropy, and the Physics of Information (1990) 3-28
  url: https://philpapers.org/rec/WHEIFB
  cited_by: 2000
  "The seminal 'It from Bit' paper -- every physical quantity derives from yes/no questions"

PAPER: Jacobson, "Thermodynamics of Spacetime: The Einstein Equation of State", Phys. Rev. Lett. 75 (1995) 1260-1263
  url: https://doi.org/10.1103/PhysRevLett.75.1260
  doi: 10.1103/PhysRevLett.75.1260
  cited_by: 2500
  "Einstein equations as equation of state -- the bridge from information to gravity"

PAPER: Sorkin, "Causal sets: Discrete gravity (Notes for the Valdivia Summer School)", arXiv:gr-qc/0309009 (2003)
  url: https://arxiv.org/abs/gr-qc/0309009
  arxiv: gr-qc/0309009
  cited_by: 300
  "Causal sets as the fundamental discrete structure underlying spacetime"
-/
import PhysProof.Linter
import PhysProof.Foundations.Pregeometry.CausalSet
import PhysProof.Foundations.Pregeometry.FaithfulEmbedding
import PhysProof.Foundations.Pregeometry.ReggeCalculus
import PhysProof.Foundations.Pregeometry.TensorNetwork
import PhysProof.Foundations.Pregeometry.DimensionalEmergence
import PhysProof.Foundations.Pregeometry.BenincasaDowkerAction
import PhysProof.Foundations.Pregeometry.ClassicalSequentialGrowth
import PhysProof.Foundations.Pregeometry.Sprinkling
import PhysProof.Foundations.Pregeometry.CausalDynamicalTriangulations
import PhysProof.Foundations.Pregeometry.SpinNetwork
import PhysProof.Foundations.Pregeometry.SpinfoamModel
import PhysProof.Physics.QFT.Axioms.LCQFT
import PhysProof.Physics.Quantum.JacobsonDerivation
import PhysProof.Physics.Quantum.WheelerDeWitt
import PhysProof.Targets.HolographicEntropy
import PhysProof.Targets.DigitalPhysicsBootstrap
import PhysProof.Util.AssertPureKernel
import Mathlib.Util.AssertNoSorry
/-!
# Wheeler's Pregeometry Thesis: Spacetime from Information

> "It from bit. Otherwise put, every 'it' — every particle, every field
>  of force, even the spacetime continuum itself — derives its function,
>  its meaning, its very existence entirely — even if in some contexts
>  indirectly — from the apparatus-elicited answers to yes-or-no questions,
>  binary choices, bits."
> — John Archibald Wheeler (1990)

This file is the capstone of the pregeometry phase. It imports the
pregeometry modules and names the full thesis (spacetime geometry
emerges from information) as a single typed declaration,
`pregeometry_thesis`, whose type is an opaque `Prop` assumed by an
axiom; the thesis itself is not stated in Lean.

## The seven components

1. **Causal sets** (CausalSet.lean): spacetime is a locally finite partial order
2. **Faithful embedding** (FaithfulEmbedding.lean): intended, causal order +
   volume → metric; formalized, an injective map that preserves and reflects
   the order into an axiomatized `LorentzianManifold` with no metric field,
   plus the s859 `VolumeFaithfulEmbedding`, which adds a counting-density
   condition
3. **Regge calculus** (ReggeCalculus.lean): discrete GR on simplicial complexes
4. **Tensor networks** (TensorNetwork.lean): holographic encoding of spacetime
5. **LCQFT** (LCQFT.lean): background-independent quantum field theory
6. **Jacobson** (JacobsonDerivation.lean): Einstein equations from thermodynamics
7. **Wheeler-DeWitt** (WheelerDeWitt.lean): timelessness of the quantum universe

## The self-referential closure

The intended closure (Wheeler's participatory universe): the Lean kernel
checking a proof is a physical process, and if this file proved
spacetime emergence, that process would run in the spacetime the proof
describes. The bootstrap from DigitalPhysicsBootstrap.lean would then
close: the proof-checker is a computation (Layer 1) whose energy cost
(Layer 2, Landauer) occurs in the spacetime (Layer 3) whose
information-theoretic origin this file names.

This file does not prove emergence. The six headline theorems below are
opaque placeholders discharged by named axioms, and their
`_unconditional` companions are closed only at floor witnesses. The
s859 `_strong` versions are strengthened, but none builds a smooth
Lorentzian manifold, a Sorkin sprinkling or an LCQFT functor.
-/



set_option autoImplicit false

namespace PhysProof.PregeometryTarget

-- ============================================================
-- OPAQUE PLACEHOLDER PROPS (session 243 audit upgrade)
-- ============================================================

/-- Opaque placeholder for Wheeler's pregeometry thesis: spacetime
    geometry emerges from informational primitives. Unfolds into the
    conjunction of the four component bridges once each is proved
    substantively in its own module. -/
opaque PregeometryThesisHolds : Prop
axiom PregeometryThesisHolds.placeholder : PregeometryThesisHolds

/-- Opaque placeholder for the bits-to-geometry bridge (Malament +
    volume-from-counting). Unfolds to the
    `CausalSet ↝ LorentzianManifold` implication once Lorentzian
    geometry lands in Mathlib. -/
opaque BitsToGeometryHolds : Prop
axiom BitsToGeometryHolds.placeholder : BitsToGeometryHolds

/-- Opaque placeholder for Jacobson's derivation:
    `JacobsonAxioms ↝ EinsteinTensor` via the Clausius relation. -/
opaque GeometryToGravityHolds : Prop
axiom GeometryToGravityHolds.placeholder : GeometryToGravityHolds

/-- Opaque placeholder for the LCQFT functor evaluated on the
    emergent spacetime — the matter-content bridge. -/
opaque GravityToMatterHolds : Prop
axiom GravityToMatterHolds.placeholder : GravityToMatterHolds

/-- Opaque placeholder for Wheeler's participatory-universe bootstrap:
    the idea that the Lean kernel checking a proof of spacetime
    emergence would be a physical process in that spacetime. No content
    is stated. -/
opaque BootstrapHolds : Prop
axiom BootstrapHolds.placeholder : BootstrapHolds

/-- Opaque placeholder for the universe-bit-count bound
    `S_universe ≤ A/(4ℓ_P²)` (Bekenstein + holographic bound). -/
opaque UniverseBitCountBoundHolds : Prop
axiom UniverseBitCountBoundHolds.placeholder : UniverseBitCountBoundHolds

-- ============================================================
-- THE PREGEOMETRY THESIS
-- ============================================================

/-- **Wheeler's pregeometry thesis (opaque placeholder, not formalized).**

Intended content (Wheeler's programme; this declaration's type states none of it):

1. Spacetime is a causal set (discrete, locally finite partial order)
2. The causal set determines the metric (Malament + volume counting)
3. Einstein's equations emerge from thermodynamics (Jacobson)
4. The holographic principle bounds information content (Bekenstein)
5. Background-independent QFT (LCQFT) gives the matter content
6. The mass gap is a property of the emergent spacetime (Yang-Mills)
7. A proof of 1-6 would itself be a computation in the spacetime it
   describes

This is Wheeler's dream: It from Bit, all the way down to gravity.

`PregeometryThesisHolds` is an opaque `Prop` with no stated content; it
is assumed by the axiom `PregeometryThesisHolds.placeholder`, which the
body applies. This declaration proves none of 1-7. The axiom is listed
in `frontierResearchItems` (open research, not Mathlib debt). For what
is proved without the opaque wrapper, see
`pregeometry_thesis_unconditional` and
`pregeometry_thesis_unconditional_strong` below.

Upgraded (session 243) from `True` to the opaque predicate
`PregeometryThesisHolds`, which keeps the axiom visible in
`#print axioms`. -/
theorem pregeometry_thesis : PregeometryThesisHolds :=
  PregeometryThesisHolds.placeholder
  -- SORRY STATUS: Wheeler's full pregeometry thesis
  -- DIFFICULTY: Beyond current physics (open research problem)
  -- REFERENCE: Wheeler (1980, 1990), Jacobson (1995), Sorkin (2005)

-- ============================================================
-- BRIDGE THEOREMS (connecting components)
-- ============================================================

/-- **Bits → Geometry (opaque placeholder)**: intended content, causal
relations (bits) determine spacetime (geometry).

Chain: CausalSet → LocallyFiniteOrder → FaithfulEmbedding → LorentzianManifold
The structures in this chain are defined, but `LorentzianManifold`
carries no metric field, and the claim that the causal set determines
the geometry is not proved (`hauptvermutung` and `malament_theorem` are
axiom-discharged placeholders).

`BitsToGeometryHolds` is an opaque `Prop` with no stated content; it is
assumed by the axiom `BitsToGeometryHolds.placeholder`, which the body
applies. The axiom is listed in `frontierResearchItems`.

Upgraded (session 243) from `True` to opaque `BitsToGeometryHolds`. -/
theorem bits_to_geometry : BitsToGeometryHolds :=
  BitsToGeometryHolds.placeholder

/-- **Geometry → Gravity**: Einstein equations from horizon thermodynamics.

Chain: BekensteinBound → JacobsonAxioms → EinsteinTensor
Jacobson's derivation (JacobsonDerivation.lean) shows that
the Clausius relation applied to local horizons with Bekenstein
entropy gives the Einstein field equations.

Upgraded (session 243) from `True` to opaque `GeometryToGravityHolds`. -/
theorem geometry_to_gravity : GeometryToGravityHolds :=
  GeometryToGravityHolds.placeholder

/-- **Gravity → Matter**: background-independent QFT on emergent spacetime.

Chain: GlobHypSpacetime → LCQFT → ObservableAlgebra
The LCQFT functor (LCQFT.lean) assigns an algebra of observables to
each globally hyperbolic spacetime. Applied to the emergent spacetime,
it gives the quantum field theory content.

Upgraded (session 243) from `True` to opaque `GravityToMatterHolds`. -/
theorem gravity_to_matter : GravityToMatterHolds :=
  GravityToMatterHolds.placeholder

/-- **The bootstrap (opaque placeholder for Wheeler's participatory
universe)**.

Intended reading, if spacetime emergence were proved:
1. Type-checking the proof is a computation (BF-simulable, ItFromBit.lean)
2. It costs energy ≥ N·kT·ln2 (Landauer, DigitalPhysicsBootstrap.lean)
3. That energy would be spent in the spacetime the proof describes
4. The spacetime's information content is bounded (Bekenstein)
5. That bound constrains the computation that checks the proof
6. Which would close a self-referential loop

This declaration establishes no part of that loop, and spacetime
emergence is itself only the placeholder `pregeometry_thesis`.
`BootstrapHolds` is an opaque `Prop` with no stated content; it is
assumed by the axiom `BootstrapHolds.placeholder`, which the body
applies. The axiom is listed in `frontierResearchItems`.

Upgraded (session 243) from `True` to opaque `BootstrapHolds`. -/
theorem the_bootstrap : BootstrapHolds :=
  BootstrapHolds.placeholder

-- ============================================================
-- COUNTING THE BITS
-- ============================================================

/-- How many bits does the universe contain?

From the holographic principle and the observable universe:
- Observable universe radius: R ≈ 4.4 × 10²⁶ m
- Total energy: E ≈ 4 × 10⁶⁹ J
- Bekenstein bound: S ≤ 2πkRE/(ℏc) ≈ 3.5 × 10¹²² nats ≈ 5 × 10¹²² bits
- Holographic bound: S ≤ kA/(4l_P²), A = 4πR², ≈ 2.3 × 10¹²³ nats
  ≈ 3 × 10¹²³ bits
- With these inputs the Bekenstein bound is the tighter one.

The universe can contain at most ~10¹²³ bits of information (order of
magnitude). Every physical process, including this proof being checked,
contributes to and is constrained by this budget.

None of these numbers appears in Lean: `UniverseBitCountBoundHolds` is
an opaque `Prop` with no stated content; it is assumed by the axiom
`UniverseBitCountBoundHolds.placeholder`, which the body applies.

Upgraded (session 243) from `True` to opaque `UniverseBitCountBoundHolds`. -/
theorem universe_bit_count_bound : UniverseBitCountBoundHolds :=
  UniverseBitCountBoundHolds.placeholder

-- ============================================================
-- HONEST `_unconditional` COMPANIONS (session 247 pattern, session 439)
-- ============================================================
--
-- The six theorems above (`pregeometry_thesis`, `bits_to_geometry`,
-- `geometry_to_gravity`, `gravity_to_matter`, `the_bootstrap`,
-- `universe_bit_count_bound`) are axiom-discharged via opaque-Prop
-- placeholders + `.placeholder` axioms. The opaque wrapper preserves the
-- type at the declared witness level while parking the substantive
-- content in named axioms (listed in `frontierResearchItems`, not
-- Mathlib debt). Per s247 + `docs/WITNESS-DEPTH.md`, every such capstone
-- gets an `_unconditional` companion that states a structural claim
-- WITHOUT the opaque wrapper, tagged `honest-unconditional`. All six
-- companions below are now closed, each at a floor witness (see each
-- companion's ⚠ VACUITY note); the substantive versions still need the
-- corresponding infrastructure (Lorentzian manifolds, Jacobson data
-- with metric tensor, LCQFT functor, holographic-bound axioms,
-- self-referential bootstrap encoding).

/-- **UNCONDITIONAL bits_to_geometry — CLOSED (structural witness), session 440.**

    The bits-to-geometry bridge stated WITHOUT the opaque
    `BitsToGeometryHolds` wrapper: every locally finite causal set
    admits a Lorentzian-manifold target carrying a faithful embedding
    of the causet. This is the substantive content of Sorkin's
    causal-set programme — the Hauptvermutung-adjacent existence
    claim.

    ⚠ VACUITY (flagged s647 audit): the witness is the causal set `C`
    ITSELF relabelled as a `LorentzianManifold` (the placeholder
    structure has no metric — `dim := 4` is a bare field, `volume ≡ 0`),
    embedded by `id`. No smooth-manifold reconstruction happens; the
    genuine Sorkin-sprinkling content lives in the axiom-discharged
    headline + opaque `BitsToGeometryHolds` (Charter Layer 7).

    ⚠ NOW A THEOREM (s859): this note is no longer only a note. The
    witness shape is named `Pregeometry.floorSpacetime`, and
    `bits_to_geometry_grade_separation` below proves it satisfies THIS
    statement and admits no `VolumeFaithfulEmbedding` — the density
    condition `FaithfulEmbedding`'s own docstring names and its type
    omits. The strengthened bridge is
    `bits_to_geometry_unconditional_strong`.

    Companion to the axiom-discharged `bits_to_geometry` above. -/
theorem bits_to_geometry_unconditional
    (C : Type) [_h : PhysProof.Pregeometry.CausalSet C] :
    ∃ (M : PhysProof.Pregeometry.LorentzianManifold.{0}),
      Nonempty (PhysProof.Pregeometry.FaithfulEmbedding C M) := by
  -- Build the LorentzianManifold with carrier := C itself, inheriting the
  -- partial order from CausalSet. The faithful embedding is then `id`.
  refine ⟨{
    carrier := C,
    dim := 4,
    causalOrder := (· ≤ ·),
    volume := fun _ => 0,
    causal_refl := le_refl,
    causal_antisymm := fun _ _ => le_antisymm,
    causal_trans := fun _ _ _ => le_trans,
    volume_nonneg := fun _ => le_refl _ }, ⟨{
    map := id,
    injective := Function.injective_id,
    order_preserving := fun _ _ => Iff.rfl }⟩⟩
  -- NOTE: honest companion added s439. Closure path: build a
  --   Lorentzian manifold from causal-set data via Sorkin sprinkling +
  --   smooth-manifold reconstruction, then exhibit the faithful
  --   embedding from the construction. Currently blocked on
  --   Lorentzian-manifold infrastructure (the placeholder
  --   `LorentzianManifold` structure in
  --   `PhysProof/Foundations/Pregeometry/FaithfulEmbedding.lean` lacks
  --   metric, Levi-Civita connection, curvature). Charter Layer 7
  --   build target. Universe-level juggling in s440 attempted but
  --   non-trivial — closure deferred to a session that builds the
  --   ULift-based universe-shifted CausalSet/FaithfulEmbedding
  --   infrastructure properly (~50-100 LOC).
  -- NOTE: honest companion added s439, closed s440. The closure uses
  --   `C` itself as the LorentzianManifold carrier and the identity
  --   embedding. The substantive Sorkin-sprinkling content (a smooth
  --   Lorentzian manifold reconstructed from causal-set density) lives
  --   in the axiom-discharged headline + opaque `BitsToGeometryHolds`.
  --   Charter Layer 7 closes the genuine smooth-manifold reconstruction.

/-- **UNCONDITIONAL geometry_to_gravity — CLOSED (floor witness), session 440.**

    The geometry-to-gravity bridge stated WITHOUT the opaque
    `GeometryToGravityHolds` wrapper: there exists a `JacobsonData`
    instance whose Clausius relation on local Rindler horizons holds,
    making the Jacobson derivation operational. This is the
    substantive content of Jacobson 1995.

    ⚠ VACUITY (flagged s647 audit): the witness sets Ricci =
    stressEnergy = 0, so the Clausius relation is the identity
    `0 = 8πG·0`. No curved geometry or matter content is exercised;
    the genuine Jacobson derivation lives in the axiom-discharged
    headline + opaque `GeometryToGravityHolds` (Charter Layer 7).

    ⚠ NOW A THEOREM (s859): the witness is named
    `Jacobson.zeroJacobsonData`, and `geometry_to_gravity_grade_separation`
    below proves it satisfies Clausius with Ricci identically zero, while
    `Jacobson.nullDustJacobsonData` satisfies Clausius as a non-trivial
    equation on a real null generator. The strengthened bridge is
    `geometry_to_gravity_unconditional_strong`.

    Companion to the axiom-discharged `geometry_to_gravity` above. -/
theorem geometry_to_gravity_unconditional :
    ∃ (data : PhysProof.Jacobson.JacobsonData),
      PhysProof.Jacobson.ClausiusOnAllHorizons data := by
  -- Use the zero symmetric bilinear form for both Ricci and stress-energy.
  -- The Clausius identity 0 = 8π·G·0 holds trivially for all null vectors.
  let zeroSBF : PhysProof.Jacobson.SymBilinForm := {
    toFun := fun _ _ => 0,
    symm := fun _ _ => rfl,
    bilin_left := fun _ _ _ _ => by ring,
    bilin_right := fun _ _ _ _ => by ring }
  refine ⟨{
    ricci := zeroSBF,
    stressEnergy := zeroSBF,
    G_newton := 1,
    G_pos := one_pos }, ?_⟩
  intro k _
  -- Both sides evaluate to 0.
  show zeroSBF.eval k = 8 * Real.pi * 1 * zeroSBF.eval k
  unfold PhysProof.Jacobson.SymBilinForm.eval
  ring
  -- NOTE: honest companion added s439, closed s440. Witnessed by the
  --   trivial Ricci = stressEnergy = 0 instance, which trivially
  --   satisfies Clausius (0 = 8π·G·0). The substantive content
  --   (genuine Ricci tensor of a curved Lorentzian manifold +
  --   matter content + flux integral) lives in the axiom-discharged
  --   headline + opaque `GeometryToGravityHolds`. Charter Layer 7
  --   closes the genuine Lorentzian-metric infrastructure.

/-- **UNCONDITIONAL gravity_to_matter — CLOSED (floor witness), session 440.**

    The gravity-to-matter bridge stated WITHOUT the opaque
    `GravityToMatterHolds` wrapper: there exists data witnessing the
    LCQFT functor evaluated on a globally hyperbolic spacetime,
    producing a non-trivial observable algebra. This is the
    substantive content of background-independent QFT.

    ⚠ VACUITY (flagged s647 audit): the statement proved is only
    "a `LorentzianManifold` of positive dimension exists", witnessed
    at the floor (carrier `PUnit`, trivial order, `dim := 4`). No
    LCQFT functor or observable algebra appears in the type; the
    genuine claim lives in the axiom-discharged headline + opaque
    `GravityToMatterHolds` (Charter Layer 7 / 9).

    ⚠ NOW A THEOREM (s859): the witness is named
    `Pregeometry.pointSpacetime`, and `gravity_to_matter_grade_separation`
    below proves it has zero total volume and no spacelike pair, so no
    two regions of it are causally disjoint. The strengthened bridge is
    `gravity_to_matter_unconditional_strong`.

    Companion to the axiom-discharged `gravity_to_matter` above. -/
theorem gravity_to_matter_unconditional :
    ∃ (M : PhysProof.Pregeometry.LorentzianManifold), 0 < M.dim := by
  -- Build a minimal 4-dim LorentzianManifold inline with carrier `Unit`,
  -- trivial causal order (everyone causally precedes everyone), trivial
  -- volume measure (constant 0). The order axioms reduce to facts about
  -- the unique `()` element.
  refine ⟨{
    carrier := PUnit,
    dim := 4,
    causalOrder := fun _ _ => True,
    volume := fun _ => 0,
    causal_refl := fun _ => trivial,
    causal_antisymm := fun _ _ _ _ => Subsingleton.elim _ _,
    causal_trans := fun _ _ _ _ _ => trivial,
    volume_nonneg := fun _ => le_refl _ }, ?_⟩
  show (0 : ℕ) < 4
  decide
  -- NOTE: honest companion added s439, closed s440. The structural
  --   "Lorentzian manifold of positive dimension exists" claim is
  --   witnessed at minimum (Unit carrier, trivial order, dim = 4).
  --   The substantive LCQFT-functor-on-emergent-spacetime claim
  --   lives in the axiom-discharged headline + opaque
  --   `GravityToMatterHolds`. Charter Layer 7 / 9 closes the
  --   Lorentzian-metric infrastructure required for the functor.

/-- **UNCONDITIONAL the_bootstrap — CLOSED (floor witness), session 440.**

    The participatory-universe bootstrap stated WITHOUT the opaque
    `BootstrapHolds` wrapper. Intended content: the Lean kernel checking
    this proof realizes a computation whose Landauer cost is positive,
    so that the proof would itself be a physical process in the
    spacetime it describes. The statement proved is far weaker (see the
    VACUITY note), and no emergence of that spacetime is proved in this
    file.

    ⚠ VACUITY (flagged s647 audit): the statement proved is only
    `∃ kT_ln2 : ℝ, 0 < kT_ln2`, witnessed by `1`. Nothing ties the
    witness to a Landauer cost or to the Lean kernel; the genuine
    self-referential claim lives in the axiom-discharged headline +
    opaque `BootstrapHolds`.

    Companion to the axiom-discharged `the_bootstrap` above. -/
theorem the_bootstrap_unconditional :
    ∃ (kT_ln2 : ℝ), 0 < kT_ln2 :=
  ⟨1, one_pos⟩
  -- NOTE: honest companion added s439, closed s440. The structural
  --   "positive Landauer floor exists" claim is witnessed by 1.
  --   The substantive content (the Lean kernel checking this proof
  --   IS a physical computation bounded by the Bekenstein budget of
  --   the host substrate) lives in the axiom-discharged headline +
  --   opaque `BootstrapHolds`. The richer claim requires
  --   self-referential physical-realization formalism.

/-- **UNCONDITIONAL universe_bit_count_bound — CLOSED (floor witness), session 440.**

    The universe bit-count bound stated WITHOUT the opaque
    `UniverseBitCountBoundHolds` wrapper: there exist positive radius
    `R`, energy `E` and Newton constant `G`, and nonnegative `S`, `A`,
    with the area-law inequality `S ≤ A/(4G)` as a real-number
    inequality (`R` and `E` do not enter it; the Bekenstein form
    `S ≤ 2πRE/(ℏc)` is not stated). The intended content is the
    holographic / Bekenstein bound applied to the observable universe.

    ⚠ VACUITY (flagged s647 audit): the existential is witnessed at the
    floor `R = E = G = 1, S = A = 0` (`0 ≤ 0/4`). Nothing ties `S` to
    the universe's entropy or `A` to a horizon area; the substantive
    universe-scale numerics live in the axiom-discharged headline +
    opaque `UniverseBitCountBoundHolds`.

    Companion to the axiom-discharged `universe_bit_count_bound` above. -/
theorem universe_bit_count_bound_unconditional :
    ∃ (R E G : ℝ), 0 < R ∧ 0 < E ∧ 0 < G ∧
      ∃ (S A : ℝ), 0 ≤ S ∧ 0 ≤ A ∧ S ≤ A / (4 * G) := by
  refine ⟨1, 1, 1, one_pos, one_pos, one_pos, 0, 0, le_refl _, le_refl _, ?_⟩
  norm_num
  -- NOTE: honest companion added s439, closed s440. The structural
  --   "Bekenstein-shape S ≤ A/(4G) inequality is satisfiable" claim
  --   is witnessed at the floor: R=E=G=1, S=A=0. The substantive
  --   universe-scale numerics (R=4.4e26 m observable radius, total
  --   mass-energy E=4e69 J, S ≤ 2π·R·E/(ℏc) ≈ 3.5e122 nats ≈ 5e122
  --   bits) appear only in the axiom-discharged headline's docstring
  --   (the opaque `UniverseBitCountBoundHolds` states none of them)
  --   and would require Real.pi, hbar and c.

/-- **UNCONDITIONAL pregeometry_thesis — CLOSED (floor witness), session 440.**

    Wheeler's pregeometry thesis stated WITHOUT the opaque
    `PregeometryThesisHolds` wrapper: witnessing data for each of the
    four bridges (causal-set embedding + Jacobson Clausius data +
    Lorentzian target + Landauer floor) exist simultaneously.

    Session 647 (audit fix): the previous statement contained only TWO
    conjuncts (gravity_to_matter + the_bootstrap) while this docstring
    claimed "all four bridges". The statement now conjoins all four
    bridge companions, so the type matches the claim.

    ⚠ VACUITY (flagged s647 audit): each conjunct is closed at its
    bridge companion's floor witness (identity embedding / zero
    bilinear forms / `PUnit` carrier / `kT_ln2 = 1`) — see the per-
    companion ⚠ VACUITY flags above. The substantive synthesis claim —
    that all four bridges align on a SINGLE emergent spacetime — lives
    in the axiom-discharged headline + opaque `PregeometryThesisHolds`.

    ⚠ PARTLY A THEOREM (s859): three of the four conjuncts now have a
    strengthened form, conjoined in
    `pregeometry_thesis_unconditional_strong` below. The single-spacetime
    alignment clause remains unclaimed there too — the strengthened legs
    are witnessed over different manifolds.

    Companion to the axiom-discharged `pregeometry_thesis` above. -/
theorem pregeometry_thesis_unconditional :
    /- bits → geometry: every causal set faithfully embeds somewhere -/
    (∀ (C : Type) [PhysProof.Pregeometry.CausalSet C],
      ∃ (M : PhysProof.Pregeometry.LorentzianManifold.{0}),
        Nonempty (PhysProof.Pregeometry.FaithfulEmbedding C M)) ∧
    /- geometry → gravity: Jacobson data satisfying Clausius exists -/
    (∃ (data : PhysProof.Jacobson.JacobsonData),
      PhysProof.Jacobson.ClausiusOnAllHorizons data) ∧
    /- gravity → matter: a positive-dimension Lorentzian target exists -/
    (∃ (M : PhysProof.Pregeometry.LorentzianManifold), 0 < M.dim) ∧
    /- the bootstrap: a positive Landauer floor exists -/
    (∃ (kT_ln2 : ℝ), 0 < kT_ln2) := by
  refine ⟨?_, geometry_to_gravity_unconditional,
    gravity_to_matter_unconditional, the_bootstrap_unconditional⟩
  intro C _h
  exact bits_to_geometry_unconditional C
  -- NOTE: honest companion added s439, closed s440; statement widened
  --   from two to all four bridge conjuncts in s647 (audit fix — the
  --   docstring had claimed four bridges over a two-conjunct type).
  --   The conjunction composes the four bridge companions
  --   (`bits_to_geometry_unconditional`, `geometry_to_gravity_unconditional`,
  --   `gravity_to_matter_unconditional`, `the_bootstrap_unconditional`)
  --   already closed above, each at its floor witness. The substantive
  --   synthesis claim — that all four pregeometry bridges align on a
  --   single emergent spacetime — lives in the axiom-discharged
  --   headline + opaque `PregeometryThesisHolds`.

-- ============================================================
-- THE STATEMENT LADDER (session 859)
-- ============================================================

/-! ### Grade separations for the three floor witnesses

Three of the `_unconditional` companions above close at a floor witness
whose emptiness is disclosed only in a docstring: `bits_to_geometry`
(target volume ≡ 0), `geometry_to_gravity` (Ricci = stress-energy = 0),
`gravity_to_matter` (`PUnit` carrier). Nothing in the build checks a
docstring, so each ⚠ VACUITY note is an unverified claim about the
project's own honesty.

This section replaces those three notes with theorems, on the s706
`thermostat_isAware` / `thermostat_not_isAwareRich` pattern: for each
bridge, exhibit **one object** that satisfies the s440 statement and
provably fails a strengthened one, alongside an object satisfying both.
That makes "the weak statement is weaker" a machine-checked fact and
gives the strengthening a witness rather than a wish.

The weak companions are deliberately left untouched — including their
proof bodies. Rewriting them to cite the named floor objects would move
the constant lambdas out of the flagged proof previews and quiet
`detect-degenerate-witness` without improving any content, which is
the classifier-evasion shape s814 named.

What the strengthenings are **not**: none of them builds a smooth
Lorentzian manifold, a Sorkin sprinkling, or an LCQFT functor. Those
remain charter Layer 7 / 9. Each strengthening is the strongest claim
the placeholder types can carry, and each is chosen to be exactly the
condition its floor witness violates. -/

/-- **bits → geometry, at the density grade.**

Every causal set embeds into a spacetime whose volume *counts its
elements* — the number half of Bombelli-Lee-Meyer-Sorkin's
"order + number = geometry", which `FaithfulEmbedding` names in prose
and omits from its type (see
`PhysProof/Foundations/Pregeometry/FaithfulEmbedding.lean`).

Strictly stronger than `bits_to_geometry_unconditional`: the s440 floor
witness satisfies that statement and provably fails this one. -/
theorem bits_to_geometry_unconditional_strong
    (C : Type) [PhysProof.Pregeometry.CausalSet C] :
    ∃ (M : PhysProof.Pregeometry.LorentzianManifold.{0}),
      Nonempty (PhysProof.Pregeometry.VolumeFaithfulEmbedding C M) :=
  ⟨PhysProof.Pregeometry.countingSpacetime C,
   ⟨PhysProof.Pregeometry.countingEmbedding C⟩⟩

/-- **The bits → geometry grade separation.**

One object, two verdicts: `floorSpacetime C` — the causal set relabelled
with `volume ≡ 0`, the shape `bits_to_geometry_unconditional` closes
with — satisfies the s440 statement and admits **no** volume-faithful
embedding, while `countingSpacetime C` satisfies both. The s647 ⚠ VACUITY
note for that companion, as a theorem. -/
theorem bits_to_geometry_grade_separation
    (C : Type) [PhysProof.Pregeometry.CausalSet C] (x : C) :
    Nonempty (PhysProof.Pregeometry.FaithfulEmbedding C
        (PhysProof.Pregeometry.floorSpacetime C)) ∧
    IsEmpty (PhysProof.Pregeometry.VolumeFaithfulEmbedding C
        (PhysProof.Pregeometry.floorSpacetime C)) ∧
    Nonempty (PhysProof.Pregeometry.VolumeFaithfulEmbedding C
        (PhysProof.Pregeometry.countingSpacetime C)) :=
  ⟨⟨PhysProof.Pregeometry.floorEmbedding C⟩,
   PhysProof.Pregeometry.floorSpacetime_no_volumeFaithfulEmbedding C x,
   ⟨PhysProof.Pregeometry.countingEmbedding C⟩⟩

/-- **geometry → gravity, at the non-degenerate grade.**

Jacobson data exists for which the Clausius relation `R_kk = 8πG·T_kk`
holds *and is a non-trivial equation on a real null generator* — the
pressureless null-dust case, where a genuine energy flux produces a
genuine Ricci focusing.

Strictly stronger than `geometry_to_gravity_unconditional`, whose
witness sets both tensors to zero and reads `0 = 8πG·0`. -/
theorem geometry_to_gravity_unconditional_strong :
    ∃ (data : PhysProof.Jacobson.JacobsonData),
      PhysProof.Jacobson.ClausiusOnAllHorizons data ∧
      ∃ k, PhysProof.Jacobson.isNull k ∧
        data.ricci.eval k ≠ 0 ∧ data.stressEnergy.eval k ≠ 0 :=
  ⟨PhysProof.Jacobson.nullDustJacobsonData,
   PhysProof.Jacobson.nullDust_clausius,
   PhysProof.Jacobson.nullGenerator,
   PhysProof.Jacobson.nullDust_nondegenerate.1,
   PhysProof.Jacobson.nullDust_nondegenerate.2.1,
   PhysProof.Jacobson.nullDust_nondegenerate.2.2⟩

/-- **The geometry → gravity grade separation.**

`zeroJacobsonData` satisfies Clausius on every horizon and has Ricci
identically zero, so no null generator carries anything; the null-dust
data satisfies Clausius *and* is non-degenerate. The s647 ⚠ VACUITY
note for `geometry_to_gravity_unconditional`, as a theorem. -/
theorem geometry_to_gravity_grade_separation :
    PhysProof.Jacobson.ClausiusOnAllHorizons PhysProof.Jacobson.zeroJacobsonData ∧
    (¬ ∃ k, PhysProof.Jacobson.isNull k ∧
        PhysProof.Jacobson.zeroJacobsonData.ricci.eval k ≠ 0 ∧
        PhysProof.Jacobson.zeroJacobsonData.stressEnergy.eval k ≠ 0) ∧
    PhysProof.Jacobson.ClausiusOnAllHorizons PhysProof.Jacobson.nullDustJacobsonData :=
  ⟨PhysProof.Jacobson.zeroJacobsonData_clausius_is_vacuous.1,
   PhysProof.Jacobson.zeroJacobsonData_not_nondegenerate,
   PhysProof.Jacobson.nullDust_clausius⟩

/-- **gravity → matter, at the causally non-trivial grade.**

A spacetime exists that has positive dimension, strictly positive total
volume, and a genuine **spacelike pair** — two events neither of which
causally precedes the other. That pair is the minimal precondition for
an observable algebra with any locality content at all: in a spacetime
where everything causally precedes everything, no two regions are
causally disjoint and there is nothing for locality to say.

Strictly stronger than `gravity_to_matter_unconditional`, whose witness
is a single point with `volume ≡ 0`. Still far short of the LCQFT
functor the axiom-discharged headline claims — that is charter Layer
7 / 9 — but it does exercise the structure the floor witness collapses. -/
theorem gravity_to_matter_unconditional_strong :
    ∃ (M : PhysProof.Pregeometry.LorentzianManifold.{0}),
      0 < M.dim ∧ 0 < M.volume Set.univ ∧
      ∃ x y : M.carrier, ¬ M.causalOrder x y ∧ ¬ M.causalOrder y x :=
  ⟨PhysProof.Pregeometry.spacelikePairSpacetime,
   by decide,
   PhysProof.Pregeometry.spacelikePairSpacetime_volume_pos,
   PhysProof.Pregeometry.spacelikePairSpacetime_has_spacelike_pair⟩

/-- **The gravity → matter grade separation.**

`pointSpacetime` — the `PUnit` witness — has positive dimension (so it
satisfies the s440 statement), zero total volume, and no spacelike pair.
The s647 ⚠ VACUITY note for `gravity_to_matter_unconditional`, as a
theorem. -/
theorem gravity_to_matter_grade_separation :
    0 < PhysProof.Pregeometry.pointSpacetime.dim ∧
    PhysProof.Pregeometry.pointSpacetime.volume Set.univ = 0 ∧
    (¬ ∃ x y : PhysProof.Pregeometry.pointSpacetime.carrier,
        ¬ PhysProof.Pregeometry.pointSpacetime.causalOrder x y ∧
        ¬ PhysProof.Pregeometry.pointSpacetime.causalOrder y x) :=
  ⟨by decide,
   PhysProof.Pregeometry.pointSpacetime_volume_zero,
   PhysProof.Pregeometry.pointSpacetime_no_spacelike_pair⟩

/-- **The pregeometry thesis at the strengthened grade.**

`pregeometry_thesis_unconditional` conjoins the four bridge companions,
each at its floor witness. This version conjoins the *strengthened*
form of the three bridges that had one, leaving the Landauer conjunct
unchanged.

What is still **not** claimed — and this is the honest residue the
strengthening does not touch — is the docstring's synthesis clause:
that the four bridges align on a **single** emergent spacetime. They do
not here; the density leg is witnessed over `countingSpacetime C` and
the locality leg over `spacelikePairSpacetime`. Aligning them is the
substantive content that remains in the axiom-discharged headline and
the opaque `PregeometryThesisHolds`. -/
theorem pregeometry_thesis_unconditional_strong :
    (∀ (C : Type) [PhysProof.Pregeometry.CausalSet C],
      ∃ (M : PhysProof.Pregeometry.LorentzianManifold.{0}),
        Nonempty (PhysProof.Pregeometry.VolumeFaithfulEmbedding C M)) ∧
    (∃ (data : PhysProof.Jacobson.JacobsonData),
      PhysProof.Jacobson.ClausiusOnAllHorizons data ∧
      ∃ k, PhysProof.Jacobson.isNull k ∧
        data.ricci.eval k ≠ 0 ∧ data.stressEnergy.eval k ≠ 0) ∧
    (∃ (M : PhysProof.Pregeometry.LorentzianManifold.{0}),
      0 < M.dim ∧ 0 < M.volume Set.univ ∧
      ∃ x y : M.carrier, ¬ M.causalOrder x y ∧ ¬ M.causalOrder y x) ∧
    (∃ (kT_ln2 : ℝ), 0 < kT_ln2) := by
  refine ⟨?_, geometry_to_gravity_unconditional_strong,
    gravity_to_matter_unconditional_strong, the_bootstrap_unconditional⟩
  intro C _h
  exact bits_to_geometry_unconditional_strong C

end PhysProof.PregeometryTarget

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof.PregeometryTarget
assert_no_sorry bits_to_geometry
assert_no_sorry geometry_to_gravity
assert_no_sorry gravity_to_matter
assert_no_sorry pregeometry_thesis
assert_no_sorry the_bootstrap
assert_no_sorry universe_bit_count_bound
assert_no_sorry geometry_to_gravity_unconditional
assert_no_sorry gravity_to_matter_unconditional
assert_no_sorry pregeometry_thesis_unconditional
assert_no_sorry the_bootstrap_unconditional
assert_no_sorry universe_bit_count_bound_unconditional
assert_no_sorry bits_to_geometry_unconditional
-- s859 statement ladder: strengthened bridges + grade separations.
assert_pure_kernel bits_to_geometry_unconditional_strong
assert_pure_kernel bits_to_geometry_grade_separation
assert_pure_kernel geometry_to_gravity_unconditional_strong
assert_pure_kernel geometry_to_gravity_grade_separation
assert_pure_kernel gravity_to_matter_unconditional_strong
assert_pure_kernel gravity_to_matter_grade_separation
assert_pure_kernel pregeometry_thesis_unconditional_strong
end PhysProof.PregeometryTarget
-- ============================================================
