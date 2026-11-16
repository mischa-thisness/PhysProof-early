#!/usr/bin/env python3
"""Build and check the grid-targets glossary module review (session 1061).

Authored data: concept requirements and rationales for the 64 Targets grid
modules that check-glossary-coverage.py reports as new-module-review findings
at base b5e30e24c, plus the three paths written under the inert top-level
"modules" key of dashboard/src/data/glossary-coverage.json, plus the
PhysProof/Targets/GridIsoperimetry source-domain record.

Every hash and every entry id is read from Git objects at BASE, so the check
does not depend on any checkout's working tree. Nothing here writes dashboard
data; the integrator applies the records.

    python3 grid_targets_review.py build   # writes OUT
    python3 grid_targets_review.py check   # validates OUT against BASE
    python3 grid_targets_review.py check FILE   # validates another copy
"""
from __future__ import annotations

import hashlib
import json
import re
import subprocess
import sys
from pathlib import Path

BASE = "b5e30e24cb742c50eb70d94afa2e16f18c66271c"
HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
OUT = ROOT / "META/glossary-module-review-2026-11-15/grid-targets.json"
ENTRY_PATH = "dashboard/src/data/glossary-entries.json"
MAP_PATH = "dashboard/src/data/glossary-coverage.json"
SHARD_RE = re.compile(r"^PhysProof/Targets/(Grid[^/]*\.lean|GridIsoperimetry/[^/]+\.lean|LatticeGapStatementAuditTargets\.lean)$")
TARGETS = "PhysProof/Targets/"
TB = TARGETS + "GridThreeBoxCluster"
ISO = TARGETS + "GridIsoperimetry/"

# ---------------------------------------------------------------------------
# Missing concepts: proposed ids only. None of these is an entry at BASE; no
# module record below uses them in required_concepts.
# ---------------------------------------------------------------------------
MISSING = [
    {
        "proposed_id": "quantum-error-correcting-code",
        "concept": "Quantum error-correcting code: an encoding isometry into a code subspace, logical operators acting on it, recovery (decoding) channels, erasure of subsystems, and the complementarity between recovering a code from a region and the complement learning nothing about it.",
        "why_needed": "About twenty GridThreeBoxCluster* modules state exact decoder, recovery, erasure, privacy, logical-operator and operator-access results for one fixed two-dimensional code on the 3x3 qubit grid. No glossary entry defines a code subspace, a logical operator or a recovery channel.",
        "nearest_existing": ["cptp-map", "density-operator", "pauli-matrices"],
        "why_nearest_insufficient": "cptp-map defines channels in general and pauli-matrices the single-qubit operators; neither says what a code, a logical operator or a recovery criterion is.",
        "scope_warning": "The entry must not imply code distance three or general protection: GridThreeBoxClusterLogicalPauli notes that the singleton logical Z_F prevents reading its support-three X result as quantum distance three, and every cluster module is a fixed-code, exact, finite statement.",
        "priority": "high",
        "coordination": "Sibling task claude-glossary-missing-concept-entries-2026-11-15 is drafting a 'quantum error-correcting code' fragment; its final id should replace this proposed id.",
    },
    {
        "proposed_id": "povm",
        "concept": "Positive operator-valued measure (POVM): positive effects summing to the identity, with Born probabilities tr(rho E_k); includes non-projective measurements, perfect discrimination and classical label information extracted by a measurement.",
        "why_needed": "The readout, erasure, information and channel-privacy modules prove positivity and normalization of explicit POVMs and compute their Born laws, often with half-valued effects on unused configurations, so the measurements are explicitly not projective.",
        "nearest_existing": ["born-rule", "observable-selfadjoint"],
        "why_nearest_insufficient": "born-rule mentions effects summing to the identity in one sentence and observable-selfadjoint says 'General measurements use POVMs' without defining them; neither carries a POVM match term.",
        "priority": "high",
        "coordination": None,
    },
    {
        "proposed_id": "maximally-entangled-state",
        "concept": "Maximally entangled state / Bell pair: a bipartite pure state whose reduced state on the smaller side is maximally mixed, so its entropy equals log of that side's dimension; the two-qubit Bell states are the smallest case.",
        "why_needed": "Bell layers, SWAP sharpness controls, the half-grid and strip saturation states (maximalCutState) and the depth lower bounds are all statements about Bell pairs or maximal entanglement across a cut.",
        "nearest_existing": ["entanglement", "bell-theorem", "circuit-boundary-budget"],
        "why_nearest_insufficient": "entanglement defines entangled versus product states but not maximal entanglement; bell-theorem is about local hidden variables, not Bell states; circuit-boundary-budget only mentions 'a one-bit Bell pair' in its limits.",
        "priority": "high",
        "coordination": None,
    },
    {
        "proposed_id": "cluster-state",
        "concept": "Cluster (graph) state: the stabilizer state obtained by applying controlled-Z gates along graph edges to |+> product states; the four-qubit linear cluster has the standard form (|0000> + |0011> + |1100> - |1111>)/2.",
        "why_needed": "The GridThreeBoxCluster* family studies exactly this four-site vector and its orthogonal partner on the 3x3 grid (negative tripartite information, three-site parents, two-body indistinguishability, code privacy).",
        "nearest_existing": ["ghz", "entanglement"],
        "why_nearest_insufficient": "ghz defines a different multipartite family (its control has positive I3, the cluster has negative I3).",
        "priority": "medium",
        "coordination": None,
    },
    {
        "proposed_id": "parent-hamiltonian",
        "concept": "Parent Hamiltonian: a Hamiltonian (often frustration-free or a sum of commuting projectors) built so that a given state is its ground state; uniqueness of the ground ray, the locality class of the terms and the size of the gap are separate properties.",
        "why_needed": "GridLayerGround, GridBellLayer, GridThreeBoxClusterGround construct parents; GridGapOnlyAreaObstruction, GridTwoLayerGapObstruction, GridThreeBoxClusterGapObstruction and GridThreeBoxClusterTwoBody prove that no parent of a given locality class has a positive gap or a unique ground ray.",
        "nearest_existing": ["hamiltonian", "ground-state-vacuum", "spectral-gap"],
        "why_nearest_insufficient": "These define a Hamiltonian, a ground state and a gap, but not the inverse question of which local Hamiltonians have a given state as unique gapped ground state.",
        "priority": "high",
        "coordination": None,
    },
    {
        "proposed_id": "quantum-circuit-depth",
        "concept": "Quantum circuit depth: the number of layers of gates with pairwise-disjoint supports (Hadamard, CNOT, controlled-Z, SWAP and general two-site unitaries), distinct from the total number of gates and from per-edge use counts; depth lower bounds follow from light cones or entanglement budgets.",
        "why_needed": "GridCircuitDepthLowerBound, GridQuditCircuitDepth, GridCircuitDepthRobustness, GridLayerOrder, GridTwoLayerSharpness and GridThreeBoxClusterCircuit state depth and layer results.",
        "nearest_existing": ["circuit-boundary-budget", "unitary-operator"],
        "why_nearest_insufficient": "circuit-boundary-budget explicitly says its D is a per-edge use bound, not a parallel circuit depth; no entry defines a layer or depth.",
        "priority": "medium",
        "coordination": None,
    },
    {
        "proposed_id": "conditional-mutual-information",
        "concept": "Quantum conditional entropy S(A|B) = S(AB) - S(B) (which can be negative) and conditional mutual information I(A:B|C); nonnegative for disjoint regions by strong subadditivity, but not for arbitrarily overlapping named regions.",
        "why_needed": "The GridIsoperimetry shards define conditionalEntropy, conditionalMutualInformation and prove chain rules and boundary bounds for them; GridThreeBoxBellControls computes a complementary-union CMI.",
        "nearest_existing": ["strong-subadditivity", "mutual-information"],
        "why_nearest_insufficient": "strong-subadditivity states I(A;C|B) >= 0 but does not define conditional entropy or CMI as objects; GridEntropySubmodularity notes the overlapping-region CMI expression can be negative.",
        "priority": "medium",
        "coordination": None,
    },
    {
        "proposed_id": "tripartite-information",
        "concept": "Tripartite (interaction) information I3(A:B:C) = I(A:B) - I(A:B|C); its sign is not fixed (positive for GHZ-type, negative for cluster-type states).",
        "why_needed": "GridIsoperimetry defines tripartiteInformation with bounds; GridThreeBoxGHZControls (I3 = log 2) and GridThreeBoxClusterControls (I3 = -log 2) are sign controls.",
        "nearest_existing": ["mutual-information", "ghz"],
        "why_nearest_insufficient": "mutual-information covers two parties only.",
        "priority": "medium",
        "coordination": "Could share one entry with conditional-mutual-information if the editor prefers.",
    },
    {
        "proposed_id": "quantum-fidelity",
        "concept": "Fidelity and infidelity between quantum states (for pure states |<psi,phi>|^2), and the related vector-norm distance up to global phase.",
        "why_needed": "GridTwoLayerGapFidelity proves an infidelity floor Delta/(80J+Delta); GridTwoLayerGapStability a distance floor; GridTwoLayerPhaseEntropy shows maximal infidelity with zero entropy difference; GridCircuitDepthRobustness a positive norm gap.",
        "nearest_existing": ["quantum-state", "inner-product"],
        "why_nearest_insufficient": "No entry carries fidelity in the state-distance sense; the 'fidelity' match term belongs to quantum-teleportation's benchmark.",
        "priority": "low",
        "coordination": None,
    },
    {
        "proposed_id": "approximate-ground-state-projector",
        "concept": "Approximate ground-state projector (AGSP): an operator that preserves the ground state, shrinks the excited part by a factor delta and has bounded Schmidt rank across a cut; polynomial (Chebyshev or Richardson) spectral filters are the usual construction in area-law proofs.",
        "why_needed": "GridAGSP and GridAGSPLocalHamiltonian define IsCutOperatorAGSP, Richardson filters and cut Schmidt rank.",
        "nearest_existing": ["schmidt-decomposition", "spectral-gap", "entanglement-area-law"],
        "why_nearest_insufficient": "None defines the AGSP or a spectral filter.",
        "scope_warning": "Both modules' integration scope notes (2026-11-14) say the composed bound needs degree growing with L^2 and never beats the volume bound on any repository instance; an entry must not present the AGSP route as progress on uniform_area_law_unconditional.",
        "priority": "medium",
        "coordination": None,
    },
    {
        "proposed_id": "qudit",
        "concept": "Qudit: a q-level quantum system (C^q); a grid of qudits has local dimension q, and entropies are bounded by log q per site.",
        "why_needed": "GridQuditAreaObstruction, GridQuditCircuitDepth and the whole grid entropy layer are stated for arbitrary local dimension q.",
        "nearest_existing": ["qubit"],
        "why_nearest_insufficient": "qubit is the q = 2 case only.",
        "priority": "low",
        "coordination": None,
    },
    {
        "proposed_id": "entropy-continuity",
        "concept": "Continuity of von Neumann entropy in the state (Fannes-Audenaert type bounds, or qualitative continuity on normalized vectors).",
        "why_needed": "GridCircuitDepthRobustness turns an entropy gap into a norm gap by qualitative continuity; GridAGSP uses 1/2-Holder continuity of -x log x with Weyl's inequality.",
        "nearest_existing": ["weyl-eigenvalue-continuity", "vn-entropy"],
        "why_nearest_insufficient": "Weyl continuity concerns eigenvalues, not entropy; the GridTwoLayerGapStability header explicitly disclaims a Fannes bound.",
        "priority": "low",
        "coordination": None,
    },
    {
        "proposed_id": "loomis-whitney-inequality",
        "concept": "Discrete Loomis-Whitney inequality: the size of a finite planar set is at most the product of its two coordinate projections.",
        "why_needed": "GridIsoperimetry/PerturbationStability names per-index proper-box and co-box 'Loomis-Whitney' bounds for box-supported regions.",
        "nearest_existing": ["edge-isoperimetric-inequality"],
        "why_nearest_insufficient": "That entry states the boundary-squared inequality, not the projection bound.",
        "priority": "low",
        "coordination": None,
    },
    {
        "proposed_id": "junk-value",
        "concept": "Junk value (Lean totalization): a total function such as sSup or division returns a conventional value outside its intended domain (sSup of an empty or unbounded set of reals is 0), so a defined quantity can be a junk value until its hypotheses are proved.",
        "why_needed": "LatticeGapStatementAuditTargets warns that the 4-D transfer-matrix pair's spectral facts are unproved, so its sSup may be a junk value.",
        "nearest_existing": ["logarithm"],
        "why_nearest_insufficient": "logarithm documents only Real.log's convention.",
        "priority": "low",
        "coordination": None,
    },
]

# ---------------------------------------------------------------------------
# Module records.  (path, required existing ids, rationale, missing ids)
# ---------------------------------------------------------------------------
NO_H = "No Hamiltonian, ground-state or gap hypothesis"
MODULES = [
    # --- AGSP --------------------------------------------------------------
    (TARGETS + "GridAGSP.lean",
     ["spectral-gap", "hamiltonian", "ground-state-vacuum", "self-adjoint-operator", "schmidt-decomposition", "weyl-eigenvalue-continuity", "vn-entropy", "entanglement-area-law"],
     "Richardson polynomial spectral filters for a Hermitian grid Hamiltonian with a unique ground state and a full-system gap, cut Schmidt-rank predicates, the IsCutOperatorAGSP definition with satisfying and rejecting controls, and a delta > 0 entropy bound S(A) <= log D + 2 q^|A| sqrt(4 eps) via Holder continuity and Weyl's inequality. The delta = 0 case assumes the area scaling through the rank D, and the 2026-11-14 integration note says the positive-delta bound never beats the volume bound on any repository instance; uniform_area_law_unconditional is untouched.",
     ["approximate-ground-state-projector", "entropy-continuity"]),
    (TARGETS + "GridAGSPLocalHamiltonian.lean",
     ["schmidt-decomposition", "hilbert-tensor-product", "hamiltonian", "spectral-gap", "vn-entropy", "weyl-eigenvalue-continuity", "entanglement-area-law"],
     "Upper-bound rules for operator cut Schmidt rank across (A, A^c) and degree-m Richardson AGSP certificates whose rank is derived from IsGridHamiltonian through the crossing edges, with L = 2 and L = 3 controls below the generic ceiling (6 and 10 of 16; 6 and 18 of 256). With bandwidth 3 L^2 J the degree must grow with the volume L^2, so the composed entropy bound is not an area law; the near-eps existence result follows from the volume bound alone.",
     ["approximate-ground-state-projector"]),
    # --- all-state obstructions and geometry --------------------------------
    (TARGETS + "GridAllStateAreaObstruction.lean",
     ["entanglement-area-law", "edge-isoperimetric-inequality", "vn-entropy", "qubit"],
     "For every even side 2n a normalized qubit grid state has half-grid entropy (log 2 / 2) boundary^2, so no fixed linear coefficient bounds the entropy of every state. The vectors pair basis configurations across the cut; " + NO_H + " or preparation-depth claim is made, and UniformAreaLaw is neither proved nor refuted.",
     ["maximally-entangled-state"]),
    (TARGETS + "GridQuditAreaObstruction.lean",
     ["entanglement-area-law", "edge-isoperimetric-inequality", "vn-entropy", "mutual-information"],
     "For every fixed local dimension q >= 2 the balanced maximal state on the 2n x 2n grid attains entropy (log q / 2) boundary^2 and complementary mutual information log q boundary^2, defeating any linear all-state coefficient for entropy or disjoint-region mutual information. Actual normalized vectors; " + NO_H + "; the gapped target is unchanged.",
     ["qudit", "maximally-entangled-state"]),
    (TARGETS + "GridHalfCut.lean",
     ["edge-isoperimetric-inequality"],
     "Geometry only: the first n rows of the open 2n x 2n grid have 2n^2 sites on each side and 2n crossing edges, so 2 min(|A|, |A^c|) <= boundary^2 is attained at every positive even side and no lattice-size-uniform linear volume bound holds. Neither proves nor refutes uniform_area_law_unconditional.",
     []),
    (TARGETS + "GridStripSharpness.lean",
     ["edge-isoperimetric-inequality", "vn-entropy", "mutual-information", "entanglement-area-law"],
     "Proper row-prefix strips of width k with 2k <= L have L crossing edges, and an actual normalized state attains entropy (k log q) boundary and complementary mutual information (2k log q) boundary, matching the all-state upper bound on these strips, including unbalanced cuts. The coefficient grows with k; " + NO_H + " or preparation circuit.",
     ["maximally-entangled-state"]),
    (TARGETS + "GridCheeger.lean",
     ["edge-isoperimetric-inequality", "cheeger", "vn-entropy", "mutual-information", "entanglement-area-law"],
     "Row fibres give the finite-grid inequality min(|A|, |A^c|) <= floor(L/2) boundary(A), hence all-state entropy and summed-boundary mutual-information bounds with coefficient floor(L/2) log q, attained by floor-half strips for L >= 2 (iff characterization). The coefficient grows with L, so this is an exact finite-size bound, not a size-independent area law. The 'Cheeger' here is vertex-count edge expansion: the cheeger entry's degree-normalized constant and its lambda_2 inequality are not used.",
     []),
    (TARGETS + "GridCheegerProfile.lean",
     ["cheeger", "edge-isoperimetric-inequality"],
     "Arithmetic leaf: for L row counts in {0..L}, the smaller of the total and its complement is at most floor(L/2) times (mixed rows plus the range of counts), with natural-number floor and truncated subtraction. The conversion to the grid edge boundary is done in GridCheeger; no spectral Cheeger inequality, entropy or Hamiltonian appears.",
     []),
    (TARGETS + "GridBoxSupportObstruction.lean",
     ["edge-isoperimetric-inequality"],
     "Finite-set support facts behind the box hypotheses of the isoperimetry hierarchy: if F and G are disjoint and G meets every row and column, any Cartesian box containing F^c is the whole grid, so independent complement boxes do not escape the obstruction. No entropy, Hamiltonian or area-law conclusion; holds for the empty grid as well.",
     []),
    (TARGETS + "GridGapOnlyAreaObstruction.lean",
     ["entanglement-area-law", "spectral-gap", "ground-state-vacuum", "self-adjoint-operator", "vn-entropy", "mutual-information"],
     "Normalized grid states with growing cut entropy have explicit Hermitian parent matrices of global operator norm at most one, unique ground energy zero and full-system gap one, defeating every linear coefficient for entropy and complementary mutual information. The parents are unrestricted global operators: no onsite/edge locality is assumed, so UniformAreaLaw, whose hypotheses are grid-local, is not refuted. This is the precise sense of 'a gap alone does not give an area law'.",
     ["parent-hamiltonian"]),
    # --- circuits, layers, depth -------------------------------------------
    (TARGETS + "GridCircuitDepthLowerBound.lean",
     ["circuit-boundary-budget", "vn-entropy", "unitary-operator", "hilbert-tensor-product", "entanglement"],
     "Layers are lists of nearest-neighbour unitary gates with disjoint supports; exactly preparing the maximally entangled half-grid state on a 2n x 2n qubit grid from arbitrary pure factors across the cut needs at least n^2 crossing gates and depth >= L/4. Exact preparation only: no algorithm, approximation guarantee, Hamiltonian or gap, and the gapped area-law target is unchanged.",
     ["quantum-circuit-depth", "maximally-entangled-state"]),
    (TARGETS + "GridQuditCircuitDepth.lean",
     ["circuit-boundary-budget", "vn-entropy", "unitary-operator"],
     "The same crossing-gate and depth lower bounds for every local dimension q >= 2, since target entropy and per-gate allowance both scale with log q; for each depth D the side 4D + 2 grid has a state no depth-<= D circuit prepares exactly. Preparation necessities only, with no synthesis, approximation, Hamiltonian or gap statement.",
     ["quantum-circuit-depth", "qudit", "maximally-entangled-state"]),
    (TARGETS + "GridCircuitDepthRobustness.lean",
     ["vn-entropy", "circuit-boundary-budget", "unitary-operator"],
     "For q >= 2 and depth bound D a normalized state on the side 4D + 2 grid stays a positive vector-norm distance from every depth-<= D layered output, by an entropy gap and qualitative entropy continuity. The radius is not explicit and has no lattice-uniform or rate bound; no compactness of gate families, Hamiltonian or gap is used.",
     ["quantum-circuit-depth", "entropy-continuity", "quantum-fidelity", "qudit"]),
    (TARGETS + "GridLayerOrder.lean",
     ["unitary-operator", "hilbert-tensor-product"],
     "Operators on disjoint sites commute, so permuting gates inside a valid EdgeLayer leaves the executed vector unchanged for every input; layers themselves stay ordered and overlapping gates in different layers need not commute. A scheduling lemma for the depth bounds, with no preparation or ground-state claim.",
     ["quantum-circuit-depth"]),
    (TARGETS + "GridLayerGround.lean",
     ["hamiltonian", "ground-state-vacuum", "spectral-gap", "unitary-operator", "quantum-product-state", "circuit-boundary-budget"],
     "Conjugating the product Hamiltonian by one disjoint edge layer gives an explicit onsite/edge Hamiltonian with each term of norm at most two whose unique ground state (energy zero, gap lower bound one) is the executed vector, which obeys 2 log q boundary. One disjoint layer only; the bound two is per term, not for the total Hamiltonian, and no general gapped area law is asserted.",
     ["parent-hamiltonian"]),
    (TARGETS + "GridLayerEntropy.lean",
     ["circuit-boundary-budget", "quantum-product-state", "vn-entropy", "unitary-operator", "hamiltonian", "ground-state-vacuum", "spectral-gap"],
     "Arbitrary unitaries on one layer of disjoint edges acting on a basis product vector contribute at most log q per selected crossing edge, a sharp coefficient for that class, whose outputs are unique gapped ground states of the GridLayerGround model. Product inputs and one layer only; no extension to entangled cut-product inputs, multiple layers or general gapped ground states.",
     ["parent-hamiltonian"]),
    (TARGETS + "GridBellLayer.lean",
     ["hamiltonian", "ground-state-vacuum", "spectral-gap", "density-operator", "vn-entropy", "unitary-operator", "qubit"],
     "Canonical Bell gates on pairwise-disjoint qubit edges give, on each selected edge, exactly the pure Bell reduction with endpoint entropies log 2; the output is the unique ground state of the explicit onsite/edge model (terms bounded by two, gap lower bound one), giving arbitrarily large finite local gapped examples. No additive entropy formula for a cut meeting several pairs is asserted here.",
     ["maximally-entangled-state", "parent-hamiltonian"]),
    (TARGETS + "GridBellLayerEntropy.lean",
     ["vn-entropy", "circuit-boundary-budget", "entanglement-area-law", "density-operator", "spectral-gap"],
     "Each selected Bell pair crossing a cut contributes exactly log 2 and the others zero, so this local gapped Bell-layer class obeys S(A) <= log 2 boundary(A). A result for this class only, not for arbitrary gapped ground states or general circuits.",
     ["maximally-entangled-state"]),
    (TARGETS + "GridSwapSharpness.lean",
     ["circuit-boundary-budget", "vn-entropy", "quantum-product-state", "entanglement", "qubit"],
     "On a 2x2 qubit grid with a Bell pair inside each column (a pure product across the cut that is internally entangled) one SWAP crossing the cut produces entropy 2 log 2, so the factor two in the per-crossing-gate allowance for cut-product inputs is sharp. It still saturates, and does not contradict, log 2 boundary(A); no Hamiltonian or gap property is asserted.",
     ["maximally-entangled-state", "quantum-circuit-depth"]),
    (TARGETS + "GridSwapBoundary.lean",
     ["circuit-boundary-budget", "vn-entropy", "quantum-product-state", "entanglement", "qubit"],
     "On the 4x4 qubit grid, four disjoint middle SWAPs on an internally entangled cut-product input give entropy 8 log 2 = 2 log 2 boundary, saturating the factor-two geometric boundary bound. One layer on a non-basis input; no Hamiltonian, gap or two-layer preparation claim.",
     ["maximally-entangled-state", "quantum-circuit-depth"]),
    (TARGETS + "GridTwoLayerSharpness.lean",
     ["circuit-boundary-budget", "vn-entropy", "quantum-product-state", "unitary-operator"],
     "Eight disjoint Bell gates then four SWAPs (two layers, twelve distinct edges, edge use one) prepare the maximal cut state from a basis product, attaining 2 log 2 boundary with edge-use multiplicity one. The depth-two upper bound is not claimed sharp; no Hamiltonian or gap claim.",
     ["maximally-entangled-state", "quantum-circuit-depth"]),
    # --- two-layer output: parents, gaps, fidelity ---------------------------
    (TARGETS + "GridTwoLayerGapObstruction.lean",
     ["hamiltonian", "spectral-gap", "ground-state-vacuum", "eigenvalue-eigenvector"],
     "The 4x4 two-layer output has a normalized orthogonal phase partner with equal energy for every onsite/nearest-neighbour Hamiltonian, so if it is an exact eigenvector satisfying the full-system gap inequality the gap is nonpositive. A finite exact-state obstruction for nearest-neighbour parents (the zero Hamiltonian at gap zero and the global projector at gap one delimit it), not an area-law or approximate-ground-state claim.",
     ["parent-hamiltonian"]),
    (TARGETS + "GridTwoLayerGapStability.lean",
     ["spectral-gap", "hamiltonian", "eigenvalue-eigenvector"],
     "At fixed gap Delta > 0 and local-term bound J, normalized exact eigenvectors of onsite/nearest-neighbour Hamiltonians on the 4x4 grid lie at vector distance at least Delta / (80 J + Delta) from the two-layer output (opNorm H <= 40 J). Exact eigenvector equation; no residual, trace-distance, Fannes, optimal-constant, dimension-uniform or area-law claim.",
     ["quantum-fidelity", "parent-hamiltonian"]),
    (TARGETS + "GridTwoLayerGapFidelity.lean",
     ["spectral-gap", "hamiltonian", "self-adjoint-operator", "eigenvalue-eigenvector"],
     "Strengthens the separation to a phase-insensitive infidelity floor Delta / (80 J + Delta) against every complex multiple of the two-layer target, using Hermiticity and the 16-site plus 24-edge norm bound. Finite grid at fixed parameters; not a residual, optimal-constant, dimension-uniform or gapped area-law theorem.",
     ["quantum-fidelity", "parent-hamiltonian"]),
    (TARGETS + "GridTwoLayerPhaseEntropy.lean",
     ["vn-entropy", "unitary-operator", "density-operator"],
     "The two-layer output and its orthogonal phase partner differ by one onsite unitary at (0,0), so they have equal entropy on every region (8 log 2 across the left-half cut): maximal infidelity coexists with zero entropy difference. Entropies only, not equality of reduced matrices; no local gapped parent or area law.",
     ["quantum-fidelity"]),
    # --- GHZ and Bell three-box controls -------------------------------------
    (TARGETS + "GridThreeBoxBellControls.lean",
     ["mutual-information", "vn-entropy", "qubit", "entanglement"],
     "On the 3x3 qubit grid two disjoint Bell edges give mutual information 4 log 2 between the outside region and two singleton boxes, with equal complementary-union conditional mutual information. Concrete positive controls with three distinct proper boxes that are not pairwise disjoint (the singleton boxes lie inside the larger box); not a general three-box bound or a sharpness claim.",
     ["maximally-entangled-state", "conditional-mutual-information"]),
    (TARGETS + "GridThreeBoxGHZControls.lean",
     ["ghz", "vn-entropy", "density-operator", "qubit"],
     "A four-site GHZ vector with one active qubit in each region F, G, H, K has reduced states that are isometric embeddings of the uniform qubit state, so the seven entropies give I3(F:G:H) = log 2 > 0. A computed state and density-matrix control, not an assumed entropy vector; no preparation depth, Hamiltonian, gap or general bound.",
     ["tripartite-information"]),
    # --- cluster control: state, parents, marginals ---------------------------
    (TB + "Controls.lean",
     ["vn-entropy", "density-operator", "qubit", "entanglement"],
     "The vector (0000 + 0011 + 1100 - 1111)/2 on F, G, H, K with spectators zero has reduced states equal to embedded uniform states of dimension two or four, giving I3(F:G:H) = -log 2, the negative counterpart of the GHZ control. Explicit vector and marginal calculation; no circuit, Hamiltonian, gap or general bound.",
     ["cluster-state", "tripartite-information"]),
    (TB + "Circuit.lean",
     ["unitary-operator", "qubit", "circuit-boundary-budget"],
     "Two disjoint Bell blocks (each Hadamard then CNOT) followed by controlled-Z on the H-G edge prepare the signed cluster vector exactly from the zero state: two layers, three distinct edges, edge-use multiplicity at most one. Not an elementary two-round H/CNOT/CZ schedule, an optimal-depth result, an entropy-bound saturation or a Hamiltonian construction.",
     ["cluster-state", "quantum-circuit-depth", "maximally-entangled-state"]),
    (TB + "Ground.lean",
     ["hamiltonian", "orthogonal-projection", "positive-semidefinite", "ground-state-vacuum", "spectral-gap", "unitary-operator"],
     "Conjugating the nine onsite zero projectors by the Bell/Bell/CZ circuit gives commuting positive projectors (supports within FGH, GHK or onsite) whose sum has the cluster vector as unique ground ray at energy zero with gap lower bound one: one finite frustration-free model. Support upper bounds, not minimal supports; no onsite/edge decomposition or area-law result.",
     ["parent-hamiltonian", "cluster-state"]),
    (TB + "GapObstruction.lean",
     ["hamiltonian", "spectral-gap", "ground-state-vacuum", "self-adjoint-operator", "positive-semidefinite"],
     "The cluster vector and its orthogonal partner have equal expectation for every operator supported on at most two sites, so an onsite/edge Hamiltonian with the cluster eigenvector has no positive full-system gap and cannot have it as unique ground ray. Finite support obstructions; the three-site parent of the Ground module remains gapped.",
     ["parent-hamiltonian", "cluster-state"]),
    (TB + "TwoBody.lean",
     ["hamiltonian", "spectral-gap", "ground-state-vacuum", "self-adjoint-operator"],
     "Extends the obstruction to every finite sum of arbitrary complex operators on at most two (possibly nonadjacent, overlapping) sites: such a parent forces a nonpositive gap, and if Hermitian cannot have the cluster as unique ground ray. Exact finite statements with a diagonal-projector control on separated sites; no approximate or area-law claim.",
     ["parent-hamiltonian", "cluster-state"]),
    (TB + "Marginals.lean",
     ["density-operator", "hamiltonian", "spectral-gap"],
     "The cluster and its partner have identical reduced matrices on every region of at most two sites, and some three-site region distinguishes them (otherwise the gapped three-site parent would assign equal energies). Minimum distinguishing region size three for these fixed states, not minimal parent-term support.",
     ["cluster-state", "parent-hamiltonian"]),
    (TB + "Witness.lean",
     ["observable-selfadjoint", "self-adjoint-operator", "density-operator"],
     "On FGH the reduced-matrix entry is +1/4 for the cluster and -1/4 for the partner, so a Hermitian sum of two matrix units has lifted expectations +1/2 and -1/2, naming a region of the minimal size three. Not every triple distinguishes (GHK does not); no Hamiltonian, gap or area-law conclusion.",
     ["cluster-state"]),
    # --- cluster code: readout, information, classification -------------------
    (TB + "Readout.lean",
     ["born-rule", "positive-semidefinite", "self-adjoint-operator", "density-operator"],
     "A sparse Hermitian Q on FGH has expectations +1 and -1 on the two fixed vectors; the effects (I +- Q)/2 are proved positive and sum to the identity, so the Born laws read the pair perfectly. Finite local readout of two states: not recovery or a projective measurement (unused configurations have half-valued effects).",
     ["povm", "cluster-state"]),
    (TB + "RegionClassification.lean",
     ["density-operator", "trace"],
     "The cluster and partner have different reduced matrices exactly on regions containing F, G and at least one of H or K; the inclusion-minimal such regions are FGH and FGK. Positive direction by matrix-unit witnesses and trace duality, negative by the missing-F/G result and a seven-site cancellation; no entropy, recovery or general QEC claim.",
     ["cluster-state", "quantum-error-correcting-code"]),
    (TB + "RegionReadout.lean",
     ["born-rule", "positive-semidefinite", "density-operator"],
     "Every region containing F, G and H or K supports an explicit binary measurement with opposite deterministic outcomes on the cluster and its partner, and the classification proves necessity. Classical discrimination of a fixed pair, not coherent recovery; effects are half-valued on unused configurations, so not projective.",
     ["povm", "cluster-state"]),
    (TB + "RegionInformation.lean",
     ["mutual-information", "born-rule", "logarithm", "density-operator"],
     "With a uniform classical label, the readout measurement extracts log 2 nats (one bit) exactly on the distinguishing regions; elsewhere the reduced states coincide and every finite-outcome measurement carries zero label information. No accessible-information supremum, coherent recovery or QEC claim.",
     ["povm", "cluster-state"]),
    (TB + "Erasure.lean",
     ["density-operator", "born-rule", "trace"],
     "Omitting F or G gives identical reduced matrices for the cluster and partner on every remaining region, so every finite-outcome measurement has equal laws and binary success is exactly one half. A sufficient condition for a fixed-state discrimination statement, not a general recovery theorem; erasing H or K is not addressed.",
     ["povm", "quantum-error-correcting-code", "cluster-state"]),
    # --- coherent combinations -------------------------------------------------
    (TB + "CoherentPair.lean",
     ["pauli-matrices", "quantum-state"],
     "The singleton phase at F exchanges the cluster and partner, so their normalized plus/minus combinations have opposite expectations, unlike the original pair which no two-site operator distinguishes. Concrete vector and operator statements; no general QEC criterion and no claim that a known phase error is uncorrectable.",
     ["cluster-state", "quantum-error-correcting-code"]),
    (TB + "CoherentReadout.lean",
     ["born-rule", "positive-semidefinite", "trace"],
     "The computational-basis measurement at F reads the coherent plus/minus combinations perfectly and gives each original vector both outcomes with probability one half: a measurement contrast between two orthogonal pairs. Not recovery, QEC or an all-region classification.",
     ["povm", "cluster-state"]),
    (TB + "CoherentRegionClassification.lean",
     ["density-operator", "trace", "entanglement"],
     "The coherent combinations reduce to FG fixed at 00/11 with opposite Bell phases on HK, so their reduced matrices differ exactly on regions containing F, G, or both H and K (minimal regions {F}, {G}, HK). A fixed-pair reduced-matrix classification, not entropy monotonicity or a recovery theorem.",
     ["cluster-state", "maximally-entangled-state", "quantum-error-correcting-code"]),
    (TB + "CoherentRegionReadout.lean",
     ["born-rule", "positive-semidefinite", "density-operator"],
     "Reading the bit at F, else G, else the HK Bell phase gives a normalized binary measurement with perfect equal-prior discrimination exactly on regions containing F, G, or both H and K. Fixed-pair classical readout, not coherent recovery or a projective family.",
     ["povm", "cluster-state"]),
    (TB + "CoherentRegionInformation.lean",
     ["mutual-information", "born-rule", "logarithm", "density-operator"],
     "For the coherent pair with a uniform label, a binary measurement extracts log 2 nats exactly on the coherent distinguishing regions and every finite-outcome measurement extracts zero elsewhere. No accessible-information supremum or QEC claim.",
     ["povm", "cluster-state"]),
    (TB + "ComplementaryInformation.lean",
     ["mutual-information", "born-rule", "logarithm", "density-operator"],
     "The original and coherent pairs have Boolean-dual region criteria under complementation: one ensemble yields log 2 nats on a region exactly when the other yields zero on its complement. Separate preparations with uniform priors; not a simultaneous measurement, uncertainty relation or QEC theorem, and both can be informative on one region.",
     ["povm", "quantum-error-correcting-code"]),
    # --- code: privacy, logical operators, recovery ----------------------------
    (TB + "CodePrivacy.lean",
     ["density-operator", "quantum-state"],
     "For every complex combination of the coherent vectors, the reduced matrix on a region omitting F, G and one of H or K is a fixed marginal times the squared coefficient norm, and this identity for all coefficients forces exactly that region condition. Exact finite code privacy for the two-dimensional span, not a decoder or recovery theorem.",
     ["quantum-error-correcting-code", "cluster-state"]),
    (TB + "PhaseLoss.lean",
     ["density-operator", "trace", "quantum-state"],
     "Both ordered cross-term partial traces vanish exactly when a region lacks F, G and one of H or K, so every superposition reduces there to the diagonal mixture of the two coherent marginals (no normalization premise). Phase loss is not equality of the diagonal marginals; no generic QEC or mixed-input recovery.",
     ["quantum-error-correcting-code", "cluster-state"]),
    (TB + "LogicalPauli.lean",
     ["pauli-matrices", "unitary-operator"],
     "X_F X_G Z_H exchanges the coherent code columns and Z_F gives their opposite signs, for arbitrary complex coefficients; every operator with the same X action has support at least three. The singleton Z action means this is not quantum distance three; no generic code distance, decoder or all-region claim.",
     ["quantum-error-correcting-code", "cluster-state"]),
    (TB + "LogicalSupport.lean",
     ["pauli-matrices", "unitary-operator", "density-operator"],
     "Even a one-way exact transition from coherent-plus to coherent-minus by an arbitrary supported operator needs F, G and H or K, and every such region contains a full local unitary (X_F X_G Z_H or X_F X_G Z_K) exchanging both columns. Support containment, not gate arity, circuit depth or generic code distance.",
     ["quantum-error-correcting-code"]),
    (TB + "LogicalZSupport.lean",
     ["pauli-matrices", "unitary-operator", "eigenvalue-eigenvector", "trace"],
     "A supported operator giving distinct eigenvalues to the coherent plus and minus vectors needs F, G, or both H and K, and those regions contain full unitaries with logical Z action (Z_F, Z_G, or X_H X_K). Necessity uses the complex trace pairing with no Hermiticity or unitarity assumption; one fixed code action, not code distance.",
     ["quantum-error-correcting-code"]),
    (TB + "OperatorAccess.lean",
     ["pauli-matrices", "orthogonal-projection", "unitary-operator"],
     "Arbitrary supported operators have vanishing off-diagonal code compression outside the X-eligible regions and equal compression diagonals outside the Z-eligible regions; these constraints characterize exactly which compressed actions have a supported representative. Compression does not assert code preservation and is not multiplicative (Z_H compresses to zero, its square to the identity).",
     ["quantum-error-correcting-code"]),
    (TB + "Decoder.lean",
     ["cptp-map", "pauli-matrices", "unitary-operator", "density-operator"],
     "An explicit CPTP map on F, G, H (controlled-(X tensor Z), then trace out G and H) recovers every logical ket, including complex coherence, of the coherent cluster encoding. Recovery for this fixed encoding and retained triple only: not all regions, mixed or reference inputs, depth, or arbitrary codes.",
     ["quantum-error-correcting-code", "cluster-state"]),
    (TB + "MixedRecovery.lean",
     ["cptp-map", "density-operator", "spectral-theorem", "entanglement"],
     "The coherent pair gives a single-Kraus encoding; composed with erasure of the complement of FGH and the decoder it equals the identity channel, extended by the spectral decomposition to mixed inputs and, by the product-channel identity, to joint states with an arbitrary finite reference, including entangled ones. Fixed encoding and retained triple; no admitted piProd or general Kraus-existence construction is used.",
     ["quantum-error-correcting-code"]),
    (TB + "RegionDecoder.lean",
     ["cptp-map", "density-operator"],
     "One CPTP map per retained region recovers every normalized logical ket exactly when the region contains F, G and at least one of H or K (FGK reuses the FGH decoder by an H-K relabeling); outside, the original pair's equal reductions block recovery. Fixed pure-state encoding; no mixed/reference input, depth or general QEC theorem.",
     ["quantum-error-correcting-code"]),
    (TB + "RegionRecovery.lean",
     ["cptp-map", "density-operator"],
     "On every region containing F, G and H or K one channel recovers all logical density matrices including reference-entangled inputs, and for this code a correction channel exists iff the complementary region has the exact scaled-marginal privacy identity. An earned finite-code equivalence, not a general privacy-to-recovery principle or an approximate statement.",
     ["quantum-error-correcting-code"]),
    (TB + "RegionDephasing.lean",
     ["cptp-map", "entanglement", "density-operator"],
     "Outside the recovery criterion the encoded regional channel factors through basis dephasing of the logical label, and its output on any input with a finite reference is separable (explicit two-product convex decomposition), though classical label information can remain. No entanglement-breaking interface, capacity theorem or admitted piProd.",
     ["quantum-error-correcting-code"]),
    (TB + "RegionEntanglement.lean",
     ["entanglement", "cptp-map", "density-operator"],
     "The encoded logical Bell state stays entangled with the reference on a retained region exactly when the region meets the recovery criterion; the converse uses the local decoder and that a mixture of products cannot decode to an entangled pure state. A Bell-witness converse, not a general channel classification; product inputs stay products.",
     ["quantum-error-correcting-code", "maximally-entangled-state"]),
    (TB + "RegionChannelPrivacy.lean",
     ["cptp-map", "born-rule", "density-operator"],
     "The encoded regional channel is a replacement channel (output the coherent-plus marginal) exactly on regions private for the whole code; on intermediate regions the label measurement recovers precisely the basis-dephased logical input. Channel equalities for all logical mixed states; no full logical-qubit recovery there, capacity or generic QEC theorem.",
     ["quantum-error-correcting-code", "povm"]),
    # --- statement audit ------------------------------------------------------
    (TARGETS + "LatticeGapStatementAuditTargets.lean",
     ["mass-gap", "transfer-matrix", "continuum-limit", "lattice-gauge", "compact-simple-lie-group", "kernel-pure"],
     "Over the defined sSup transfer-matrix pair of Targets/MassGapFromLattice at one coupling, the near-continuum form 'exists c > 0 with c <= latticeMassGap for all a in (0, a0]' holds iff 0 < -log(lambda1/lambda0), one lattice number's sign (the spacing binder is inert since latticeMassGap = C/a); the module also carries pure-kernel guards on that pair. It proves nothing about that sign: the pair's spectral facts are unproved and an empty or unbounded eigenvalue set makes sSup a junk value; latticeGapSurvivesContinuumLimit_unconditional keeps its sorry.",
     ["junk-value"]),
    # --- the stray-key path outside Targets ------------------------------------
    ("PhysProof/Physics/Quantum/GridDiagonalGround.lean",
     ["quantum-product-state", "ground-state-vacuum", "vn-entropy", "hamiltonian", "entanglement", "entanglement-area-law"],
     "A normalized unique ground of a configuration-diagonal grid matrix is one computational product vector up to phase, so every regional entropy is zero; no gap, locality, Hermiticity or dimension premise is used and complex diagonals are allowed. Diagonal in computational coordinates, not a spectral basis; degenerate diagonal grounds can be entangled (zero-operator Bell control), and this restricted class does not resolve the general 2-D area-law target.",
     []),
]

# The five GridIsoperimetry shards get their own records (domain below).
ISO_RECORDS = [
    (ISO + "Core.lean",
     ["edge-isoperimetric-inequality", "vn-entropy", "mutual-information", "entanglement-area-law", "connectivity"],
     "Proves 2 min(|A|, |A^c|) <= boundary(A)^2 on the open L x L grid and the all-state law S(A) <= (log q / 2) boundary^2 for every unit vector, then cut-connectedness (boundary zero iff empty or full), boundary submodularity, symmetric-difference identities, mutual-information, conditional-entropy, CMI and tripartite-information definitions with boundary-squared bounds, and width-weighted linear bounds for no-full-line or every-line regions. Uniform in L but quadratic in the boundary; " + NO_H + "; uniform_area_law_unconditional is untouched.",
     ["conditional-mutual-information", "tripartite-information"]),
    (ISO + "CircuitAndFamilies.lean",
     ["circuit-boundary-budget", "quantum-product-state", "vn-entropy", "mutual-information", "edge-isoperimetric-inequality", "entanglement-area-law"],
     "Lifts the bounded-use circuit bound (2 D log q per unit of boundary for states prepared from a basis product by edge circuits using each edge at most D times) to unions, finite and multi-family indexed unions, and combines it with the geometric box/every-line bounds into joint entropy, mutual-information, CMI and tripartite hierarchies. Linear only for that circuit-prepared class or for width-weighted geometric classes; not a gapped-ground-state area law.",
     ["conditional-mutual-information", "tripartite-information"]),
    (ISO + "PerturbationStability.lean",
     ["vn-entropy", "mutual-information", "strong-subadditivity", "edge-isoperimetric-inequality"],
     "Region and conditioner perturbation stability: entropy, mutual information, conditional entropy, CMI and tripartite information change by amounts bounded through symmetric-difference cardinalities and singleton entropies (union subadditivity from entropy submodularity), with indexed-union and finite-intersection versions and a co-box Loomis-Whitney transport. Every unit vector; " + NO_H + ".",
     ["conditional-mutual-information", "tripartite-information", "loomis-whitney-inequality"]),
    (ISO + "AbsorptionAndTests.lean",
     ["vn-entropy", "mutual-information", "edge-isoperimetric-inequality"],
     "Binary symmetric-difference, relative-complement, intersection and union perturbation stability, and lattice-absorption sharpening of CMI and tripartite-information bounds on proper boxes, with L = 2 Bell-state tests and controls. Every unit vector on the finite open grid; " + NO_H + ".",
     ["conditional-mutual-information", "tripartite-information"]),
    (ISO + "SeparateBoxUnions.lean",
     ["vn-entropy", "mutual-information", "strong-subadditivity", "edge-isoperimetric-inequality"],
     "Hypothesis-free narrow-box four-partition CMI via disjointness, separate-box and dual every-line multi-family union entropy, mutual-information, CMI and tripartite hierarchies (using entropy submodularity), with L = 2 controls. Geometry-restricted finite-grid bounds for every unit vector; " + NO_H + " and no linear gap-only area law.",
     ["conditional-mutual-information", "tripartite-information"]),
]

DOMAIN = {
    "PhysProof/Targets/GridIsoperimetry": {
        "terms": ["edge-isoperimetric-inequality", "entanglement-area-law", "vn-entropy", "mutual-information",
                  "strong-subadditivity", "circuit-boundary-budget", "quantum-product-state", "connectivity"],
        "scope": "The five GridIsoperimetry shards behind the GridIsoperimetry re-export hub: uniform open-grid edge isoperimetry 2 min(|A|, |A^c|) <= boundary^2, the all-state boundary-squared entropy law S(A) <= (log q / 2) boundary^2, width-weighted linear bounds for box or every-line regions, bounded-use circuit bounds 2 D log q per crossing edge for basis-product inputs, and mutual-information, conditional-entropy, conditional-mutual-information, tripartite-information and region-perturbation hierarchies. Finite L x L open grid; the geometric bounds hold for every unit vector and the circuit bounds for the stated circuit-prepared class, with no Hamiltonian, ground-state or spectral-gap hypothesis; the all-state law is uniform in L but quadratic in the boundary. uniform_area_law_unconditional remains open; vocabulary coverage does not certify target closure or a linear gap-only area law. Conditional mutual information, tripartite information and the Loomis-Whitney bound have no glossary entry yet.",
    }
}

TARGETS_DOMAIN_ADDENDUM = (
    "Optional, not required by the gate: append to the existing PhysProof/Targets scope, keeping its "
    "current text and its 'linear gap-only area law' caveat verbatim: \" Session 1061 review "
    "(META/glossary-module-review-2026-11-15/grid-targets.json) adds the grid obstruction, circuit-depth, "
    "layer, two-layer and fixed four-site cluster-code controls on the 3x3 qubit grid; these are exact "
    "finite-grid statements, and their measurement, recovery and logical-operator vocabulary awaits new "
    "entries.\" Suggested extra terms only once those entries exist: quantum-error-correcting-code, povm, "
    "cptp-map, ghz.")

ENTRY_NOTES = [
    {"entry": "cheeger", "note": "GridCheeger and GridCheegerProfile call min(|A|, |A^c|) <= floor(L/2) boundary(A) a Cheeger inequality. That is vertex-count edge expansion; the entry defines h with the smaller side's total degree and relates it to lambda_2 of the normalized Laplacian, which the grid modules never use. A reader hovering 'Cheeger' in those modules gets a different normalization."},
    {"entry": "spectral-gap", "note": "The grid modules' FullSystemGap is a one-sided inequality: <phi, H phi> >= (E0 + Delta)|phi|^2 for phi orthogonal to the ground vector. The entry's sources are dashboard scripts; the finite-matrix usage would be worth a sentence. mass-gap is deliberately not mapped to any grid module."},
    {"entry": "vn-entropy", "note": "The entry's limits paragraph discusses graph-Laplacian density matrices; the grid modules use actual reduced density matrices of normalized pure grid vectors, in nats. The first sentence fits; the source list does not mention the grid layer."},
    {"entry": "entanglement-area-law", "note": "Consistent with the shard: GridGapOnlyAreaObstruction shows a unit gap with unrestricted global parents gives no linear bound, which is the precise content behind the existing 'gap-only area law' match term. The entry's sources could add GridIsoperimetry.lean and GridGapOnlyAreaObstruction.lean."},
]

STRAY = {
    "key": "modules",
    "paths": ["PhysProof/Physics/Quantum/GridDiagonalGround.lean",
              "PhysProof/Targets/GridThreeBoxClusterLogicalZSupport.lean",
              "PhysProof/Targets/GridThreeBoxClusterOperatorAccess.lean"],
    "added_by": "ef1273f8925a327a336a40fbf26621847334c5a2 (2026-11-06, 'loop session', alongside the Papers/cluster-area-law records)",
    "effect": "audit_mapping in scripts/check-glossary-coverage.py reads only module_inventory; an unknown top-level key is ignored. The three paths were never registered and still raise new-module-review findings.",
    "recommendation": "Append the three paths (sorted) to module_inventory and delete the 'modules' key. Two of them (GridThreeBoxClusterLogicalZSupport, GridThreeBoxClusterOperatorAccess) are also in this shard's 64; GridDiagonalGround is also in the Physics/Quantum shard (task claude-glossary-review-quantum-gravity-2026-11-15), so the integrator should keep one record.",
}


def git_show(path: str) -> bytes:
    return subprocess.run(["git", "-C", str(ROOT), "show", f"{BASE}:{path}"], check=True,
                          capture_output=True).stdout


def base_ids() -> set[str]:
    return {e["id"] for e in json.loads(git_show(ENTRY_PATH))}


def expected_shard() -> list[str]:
    """Replicates audit_mapping's new-module rule at BASE for this shard's pattern."""
    files = subprocess.run(["git", "-C", str(ROOT), "ls-tree", "-r", "--name-only", BASE, "--", "PhysProof"],
                           check=True, capture_output=True, text=True).stdout.split()
    inventory = set(json.loads(git_show(MAP_PATH))["module_inventory"])
    return sorted(p for p in files if p.endswith(".lean") and SHARD_RE.match(p) and p not in inventory)


def records() -> list[dict]:
    out = []
    for path, req, why, missing in MODULES + ISO_RECORDS:
        data = git_show(path)
        out.append({"path": path, "sha256": hashlib.sha256(data).hexdigest(),
                    "lines": data.count(b"\n"), "required_concepts": req,
                    "coverage_rationale": why, "missing_concepts": missing})
    return sorted(out, key=lambda r: r["path"])


def build() -> dict:
    recs = records()
    shard = expected_shard()
    used = sorted({c for r in recs for c in r["required_concepts"]} |
                  {c for d in DOMAIN.values() for c in d["terms"]})
    miss_use = {m["proposed_id"]: sorted(r["path"] for r in recs if m["proposed_id"] in r["missing_concepts"])
                for m in MISSING}
    missing = [dict(m, modules=miss_use[m["proposed_id"]], module_count=len(miss_use[m["proposed_id"]]))
               for m in MISSING]
    return {
        "schema_version": 1,
        "session_id": "1061",
        "investigation_id": "claude-glossary-review-grid-targets-2026-11-15",
        "author": "Claude Code worker (Opus 5.5)",
        "base_revision": BASE,
        "scope": ("Coverage review of the Targets grid modules (Targets/Grid*, the GridIsoperimetry shards, "
                  "LatticeGapStatementAuditTargets) that check-glossary-coverage.py reports as new-module-review "
                  "findings at the base revision, plus the three paths under the inert 'modules' key of "
                  "glossary-coverage.json and the new PhysProof/Targets/GridIsoperimetry source-domain record. "
                  "Each record was written from the module header and main statements at the base revision. "
                  "required_concepts lists only entry ids that exist at the base revision; concepts with no entry "
                  "are listed in missing_concepts instead of being mapped to a near neighbour. This records "
                  "vocabulary requirements, not scientific verification, kernel replay or a change to any "
                  "dashboard file; the integrator applies module_inventory and source_domains."),
        "inputs": {
            "glossary_entries_sha256": hashlib.sha256(git_show(ENTRY_PATH)).hexdigest(),
            "coverage_map_sha256": hashlib.sha256(git_show(MAP_PATH)).hexdigest(),
            "checker_sha256": hashlib.sha256(git_show("scripts/check-glossary-coverage.py")).hexdigest(),
            "shard_rule": "paths at base matching " + SHARD_RE.pattern + " that are absent from module_inventory",
        },
        "summary": {
            "gate_findings_in_shard": len(shard),
            "stray_modules_key_paths": len(STRAY["paths"]),
            "stray_paths_outside_shard_findings": sorted(set(STRAY["paths"]) - set(shard)),
            "module_records": len(recs),
            "source_domain_records": len(DOMAIN),
            "distinct_existing_entries_used": len(used),
            "existing_entries_used": used,
            "missing_concepts": len(MISSING),
            "missing_concepts_high_priority": sorted(m["proposed_id"] for m in MISSING if m["priority"] == "high"),
            "modules_with_a_missing_concept": sum(1 for r in recs if r["missing_concepts"]),
            "modules_fully_covered_by_existing_entries": sorted(r["path"] for r in recs if not r["missing_concepts"]),
            "gate_effect_if_applied": ("Adding the 65 paths to module_inventory and the source_domains record removes 64 "
                                       "new-module-review findings in this shard, the GridDiagonalGround finding and the "
                                       "unmapped-domain finding for PhysProof/Targets/GridIsoperimetry (66 of 408 hard "
                                       "findings at base). The gate does not read required_concepts or missing_concepts."),
        },
        "new_modules": recs,
        "source_domains": DOMAIN,
        "stray_modules_key": STRAY,
        "missing_concepts": missing,
        "entry_scope_notes": ENTRY_NOTES,
        "targets_domain_suggestion": TARGETS_DOMAIN_ADDENDUM,
        "limits": ("Coverage rationales paraphrase module headers and statements; they are not proof review. "
                   "A required concept means a reader needs that entry to follow the module, not that the module "
                   "formalizes the entry's whole definition. Missing-concept ids are proposals; the sibling "
                   "missing-concept task or an editor decides final ids and wording."),
    }


def check(doc: dict) -> list[str]:
    errs = []
    ids = base_ids()
    shard = expected_shard()
    paths = [r["path"] for r in doc["new_modules"]]
    if len(paths) != len(set(paths)):
        errs.append("duplicate module record")
    want = set(shard) | set(STRAY["paths"])
    if set(paths) != want:
        errs.append(f"record set differs from shard+stray: missing {sorted(want - set(paths))}, extra {sorted(set(paths) - want)}")
    proposed = {m["proposed_id"] for m in doc["missing_concepts"]}
    for p in proposed & ids:
        errs.append("proposed id already exists: " + p)
    for r in doc["new_modules"]:
        data = git_show(r["path"])
        if hashlib.sha256(data).hexdigest() != r["sha256"]:
            errs.append("sha256 mismatch: " + r["path"])
        if not r["required_concepts"]:
            errs.append("empty required_concepts: " + r["path"])
        for c in r["required_concepts"]:
            if c not in ids:
                errs.append(f"unknown entry id {c} in {r['path']}")
        for c in r["missing_concepts"]:
            if c not in proposed:
                errs.append(f"undeclared missing concept {c} in {r['path']}")
        if len(set(r["required_concepts"])) != len(r["required_concepts"]):
            errs.append("duplicate concept in " + r["path"])
    for path, rec in doc["source_domains"].items():
        if not (ROOT / path).is_dir() and subprocess.run(["git", "-C", str(ROOT), "cat-file", "-e", f"{BASE}:{path}"]).returncode:
            errs.append("domain path absent at base: " + path)
        if not rec["terms"] or any(t not in ids for t in rec["terms"]):
            errs.append("bad domain terms: " + path)
        if "linear gap-only area law" not in rec["scope"]:
            errs.append("domain scope lost the linear gap-only area-law caveat: " + path)
    return errs


def main(argv: list[str]) -> int:
    mode = argv[1] if len(argv) > 1 else "check"
    if mode == "build":
        doc = build()
        OUT.parent.mkdir(parents=True, exist_ok=True)
        OUT.write_text(json.dumps(doc, indent=2, ensure_ascii=False) + "\n")
        print(f"wrote {OUT.relative_to(ROOT)}: {len(doc['new_modules'])} module records")
    # "check <file>" validates another copy (used by the mutation controls).
    target = Path(argv[2]) if mode == "check" and len(argv) > 2 else OUT
    doc = json.loads(target.read_text())
    errs = check(doc)
    for e in errs:
        print("ERROR", e)
    print(f"check: {len(errs)} errors; {len(doc['new_modules'])} records; "
          f"{doc['summary']['gate_findings_in_shard']} shard findings at base")
    return 1 if errs else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
