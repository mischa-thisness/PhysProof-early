/- @dashboard
id: tensor_network
label: Tensor Networks
phase: 6
difficulty: medium-hard
blocks: holographic_entropy, pregeometry_target
blockedBy: qd_density_operator
desc: MERA tensor networks, bond dimension, entanglement structure — the discrete holographic dictionary
relevance: Swingle (2012) showed MERA tensor networks look like discrete AdS spacetime. The HaPPY code (Pastawski et al. 2015) proved a discrete Ryu-Takayanagi formula exactly. Tensor networks are the bridge between quantum information (It from Bit) and holographic spacetime (pregeometry). Bond dimension = information capacity per edge = discrete Bekenstein bound.
diffRationale: Medium-hard. Graph theory is well-supported in Mathlib. The tensor contractions and entanglement entropy definitions need careful formalization.
ref: Swingle (2012), Pastawski-Yoshida-Harlow-Preskill (2015)
url: https://en.wikipedia.org/wiki/Tensor_network
links:
  - Tensor network (Wikipedia) | https://en.wikipedia.org/wiki/Tensor_network | wiki
  - MERA (Wikipedia) | https://en.wikipedia.org/wiki/Multiscale_entanglement_renormalization_ansatz | wiki
  - Swingle, Entanglement renormalization and holography (2012) | https://arxiv.org/abs/0905.1317 | paper
  - Pastawski et al., Holographic quantum error-correcting codes (2015) | https://arxiv.org/abs/1503.06237 | paper
  - Ryu-Takayanagi formula (Wikipedia) | https://en.wikipedia.org/wiki/Ryu%E2%80%93Takayanagi_conjecture | wiki
-/
/- NARRATIVE
Tensor networks provide the most concrete realization of the holographic principle: a
graph with tensors at vertices and contracted indices along edges encodes a quantum state
whose entanglement structure mirrors the geometry of the graph. Swingle (2012) showed that
the MERA (Multiscale Entanglement Renormalization Ansatz) naturally produces a discrete
anti-de Sitter geometry, while the HaPPY code (Pastawski et al. 2015) proved an exact
discrete Ryu-Takayanagi formula for perfect tensor networks. This file formalizes
TensorNetwork on SimpleGraph with bond dimensions, MERA with hierarchical scale layers,
and HaPPYCode with its holographic entropy formula S(A) = |minimal cut| * log(chi). The
bond dimension chi plays the role of exp(Area/4G) -- the discrete Bekenstein bound --
making tensor networks the bridge between quantum information and emergent spacetime.
-/

/- PLAIN
Picture a knitted mesh of beads joined by threads, where each thread's thickness — its **bond dimension** — sets how much information can flow along it. To weigh the 'information content' of a patch of mesh (the left beads), you find the cheapest bundle of threads you'd have to snip to cut that patch free, scored by thread thickness — the green snip line here. This file builds the mesh as a graph and defines that snip-cost formula, mirroring how a region's surface, not its bulk, limits what it can store. The one fully-proved statement is just that the formula equals its own definition; that the snip-cost truly matches a quantum state's entanglement or a real surface area (the amber boundary) is only posited, not proven.
confidence: 65
breaks: The scissors-and-mesh picture faithfully captures the graph and the minimal-cut formula that IS defined, but the file only posits — via named axioms (perfect-tensor, bond=Bekenstein, area law), not a proof — that this snip-cost equals a quantum state's entanglement entropy or a real surface area.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="18" y1="26" x2="18" y2="52" stroke="var(--text2)" stroke-width="1.3"/>
  <line x1="18" y1="26" x2="52" y2="18" stroke="var(--text2)" stroke-width="2.6"/>
  <line x1="18" y1="26" x2="52" y2="46" stroke="var(--text2)" stroke-width="2.6"/>
  <line x1="18" y1="52" x2="52" y2="46" stroke="var(--text2)" stroke-width="2.6"/>
  <line x1="18" y1="52" x2="52" y2="70" stroke="var(--text2)" stroke-width="2.6"/>
  <circle cx="18" cy="26" r="3.2" stroke="var(--text2)"/>
  <circle cx="18" cy="52" r="3.2" stroke="var(--text2)"/>
  <circle cx="52" cy="18" r="3" stroke="var(--text2)"/>
  <circle cx="52" cy="46" r="3" stroke="var(--text2)"/>
  <circle cx="52" cy="70" r="3" stroke="var(--text2)"/>
  <polyline points="35,8 31,24 38,40 31,56 36,76" stroke="var(--green)" stroke-width="2.4"/>
  <path d="M66 14 Q74 40 66 72" stroke="var(--amber)" stroke-width="1.6" stroke-dasharray="3 3"/>
</svg>
-/
/- REFERENCES
PAPER: Swingle, "Entanglement Renormalization and Holography", Phys. Rev. D 86 (2012) 065007
  url: https://arxiv.org/abs/0905.1317
  arxiv: 0905.1317
  doi: 10.1103/PhysRevD.86.065007
  cited_by: 700
  "Shows MERA geometry is discretized AdS -- the tensor network / holography connection"

PAPER: Pastawski, Yoshida, Harlow, Preskill, "Holographic quantum error-correcting codes", JHEP 06 (2015) 149
  url: https://arxiv.org/abs/1503.06237
  arxiv: 1503.06237
  doi: 10.1007/JHEP06(2015)149
  cited_by: 900
  "The HaPPY code: perfect tensors realize exact discrete Ryu-Takayanagi"

PAPER: Vidal, "Entanglement Renormalization", Phys. Rev. Lett. 99 (2007) 220405
  url: https://arxiv.org/abs/cond-mat/0512165
  arxiv: cond-mat/0512165
  doi: 10.1103/PhysRevLett.99.220405
  cited_by: 1200
  "Original MERA proposal and its entanglement area law"
-/
import PhysProof.Linter
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Finite
import Mathlib.Data.Fintype.Basic
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel
/-!
# Tensor Networks and Holographic Geometry

Tensor networks provide a discrete model of the holographic principle:
a bulk geometry (the graph) encodes boundary quantum states (the
uncontracted legs). The MERA (Multiscale Entanglement Renormalization
Ansatz) naturally produces a geometry that looks like discrete anti-de
Sitter space, connecting quantum information to spacetime structure.

## Main definitions

* `TensorNetwork` — a tensor network on a graph with bond dimensions
* `MERA` — hierarchical tensor network with scale layers
* `HaPPYCode` — perfect tensor network realizing discrete Ryu-Takayanagi

## Physics context

The HaPPY code (Pastawski, Yoshida, Harlow, Preskill 2015) is a tensor
network where each tensor is "perfect" (maximally entangled across any
bipartition). In this setting, the entanglement entropy of a boundary
region A equals the minimal cut through the bulk separating A from its
complement — this IS the discrete Ryu-Takayanagi formula.

Bond dimension χ plays the role of exp(Area/4G) — the holographic
encoding density. This is the Bekenstein bound in tensor network language.
-/



set_option autoImplicit false

namespace PhysProof.Pregeometry

-- ============================================================
-- TENSOR NETWORK ON A GRAPH
-- ============================================================

/-- A tensor network on a graph.

Each vertex carries a tensor, and each edge carries a bond dimension
(the dimension of the contracted index). Uncontracted boundary legs
represent the physical Hilbert space. -/
structure TensorNetwork (V : Type*) [Fintype V] [DecidableEq V] where
  /-- The graph structure -/
  graph : SimpleGraph V
  /-- Bond dimension on each edge -/
  bondDim : V → V → ℕ
  /-- Bond dimension is symmetric -/
  bondDim_symm : ∀ v w, bondDim v w = bondDim w v
  /-- Bond dimension is zero for non-edges -/
  bondDim_zero : ∀ v w, ¬graph.Adj v w → bondDim v w = 0

/-- The total bond dimension of a tensor network —
the product of all bond dimensions on edges. -/
noncomputable def TensorNetwork.totalBondDim {V : Type*} [Fintype V] [DecidableEq V]
    (tn : TensorNetwork V) : ℕ :=
  haveI : DecidableRel tn.graph.Adj := Classical.decRel _
  tn.graph.edgeFinset.prod (Sym2.lift ⟨tn.bondDim, tn.bondDim_symm⟩)

/-- **Inhabitation guard (session 905).** The edgeless tensor network on `V`:
    graph `⊥` (no edges) and bond dimension `0` on every pair. Both
    coherence fields close by `rfl`. This witness is **degenerate** — it
    carries no tensor, no contraction, no entanglement, and its
    `totalBondDim` is the empty product `1`; it establishes only that the
    field set `bondDim_symm ∧ bondDim_zero` is jointly satisfiable for
    every finite `V`, so the three theorems quantifying over
    `TensorNetwork V` are not vacuous. Named `def` rather than `example`
    so the witness census sees a producer. -/
def trivialTensorNetwork (V : Type*) [Fintype V] [DecidableEq V] : TensorNetwork V where
  graph := ⊥
  bondDim := fun _ _ => 0
  bondDim_symm := fun _ _ => rfl
  bondDim_zero := fun _ _ _ => rfl

theorem tensorNetwork_nonempty (V : Type*) [Fintype V] [DecidableEq V] :
    Nonempty (TensorNetwork V) :=
  ⟨trivialTensorNetwork V⟩

assert_no_sorry tensorNetwork_nonempty
assert_pure_kernel tensorNetwork_nonempty

-- ============================================================
-- MERA (MULTISCALE ENTANGLEMENT RENORMALIZATION ANSATZ)
-- ============================================================

/-- MERA (Multiscale Entanglement Renormalization Ansatz).

A hierarchical tensor network with layers indexed by scale:
- Layer 0: the physical (UV) layer with the most sites
- Layer k+1: coarser scale, fewer sites
- Disentanglers remove short-range entanglement
- Isometries coarse-grain (map 2 sites to 1)

The geometry of MERA looks like a discretization of AdS space:
each layer is a slice of AdS at a different radial depth. -/
structure MERA where
  /-- Number of layers (scales) -/
  numLayers : ℕ
  /-- Number of sites at each layer (decreasing) -/
  sitesPerLayer : Fin (numLayers + 1) → ℕ
  /-- Uniform bond dimension -/
  bondDimension : ℕ
  /-- Sites decrease with layer -/
  sites_decreasing : ∀ k : Fin numLayers,
    sitesPerLayer ⟨k.val + 1, Nat.succ_lt_succ k.isLt⟩ ≤
      sitesPerLayer ⟨k.val, Nat.lt_succ_of_lt k.isLt⟩

/-- The total number of tensors in a MERA network. -/
def MERA.totalTensors (m : MERA) : ℕ :=
  -- Each layer has disentanglers + isometries
  -- Simplified: sum of sites across layers
  Finset.sum Finset.univ (fun k => m.sitesPerLayer k)

-- ============================================================
-- HaPPY CODE (HOLOGRAPHIC QUANTUM ERROR-CORRECTING CODE)
-- ============================================================

/-- **Axiomatic placeholder Prop** asserting that every tensor of a
    hyperbolic HaPPY network with the given bulk/boundary/bond-dimension
    data is a *perfect tensor* (maximally entangled across any
    bipartition of its legs, Pastawski et al. 2015). Opaque so the
    audit can see the Mathlib-debt claim — unfolding this requires
    full tensor-network + maximal-entanglement infrastructure. -/
opaque IsPerfectHaPPY (numBulk numBoundary bondDim : ℕ) : Prop

/-- **Axiom** discharging the placeholder `IsPerfectHaPPY` for any
    candidate HaPPY data. -/
axiom IsPerfectHaPPY.placeholder (numBulk numBoundary bondDim : ℕ) :
    IsPerfectHaPPY numBulk numBoundary bondDim

/-- A HaPPY code (Pastawski-Yoshida-Harlow-Preskill 2015).

A tensor network on a regular hyperbolic tiling where each tensor
is "perfect" — maximally entangled across any bipartition of its
legs. This is the simplest model of holographic duality: the bulk
geometry determines boundary entanglement via minimal cuts.

The HaPPY code proves the discrete Ryu-Takayanagi formula exactly:
S(A) = |minimal cut separating A from Ā| × log(χ) -/
structure HaPPYCode where
  /-- Number of bulk vertices -/
  numBulk : ℕ
  /-- Number of boundary vertices -/
  numBoundary : ℕ
  /-- Bond dimension (uniform) -/
  bondDim : ℕ
  /-- Bond dimension is at least 2 -/
  bondDim_ge : 2 ≤ bondDim
  /-- Each tensor is perfect, encoded by the opaque placeholder Prop
      `IsPerfectHaPPY` and discharged by the named axiom
      `IsPerfectHaPPY.placeholder`. -/
  isPerfect : IsPerfectHaPPY numBulk numBoundary bondDim :=
    IsPerfectHaPPY.placeholder numBulk numBoundary bondDim

/-- The holographic entropy of a boundary region in a HaPPY code.

S(A) = |minimal cut| × log(bondDim)

This is the discrete Ryu-Takayanagi formula. The minimal cut is
the minimum number of edges that must be removed to disconnect
the boundary region A from its complement. -/
noncomputable def HaPPYCode.holographicEntropy (code : HaPPYCode)
    (_minimalCutSize : ℕ) : ℝ :=
  _minimalCutSize * Real.log code.bondDim

/-- **Inhabitation guard (session 905).** The empty HaPPY code: no bulk
    vertex, no boundary vertex, bond dimension `2` (the least value the
    `bondDim_ge` field allows). This witness is **degenerate** — the
    structure records only three naturals and a perfection certificate, so
    no tensor, tiling, or code subspace is carried, and `numBulk = numBoundary
    = 0` is not any tiling at all. The `isPerfect` field is discharged
    explicitly by the named axiom `IsPerfectHaPPY.placeholder`; because
    `IsPerfectHaPPY` is `opaque`, **every** inhabitant of `HaPPYCode` must
    carry that axiom, so this witness is honest about the structure's
    standing: inhabited in the current theory, and inhabited *only* modulo
    that axiom (retiring it without a genuine proof would leave the type
    empty). Named `def` rather than `example` so the witness census sees a
    producer. -/
def trivialHaPPYCode : HaPPYCode where
  numBulk := 0
  numBoundary := 0
  bondDim := 2
  bondDim_ge := le_refl 2
  isPerfect := IsPerfectHaPPY.placeholder 0 0 2

theorem haPPYCode_nonempty : Nonempty HaPPYCode :=
  ⟨trivialHaPPYCode⟩

assert_no_sorry haPPYCode_nonempty

-- ============================================================
-- KEY THEOREMS
-- ============================================================

/-- Legacy opaque MERA placeholder. No dimension or entropy is encoded here.
For ordinary one-dimensional critical MERA the cut bound grows logarithmically
with interval length; a blanket boundary-only law would be incorrect. -/
opaque MeraEntanglementAreaLawHolds : Prop
axiom MeraEntanglementAreaLawHolds.placeholder : MeraEntanglementAreaLawHolds

/-- **Legacy MERA entropy placeholder, not an area-law theorem.**
For ordinary one-dimensional MERA, a cut crosses O(log |A|) layers, giving
an O(log |A|) entropy bound at fixed bond dimension. Critical states can
saturate logarithmic scaling although the interval has only two endpoints.
Higher-dimensional boundary-law statements require their own hypotheses.

The opaque proposition and its existing axiom are retained; they encode no
entropy, region or dimension, and prove none of these scaling statements.
Reference: Evenbly & Vidal, Phys. Rev. B 89 (2014), 235113,
https://doi.org/10.1103/PhysRevB.89.235113. -/
theorem mera_entanglement_area_law : MeraEntanglementAreaLawHolds :=
  MeraEntanglementAreaLawHolds.placeholder
  -- SORRY STATUS: MERA area law
  -- DIFFICULTY: Hard (needs entanglement entropy definition + MERA structure)
  -- REFERENCE: Vidal, Phys. Rev. Lett. 99 (2007) 220405

/-- **Discrete Ryu-Takayanagi** for HaPPY codes:
S(A) = |minimal cut| × log(χ).

In a perfect tensor network, the entanglement entropy of a boundary
region exactly equals the minimal cut separating it from the complement,
weighted by log(bondDim). This is proven (not sorry'd) in the
original paper for perfect tensors.

TAUTOLOGY OF CONSTRUCTION (disclosed s797, audit 2026-08-06):
`holographicEntropy` is DEFINED as minCut × log(χ), so this theorem
restates that definition (`unfold` + `ring`); `code.isPerfect` is never
used and the equality holds for imperfect codes too. The genuine
Ryu-Takayanagi content — that this formula equals the entanglement
entropy of the boundary state — is proved for perfect tensors in
Pastawski et al. (2015) and enters this file only as the
`IsPerfectHaPPY.placeholder` axiom. -/
theorem happy_ryu_takayanagi (code : HaPPYCode) (minCut : ℕ) :
    code.holographicEntropy minCut = minCut * Real.log code.bondDim := by
  unfold HaPPYCode.holographicEntropy
  ring

/-- **Axiomatic placeholder Prop** for the Swingle-Pastawski
    correspondence: the bond dimension `χ` of a holographic tensor
    network equals `exp(Area/4G)`, the Bekenstein bound in tensor-
    network language. Opaque so the audit sees the Mathlib-debt
    claim (formal identification of `log χ` with `Area/4G` needs a
    metric/area structure on the network not present here). -/
opaque BondIsBekenstein (bondDim : ℕ) : Prop

/-- **Axiom** discharging `BondIsBekenstein`. Replace with a real
    proof once tensor networks carry metric area. -/
axiom BondIsBekenstein.placeholder (bondDim : ℕ) : BondIsBekenstein bondDim

/-- **Bond dimension is discrete Bekenstein bound**:
χ = exp(S_max) = exp(Area/4G).

The bond dimension of a tensor network edge encodes the maximum
entanglement that can be transmitted through that edge. This is
the Bekenstein bound in tensor network language: the information
capacity of a "Planck-area" surface element. -/
theorem bond_dimension_is_bekenstein (code : HaPPYCode) :
    BondIsBekenstein code.bondDim :=
  BondIsBekenstein.placeholder _
  -- SORRY STATUS: Bond dimension ↔ Bekenstein bound correspondence
  -- DIFFICULTY: Medium (conceptual bridge, not a formal theorem per se)
  -- REFERENCE: Swingle (2012), Pastawski et al. (2015)
  -- Upgraded (session 242) from `True := by trivial` to an opaque-
  -- predicate theorem; axiom still stands as Mathlib debt.

/-- Bond dimension symmetry. -/
theorem bondDim_symm_apply {V : Type*} [Fintype V] [DecidableEq V]
    (tn : TensorNetwork V) (v w : V) :
    tn.bondDim v w = tn.bondDim w v :=
  tn.bondDim_symm v w

/-- Non-edges have zero bond dimension. -/
theorem bondDim_of_not_adj {V : Type*} [Fintype V] [DecidableEq V]
    (tn : TensorNetwork V) {v w : V} (h : ¬tn.graph.Adj v w) :
    tn.bondDim v w = 0 :=
  tn.bondDim_zero v w h

end PhysProof.Pregeometry

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof.Pregeometry
assert_no_sorry bond_dimension_is_bekenstein
assert_no_sorry mera_entanglement_area_law
end PhysProof.Pregeometry
-- ============================================================
