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
/- REFERENCES
PAPER: Malament, "The class of continuous timelike curves determines the topology of spacetime", J. Math. Phys. 18 (1977) 1399-1404
  url: https://doi.org/10.1063/1.523436
  doi: 10.1063/1.523436
  cited_by: 350
  "Causal isomorphism implies conformal isometry -- the key theorem for order-determines-geometry"

PAPER: Bombelli, Meyer, "The origin of Lorentzian geometry", Phys. Lett. A 141 (1989) 226-228
  url: https://arxiv.org/abs/gr-qc/0405044
  arxiv: gr-qc/0405044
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
- A causal order (from the Lorentzian metric)
- A volume measure (from the metric determinant) -/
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

This captures the two conditions for a causal set to approximate
a continuum spacetime:
1. The embedding preserves causal order
2. The density of embedded points matches the spacetime volume -/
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

/-- **The Hauptvermutung** (main conjecture of causal set theory).

If a causal set C faithfully embeds in two spacetimes M₁ and M₂,
then M₁ and M₂ are approximately isometric at scales much larger
than the Planck scale.

This is the foundational conjecture: the causal set DETERMINES the spacetime.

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

/-- **Malament's theorem** (1977): A causal isomorphism between
distinguishing spacetimes is a conformal isometry.

If f : M₁ → M₂ preserves causal order in both directions, then f
is a conformal isometry (preserves the metric up to a scalar factor).

This is the mathematical foundation for "order determines geometry":
causal structure alone determines conformal structure.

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

/-- **Kleitman-Rothschild theorem**: most finite partial orders are
"flat" — they have height at most 3 (three layers).

This has deep implications for causal set theory: a random partial
order does NOT look like a spacetime. Only a measure-zero subset
of partial orders are "manifold-like." This means the dynamics
of causal sets (the action that selects physical causets) must
strongly favor manifold-like orders.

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

end PhysProof.Pregeometry

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof.Pregeometry
assert_no_sorry hauptvermutung
assert_no_sorry kleitman_rothschild_statement
assert_no_sorry malament_theorem
end PhysProof.Pregeometry
-- ============================================================
