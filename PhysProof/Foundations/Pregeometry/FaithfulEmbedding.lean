/- @dashboard
id: causal_embedding
label: Faithful Embedding
phase: 6
difficulty: hard
blocks: sprinkling, pregeometry_target
blockedBy: causal_set
desc: Embedding causal sets in Lorentzian manifolds — Hauptvermutung statement
relevance: A causal set is physically meaningful only if it can faithfully embed in a Lorentzian manifold — order-preserving, with element density matching spacetime volume. The Hauptvermutung (main conjecture) says this embedding is essentially unique, meaning the causet determines the spacetime. Malament's theorem (1977) shows causal isomorphism implies conformal isometry.
diffRationale: Hard. Requires axiomatized Lorentzian manifold (no Mathlib support). Definitions are clean but theorems need Lorentzian causality theory.
ref: Malament (1977), Bombelli-Meyer (2004)
url: https://en.wikipedia.org/wiki/Causal_sets
links:
  - Malament's theorem 1977 | https://doi.org/10.1063/1.523436 | paper
  - Bombelli & Meyer, Origin of Lorentzian geometry (2004) | https://arxiv.org/abs/gr-qc/0405044 | paper
  - Hauptvermutung (causal sets) | https://en.wikipedia.org/wiki/Causal_sets#The_Hauptvermutung | wiki
-/
/- NARRATIVE
A causal set is physically meaningful only if it can be faithfully embedded into a
Lorentzian manifold -- order-preserving and with element density matching the spacetime
volume in Planck units. This file axiomatizes Lorentzian manifolds (since Mathlib lacks
Lorentzian geometry) and defines FaithfulEmbedding as an injective, order-preserving map
from a CausalSet into a LorentzianManifold. The central conjecture is the Hauptvermutung:
a faithful embedding, if it exists, determines the spacetime up to approximate isometry.
Malament's theorem (1977) -- that causal isomorphism implies conformal isometry --
provides the mathematical foundation. Together with volume counting, this gives the
"order + number = geometry" principle that underlies the entire pregeometry program.
-/

/- PLAIN
Picture a giant chart that records only which historical events could have influenced which others -- pure before-and-after arrows, with no dates or distances. Causal set theory bets that this bare order skeleton (plus a head-count of events) is enough to rebuild the full smooth shape of spacetime. This file writes down the rulebook for slotting such a chart into a continuous causal space (drawn here as a light cone) so every arrow lines up -- a **faithful embedding**, the green order-chain threading the cone. It also pins up three celebrated claims about that rebuild, but records the hardest ones as labeled IOUs (the amber rings) rather than actually proving them here.
confidence: 64
breaks: The cone stands in for a full Lorentzian manifold, and the volume/head-count half of faithfulness is neither drawn nor enforced in the actual definition -- only the order-preserving half is real.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="38" y1="66" x2="16" y2="20" stroke="var(--text2)"/>
  <line x1="38" y1="66" x2="60" y2="20" stroke="var(--text2)"/>
  <path d="M16 20 Q38 12 60 20" stroke="var(--text2)"/>
  <line x1="38" y1="58" x2="35" y2="47" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="35" y1="47" x2="40" y2="36" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="40" y1="36" x2="38" y2="25" stroke="var(--green)" stroke-width="2.4"/>
  <circle cx="38" cy="58" r="2.8" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="35" cy="47" r="2.8" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="40" cy="36" r="2.8" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="38" cy="25" r="2.8" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="70" cy="26" r="3.4" stroke="var(--amber)"/>
  <circle cx="70" cy="42" r="3.4" stroke="var(--amber)"/>
  <circle cx="70" cy="58" r="3.4" stroke="var(--amber)"/>
</svg>
-/
/- REFERENCES
PAPER: Malament, "The class of continuous timelike curves determines the topology of spacetime", J. Math. Phys. 18 (1977) 1399-1404
  url: https://doi.org/10.1063/1.523436
  doi: 10.1063/1.523436
  cited_by: 350
  "Causal isomorphism implies conformal isometry -- the key theorem for order-determines-geometry"

PAPER: Bombelli, Meyer, "The origin of Lorentzian geometry", Phys. Lett. A 141 (1989) 226-228
  url: https://doi.org/10.1016/0375-9601(89)90474-X
  doi: 10.1016/0375-9601(89)90474-X
  cited_by: 80
  "Addresses uniqueness of faithful embeddings for causal sets"

PAPER: Hawking, King, McCarthy, "A new topology for curved space-time which incorporates the causal, differential, and conformal structures", J. Math. Phys. 17 (1976) 174-181
  url: https://doi.org/10.1063/1.522874
  doi: 10.1063/1.522874
  cited_by: 250
  "Proves causal structure determines conformal structure under strong causality"
-/
import PhysProof.Linter
import PhysProof.Foundations.Pregeometry.CausalSet
import PhysProof.Util.AssertPureKernel
import Mathlib.Data.Set.Card
import Mathlib.Util.AssertNoSorry
/-!
# Faithful Embedding of Causal Sets

Defines what it means for a causal set to faithfully embed in a spacetime:
1. Order-preserving: x ≤ y iff f(x) ∈ J⁻(f(y))
2. Volume-preserving: |C ∩ region| ≈ Vol(region) / l_P^d

The Hauptvermutung (main conjecture) of causal set theory states that
a faithful embedding, if it exists, determines the spacetime up to
approximate isometry at scales much larger than the Planck scale.

## Physics context

Malament's theorem (1977) proved that a causal isomorphism between
spacetimes implies a conformal isometry. This means the causal order
ALONE determines the metric up to a conformal factor. Adding volume
information (from element counting) fixes the conformal factor.
Together: order + number = geometry.
-/



set_option autoImplicit false

namespace PhysProof.Pregeometry

-- ============================================================
-- AXIOMATIZED LORENTZIAN MANIFOLD
-- ============================================================

/-- An axiomatized Lorentzian manifold.

Mathlib does not have Lorentzian geometry, so we axiomatize the
properties needed for causal set embedding. This structure captures:
- A carrier type (spacetime points)
- A dimension
- A causal order (a stand-in for the order a Lorentzian metric would
  induce; the structure has no metric field, so the order is a bare
  partial order)
- A volume function on subsets (nonnegative, not derived from any
  metric) -/
structure LorentzianManifold where
  /-- The underlying set of spacetime points -/
  carrier : Type*
  /-- Spacetime dimension -/
  dim : ℕ
  /-- Causal order: x ≤ y means x is in the causal past of y -/
  causalOrder : carrier → carrier → Prop
  /-- Volume measure on subsets -/
  volume : Set carrier → ℝ
  /-- Causal order is reflexive -/
  causal_refl : ∀ x, causalOrder x x
  /-- Causal order is antisymmetric (chronology condition) -/
  causal_antisymm : ∀ x y, causalOrder x y → causalOrder y x → x = y
  /-- Causal order is transitive -/
  causal_trans : ∀ x y z, causalOrder x y → causalOrder y z → causalOrder x z
  /-- Volume is non-negative -/
  volume_nonneg : ∀ S, 0 ≤ volume S

/-- A faithful embedding of a causal set into a Lorentzian manifold.

Causal set theory requires two conditions for a causal set to approximate
a continuum spacetime:
1. The embedding preserves causal order
2. The density of embedded points matches the spacetime volume

Only condition 1 is encoded here: the fields are `map`, `injective`
and `order_preserving` (the map preserves and reflects the causal
order). Condition 2 is not a field of this structure;
`VolumeFaithfulEmbedding` below adds it. -/
structure FaithfulEmbedding (C : Type*) [CausalSet C] (M : LorentzianManifold) where
  /-- The embedding map -/
  map : C → M.carrier
  /-- The map is injective (distinct causet elements map to distinct spacetime points) -/
  injective : Function.Injective map
  /-- Order-preserving: x ≤ y in C iff map(x) causally precedes map(y) in M -/
  order_preserving : ∀ x y, x ≤ y ↔ M.causalOrder (map x) (map y)

-- ============================================================
-- KEY THEOREM STATEMENTS
-- ============================================================

/-- Opaque placeholder for the Hauptvermutung. -/
opaque HauptvermutungHolds (C : Type*) [CausalSet C]
    (M₁ M₂ : LorentzianManifold) : Prop
axiom HauptvermutungHolds.placeholder (C : Type*) [CausalSet C]
    (M₁ M₂ : LorentzianManifold) : HauptvermutungHolds C M₁ M₂

/-- **Hauptvermutung placeholder** (main conjecture of causal set
theory; open, not proved).

Intended content: if a causal set C faithfully embeds in two spacetimes
M₁ and M₂, then M₁ and M₂ are approximately isometric at scales much
larger than the Planck scale, i.e. the causal set determines the
spacetime.

The Lean statement does not encode this. `HauptvermutungHolds C M₁ M₂`
is an opaque `Prop` with no stated content; it is assumed for every
`C`, `M₁`, `M₂` by the axiom `HauptvermutungHolds.placeholder`, which
the body applies. The embedding arguments `_e₁` and `_e₂` are unused,
so the theorem is not conditional on them. The axiom is listed in
`frontierResearchItems`.

Upgraded (session 243) from `True := by trivial` to opaque
`HauptvermutungHolds`. -/
theorem hauptvermutung (C : Type*) [CausalSet C]
    (M₁ M₂ : LorentzianManifold)
    (_e₁ : FaithfulEmbedding C M₁) (_e₂ : FaithfulEmbedding C M₂) :
    HauptvermutungHolds C M₁ M₂ :=
  HauptvermutungHolds.placeholder C M₁ M₂
  -- SORRY STATUS: Hauptvermutung (main conjecture, not proved in physics)
  -- DIFFICULTY: Open research problem
  -- REFERENCE: Bombelli & Meyer, "Origin of Lorentzian geometry" (2004)

/-- Opaque placeholder for Malament's theorem (causal iso → conformal iso). -/
opaque MalamentTheoremHolds (M₁ M₂ : LorentzianManifold)
    (f : M₁.carrier → M₂.carrier) : Prop
axiom MalamentTheoremHolds.placeholder (M₁ M₂ : LorentzianManifold)
    (f : M₁.carrier → M₂.carrier) : MalamentTheoremHolds M₁ M₂ f

/-- **Malament's theorem placeholder** (Malament 1977; not proved here).

Intended content: a causal isomorphism between distinguishing
spacetimes is a conformal isometry. If f : M₁ → M₂ preserves causal
order in both directions, then f pulls the metric back to a positive
conformal factor (a function) times the original metric, so causal
structure alone determines conformal structure.

The Lean statement does not encode this (`LorentzianManifold` has no
metric field). `MalamentTheoremHolds M₁ M₂ f` is an opaque `Prop` with
no stated content; it is assumed for every map `f` by the axiom
`MalamentTheoremHolds.placeholder`, which the body applies. The
hypotheses `_hbij` and `_hord` are unused, so the theorem is not
conditional on them. The axiom is listed in `frontierResearchItems`.

Upgraded (session 243) from `True := by trivial` to opaque
`MalamentTheoremHolds`. -/
theorem malament_theorem (M₁ M₂ : LorentzianManifold)
    (f : M₁.carrier → M₂.carrier)
    (_hbij : Function.Bijective f)
    (_hord : ∀ x y, M₁.causalOrder x y ↔ M₂.causalOrder (f x) (f y)) :
    MalamentTheoremHolds M₁ M₂ f :=
  MalamentTheoremHolds.placeholder M₁ M₂ f
  -- SORRY STATUS: Malament's theorem (causal iso ⟹ conformal iso)
  -- DIFFICULTY: Very hard (needs Lorentzian differential geometry)
  -- REFERENCE: Malament, J. Math. Phys. 18 (1977) 1399

/-- Opaque placeholder for Kleitman-Rothschild "most finite posets have
    height ≤ 3". -/
opaque KleitmanRothschildHolds (n : ℕ) : Prop
axiom KleitmanRothschildHolds.placeholder (n : ℕ) : KleitmanRothschildHolds n

/-- **Kleitman-Rothschild placeholder** (Kleitman & Rothschild 1975;
not proved here).

Intended content: most finite partial orders are "flat" — they have
height at most 3 (three layers). Background: for causal set theory this
means a random partial order does not look like a spacetime, so the
dynamics of causal sets (the action that selects physical causets) must
strongly favor manifold-like orders.

The Lean statement does not encode this. `KleitmanRothschildHolds n` is
an opaque `Prop` with no stated content; it is assumed for every `n`,
including `n = 0`, by the axiom `KleitmanRothschildHolds.placeholder`,
which the body applies. The hypothesis `_hn` is unused. The axiom is
listed in `frontierResearchItems`.

Upgraded (session 243) from `True := by trivial` to opaque
`KleitmanRothschildHolds`. -/
theorem kleitman_rothschild_statement {n : ℕ} (_hn : 0 < n) :
    KleitmanRothschildHolds n :=
  KleitmanRothschildHolds.placeholder n
  -- SORRY STATUS: Kleitman-Rothschild theorem
  -- DIFFICULTY: Hard (combinatorial, needs poset counting)
  -- REFERENCE: Kleitman & Rothschild, Trans. AMS 205 (1975) 205-220

/-- A faithful embedding preserves the order relation. -/
theorem faithful_order_preserving {C : Type*} [CausalSet C]
    {M : LorentzianManifold} (e : FaithfulEmbedding C M)
    {x y : C} (h : x ≤ y) : M.causalOrder (e.map x) (e.map y) :=
  (e.order_preserving x y).mp h

/-- A faithful embedding reflects the order relation. -/
theorem faithful_order_reflecting {C : Type*} [CausalSet C]
    {M : LorentzianManifold} (e : FaithfulEmbedding C M)
    {x y : C} (h : M.causalOrder (e.map x) (e.map y)) : x ≤ y :=
  (e.order_preserving x y).mpr h

-- ============================================================
-- THE NUMBER HALF: counting density (session 859)
-- ============================================================

/-! ### Order + number = geometry

Three places in this file name a volume condition — the module
docstring ("2. Volume-preserving: |C ∩ region| ≈ Vol(region) / l_P^d"),
the `@dashboard` relevance line ("with element density matching spacetime
volume"), and the `FaithfulEmbedding` docstring's own clause 2. The
structure carries **no such field**: `map`, `injective`,
`order_preserving`, and nothing else.

That gap is not cosmetic. Bombelli-Lee-Meyer-Sorkin's programme is
*order + number = geometry*: Malament's theorem gives the conformal
class from the order alone, and the **element count** supplies the
conformal factor. A `FaithfulEmbedding` therefore formalises exactly
half of causal-set theory — which is why a target spacetime whose volume
vanishes identically satisfies it, and why the s440 closure of
`bits_to_geometry_unconditional` (`Targets/PregeometryTarget.lean`) could
close with `volume := fun _ => 0`.

The definitions below add the missing half at the resolution the
placeholder `LorentzianManifold` can express, and make the s440
degeneracy a theorem rather than a docstring warning
(`floorSpacetime_no_volumeFaithfulEmbedding`). -/

/-- A **volume-faithful** embedding: order-preserving *and*
counting-density-matching.

The added field is the number half of "order + number = geometry": the
spacetime volume of an embedded Alexandrov set `[x,y]` equals that
interval's causal-set element count `causalVolume x y`, i.e. unit
density in Planck units. This is the condition
`FaithfulEmbedding`'s docstring names and its type omits.

Not the Hauptvermutung and not Sorkin sprinkling — those need a smooth
Lorentzian metric (charter Layer 7). This is the strongest density
statement the placeholder `LorentzianManifold` can carry. -/
structure VolumeFaithfulEmbedding (C : Type*) [CausalSet C]
    (M : LorentzianManifold) extends FaithfulEmbedding C M where
  /-- Order + number = geometry: an embedded causal interval's spacetime
  volume is its element count (unit density, Planck units). -/
  interval_volume : ∀ x y : C,
    M.volume (toFaithfulEmbedding.map '' Set.Icc x y) = (causalVolume x y : ℝ)

/-- The **counting-measure spacetime** over a causal set: the causet
carrying its own causal order, with the volume of a region defined as
the number of causet elements it contains.

No smooth structure — but a genuinely non-degenerate volume, and the
minimal object realising "order + number = geometry". -/
noncomputable def countingSpacetime (C : Type) [CausalSet C] : LorentzianManifold where
  carrier := C
  dim := 4
  causalOrder := (· ≤ ·)
  volume := fun S => (S.ncard : ℝ)
  causal_refl := le_refl
  causal_antisymm := fun _ _ => le_antisymm
  causal_trans := fun _ _ _ => le_trans
  volume_nonneg := fun _ => Nat.cast_nonneg _

/-- The **s440 floor witness**, named.

`bits_to_geometry_unconditional` closes by exhibiting exactly this
manifold — the causal set relabelled, with `volume ≡ 0` — embedded by
the identity. Naming it is what lets the vacuity note become the
theorem `floorSpacetime_no_volumeFaithfulEmbedding`; an anonymous
witness inside a proof term cannot be quantified over. -/
def floorSpacetime (C : Type) [CausalSet C] : LorentzianManifold where
  carrier := C
  dim := 4
  causalOrder := (· ≤ ·)
  volume := fun _ => 0
  causal_refl := le_refl
  causal_antisymm := fun _ _ => le_antisymm
  causal_trans := fun _ _ _ => le_trans
  volume_nonneg := fun _ => le_refl _

/-- The identity embedding of a causal set into its floor spacetime —
the witness `bits_to_geometry_unconditional` actually uses. -/
def floorEmbedding (C : Type) [CausalSet C] :
    FaithfulEmbedding C (floorSpacetime C) where
  map := id
  injective := Function.injective_id
  order_preserving := fun _ _ => Iff.rfl

/-- **Every causal set embeds volume-faithfully into its own
counting-measure spacetime.**

The identity map is order-preserving by construction; the counting
measure reproduces `causalVolume` on every Alexandrov set because
`Set.Icc x y` is the coercion of the finite `Finset.Icc x y`. This is
the honest strengthening of the s440 closure: the same existence claim,
now carrying the density condition. -/
noncomputable def countingEmbedding (C : Type) [CausalSet C] :
    VolumeFaithfulEmbedding C (countingSpacetime C) where
  map := id
  injective := Function.injective_id
  order_preserving := fun _ _ => Iff.rfl
  interval_volume := by
    intro x y
    show ((id '' Set.Icc x y).ncard : ℝ) = (causalVolume x y : ℝ)
    rw [Set.image_id, ← Finset.coe_Icc, Set.ncard_coe_finset]
    rfl

/-- **The floor witness carries no volume-faithful embedding.**

For any inhabited causal set, a target whose volume vanishes identically
fails the density condition on the singleton interval `[x,x]`, whose
element count is 1. So `floorSpacetime` satisfies `FaithfulEmbedding`
(the order half is all that type asks for) and provably fails
`VolumeFaithfulEmbedding` — the s647 vacuity note for
`bits_to_geometry_unconditional`, promoted from prose to a
machine-checked separation. -/
theorem zeroVolume_no_volumeFaithfulEmbedding {C : Type*} [CausalSet C] (x : C)
    (M : LorentzianManifold) (hzero : ∀ S, M.volume S = 0) :
    IsEmpty (VolumeFaithfulEmbedding C M) := by
  constructor
  intro e
  have h := e.interval_volume x x
  rw [hzero] at h
  have hone : causalVolume x x = 1 := by
    simp [causalVolume, causalInterval]
  rw [hone] at h
  norm_num at h

/-- The separation, specialised to the named s440 witness. -/
theorem floorSpacetime_no_volumeFaithfulEmbedding (C : Type) [CausalSet C] (x : C) :
    IsEmpty (VolumeFaithfulEmbedding C (floorSpacetime C)) :=
  zeroVolume_no_volumeFaithfulEmbedding x _ (fun _ => rfl)

/-- A **two-event antichain spacetime**: two causally unrelated events,
carrying the counting measure, hence total volume 2.

The minimal geometry in which locality has anything to say — a single
point admits no spacelike pair, so no algebra of observables localised
in causally disjoint regions can be non-trivial there. -/
noncomputable def spacelikePairSpacetime : LorentzianManifold where
  carrier := Bool
  dim := 4
  causalOrder := (· = ·)
  volume := fun S => (S.ncard : ℝ)
  causal_refl := fun _ => rfl
  causal_antisymm := fun _ _ h _ => h
  causal_trans := fun _ _ _ h₁ h₂ => h₁.trans h₂
  volume_nonneg := fun _ => Nat.cast_nonneg _

/-- The **s440 point witness**, named: `gravity_to_matter_unconditional`
closes by exhibiting this one-point spacetime with `volume ≡ 0`. -/
def pointSpacetime : LorentzianManifold.{0} where
  carrier := PUnit.{1}
  dim := 4
  causalOrder := fun _ _ => True
  volume := fun _ => 0
  causal_refl := fun _ => trivial
  causal_antisymm := fun _ _ _ _ => Subsingleton.elim _ _
  causal_trans := fun _ _ _ _ _ => trivial
  volume_nonneg := fun _ => le_refl _

/-- The antichain spacetime has a genuine spacelike pair. -/
theorem spacelikePairSpacetime_has_spacelike_pair :
    ∃ x y : spacelikePairSpacetime.carrier,
      ¬ spacelikePairSpacetime.causalOrder x y ∧
      ¬ spacelikePairSpacetime.causalOrder y x :=
  ⟨true, false, by simp [spacelikePairSpacetime], by simp [spacelikePairSpacetime]⟩

/-- The antichain spacetime has strictly positive total volume. -/
theorem spacelikePairSpacetime_volume_pos :
    0 < spacelikePairSpacetime.volume Set.univ := by
  show (0 : ℝ) < ((Set.univ : Set Bool).ncard : ℝ)
  rw [Set.ncard_univ]
  simp

/-- **The point witness has no spacelike pair** — everything causally
precedes everything, because there is only one event. The s647 vacuity
note for `gravity_to_matter_unconditional`, as a theorem. -/
theorem pointSpacetime_no_spacelike_pair :
    ¬ ∃ x y : pointSpacetime.carrier,
        ¬ pointSpacetime.causalOrder x y ∧ ¬ pointSpacetime.causalOrder y x := by
  rintro ⟨x, y, hxy, -⟩
  exact hxy trivial

/-- **The point witness has zero total volume** — the second half of the
same degeneracy. -/
theorem pointSpacetime_volume_zero : pointSpacetime.volume Set.univ = 0 := rfl

end PhysProof.Pregeometry

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof.Pregeometry
assert_no_sorry hauptvermutung
assert_no_sorry kleitman_rothschild_statement
assert_no_sorry malament_theorem
-- s859: the number half of order + number = geometry.
assert_pure_kernel countingEmbedding
assert_pure_kernel zeroVolume_no_volumeFaithfulEmbedding
assert_pure_kernel floorSpacetime_no_volumeFaithfulEmbedding
assert_pure_kernel spacelikePairSpacetime_has_spacelike_pair
assert_pure_kernel spacelikePairSpacetime_volume_pos
assert_pure_kernel pointSpacetime_no_spacelike_pair
assert_pure_kernel pointSpacetime_volume_zero
end PhysProof.Pregeometry
-- ============================================================
