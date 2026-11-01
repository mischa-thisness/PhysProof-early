/- @dashboard
id: sprinkling
label: Sprinkling Process
phase: 6
difficulty: medium
blocks: pregeometry_target
blockedBy: causal_set, causal_embedding
desc: Poisson sprinkling of causal sets into Lorentzian manifolds — the continuum-discrete bridge
relevance: Sprinkling is the fundamental bridge between causal sets and continuum spacetimes. A Poisson process sprinkles points into a Lorentzian manifold at density rho, inheriting the causal order. The resulting causal set faithfully represents the spacetime. This is how predictions are extracted from causal set theory and how the Benincasa-Dowker action is connected to the Einstein-Hilbert action.
diffRationale: Medium. The Sprinkling structure itself is straightforward. The key theorems (faithful embedding, dimension estimation) need probability theory that Mathlib partially supports.
ref: Bombelli-Lee-Meyer-Sorkin (1987), Myrheim (1978)
url: https://en.wikipedia.org/wiki/Causal_sets#Sprinkling
links:
  - Bombelli et al. 1987 | https://doi.org/10.1103/PhysRevLett.59.521 | paper
  - Myrheim 1978 | https://doi.org/10.17877/DE290R-9428 | paper
  - Surya, The causal set approach 2019 | https://doi.org/10.1007/s41114-019-0023-1 | paper
-/
/- NARRATIVE
Sprinkling is the fundamental bridge between causal sets (discrete) and Lorentzian
manifolds (continuum): a Poisson point process at density rho generates random spacetime
events whose causal order is inherited from the manifold. The resulting random partial
order is a causal set that, with high probability, faithfully represents the original
spacetime. This file records a deterministic finite Sprinkling skeleton, defines its
induced causal order, and proves reflexivity, transitivity, and antisymmetry. General
manifold expected counts and the generic-dimensional estimator remain opaque assumptions.
For every nondegenerate 1+1 Minkowski diamond, the actual volume-based Poisson construction
proves the 2D ordering-fraction statistics, including the finite-intensity correction.
The proposed generic formula is f(d) = Gamma(d+1)*Gamma(d/2)/(4*Gamma(3d/2)). Sprinkling is
essential for extracting predictions and proving the BD action's continuum limit.
-/

/- PLAIN
Imagine scattering poppy seeds at random across a tilted sheet, then for every pair asking whether
a marble could roll downhill from one seed to the other. This file's **sprinkling** does the
spacetime version: it drops points into a curved background and inherits a 'comes-before' order
from it (the green arrow), and the genuine proofs check that this order behaves sensibly — every
seed relates to itself, the relation chains along, two seeds that each precede the other must be
one seed, no two seeds share a spot, and any patch holds only finitely many seeds. For actual
Poisson samples in a 2D Minkowski diamond, the mean fraction of related pairs is now proved: it is
one half after conditioning on at least two points, with an explicit correction before
conditioning. Average counts on general manifolds and the generic dimension estimator remain named
assumptions (the dashed amber patch).
confidence: 72
breaks: the 'marble rolls downhill' arrow flattens lightcone causality into a single slope. The
proved 2D claim is statistical and uses an actual volume law; the finite Sprinkling skeleton
itself carries no probability measure.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <polygon points="16,36 58,24 68,50 26,60" stroke="var(--text2)"/>
  <circle cx="24" cy="46" r="1.8" fill="var(--text2)" stroke="var(--text2)"/>
  <circle cx="60" cy="36" r="1.8" fill="var(--text2)" stroke="var(--text2)"/>
  <circle cx="44" cy="52" r="1.8" fill="var(--text2)" stroke="var(--text2)"/>
  <circle cx="34" cy="42" r="2" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="54" cy="44" r="2" fill="var(--green)" stroke="var(--green)"/>
  <line x1="35.5" y1="42" x2="52" y2="44" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="52.5" y1="44" x2="47.5" y2="41.8" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="52.5" y1="44" x2="47.5" y2="46.4" stroke="var(--green)" stroke-width="2.4"/>
  <circle cx="42" cy="53" r="9" stroke="var(--amber)" stroke-dasharray="3 3"/>
</svg>
-/
/- REFERENCES
PAPER: Bombelli, Lee, Meyer, Sorkin, "Space-time as a causal set", Phys. Rev. Lett. 59 (1987) 521
  url: https://doi.org/10.1103/PhysRevLett.59.521
  doi: 10.1103/PhysRevLett.59.521
  cited_by: 1400
  "Foundational paper proposing causal sets and sprinkling as the kinematic framework"

PAPER: Myrheim, "Statistical geometry", CERN preprint TH-2538 (1978)
  url: https://doi.org/10.17877/DE290R-9428
  cited_by: 200
  "Early proposal for discrete spacetime from random sprinkling, precursor to Bombelli et al."
-/

import PhysProof.Linter
import PhysProof.Foundations.Pregeometry.CausalSet
import PhysProof.Foundations.Pregeometry.FaithfulEmbedding
import PhysProof.Foundations.Pregeometry.MyrheimMeyerPoisson
import Mathlib.Data.Finset.Basic
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

/-!
# Sprinkling: Poisson Process on Lorentzian Manifolds

A **sprinkling** is a Poisson point process on a Lorentzian manifold (M, g)
at density rho. It generates a random set of spacetime points whose:
- **Number** in any region of volume V is Poisson-distributed with mean rho * V
- **Causal relations** are inherited from the Lorentzian causal structure of M

The resulting random partial order is a causal set. The fundamental conjecture
(Hauptvermutung) says that this causal set, with high probability, faithfully
represents the original spacetime — meaning the discrete structure contains
all the information of the continuum geometry.

Sprinkling is essential for:
1. Extracting predictions from causal set theory (by comparing sprinkled
   observables to continuum physics)
2. Proving the BD action converges to scalar curvature (expectation over sprinklings)
3. Estimating the spacetime dimension from causal set data (Myrheim-Meyer estimator)

## Main definitions

* `Sprinkling` -- a Poisson sprinkling of points into a Lorentzian manifold
* `sprinklingCausalOrder` -- the induced causal order on sprinkled points
* `myrheimMeyerEstimator` -- dimension estimator from causal fraction

## Connection to It from Bit

Sprinkling is the bridge between "it" (continuum spacetime) and "bit"
(discrete causal relations). The random process generates bits (causal yes/no
for each pair), and from those bits the full spacetime geometry can be
reconstructed — Wheeler's thesis made operational.
-/

set_option autoImplicit false

namespace PhysProof.Pregeometry

-- ============================================================
-- SPRINKLING STRUCTURE
-- ============================================================

/-- A **sprinkling** of points into a Lorentzian manifold at density rho.

This axiomatizes the result of a Poisson point process on (M, g):
a finite collection of spacetime points with an embedding into M.

The full probabilistic construction (Poisson measure on the space of
locally finite point configurations) is beyond current Mathlib. We
axiomatize the key properties instead. -/
structure Sprinkling (M : LorentzianManifold) (density : ℝ) where
  /-- The type of sprinkled points -/
  Points : Type*
  /-- The points form a finite set -/
  [fintype : Fintype Points]
  /-- Points have decidable equality -/
  [deceq : DecidableEq Points]
  /-- The embedding of points into the manifold -/
  embed : Points → M.carrier
  /-- The embedding is injective (distinct sprinkled points are distinct spacetime events) -/
  embed_injective : Function.Injective embed
  /-- The density is positive -/
  density_pos : 0 < density

attribute [instance] Sprinkling.fintype Sprinkling.deceq

universe u

/-- **Inhabitation guard (session 905).** The one-point sprinkling: a single
sprinkled event placed at a chosen point `x` of the manifold, at any positive
density. It inhabits `Sprinkling M density` for every Lorentzian manifold `M`
that has a point and every `density > 0`, so the six theorems in this file that
quantify over `Sprinkling` are not vacuous — and the injectivity, reflexivity,
transitivity and antisymmetry they prove are exercised on a real (if tiny)
point set rather than on `PEmpty`.

HONESTLY degenerate: one point carries no Poisson statistics. It has no
expected count `density * volume`, no causal-fraction data, nothing the
Myrheim–Meyer estimator could read, and its injectivity is the subsingleton
case. It carries exactly the deterministic skeleton the structure actually
records (a finite, decidable point type with an injective embedding and a
positive density) and nothing the two opaque-Prop placeholders below promise.
The structure is EMPTY for `density ≤ 0` (field `density_pos`); the `hρ`
hypothesis is what makes the nonemptiness statement true rather than false.

No anonymous `⟨…⟩` / `.mk` witness of `Sprinkling` exists anywhere in the tree
(checked s905), so this is a fresh construction, not a lift. Named `def` rather
than `example` so the witness census sees a producer. -/
def trivialSprinkling (M : LorentzianManifold) (x : M.carrier)
    {density : ℝ} (hρ : 0 < density) : Sprinkling.{u} M density where
  Points := PUnit.{u + 1}
  embed := fun _ => x
  embed_injective := fun _ _ _ => Subsingleton.elim _ _
  density_pos := hρ

theorem sprinkling_nonempty (M : LorentzianManifold) (x : M.carrier)
    {density : ℝ} (hρ : 0 < density) : Nonempty (Sprinkling.{u} M density) :=
  ⟨trivialSprinkling M x hρ⟩

assert_no_sorry sprinkling_nonempty
assert_pure_kernel sprinkling_nonempty

-- ============================================================
-- INDUCED CAUSAL ORDER
-- ============================================================

/-- The causal order on sprinkled points, inherited from the manifold.

Point p causally precedes point q (p ≤ q) if and only if the
corresponding spacetime events are causally related in M:
M.causalOrder (embed p) (embed q). -/
def sprinklingCausalOrder {M : LorentzianManifold} {density : ℝ}
    (S : Sprinkling M density) (p q : S.Points) : Prop :=
  M.causalOrder (S.embed p) (S.embed q)

/-- The induced causal order is reflexive (from the manifold's causal reflexivity). -/
theorem sprinklingCausalOrder_refl {M : LorentzianManifold} {density : ℝ}
    (S : Sprinkling M density) (p : S.Points) :
    sprinklingCausalOrder S p p :=
  M.causal_refl _

/-- The induced causal order is transitive (from the manifold's causal transitivity). -/
theorem sprinklingCausalOrder_trans {M : LorentzianManifold} {density : ℝ}
    (S : Sprinkling M density) (p q r : S.Points)
    (hpq : sprinklingCausalOrder S p q) (hqr : sprinklingCausalOrder S q r) :
    sprinklingCausalOrder S p r :=
  M.causal_trans _ _ _ hpq hqr

/-- The induced causal order is antisymmetric (from the manifold's chronology). -/
theorem sprinklingCausalOrder_antisymm {M : LorentzianManifold} {density : ℝ}
    (S : Sprinkling M density) (p q : S.Points)
    (hpq : sprinklingCausalOrder S p q) (hqp : sprinklingCausalOrder S q p) :
    p = q := by
  have := M.causal_antisymm _ _ hpq hqp
  exact S.embed_injective this

-- ============================================================
-- KEY THEOREMS
-- ============================================================

/-- **Sprinkling produces a faithful embedding** (order-preserving
injection into the Lorentzian manifold).

The probabilistic faithfulness of sprinkling (the Hauptvermutung-style
claim that with probability 1 the sprinkled causal set captures the
manifold's geometry) requires Poisson process measure theory beyond
current Mathlib. Here we capture the deterministic skeleton already
guaranteed by the `Sprinkling` structure: the embedding is injective,
and the induced causal order on sprinkled points agrees with the
manifold's causal order on their images.

This is precisely the "order-preserving injection" half of the
faithful-embedding definition (cf. `FaithfulEmbedding`).

Reference: Bombelli et al. (1987), Section III.

Session 251: restructured from opaque-Prop wrapper
(`SprinklingIsFaithfulHolds.placeholder`) -- a silent
axiom-discharge -- to a real, provable statement. Genuine proof
(not sorry) exposing the structural invariants of `Sprinkling`. -/
theorem sprinklingIsFaithful {M : LorentzianManifold} {density : ℝ}
    (S : Sprinkling M density) :
    Function.Injective S.embed ∧
      ∀ (p q : S.Points),
        sprinklingCausalOrder S p q ↔ M.causalOrder (S.embed p) (S.embed q) :=
  ⟨S.embed_injective, fun _ _ => Iff.rfl⟩

/-- Opaque placeholder for Poisson expected-count property. -/
opaque SprinklingExpectedCountHolds : Prop
axiom SprinklingExpectedCountHolds.placeholder : SprinklingExpectedCountHolds

/-- **Expected count**: `E[|S ∩ region|] = density * volume(region)`.

Upgraded (session 244) from `True := by trivial` to opaque
`SprinklingExpectedCountHolds`. -/
theorem sprinklingExpectedCount : SprinklingExpectedCountHolds :=
  SprinklingExpectedCountHolds.placeholder
  -- SORRY STATUS: Expected count = density * volume
  -- REFERENCE: Any probability textbook; Surya (2019), Section 2

/-- **Sprinkling local finiteness**: for any sprinkling, any region
of the ambient spacetime contains only finitely many sprinkled points.

Formally: the preimage of any set in `M.carrier` under the sprinkling
embedding is finite. This follows immediately from `Sprinkling.Points`
being a `Fintype` (finiteness is built into the structure), but stating
it explicitly exposes the invariant for downstream use.

Reference: Bombelli et al. (1987); Surya (2019), Section 2.

Session 251: restructured from opaque-Prop wrapper
(`SprinklingLocallyFiniteHolds.placeholder`) -- a silent
axiom-discharge -- to a real, provable statement. The proof is genuine
(not a sorry). -/
theorem sprinklingLocallyFinite {M : LorentzianManifold} {density : ℝ}
    (S : Sprinkling M density) (region : Set M.carrier) :
    Set.Finite {p : S.Points | S.embed p ∈ region} :=
  Set.toFinite _

-- ============================================================
-- MYRHEIM-MEYER DIMENSION ESTIMATOR
-- ============================================================

/-- The **Myrheim-Meyer dimension estimator**: the spacetime dimension
can be recovered from the fraction of causally related pairs.

For a sprinkling into d-dimensional Minkowski spacetime, the fraction
of pairs (p, q) that are causally related (p ≤ q or q ≤ p) converges
to a known function f(d):

  f(d) = Gamma(d+1) * Gamma(d/2) / (4 * Gamma(3d/2))

normalised as ⟨C₂⟩/⟨N⟩² (expected related pairs over N²), i.e. HALF the
ordering fraction ⟨R⟩/C(N,2) at large N:

For d = 2: f(2) = Γ(3)Γ(1)/(4Γ(3)) = 1/4   (ordering fraction 1/2 — `myrheimMeyer_2d`)
For d = 4: f(4) = Γ(5)Γ(2)/(4Γ(6)) = 1/20  (ordering fraction 1/10)

(Session 889: the two values previously printed here — `1/2` and `≈ 0.064` —
contradicted the formula on the line above; corrected. The chain-abundance
estimator `d!(d−2)!/(4(2d−2)!)` of `Validation/QuantumGravity/MyrheimMeyerTest.lean`
(`mmRatio`) is a DIFFERENT estimator: 1/4 at d = 2, 1/60 at d = 4. No lock is
possible against this theorem — its statement is an opaque placeholder Prop.)

By measuring the causal fraction in a sprinkled causet and inverting
f(d), one recovers the dimension.

Upgraded (session 244) to opaque `MyrheimMeyerDimensionHolds`. -/
opaque MyrheimMeyerDimensionHolds : Prop
axiom MyrheimMeyerDimensionHolds.placeholder : MyrheimMeyerDimensionHolds

theorem myrheimMeyerDimension : MyrheimMeyerDimensionHolds :=
  MyrheimMeyerDimensionHolds.placeholder
  -- SORRY STATUS: Myrheim-Meyer dimension estimator
  -- DIFFICULTY: Hard (needs Gamma function asymptotics + probability)
  -- REFERENCE: Myrheim (1978); Reid (2003); Surya (2019), Section 5

open MeasureTheory
open scoped NNReal ENNReal
open MyrheimMeyerTwoDimensional (Event Precedes)
open MyrheimMeyerDiamondTransport (Diamond)

/-- Concrete statistical specification for every nondegenerate 1+1-dimensional
Minkowski causal diamond. The law is the constructed normalized ambient volume,
not an arbitrary finite `Sprinkling` skeleton.

Two independent points are comparable with probability one half. A fixed iid
sample of at least two points has mean ordering fraction one half. For an actual
Poisson sample, the mean pair count is `r²/4`, the unconditional mean fraction
includes the empty/singleton correction, and conditioning on at least two points
at positive intensity gives mean one half.

This explicitly refines the former nullary opaque predicate. It does not assert
an equivalence to the inaccessible old predicate, a fixed realized fraction,
a generic-dimensional formula, or estimator convergence. -/
def MyrheimMeyer2dHolds : Prop :=
  ∀ D : Diamond,
    (D.law.prod D.law) {p | Precedes p.1 p.2 ∨ Precedes p.2 p.1} = 1/2 ∧
    (∀ n : ℕ, 2 ≤ n →
      (∫ ω, Diamond.causalFraction ω ∂D.iidLaw n) = 1/2) ∧
    (∀ r : ℝ≥0,
      (∫ ω, MyrheimMeyerPoisson.pairCount ω ∂MyrheimMeyerPoisson.poissonLaw D r) =
        (r:ℝ)^2/4) ∧
    (∀ r : ℝ≥0,
      (∫ ω, MyrheimMeyerPoisson.fraction ω ∂MyrheimMeyerPoisson.poissonLaw D r) =
        (1-Real.exp (-(r:ℝ))*(1+r))/2) ∧
    (∀ r : ℝ≥0, 0 < r →
      (∫ ω, MyrheimMeyerPoisson.fraction ω ∂ProbabilityTheory.cond
        (MyrheimMeyerPoisson.poissonLaw D r)
        (Set.Ici 2 ×ˢ (Set.univ : Set (ℕ → Event)))) = 1/2)

/-- Compatibility name for the proved concrete specification; no axiom remains
at this name. The proof is built from the actual diamond and Poisson laws. -/
theorem MyrheimMeyer2dHolds.placeholder : MyrheimMeyer2dHolds := by
  intro D
  exact ⟨D.law_comparable, D.expected_causalFraction,
    MyrheimMeyerPoisson.expected_pairCount D, MyrheimMeyerPoisson.expected_fraction D,
    fun r hr => MyrheimMeyerPoisson.expected_fraction_conditioned D hr⟩

/-- The 2D ordering fraction equals one half in the proved statistical senses:
iid pair probability, mean at fixed size at least two, and mean for the actual
Poisson process conditional on at least two points. The unconditional correction
is part of the same statement. Individual realized fractions need not be half. -/
theorem myrheimMeyer_2d : MyrheimMeyer2dHolds :=
  MyrheimMeyer2dHolds.placeholder

/-- Every finite intensity has unconditional mean strictly below one half. -/
theorem myrheimMeyer_2d_finite_poisson_bias (D : Diamond) (r : ℝ≥0) :
    (∫ ω, MyrheimMeyerPoisson.fraction ω ∂MyrheimMeyerPoisson.poissonLaw D r) < 1/2 :=
  MyrheimMeyerPoisson.unconditional_fraction_lt_half D r

/-- Every actual diamond has concrete two-point realizations with fractions one
and zero; these disprove a pointwise reading of the former prose. -/
theorem myrheimMeyer_2d_realized_controls (D : Diamond) :
    Diamond.causalFraction (D.sampleMap MyrheimMeyerTwoDimensional.timelikeSample) = 1 ∧
    Diamond.causalFraction (D.sampleMap MyrheimMeyerTwoDimensional.spacelikeSample) = 0 :=
  D.finite_sample_control

#check MyrheimMeyer2dHolds
#check myrheimMeyer_2d
example :
    Diamond.causalFraction (MyrheimMeyerDiamondTransport.tiltedDiamond.sampleMap
      MyrheimMeyerTwoDimensional.timelikeSample) = 1 :=
  (myrheimMeyer_2d_realized_controls MyrheimMeyerDiamondTransport.tiltedDiamond).1

assert_pure_kernel MyrheimMeyer2dHolds
assert_pure_kernel MyrheimMeyer2dHolds.placeholder
assert_pure_kernel myrheimMeyer_2d
assert_pure_kernel myrheimMeyer_2d_finite_poisson_bias
assert_pure_kernel myrheimMeyer_2d_realized_controls
#print axioms MyrheimMeyer2dHolds.placeholder
#print axioms myrheimMeyer_2d
#print axioms myrheimMeyer_2d_finite_poisson_bias
#print axioms myrheimMeyer_2d_realized_controls

end PhysProof.Pregeometry

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof.Pregeometry
assert_no_sorry myrheimMeyerDimension
assert_no_sorry myrheimMeyer_2d
assert_no_sorry sprinklingExpectedCount
end PhysProof.Pregeometry
-- ============================================================
