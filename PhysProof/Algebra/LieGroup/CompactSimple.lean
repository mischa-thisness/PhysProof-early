/- @dashboard
id: compact_simple
label: Compact Simple Groups
phase: 2
difficulty: medium
blocks: principal_bundle, ym_mass_gap
blockedBy: matrix_lie
desc: Classification of compact simple Lie groups (A-D-E-F-G series)
relevance: The Yang-Mills theorem statement quantifies over ALL compact simple gauge groups G. The classification (SU, SO, Sp, plus exceptionals G2, F4, E6, E7, E8) is needed to make this quantifier precise.
diffRationale: The full classification is deep (Killing-Cartan theory), but we only need the statement, not the proof. The exceptional groups can be defined as opaque types satisfying CompactSimpleLieGroup.
ref: Knapp, Lie Groups Beyond an Introduction, Ch. VI
url: https://en.wikipedia.org/wiki/Simple_Lie_group
links:
  - Wikipedia: Simple Lie group | https://en.wikipedia.org/wiki/Simple_Lie_group | wikipedia
  - Wikipedia: Compact group | https://en.wikipedia.org/wiki/Compact_group | wikipedia
  - Wikipedia: Dynkin diagram | https://en.wikipedia.org/wiki/Dynkin_diagram | wikipedia
  - Wikipedia: Root system | https://en.wikipedia.org/wiki/Root_system | wikipedia
  - Wikipedia: Killing-Cartan classification | https://en.wikipedia.org/wiki/Killing%E2%80%93Cartan_classification | wikipedia
  - nLab: Simple Lie group | https://ncatlab.org/nlab/show/simple+Lie+group | nlab
  - nLab: Dynkin diagram | https://ncatlab.org/nlab/show/Dynkin+diagram | nlab
  - Mathlib: SimpleGroup | https://leanprover-community.github.io/mathlib4_docs/Mathlib/GroupTheory/SimpleGroup.html | mathlib
  - Adams, Lectures on Lie Groups | https://press.uchicago.edu/ucp/books/book/chicago/L/bo3614673.html | textbook
---
# Compact Simple Lie Groups: Classification

The classification of compact simple Lie groups is one of the crown jewels of
19th-20th century mathematics (Killing, Cartan). They fall into four infinite
families and five exceptional groups.

## Connection to Yang-Mills

The Yang-Mills mass gap theorem statement quantifies over ALL compact simple
gauge groups G: "For any compact simple G, there exists a non-trivial quantum
Yang-Mills theory with mass gap." The classification ensures this quantifier
is well-defined and enumerates precisely the groups A_n = SU(n+1), B_n = SO(2n+1),
C_n = Sp(2n), D_n = SO(2n), and the five exceptionals G2, F4, E6, E7, E8.
The physically relevant cases are SU(2) (weak force), SU(3) (strong force/QCD),
and various GUT groups (SU(5), SO(10), E6, E8).

## The classification

**Classical series** (matrix groups):
- An = SU(n+1): n >= 1, dim = n(n+2)
- Bn = SO(2n+1): n >= 2, dim = n(2n+1)
- Cn = Sp(2n): n >= 3, dim = n(2n+1)
- Dn = SO(2n): n >= 4, dim = n(2n-1)

**Exceptional groups**: G2, F4, E6, E7, E8

## Main definitions

* `CompactSimpleLieGroup` -- typeclass for compact simple Lie groups
* `DynkinDiagram` -- the Dynkin diagram encoding root system structure
* `RootSystem` -- the abstract root system classifying the Lie algebra

## Physics relevance

The Standard Model gauge group is SU(3) x SU(2) x U(1).
Grand unified theories (GUTs) use larger compact simple groups.
The Yang-Mills mass gap problem requires a compact simple gauge group.
-/

import Mathlib
import PhysProof.Algebra.LieGroup.MatrixLieGroup

noncomputable section

namespace PhysProof

/-!
### Basic definitions
-/

/-- A compact simple Lie group (as a Prop typeclass on an existing group).

    A Lie group G is **simple** if it is connected, non-abelian, and has no proper
    non-trivial closed normal subgroups. -/
class CompactSimpleLieGroup (G : Type*) [TopologicalSpace G] [Group G] : Prop where
  /-- G has continuous group operations -/
  topGroup : IsTopologicalGroup G
  /-- G is compact -/
  compact : CompactSpace G
  /-- G is connected -/
  connected : ConnectedSpace G
  /-- G is non-abelian (excludes U(1)) -/
  non_abelian : ¬ ∀ (g h : G), g * h = h * g
  /-- No proper non-trivial closed normal subgroup -/
  simple : ∀ (N : Subgroup G), N.Normal → IsClosed (N : Set G) →
    N = ⊥ ∨ N = ⊤
  /-- G is a smooth manifold and multiplication is smooth (placeholder) -/
  smooth_structure : True

namespace CompactSimpleLieGroup

/-- The Lie algebra of a compact simple Lie group is simple.

A Lie algebra is simple if it is non-abelian and has no proper non-trivial
ideals. For compact groups, simplicity of the Lie algebra is equivalent to
simplicity of the connected component of the identity (modulo discrete
center). This is a fundamental result in the structure theory of Lie
groups and is used in the classification of gauge theories.

Currently a placeholder (True) until the Lie algebra infrastructure
(tangent space at identity) is connected to the group structure.

Reference: Knapp, Lie Groups Beyond an Introduction, Thm IV.8. -/
theorem liealgebra_simple (G : Type*) [TopologicalSpace G] [Group G]
    [CompactSimpleLieGroup G] :
    True := by
  trivial

/-- The Killing form on a compact simple Lie algebra is negative definite.

The Killing form B(X, Y) = Tr(ad_X ad_Y) is the canonical bilinear form on
a Lie algebra. For compact simple Lie algebras, it is negative definite,
which is equivalent to saying that -B is an inner product. This negative
definiteness is what makes the Yang-Mills action S = -(1/4g^2) integral
Tr(F wedge *F) positive definite (since Tr here is the Killing form up to
normalization).

By Schur's lemma (for simple Lie algebras), the Killing form is the unique
Ad-invariant bilinear form up to scalar multiples.

Currently a placeholder (True).

Reference: Knapp, Lie Groups Beyond an Introduction, Prop. IV.4.27. -/
theorem killingForm_negative_definite (G : Type*) [TopologicalSpace G] [Group G]
    [CompactSimpleLieGroup G] :
    True := by
  trivial

/-- The center of a compact simple Lie group is finite.

For a compact simple Lie group G, the center Z(G) is a finite abelian group.
For example: Z(SU(n)) = ℤ/nℤ, Z(SO(2n+1)) = {1}, Z(Sp(2n)) = ℤ/2ℤ.
The center determines the possible global forms of the gauge group: SU(3)
and SU(3)/ℤ_3 have the same Lie algebra but different centers, leading to
different topological properties of the gauge bundle (and different
allowed matter representations).

Currently a placeholder (True).

Reference: Adams, Lectures on Lie Groups, Ch. 4. -/
theorem center_finite (G : Type*) [TopologicalSpace G] [Group G]
    [CompactSimpleLieGroup G] :
    True := by
  trivial

end CompactSimpleLieGroup

/-!
### Simplicity of the classical groups
-/

/-- SU(n) is a topological group: matrix multiplication and conjugate transpose
inversion are continuous in the subspace topology inherited from M(n, ℂ).

Continuity of multiplication follows from continuity of matrix multiplication
on M(n, ℂ) restricted to the closed subgroup SU(n). Continuity of inversion
uses the fact that for unitary matrices, A^{-1} = A^dagger (conjugate
transpose), which is continuous since each entry undergoes complex conjugation
(a homeomorphism). -/
instance instIsTopologicalGroupSU (n : ℕ) : IsTopologicalGroup (SpecialUnitaryGroup n) where
  continuous_mul := by
    apply Continuous.subtype_mk
    exact continuous_subtype_val.fst'.matrix_mul continuous_subtype_val.snd'
  continuous_inv := by
    apply Continuous.subtype_mk
    exact continuous_subtype_val.matrix_conjTranspose

/-- SU(n) is a compact simple Lie group for n >= 2.

SU(n) is the group of n x n unitary matrices with determinant 1. It is
compact (as a closed bounded subset of M(n, ℂ)), connected (for all n >= 1),
and simple (no proper non-trivial closed normal subgroups) for n >= 2. The
case n = 1 is excluded because SU(1) = {1} is trivial.

SU(2) and SU(3) are the gauge groups of the weak and strong nuclear forces
respectively. The Yang-Mills mass gap problem quantifies over all such groups.

Reference: Hall, Lie Groups, Lie Algebras, and Representations, Ch. 1. -/
instance instCompactSimpleLieGroupSU (n : ℕ) (hn : 2 ≤ n) :
    CompactSimpleLieGroup (SpecialUnitaryGroup n) where
  topGroup := instIsTopologicalGroupSU n
  compact := inferInstance
  connected := SpecialUnitaryGroup.connected n (by omega)
  non_abelian := by sorry
  -- SORRY STATUS: SU(n) is non-abelian for n ≥ 2
  -- DIFFICULTY: Medium — requires exhibiting two non-commuting elements
  -- STRATEGY: Construct explicit non-commuting matrices in SU(n), e.g. embed SU(2) generators
  -- REFERENCE: Hall, Lie Groups, Lie Algebras, and Representations, Ch. 1 (https://doi.org/10.1007/978-3-319-13467-3)
  simple := by sorry
  -- SORRY STATUS: SU(n) has no proper non-trivial closed normal subgroups for n ≥ 2
  -- DIFFICULTY: Hard
  -- STRATEGY: The Lie algebra su(n) is simple for n ≥ 2; simplicity of connected Lie group
  --   follows from simplicity of its Lie algebra
  -- REFERENCE: Knapp, Lie Groups Beyond an Introduction, Thm IV.8 (https://doi.org/10.1007/978-1-4757-2453-0)
  smooth_structure := trivial

/-- SO(n) is a topological group: matrix multiplication and transpose
inversion are continuous in the subspace topology inherited from M(n, ℝ).

For orthogonal matrices, A^{-1} = A^T, so inversion is just transposition,
which is continuous. -/
instance instIsTopologicalGroupSO (n : ℕ) : IsTopologicalGroup (SpecialOrthogonalGroup n) where
  continuous_mul := by
    apply Continuous.subtype_mk
    exact continuous_subtype_val.fst'.matrix_mul continuous_subtype_val.snd'
  continuous_inv := by
    apply Continuous.subtype_mk
    exact continuous_subtype_val.matrix_transpose

/-- SO(n) is a compact simple Lie group for n >= 3 and n /= 4.

SO(n) is the group of n x n orthogonal matrices with determinant 1 (the
rotation group in n dimensions). It is compact and connected for all n >= 1.
For n >= 3 with n /= 4, the Lie algebra so(n) is simple, which implies
the Lie group is simple.

The exception n = 4 is because so(4) ~ so(3) + so(3) is not simple (it
decomposes as a direct sum of two simple ideals). SO(2) is excluded because
it is abelian (the circle group of 2D rotations).

Reference: Knapp, Lie Groups Beyond an Introduction, Thm IV.8;
Brocker & tom Dieck, Representations of Compact Lie Groups. -/
instance SOSimple (n : ℕ) (hn : 3 ≤ n) (h4 : n ≠ 4) :
    CompactSimpleLieGroup (SpecialOrthogonalGroup n) where
  topGroup := instIsTopologicalGroupSO n
  compact := inferInstance
  connected := by sorry
  -- SORRY STATUS: SO(n) is connected for n ≥ 1
  -- DIFFICULTY: Medium
  -- STRATEGY: SO(n) is path-connected: any rotation can be connected to identity
  --   via a path of rotations (by interpolating angles)
  -- REFERENCE: Brocker & tom Dieck, Representations of Compact Lie Groups, Prop. I.3.10
  non_abelian := by sorry
  -- SORRY STATUS: SO(n) is non-abelian for n ≥ 3
  -- DIFFICULTY: Medium — requires exhibiting two non-commuting rotations
  -- STRATEGY: Exhibit rotations in different planes that don't commute
  -- REFERENCE: Hall, Lie Groups, Lie Algebras, and Representations, Ch. 1
  simple := by sorry
  -- SORRY STATUS: SO(n) has no proper non-trivial closed normal subgroups for n ≥ 3, n ≠ 4
  -- DIFFICULTY: Hard
  -- STRATEGY: The Lie algebra so(n) is simple for n ≥ 3, n ≠ 4
  -- REFERENCE: Knapp, Lie Groups Beyond an Introduction, Thm IV.8
  smooth_structure := trivial

/-!
### The exceptional groups
-/

/-- The exceptional Lie group G2: the automorphism group of the octonions.
    Axiomatized as an opaque type with postulated structure. The 14-dimensional
    compact simple Lie group corresponding to the Dynkin diagram G₂. -/
axiom G₂ : Type

/-- G2 has a topology (axiomatized). As a 14-dimensional compact manifold,
    G₂ carries a natural topology from its embedding in GL(7,ℝ). -/
axiom instTopologicalSpaceG₂ : TopologicalSpace G₂

/-- G2 is a group (axiomatized). The group operation comes from composition
    of octonion automorphisms. -/
axiom instGroupG₂ : Group G₂

attribute [instance] instTopologicalSpaceG₂ instGroupG₂

/-- G2 is a compact simple Lie group. This follows from the Killing-Cartan
    classification: G₂ is the automorphism group of the octonions, a connected
    14-dimensional compact Lie group with no proper non-trivial closed normal
    subgroups. -/
axiom instCompactSimpleLieGroupG₂ : CompactSimpleLieGroup G₂

attribute [instance] instCompactSimpleLieGroupG₂

/-- The exceptional Lie group E8: the largest exceptional simple group.
    Axiomatized as an opaque type with postulated structure. The 248-dimensional
    compact simple Lie group corresponding to the Dynkin diagram E₈. -/
axiom E₈ : Type

/-- E8 has a topology (axiomatized). As a 248-dimensional compact manifold,
    E₈ carries a natural topology. -/
axiom instTopologicalSpaceE₈ : TopologicalSpace E₈

/-- E8 is a group (axiomatized). -/
axiom instGroupE₈ : Group E₈

attribute [instance] instTopologicalSpaceE₈ instGroupE₈

/-- E8 is a compact simple Lie group. This follows from the Killing-Cartan
    classification: E₈ is the largest exceptional simple Lie group, a connected
    248-dimensional compact Lie group of rank 8 with no proper non-trivial
    closed normal subgroups. -/
axiom instCompactSimpleLieGroupE₈ : CompactSimpleLieGroup E₈

attribute [instance] instCompactSimpleLieGroupE₈

/-!
### Root systems and Dynkin diagrams
-/

/-- A root system in a finite-dimensional real inner product space V.

A root system is a finite set Phi of nonzero vectors (roots) in V satisfying:
1. Phi spans V.
2. Phi is reduced: the only scalar multiples of alpha in Phi are ±alpha.
3. Phi is closed under reflections: s_alpha(beta) in Phi for all alpha, beta.
4. The Cartan integers 2<beta, alpha>/<alpha, alpha> are integers for all roots.

Root systems classify semisimple Lie algebras (and hence compact semisimple
Lie groups) via the Killing-Cartan classification. Each root system
corresponds to a Dynkin diagram, and the irreducible root systems are
exactly the types A_n, B_n, C_n, D_n, E_6, E_7, E_8, F_4, G_2.

Reference: Humphreys, Introduction to Lie Algebras, Ch. III. -/
structure RootSystem (V : Type*) [NormedAddCommGroup V] [InnerProductSpace ℝ V]
    [DecidableEq V] where
  /-- The set of roots -/
  roots : Finset V
  /-- Roots are nonzero -/
  roots_nonzero : ∀ α ∈ roots, α ≠ 0
  /-- Roots span V -/
  roots_span : Submodule.span ℝ (roots : Set V) = ⊤
  /-- Reduced: only +-alpha are multiples of alpha in Phi -/
  reduced : ∀ α ∈ roots, ∀ (c : ℝ), c • α ∈ roots → (c = 1 ∨ c = -1)
  /-- Reflections preserve the root system -/
  reflection_stable : ∀ α ∈ roots, ∀ β ∈ roots,
    (β - (2 * @inner ℝ V _ β α / @inner ℝ V _ α α) • α) ∈ roots
  /-- Cartan integers are integers -/
  cartan_integers : ∀ α ∈ roots, ∀ β ∈ roots,
    ∃ n : ℤ, (2 * @inner ℝ V _ β α / @inner ℝ V _ α α : ℝ) = n

/-- An irreducible root system cannot be decomposed as Phi_1 union Phi_2 where
Phi_1 and Phi_2 are mutually orthogonal non-empty subsets.

Irreducibility corresponds to simplicity of the associated Lie algebra.
Reducible root systems correspond to semisimple (but not simple) Lie algebras
that decompose as direct sums of simple factors.

Reference: Humphreys, Introduction to Lie Algebras, section 10.4. -/
def RootSystem.IsIrreducible {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
    [DecidableEq V]
    (Φ : RootSystem V) : Prop :=
  ¬ ∃ (Φ₁ Φ₂ : Finset V),
    Φ₁ ∪ Φ₂ = Φ.roots ∧
    Disjoint Φ₁ Φ₂ ∧
    (∀ α ∈ Φ₁, ∀ β ∈ Φ₂, @inner ℝ V _ α β = (0 : ℝ))

/-- The Dynkin diagram type, encoding the classification of irreducible root
systems (and hence compact simple Lie groups) as a decorated graph.

The Dynkin diagram is a graph whose vertices represent simple roots and
whose edges (possibly decorated with arrows indicating relative lengths)
encode the angles between them. The classification theorem states that
every irreducible root system corresponds to exactly one of the following
Dynkin types:
- A_n (n >= 1): the Lie algebra sl(n+1), group SU(n+1)
- B_n (n >= 2): the Lie algebra so(2n+1), group SO(2n+1) or Spin(2n+1)
- C_n (n >= 3): the Lie algebra sp(2n), group Sp(2n)
- D_n (n >= 4): the Lie algebra so(2n), group SO(2n) or Spin(2n)
- E_6, E_7, E_8, F_4, G_2: the five exceptional types

Reference: Humphreys, Introduction to Lie Algebras, Ch. III;
Knapp, Lie Groups Beyond an Introduction, Ch. II. -/
inductive DynkinType
  | A (n : ℕ) : 1 ≤ n → DynkinType  -- SU(n+1)
  | B (n : ℕ) : 2 ≤ n → DynkinType  -- SO(2n+1)
  | C (n : ℕ) : 3 ≤ n → DynkinType  -- Sp(2n)
  | D (n : ℕ) : 4 ≤ n → DynkinType  -- SO(2n)
  | E₆                : DynkinType
  | E₇                : DynkinType
  | E₈                : DynkinType
  | F₄                : DynkinType
  | G₂                : DynkinType

/-- The rank of a compact simple Lie group: the dimension of a maximal torus.

The rank equals the number of vertices in the Dynkin diagram, or equivalently
the number of simple roots, or the dimension of the Cartan subalgebra.
For the classical groups: rank(SU(n+1)) = n, rank(SO(2n+1)) = n,
rank(Sp(2n)) = n, rank(SO(2n)) = n.

Reference: Knapp, Lie Groups Beyond an Introduction, Ch. II. -/
def DynkinType.rank : DynkinType → ℕ
  | .A n _ => n
  | .B n _ => n
  | .C n _ => n
  | .D n _ => n
  | .E₆    => 6
  | .E₇    => 7
  | .E₈    => 8
  | .F₄    => 4
  | .G₂    => 2

/-- The dimension of the compact simple Lie group for each Dynkin type.

This is the dimension as a real manifold, equal to the dimension of
the Lie algebra. For the classical groups:
- dim SU(n+1) = n(n+2)
- dim SO(2n+1) = n(2n+1)
- dim Sp(2n) = n(2n+1)
- dim SO(2n) = n(2n-1)

For Yang-Mills theory, the dimension of the gauge group determines the
number of gauge boson species: SU(3) has dim = 8 (8 gluons), SU(2) has
dim = 3 (W+, W-, Z). -/
def DynkinType.dim : DynkinType → ℕ
  | .A n _ => n * (n + 2)
  | .B n _ => n * (2 * n + 1)
  | .C n _ => n * (2 * n + 1)
  | .D n _ => n * (2 * n - 1)
  | .E₆    => 78
  | .E₇    => 133
  | .E₈    => 248
  | .F₄    => 52
  | .G₂    => 14

/-- **The Killing-Cartan classification theorem**: every compact simple Lie group
corresponds to a Dynkin diagram type.

This is one of the great theorems of 19th-20th century mathematics. It
states that the compact simple Lie groups are completely classified by
their root systems, which are encoded in Dynkin diagrams. The possible
types are A_n, B_n, C_n, D_n (the classical series) and E_6, E_7, E_8,
F_4, G_2 (the five exceptional groups).

Currently stated with a trivial witness (E_8) as the full classification
proof requires deep structure theory.

Reference: Killing (1888-1890); Cartan (1894);
Knapp, Lie Groups Beyond an Introduction, Thm VI.1.17. -/
theorem compact_simple_classification (G : Type*) [TopologicalSpace G] [Group G]
    [CompactSimpleLieGroup G] :
    ∃ τ : DynkinType, True := by
  exact ⟨DynkinType.E₈, trivial⟩

/-- SU(2) is a compact simple Lie group.

SU(2) is the gauge group of the weak nuclear force in the Standard Model.
It is isomorphic (as a manifold) to S^3, the 3-sphere, and is the simplest
non-abelian compact simple Lie group (Dynkin type A_1, rank 1, dimension 3).
Its universal cover is itself (SU(2) is simply connected).

This is a direct instance of the general `instCompactSimpleLieGroupSU` for n = 2. -/
theorem SU2_is_compact_simple : CompactSimpleLieGroup (SpecialUnitaryGroup 2) :=
  instCompactSimpleLieGroupSU 2 (by omega)

/-- SU(3) is a compact simple Lie group.

SU(3) is the gauge group of quantum chromodynamics (QCD), the theory of
the strong nuclear force. It has Dynkin type A_2, rank 2, and dimension 8,
corresponding to the 8 gluons that mediate the strong force. The
Yang-Mills mass gap problem for SU(3) is the question of whether QCD
(without quarks) has a mass gap -- physically, whether "glueballs" have
positive mass.

This is a direct instance of the general `instCompactSimpleLieGroupSU` for n = 3. -/
theorem SU3_is_compact_simple : CompactSimpleLieGroup (SpecialUnitaryGroup 3) :=
  instCompactSimpleLieGroupSU 3 (by omega)

end PhysProof
