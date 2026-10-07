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
  - Yokota 2009: Exceptional Lie groups | https://arxiv.org/abs/0902.0431 | paper
  - 2025: Formalizing a classification theorem for low-dimensional solvable Lie algebras in Lean | https://arxiv.org/abs/2505.19975 | paper
integrity: 48
findings: 5
contagion: 3
auditDate: 2026-03-17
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

/- PLAIN
Think of all the perfectly symmetric "spinning" objects in mathematics — the ways you can rotate something continuously without breaking it — and imagine a finite **periodic table** of the indivisible ones: four endless families that trail off forever, plus exactly five rare exceptions, and nothing else. This file genuinely builds the two smallest, most physical entries (SU(2) and SU(3), the weak and strong forces) out of concrete rotation matrices, checking by hand that they spin cleanly (no stretching, no flipping) and cannot be split into smaller independent symmetries. The four-family table and the five exceptions are stated as the classification, not rebuilt from scratch here.
confidence: 75
breaks: the four-family table and five exceptions are carried by a named classification axiom (stated, not proved), and "cannot be split" is genuinely established only for the small matrix cases SU(2)/SU(3)/SO(n), not the exceptionals.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="15" cy="15" r="9" stroke="var(--green)"/>
  <path d="M26 14 A 11 11 0 1 1 12 7" stroke="var(--green)"/>
  <polyline points="8,6 12,7 11,11" stroke="var(--green)"/>
  <circle cx="15" cy="35" r="5" stroke="var(--green)"/>
  <rect x="34" y="8" width="30" height="4" stroke="var(--text2)"/>
  <rect x="34" y="18" width="30" height="4" stroke="var(--text2)"/>
  <rect x="34" y="28" width="30" height="4" stroke="var(--text2)"/>
  <rect x="34" y="38" width="30" height="4" stroke="var(--text2)"/>
  <polyline points="67,18 73,23 67,28" stroke="var(--text2)"/>
  <rect x="8" y="58" width="9" height="9" stroke="var(--amber)"/>
  <rect x="21" y="58" width="9" height="9" stroke="var(--amber)"/>
  <rect x="34" y="58" width="9" height="9" stroke="var(--amber)"/>
  <rect x="47" y="58" width="9" height="9" stroke="var(--amber)"/>
  <rect x="60" y="58" width="9" height="9" stroke="var(--amber)"/>
</svg>
-/

import Mathlib
import PhysProof.Algebra.LieGroup.MatrixLieGroup
import PhysProof.Algebra.LieGroup.SpecialOrthogonalGroup
import PhysProof.Geometry.FiberBundle.Connection
import PhysProof.Linter
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel
import PhysProof.Util.AssertNotAxiom

/- REFERENCES
TEXTBOOK: Knapp, Lie Groups Beyond an Introduction (2nd ed.), Birkhauser 2002
  url: https://doi.org/10.1007/978-1-4757-2453-0
  doi: 10.1007/978-1-4757-2453-0
  cited_by: 279
  "Ch. VI: classification of compact simple Lie groups via Dynkin diagrams"

TEXTBOOK: Brocker & tom Dieck, Representations of Compact Lie Groups, Springer 1985
  url: https://doi.org/10.1007/978-3-662-12918-0
  doi: 10.1007/978-3-662-12918-0
  cited_by: 502
  "Ch. I, Def. 3.11: simple Lie group definition \"

TEXTBOOK: Adams, Lectures on Lie Groups, University of Chicago Press 1969
  url: https://doi.org/10.1112/s0024609398244742
  doi: 10.1112/s0024609398244742
  "Classification of compact simple Lie groups: A_n, B_n, C_n, D_n, G2, F4, E6, E7, E8"

TEXTBOOK: Hall, Lie Groups, Lie Algebras, and Representations (2nd ed.), Springer 2015
  url: https://doi.org/10.1007/978-3-319-13467-3
  doi: 10.1007/978-3-319-13467-3_9
  cited_by: 5
  "Ch. 7: root systems and Dynkin diagrams; Ch. 8: classification of simple Lie algebras"

PAPER: Killing, Die Zusammensetzung der stetigen endlichen Transformationsgruppen, 1888-1890
  url: https://doi.org/10.1007/bf01207837
  doi: 10.1007/bf01207837
  cited_by: 26
  "Original classification of simple Lie algebras via root systems"

PAPER: Cartan, Sur la structure des groupes de transformations finis et continus, 1894
  url: https://doi.org/10.24033/asens.588
  doi: 10.24033/asens.588
  cited_by: 55
  "Completed and corrected Killing's classification; established the five exceptional types"

PAPER: Adams, Lectures on Lie Groups (https://doi.org/10.1201/9781315276335)
  url: https://doi.org/10.1201/9781315276335
  doi: 10.1201/9781315276335

PAPER: Knapp, Lie Groups Beyond an Introduction, Thm IV.8
  url: https://doi.org/10.1007/978-1-4757-2453-0
  doi: 10.1007/978-1-4757-2453-0
  cited_by: 279

PAPER: Knapp, Lie Groups Beyond an Introduction, Cor. IV.4.29
  url: https://doi.org/10.1007/978-1-4757-2453-0
  doi: 10.1007/978-1-4757-2453-0
  cited_by: 279

PAPER: [Hall, Lie Groups, Lie Algebras, and Representations; Knapp, Lie Groups Beyond an Introduction](https://link.springer.com/book/10.1007/978-3-319-13467-3)
  url: https://link.springer.com/book/10.1007/978-3-319-13467-3
  doi: 10.1007/978-1-4757-2453-0_1
  cited_by: 6

PAPER: Knapp, Lie Groups Beyond an Introduction, Ch. VI
  url: https://doi.org/10.1007/978-1-4757-2453-0
  doi: 10.1007/978-1-4757-2453-0
  cited_by: 2308

PAPER: Knapp, Ch. IV

PAPER: Golub & Van Loan, Matrix Computations, §5.1
  url: https://doi.org/10.1137/1028073
  doi: 10.1137/1028073
  cited_by: 19

PAPER: Artin, Algebra, Ch. 5; Hall, Lie Groups, Prop. 1.19
  url: https://doi.org/10.1007/978-3-0348-9124-0
  doi: 10.1007/978-3-0348-9124-0
  cited_by: 16

PAPER: Artin, Algebra, Ch. 5
  url: https://doi.org/10.1007/978-3-0348-9124-0
  doi: 10.1007/978-3-0348-9124-0
  open_access: https://arxiv.org/pdf/0911.5129v3

PAPER: Hall, Lie Groups, Prop. 3.23
  url: https://doi.org/10.1007/978-0-387-21554-9_1
  doi: 10.1007/978-0-387-21554-9_1

PAPER: Hall, Lie Groups, Lie Algebras, and Representations, Ch. 1 (https://doi.org/10.1007/978-3-319-13467-3)
  url: https://doi.org/10.1007/978-3-319-13467-3
  doi: 10.1007/978-3-319-13467-3

PAPER: Hall, Lie Groups, Cor. 3.47
  url: https://doi.org/10.1007/978-0-387-21554-9_1
  doi: 10.1007/978-0-387-21554-9_1
-/

/- NARRATIVE
This file formalizes compact simple Lie groups, the mathematical symmetry groups that
govern all fundamental forces in physics — the Yang-Mills mass gap problem, a Millennium
Prize question, asks whether quantum field theories built on any such group must exhibit
a mass gap. Following the definition of Bröcker and tom Dieck (connected, non-abelian, no
proper connected closed normal subgroups), the file establishes a CompactSimpleLieGroup
typeclass and develops its structural theory: the center is proved totally disconnected
via a simplicity argument that forces any connected closed normal subgroup of the center
to be trivial (since otherwise G would be abelian), then finite by combining compactness
with a no-small-subgroups condition and van Dantzig's theorem from Mathlib's profinite
group library. Non-abelianness of SU(n) and SO(n) for all n is proved by constructing
explicit injective block-diagonal embeddings from SU(2) and SO(3), where base-case
non-commutativity is verified by computing specific matrix products — Pauli-type matrices
for SU(2), orthogonal rotations for SO(3). The Killing-Cartan classification is encoded
through a DynkinType inductive with all nine types (A through G2), root systems with full
axioms (spanning, reduced, reflection-stable, integral Cartan matrix), and Givens
rotations whose orthogonality and unit determinant are proved via a topological
locally-constant argument on connected R. The physically essential groups SU(2) and
SU(3), governing the weak and strong nuclear forces respectively, are direct instances.
Of the 25 declarations that once carried sorry, 24 are fully proved; the last,
compact_simple_classification — the deep theorem that every compact simple Lie group
corresponds to some Dynkin type — has been a named Mathlib-debt axiom since session 210,
so the file has zero open sorrys and the debt shows up in every #print axioms trace. Two
honest caveats (session 647 audit): HasDynkinType is currently a G-independent
consistency condition — it pins down the abstract root-system invariants of a Dynkin
type (root count dim − rank, irreducibility) but does not yet tie them to G, which needs
maximal tori and the adjoint representation — and killingForm_negative_definite is
carried by an opaque placeholder Prop discharged by a named axiom, because the genuine
Killing form needs a real tangent-space Lie algebra.
-/

noncomputable section

namespace PhysProof

/-!
### Basic definitions
-/

/-- A compact simple Lie group (as a Prop typeclass on an existing group).

    A Lie group G is **simple** if it is connected, non-abelian, and has no proper
    non-trivial *connected* closed normal subgroups.

    **Translation note (session 076):** The standard definition of "simple Lie group"
    allows finite normal subgroups (like the center Z(SU(n)) = ℤ/nℤ). The previous
    definition required ALL closed normal subgroups to be trivial or G, which was
    unsatisfiable for SU(n) since Z(SU(n)) is a proper non-trivial closed normal
    subgroup. The corrected definition requires only *connected* closed normal
    subgroups to be trivial or G. This matches the standard definition in:
    - Knapp, *Lie Groups Beyond an Introduction*, Definition IV.2
    - Bröcker & tom Dieck, *Representations of Compact Lie Groups*, Def. I.3.11

    The physically relevant examples SU(2), SU(3) now satisfy this definition. -/
@[nolint vacuousDecl]
class CompactSimpleLieGroup (G : Type*) [TopologicalSpace G] [Group G] : Prop where
  /-- G has continuous group operations -/
  topGroup : IsTopologicalGroup G
  /-- G is compact -/
  compact : CompactSpace G
  /-- G is connected -/
  connected : ConnectedSpace G
  /-- G is Hausdorff (automatic for smooth manifolds; needed for center_finite) -/
  t2 : T2Space G
  /-- G is non-abelian (excludes U(1)) -/
  non_abelian : ¬ ∀ (g h : G), g * h = h * g
  /-- No proper non-trivial connected closed normal subgroup.
      This is the standard definition of simplicity for Lie groups, which allows
      finite (discrete) normal subgroups like the center. -/
  simple : ∀ (N : Subgroup G), N.Normal → IsClosed (N : Set G) →
    ConnectedSpace N → N = ⊥ ∨ N = ⊤
  -- gemini-suggest: Consider using Mathlib's `LieAlgebra.IsSimple` via the Lie algebra of G.
  -- For connected compact groups, simplicity of the Lie algebra is equivalent to this condition.
  -- See: `Mathlib.Algebra.Lie.Weights.IsSimple`.
  -- STATUS: ACCEPTED — Mathlib.Algebra.Lie.Weights.IsSimple confirmed. For connected compact Lie groups, Lie algebra simplicity is equivalent to this topological condition.
  /-- G has no small subgroups: there is a neighborhood of the identity containing no
      nontrivial subgroup. This is equivalent to G being a Lie group (Gleason-Yamabe /
      Hilbert's 5th problem). Replaces the former `smooth_structure : True` placeholder.

      For concrete groups (SU(n), SO(n)), this follows from the matrix topology:
      matrices near I in GL(n,ℂ) have all eigenvalues near 1, so any subgroup in a
      sufficiently small ball must be trivial (eigenvalue argument).

      **Key consequence:** Combined with `center_totallyDisconnected` and van Dantzig's
      theorem (Mathlib: `exist_openNormalSubgroup_sub_open_nhds_of_one`), this implies
      the center is discrete, hence finite (`center_finite`).

      Reference: Montgomery-Zippin, Topological Transformation Groups, 1955 -/
  noSmallSubgroups : ∃ U ∈ nhds (1 : G), ∀ H : Subgroup G, (H : Set G) ⊆ U → H = ⊥

namespace CompactSimpleLieGroup

/-- The Lie algebra of a compact simple Lie group is simple.
    Stated at the group level: no proper non-trivial connected closed normal subgroups.
    Equivalent to Lie algebra simplicity for connected compact Lie groups.

    **Note:** This is the standard definition of simplicity for Lie groups, which
    allows finite (discrete) normal subgroups like the center Z(G). -/
theorem liealgebra_simple (G : Type*) [TopologicalSpace G] [Group G]
    [hG : CompactSimpleLieGroup G] :
    ∀ (N : Subgroup G), N.Normal → IsClosed (N : Set G) → ConnectedSpace N →
      N = ⊥ ∨ N = ⊤ :=
  hG.simple

/-- **Opaque placeholder Prop (session 647 honesty fix):** the Killing form
    B(X,Y) = Tr(ad X ∘ ad Y) on the Lie algebra of the compact simple Lie
    group G is negative definite. Opaque (not defeq to `True` and not
    satisfiable by a degenerate witness), so it cannot be discharged by
    exhibiting an arbitrary function — the only proof route is the named
    debt axiom `KillingFormNegativeDefinite.placeholder`, which keeps the
    gap visible in every `#print axioms` trace.

    **Why this replaced an existential:** the previous statement
    existentially quantified a bare `B : LieAlgebraOf G → LieAlgebraOf G → ℝ`
    with `(∀ X, B X X ≤ 0) ∧ (∀ X ≠ 0, B X X < 0)` — no bilinearity, no
    symmetry, no relation to ad or Tr — and was closed by the indicator
    `fun X _Y => if X = z then 0 else -1`, a witness available on any pointed
    type with decidable equality. The theorem name claimed Knapp Cor. IV.4.29;
    the proof carried none of its content. Since `LieAlgebraOf G` is still a
    placeholder wrapping `ℕ → ℝ` (not the tangent space at the identity), the
    genuine statement cannot yet be expressed here, so the honest encoding is
    this opaque Prop + named axiom. Contrast `killingForm_negative_definite`
    in MatrixLieGroup.lean, which proves the real statement for the concrete
    form on matrix Lie algebras.

    When `LieAlgebraOf` is upgraded to the actual tangent space with a real
    module structure, unfold this `opaque` into negative-definiteness of the
    actual Killing form and replace the axiom with a proof. -/
opaque KillingFormNegativeDefinite (G : Type*) [TopologicalSpace G] [Group G]
    [IsTopologicalGroup G] [CompactSimpleLieGroup G] : Prop

/-- **In-house debt axiom (session 647):** the Killing form of a compact simple
    Lie group is negative definite — Knapp, *Lie Groups Beyond an Introduction*,
    Cor. IV.4.29 (compactness gives an ad-invariant inner product making each
    ad X skew-symmetric, simplicity kills the kernel, hence
    B(X,X) = Tr(ad X ∘ ad X) < 0 for X ≠ 0). Discharges the opaque placeholder
    `KillingFormNegativeDefinite` until the genuine Lie algebra (tangent space
    at the identity) is available. -/
axiom KillingFormNegativeDefinite.placeholder (G : Type*) [TopologicalSpace G]
    [Group G] [IsTopologicalGroup G] [CompactSimpleLieGroup G] :
    KillingFormNegativeDefinite G

/-- The Killing form on a compact simple Lie algebra is negative definite,
    carried by the opaque placeholder Prop `KillingFormNegativeDefinite` and
    discharged by its named debt axiom (visible in `#print axioms`).

    **Session 647 honesty fix:** until session 647 this theorem existentially
    quantified a bare real-valued function and was closed by an if-then-else
    indicator unrelated to the Killing form (see the placeholder Prop's
    docstring for the full account). Its honest-count classification is
    **axiom-discharged**, not genuine.

    Reference: Knapp, Lie Groups Beyond an Introduction, Cor. IV.4.29 -/
theorem killingForm_negative_definite (G : Type*) [TopologicalSpace G] [Group G]
    [IsTopologicalGroup G] [CompactSimpleLieGroup G] :
    KillingFormNegativeDefinite G :=
  KillingFormNegativeDefinite.placeholder G

/-- The center of a Hausdorff topological group with continuous multiplication is closed.

    Proof: Z(G) = Set.center G = Set.centralizer Set.univ, and centralizers are closed
    in T2 spaces with separately continuous multiplication
    (Mathlib: `Set.isClosed_centralizer`). -/
theorem center_isClosed (G : Type*) [TopologicalSpace G] [Group G]
    [IsTopologicalGroup G] [T2Space G] :
    IsClosed (Subgroup.center G : Set G) := by
  rw [Subgroup.coe_center, ← Set.centralizer_univ]
  exact Set.isClosed_centralizer Set.univ

/-- The center of a compact Hausdorff topological group is compact.

    This follows from the center being closed (`center_isClosed`) in a compact space.
    Closed subsets of compact spaces are compact. -/
theorem center_isCompact (G : Type*) [TopologicalSpace G] [Group G]
    [IsTopologicalGroup G] [CompactSpace G] [T2Space G] :
    IsCompact (Subgroup.center G : Set G) :=
  (center_isClosed G).isCompact

/-- Every subgroup of the center is normal.

    If H ≤ Z(G), then for any n ∈ H and g ∈ G, we have g * n * g⁻¹ = n
    (since n commutes with everything), so g * n * g⁻¹ ∈ H. -/
theorem center_subgroup_normal (G : Type*) [Group G]
    (H : Subgroup G) (hH : H ≤ Subgroup.center G) : H.Normal where
  conj_mem n hn g := by
    -- Goal: g * n * g⁻¹ ∈ H
    -- Since n ∈ center G: g * n = n * g, so g * n * g⁻¹ = n * g * g⁻¹ = n
    have hc : g * n = n * g := Subgroup.mem_center_iff.mp (hH hn) g
    have : g * n * g⁻¹ = n := by
      rw [hc, mul_assoc, mul_inv_cancel g, mul_one]
    rw [this]; exact hn

/-- The center of a compact simple Lie group is totally disconnected.

    **Proof strategy:** Take any preconnected subset T of Z(G) with at least two points
    a ≠ b. Then a⁻¹T is preconnected (left translation is a homeomorphism), contains 1,
    and is contained in Z(G). The topological closure of the subgroup generated by a⁻¹T
    is a connected closed normal subgroup (normal because it's in the center;
    connected because generated by a connected set containing 1; closed by definition
    of topological closure). By simplicity, it's ⊥ or ⊤. If ⊤, then G ⊆ closure(Z(G))
    = Z(G), making G abelian, contradiction. If ⊥ = {1}, then a⁻¹b = 1, contradiction.

    Reference: Knapp, Lie Groups Beyond an Introduction, Cor. IV.4.25 -/
theorem center_totallyDisconnected (G : Type*) [TopologicalSpace G]
    [Group G] [hG : CompactSimpleLieGroup G] :
    IsTotallyDisconnected (Subgroup.center G : Set G) := by
  haveI := hG.topGroup
  haveI := hG.compact
  haveI := hG.connected
  haveI := hG.t2
  -- Abbreviation
  set Z := Subgroup.center G with hZ_def
  -- Z as a subtype is a compact T2 topological group
  haveI : IsTopologicalGroup (↥Z) := inferInstance
  haveI : CompactSpace (↥Z) :=
    (center_isClosed G).isClosedEmbedding_subtypeVal.compactSpace
  haveI : T2Space (↥Z) := inferInstance
  -- The connected component of 1 in Z (as a subtype) gives a subgroup C₀ of Z
  let C₀ := Subgroup.connectedComponentOfOne (↥Z)
  -- Map C₀ to a subgroup of G via the inclusion Z ↪ G
  let N := C₀.map Z.subtype
  -- N is connected: it's the image of connectedComponent 1 under continuous subtype val
  have hN_conn : IsPreconnected (N : Set G) := by
    have : (N : Set G) = Subtype.val '' connectedComponent (1 : ↥Z) := by
      simp only [N, C₀, Subgroup.coe_map, Subgroup.connectedComponentOfOne,
        Subgroup.coe_mk, Set.image_preimage_eq_of_subset]
      · rfl
    rw [this]
    exact isPreconnected_connectedComponent.image Subtype.val continuous_subtype_val.continuousOn
  -- N is closed in G: connectedComponent is closed in Z (T2),
  -- and Z is closed in G, so the image is closed in G
  have hN_closed : IsClosed (N : Set G) := by
    -- The connected component of 1 is closed in Z
    have hcc : IsClosed (connectedComponent (1 : ↥Z)) := isClosed_connectedComponent
    -- Z is closed in G
    have hZ_closed := center_isClosed G
    -- Closed subset of closed subspace is closed in the ambient space
    rw [show (N : Set G) = Subtype.val '' connectedComponent (1 : ↥Z) from by
      simp only [N, C₀, Subgroup.coe_map, Subgroup.connectedComponentOfOne,
        Subgroup.coe_mk, Set.image_preimage_eq_of_subset]; rfl]
    exact hZ_closed.isClosedMap_subtype_val _ hcc
  -- N is contained in Z (hence normal in G)
  have hN_le_Z : N ≤ Z := by
    intro x hx
    simp only [N, Subgroup.mem_map] at hx
    obtain ⟨⟨y, hy⟩, _, rfl⟩ := hx
    exact hy
  have hN_normal : N.Normal := center_subgroup_normal G N hN_le_Z
  -- N contains 1 (since connectedComponent (1 : Z) contains 1)
  have h1N : (1 : G) ∈ N := by
    simp only [N, Subgroup.mem_map]
    exact ⟨⟨1, Z.one_mem⟩, mem_connectedComponent, rfl⟩
  -- N is a connected closed normal subgroup, so ConnectedSpace N holds
  have hN_connSpace : ConnectedSpace (↥N) :=
    Subtype.connectedSpace ⟨⟨1, h1N⟩, hN_conn⟩
  -- Apply simplicity: N = ⊥ or N = ⊤
  have := hG.simple N hN_normal hN_closed hN_connSpace
  -- Case analysis
  rcases this with hN_bot | hN_top
  · -- N = ⊥: The connected component of 1 in Z is trivial.
    -- Derive: Z is totally disconnected (as a subtype), hence IsTotallyDisconnected.
    -- Step 1: N = ⊥ means the image of connectedComponent 1 in G is {1}
    have hN_carrier : (N : Set G) = {1} := by
      rw [hN_bot]; simp [Subgroup.coe_bot]
    -- Step 2: connectedComponent (1 : ↥Z) maps to {1}, hence = {⟨1, _⟩}
    have hcc_trivial : connectedComponent (1 : ↥Z) = {1} := by
      ext ⟨x, hx⟩
      simp only [Set.mem_singleton_iff]
      constructor
      · intro hmem
        -- x is in the image of connectedComponent, hence in N = {1}
        have : x ∈ (N : Set G) := by
          rw [show (N : Set G) = Subtype.val '' connectedComponent (1 : ↥Z) from by
            simp only [N, C₀, Subgroup.coe_map, Subgroup.connectedComponentOfOne,
              Subgroup.coe_mk, Set.image_preimage_eq_of_subset]; rfl]
          exact ⟨⟨x, hx⟩, hmem, rfl⟩
        rw [hN_carrier, Set.mem_singleton_iff] at this
        exact Subtype.ext this
      · intro h; rw [h]; exact mem_connectedComponent
    -- Step 3: By the group characterization, Z is totally disconnected
    have : TotallyDisconnectedSpace (↥Z) :=
      totallyDisconnectedSpace_iff_connectedComponent_one.mpr hcc_trivial
    -- Step 4: Convert to IsTotallyDisconnected
    exact totallyDisconnectedSpace_subtype_iff.mp this
  · -- N = ⊤: The whole group G is the connected component of 1 in Z
    -- N ≤ Z and N = ⊤ means Z = ⊤, so G is abelian. Contradiction.
    exfalso
    apply hG.non_abelian
    intro g h
    -- Since N = ⊤ and N ≤ Z, we have ⊤ ≤ Z, so every g ∈ Z
    have hg_mem : g ∈ Z := hN_le_Z (hN_top ▸ Subgroup.mem_top g)
    exact (Subgroup.mem_center_iff.mp hg_mem h).symm

/-- The center of a compact simple Lie group is finite.

    **Mathematical argument:** By `center_totallyDisconnected`, Z(G) is totally
    disconnected. By `center_isCompact`, Z(G) is compact. By `noSmallSubgroups`,
    there exists a neighborhood U of 1 in G with no nontrivial subgroups. By van
    Dantzig's theorem (Mathlib: `exist_openNormalSubgroup_sub_open_nhds_of_one`),
    any open neighborhood of 1 in the profinite group Z(G) contains an open normal
    subgroup. That subgroup embeds into G inside U, hence is trivial by NSS. So {1}
    is open in Z(G), making Z(G) discrete. Compact + discrete = finite.

    Reference: Knapp, Lie Groups Beyond an Introduction, Cor. IV.4.25 -/
theorem center_finite (G : Type*) [TopologicalSpace G] [Group G]
    [hG : CompactSimpleLieGroup G] :
    Set.Finite (Subgroup.center G : Set G) := by
  haveI := hG.topGroup
  haveI := hG.compact
  haveI := hG.connected
  haveI := hG.t2
  -- Step 1: Z(G) as a subtype is compact, T2, totally disconnected
  set Z := Subgroup.center G with hZ_def
  haveI : CompactSpace (↥Z) :=
    (center_isClosed G).isClosedEmbedding_subtypeVal.compactSpace
  haveI : T2Space (↥Z) := inferInstance
  haveI : TotallyDisconnectedSpace (↥Z) :=
    totallyDisconnectedSpace_subtype_iff.mpr (center_totallyDisconnected G)
  haveI : IsTopologicalGroup (↥Z) := inferInstance
  -- Step 2: Get the NSS neighborhood from G
  obtain ⟨U, hU_nhds, hU_nss⟩ := hG.noSmallSubgroups
  -- Step 3: Find an open set V with 1 ∈ V ⊆ U
  rw [mem_nhds_iff] at hU_nhds
  obtain ⟨V, hVU, hVopen, h1V⟩ := hU_nhds
  -- Step 4: The preimage of V in Z is an open neighborhood of 1 in Z
  have hV_Z_open : IsOpen (Subtype.val ⁻¹' V : Set ↥Z) :=
    hVopen.preimage continuous_subtype_val
  have h1_V_Z : (1 : ↥Z) ∈ Subtype.val ⁻¹' V := by
    simp [h1V]
  -- Step 5: By van Dantzig, there's an open normal subgroup H of Z inside V ∩ Z
  have hV_Z_nhds : Subtype.val ⁻¹' V ∈ nhds (1 : ↥Z) :=
    hV_Z_open.mem_nhds h1_V_Z
  have hV_Z_open' : IsOpen (Subtype.val ⁻¹' V : Set ↥Z) := hV_Z_open
  obtain ⟨H, hH_sub⟩ := ProfiniteGrp.exist_openNormalSubgroup_sub_open_nhds_of_one
    hV_Z_open' h1_V_Z
  -- Step 6: Map H to a subgroup of G. It lands inside V ⊆ U, so by NSS it's trivial.
  -- H is an open normal subgroup of Z. Map it to G via the inclusion Z ↪ G.
  let H_in_G := H.toSubgroup.map Z.subtype
  have hH_in_U : (H_in_G : Set G) ⊆ U := by
    intro x hx
    simp only [H_in_G, Subgroup.coe_map, Set.mem_image] at hx
    obtain ⟨⟨g, hg_Z⟩, hg_H, rfl⟩ := hx
    apply hVU
    exact hH_sub hg_H
  have hH_triv : H_in_G = ⊥ := hU_nss H_in_G hH_in_U
  -- Step 7: H is trivial, so {1} ⊆ H = H, meaning H = ⊥ in Z
  have hH_bot : H.toSubgroup = ⊥ := by
    ext ⟨x, hx_Z⟩
    simp only [Subgroup.mem_bot]
    constructor
    · intro hx_H
      have : (⟨x, hx_Z⟩ : ↥Z).val ∈ (H_in_G : Set G) := by
        simp only [H_in_G, Subgroup.coe_map, Set.mem_image]
        exact ⟨⟨x, hx_Z⟩, hx_H, rfl⟩
      rw [hH_triv] at this
      simp [Subgroup.mem_bot] at this
      exact Subtype.ext this
    · intro h; rw [h]; exact H.toSubgroup.one_mem
  -- Step 8: Since the trivial subgroup is open in Z, Z is discrete
  have h1_open : IsOpen ({1} : Set ↥Z) := by
    have : ({1} : Set ↥Z) = (H.toSubgroup : Set ↥Z) := by
      rw [hH_bot]; simp [Subgroup.coe_bot]
    rw [this]
    exact H.isOpen'
  haveI : DiscreteTopology (↥Z) :=
    discreteTopology_of_isOpen_singleton_one h1_open
  -- Step 9: Compact + discrete = finite (as a type, then transfer to set)
  haveI : Finite (↥Z) := finite_of_compact_of_discrete
  exact Set.finite_coe_iff.mp inferInstance

end CompactSimpleLieGroup

/-!
### Root systems and Dynkin diagrams

The Killing-Cartan classification enumerates all compact simple Lie groups via their
root systems (encoded as Dynkin diagrams). We define these structures early because
`lieDim` uses `DynkinType.dim` and `compact_simple_classification`.
-/

/-- A root system in a finite-dimensional real inner product space V. -/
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

/-- An irreducible root system cannot be decomposed as Phi1 ⊔ Phi2 with Phi1 ⊥ Phi2
    and **both parts nonempty**.

    The nonemptiness conditions are load-bearing (added in the session 647
    audit): without them, Φ₁ = ∅, Φ₂ = Φ.roots is always an orthogonal
    decomposition (the orthogonality clause is vacuous over the empty set),
    so every root system would have counted as "reducible", this predicate
    would have been unsatisfiable, and `HasDynkinType` — hence the
    classification axiom — would have asserted a false proposition. -/
def RootSystem.IsIrreducible {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
    [DecidableEq V]
    (Φ : RootSystem V) : Prop :=
  ¬ ∃ (Φ₁ Φ₂ : Finset V),
    Φ₁.Nonempty ∧ Φ₂.Nonempty ∧
    Φ₁ ∪ Φ₂ = Φ.roots ∧
    Disjoint Φ₁ Φ₂ ∧
    (∀ α ∈ Φ₁, ∀ β ∈ Φ₂, @inner ℝ V _ α β = (0 : ℝ))

/-- A Dynkin diagram encodes the root system as a decorated graph.
    The nine types (A, B, C, D, E₆, E₇, E₈, F₄, G₂) classify all compact simple
    Lie algebras. Rank bounds enforce non-degeneracy (e.g. A₁=SU(2), B₂=SO(5), etc). -/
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

/-- The rank for each Dynkin type -/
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

/-- The dimension of the Lie group for each Dynkin type.
    These are the standard formulas from the Cartan classification:
    - A_n = SU(n+1): dim = n(n+2) = (n+1)²-1
    - B_n = SO(2n+1): dim = n(2n+1)
    - C_n = Sp(2n): dim = n(2n+1)
    - D_n = SO(2n): dim = n(2n-1)
    Exceptionals: G₂=14, F₄=52, E₆=78, E₇=133, E₈=248. -/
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

/-- All Dynkin types have positive dimension. The minimum is 3 (for A₁ = SU(2)). -/
theorem DynkinType.dim_pos : ∀ τ : DynkinType, 0 < τ.dim := by
  intro τ
  cases τ with
  | A n h => simp [DynkinType.dim]; positivity
  | B n h => simp [DynkinType.dim]; positivity
  | C n h => simp [DynkinType.dim]; positivity
  | D n h =>
    simp [DynkinType.dim]
    -- n ≥ 4, so 2n ≥ 8 > 1, hence 2n - 1 ≥ 7 in ℕ; n * (2n - 1) ≥ 4 * 7 = 28
    omega
  | E₆ => simp [DynkinType.dim]
  | E₇ => simp [DynkinType.dim]
  | E₈ => simp [DynkinType.dim]
  | F₄ => simp [DynkinType.dim]
  | G₂ => simp [DynkinType.dim]

/-! ### How far the (rank, root-count) invariant actually classifies — session 790

`HasDynkinType` below identifies a Dynkin type by exactly two numbers: the rank, and the
root count `dim − rank`. Its docstring has claimed since session 647 that *"within a fixed
rank the count separates all types except the dual pair `B_n` vs `C_n`"*.

**That claim is false, at exactly one rank.** `B₆ = 𝔰𝔬(13)` has dimension `6·13 = 78`,
`C₆ = 𝔰𝔭(12)` has dimension `6·13 = 78`, and `E₆` has dimension `78`. All three have rank
6 and therefore `72` roots. This is a genuine coincidence of the Killing–Cartan dimension
formulas, not an artifact of the encoding, and it means the invariant cannot tell `E₆` from
`𝔰𝔬(13)` or `𝔰𝔭(12)` — which matters here, because `E₆` is a gauge group this repository
uses on the grand-unification road.

The two theorems below replace the sentence with the exact statement, in both directions:
`dynkinType_rank_dim_classifies` says the invariant separates everything *except* a named
list of collisions, and `dynkinType_dimCollision_sound` says every entry of that list is a
real collision, so the exception list is tight rather than defensive. Together they say the
`(rank, dim)` fibres are precisely: singletons, the `B_n`/`C_n` dual pairs, and the single
rank-6 triple `{B₆, C₆, E₆}`.
-/

/-- The exceptional coincidences of the `(rank, dim)` invariant on Dynkin types.

Two families, and by `dynkinType_rank_dim_classifies` these are all of them:

* the **dual pairs** `B_n` / `C_n`, which share the dimension formula `n(2n+1)` for every
  `n ≥ 3` — the classical `𝔰𝔬(2n+1)` / `𝔰𝔭(2n)` duality;
* the **rank-6 triple**, where `E₆` joins `B₆` and `C₆` at dimension 78.

Stated as a relation rather than an equation so that both directions can be proved. -/
def DynkinType.dimCollision : DynkinType → DynkinType → Prop
  | .B m _, .C n _ => m = n
  | .C m _, .B n _ => m = n
  | .B m _, .E₆    => m = 6
  | .E₆,    .B n _ => n = 6
  | .C m _, .E₆    => m = 6
  | .E₆,    .C n _ => n = 6
  | _,      _      => False

/-- **The invariant classifies, up to the named collisions.** If two Dynkin types share a
rank and a dimension — equivalently a rank and a root count, since `roots = dim − rank` —
then they are equal, or they are one of the collisions listed in `DynkinType.dimCollision`.

This is the corrected form of the claim in `HasDynkinType`'s docstring, which named only
the `B_n`/`C_n` dual pair and missed `E₆`.

The proof is by exhaustive case analysis. Most of the 81 constructor pairs die on rank
alone (the five exceptional types have fixed, pairwise-distinct ranks 6, 7, 8, 4, 2); the
classical–classical cases reduce to arithmetic that `omega` closes against each family's
rank bound — e.g. `A_n` and `B_n` agree only at `n ≤ 1`, which `2 ≤ n` forbids, and `A_n`
and `D_n` agree only at `n = 3`, which `4 ≤ n` forbids. -/
theorem dynkinType_rank_dim_classifies (σ τ : DynkinType)
    (hr : σ.rank = τ.rank) (hd : σ.dim = τ.dim) :
    σ = τ ∨ σ.dimCollision τ := by
  cases σ <;> cases τ <;>
    simp_all [DynkinType.rank, DynkinType.dim, DynkinType.dimCollision] <;>
    first
      | rfl
      | omega
      | nlinarith
      | (subst_vars; omega)
      | (subst_vars; norm_num)
      | (subst_vars; rfl)
      | (right; omega)
      | (left; rfl)
      | tauto

/-- **The exception list is tight**: every pair `DynkinType.dimCollision` names really does
share a rank and a dimension. Paired with `dynkinType_rank_dim_classifies`, this pins the
fibres of the `(rank, dim)` invariant exactly — no collision is missing from the list, and
no entry of the list is a defensive over-approximation. -/
theorem dynkinType_dimCollision_sound (σ τ : DynkinType) (h : σ.dimCollision τ) :
    σ.rank = τ.rank ∧ σ.dim = τ.dim := by
  cases σ <;> cases τ <;>
    simp_all [DynkinType.rank, DynkinType.dim, DynkinType.dimCollision]

/-- **The witness that broke the docstring**, exhibited concretely: `𝔰𝔬(13)`, `𝔰𝔭(12)` and
`E₆` are three pairwise-distinct compact simple types of rank 6 and dimension 78, hence
with 72 roots each. So the `(rank, root-count)` data `HasDynkinType` records is strictly
weaker than a Dynkin type even after the `B`/`C` dual pair is accounted for. -/
theorem dynkinType_rank6_dim78_triple :
    (DynkinType.B 6 (by norm_num)).rank = 6 ∧ (DynkinType.B 6 (by norm_num)).dim = 78 ∧
    (DynkinType.C 6 (by norm_num)).rank = 6 ∧ (DynkinType.C 6 (by norm_num)).dim = 78 ∧
    DynkinType.E₆.rank = 6 ∧ DynkinType.E₆.dim = 78 := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> norm_num [DynkinType.rank, DynkinType.dim]

/-- A necessary-condition encoding for "G has Dynkin type τ".

    **Honesty note (session 647 audit) — G does not occur in the body.**
    The binder G appears only in the typeclass arguments; the proposition
    quantifies solely over abstract root systems in
    `EuclideanSpace ℝ (Fin τ.rank)`, so `HasDynkinType G τ` is the *same*
    proposition for every group G. It asserts only that an irreducible root
    system with τ's invariants (rank τ.rank, root count τ.dim − τ.rank)
    exists — true mathematics for every Dynkin type, but carrying no
    information about G. Consequently `compact_simple_classification` and
    `lieDim` (below) are currently group-independent. The full definition
    requires constructing the maximal torus T of G and extracting the root
    system of G from the adjoint representation; that infrastructure does
    not yet exist here.

    **Root count.** For every Dynkin type, dim 𝔤 = rank + |Φ| (Cartan
    decomposition 𝔤 = 𝔥 ⊕ ⊕ 𝔤_α with one-dimensional root spaces), so
    |Φ| = τ.dim − τ.rank: A₂ has 8 − 2 = 6 roots, B₂ has 10 − 2 = 8, G₂ has
    14 − 2 = 12. (Until the session 647 audit the formula here simplified
    to 2·τ.dim — a root count no irreducible root system has, which made
    the predicate unsatisfiable for every τ.)

    **Exactly how weak this invariant is — corrected in session 790, and now
    a theorem rather than a sentence.** This docstring previously claimed
    that within a fixed rank the count "separates all types except the dual
    pair B_n vs C_n". That is **false at rank 6**: B₆ = 𝔰𝔬(13) and
    C₆ = 𝔰𝔭(12) both have dimension 6·13 = 78, and so does E₆, so all three
    have 72 roots. The invariant cannot tell E₆ from 𝔰𝔬(13) or 𝔰𝔭(12) —
    which bites here, because E₆ appears on this repository's
    grand-unification road.

    `dynkinType_rank_dim_classifies` and `dynkinType_dimCollision_sound`
    (above) now state the truth in both directions: the (rank, dim) fibres
    are exactly the singletons, the B_n/C_n dual pairs, and the single
    rank-6 triple {B₆, C₆, E₆}; `dynkinType_rank6_dim78_triple` exhibits
    the counterexample. Distinguishing any of these still needs
    Cartan-matrix data.

    **Reference:** Knapp, *Lie Groups Beyond an Introduction*, Ch. VI;
    Humphreys, *Introduction to Lie Algebras*, Ch. III -/
def HasDynkinType (G : Type*) [TopologicalSpace G] [Group G]
    [CompactSimpleLieGroup G] (τ : DynkinType) : Prop :=
  -- There exists an irreducible root system of rank τ.rank whose root
  -- count matches τ's invariant |Φ| = dim − rank. (G-independent — see
  -- the docstring's honesty note.)
  ∃ (Φ : RootSystem (EuclideanSpace ℝ (Fin τ.rank))),
    -- The root system is irreducible (no orthogonal decomposition into
    -- two nonempty parts)
    Φ.IsIrreducible ∧
    -- The number of roots matches the Dynkin type: |Φ| = dim − rank
    Φ.roots.card = τ.dim - τ.rank
    -- NOTE: dim 𝔤 = rank + |Φ| for all nine types:
    -- A_n: |Φ| = n(n+1) = n(n+2) − n;  B_n, C_n: |Φ| = 2n² = n(2n+1) − n;
    -- D_n: |Φ| = 2n(n−1) = n(2n−1) − n;
    -- G₂: 12, F₄: 48, E₆: 72, E₇: 126, E₈: 240.
    -- Still weaker than comparing Cartan matrices (B_n and C_n share a
    -- root count); future work should compare Cartan matrices directly
    -- and, more importantly, tie Φ to G via a maximal torus.
  -- SORRY STATUS: necessary-condition encoding; weaker than full
  --   classification (and currently G-independent — see docstring).
  -- DIFFICULTY: Medium (current definition); Very-hard (full)
  -- STRATEGY (to strengthen): Build root system of G from
  --   maximal torus T, classify by Cartan matrix matching.
  -- REFERENCE: Knapp, Lie Groups Beyond an Introduction, Ch. VI
  -- DEPENDENCIES: RootSystem (proved), DynkinType (proved)

/-- **DEGENERATE STATEMENT (s919).** `HasDynkinType G τ` never mentions `G`, so this
    axiom asserts no more than that some irreducible root system with τ's (rank, root
    count) exists, and that is provable outright: the A₁ root system in `ℝ¹` inhabits the
    exact type with no project axiom (kernel-checked witness
    `compact_simple_classification_as_stated` in
    `META/s919-scope/axiom-sweep/lie-gut/ClassificationRecheck.lean`; adversarial recheck
    `META/s919-scope/axiom-sweep/lie-gut-verify/ClassificationAdversarial.lean`; first
    found s918, `META/s918-scope/ym-closure-audit/scope_csc.lean`). It is kept as an axiom
    deliberately (owner decision, s919) pending a restatement in which `HasDynkinType`
    ties the root system to `G`; until then it carries none of the Killing-Cartan
    content named below, and `lieDim` is one number for every group.

    The classification theorem: every compact simple Lie group corresponds to a
    Dynkin diagram type.

    **Session 210 iter5 refactor:** this was previously a theorem with a
    `sorry` body, which caused `Classical.choose (compact_simple_classification G)`
    to propagate `sorryAx` through every downstream type signature that
    transitively referenced `lieDim G` (notably `yangMillsFieldContent` and
    all Yang-Mills cluster theorems). That forced 10+ `assert_no_sorry`
    guards to be disabled because their type-level dependency closure
    contained `sorryAx` even when the theorem bodies themselves were honest.

    Promoting the classification to an **axiom** is more honest: it
    acknowledges that we are accepting the Killing-Cartan classification
    (Knapp Ch. VI, roughly 300 pages of root system theory and
    Cartan matrix classification) as a postulate rather than claiming a
    proof gap. The classification theorem is a GENUINE mathematical
    result — the axiom is principled, not a sorry masquerading. The
    axiom trace now shows `compact_simple_classification` as a named
    axiom dependency rather than `sorryAx`, which allows downstream
    `assert_no_sorry` guards to succeed on conditional-form closures.

    **Scope caveat (session 647 audit):** because `HasDynkinType G τ` does
    not currently mention G in its body (see its docstring), this axiom
    presently asserts only the existence of abstract irreducible root systems
    with the right invariants — a true, in-principle-provable statement that
    is far weaker than the Killing-Cartan classification. The axiom keeps its
    name as the placeholder for the genuine classification, which it will
    assert once `HasDynkinType` ties the root system to G.

    **Reference:** Knapp, Lie Groups Beyond an Introduction, Ch. VI;
    Bröcker & tom Dieck, Representations of Compact Lie Groups, Ch. V-VI. -/
axiom compact_simple_classification (G : Type*) [TopologicalSpace G] [Group G]
    [CompactSimpleLieGroup G] :
    ∃ τ : DynkinType, HasDynkinType G τ

/-- The dimension of the Lie algebra of a compact simple Lie group G,
    extracted via `Classical.choose` from the Dynkin type that the
    `compact_simple_classification` axiom provides.

    **Honesty note (session 647 audit) — currently group-independent.**
    Because `HasDynkinType G τ` does not mention G in its body, the chosen
    Dynkin type — and hence this dimension — is a single arbitrary value,
    the SAME for SU(2), SU(3) and E₈ alike. The intended per-group values
    (SU(2): 3 Pauli directions, SU(3): 8 Gell-Mann matrices,
    SO(n): n(n−1)/2, G₂: 14, E₈: 248) are NOT what this definition
    currently computes; they become computable only once `HasDynkinType`
    genuinely ties the root system to G.

    `yangMillsFieldContent` consumes this as the field index type
    `Fin 4 × Fin (lieDim G)` for Yang-Mills gauge fields, so that index is
    presently decoupled from the actual gauge group — a known gap on the
    classification build queue.

    **Reference:** Knapp, *Lie Groups Beyond an Introduction*, Ch. IV -/
noncomputable def lieDim (G : Type*) [TopologicalSpace G] [Group G]
    [CompactSimpleLieGroup G] : ℕ :=
  (Classical.choose (compact_simple_classification G)).dim
  -- STRATEGY: Extract the Dynkin type via Classical.choose from the
  --   compact_simple_classification axiom (a named Mathlib-debt axiom since
  --   session 210 — NOT a sorry; #print axioms shows the named axiom, never
  --   sorryAx), then apply DynkinType.dim. Once HasDynkinType genuinely
  --   depends on G, this same definition becomes the correct per-group
  --   dimension without further change.
  -- REFERENCE: Knapp, Lie Groups Beyond an Introduction, Ch. IV

/-- The Lie algebra dimension is positive for any compact simple Lie group.
    The smallest compact simple Lie group is SU(2) with lieDim = 3. -/
theorem lieDim_pos (G : Type*) [TopologicalSpace G] [Group G]
    [CompactSimpleLieGroup G] : 0 < lieDim G := by
  unfold lieDim
  -- It suffices to show that DynkinType.dim τ > 0 for any DynkinType τ.
  -- The bounds from the Cartan classification:
  --   A_n (n ≥ 1): dim = n(n+2) ≥ 1·3 = 3
  --   B_n (n ≥ 2): dim = n(2n+1) ≥ 2·5 = 10
  --   C_n (n ≥ 3): dim = n(2n+1) ≥ 3·7 = 21
  --   D_n (n ≥ 4): dim = n(2n-1) ≥ 4·7 = 28
  --   Exceptionals: G₂=14, F₄=52, E₆=78, E₇=133, E₈=248
  cases (Classical.choose (compact_simple_classification G)) with
  | A n h => simp [DynkinType.dim]; positivity
  | B n h => simp [DynkinType.dim]; positivity
  | C n h => simp [DynkinType.dim]; positivity
  | D n h => simp [DynkinType.dim]; omega
  | E₆ => simp [DynkinType.dim]
  | E₇ => simp [DynkinType.dim]
  | E₈ => simp [DynkinType.dim]
  | F₄ => simp [DynkinType.dim]
  | G₂ => simp [DynkinType.dim]

#check @lieDim
#check @lieDim_pos

/-!
### Block diagonal embedding infrastructure

To prove SU(n) and SO(n) are non-abelian, we embed SU(2) → SU(n) and SO(3) → SO(n)
via block diagonal matrices: A ↦ diag(I_{n-k}, A). Since the base cases SU(2) and
SO(3) are non-abelian (explicit non-commuting matrices), and the embedding is an
injective group homomorphism, the general groups inherit non-abelianness.
-/

/-- Transfer non-abelianness through an injective group homomorphism. -/
private lemma non_abelian_of_injective_hom {G H : Type*} [Group G] [Group H]
    (f : G →* H) (hf : Function.Injective f) (hna : ¬ ∀ g h : G, g * h = h * g) :
    ¬ ∀ g h : H, g * h = h * g := by
  intro hcomm; apply hna; intro g h
  exact hf (by rw [map_mul, hcomm (f g) (f h), map_mul])

section SUEmbedding

/-- SU(2) is non-abelian: the matrices [[0,-1],[1,0]] and [[i,0],[0,-i]] don't commute.
    Their products at entry (0,1) yield i and -i respectively. -/
private lemma su2_non_abelian :
    ¬ ∀ (g h : SpecialUnitaryGroup 2), g * h = h * g := by
  intro hcomm
  -- A = [[0, -1], [1, 0]] ∈ SU(2) (rotation by π/2)
  have hA : (!![(0:ℂ), -1; 1, 0]) * Matrix.conjTranspose !![((0:ℂ)), -1; 1, 0] = 1 := by
    ext i j; fin_cases i <;> fin_cases j <;>
      simp [Matrix.mul_apply, Matrix.conjTranspose_apply, Fin.sum_univ_two]
  have hAdet : (!![(0:ℂ), -1; 1, 0]).det = 1 := by simp [Matrix.det_fin_two]
  -- B = [[i, 0], [0, -i]] ∈ SU(2) (diagonal phase)
  have hB : (!![((Complex.I:ℂ)), 0; 0, -Complex.I]) *
      Matrix.conjTranspose !![(Complex.I:ℂ), 0; 0, -Complex.I] = 1 := by
    ext i j; fin_cases i <;> fin_cases j <;>
      simp [Matrix.mul_apply, Matrix.conjTranspose_apply, Fin.sum_univ_two, Complex.conj_I]
  have hBdet : (!![((Complex.I:ℂ)), 0; 0, -Complex.I]).det = 1 := by
    simp [Matrix.det_fin_two]
  let A : SpecialUnitaryGroup 2 := ⟨!![0, -1; 1, 0], hA, hAdet⟩
  let B : SpecialUnitaryGroup 2 := ⟨!![Complex.I, 0; 0, -Complex.I], hB, hBdet⟩
  -- AB(0,1) = (-1)(-i) = i, BA(0,1) = i(-1) = -i
  have hval : A.val * B.val = B.val * A.val := congr_arg Subtype.val (hcomm A B)
  have heq : (A.val * B.val) 0 1 = (B.val * A.val) 0 1 := congr_fun (congr_fun hval 0) 1
  simp [Matrix.mul_apply, Fin.sum_univ_two, A, B] at heq
  -- heq : Complex.I = -Complex.I, take imaginary parts for contradiction
  exact absurd (congr_arg Complex.im heq) (by simp; norm_num)

/-- Index equivalence for block diagonal embedding of 2×2 blocks into n×n. -/
private def suFinEquiv (n : ℕ) (hn : 2 ≤ n) : Fin (n - 2) ⊕ Fin 2 ≃ Fin n :=
  finSumFinEquiv.trans (finCongr (by omega))

/-- Block diagonal embedding of a 2×2 complex matrix into an n×n matrix.
    Places identity in the top-left (n-2)×(n-2) block and A in the bottom-right 2×2 block. -/
private def suEmbedMatrix (n : ℕ) (hn : 2 ≤ n) (A : Matrix (Fin 2) (Fin 2) ℂ) :
    Matrix (Fin n) (Fin n) ℂ :=
  (Matrix.fromBlocks (1 : Matrix (Fin (n-2)) (Fin (n-2)) ℂ) 0 0 A).submatrix
    (suFinEquiv n hn).symm (suFinEquiv n hn).symm

private lemma suEmbedMatrix_mul (n : ℕ) (hn : 2 ≤ n) (A B : Matrix (Fin 2) (Fin 2) ℂ) :
    suEmbedMatrix n hn A * suEmbedMatrix n hn B = suEmbedMatrix n hn (A * B) := by
  simp only [suEmbedMatrix]; rw [Matrix.submatrix_mul_equiv]
  congr 1; rw [Matrix.fromBlocks_multiply]; simp

private lemma suEmbedMatrix_conjTranspose (n : ℕ) (hn : 2 ≤ n)
    (A : Matrix (Fin 2) (Fin 2) ℂ) :
    (suEmbedMatrix n hn A).conjTranspose = suEmbedMatrix n hn A.conjTranspose := by
  simp only [suEmbedMatrix, Matrix.conjTranspose_submatrix, Matrix.fromBlocks_conjTranspose,
    Matrix.conjTranspose_one, Matrix.conjTranspose_zero]

private lemma suEmbedMatrix_one (n : ℕ) (hn : 2 ≤ n) : suEmbedMatrix n hn 1 = 1 := by
  simp only [suEmbedMatrix]
  have : Matrix.fromBlocks (1 : Matrix (Fin (n-2)) (Fin (n-2)) ℂ) 0 0
      (1 : Matrix (Fin 2) (Fin 2) ℂ) =
      (1 : Matrix (Fin (n-2) ⊕ Fin 2) (Fin (n-2) ⊕ Fin 2) ℂ) := by
    ext (i | i) (j | j) <;> simp [Matrix.fromBlocks, Matrix.one_apply]
  rw [this]; exact Matrix.submatrix_one_equiv _

/-- The block diagonal embedding SU(2) → SU(n) as a subtype element. -/
private def suEmbed (n : ℕ) (hn : 2 ≤ n) (A : SpecialUnitaryGroup 2) :
    SpecialUnitaryGroup n :=
  ⟨suEmbedMatrix n hn A.val,
   by rw [suEmbedMatrix_conjTranspose, suEmbedMatrix_mul, A.prop.1, suEmbedMatrix_one],
   by simp only [suEmbedMatrix]
      rw [Matrix.det_submatrix_equiv_self, Matrix.det_fromBlocks_zero₁₂]
      simp [A.prop.2]⟩

/-- The block diagonal embedding SU(2) → SU(n) is a group homomorphism. -/
private def suEmbedHom (n : ℕ) (hn : 2 ≤ n) :
    SpecialUnitaryGroup 2 →* SpecialUnitaryGroup n where
  toFun := suEmbed n hn
  map_one' := Subtype.ext (suEmbedMatrix_one n hn)
  map_mul' A B := Subtype.ext (suEmbedMatrix_mul n hn A.val B.val).symm

/-- The block diagonal embedding SU(2) → SU(n) is injective. -/
private lemma suEmbed_injective (n : ℕ) (hn : 2 ≤ n) :
    Function.Injective (suEmbed n hn) := by
  intro A B h; apply Subtype.ext
  have hval := congr_arg Subtype.val h
  simp only [suEmbed, suEmbedMatrix] at hval
  ext i j
  have key := congr_fun (congr_fun hval ((suFinEquiv n hn) (Sum.inr i)))
    ((suFinEquiv n hn) (Sum.inr j))
  simp [Matrix.submatrix, Matrix.fromBlocks] at key
  exact key

/-- SU(n) is non-abelian for n ≥ 2, via injective embedding of SU(2). -/
theorem su_non_abelian (n : ℕ) (hn : 2 ≤ n) :
    ¬ ∀ (g h : SpecialUnitaryGroup n), g * h = h * g :=
  non_abelian_of_injective_hom (suEmbedHom n hn) (suEmbed_injective n hn) su2_non_abelian

end SUEmbedding

section SOEmbedding

/-- SO(3) is non-abelian: rotations around the z-axis and x-axis by π/2 don't commute.
    Rz(π/2) = [[0,-1,0],[1,0,0],[0,0,1]] and Rx(π/2) = [[1,0,0],[0,0,-1],[0,1,0]]
    yield different products at entry (0,1): 0 vs -1. -/
private lemma so3_non_abelian :
    ¬ ∀ (g h : SpecialOrthogonalGroup 3), g * h = h * g := by
  intro hcomm
  have hA : (!![((0:ℝ)), -1, 0; 1, 0, 0; 0, 0, 1]) *
      Matrix.transpose !![(0:ℝ), -1, 0; 1, 0, 0; 0, 0, 1] = 1 := by
    ext i j; fin_cases i <;> fin_cases j <;>
      simp [Matrix.mul_apply, Matrix.transpose_apply, Fin.sum_univ_three]
  have hAdet : (!![((0:ℝ)), -1, 0; 1, 0, 0; 0, 0, 1]).det = 1 := by
    simp [Matrix.det_fin_three]
  have hB : (!![((1:ℝ)), 0, 0; 0, 0, -1; 0, 1, 0]) *
      Matrix.transpose !![(1:ℝ), 0, 0; 0, 0, -1; 0, 1, 0] = 1 := by
    ext i j; fin_cases i <;> fin_cases j <;>
      simp [Matrix.mul_apply, Matrix.transpose_apply, Fin.sum_univ_three]
  have hBdet : (!![((1:ℝ)), 0, 0; 0, 0, -1; 0, 1, 0]).det = 1 := by
    simp [Matrix.det_fin_three]
  let A : SpecialOrthogonalGroup 3 :=
    ⟨!![0, -1, 0; 1, 0, 0; 0, 0, 1], hA, hAdet⟩
  let B : SpecialOrthogonalGroup 3 :=
    ⟨!![1, 0, 0; 0, 0, -1; 0, 1, 0], hB, hBdet⟩
  have hval : A.val * B.val = B.val * A.val := congr_arg Subtype.val (hcomm A B)
  have heq : (A.val * B.val) 0 1 = (B.val * A.val) 0 1 :=
    congr_fun (congr_fun hval 0) 1
  -- AB(0,1) = 0, BA(0,1) = -1
  simp [Matrix.mul_apply, Fin.sum_univ_three, A, B] at heq

/-- Index equivalence for block diagonal embedding of 3×3 blocks into n×n. -/
private def soFinEquiv (n : ℕ) (hn : 3 ≤ n) : Fin (n - 3) ⊕ Fin 3 ≃ Fin n :=
  finSumFinEquiv.trans (finCongr (by omega))

/-- Block diagonal embedding of a 3×3 real matrix into an n×n matrix. -/
private def soEmbedMatrix (n : ℕ) (hn : 3 ≤ n) (A : Matrix (Fin 3) (Fin 3) ℝ) :
    Matrix (Fin n) (Fin n) ℝ :=
  (Matrix.fromBlocks (1 : Matrix (Fin (n-3)) (Fin (n-3)) ℝ) 0 0 A).submatrix
    (soFinEquiv n hn).symm (soFinEquiv n hn).symm

private lemma soEmbedMatrix_mul (n : ℕ) (hn : 3 ≤ n) (A B : Matrix (Fin 3) (Fin 3) ℝ) :
    soEmbedMatrix n hn A * soEmbedMatrix n hn B = soEmbedMatrix n hn (A * B) := by
  simp only [soEmbedMatrix]; rw [Matrix.submatrix_mul_equiv]
  congr 1; rw [Matrix.fromBlocks_multiply]; simp

private lemma soEmbedMatrix_transpose (n : ℕ) (hn : 3 ≤ n)
    (A : Matrix (Fin 3) (Fin 3) ℝ) :
    (soEmbedMatrix n hn A).transpose = soEmbedMatrix n hn A.transpose := by
  simp only [soEmbedMatrix, Matrix.transpose_submatrix, Matrix.fromBlocks_transpose,
    Matrix.transpose_one, Matrix.transpose_zero]

private lemma soEmbedMatrix_one (n : ℕ) (hn : 3 ≤ n) : soEmbedMatrix n hn 1 = 1 := by
  simp only [soEmbedMatrix]
  have : Matrix.fromBlocks (1 : Matrix (Fin (n-3)) (Fin (n-3)) ℝ) 0 0
      (1 : Matrix (Fin 3) (Fin 3) ℝ) =
      (1 : Matrix (Fin (n-3) ⊕ Fin 3) (Fin (n-3) ⊕ Fin 3) ℝ) := by
    ext (i | i) (j | j) <;> simp [Matrix.fromBlocks, Matrix.one_apply]
  rw [this]; exact Matrix.submatrix_one_equiv _

/-- The block diagonal embedding SO(3) → SO(n) as a subtype element. -/
private def soEmbed (n : ℕ) (hn : 3 ≤ n) (A : SpecialOrthogonalGroup 3) :
    SpecialOrthogonalGroup n :=
  ⟨soEmbedMatrix n hn A.val,
   by rw [soEmbedMatrix_transpose, soEmbedMatrix_mul, A.prop.1, soEmbedMatrix_one],
   by simp only [soEmbedMatrix]
      rw [Matrix.det_submatrix_equiv_self, Matrix.det_fromBlocks_zero₁₂]
      simp [A.prop.2]⟩

/-- The block diagonal embedding SO(3) → SO(n) is a group homomorphism. -/
private def soEmbedHom (n : ℕ) (hn : 3 ≤ n) :
    SpecialOrthogonalGroup 3 →* SpecialOrthogonalGroup n where
  toFun := soEmbed n hn
  map_one' := Subtype.ext (soEmbedMatrix_one n hn)
  map_mul' A B := Subtype.ext (soEmbedMatrix_mul n hn A.val B.val).symm

/-- The block diagonal embedding SO(3) → SO(n) is injective. -/
private lemma soEmbed_injective (n : ℕ) (hn : 3 ≤ n) :
    Function.Injective (soEmbed n hn) := by
  intro A B h; apply Subtype.ext
  have hval := congr_arg Subtype.val h
  simp only [soEmbed, soEmbedMatrix] at hval
  ext i j
  have key := congr_fun (congr_fun hval ((soFinEquiv n hn) (Sum.inr i)))
    ((soFinEquiv n hn) (Sum.inr j))
  simp [Matrix.submatrix, Matrix.fromBlocks] at key
  exact key

/-- SO(n) is non-abelian for n ≥ 3, via injective embedding of SO(3). -/
theorem so_non_abelian (n : ℕ) (hn : 3 ≤ n) :
    ¬ ∀ (g h : SpecialOrthogonalGroup n), g * h = h * g :=
  non_abelian_of_injective_hom (soEmbedHom n hn) (soEmbed_injective n hn) so3_non_abelian

end SOEmbedding

/-!
### Givens rotations

A Givens rotation G_{pq}(θ) is the identity matrix modified in the 2×2 block at
rows/cols {p,q} to contain a rotation by angle θ. These are building blocks for
proving SO(n) is connected: every element of SO(n) is a finite product of Givens
rotations (via QR decomposition), and each Givens rotation is continuously connected
to the identity via the path t ↦ G_{pq}(tθ).
-/

section GivensRotation

/-- A Givens rotation in the (p,q)-plane by angle θ.
    This is the identity matrix modified at entries (p,p), (p,q), (q,p), (q,q)
    to contain the 2×2 rotation [[cos θ, -sin θ], [sin θ, cos θ]].

    When θ = 0, this equals the identity matrix.
    When p = q, the definition degenerates but is unused (we always require p ≠ q).

    Reference: Golub & Van Loan, Matrix Computations, §5.1. -/
def givensRotation {n : ℕ} (p q : Fin n) (θ : ℝ) : Matrix (Fin n) (Fin n) ℝ :=
  fun i j =>
    if i = p ∧ j = p then Real.cos θ
    else if i = p ∧ j = q then -(Real.sin θ)
    else if i = q ∧ j = p then Real.sin θ
    else if i = q ∧ j = q then Real.cos θ
    else if i = j then 1
    else 0

@[simp]
theorem givensRotation_zero {n : ℕ} (p q : Fin n) :
    givensRotation p q 0 = 1 := by
  ext i j
  simp only [givensRotation, Real.cos_zero, Real.sin_zero, neg_zero, Matrix.one_apply]
  split_ifs <;> simp_all <;> (first | rfl | omega)

/-- The map θ ↦ G_{pq}(θ) is continuous: each matrix entry is a continuous function
    of θ (involving cos, sin, or constants). -/
theorem givensRotation_continuous {n : ℕ} (p q : Fin n) :
    Continuous (givensRotation p q) := by
  apply continuous_matrix; intro i j
  simp only [givensRotation]
  split_ifs <;> fun_prop

/-- Extract terms at p and q from a Finset.univ sum when all other terms vanish. -/
lemma finsum_pair {n : ℕ} {p q : Fin n} (hpq : p ≠ q) (f : Fin n → ℝ)
    (hrest : ∀ k, k ≠ p → k ≠ q → f k = 0) :
    ∑ k, f k = f p + f q := by
  have hp : p ∈ (Finset.univ : Finset (Fin n)) := Finset.mem_univ p
  have hq : q ∈ (Finset.univ : Finset (Fin n)).erase p :=
    Finset.mem_erase.mpr ⟨hpq.symm, Finset.mem_univ q⟩
  rw [← Finset.add_sum_erase _ _ hp, ← Finset.add_sum_erase _ _ hq]
  suffices h : Finset.sum (((Finset.univ : Finset (Fin n)).erase p).erase q) f = 0 by linarith
  exact Finset.sum_eq_zero fun k hk => by
    simp only [Finset.mem_erase] at hk; exact hrest k hk.2.1 hk.1

section
set_option maxHeartbeats 800000
/-- G_{pq}(θ) is orthogonal when p ≠ q: G * Gᵀ = I.

    Proof: the rows of G are pairwise orthonormal. Row p = (0,...,cos θ,...,-sin θ,...,0),
    row q = (0,...,sin θ,...,cos θ,...,0), and all other rows are standard basis vectors.
    Orthonormality follows from cos²θ + sin²θ = 1 and that p ≠ q. -/
theorem givensRotation_orthogonal {n : ℕ} (p q : Fin n) (hpq : p ≠ q) (θ : ℝ) :
    givensRotation p q θ * (givensRotation p q θ).transpose = 1 := by
  have hqp : q ≠ p := hpq.symm
  -- Helper: entries outside the {p,q} block are delta functions
  have hG : ∀ a k, k ≠ p → k ≠ q →
    givensRotation p q θ a k = if a = k then 1 else 0 := by
    intro a k hkp hkq; simp only [givensRotation]; split_ifs <;> simp_all
  ext i j
  simp only [Matrix.mul_apply, Matrix.transpose_apply, Matrix.one_apply]
  have htrig := Real.sin_sq_add_cos_sq θ
  -- Case split on whether i is in {p,q}
  by_cases hip : i = p
  · -- i = p: row p has nonzero entries only at columns p and q
    rw [finsum_pair hpq (fun k => givensRotation p q θ i k * givensRotation p q θ j k)
      (fun k hkp hkq => by
        have : givensRotation p q θ i k = 0 := by
          rw [hG i k hkp hkq, if_neg]; exact fun h => hkp (hip ▸ h.symm)
        simp [this])]
    simp only [givensRotation]
    by_cases hjp : j = p <;> by_cases hjq : j = q <;>
      simp_all <;>
      first | nlinarith [Real.sin_sq_add_cos_sq θ] | (intro h; simp_all)
  · by_cases hiq : i = q
    · -- i = q: row q has nonzero entries only at columns p and q
      rw [finsum_pair hpq (fun k => givensRotation p q θ i k * givensRotation p q θ j k)
        (fun k hkp hkq => by
          have : givensRotation p q θ i k = 0 := by
            rw [hG i k hkp hkq, if_neg]; exact fun h => hkq (hiq ▸ h.symm)
          simp [this])]
      simp only [givensRotation]
      by_cases hjp : j = p <;> by_cases hjq : j = q <;>
        simp_all <;>
        first | nlinarith [Real.sin_sq_add_cos_sq θ] | (intro h; simp_all)
    · -- i ∉ {p,q}: row i is standard basis e_i
      have hi_row : ∀ k, givensRotation p q θ i k = if i = k then 1 else 0 := by
        intro k; simp only [givensRotation]; split_ifs <;> simp_all
      simp_rw [hi_row, boole_mul, Fintype.sum_ite_eq]
      rw [hG j i hip hiq]; simp [eq_comm]
end

/-- det(G_{pq}(θ)) = 1 when p ≠ q.
    The matrix G differs from I only in the 2×2 principal submatrix at rows/cols {p,q},
    where det [[cos θ, -sin θ], [sin θ, cos θ]] = cos²θ + sin²θ = 1. -/
theorem givensRotation_det {n : ℕ} (p q : Fin n) (_hpq : p ≠ q) (θ : ℝ) :
    (givensRotation p q θ).det = 1 := by
  -- Topological argument: det(G(θ)) is a continuous function ℝ → ℝ whose range ⊆ {1, -1}
  -- (from orthogonality: det² = 1) and whose value at 0 is 1. Since ℝ is connected,
  -- the function must be locally constant, hence constantly 1.
  set f := fun θ => (givensRotation p q θ).det with hf_def
  -- f is continuous (det is a polynomial in entries, entries are cos/sin/constants)
  have hcont : Continuous f := (givensRotation_continuous p q).matrix_det
  -- f(θ) ∈ {1, -1} for all θ: from G·Gᵀ = I we get det(G)·det(Gᵀ) = 1,
  -- and det(Gᵀ) = det(G), so det(G)² = 1.
  have hvals : ∀ θ', f θ' = 1 ∨ f θ' = -1 := by
    intro θ'
    have h1 := congr_arg Matrix.det (givensRotation_orthogonal p q _hpq θ')
    rw [Matrix.det_mul, Matrix.det_transpose, Matrix.det_one] at h1
    exact sq_eq_one_iff.mp (by nlinarith [sq_nonneg (f θ')])
  -- f is locally constant: preimage of each value is clopen
  have hlc : IsLocallyConstant f := by
    rw [IsLocallyConstant.iff_isOpen_fiber]
    intro y
    by_cases hy1 : y = 1
    · -- f⁻¹({1}) is open because its complement f⁻¹({-1}) is closed
      subst hy1
      have : f ⁻¹' {1} = (f ⁻¹' {-1})ᶜ := by
        ext θ'; simp only [Set.mem_preimage, Set.mem_singleton_iff, Set.mem_compl_iff]
        exact ⟨fun h => by linarith, fun h => (hvals θ').resolve_right h⟩
      rw [this]; exact (isClosed_singleton.preimage hcont).isOpen_compl
    · by_cases hym1 : y = -1
      · -- f⁻¹({-1}) is open because its complement f⁻¹({1}) is closed
        subst hym1
        have : f ⁻¹' {-1} = (f ⁻¹' {1})ᶜ := by
          ext θ'; simp only [Set.mem_preimage, Set.mem_singleton_iff, Set.mem_compl_iff]
          exact ⟨fun h => by linarith, fun h => (hvals θ').resolve_left h⟩
        rw [this]; exact (isClosed_singleton.preimage hcont).isOpen_compl
      · -- y ∉ {1, -1}: f⁻¹({y}) = ∅ which is open
        convert isOpen_empty
        ext θ'; simp only [Set.mem_preimage, Set.mem_singleton_iff, Set.mem_empty_iff_false,
          iff_false]
        intro h; exact (hvals θ').elim (fun h1 => hy1 (h ▸ h1)) (fun h1 => hym1 (h ▸ h1))
  -- ℝ is connected, so f is constant; f(θ) = f(0) = det(I) = 1
  have hconst : f θ = f 0 := hlc.apply_eq_of_preconnectedSpace θ 0
  simp only [hf_def, givensRotation_zero, Matrix.det_one] at hconst
  exact hconst

/-- G_{pq}(θ) as an element of SO(n). -/
def givensRotationSO {n : ℕ} (p q : Fin n) (hpq : p ≠ q) (θ : ℝ) :
    SpecialOrthogonalGroup n :=
  ⟨givensRotation p q θ, givensRotation_orthogonal p q hpq θ, givensRotation_det p q hpq θ⟩

/-- The path from I to G_{pq}(θ₀) in SO(n) via the interpolation t ↦ G_{pq}(t·θ₀).
    This shows that each Givens rotation is in the path-component of the identity,
    which is the key step for proving SO(n) is connected: if every element of SO(n)
    is a finite product of Givens rotations, and each factor is path-connected to I,
    then SO(n) is path-connected.

    The path is well-defined because:
    - givensRotation is continuous in θ (each entry is cos/sin/constant)
    - At t = 0: G_{pq}(0) = I
    - At t = 1: G_{pq}(θ₀) is the target rotation -/
def givensPath {n : ℕ} (p q : Fin n) (hpq : p ≠ q) (θ : ℝ) :
    Path (⟨1, by simp [Matrix.transpose_one], by simp⟩ : SpecialOrthogonalGroup n)
         (givensRotationSO p q hpq θ) where
  toFun t := givensRotationSO p q hpq (t * θ)
  continuous_toFun := by
    apply Continuous.subtype_mk
    exact (givensRotation_continuous p q).comp (continuous_subtype_val.mul continuous_const)
  source' := by apply Subtype.ext; simp [givensRotationSO]
  target' := by apply Subtype.ext; simp [givensRotationSO]

end GivensRotation

end PhysProof

end

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry CompactSimpleLieGroup.liealgebra_simple
assert_no_sorry CompactSimpleLieGroup.killingForm_negative_definite
assert_no_sorry CompactSimpleLieGroup.center_finite
assert_no_sorry givensRotation_det
assert_no_sorry givensRotation_orthogonal
assert_no_sorry lieDim_pos
assert_no_sorry compact_simple_classification

-- s790: the three (rank, dim) classification results are pure-kernel — they rest on
-- classical logic alone and in particular NOT on `compact_simple_classification`, the
-- Killing–Cartan axiom this file postulates. That independence is the point: they are
-- honest facts about the DynkinType arithmetic, provable without assuming the
-- classification they measure the weakness of.
assert_pure_kernel dynkinType_rank_dim_classifies
assert_pure_kernel dynkinType_dimCollision_sound
assert_pure_kernel dynkinType_rank6_dim78_triple
assert_not_axiom dynkinType_rank_dim_classifies uses compact_simple_classification
end PhysProof
-- ============================================================

-- degenerate-relabel-check: closures + docstring readback
#print axioms PhysProof.compact_simple_classification
open Lean Elab Command in
run_cmd do
  let n := (``PhysProof.compact_simple_classification)
  let d? ← liftCoreM (findDocString? (← getEnv) n)
  logInfo m!"DOC {n} :: {((d?.getD "<none>").take 70).replace "\n" " "}"
#print axioms PhysProof.lieDim
open Lean Elab Command in
run_cmd do
  let n := (``PhysProof.lieDim)
  let d? ← liftCoreM (findDocString? (← getEnv) n)
  logInfo m!"DOC {n} :: {((d?.getD "<none>").take 70).replace "\n" " "}"
