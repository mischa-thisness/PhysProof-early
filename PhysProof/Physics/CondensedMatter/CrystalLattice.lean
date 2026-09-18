/- @dashboard
id: crystal_lattice
label: Crystal Lattice
phase: 1
difficulty: medium
blocks: tight_binding, bloch_theory
blockedBy:
desc: Bravais lattice, reciprocal lattice, Brillouin zone, periodic potential
relevance: Foundation for all solid-state physics -- periodic structures that produce band gaps
diffRationale: Definitions (position, reciprocalBasis, BrillouinZone) are proved and guard-protected. The duality spec reciprocalBasis_dual (b_i·a_j = 2π δ_ij) was proved s649 via the linearIndependent → basisMatrix-invertibility bridge plus a PiLp inner-product expansion; the file is now sorry-free.
ref: Ashcroft & Mermin, Solid State Physics, Ch. 4-5
url: https://en.wikipedia.org/wiki/Bravais_lattice
links:
  - Crystal structure | https://en.wikipedia.org/wiki/Crystal_structure | wiki
  - Bravais lattice | https://en.wikipedia.org/wiki/Bravais_lattice | wiki
  - Space group | https://en.wikipedia.org/wiki/Space_group | wiki
  - Reciprocal lattice | https://en.wikipedia.org/wiki/Reciprocal_lattice | wiki
  - Brillouin zone | https://en.wikipedia.org/wiki/Brillouin_zone | wiki
  - Mathlib: EuclideanSpace | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/PiL2.html | mathlib
  - Mathlib: LinearIndependent | https://leanprover-community.github.io/mathlib4_docs/Mathlib/LinearAlgebra/LinearIndependent.html | mathlib
  - Ashcroft & Mermin, Solid State Physics | https://en.wikipedia.org/wiki/Ashcroft_and_Mermin | edu
  - Allen 2011: A Brief Introduction to Band Structure in Three Dimensions | https://arxiv.org/abs/1105.0220 | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-17
---
# Crystal Lattice Foundations

This file defines the mathematical structures underlying
[crystalline solids](https://en.wikipedia.org/wiki/Crystal_structure):
[Bravais lattices](https://en.wikipedia.org/wiki/Bravais_lattice),
[reciprocal lattices](https://en.wikipedia.org/wiki/Reciprocal_lattice),
and [Brillouin zones](https://en.wikipedia.org/wiki/Brillouin_zone).

## Main definitions

* `PhysProof.BravaisLattice` -- a d-dimensional Bravais lattice with linearly independent basis
* `PhysProof.LatticeSiteVec` -- integer coordinates identifying a lattice site
* `PhysProof.ReciprocalLattice` -- the dual lattice in momentum space
* `PhysProof.BrillouinZone` -- the Wigner-Seitz cell of the reciprocal lattice
* `PhysProof.PeriodicPotential` -- a potential invariant under lattice translations

## Physics context

A crystal is a solid whose atoms are arranged in a periodic pattern.
The periodicity is captured by a [Bravais lattice](https://en.wikipedia.org/wiki/Bravais_lattice)
Lambda in R^d: a discrete subgroup of translations that maps the crystal
onto itself. The [reciprocal lattice](https://en.wikipedia.org/wiki/Reciprocal_lattice)
Lambda* lives in momentum space and controls the allowed electron momenta
([Bloch's theorem](https://en.wikipedia.org/wiki/Bloch%27s_theorem)).

In 3D, there are exactly 14 Bravais lattice types (cubic, hexagonal, etc.),
classified by [space group](https://en.wikipedia.org/wiki/Space_group)
symmetries. The [Brillouin zone](https://en.wikipedia.org/wiki/Brillouin_zone)
is the fundamental domain for crystal momentum k -- it determines where
band gaps can appear.

## Connection to Yang-Mills

Crystal lattices are the physical context for
[band gaps](https://en.wikipedia.org/wiki/Band_gap), which are the
condensed-matter analogue of the
[Yang-Mills mass gap](https://www.claymath.org/millennium/yang-mills-the-maths-gap/).
Both are spectral gaps of Hamiltonians -- `HasMassGap` applied to different
operators. The lattice structure defined here feeds into `TightBinding.lean`
and `BlochTheory.lean`, which establish band gaps as instances of the
same `HasMassGap` predicate used for Yang-Mills.
-/

/- PLAIN
A crystal is like wallpaper whose pattern repeats forever in fixed steps (the grey lattice dots), and this file pins down both the repeating **step-vectors** and a matched second set of **measuring rulers** — the **reciprocal lattice** — built so each ruler reads exactly one unit along its own step direction and zero along every other (the green arrows meeting at a right angle). The hard part proved here is that these two grids really are perfectly matched partners (the b·a = 2π·δ duality), guaranteed by the fact that the original step-vectors all point in genuinely different directions. The file also carves space into the patch nearest the center point (the amber square) — the region closer to home than to any neighboring grid point, like dividing a map into the area nearest each post office.
confidence: 70
breaks: Real and reciprocal space share one set of axes here (true only for a square lattice); the 2π normalization and the on-diagonal 'reads exactly one' case aren't shown, and the inner-product/invertibility proof has no visual counterpart.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="40" cy="42" r="2.4" fill="var(--text2)" stroke="var(--text2)"/>
  <circle cx="66" cy="42" r="2.4" fill="var(--text2)" stroke="var(--text2)"/>
  <circle cx="14" cy="42" r="2.4" fill="var(--text2)" stroke="var(--text2)"/>
  <circle cx="40" cy="16" r="2.4" fill="var(--text2)" stroke="var(--text2)"/>
  <circle cx="40" cy="68" r="2.4" fill="var(--text2)" stroke="var(--text2)"/>
  <rect x="27" y="29" width="26" height="26" stroke="var(--amber)"/>
  <line x1="40" y1="42" x2="63" y2="42" stroke="var(--green)" stroke-width="2.4"/>
  <polyline points="59,39 63,42 59,45" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="40" y1="42" x2="40" y2="19" stroke="var(--green)" stroke-width="2.4"/>
  <polyline points="37,23 40,19 43,23" stroke="var(--green)" stroke-width="2.4"/>
  <polyline points="47,42 47,35 40,35" stroke="var(--green)"/>
</svg>
-/

/- REFERENCES
TEXTBOOK: Ashcroft & Mermin, Solid State Physics
  url: https://doi.org/10.1126/science.197.4305.753-a
  doi: 10.1126/science.197.4305.753-a
  cited_by: 1
  "Ch. 4-5: Bravais lattices, reciprocal lattices, Brillouin zones, and the 14 Bravais lattice types in 3D"

TEXTBOOK: Kittel, Introduction to Solid State Physics
  url: https://doi.org/10.1063/1.3060399
  doi: 10.1063/1.3060399
  cited_by: 69
  "Ch. 1-2: crystal structure, lattice types, reciprocal lattice, and diffraction conditions"

TEXTBOOK: Grosso & Parravicini, Solid State Physics
  url: https://doi.org/10.1016/b978-0-12-385030-0.00018-9
  doi: 10.1016/b978-0-12-385030-0.00018-9
  "Ch. 1: crystal symmetries, Bravais lattices, point groups, and space groups"

PAPER: [Asbóth et al., A Short Course on Topological Insulators; Ashcroft & Mermin, Solid State Physics](https://link.springer.com/book/10.1007/978-3-319-25607-8)
  url: https://link.springer.com/book/10.1007/978-3-319-25607-8
  doi: 10.1007/978-3-319-25607-8
  cited_by: 863
-/

/- NARRATIVE
This file formalizes the mathematical structure of crystals — the periodic arrangements
of atoms that underpin all of solid-state physics — giving a machine-checked foundation
for reasoning about electronic band structure, diffraction, and spectral gaps in
materials. The formalization follows the standard treatment in Ashcroft and Mermin
(Chapters 4-5) and Kittel (Chapters 1-2), defining a d-dimensional Bravais lattice as a
collection of d linearly independent basis vectors in Mathlib's EuclideanSpace, with
lattice sites indexed by integer coordinate vectors in Z^d. The reciprocal lattice is
constructed explicitly via the matrix formula 2pi (A^T)^{-1}, where A is the basis
matrix, and the first Brillouin zone is defined as the Wigner-Seitz cell of the
reciprocal lattice — the set of momenta k closer to the origin than to any nonzero
reciprocal lattice vector G. This formalization captures the mathematical machinery that
governs real-world X-ray diffraction (the von Laue condition), electron band structure
(Bloch's theorem restricts crystal momentum to the Brillouin zone), and the 14 Bravais
lattice types that classify all three-dimensional crystals. Crucially for PhysProof's
architecture, the PeriodicPotential structure feeds directly into TightBinding and
BlochTheory, where band gaps are shown to be instances of the same HasMassGap predicate
used for Yang-Mills — making the condensed-matter spectral gap a concrete, physically
validated case of the abstract mass gap concept. All three declarations that previously
carried sorry's — position, reciprocalBasis, and BrillouinZone — are fully proved and
protected by assert_no_sorry regression guards. The honest gap opened by the s647 audit —
reciprocalBasis_dual, the duality spec b_i·a_j = 2π δ_ij that the reciprocal-basis
construction is intended to satisfy — was proved s649: the bridge from the structure's
linearIndependent field to invertibility of the basis matrix is now formalized (via
Matrix.linearIndependent_rows_iff_isUnit), so the file is sorry-free.
-/

import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.LinearAlgebra.Matrix.NonsingularInverse
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

namespace PhysProof

open scoped ComplexConjugate
open Matrix

/-- A Bravais lattice in d dimensions, specified by d linearly independent
basis vectors a_1, ..., a_d in ℝ^d.

A Bravais lattice Lambda is the set of all integer linear combinations of
the basis vectors: Lambda = {n_1 a_1 + ... + n_d a_d : n_i in ℤ}. This is
the mathematical model of the periodic structure of a crystal: the lattice
captures the translational symmetry of the atomic arrangement.

In 3D, there are exactly 14 distinct Bravais lattice types (cubic, FCC,
BCC, hexagonal, etc.), classified by their point group symmetries. The
linear independence condition ensures the lattice is d-dimensional (not
degenerate to a lower-dimensional sublattice).

Reference: Ashcroft & Mermin, Solid State Physics, Ch. 4. -/
structure BravaisLattice (d : ℕ) where
  /-- The lattice basis vectors a₁, ..., a_d -/
  basis : Fin d → EuclideanSpace ℝ (Fin d)
  /-- The basis vectors are linearly independent -/
  linearIndependent : LinearIndependent ℝ basis

/-- **Inhabitation guard (session 904).** The simple (hyper)cubic lattice
    ℤ^d ⊂ ℝ^d with unit lattice constant: the basis is the standard
    orthonormal basis e₁, …, e_d of `EuclideanSpace ℝ (Fin d)`, and linear
    independence is inherited from orthonormality. This witness is NOT
    degenerate — it is a genuine Bravais lattice for every `d` (the cubic P
    lattice of Ashcroft & Mermin Ch. 4 in d = 3; for d = 0 it is the empty
    lattice, where the linear-independence field holds vacuously). What it
    does not carry: any lattice constant other than 1, any non-cubic type
    (FCC / BCC / hexagonal …), or any statement about *other* inhabitants of
    `BravaisLattice d`. Before this def the tree had no named producer of
    `BravaisLattice` at all (s845 witness census: 13 binder sites, empty
    witness list; no anonymous `⟨…⟩` witness exists to lift). Named `def`
    rather than `example` so the census sees a producer. -/
noncomputable def cubicBravaisLattice (d : ℕ) : BravaisLattice d where
  basis := ⇑(EuclideanSpace.basisFun (Fin d) ℝ)
  linearIndependent := (EuclideanSpace.basisFun (Fin d) ℝ).orthonormal.linearIndependent

theorem bravaisLattice_nonempty (d : ℕ) : Nonempty (BravaisLattice d) :=
  ⟨cubicBravaisLattice d⟩

assert_no_sorry bravaisLattice_nonempty
assert_pure_kernel bravaisLattice_nonempty

/-- Use-check for the guard above: the i-th basis vector of the cubic
    lattice is the i-th standard unit vector, so the witness is the lattice
    it claims to be (and, for `d ≥ 1`, is visibly nonzero). -/
theorem cubicBravaisLattice_basis (d : ℕ) (i : Fin d) :
    (cubicBravaisLattice d).basis i = EuclideanSpace.single i 1 :=
  EuclideanSpace.basisFun_apply (Fin d) ℝ i

/-- A lattice site, identified by integer coordinates (n_1, ..., n_d)
in the lattice basis.

The actual position of a lattice site with coordinates n is
R = n_1 a_1 + ... + n_d a_d, computed by `BravaisLattice.position`.
Using integer coordinates rather than real positions makes lattice
translations exact (no floating-point rounding) and provides a natural
identification with the group ℤ^d of lattice translations. -/
def LatticeSiteVec (d : ℕ) := Fin d → ℤ

/-- The position of a lattice site in ℝ^d, given by the integer linear
combination R = sum_i n_i a_i of the lattice basis vectors.

This maps the abstract integer coordinates (n_1, ..., n_d) to the
physical position vector in Euclidean space. -/
noncomputable def BravaisLattice.position {d : ℕ} (_L : BravaisLattice d)
    (_n : LatticeSiteVec d) : EuclideanSpace ℝ (Fin d) :=
  Finset.univ.sum fun i : Fin d => ((_n i : ℤ) : ℝ) • _L.basis i

/-- The reciprocal lattice: the dual lattice in momentum space.

*Intended* reciprocal lattice vectors b_1, ..., b_d satisfy the
orthogonality relation b_i . a_j = 2 pi delta_{ij}. The reciprocal
lattice Lambda* is the set of all integer linear combinations of the
b_i. It controls the allowed electron momenta via Bloch's theorem:
crystal momenta k and k + G (where G is a reciprocal lattice vector)
label the same physical state.

**Honesty note (s647 audit).** This type is a constraint-free alias —
any d-tuple of vectors inhabits it; the orthogonality relation above is
NOT enforced by the type. The duality property of the concrete
construction `BravaisLattice.reciprocalBasis` is stated separately as
`reciprocalBasis_dual` (proved s649).

The Fourier transform of a lattice-periodic function has support only on
reciprocal lattice vectors, which is why the reciprocal lattice governs
diffraction patterns and selection rules.

Reference: Ashcroft & Mermin, Solid State Physics, Ch. 5. -/
def ReciprocalLattice (d : ℕ) (_L : BravaisLattice d) :=
  Fin d → EuclideanSpace ℝ (Fin d)

/-- The matrix of basis vectors: A_ij = (a_i)_j, where a_i is viewed
as a function Fin d → ℝ via the EuclideanSpace equivalence. -/
noncomputable def BravaisLattice.basisMatrix {d : ℕ}
    (L : BravaisLattice d) : Matrix (Fin d) (Fin d) ℝ :=
  Matrix.of fun i j => (EuclideanSpace.equiv (Fin d) ℝ (L.basis i)) j

/-- Construct the reciprocal basis, *intended* to satisfy
b_i · a_j = 2π δ_{ij}.

The reciprocal basis vectors are the rows of 2π (Aᵀ)⁻¹ where A is the
matrix of basis vectors. Equivalently, b_i = 2π (A⁻¹)ᵀ e_i, the i-th
column of 2π (A⁻¹)ᵀ.

**Honesty note (s647 audit; discharged s649).** `A⁻¹` here is Mathlib's
total-function matrix inverse, which silently returns the junk value `0`
for non-invertible matrices. The bridge from the structure's
`linearIndependent` field to invertibility of `basisMatrix` is now
formalized (s649, via `Matrix.linearIndependent_rows_iff_isUnit`), and
the duality relation `b_i · a_j = 2π δ_{ij}` is proved as the theorem
`reciprocalBasis_dual` below — no longer merely a docstring claim. -/
noncomputable def BravaisLattice.reciprocalBasis {d : ℕ}
    (_L : BravaisLattice d) : ReciprocalLattice d _L :=
  let A := _L.basisMatrix
  let B := (2 * Real.pi) • A⁻¹ᵀ
  fun i => (EuclideanSpace.equiv (Fin d) ℝ).symm (fun j => B i j)

/-- **Duality spec for the reciprocal basis (open target):**
`⟪b_i, a_j⟫ = 2π δ_{ij}` — the defining property a reciprocal basis must
satisfy (Ashcroft & Mermin, Solid State Physics, Ch. 5, eq. 5.4).
Consumers of `reciprocalBasis` (`BrillouinZone`, `BlochTheory`) rely on
this relation; until it is proved, the construction is unverified and
this typed sorry tracks the gap. -/
theorem BravaisLattice.reciprocalBasis_dual {d : ℕ} (L : BravaisLattice d)
    (i j : Fin d) :
    @inner ℝ _ _ (L.reciprocalBasis i) (L.basis j) =
      2 * Real.pi * (if i = j then 1 else 0) := by
  -- Proved s649. Path: (1) `L.basisMatrix` is invertible — transport
  -- `L.linearIndependent` across the continuous linear equivalence
  -- `EuclideanSpace.equiv` to linear independence of the rows of
  -- `basisMatrix`, then use `Matrix.linearIndependent_rows_iff_isUnit`;
  -- (2) expand the inner product via `PiLp.inner_apply` so the LHS becomes
  -- `2π +- ∑ k, (A⁻¹) k i +- A j k = 2π +- (A * A⁻¹) j i`; (3) close with
  -- `Matrix.mul_nonsing_inv` and `Matrix.one_apply`.
  classical
  -- Abbreviation for the basis matrix A (kept as `L.basisMatrix` in the term,
  -- not a `set`, so the `reciprocalBasis`/`basisMatrix` unfolding in Step 2
  -- stays consistent on both sides of each component equality).
  -- Step 1: the basis matrix is a unit.
  have hrows : LinearIndependent ℝ (L.basisMatrix).row := by
    have hmap : LinearIndependent ℝ
        ((EuclideanSpace.equiv (Fin d) ℝ).toLinearEquiv.toLinearMap ∘ L.basis) :=
      L.linearIndependent.map' (EuclideanSpace.equiv (Fin d) ℝ).toLinearEquiv.toLinearMap
        (LinearMap.ker_eq_bot.mpr (EuclideanSpace.equiv (Fin d) ℝ).toLinearEquiv.injective)
    -- `A.row i = fun k => e (L.basis i) k = e (L.basis i)` (eta).
    have hrow_eq : (L.basisMatrix).row =
        (EuclideanSpace.equiv (Fin d) ℝ).toLinearEquiv.toLinearMap ∘ L.basis := by
      funext i k
      simp only [Matrix.row_def, BravaisLattice.basisMatrix, Matrix.of_apply,
        Function.comp_apply, LinearEquiv.coe_coe,
        ContinuousLinearEquiv.coe_toLinearEquiv]
    rw [hrow_eq]
    exact hmap
  have hunit : IsUnit L.basisMatrix := Matrix.linearIndependent_rows_iff_isUnit.mp hrows
  have hdet : IsUnit L.basisMatrix.det := (Matrix.isUnit_iff_isUnit_det _).mp hunit
  have hAAinv : L.basisMatrix * (L.basisMatrix)⁻¹ = 1 :=
    Matrix.mul_nonsing_inv L.basisMatrix hdet
  -- Step 2: expand the inner product into a coordinate sum.
  rw [PiLp.inner_apply]
  -- each term: ⟪(reciprocalBasis i) k, (basis j) k⟫_ℝ
  --          = (basis j) k * (reciprocalBasis i) k
  --          = A j k * (2π * A⁻¹ k i)
  --          = 2π * (A⁻¹ k i * A j k).
  have hterm : ∀ k : Fin d,
      (inner ℝ ((L.reciprocalBasis i).ofLp k) ((L.basis j).ofLp k)) =
        (2 * Real.pi) * ((L.basisMatrix)⁻¹ k i * L.basisMatrix j k) := by
    intro k
    -- Component values. `reciprocalBasis i = toLp ((2π) • A⁻ᵀ row i)`, so its
    -- k-th coordinate is `(2π) • A⁻ᵀ i k = 2π * A⁻¹ k i`; `basis j`'s k-th
    -- coordinate is `A j k` by definition of `basisMatrix`.
    have hrec : (L.reciprocalBasis i).ofLp k
        = (2 * Real.pi) * (L.basisMatrix)⁻¹ k i := by
      simp only [BravaisLattice.reciprocalBasis, WithLp.ofLp_toLp,
        EuclideanSpace.equiv, PiLp.continuousLinearEquiv_symm_apply,
        Matrix.smul_apply, smul_eq_mul, Matrix.transpose_apply]
    have hbas : (L.basis j).ofLp k = L.basisMatrix j k := rfl
    rw [hrec, hbas]
    -- `⟪a, b⟫_ℝ = conj a * b = a * b` (star on ℝ is the identity).
    rw [show (inner ℝ (2 * Real.pi * L.basisMatrix⁻¹ k i) (L.basisMatrix j k) : ℝ)
        = (2 * Real.pi * L.basisMatrix⁻¹ k i) * L.basisMatrix j k from
        RCLike.inner_apply' (𝕜 := ℝ) _ _ |>.trans (by rw [conj_trivial])]
    ring
  rw [Finset.sum_congr rfl (fun k _ => hterm k), ← Finset.mul_sum]
  -- ∑ k, A⁻¹ k i * A j k = (A * A⁻¹) j i
  have hsum : (∑ k : Fin d, (L.basisMatrix)⁻¹ k i * L.basisMatrix j k)
      = (L.basisMatrix * (L.basisMatrix)⁻¹) j i := by
    rw [Matrix.mul_apply]
    exact Finset.sum_congr rfl (fun k _ => by ring)
  rw [hsum, hAAinv, Matrix.one_apply]
  -- (if j = i then 1 else 0) vs (if i = j then 1 else 0)
  by_cases h : i = j
  · simp [h]
  · rw [if_neg (fun hji => h hji.symm), if_neg h]

/-- A reciprocal lattice vector G = sum_i n_i b_i for integer coordinates n.

Reciprocal lattice vectors play a central role in solid-state physics:
they determine the Bragg diffraction conditions (von Laue condition),
the Brillouin zone boundaries, and the Umklapp processes in phonon
scattering. -/
noncomputable def BravaisLattice.reciprocalLatticeVec {d : ℕ}
    (L : BravaisLattice d) (n : LatticeSiteVec d) : EuclideanSpace ℝ (Fin d) :=
  Finset.univ.sum fun i : Fin d => ((n i : ℤ) : ℝ) • L.reciprocalBasis i

/-- The first Brillouin zone: the [Wigner-Seitz cell](https://en.wikipedia.org/wiki/Brillouin_zone)
of the reciprocal lattice. A point k is in the Brillouin zone if it is
closer to the origin than to any other reciprocal lattice point G:
  BZ = {k ∈ ℝ^d | ‖k‖ ≤ ‖k - G‖ for all nonzero reciprocal lattice vectors G}
This is the fundamental domain in momentum space. -/
def BrillouinZone (d : ℕ) (L : BravaisLattice d) : Set (EuclideanSpace ℝ (Fin d)) :=
  { k | ∀ (n : LatticeSiteVec d), n ≠ (fun _ => 0) → ‖k‖ ≤ ‖k - L.reciprocalLatticeVec n‖ }

/-- A periodic potential: V(r + R) = V(r) for all lattice vectors R.
This is the potential that electrons feel in a crystal.

-- gemini-suggest: Formalize Miller indices (hkl) for crystal planes and prove their
-- relation to the reciprocal lattice vectors G = h b1 + k b2 + l b3.
-- STATUS: DEFERRED — Crystallographic detail, not on critical path.
-/
structure PeriodicPotential (d : ℕ) (L : BravaisLattice d) where
  /-- The potential function -/
  potential : EuclideanSpace ℝ (Fin d) → ℝ
  /-- Periodicity: V(r + R) = V(r) for all lattice translations R -/
  periodic : ∀ (r : EuclideanSpace ℝ (Fin d)) (n : LatticeSiteVec d),
    potential (r + L.position n) = potential r

-- Type-check verification
#check @cubicBravaisLattice
#check @bravaisLattice_nonempty
#check @cubicBravaisLattice_basis
#check @BravaisLattice.position
#check @BravaisLattice.basisMatrix
#check @BravaisLattice.reciprocalBasis
#check @BravaisLattice.reciprocalBasis_dual
#check @BravaisLattice.reciprocalLatticeVec
#check @BrillouinZone
#check @PeriodicPotential

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry BravaisLattice.position
assert_no_sorry BravaisLattice.reciprocalBasis
assert_no_sorry BravaisLattice.reciprocalBasis_dual
assert_no_sorry BrillouinZone
end PhysProof
-- ============================================================
