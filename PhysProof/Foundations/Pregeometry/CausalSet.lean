/- @dashboard
id: causal_set
label: Causal Sets
phase: 6
difficulty: medium
blocks: causal_embedding, dimensional_emergence, benincasa_dowker, classical_sequential_growth, sprinkling, pregeometry_target
blockedBy:
desc: Causal sets as locally finite partial orders — the simplest discrete spacetime
relevance: Wheeler's pregeometry made precise. A causal set is a countable set of events with a partial order (causality) and local finiteness (discreteness). The Hauptvermutung conjectures this determines the continuum spacetime. Connects to It from Bit: each causal relation is a binary choice (bit), and the spacetime (it) emerges from their totality.
diffRationale: Medium. Mathlib has LocallyFiniteOrder, PartialOrder, Finset. The definitions are clean. The interesting theorems (Kleitman-Rothschild, Hauptvermutung) are harder.
ref: Bombelli-Lee-Meyer-Sorkin (1987)
url: https://en.wikipedia.org/wiki/Causal_sets
links:
  - Causal sets (Wikipedia) | https://en.wikipedia.org/wiki/Causal_sets | wiki
  - Bombelli et al. 1987 | https://doi.org/10.1103/PhysRevLett.59.521 | paper
  - Surya, The causal set approach (2019) | https://doi.org/10.1007/s41114-019-0023-1 | paper
  - Sorkin, Causal sets: Discrete gravity (2005) | https://arxiv.org/abs/gr-qc/0309009 | paper
  - Malament's theorem 1977 | https://doi.org/10.1063/1.523436 | paper
  - Mathlib LocallyFiniteOrder | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Order/Interval/Finset/Defs.html | mathlib
-/
/- NARRATIVE
Causal set theory is the most minimal pregeometric proposal for quantum gravity: spacetime is nothing more than a locally finite partial order, where the order relation encodes causality and local finiteness encodes Planck-scale discreteness. This matters because, by the Hawking-King-McCarthy and Malament (1977) theorems, the causal order alone fixes a spacetime's conformal geometry, and adding element-counting volume recovers the full Lorentzian metric. The file defines the class CausalSet (a Countable, LocallyFiniteOrder PartialOrder built on Mathlib's Finset.Icc), plus causalInterval, causalVolume, IsLink, IsChain, IsAntichain, causalPast, and causalFuture, following Bombelli-Lee-Meyer-Sorkin (1987) and Surya's 2019 review. The empirical hook is sharp: the Bekenstein bound becomes the statement that causal sets are locally finite — recorded as the statement-only axiom bekenstein_constrains_causet_size over the opaque Prop BekensteinConstrainsCausetSize (the 2026-06-11 audit retired an earlier theorem-shaped version that proved only positivity of exp(2piRE)) — and the It-from-Bit reading is that each relation x ≤ y is one bit whose totality is the spacetime. On status: the file is sorry-free. Every theorem is genuinely proved, including causalVolume_mono, causalVolume_self, isChain_singleton, isAntichain_singleton, the causalInterval membership lemmas, and the past/future monotonicity lemmas. Two honest local axioms remain, order_plus_number_eq_geometry (asserting the opaque placeholder Prop CausalSetDeterminesGeometry, the Malament-plus-counting credo) and bekenstein_constrains_causet_size (asserting BekensteinConstrainsCausetSize, the cardinality bound for embedded regions); both are deliberately opaque rather than defeq to True so the audit flags them as Mathlib-debt, to be discharged once Lorentzian differential geometry lands in Mathlib.
-/

/- PLAIN
Imagine reducing all of spacetime to a web of events where the only fact kept is "this one happened early enough to have caused that one" — no rulers, no clocks, just a tangle of befores and afters. This file writes down the rules for such a **web of events**, where two events can be ordered one-before-the-other, or be unrelated **peers** that sit on neither side of each other. A built-in rule says that between any two ordered events only **finitely many** events can lie, so the structure is genuinely grainy rather than smooth.
confidence: 84
breaks: It shows the order and the graininess but not the deeper payoff — that counting these dots plus their order is conjectured to rebuild the smooth spacetime metric, which the file leaves as an open axiom.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="40" cy="16" r="3.4" fill="var(--green)" stroke="var(--green)"/>
  <line x1="38" y1="19" x2="24" y2="37" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="42" y1="19" x2="56" y2="37" stroke="var(--green)" stroke-width="2.2"/>
  <circle cx="22" cy="40" r="3" stroke="var(--green)"/>
  <circle cx="58" cy="40" r="3" stroke="var(--green)"/>
  <line x1="25" y1="40" x2="55" y2="40" stroke="var(--text2)" stroke-dasharray="3 3"/>
  <line x1="24" y1="43" x2="38" y2="61" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="56" y1="43" x2="42" y2="61" stroke="var(--green)" stroke-width="2.2"/>
  <circle cx="40" cy="64" r="3.4" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="12" cy="26" r="2.4" stroke="var(--text2)"/>
  <circle cx="70" cy="56" r="2.4" stroke="var(--text2)"/>
</svg>
-/
/- REFERENCES
PAPER: Bombelli, Lee, Meyer, Sorkin, "Space-time as a causal set", Phys. Rev. Lett. 59 (1987) 521-524
  url: https://doi.org/10.1103/PhysRevLett.59.521
  doi: 10.1103/PhysRevLett.59.521
  cited_by: 1400
  "Foundational paper proposing causal sets as the discrete substructure of spacetime"

PAPER: Malament, "The class of continuous timelike curves determines the topology of spacetime", J. Math. Phys. 18 (1977) 1399-1404
  url: https://doi.org/10.1063/1.523436
  doi: 10.1063/1.523436
  cited_by: 350
  "Proves that causal isomorphism implies conformal isometry for distinguishing spacetimes"

PAPER: Surya, "The causal set approach to quantum gravity", Living Rev. Relativ. 22 (2019) 5
  url: https://doi.org/10.1007/s41114-019-0023-1
  doi: 10.1007/s41114-019-0023-1
  cited_by: 200
  "Comprehensive review of causal set theory: kinematics, dynamics, and phenomenology"

PAPER: Sorkin, "Causal sets: Discrete gravity (Notes for the Valdivia Summer School)", arXiv:gr-qc/0309009 (2003)
  url: https://arxiv.org/abs/gr-qc/0309009
  arxiv: gr-qc/0309009
  cited_by: 300
  "Pedagogical introduction to causal sets with motivation from the Hauptvermutung"
-/
import PhysProof.Linter
import Mathlib.Order.Interval.Finset.Defs
import Mathlib.Order.Hom.Basic
import Mathlib.Data.Finset.Card
import Mathlib.Topology.Order.Basic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
/-!
# Causal Set Theory

A causal set (causet) is a locally finite partial order — the discrete
analog of a Lorentzian spacetime. The order relation encodes causality
(x ≤ y means "x is in the causal past of y"), and local finiteness
(|{z : x ≤ z ≤ y}| < ∞) encodes fundamental discreteness at the
Planck scale.

The remarkable fact: by the Hawking-King-McCarthy theorem (1976) and
Malament's theorem (1977), the causal structure of a spacetime determines
its conformal geometry. Adding volume information (from counting elements)
determines the FULL metric. So a causal set — a purely order-theoretic
object — contains all the information of a Lorentzian spacetime.

This is Wheeler's pregeometry made precise: geometry emerges from
the order structure of binary relations (bits).

## Main definitions

* `CausalSet` — a countable locally finite partial order
* `CausalSet.causalInterval` — the causal interval (Alexandrov set) {z : x ≤ z ≤ y}
* `CausalSet.IsLink` — x ≺ y with no z between them (nearest neighbors)
* `CausalSet.IsChain` — a totally ordered subset (a causal path)
* `CausalSet.IsAntichain` — a set of mutually unrelated elements (a spacelike slice)
* `CausalSet.causalVolume` — counting measure (Finset.card of a region)

## Connection to It from Bit

Each causal relation x ≤ y is a binary fact: either x causally precedes y,
or it doesn't. The collection of all such binary facts (bits) determines
the spacetime geometry (the "it"). This is Wheeler's thesis in its purest
form: spacetime IS a database of yes/no causal relations.

The Bekenstein bound (BekensteinBound.lean) says a region of spacetime
can store at most S ≤ 2πRE bits. In causal set theory, this becomes:
the number of causal set elements in a region is bounded by exp(2πRE).
The Bekenstein bound IS the statement that causal sets are locally finite.
(Recorded below as the statement-only axiom
`bekenstein_constrains_causet_size`; the concrete cardinality bound
awaits a region/embedding type.)
-/



set_option autoImplicit false

namespace PhysProof.Pregeometry

/-- A causal set is a countable locally finite partial order.

This is the fundamental structure of discrete quantum gravity in the
causal set approach. Mathlib's `LocallyFiniteOrder` provides exactly
the right axiom: Finset.Icc x y (the interval [x,y]) is always finite.

The three axioms of a causal set are:
1. Partial order (reflexive, antisymmetric, transitive) — from `PartialOrder`
2. Local finiteness (finite intervals) — from `LocallyFiniteOrder`
3. Countability — from `Countable`

Reference: Bombelli, Lee, Meyer, Sorkin,
"Space-time as a causal set", Phys. Rev. Lett. 59 (1987) 521. -/
class CausalSet (C : Type*) extends PartialOrder C, LocallyFiniteOrder C where
  [countable : Countable C]

attribute [instance] CausalSet.countable

/-- The causal interval (Alexandrov set) between two events.

In a Lorentzian spacetime, the Alexandrov set J⁺(x) ∩ J⁻(y) is the
set of all events causally between x and y. In a causal set, this is
simply the Finset.Icc interval, which is finite by local finiteness.

The cardinality of this interval approximates the spacetime volume
of the corresponding Alexandrov set (in Planck units). -/
def causalInterval {C : Type*} [CausalSet C] (x y : C) : Finset C :=
  Finset.Icc x y

/-- The volume of a causal interval, measured in Planck units.

In the continuum limit, |Icc x y| ≈ V(J⁺(x) ∩ J⁻(y)) / l_P^d
where d is the spacetime dimension and l_P is the Planck length.
This is the "order + number = geometry" principle: causal order
determines conformal structure, counting determines volume, and
together they determine the full metric. -/
def causalVolume {C : Type*} [CausalSet C] (x y : C) : ℕ :=
  (causalInterval x y).card

/-- A link is a nearest-neighbor pair: x < y with nothing between them.

Links are the edges of the causal set's Hasse diagram. In the
continuum approximation, links correspond to Planck-scale causal
relations between neighboring spacetime events. -/
def IsLink {C : Type*} [CausalSet C] (x y : C) : Prop :=
  x < y ∧ (causalInterval x y).card = 2

/-- A chain is a totally ordered subset — a causal (timelike) path.

The length of the longest chain between x and y approximates the
proper time between them (in Planck units). This is the discrete
analog of the geodesic length. -/
def IsChain {C : Type*} [CausalSet C] (S : Finset C) : Prop :=
  ∀ x ∈ S, ∀ y ∈ S, x ≤ y ∨ y ≤ x

/-- An antichain is a set of mutually unrelated elements — a spacelike slice.

Antichains are the discrete analog of Cauchy surfaces. The maximum
antichain width is related to the spatial volume of the slice. -/
def IsAntichain {C : Type*} [CausalSet C] (S : Finset C) : Prop :=
  ∀ x ∈ S, ∀ y ∈ S, x ≠ y → ¬(x ≤ y) ∧ ¬(y ≤ x)

/-- The past of an element: all elements causally preceding it. -/
def causalPast {C : Type*} [CausalSet C] [Fintype C] [DecidableLE C] (x : C) : Finset C :=
  Finset.univ.filter (· ≤ x)

/-- The future of an element: all elements causally following it. -/
def causalFuture {C : Type*} [CausalSet C] [Fintype C] [DecidableLE C] (x : C) : Finset C :=
  Finset.univ.filter (x ≤ ·)

-- ============================================================
-- BASIC THEOREMS
-- ============================================================

/-- The empty set is trivially a chain. -/
theorem isChain_empty {C : Type*} [CausalSet C] : IsChain (∅ : Finset C) := by
  intro x hx; exact absurd hx (Finset.notMem_empty x)

/-- The empty set is trivially an antichain. -/
theorem isAntichain_empty {C : Type*} [CausalSet C] : IsAntichain (∅ : Finset C) := by
  intro x hx; exact absurd hx (Finset.notMem_empty x)

/-- A singleton is a chain. -/
theorem isChain_singleton {C : Type*} [CausalSet C] (x : C) :
    IsChain ({x} : Finset C) := by
  intro a ha b hb
  rw [Finset.mem_singleton] at ha hb
  left; rw [ha, hb]

/-- A singleton is an antichain (vacuously — no distinct pairs). -/
theorem isAntichain_singleton {C : Type*} [CausalSet C] (x : C) :
    IsAntichain ({x} : Finset C) := by
  intro a ha b hb hab
  rw [Finset.mem_singleton] at ha hb
  exact absurd (ha.trans hb.symm) hab

/-- A link has exactly two elements in its interval: x and y. -/
theorem isLink_interval_card {C : Type*} [CausalSet C] {x y : C}
    (h : IsLink x y) : (causalInterval x y).card = 2 :=
  h.2

/-- The causal volume is monotone: if [x,y] ⊆ [x',y'], the volume grows. -/
theorem causalVolume_mono {C : Type*} [CausalSet C] {x x' y y' : C}
    (hx : x' ≤ x) (hy : y ≤ y') :
    causalVolume x y ≤ causalVolume x' y' := by
  unfold causalVolume causalInterval
  apply Finset.card_le_card
  intro z hz
  rw [Finset.mem_Icc] at hz ⊢
  exact ⟨le_trans hx hz.1, le_trans hz.2 hy⟩

/-- The causal interval of a point with itself has exactly one element. -/
theorem causalVolume_self {C : Type*} [CausalSet C] (x : C) :
    causalVolume x x = 1 := by
  unfold causalVolume causalInterval
  rw [Finset.Icc_self]
  simp

/-- An element is in its own causal past. -/
theorem mem_causalPast_self {C : Type*} [CausalSet C] [Fintype C] [DecidableLE C] (x : C) :
    x ∈ causalPast x := by
  simp [causalPast]

/-- An element is in its own causal future. -/
theorem mem_causalFuture_self {C : Type*} [CausalSet C] [Fintype C] [DecidableLE C] (x : C) :
    x ∈ causalFuture x := by
  simp [causalFuture]

/-- A link implies strict ordering. -/
theorem IsLink.lt {C : Type*} [CausalSet C] {x y : C}
    (h : IsLink x y) : x < y :=
  h.1

/-- The left endpoint is in the causal interval [x, y] when x ≤ y. -/
theorem mem_causalInterval_left {C : Type*} [CausalSet C] {x y : C}
    (h : x ≤ y) : x ∈ causalInterval x y := by
  simp [causalInterval, Finset.mem_Icc, h]

/-- The right endpoint is in the causal interval [x, y] when x ≤ y. -/
theorem mem_causalInterval_right {C : Type*} [CausalSet C] {x y : C}
    (h : x ≤ y) : y ∈ causalInterval x y := by
  simp [causalInterval, Finset.mem_Icc, h]

/-- The causal volume is at least 1 when x ≤ y (the interval contains x). -/
theorem causalVolume_pos_of_le {C : Type*} [CausalSet C] {x y : C}
    (h : x ≤ y) : 0 < causalVolume x y := by
  unfold causalVolume
  apply Finset.card_pos.mpr
  exact ⟨x, mem_causalInterval_left h⟩

/-- The causal past is monotone: if x ≤ y, then past(x) ⊆ past(y). -/
theorem causalPast_mono {C : Type*} [CausalSet C] [Fintype C] [DecidableLE C]
    {x y : C} (h : x ≤ y) : causalPast x ⊆ causalPast y := by
  intro z hz
  simp only [causalPast, Finset.mem_filter, Finset.mem_univ, true_and] at hz ⊢
  exact le_trans hz h

/-- The causal future is monotone: if x ≤ y, then future(y) ⊆ future(x). -/
theorem causalFuture_mono {C : Type*} [CausalSet C] [Fintype C] [DecidableLE C]
    {x y : C} (h : x ≤ y) : causalFuture y ⊆ causalFuture x := by
  intro z hz
  simp only [causalFuture, Finset.mem_filter, Finset.mem_univ, true_and] at hz ⊢
  exact le_trans h hz

-- ============================================================
-- CONNECTION TO IT FROM BIT
-- ============================================================

/-- **Axiomatic placeholder Prop** for the statement of the causal set
    credo: given a causal set `C` and an ambient spacetime `M` with a
    faithful embedding, the causal order together with the cardinality-
    counting volume determines the Lorentzian metric on `M` up to
    isometry (Malament 1977 + volume-from-counting).

    Opaque (not defeq to `True`) so that the audit can distinguish this
    Mathlib-debt claim from content-free placeholders. Once Lorentzian
    differential geometry exists in Mathlib, unfold this opaque into
    the concrete Malament + volume statement and replace the axiom
    `order_plus_number_eq_geometry.placeholder` with a real proof. -/
opaque CausalSetDeterminesGeometry : Prop

/-- **Order + Number = Geometry** (the causal set credo).

The causal order ≤ determines conformal structure (by Malament's theorem).
The counting measure (cardinality) determines volume. Together they
determine the full Lorentzian metric.

Stated via the opaque placeholder `CausalSetDeterminesGeometry`
because formalizing Malament's theorem requires Lorentzian differential
geometry (not in Mathlib). When Mathlib lands that infrastructure,
unfold and prove. -/
axiom order_plus_number_eq_geometry : CausalSetDeterminesGeometry
  -- SORRY STATUS: Physical axiom (Malament 1977 + volume-from-counting)
  -- DIFFICULTY: Statement-only (needs Lorentzian manifold type)
  -- REFERENCE: Malament, J. Math. Phys. 18 (1977) 1399

/-- **Axiomatic placeholder Prop** for the Bekenstein bound on causal
    sets: a causal set faithfully embedded in a spacetime region of
    radius `R` and energy `E` has at most `exp (2πRE)` elements, i.e.
    `(Fintype.card C : ℝ) ≤ Real.exp (2 * Real.pi * R * E)` for the
    region's element type `C`.

    Opaque (not defeq to `True`) so that the audit can distinguish this
    Mathlib-debt claim from content-free placeholders. Stating the
    inequality concretely requires the notion of a causal set occupying
    a region of given radius and energy — a faithful-embedding type
    tying `C` to `(R, E)` that needs the same Lorentzian-geometry
    infrastructure as `CausalSetDeterminesGeometry`. Once that lands,
    unfold this opaque into the concrete cardinality bound and replace
    the axiom `bekenstein_constrains_causet_size` with a real proof. -/
opaque BekensteinConstrainsCausetSize : Prop

/-- The Bekenstein bound constrains causal set cardinality.

In a region of radius R and energy E, the number of causal set
elements n satisfies n ≤ exp(2πRE). This connects the Bekenstein
bound (BekensteinBound.lean) to causal set theory: local finiteness
IS the Bekenstein bound applied to spacetime itself.

Stated via the opaque placeholder `BekensteinConstrainsCausetSize`
(audit 2026-06-11): an earlier version was a `theorem` whose type
concluded only `0 < Real.exp (2 * Real.pi * R * E)` — bare positivity
of the exponential, with both hypotheses `0 < R`, `0 < E` unused and
no causal set or cardinality anywhere in the statement. The
opaque-Prop axiom is the same honest idiom as
`order_plus_number_eq_geometry` above: the claim is stated, visible
in `#print axioms`, and not falsely closed. -/
axiom bekenstein_constrains_causet_size : BekensteinConstrainsCausetSize
  -- SORRY STATUS: Physical axiom (Bekenstein 1981 applied to causal sets)
  -- DIFFICULTY: Statement-only (needs a region/embedding type tying C to (R, E))
  -- REFERENCE: Bekenstein, Phys. Rev. D 23 (1981) 287; Bombelli et al. (1987)


end PhysProof.Pregeometry
