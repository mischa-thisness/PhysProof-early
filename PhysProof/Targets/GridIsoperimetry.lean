import PhysProof.Targets.GridIsoperimetry.Core
import PhysProof.Targets.GridIsoperimetry.CircuitAndFamilies
import PhysProof.Targets.GridIsoperimetry.SeparateBoxUnions
import PhysProof.Targets.GridIsoperimetry.PerturbationStability
import PhysProof.Targets.GridIsoperimetry.AbsorptionAndTests

/-!
# Edge isoperimetry on the open grid and a boundary-squared entropy law (Re-Export Hub)

This module is the re-export hub for the five parallelized submodules under
`PhysProof/Targets/GridIsoperimetry/` (see **Module Sharding & Parallel
Elaboration DAG** below for exact submodule and section locations, including
Sections 47–52 cited in `Papers/cluster-area-law/paper.md`).

Together they prove a uniform edge-isoperimetric inequality on the open `L × L`
grid: for every region `A`,

  `2 * min |A| |Aᶜ| ≤ (number of forward edges crossing A)²`,

with no dependence on `L`. Combined with the two volume bounds of
`GridEntropy` (`S(A) ≤ |A| log q` and `S(A) ≤ |Aᶜ| log q`) and the identity
`card_crossingEdge` (crossing edges = `boundary A`), it gives, for every
normalized grid vector `Ω`,

  `vonNeumannEntropy Ω A ≤ (log q / 2) * boundary A ^ 2`.

What this is and is not:

* It is uniform in the lattice size `L`, but it is QUADRATIC in the boundary.
  The open target `uniform_area_law_unconditional`
  (`PhysProof/Targets/GridAreaLaw.lean`) asks for a bound LINEAR in the
  boundary, `S(A) ≤ C * boundary A`.
* No Hamiltonian, ground-state, or spectral-gap hypothesis is used: the law
  holds for every unit vector. The gap premise of `UniformAreaLaw` plays no
  role here.
* This file does not prove or weaken `uniform_area_law_unconditional`; that
  declaration stays an open, admitted target and this file does not edit it.
* Remark (formalized in companion and child modules `GridArbitraryCut`,
  `GridStripSharpness`, `GridMaximalCut`, `GridHalfCut`,
  `GridAllStateAreaObstruction`, `GridQuditAreaObstruction`,
  `GridCircuitDepthLowerBound`, `GridQuditCircuitDepth`,
  `GridEntropyContinuity`, `GridCircuitDepthRobustness`, `GridLayerOrder`,
  `GridCheegerProfile`, and `GridCheeger`): for a law about every unit vector the square
  cannot be removed when `q ≥ 2` and `L ≥ 2`. Every cut `A` and `q > 0` admits
  a normalized state attaining `min |A| |Aᶜ| * log q`
  (`PhysProof.GridQuantumState.exists_state_entropy_eq_min_volume` in
  `GridArbitraryCut`). In particular, for any `0 < k` with `2 * k ≤ L` and
  `q > 0` (including odd `L`), the proper row-prefix strip
  `GridAreaLaw.rowPrefix L k` of the first `k` rows has `k * L` sites, at least
  as many complement sites, and `L` crossing edges
  (`GridAreaLaw.boundary_rowPrefix`), and a single normalized state attains both
  entropy `k * L * log q = (k * log q) * boundary` and complementary mutual
  information `(2 * k * log q) * boundary`
  (`GridAreaLaw.exists_rowPrefix_entropy_mutualInfo_saturation` in
  `GridStripSharpness`; `GridCheegerProfile.profile_cheeger` and
  `GridCheeger.min_card_le_half_mul_boundary` /
  `GridCheeger.all_state_entropy_boundary_iff` prove the exact finite-grid
  Cheeger inequality `min |A| |Aᶜ| ≤ ⌊L/2⌋ * boundary A` and the iff
  characterization `C ≥ ⌊L/2⌋ * log q` of the optimal fixed-`L` all-state
  entropy and disjoint-region mutual-information coefficient).
  For balanced cuts (`|A| = |Aᶜ|`) on even `L = 2n` (`GridHalfCut.halfGrid`),
  `GridMaximalCut.maximalCutState` attains `(log q / 2) * L²`, matching the
  quadratic bound proved here
  (`GridAllStateAreaObstruction.exists_halfGrid_entropy_eq_half_log_boundary_sq`,
  `GridQuditAreaObstruction.exists_halfGrid_qudit_entropy_mutualInfo_saturation`),
  defeating any uniform all-state linear entropy or disjoint-region
  mutual-information bound for any fixed `q ≥ 2`
  (`GridAllStateAreaObstruction.not_uniform_all_state_linear_entropy_bound`,
  `GridQuditAreaObstruction.not_uniform_all_state_qudit_linear_entropy_bound`,
  `GridQuditAreaObstruction.not_uniform_all_state_qudit_linear_mutualInfo_bound`),
  forcing nearest-neighbor disjoint-support circuit preparation depth
  `n ≤ 2 * depth` (`GridCircuitDepthLowerBound.depth_ge_of_prepares_maximalCut`,
  `GridQuditCircuitDepth.depth_ge_of_prepares_maximalCut_qudit`, with
  within-layer schedule invariance in
  `GridLayerOrder.runEdgeLayers_eq_of_layerwise_perm`), and separating a
  hard state on side `4D + 2` by a positive vector-norm gap from every
  depth-`≤ D` circuit output
  (`GridCircuitDepthRobustness.exists_qudit_state_norm_separated_from_bounded_depth`).
  A linear law must therefore restrict which states it covers; `UniformAreaLaw`
  does so through its Hamiltonian, ground-state and gap hypotheses. The checked
  theorem `isoperimetry_equality_two_by_two` (in
  `PhysProof/Targets/GridIsoperimetry/Core.lean`) shows the isoperimetric
  constant `2` is attained at `L = 2` (and `GridHalfCut.isoperimetry_equality_halfGrid`
  checks every positive even `L = 2n`).

Proof outline of the isoperimetric inequality:
1. a discrete intermediate-value lemma on `ℕ`;
2. every grid line (row or column) that meets both `A` and `Aᶜ` carries a
   crossing edge lying on that line;
3. row-type and column-type crossing edges are distinguishable and identify
   their line, so (#crossing rows) + (#crossing columns) ≤ #crossing edges;
4. crossing `A` and crossing `Aᶜ` are the same edges;
5. case split: if `A` (or `Aᶜ`) contains no full line it sits inside the
   product of its crossing rows and columns, giving `4|A| ≤ (r + c)²`; if both
   contain full lines, those lines are parallel and every perpendicular line
   crosses, giving `L ≤ #crossing edges` and `2 min ≤ L²`.
-/

/-! ## Module Sharding & Parallel Elaboration DAG

`PhysProof.Targets.GridIsoperimetry` is a pure re-export hub containing no
declarations of its own; all definitions, theorems, and controls in
`namespace PhysProof.GridAreaLaw` live in the five submodules imported above:
- `PhysProof/Targets/GridIsoperimetry/Core.lean`: Sections (1)–(10) and core
  single-region hierarchies — discrete IVT, crossing lines/edges, uniform
  open-grid edge isoperimetry, `isoperimetry_equality_two_by_two`,
  boundary-squared entropy, MI/CMI/tripartite identities, and thin-strip /
  `properBox` / `everyLine` bounds.
- `PhysProof/Targets/GridIsoperimetry/CircuitAndFamilies.lean` (imports `Core` only):
  Bounded-use edge-circuit (`2 * D * log q`), multi-region joint
  dynamical-and-geometric minimum, and finite-family `biUnion` area-law hierarchies.
- `PhysProof/Targets/GridIsoperimetry/SeparateBoxUnions.lean` (imports `CircuitAndFamilies`):
  Hypothesis-free narrow-box 4-partition CMI and separate-box (`R₁ × S₁`,
  `R₂ × S₂`) / dual-`everyLine` complement-intersection hierarchies.
- `PhysProof/Targets/GridIsoperimetry/PerturbationStability.lean` (imports `Core` only):
  Symmetric-difference region/conditioner perturbation stability (including
  Section (45)), Section 46 (`biUnion` perturbation stability), **Section 47**
  (`Finset.inf` perturbation and co-box Loomis–Whitney transport), and
  **Section 48** (regional-perturbation combinators & mixed `biUnion` /
  `Finset.inf` stability).
- `PhysProof/Targets/GridIsoperimetry/AbsorptionAndTests.lean` (imports `PerturbationStability`):
  **Section 49** (binary symmetric-difference & relative-complement perturbation
  stability), **Section 50** (binary intersection & union perturbation stability
  and absorption sharpening), **Section (51)** (sharp lattice-absorption
  cardinality & `properBox₂` bounds, absorption CMI & tripartite information),
  and **Section (52)** (symmetric-difference & relative-complement
  lattice-absorption sharpening and binary controls).

Readers following citations to `GridIsoperimetry.lean` Sections 47–52 in
`Papers/cluster-area-law/paper.md` will find Sections 47–48 in
`PhysProof/Targets/GridIsoperimetry/PerturbationStability.lean` and Sections
49–52 in `PhysProof/Targets/GridIsoperimetry/AbsorptionAndTests.lean` (all
re-exported through `import PhysProof.Targets.GridIsoperimetry`).
-/
