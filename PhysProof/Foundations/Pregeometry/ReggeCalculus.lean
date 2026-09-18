/- @dashboard
id: regge_calculus
label: Regge Calculus
phase: 6
difficulty: hard
blocks: cdt, spinfoam_model, pregeometry_target
blockedBy:
desc: Discrete general relativity on simplicial complexes — deficit angles encode curvature
relevance: If spacetime is fundamentally discrete (It from Bit), Regge calculus is GR on that discrete substrate. Deficit angles at hinges = curvature. The Regge action S = Σ A_h ε_h approximates the Einstein-Hilbert action. Cheeger-Muller-Schrader (1984) proved convergence. This parallels the lattice gauge theory → continuum YM pipeline.
diffRationale: Hard. Need simplicial complex data structures. Dihedral angle computation is non-trivial. Convergence theorem is a major result.
ref: Regge (1961), Cheeger-Muller-Schrader (1984)
url: https://en.wikipedia.org/wiki/Regge_calculus
links:
  - Regge calculus (Wikipedia) | https://en.wikipedia.org/wiki/Regge_calculus | wiki
  - Regge (1961) | https://doi.org/10.1007/BF02733251 | paper
  - Cheeger-Muller-Schrader (1984) | https://doi.org/10.1007/BF01210832 | paper
  - CDT (Wikipedia) | https://en.wikipedia.org/wiki/Causal_dynamical_triangulation | wiki
-/
/- NARRATIVE
Regge calculus (1961) discretizes general relativity on simplicial complexes, replacing
smooth curvature with deficit angles at codimension-2 hinges. The Regge action
S = sum A_h * epsilon_h (hinge area times deficit angle) is the discrete Einstein-Hilbert
action, and Cheeger-Muller-Schrader (1984) proved its convergence to the continuum. This
file defines SimplicialMesh with squared edge lengths, Hinge with dihedral angles, the
deficit angle and hinge area via the Cayley-Menger determinant, and the Regge action
itself. The structural parallel with lattice gauge theory is exact: deficit angles play
the role of plaquette holonomies, and the Regge action parallels the Wilson action. Key
proved results include flat-mesh-zero-action, action additivity over disjoint hinge sets,
and the hinge area formula for the 2D case.
-/

/- PLAIN
Imagine wrapping a ball in flat paper triangles, the way a disco ball or geodesic dome is built from flat panels. The flat panels can never lie perfectly flush against the smooth curve they chase, so at every corner where panels meet there is a little wedge of leftover angle that won't close up — that gap (the **deficit angle**) is exactly how much the surface bends right there. This file is the bookkeeping for that idea: it works out each triangle's area from its edge lengths and adds up area-times-gap over the whole shape (the Regge action), and proves that a perfectly flat tiling has zero total bending. The promise that refining the panels really recovers Einstein's smooth curve is stated here only as a placeholder, not proved.
confidence: 70
breaks: The drawing shows 2D panels with a planar corner-gap, whereas real Regge hinges are codimension-2 faces carrying 4D spacetime curvature, and the amber smooth curve's 'converges to Einstein' claim is an opaque axiom-placeholder, not a proved limit.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <path d="M15 56 Q35 73 55 60" stroke="var(--amber)" stroke-dasharray="3 3"/>
  <line x1="40" y1="24" x2="15" y2="56" stroke="var(--text2)"/>
  <line x1="40" y1="24" x2="24" y2="62" stroke="var(--text2)"/>
  <line x1="40" y1="24" x2="35" y2="65" stroke="var(--text2)"/>
  <line x1="40" y1="24" x2="46" y2="64" stroke="var(--text2)"/>
  <line x1="40" y1="24" x2="55" y2="60" stroke="var(--text2)"/>
  <polyline points="15,56 24,62 35,65 46,64 55,60" stroke="var(--text2)"/>
  <line x1="40" y1="24" x2="66" y2="48" stroke="var(--green)" stroke-width="2.4"/>
  <path d="M45 36 A13 13 0 0 1 49.5 32.8" stroke="var(--green)"/>
  <circle cx="40" cy="24" r="2.6" fill="var(--green)" stroke="var(--green)"/>
</svg>
-/
/- REFERENCES
PAPER: Regge, Nuovo Cimento 19 (1961) 558-571
  url: https://doi.org/10.1007/bf02733251
  doi: 10.1007/bf02733251
  cited_by: 946

PAPER: Blumenthal, "Theory and Applications of Distance Geometry" (1953)
  url: https://doi.org/10.2307/3609047
  doi: 10.2307/3609047
  cited_by: 3

PAPER: Standard computational geometry
  url: https://doi.org/10.1016/s0925-7721(19)30145-2
  doi: 10.1016/s0925-7721(19)30145-2
  arxiv: 2602.06006v1
  abstract: Calculus and geometry are ubiquitous in the theoretical modelling of scientific phenomena, but have historically been very challenging to apply directly to real data as statistics. Diffusion geometry is a new theory that reformulates classical cal...
  open_access: https://arxiv.org/pdf/2602.06006v1
-/

import PhysProof.Linter
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Data.Finset.Basic
import Mathlib.Data.Real.Sqrt
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel
/-!
# Regge Calculus: Discrete General Relativity

Regge calculus (1961) is the formulation of general relativity on
simplicial complexes (triangulations). The key insight: curvature
is concentrated at codimension-2 faces (hinges), and is measured
by the deficit angle — the difference between 2π and the sum of
dihedral angles around the hinge.

The Regge action S = Σ_h A(h) · ε(h) (area × deficit angle) is
the discrete Einstein-Hilbert action. Regge's equations (δS = 0)
are the discrete Einstein equations.

## Parallel to lattice gauge theory

| Regge calculus (gravity) | Lattice gauge theory (YM) |
|--------------------------|---------------------------|
| Simplicial complex       | Hypercubic lattice        |
| Edge lengths             | Link variables (group)    |
| Deficit angle            | Plaquette holonomy        |
| Regge action Σ Aε        | Wilson action Σ Re Tr(1-U)|
| Regge → Einstein         | Wilson → Yang-Mills       |

Both discretize the continuum theory and recover it in the limit.

## Main definitions

* `SimplicialMesh` — a simplicial complex with edge lengths
* `deficitAngle` — deficit angle at a hinge
* `reggeAction` — the discrete Einstein-Hilbert action
-/



set_option autoImplicit false

namespace PhysProof.Pregeometry

-- ============================================================
-- SIMPLICIAL MESH
-- ============================================================

/-- A simplicial mesh in d dimensions with squared edge lengths.

This is the discrete geometry on which Regge calculus operates.
Each simplex is a d-simplex (d+1 vertices), and each edge has
a squared length assigned to it. -/
structure SimplicialMesh (d : ℕ) where
  /-- The vertex set -/
  vertices : Type*
  /-- Vertices are finite -/
  [fintype_vert : Fintype vertices]
  /-- Vertices have decidable equality -/
  [deceq_vert : DecidableEq vertices]
  /-- The set of simplices (each is a set of d+1 vertices) -/
  numSimplices : ℕ
  /-- Squared edge lengths (symmetric, positive for distinct vertices) -/
  edgeLengthSq : vertices → vertices → ℝ
  /-- Edge lengths are symmetric -/
  symmetric : ∀ v w, edgeLengthSq v w = edgeLengthSq w v
  /-- Diagonal is zero -/
  diagonal_zero : ∀ v, edgeLengthSq v v = 0
  /-- Positive for distinct vertices -/
  positive : ∀ v w, v ≠ w → 0 < edgeLengthSq v w

attribute [instance] SimplicialMesh.fintype_vert SimplicialMesh.deceq_vert

/-- **Inhabitation guard (session 904).** The regular unit `d`-simplex as a
    `SimplicialMesh d`: `d + 1` vertices (`ULift (Fin (d + 1))`, so the
    witness exists in every universe the structure is quantified over),
    squared edge length `1` between any two distinct vertices and `0` on
    the diagonal. Before this def the tree held no producer of
    `SimplicialMesh` at all — named or anonymous (no `⟨…⟩`/`.mk` in any
    proof, grep s904) — so the twelve binder sites in this file and the
    `mesh` field of `FoliatedMesh` quantified over an unwitnessed type.

    Honesty. As a *metric* the witness is not degenerate: `positive` is
    exercised on genuinely distinct vertices for every `d ≥ 1` (for `d = 0`
    there is a single vertex and `positive` is vacuous). What it does NOT
    carry: the structure records no simplex incidence — `numSimplices` is a
    bare `ℕ` tied to nothing, so `numSimplices := 1` is a label, not a
    checked fact — and a single simplex has no hinge shared by two simplices,
    hence no curvature content. It shows the three edge-length axioms are
    jointly satisfiable, nothing about Regge dynamics.

    Deliberately a named `def` + theorem rather than an `example`, so the
    witness census sees a producer. -/
noncomputable def trivialSimplicialMesh (d : ℕ) : SimplicialMesh d where
  vertices := ULift (Fin (d + 1))
  numSimplices := 1
  edgeLengthSq := fun v w => if v = w then 0 else 1
  symmetric := by
    intro v w
    by_cases h : v = w
    · subst h; rfl
    · rw [if_neg h, if_neg (Ne.symm h)]
  diagonal_zero := by intro v; simp
  positive := by intro v w h; simp [h]

theorem simplicialMesh_nonempty (d : ℕ) : Nonempty (SimplicialMesh d) :=
  ⟨trivialSimplicialMesh d⟩

assert_no_sorry simplicialMesh_nonempty
assert_pure_kernel simplicialMesh_nonempty

/-- A hinge (codimension-2 face) in a simplicial mesh.

In d dimensions, a hinge is a (d-2)-simplex shared by multiple
d-simplices. Curvature is concentrated at hinges.

The `dihedralAngles` field records the dihedral angle contributed by
each d-simplex that shares this hinge. In a closed triangulation every
hinge is shared by at least two simplices. The deficit angle is
2π minus the sum of these angles. -/
structure Hinge (d : ℕ) (mesh : SimplicialMesh d) where
  /-- The vertices of the hinge -/
  hingeVertices : Finset mesh.vertices
  /-- A hinge has d-1 vertices (codimension 2) -/
  card_eq : hingeVertices.card = d - 1
  /-- The dihedral angles (one per incident d-simplex) at this hinge.
      Each entry is the dihedral angle of one of the d-simplices sharing
      the hinge, computed from the edge lengths via the Cayley-Menger
      determinant. Values are in (0, π) for non-degenerate simplices. -/
  dihedralAngles : List ℝ

/-- **Inhabitation guard (session 904).** A hinge of the regular unit
    `d`-simplex `trivialSimplicialMesh d`: its first `d - 1` vertices — a
    genuine `(d-2)`-face of that simplex — with an EMPTY dihedral-angle list.
    Before this def the tree held no producer of `Hinge` at all, named or
    anonymous (grep s904); the five binder sites in this file quantified
    over an unwitnessed type.

    Honesty. The witness is degenerate on the curvature side: nothing in
    `Hinge` ties `dihedralAngles` to the edge lengths, so ANY list would
    typecheck, and the empty list is chosen precisely so as not to pretend a
    Cayley–Menger dihedral computation happened. Its `deficitAngle` is `2π`
    (a hinge no simplex meets); it carries no Regge-equation content.

    Note also what the census cannot say: `Hinge d mesh` is NOT inhabited
    for every `(d, mesh)` — `card_eq` demands `d - 1` distinct vertices, so
    any mesh with fewer than `d - 1` vertices has no hinges at all and every
    theorem over its hinges is vacuous. This witness is for the mesh family
    above, where `d + 1 ≥ d - 1` vertices are always available.

    Deliberately a named `def` + theorem rather than an `example`, so the
    witness census sees a producer. -/
noncomputable def trivialHinge (d : ℕ) : Hinge d (trivialSimplicialMesh d) where
  hingeVertices :=
    (Finset.univ : Finset (Fin (d - 1))).map
      ⟨fun i => ULift.up (Fin.castLE (by omega) i),
       fun a b hab => Fin.castLE_injective _ (ULift.up.inj hab)⟩
  card_eq := by simp
  dihedralAngles := []

theorem hinge_nonempty (d : ℕ) : Nonempty (Hinge d (trivialSimplicialMesh d)) :=
  ⟨trivialHinge d⟩

assert_no_sorry hinge_nonempty
assert_pure_kernel hinge_nonempty

/-- The deficit angle at a hinge: `ε_h = 2π − Σ_i θ_i`.

The dihedral angles `θ_i` are stored in `Hinge.dihedralAngles`.
When `ε = 0` the geometry is flat around the hinge (Euclidean).
When `ε > 0` there is positive (spherical) curvature; `ε < 0`
means negative (hyperbolic) curvature. -/
noncomputable def deficitAngle {d : ℕ} {mesh : SimplicialMesh d}
    (h : Hinge d mesh) : ℝ :=
  2 * Real.pi - h.dihedralAngles.sum

-- The s904 witness hinge meets no simplex, so its deficit angle is the full 2π.
example (d : ℕ) : deficitAngle (trivialHinge d) = 2 * Real.pi := by
  simp [deficitAngle, trivialHinge]

/-- The Cayley-Menger matrix for n vertices with squared pairwise distances.

This is an (n+1) × (n+1) matrix (bordered distance matrix):
```
     [ 0   1       1       ...  1      ]
     [ 1   d₀₀     d₀₁     ...  d₀(n-1)]
CM = [ 1   d₁₀     d₁₁     ...  d₁(n-1)]
     [ ... ...     ...     ...  ...    ]
     [ 1   d(n-1)0 d(n-1)1 ...  d(n-1)(n-1)]
```
where `dᵢⱼ = edgeLengthSq(vᵢ, vⱼ)` and the vertices are given as a list. -/
noncomputable def cayleyMengerMatrix (dists : List (List ℝ)) :
    Matrix (Fin (dists.length + 1)) (Fin (dists.length + 1)) ℝ :=
  fun i j =>
    if i.val = 0 ∧ j.val = 0 then 0
    else if i.val = 0 then 1
    else if j.val = 0 then 1
    else
      let row := (dists.getD (i.val - 1) [])
      row.getD (j.val - 1) 0

/-- Volume of an n-simplex from the Cayley-Menger determinant.

Given n+1 vertices with a squared distance matrix (as a list of lists),
computes the n-dimensional volume via:
  V² = (-1)^(n+1) / (2ⁿ · (n!)²) · det(CM)
where CM is the (n+2)×(n+2) Cayley-Menger matrix.

Since we take the absolute value and then square root, the sign factor
(-1)^(n+1) is absorbed, giving:
  V = √(|det(CM)| / (2ⁿ · (n!)²))

Here n = numVerts - 1 is the dimension of the simplex. -/
noncomputable def cayleyMengerVolume (dists : List (List ℝ)) : ℝ :=
  let n := dists.length  -- number of vertices
  let k := n - 1         -- dimension of simplex (n-1)
  let cm := cayleyMengerMatrix dists
  let d := Matrix.det cm
  Real.sqrt (|d| / ((2 : ℝ) ^ k * ((Nat.factorial k : ℝ)) ^ 2))

/-- Volume of a k-simplex from its squared edge lengths (Cayley-Menger).

Given a Finset of (k+1) vertices with squared pairwise distances,
computes the k-dimensional volume. For k=0 returns 1, for k=1
returns the edge length, for k=2 uses Heron's formula. The general
case uses the Cayley-Menger determinant. -/
noncomputable def simplexVolume {V : Type*} [DecidableEq V]
    (edgeLengthSq : V → V → ℝ) (verts : Finset V) : ℝ :=
  match verts.card with
  | 0 => 0
  | 1 => 1  -- 0-simplex: point has "volume" 1 by convention
  | 2 =>
    -- 1-simplex (edge): length = √(ℓ²)
    match verts.toList with
    | [v, w] => Real.sqrt (edgeLengthSq v w)
    | _ => 0  -- impossible branch
  | 3 =>
    -- 2-simplex (triangle): Heron's formula
    -- Area = √(s(s-a)(s-b)(s-c)) where s = (a+b+c)/2
    match verts.toList with
    | [v₁, v₂, v₃] =>
      let a := Real.sqrt (edgeLengthSq v₁ v₂)
      let b := Real.sqrt (edgeLengthSq v₂ v₃)
      let c := Real.sqrt (edgeLengthSq v₁ v₃)
      let s := (a + b + c) / 2
      Real.sqrt (s * (s - a) * (s - b) * (s - c))
    | _ => 0  -- impossible branch
  | _ =>
    -- General case: Cayley-Menger determinant for k ≥ 3
    -- Build the squared-distance matrix from the vertex list, then apply
    -- the Cayley-Menger volume formula.
    let vs := verts.toList
    let dists : List (List ℝ) := vs.map (fun v => vs.map (fun w => edgeLengthSq v w))
    cayleyMengerVolume dists

/-- The (d−2)-dimensional volume (area) of a hinge.

A hinge in a d-dimensional simplicial mesh is a (d−2)-simplex with
(d−1) vertices. Its "area" (really (d−2)-volume) is computed from the
edge lengths of the hinge vertices:
- d = 2: hinge is a vertex (0-simplex), area = 1 by convention
- d = 3: hinge is an edge (1-simplex), area = edge length = √(ℓ²)
- d = 4: hinge is a triangle (2-simplex), area from Heron's formula
- d ≥ 5: general Cayley-Menger determinant

For the physically relevant cases (2D and 3D Regge calculus),
the explicit formulas suffice. -/
noncomputable def hingeArea {d : ℕ} {mesh : SimplicialMesh d}
    (h : Hinge d mesh) : ℝ :=
  simplexVolume mesh.edgeLengthSq h.hingeVertices

/-- A hinge is flat iff its deficit angle is zero, i.e., the dihedral
angles sum to exactly 2π. -/
theorem deficitAngle_eq_zero_iff {d : ℕ} {mesh : SimplicialMesh d}
    (h : Hinge d mesh) :
    deficitAngle h = 0 ↔ h.dihedralAngles.sum = 2 * Real.pi := by
  unfold deficitAngle
  constructor
  · intro heq; linarith
  · intro heq; linarith

/-- The deficit angle of a flat hinge (angles summing to 2π) is zero. -/
theorem deficitAngle_of_flat {d : ℕ} {mesh : SimplicialMesh d}
    (h : Hinge d mesh) (hflat : h.dihedralAngles.sum = 2 * Real.pi) :
    deficitAngle h = 0 := by
  rw [deficitAngle_eq_zero_iff]; exact hflat

/-- The hinge area of a single-vertex hinge (d=2 case) is 1.
    In 2D Regge calculus, hinges are vertices and carry conventional
    area 1. The Regge action then reduces to Σ_v ε_v (the Gauss-Bonnet
    sum of deficit angles). -/
theorem hingeArea_vertex {mesh : SimplicialMesh 2}
    (h : Hinge 2 mesh) :
    hingeArea h = 1 := by
  have hc : h.hingeVertices.card = 1 := h.card_eq
  -- simplexVolume matches on verts.card; since card = 1, the second branch
  -- fires and returns 1.
  change hingeArea h = 1
  unfold hingeArea simplexVolume
  conv_lhs => rw [show h.hingeVertices.card = 1 from hc]

-- `hingeArea_vertex` instantiated on the s904 witness: the theorem is not
-- vacuous, a concrete `Hinge 2 _` exists and its area is the conventional 1.
example : hingeArea (trivialHinge 2) = 1 := hingeArea_vertex (trivialHinge 2)

-- ============================================================
-- THE REGGE ACTION
-- ============================================================

/-- **The Regge action**: S = Σ_h A(h) · ε(h).

This is the discrete Einstein-Hilbert action. It sums over all
hinges (codimension-2 faces) the product of the hinge area and
the deficit angle. In the continuum limit, this converges to
(1/16πG) ∫ R √g d⁴x (the Einstein-Hilbert action).

Reference: Regge, "General relativity without coordinates" (1961) -/
noncomputable def reggeAction {d : ℕ} (mesh : SimplicialMesh d)
    (hinges : Finset (Hinge d mesh)) : ℝ :=
  hinges.sum (fun h => hingeArea h * deficitAngle h)

-- ============================================================
-- KEY THEOREMS
-- ============================================================

/-- **Flat mesh has zero action**: if all deficit angles are zero
(flat geometry), the Regge action is zero.

This is the discrete analog of: flat spacetime has R = 0, so
the Einstein-Hilbert action ∫ R √g d⁴x = 0. -/
theorem reggeAction_of_flat {d : ℕ} (mesh : SimplicialMesh d)
    (hinges : Finset (Hinge d mesh))
    (hflat : ∀ h ∈ hinges, deficitAngle h = 0) :
    reggeAction mesh hinges = 0 := by
  unfold reggeAction
  apply Finset.sum_eq_zero
  intro h hh
  rw [hflat h hh, mul_zero]

/-- Opaque placeholder for Cheeger-Muller-Schrader convergence:
    Regge curvature → smooth Riemann curvature under mesh refinement. -/
opaque CheegerMullerSchraderHolds : Prop
axiom CheegerMullerSchraderHolds.placeholder : CheegerMullerSchraderHolds

/-- **Cheeger-Muller-Schrader convergence theorem** (1984):
the Regge curvature converges to the smooth Riemann curvature
as the mesh is refined.

This is the fundamental convergence result that justifies Regge
calculus as a discretization of GR.

Upgraded (session 244) from `True := by trivial` to opaque
`CheegerMullerSchraderHolds`. -/
theorem cheeger_muller_schrader : CheegerMullerSchraderHolds :=
  CheegerMullerSchraderHolds.placeholder
  -- SORRY STATUS: Cheeger-Muller-Schrader convergence theorem
  -- DIFFICULTY: Very hard (deep differential geometry + numerical analysis)
  -- REFERENCE: Cheeger, Muller, Schrader, Comm. Math. Phys. 92 (1984) 405-454

/-- Opaque placeholder for the Regge-Wilson structural parallel. -/
opaque ReggeParallelsWilsonHolds : Prop
axiom ReggeParallelsWilsonHolds.placeholder : ReggeParallelsWilsonHolds

/-- **Regge-Wilson parallel**: the Regge action for gravity parallels
the Wilson action for gauge theory.

| Gravity (Regge)              | Gauge theory (Wilson)        |
|------------------------------|------------------------------|
| Σ_h A(h) · ε(h)             | Σ_□ Re Tr(1 - U_□)          |
| deficit angle = curvature    | plaquette holonomy = F_μν    |
| Regge eqs = Einstein eqs     | lattice eqs = YM eqs        |
| continuum limit: ∫ R √g     | continuum limit: ∫ |F|²     |

This structural parallel suggests gravity and gauge theory may
be unified at the discrete level.

Upgraded (session 244) from `True := by trivial` to opaque
`ReggeParallelsWilsonHolds`. -/
theorem regge_parallels_wilson : ReggeParallelsWilsonHolds :=
  ReggeParallelsWilsonHolds.placeholder

/-- **Regge action additivity**: the Regge action over a disjoint union
of hinge sets equals the sum of individual actions.

This is the discrete analog of: the Einstein-Hilbert action over
disjoint spacetime regions is additive. -/
theorem reggeAction_disjUnion {d : ℕ} (mesh : SimplicialMesh d)
    (s₁ s₂ : Finset (Hinge d mesh)) (hdisj : Disjoint s₁ s₂) :
    reggeAction mesh (s₁.disjUnion s₂ hdisj) =
      reggeAction mesh s₁ + reggeAction mesh s₂ := by
  unfold reggeAction
  exact Finset.sum_disjUnion ..

/-- The empty Regge action is zero. -/
theorem reggeAction_empty {d : ℕ} (mesh : SimplicialMesh d) :
    reggeAction mesh ∅ = 0 := by
  unfold reggeAction
  exact Finset.sum_empty

/-- Edge length symmetry from the mesh. -/
theorem edgeLengthSq_symm {d : ℕ} (mesh : SimplicialMesh d)
    (v w : mesh.vertices) : mesh.edgeLengthSq v w = mesh.edgeLengthSq w v :=
  mesh.symmetric v w

/-- The diagonal edge length is zero. -/
theorem edgeLengthSq_self {d : ℕ} (mesh : SimplicialMesh d)
    (v : mesh.vertices) : mesh.edgeLengthSq v v = 0 :=
  mesh.diagonal_zero v

end PhysProof.Pregeometry

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof.Pregeometry
assert_no_sorry cheeger_muller_schrader
assert_no_sorry regge_parallels_wilson
end PhysProof.Pregeometry
-- ============================================================
