#!/usr/bin/env python3
"""Author four new glossary entry fragments and their version-2 review receipts.

Concepts: maximally entangled state / Bell pair, perfect tensor, cluster (graph)
state, parent Hamiltonian.

Run from the worktree root:
  python3 META/glossary-new-concepts-2026-11-16/entangled-states/author-entries.py

Every local source is read from Git at BASE (not the working tree), its SHA-256 is
recorded, and every cited declaration is located by line in that exact content; a
missing declaration aborts the run. External URLs are recorded with the date they
were fetched in this review (2026-11-18). Outputs:

  reviews/<id>.json   authored review receipt (immutable once hashed)
  entries/<id>.json   insert-ready entry for dashboard/src/data/glossary-entries.json,
                      carrying the schema_version 2 binding to its receipt

The binding fields follow scripts/check-glossary-coverage.py (review_freshness).
The layout follows the precedent package META/glossary-new-concepts-2026-11-15/.
"""
from __future__ import annotations

import hashlib
import json
import re
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
WORKTREE = HERE.parent.parent.parent
OUT_REL = "META/glossary-new-concepts-2026-11-16/entangled-states"
BASE = "d1e7780fc2626629b561abfc788240c4de5af4c3"
DATE = "2026-11-18"

SCOPE = ("Direct inspection of the cited local definitions, theorem statements and module headers "
         "at the recorded revision, plus the external pages fetched on 2026-11-18 for the general "
         "definition. The review checks the glossary wording against those sources; it is not a new "
         "kernel replay, compiler run, axiom census or independent confirmation of imported dependencies.")
EDITORIAL = ("Definition, visible scope paragraphs, analogy and explicit matching phrases reviewed "
             "together for overclaim, stale status and collisions with existing vocabulary; formal results "
             "kept separate from the general concept and from the open area-law target.")

# --------------------------------------------------------------------------- sources

_cache: dict[str, bytes] = {}


def base_bytes(path: str) -> bytes:
    if path not in _cache:
        _cache[path] = subprocess.run(["git", "-C", str(WORKTREE), "show", f"{BASE}:{path}"],
                                      check=True, capture_output=True).stdout
    return _cache[path]


DECL = r"^[ \t]*(?:@\[[^\]]*\][ \t]*)?(?:(?:private|protected|noncomputable|unsafe|partial)[ \t]+)*" \
       r"(?:theorem|lemma|def|abbrev|structure|instance|class|axiom|inductive|opaque)[ \t]+(?:[\w.']+\.)?{name}(?![\w'])"


def locate(path: str, name: str) -> int:
    """1-based line of a declaration (or `field:<name>` structure field) in the BASE file."""
    text = base_bytes(path).decode()
    if name.startswith("field:"):
        pattern = r"^[ \t]+" + re.escape(name[6:]) + r"[ \t]*:"
    else:
        pattern = DECL.format(name=re.escape(name))
    m = re.search(pattern, text, re.M)
    if not m:
        sys.exit(f"declaration not found at {BASE[:9]}: {path} :: {name}")
    return text.count("\n", 0, m.start()) + 1


def local(path: str, names: list[str], supports: str, header: bool = True) -> dict:
    data = base_bytes(path)
    parts = []
    if header:
        parts.append("module header")
    parts += [f"{n.removeprefix('field:')} (line {locate(path, n)})" for n in names]
    return {"path_or_url": path,
            "sha256_if_local": hashlib.sha256(data).hexdigest(),
            "revision_or_access_date": f"Git revision {BASE}",
            "lines_or_sections": "; ".join(parts),
            "supports": supports}


def web(url: str, sections: str, supports: str) -> dict:
    return {"path_or_url": url, "revision_or_access_date": f"Accessed {DATE} (fetched in this review)",
            "lines_or_sections": sections, "supports": supports}


_leaves: list[str] = []


def code(*paths: str) -> str:
    """Compact file names for the visible reference line (full paths stay in source_references)."""
    if not _leaves:
        listing = subprocess.run(["git", "-C", str(WORKTREE), "ls-tree", "-r", "--name-only", BASE, "PhysProof"],
                                 check=True, capture_output=True, text=True).stdout.split()
        _leaves.extend(path.rsplit("/", 1)[-1] for path in listing)

    def short(p: str) -> str:
        parts = p.split("/")
        return "/".join(parts[-2:]) if _leaves.count(parts[-1]) != 1 else parts[-1]
    return ", ".join(f"<code>{short(p)}</code>" for p in paths)


def link(url: str, label: str) -> str:
    return f'<a href="{url}" target="_blank" rel="noopener">{label}</a>'


def details(id: str, text: str) -> str:
    return (f'<!--P:{id}--><details><summary>Intuition and limits</summary><div class="plain">'
            f'<p class="plain-text">{text}</p></div></details><!--/P-->')


# --------------------------------------------------------------------------- shared paths

PQ = "PhysProof/Physics/Quantum/"
TG = "PhysProof/Targets/"
PG = "PhysProof/Foundations/Pregeometry/"
AREA = TG + "GridAreaLaw.lean"

WIKI_BELL = "https://en.wikipedia.org/wiki/Bell_state"
WIKI_ENT = "https://en.wikipedia.org/wiki/Quantum_entanglement"
HAPPY_ABS = "https://arxiv.org/abs/1503.06237"
HAPPY_HTML = "https://ar5iv.labs.arxiv.org/html/1503.06237"
WIKI_CLUSTER = "https://en.wikipedia.org/wiki/Cluster_state"
WIKI_GRAPH = "https://en.wikipedia.org/wiki/Graph_state"
SAAS_ABS = "https://arxiv.org/abs/quant-ph/0405119"
SAAS_HTML = "https://ar5iv.labs.arxiv.org/html/quant-ph/0405119"
MPS_ABS = "https://arxiv.org/abs/1210.6613"
MPS_HTML = "https://ar5iv.labs.arxiv.org/html/1210.6613"

AREA_EVIDENCE = (["UniformAreaLaw", "uniform_area_law_unconditional"],
                 "UniformAreaLaw is the open gapped grid-local area-law target; uniform_area_law_unconditional "
                 "is closed by sorry at this revision. Cited only to say that the entry's constructions leave it open.")

ENTRIES = []

# 1 ------------------------------------------------------------------ maximally entangled state / Bell pair
src = [PQ + "GridEdgeBell.lean", TG + "GridBellLayer.lean", PQ + "GridMaximalCut.lean",
       TG + "GridAllStateAreaObstruction.lean", AREA]
ENTRIES.append(dict(
    id="maximally-entangled-state",
    title="Maximally entangled state / Bell pair",
    category={"id": "sec-physics", "title": "Physics"},
    aliases=["EPR state", "maximally entangled ket", "maximal entanglement"],
    match_terms=["maximally entangled state", "maximally entangled states", "Bell state", "Bell states",
                 "Bell pair", "Bell pairs", "Bell basis", "EPR pair", "EPR pairs"],
    code_terms=["edgeBellState", "maximalCutState"],
    html=(
        '<p class="entry-definition">' r"A pure state of two systems of dimensions $d\le d'$ is <strong>maximally "
        r'entangled</strong> when the reduced <a href="#density-operator">density operator</a> of the smaller '
        r'system is maximally mixed, $I/d$: its $d$ Schmidt coefficients all equal $d^{-1/2}$ and its '
        r'<a href="#vn-entropy">von Neumann entropy</a> is the maximum, $\log d$. A standard '
        r'example is $d^{-1/2}\sum_i|i\rangle|i\rangle$. The four two-qubit <strong>Bell states</strong> '
        r'$(|00\rangle\pm|11\rangle)/\sqrt2$ and $(|01\rangle\pm|10\rangle)/\sqrt2$ are maximally entangled and '
        'form an orthonormal basis, the Bell basis; two qubits in one of them are a Bell pair (EPR pair).</p>\n'
        '<p class="entry-scope"><code>GridEdgeBell</code> prepares a Bell pair on any grid edge by Hadamard '
        r'then CNOT (<code>edgeBellGate_prepares</code>); each endpoint has entropy $\log 2$. '
        '<code>GridBellLayer</code> places Bell pairs on any list of disjoint edges, and that output is the '
        'unique gapped ground state of an explicit onsite/edge model. '
        '<code>GridMaximalCut</code> gives, for every cut with equally many sites on each side, a state of '
        r'entropy $|A|\log q$ (<code>exists_maximalCut_state</code>) from an arbitrary pairing of '
        'configurations, not a product of Bell pairs.</p>\n'
        '<p class="entry-scope">Half-grid maximal-cut states defeat any linear boundary bound valid for all '
        'states (<code>GridAllStateAreaObstruction</code>); no Hamiltonian or gap is asserted for them, and the gapped '
        '<a href="#entanglement-area-law">entanglement area law</a> target '
        '<code>uniform_area_law_unconditional</code> remains open.</p>\n'
        + details("maximally-entangled-state",
                  'Like two sealed envelopes holding matching random cards: either one alone is a fair coin, yet '
                  'opened together they always agree. The picture breaks exactly where entanglement matters: a Bell '
                  'pair keeps its perfect correlation when both halves are measured in the same rotated basis, which '
                  'pre-printed cards cannot do. Fidelity: 65/100.') + '\n'
        f'<p class="entry-references">Source review: {code(*src)}; {link(WIKI_BELL, "Bell state")}, '
        f'{link(WIKI_ENT, "Quantum entanglement")}.</p>'
        '<p>Related: <a href="#entanglement">entanglement</a> · '
        '<a href="#schmidt-decomposition">Schmidt decomposition</a> · '
        '<a href="#bell-theorem">Bell’s theorem</a>.</p>\n'),
    source_references=src,
    sources_evidence=[
        local(src[0], ["edgeBellKet", "edgeBellGate", "edgeBellState", "edgeBellGate_prepares",
                       "edgeBellState_reduction", "edgeBellState_entropy_right", "edgeBellState_entropy_left"],
              "Bell ket on the two endpoints of any forward grid edge (Ket.MES (Fin 2) reindexed), prepared from "
              "the zero product state by the Hadamard/CNOT gate; whole-edge marginal pure, each endpoint entropy "
              "log 2; header: no many-edge cut sum asserted."),
        local(src[1], ["bellLayerState", "bellLayerState_reduction", "bellLayerState_endpoint_entropies",
                       "bellLayerState_local_ground"],
              "Bell pairs on a list of pairwise-disjoint edges; each selected edge marginal is the pure Bell "
              "reduction; the output is the unique ground state (energy 0, full-system gap lower bound 1) of an "
              "explicit onsite/edge model with terms bounded by two; header: no additive multi-pair entropy formula."),
        local(src[2], ["maximalCutState", "reducedMState_maximalCutState", "vonNeumannEntropy_maximalCutState",
                       "exists_maximalCut_state"],
              "Balanced cut: grid vector from Ket.MES on region configurations via an arbitrary basis pairing; "
              "reduced state uniform; entropy |A| log q; header: kinematic, no locality, Hamiltonian, ground-state "
              "or gap property, does not refute the gapped area-law target; the example disclaims sitewise Bell "
              "factorization."),
        local(src[3], ["exists_halfGrid_entropy_eq_half_log_boundary_sq", "not_uniform_all_state_linear_entropy_bound"],
              "Uses exists_maximalCut_state on the half-grid to defeat every linear entropy-boundary coefficient "
              "for all normalized states; header: no Hamiltonian, ground-state or gap claim; UniformAreaLaw unchanged."),
        local(src[4], *AREA_EVIDENCE),
        web(WIKI_BELL, "lead; Bell basis; Properties of Bell states",
            "Bell states (EPR pairs) are four maximally entangled two-qubit states forming the Bell basis; their "
            "reduced density operators are maximally mixed; the four formulas."),
        web(WIKI_ENT, "Mathematical details: Pure states; Entropy (as a measure of entanglement); Applications: "
                      "Entangled states",
            "A bipartite pure state is maximally entangled when each subsystem's reduced state is maximally mixed; "
            "the four Bell states are maximally entangled and form an orthonormal basis."),
    ],
    findings=("New entry. The general definition is stated for unequal dimensions through the smaller factor; "
              "the Schmidt and entropy forms are the standard equivalents (reduced state diag(lambda_i^2) in the "
              "Schmidt basis equals I/d exactly when all d coefficients are d^(-1/2), and S <= log d with equality "
              "only for I/d). The validator recomputes the four Bell marginals and a product-state negative control. "
              "The in-tree Bell ket is the dependency definition Ket.MES (Fin 2), read from the pinned Lean-QuantumInfo "
              "file .lake/packages/quantumInfo/QuantumInfo/Finite/Braket.lean (lake-manifest revision "
              "9eed7dc0387f29f24f6f746163d4d9613de0c680, sha256 "
              "5c78d97fb141812183c36ddd53791ba392a14d199d59fad27f4486cc137853f6) in the main checkout: vec (i,j) = "
              "if i = j then 1/sqrt(card d) else 0. That dependency file is not a repository file, so it is not a "
              "bound snapshot; the page therefore does not name Ket.MES or quote its formula, and every visible "
              "PhysProof claim rests on the five bound files. The maximal-cut states are kept apart from Bell-pair "
              "products (GridMaximalCut's own example says so) and from any Hamiltonian claim; the area-law "
              "sentence says the gapped target stays open."),
))

# 2 ------------------------------------------------------------------ perfect tensor
src = [PG + "FourQutritPerfectTensor.lean", PG + "TwoPerfectTensorContraction.lean",
       PG + "ThreeQutritErasureCode.lean", PG + "TensorNetwork.lean"]
ENTRIES.append(dict(
    id="perfect-tensor",
    title="Perfect tensor (absolutely maximally entangled state)",
    category={"id": "sec-infocs", "title": "Information & computation"},
    aliases=["AME state", "AME states", "perfect state"],
    match_terms=["perfect tensor", "perfect tensors", "absolutely maximally entangled state",
                 "absolutely maximally entangled states"],
    code_terms=["FourQutritPerfectTensor"],
    html=(
        r'<p class="entry-definition">A tensor with $2n$ legs of equal dimension is <strong>perfect</strong> '
        r'when, for every split of its legs into a set $A$ and its complement with $|A|\le|A^c|$, it is '
        r'proportional to an isometry from $A$ to $A^c$. Read as a pure state of $2n$ parties, any $n$ of them '
        r'are then maximally entangled with the other $n$, and every set of at most $n$ parties has a maximally '
        'mixed reduced state; such states are called absolutely maximally entangled. Perfect tensors are the '
        'building blocks of the HaPPY holographic codes.</p>\n'
        '<p class="entry-scope"><code>FourQutritPerfectTensor</code> builds one case, four qutrit legs with '
        r'amplitude $1/3$ on the nine words $(i,j,i+j,i+2j)$ over $\mathbb Z/3$: both sides of all three '
        'balanced cuts are maximally mixed (<code>all_balanced_marginals</code>), so are the four one-site '
        'marginals (<code>all_single_marginals</code>), and each balanced flattening rescaled by 3 is unitary. '
        '<code>ThreeQutritErasureCode</code> uses it as a one-to-three encoder. '
        '<code>TwoPerfectTensorContraction</code> joins two copies along one bond and matches two boundary '
        r'entropies to min-cut times $\log 3$ (<code>two_cut_entropy_identity</code>); a product-state control '
        'shows the graph alone does not fix them.</p>\n'
        '<p class="entry-scope">No general perfect-tensor predicate, tiling or network theorem is proved, and '
        'the <a href="#tensor-network">HaPPY code</a> record’s perfection premise is still the opaque '
        '<code>IsPerfectHaPPY</code>, supplied by the axiom <code>IsPerfectHaPPY.placeholder</code>; these '
        'constructions do not discharge it.</p>\n'
        + details("perfect-tensor",
                  'Four keepers share a secret so evenly that any two keepers’ notes look like pure noise, yet any '
                  'two together fix the other two exactly. That picture is classical; the tensor also keeps every '
                  'phase coherent, which is why reading one leg as input gives a quantum code rather than a '
                  'classical one. Fidelity: 72/100.') + '\n'
        f'<p class="entry-references">Source review: {code(*src)}; '
        f'{link(HAPPY_ABS, "Pastawski–Yoshida–Harlow–Preskill 2015")}.</p>'
        '<p>Related: <a href="#quantum-error-correcting-code">quantum error-correcting code</a> · '
        '<a href="#holographic-entropy">Ryu-Takayanagi</a>.</p>\n'),
    source_references=src,
    sources_evidence=[
        local(src[0], ["permutationKet", "state", "state_amplitude", "cut", "all_balanced_marginals",
                       "all_single_marginals", "balanced_entropies", "scaledFlattening_unitary",
                       "product_not_uniform"],
              "Explicit four-qutrit pure state with amplitude 1/3 on (a,b,a+b,a+2b) over ZMod 3; uniform marginals "
              "on both sides of the three balanced cuts and on all four single sites; entropies 2 log 3 and log 3; "
              "balanced flattenings scaled by 3 are unitary; product-state control is not uniform; header: no "
              "contraction, HaPPY tiling or opaque proposition asserted."),
        local(src[1], ["raw", "boundaryKet", "left_entropy", "mixed_entropies", "minCuts_control",
                       "two_cut_entropy_identity", "product_boundary_not_cut_entropy"],
              "Two copies contracted along one qutrit bond, normalized by sqrt 3; entropies log 3 and 3 log 3 for "
              "two specified boundary regions equal min-cut times log 3; product boundary control shows geometry "
              "and bond dimension alone do not give the equality; header: only those two regions compared."),
        local(src[2], ["encoder", "encoder_formula", "no_single_share_decoder", "recoverReference_erasure"],
              "Header: the proved four-qutrit perfect tensor becomes an encoder after its one-to-three flattening "
              "is scaled by sqrt 3; encoder defined from permutationKet abCD."),
        local(src[3], ["IsPerfectHaPPY", "IsPerfectHaPPY.placeholder", "HaPPYCode", "field:isPerfect"],
              "HaPPYCode's isPerfect field has type IsPerfectHaPPY numBulk numBoundary bondDim, an opaque Prop "
              "whose default value is the declared axiom IsPerfectHaPPY.placeholder; no perfect tensor is "
              "constructed in this file.", header=False),
        web(HAPPY_ABS, "title, authors, abstract",
            "Pastawski, Yoshida, Harlow, Preskill, 'Holographic quantum error-correcting codes: Toy models for the "
            "bulk/boundary correspondence'; the building block is a tensor with maximal entanglement along any "
            "bipartition."),
        web(HAPPY_HTML, "Section 2, Definition 2 and the following text; Section 5.6; Appendix A.2",
            "Definition 2: a 2n-index tensor is perfect if for any bipartition into A and A^c with |A| <= |A^c| it "
            "is proportional to an isometry from A to A^c; any n of the 2n spins are maximally entangled with the "
            "other n; such states have been called absolutely maximally entangled (AME) states, and any AME state "
            "defines a perfect tensor; Appendix A.2 gives a four-qutrit perfect state from the three-qutrit code."),
    ],
    findings=("New entry. The definition follows the fetched Definition 2 (even number of legs, |A| <= |A^c|, "
              "proportional to an isometry). 'Every set of at most n parties is maximally mixed' is the standard "
              "consequence: for the state read from T, the reduced state on A has matrix V^dagger V where V is T "
              "viewed as a map A -> A^c, which is a multiple of the identity exactly when V is proportional to an "
              "isometry. The validator recomputes all six two-site and four one-site marginals of the in-tree "
              "tensor with exact rational arithmetic and runs two negative controls (the qutrit GHZ state, whose "
              "single-site marginals are uniform but whose 2|2 marginal is not; a mutant (a,b,a+b,a+b) failing on "
              "the CD pair). The in-tree tensor is not claimed to be the same tensor as the paper's Appendix A.2 "
              "example: both are four-qutrit perfect states, but no identification is made. TensorNetwork.lean is "
              "bound so that a change to the HaPPY placeholder makes this review stale. The sibling wave-2 package "
              "gloss-rev-pregeometry-darwinism revises tensor-network to name the same two modules; this entry does "
              "not depend on that revision."),
))

# 3 ------------------------------------------------------------------ cluster (graph) state
src = [TG + "GridThreeBoxClusterControls.lean", TG + "GridThreeBoxClusterCircuit.lean",
       TG + "GridThreeBoxBellControls.lean", TG + "GridThreeBoxGHZControls.lean"]
ENTRIES.append(dict(
    id="cluster-state",
    title="Cluster state (graph state)",
    category={"id": "sec-physics", "title": "Physics"},
    aliases=["linear cluster state", "four-qubit cluster state"],
    match_terms=["cluster state", "cluster states", "graph state", "graph states"],
    code_terms=["threeBoxClusterState"],
    html=(
        r'<p class="entry-definition">A <strong>graph state</strong> puts a qubit at each vertex of a graph, '
        r'prepares every qubit in $|+\rangle=(|0\rangle+|1\rangle)/\sqrt2$ and applies a controlled-Z gate along '
        r'every edge; equivalently it is the joint $+1$ eigenvector of the operators $X_v\prod_{w\sim v}Z_w$, one '
        r'per vertex. A <strong>cluster state</strong> is a graph state on a connected piece of a lattice, such as '
        'a chain or a square grid, and serves as the resource of one-way quantum computation. The four-qubit chain '
        'state is '
        r'locally equivalent to $\tfrac12(|0000\rangle+|0011\rangle+|1100\rangle-|1111\rangle)$ and not to the '
        '<a href="#ghz">GHZ state</a>. The name is unrelated to the '
        '<a href="#clustering-of-correlations">cluster property</a> and the '
        '<a href="#cluster-expansion">cluster expansion</a>.</p>\n'
        r'<p class="entry-scope">PhysProof has one such vector, not the general construction. On a $3\times3$ '
        r'qubit grid, <code>threeBoxClusterState</code> is $\tfrac12(|0000\rangle+|0011\rangle+|1100\rangle'
        r'-|1111\rangle)$ on one active site in each region F, G, H, K of a partition, with the other five sites '
        'in $|0\\rangle$. Two Bell blocks and one CZ prepare it (<code>threeBoxClusterCircuit_prepares</code>), '
        r'and $I_3(F{:}G{:}H)=-\log 2$, where the GHZ control is positive '
        '(<code>threeBoxCluster_tripartiteInformation_neg</code>). Reading it as the chain state, up to '
        'Hadamards on the F and K sites, is this review’s check, not a Lean theorem. Further '
        '<code>GridThreeBoxCluster</code> modules build on this fixed vector; the library has no general '
        'graph-state or stabilizer formalism.</p>\n'
        + details("cluster-state",
                  'Draw a graph, put a coin balanced between heads and tails on every dot, and add one phase kick '
                  'across every drawn line: the drawing is the recipe. Measuring dots one at a time then steers '
                  'what remains, which is how one-way computation spends the state. The picture hides that '
                  'different drawings can give equivalent states. Fidelity: 68/100.') + '\n'
        f'<p class="entry-references">Source review: {code(*src)}; {link(WIKI_CLUSTER, "Cluster state")}, '
        f'{link(WIKI_GRAPH, "Graph state")}, {link(SAAS_ABS, "Scarani et al. 2004")}.</p>'
        '<p>Related: <a href="#entanglement">entanglement</a> · '
        '<a href="#quantum-error-correcting-code">quantum error-correcting code</a>.</p>\n'),
    source_references=src,
    sources_evidence=[
        local(src[0], ["threeBoxClusterConfiguration", "threeBoxClusterState", "threeBoxClusterState_norm",
                       "threeBoxCluster_entropies", "threeBoxCluster_tripartiteInformation",
                       "threeBoxCluster_tripartiteInformation_neg"],
              "Header: in party order F,G,H,K the vector is (0000 + 0011 + 1100 - 1111)/2 with active sites "
              "(1,2),(1,1),(0,1),(0,0) and spectator bits zero; I3(F:G:H) = -log 2; complements the positive GHZ "
              "and zero two-Bell controls; no circuit, Hamiltonian, gap, general bound or sharpness claim in this "
              "file. Configuration: sites (1,2),(1,1) carry bit a, (0,1),(0,0) carry bit b, amplitude -1/2 only "
              "for a = b = 1."),
        local(src[1], ["threeBoxClusterCZ", "threeBoxClusterCircuit", "threeBoxClusterCircuit_prepares",
                       "threeBoxClusterCircuit_resources", "threeBoxClusterCircuit_information"],
              "Two disjoint Bell blocks on G-F and K-H, then controlled-Z on H-G, prepare exactly the cluster "
              "vector from the zero state; two layers, three distinct edges; header: not a Hamiltonian/gap "
              "construction."),
        local(src[2], ["threeBoxBellF", "threeBoxBellG", "threeBoxBellH", "threeBoxBellK", "threeBoxBell_partition"],
              "The regions F (complement of the upper-left 2x2 box), G = {(1,1)}, H = {(0,1)} and K = {(0,0),(1,0)} "
              "form a partition of the 3x3 grid; these are the regions of I3(F:G:H)."),
        local(src[3], ["threeBoxGHZState", "threeBoxGHZ_tripartiteInformation_pos"],
              "GHZ control on the same four active sites and regions has I3 = log 2 > 0."),
        web(WIKI_CLUSTER, "lead; Examples with qubits",
            "Cluster states as graph states on connected lattice subsets; correlation operators K(a) = sigma_x(a) "
            "times sigma_z on the neighbourhood; preparation by Hadamards on |0...0> then controlled-Z between "
            "adjacent qubits; usefulness for the one-way quantum computer; the four-qubit example is not a GHZ state."),
        web(WIKI_GRAPH, "lead; Formal definition (quantum circuit; stabilizer formalism)",
            "Graph state from |+> qubits and controlled-Z on each edge; equivalently the +1 eigenstate of "
            "X_v times Z on the neighbours N(v)."),
        web(SAAS_ABS, "title, authors, abstract",
            "Scarani, Acin, Schenck, Aspelmeyer, 'Nonlocality of cluster states of qubits'."),
        web(SAAS_HTML, "Section I (Introduction), after Eq. 3",
            "The four-qubit cluster state |phi4> is not locally equivalent to the 4-qubit GHZ state but to "
            "1/2(|0000>+|0011>+|1100>-|1111>)."),
    ],
    findings=("New entry. The computational-basis form and the non-equivalence to GHZ come from the fetched "
              "Scarani-Acin-Schenck-Aspelmeyer text. The statement that the in-tree vector is the linear chain "
              "graph state F-G-H-K after Hadamards on F and K is this review's own check: the validator builds "
              "CZ(F,G) CZ(G,H) CZ(H,K) |++++> exactly, applies H on F and K, and compares with the in-tree "
              "amplitudes (equal), with two negative controls (Hadamards on G and H instead; the four-qubit GHZ "
              "vector). No in-tree theorem states this identification, and the page says so. The page keeps the "
              "cluster state apart from clustering-of-correlations and cluster-expansion by explicit links, and "
              "from GHZ by the I3 sign, which is in-tree. The GridThreeBoxCluster family has 32 modules at base; "
              "the page says only that further modules build on this vector (existential), and the parent and code "
              "results are described in the parent-hamiltonian and quantum-error-correcting-code entries. "
              "'No general graph-state or stabilizer formalism' rests on a case-insensitive grep of PhysProof/ at "
              "base for 'graph state', 'cluster state', 'stabilizer' and 'linear cluster': the only 'stabilizer' "
              "hits are group-theoretic stabilizer subgroups in Algebra/LieGroup (SpecialUnitaryBlock, "
              "OctonionQuaternionStabilizer, SpecialOrthogonalStabilizer/Subspace); that negative claim is not "
              "bound to a snapshot and could go stale if such a formalism is added."),
))

# 4 ------------------------------------------------------------------ parent Hamiltonian
src = [PQ + "GridParentHamiltonian.lean", TG + "GridGapOnlyAreaObstruction.lean", TG + "GridBellLayer.lean",
       TG + "GridThreeBoxClusterGround.lean", PQ + "GridBellGapObstruction.lean",
       TG + "GridThreeBoxClusterTwoBody.lean", PQ + "GridState.lean", AREA]
ENTRIES.append(dict(
    id="parent-hamiltonian",
    title="Parent Hamiltonian",
    category={"id": "sec-physics", "title": "Physics"},
    aliases=["local parent", "frustration-free parent", "projector parent"],
    match_terms=["parent Hamiltonian", "parent Hamiltonians"],
    code_terms=["parentHamiltonian"],
    html=(
        '<p class="entry-definition">A <strong>parent Hamiltonian</strong> of a given state is a '
        '<a href="#hamiltonian">Hamiltonian</a>, usually a sum of local terms, that has the state as a '
        '<a href="#ground-state-vacuum">ground state</a>. It is frustration-free when the state minimizes every '
        'term separately; uniqueness of the ground state and a <a href="#spectral-gap">spectral gap</a> are '
        'further properties. Injective matrix product states have local, frustration-free, gapped parents with '
        'the state as unique ground state. Without locality the question is empty: '
        r'$I-|\Omega\rangle\langle\Omega|$ has any unit vector $\Omega$ as unique ground state with gap one.</p>' '\n'
        '<p class="entry-scope"><code>GridParentHamiltonian</code> builds that projector for every normalized grid '
        'vector (<code>parentHamiltonian_uniqueGround</code>); <code>GridGapOnlyAreaObstruction</code> uses it to '
        'show that a unit gap and bounded norm alone give no linear entropy-boundary bound. Local parents with '
        'unique ground state and gap at least one exist for disjoint Bell pairs '
        '(<code>bellLayerState_local_ground</code>, onsite/edge terms) and for the cluster vector '
        '(<code>threeBoxClusterGround_ground_gap</code>, nine commuting projectors on at most three sites).</p>\n'
        '<p class="entry-scope">No onsite/nearest-neighbour model with positive gap has an opposite-corner Bell '
        r'pair on a $2\times2$ grid as unique ground state '
        '(<code>oppositeCornerBell_no_positive_gap_local_ground</code>), and no Hermitian sum of terms on at most two sites '
        'has the cluster vector as unique ground state (<code>threeBoxCluster_twoBody_not_uniqueGround</code>). '
        'These finite exact results neither prove nor refute the '
        '<a href="#entanglement-area-law">entanglement area law</a> target '
        '<code>uniform_area_law_unconditional</code>.</p>\n'
        + details("parent-hamiltonian",
                  'Every lock has some key cut exactly for it, so owning a key proves nothing. The real question is '
                  'whether a key made from a small standard blank, a few local terms, opens this lock and no other. '
                  'The picture omits the gap, which measures how firmly the wrong keys are refused. Fidelity: 75/100.')
        + '\n'
        f'<p class="entry-references">Source review: {code(*src)}; '
        f'{link(MPS_ABS, "Fernández-González et al. 2012")}.</p>\n'),
    source_references=src,
    sources_evidence=[
        local(src[0], ["parentHamiltonian", "parentHamiltonian_isHermitian", "parentHamiltonian_uniqueGround",
                       "parentHamiltonian_gap", "parentHamiltonian_opNorm_le"],
              "parentHamiltonian Omega = 1 - |Omega><Omega| for every grid vector; unique zero-energy ground ray, "
              "full-system gap lower bound one, operator norm at most one; header: global matrix, no onsite or "
              "nearest-neighbour decomposition asserted."),
        local(src[1], ["exists_unitGap_entropy_mutualInfo_gt_linear_boundaries",
                       "not_uniform_unitGap_linear_entropy_bound"],
              "Uses parentHamiltonian on volume-law states: Hermiticity, unique ground state, unit gap and norm at "
              "most one imply no lattice-uniform linear entropy-boundary coefficient; header: unrestricted global "
              "operators, does not refute UniformAreaLaw."),
        local(src[2], ["bellLayerState_local_ground"],
              "Onsite/edge (IsGridHamiltonian 2) model whose unique ground state at energy 0 is the Bell-layer "
              "output, with full-system gap lower bound one."),
        local(src[3], ["threeBoxClusterGroundTerm", "threeBoxClusterGroundHamiltonian",
                       "threeBoxClusterGroundTerm_properties", "threeBoxClusterGroundTerm_commute",
                       "threeBoxClusterGroundTerm_supported", "threeBoxClusterGround_ground_gap"],
              "Nine conjugated onsite projectors: positive, idempotent, norm at most one, annihilate the cluster "
              "vector, pairwise commuting, each supported on at most three sites (upper bounds); the sum has the "
              "cluster vector as unique ground ray with gap lower bound one; header: one finite frustration-free "
              "model, no area-law result."),
        local(src[4], ["oppositeCornerBell_gap_nonpos", "oppositeCornerBell_no_positive_gap_local_ground"],
              "No onsite/nearest-neighbour model with positive full-system gap has the opposite-corner Bell state "
              "on the 2x2 grid as unique ground state; header: not an area-law counterexample or asymptotic statement."),
        local(src[5], ["threeBoxCluster_twoBody_gap_nonpos", "threeBoxCluster_twoBody_not_uniqueGround",
                       "threeBoxClusterGround_no_twoBody_decomposition"],
              "Any finite sum of operators supported on at most two sites gives the cluster vector and its "
              "orthogonal partner equal energy; with a Hermitian total it cannot have the cluster vector as unique "
              "ground ray; the three-site parent has no such decomposition."),
        local(src[6], ["IsGridHamiltonian", "UniqueGround", "FullSystemGap"],
              "Definitions of the onsite/edge locality class with term norm bound, the unique ground ray predicate "
              "(normalization, eigenvector, energy lower bound, phase uniqueness) and the full-system gap inequality."),
        local(src[7], *AREA_EVIDENCE),
        web(MPS_ABS, "title, authors, abstract",
            "Fernandez-Gonzalez, Schuch, Wolf, Cirac, Perez-Garcia, 'Frustration free gapless Hamiltonians for "
            "Matrix Product States': for every MPS one can construct a parent Hamiltonian."),
        web(MPS_HTML, "Abstract; Section 1; Section 2.2 Definition 2; Section 2.3 Definition 3 and Theorem 2.2; "
                      "Section 4.2",
            "Parent Hamiltonian H = sum of local projectors onto the orthogonal complement of the local support; "
            "local, frustration free, has the MPS as ground state, gapped; unique ground state in the injective "
            "case; frustration free means ground states minimize each local term."),
    ],
    findings=("New entry. 'Hamiltonian' stays with the hamiltonian entry: the new match terms are the two-word "
              "forms only, and the validator's port of the browser matcher confirms that 'parent Hamiltonian' "
              "resolves to this entry while a bare 'Hamiltonian' still resolves to hamiltonian. The definition "
              "names the trivial global projector up front because PhysProof's parentHamiltonian is exactly that "
              "operator; locality is where the content lies. Every UniqueGround/FullSystemGap statement cited is "
              "read against GridState.lean's definitions (gap is a lower bound, not attained). The two-body "
              "obstruction is stated with its Hermitian-total hypothesis. The validator recomputes, for the "
              "four-qubit active part, that the cluster vector and its partner have equal one- and two-site "
              "reduced states (consistent with the in-tree obstruction) and, as a negative control, different "
              "reduced states on the two three-site sets containing both F and G (FGH, FGK); the partner is Z_F "
              "applied to the cluster vector, so sets missing F or G agree. This is consistent with the in-tree "
              "three-site parent, whose F/G-sourced terms are supported in FGH, separating them. None of these "
              "statements bears on UniformAreaLaw, which the page says remains open."),
))

# --------------------------------------------------------------------------- write


def fingerprint(entry: dict) -> str:
    content = {k: entry.get(k, [] if k == "code_terms" else None)
               for k in ("id", "title", "category", "html", "aliases", "match_terms", "code_terms")}
    return hashlib.sha256(json.dumps(content, ensure_ascii=False, sort_keys=True,
                                     separators=(",", ":")).encode()).hexdigest()


def dump(obj) -> bytes:
    return (json.dumps(obj, indent=1, ensure_ascii=False) + "\n").encode()


def main() -> None:
    (HERE / "reviews").mkdir(exist_ok=True)
    (HERE / "entries").mkdir(exist_ok=True)
    for spec in ENTRIES:
        id = spec["id"]
        evidence_sources = spec["sources_evidence"]
        local_paths = [s["path_or_url"] for s in evidence_sources if not s["path_or_url"].startswith("https://")]
        urls = [s["path_or_url"] for s in evidence_sources if s["path_or_url"].startswith("https://")]
        if local_paths != spec["source_references"]:
            sys.exit(f"{id}: evidence order differs from source_references")
        primary = spec["source_references"][0]
        review = {"date": DATE, "source_revision": BASE, "source": primary,
                  "sources": [p for p in local_paths if p != primary] + urls, "scope": SCOPE}
        entry = {"id": id, "title": spec["title"], "category": spec["category"], "aliases": spec["aliases"],
                 "match_terms": spec["match_terms"]}
        if spec["code_terms"]:
            entry["code_terms"] = spec["code_terms"]
        entry.update({"html": spec["html"], "source_references": spec["source_references"],
                      "editorial_review": {"date": DATE, "scope": EDITORIAL}, "review": review})
        receipt = {"id": id, "entry": entry,
                   "evidence": {"sources": evidence_sources, "findings": spec["findings"],
                                "disposition": "new-source-reviewed-concept"}}
        receipt_bytes = dump(receipt)
        receipt_rel = f"{OUT_REL}/reviews/{id}.json"
        (HERE / "reviews" / f"{id}.json").write_bytes(receipt_bytes)
        bound = dict(entry)
        bound["review"] = dict(review, schema_version=2, content_sha256=fingerprint(entry),
                               receipt={"path": receipt_rel, "sha256": hashlib.sha256(receipt_bytes).hexdigest()},
                               source_snapshots=[{"path": s["path_or_url"], "sha256": s["sha256_if_local"]}
                                                 for s in evidence_sources if "sha256_if_local" in s])
        (HERE / "entries" / f"{id}.json").write_bytes(dump(bound))
        print(id, fingerprint(entry)[:12], hashlib.sha256(receipt_bytes).hexdigest()[:12])


if __name__ == "__main__":
    main()
