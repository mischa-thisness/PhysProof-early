#!/usr/bin/env python3
"""Build META/glossary-module-review-2026-11-15/quantum-gravity.json.

Hashes are taken from the base revision with `git show BASE:path`, not from
the working tree. Run from the worktree root; default mode rebuilds in memory
and compares with the committed shard (ignoring recorded_at); --write rewrites it.
Concept ids are validated against the base revision's
glossary-entries.json; the module list is validated against the coverage
checker's new-module-review findings for the two directories.
"""
from __future__ import annotations

import hashlib
import json
import subprocess
import sys
from collections import Counter
from datetime import datetime, timezone
from pathlib import Path

HERE = Path(__file__).resolve().parent
WT = HERE.parents[1]
BASE = "b5e30e24cb742c50eb70d94afa2e16f18c66271c"
OUT = WT / "META/glossary-module-review-2026-11-15/quantum-gravity.json"
COV = HERE / "checker-findings-base.json"


def show(path: str) -> bytes:
    return subprocess.run(["git", "-C", str(WT), "show", f"{BASE}:{path}"],
                          check=True, capture_output=True).stdout


Q = "PhysProof/Physics/Quantum/"
G = "PhysProof/Physics/Gravity/"

GRID = ("The grid is the open L x L square lattice Fin L x Fin L with forward "
        "nearest-neighbour edges and q levels per site; a state is an unnormalized "
        "vector over configurations and entropy is the natural-log von Neumann "
        "entropy of the actual reduced matrix.")

MODULES = [
    {
        "path": G + "PhotonSphere.lean",
        "required_concepts": ["general-relativity", "black-hole-horizon", "deriv-fderiv"],
        "missing_concepts": ["schwarzschild-metric", "photon-sphere", "black-hole-shadow"],
        "coverage_rationale": (
            "Real-variable calculus on one supplied function. The Schwarzschild lapse "
            "f = 1 - 2M/r and the null effective potential V(r) = (1 - 2M/r)/r^2 are "
            "definitions in geometric units G = c = 1; the reduction from the geodesic "
            "equation appears only in a docstring, so the metric is cited, not solved "
            "from Einstein's equations. Proved: the lapse vanishes at r = 2M (a "
            "coordinate fact, not the global causal definition of an event horizon), "
            "the HasDerivAt derivative 2(3M - r)/r^4, r = 3M as the unique nonzero "
            "critical point, V(3M) = 1/(27 M^2), the factorization (r - 3M)^2 (r + 6M) "
            "/ (27 M^2 r^3) giving a strict global maximum on r > 0 for M > 0, "
            "b_crit^2 = 27 M^2 and sqrt 27 = 3 sqrt 3. The shadow angular diameter "
            "2 b_crit / D is a definition (no ray tracing or lensing); the scaling "
            "identity is algebra. Capture versus escape for b below or above b_crit is "
            "stated in docstrings, not proved. Non-rotating case only. This is one "
            "module, not a theory of gravity; the header's 'first-principles "
            "derivation' overstates what the declarations establish."
        ),
    },
    {
        "path": Q + "CasimirModeSum.lean",
        "required_concepts": ["casimir-effect", "dirichlet-mode", "riemann-zeta",
                              "analytic-continuation", "deriv-fderiv", "planck-units"],
        "missing_concepts": ["zeta-function-regularization", "zero-point-energy"],
        "coverage_rationale": (
            "Ideal parallel-plate formulas. Proved: the profiles sin(n pi x/d) vanish "
            "at both plates, wavenumber spacing pi/d, the finite Nicomachus cube sum, "
            "zeta(-1) = -1/12 and zeta(-3) = 1/120 from Mathlib's Bernoulli formula, "
            "E/A = -pi^2 hbar c/(720 d^3), the HasDerivAt bridge dE/dd = -P with "
            "P = -pi^2 hbar c/(240 d^4), the relation d P = 3 E/A, the natural-unit "
            "(hbar = c = 1) specializations and dilation scaling. Scope limits: the "
            "energy per area is defined as a hand-supplied transverse prefactor "
            "-pi^2 hbar c/(6 d^3) times Re zeta(-3), and the pressure is defined by its "
            "closed formula. No theorem relates the divergent mode sum, the finite "
            "cutoff sum or the transverse integration to zeta(-3), so the "
            "regularization step is a definitional identification, not a derivation. "
            "Perfect conductors at zero temperature; no field quantization, material "
            "response or thermal corrections. The quantization converse (only k = n "
            "pi/d) is not proved here; dirichlet-mode's theorem lives in DirichletBox."
        ),
    },
    {
        "path": Q + "GridArbitraryCut.lean",
        "required_concepts": ["vn-entropy", "entanglement", "density-operator",
                              "entanglement-area-law", "logarithm"],
        "missing_concepts": ["maximally-entangled-state"],
        "coverage_rationale": (
            "Kinematic existence. For every grid cut A and q > 0 there is a normalized "
            "state with S(A) = min(|A|, |A^c|) log q: a maximally entangled ket pairs the "
            "smaller side with an equal-size subset of the other side and the remaining "
            "sites carry a basis product factor; the entropy is computed from the actual "
            "reduced state and uses complement-entropy equality. " + GRID + " No "
            "sitewise Bell-pair factorization, preparation circuit, Hamiltonian, ground "
            "state or gap is asserted, so it is a volume-law example, not a statement "
            "about area laws of gapped ground states."
        ),
    },
    {
        "path": Q + "GridBellGapObstruction.lean",
        "required_concepts": ["hamiltonian", "spectral-gap", "ground-state-vacuum",
                              "entanglement", "qubit"],
        "missing_concepts": ["local-hamiltonian", "parent-hamiltonian", "bell-state"],
        "coverage_rationale": (
            "One finite state. On the 2 x 2 qubit grid the Bell pair on opposite "
            "corners and its phase-flipped orthogonal partner have equal energy under "
            "every onsite plus nearest-neighbour Hamiltonian (IsGridHamiltonian: terms "
            "supported on a site or a forward edge, norm at most J, Hermitian sum). If "
            "the Bell pair is an eigenvector, the full-system gap inequality forces "
            "Delta <= 0, so no positive-gapped grid-local Hamiltonian has it as unique "
            "ground state, at any energy or norm bound. Uniqueness is not used for the "
            "Delta <= 0 step. A zero-gap example inhabits the hypotheses. Not an "
            "area-law counterexample, not asymptotic, and specific to this state."
        ),
    },
    {
        "path": Q + "GridBellGapStability.lean",
        "required_concepts": ["hamiltonian", "spectral-gap", "eigenvalue-eigenvector",
                              "entanglement", "normed-space"],
        "missing_concepts": ["local-hamiltonian", "bell-state"],
        "coverage_rationale": (
            "Quantitative finite version of the opposite-corner obstruction. An exact "
            "normalized eigenvector of a grid-local 2 x 2 Hamiltonian that satisfies the "
            "full-system gap inequality with Delta > 0 lies at vector-norm distance at "
            "least Delta/(2 ||H|| + Delta) from the opposite-corner Bell state, hence at "
            "least Delta/(16 J + Delta) when the four onsite and four edge terms have "
            "norm at most J. Exact eigen equation only (no residual tolerance); "
            "constants not claimed optimal; ordinary vector distance, not trace distance "
            "or fidelity; no asymptotic family or area-law content."
        ),
    },
    {
        "path": Q + "GridDiagonalGround.lean",
        "required_concepts": ["ground-state-vacuum", "diagonal-operator",
                              "quantum-product-state", "vn-entropy", "entanglement",
                              "entanglement-area-law"],
        "missing_concepts": [],
        "coverage_rationale": (
            "A normalized unique ground state of a matrix diagonal in the grid's "
            "computational product basis is a single basis product vector up to global "
            "phase, so every regional entropy is zero. Complex diagonal entries are "
            "allowed; no gap, locality or Hermiticity premise beyond the project's "
            "UniqueGround predicate. Diagonality is in the tensor-product coordinates, "
            "not an arbitrary eigenbasis. The zero operator with a Bell ground shows "
            "degenerate diagonal grounds can be entangled. The header says this "
            "restricted class does not resolve the two-dimensional area-law target. "
            + GRID
        ),
    },
    {
        "path": Q + "GridEdgeBell.lean",
        "required_concepts": ["entanglement", "qubit", "unitary-operator", "vn-entropy",
                              "quantum-product-state", "circuit-boundary-budget"],
        "missing_concepts": ["bell-state", "quantum-logic-gate"],
        "coverage_rationale": (
            "On any forward edge of a qubit grid, the Hadamard/CNOT unitary lifted to "
            "the edge maps the all-zero product state to a Bell pair on the edge with "
            "the exterior left in the zero product state. The whole-edge reduction is "
            "the pure Bell ket, and each endpoint has entropy log 2. This generalizes "
            "the single-gate Bell example used by the circuit-boundary-budget entry; no "
            "sum of entropies over a many-edge cut and no circuit-depth claim is made."
        ),
    },
    {
        "path": Q + "GridEntropyConditional.lean",
        "required_concepts": ["vn-entropy", "strong-subadditivity", "entanglement"],
        "missing_concepts": ["conditional-entropy"],
        "coverage_rationale": (
            "Bounds on the entropy difference S(A u B) - S(B) for one normalized grid "
            "vector: it is at most S(A \\ B) in absolute value, hence at most |A \\ B| "
            "log q, and it decreases from B to C when B is a subset of C and A n C is "
            "inside B (newly added conditioning sites must avoid the unconditioned part "
            "of A). Proved from grid submodularity, which rests on Lean-QuantumInfo's "
            "strong subadditivity. Bell controls show strict decrease, both saturated "
            "signs and failure when either set premise is dropped. Fixed-state region "
            "bounds; no state continuity, Hamiltonian, gap or area-law claim. The "
            "module deliberately introduces no separate conditional-entropy definition."
        ),
    },
    {
        "path": Q + "GridEntropyConditionerStability.lean",
        "required_concepts": ["vn-entropy", "mutual-information", "strong-subadditivity",
                              "entanglement"],
        "missing_concepts": ["conditional-mutual-information"],
        "coverage_rationale": (
            "For one normalized grid vector and arbitrary overlapping regions A, B, "
            "changing the conditioner C to C' changes the four-entropy expression "
            "S(AC) + S(BC) - S(ABC) - S(C) by at most twice the sum of singleton "
            "entropies over C sym-diff C', hence at most 2 |C sym-diff C'| log q, by "
            "single-site insertion cases and finite induction. It does not assert that "
            "this expression is nonnegative for arbitrary overlaps. The Bell state "
            "attains the coefficient two and refutes replacing the singleton sum by the "
            "entropy of the whole changed region. Fixed-state region bounds; no state "
            "continuity, circuit or ground-state claim."
        ),
    },
    {
        "path": Q + "GridEntropyContinuity.lean",
        "required_concepts": ["vn-entropy", "density-operator", "normed-space"],
        "missing_concepts": ["entropy-continuity-bound"],
        "coverage_rationale": (
            "The reduced state, packaged as a Lean-QuantumInfo mixed state, is "
            "continuous on the unit sphere of grid vectors, so regional entropy is "
            "continuous in the vector norm; a strict entropy gap at one normalized "
            "vector gives some positive norm radius separating it from all normalized "
            "vectors below the threshold. Qualitative only: no explicit radius, "
            "dimension-uniform modulus or Fannes-Audenaert type bound is supplied."
        ),
    },
    {
        "path": Q + "GridEntropyRegionDistance.lean",
        "required_concepts": ["vn-entropy", "strong-subadditivity", "logarithm"],
        "missing_concepts": ["entropy-region-inequalities"],
        "coverage_rationale": (
            "For one normalized grid vector: posimodularity S(A \\ B) + S(B \\ A) <= "
            "S(A) + S(B) from submodularity plus complement-entropy equality, "
            "|S(A) - S(B)| <= S(A sym-diff B) <= |A sym-diff B| log q, and a triangle "
            "inequality for the symmetric-difference entropy. Changes of region, not "
            "changes of state. The header notes this is a pseudometric, not a metric: "
            "complementary regions have distance zero and product states make every "
            "distance zero; no metric instance or mixed-global extension is asserted."
        ),
    },
    {
        "path": Q + "GridEntropyRegionStability.lean",
        "required_concepts": ["vn-entropy", "mutual-information", "strong-subadditivity",
                              "entanglement"],
        "missing_concepts": ["conditional-entropy"],
        "coverage_rationale": (
            "For one normalized grid vector, changing A to A' with B fixed and D = A "
            "sym-diff A': the conditional-entropy difference S(A u B) - S(B) moves by at "
            "most S(D \\ B), and the expression S(A) + S(B) - S(A u B) by at most S(D) + "
            "S(D \\ B); cardinality constants one and two. Regions may overlap, so the "
            "second expression is the mutual-information formula only for disjoint A, "
            "B. Bell controls refute the entropy-only 2 S(D) bound and attain the "
            "constants. No state continuity, Hamiltonian, gap or area-law claim."
        ),
    },
    {
        "path": Q + "GridEntropySubadditivity.lean",
        "required_concepts": ["vn-entropy", "strong-subadditivity", "density-operator"],
        "missing_concepts": ["entropy-region-inequalities"],
        "coverage_rationale": (
            "S(A u B) <= S(A) + S(B) for disjoint grid regions of a normalized vector: "
            "the actual union reduction is relabelled onto the two region "
            "configuration spaces and Lean-QuantumInfo's ordinary subadditivity "
            "(itself proved there from strong subadditivity) applies. Only "
            "normalization and disjointness are assumed. Basis products attain "
            "equality; the Bell state with its complement is strict. No "
            "overlapping-region version (that is in GridEntropySubmodularity) and no "
            "area-law bound."
        ),
    },
    {
        "path": Q + "GridEntropySubmodularity.lean",
        "required_concepts": ["strong-subadditivity", "vn-entropy", "density-operator",
                              "mutual-information"],
        "missing_concepts": ["conditional-mutual-information", "entropy-region-inequalities"],
        "coverage_rationale": (
            "S(A u B) + S(A n B) <= S(A) + S(B) for arbitrary, possibly overlapping, grid "
            "regions of a normalized vector: A u B is split into A \\ B, A n B, B \\ A and "
            "the actual marginals are identified before Lean-QuantumInfo's strong "
            "subadditivity is applied; union subadditivity without disjointness "
            "follows. Basis products attain equality. The header states that the "
            "four-entropy conditional-mutual-information expression is not claimed "
            "nonnegative for arbitrary overlaps, and a Bell control makes it negative."
        ),
    },
    {
        "path": Q + "GridLocalExpectations.lean",
        "required_concepts": ["density-operator", "trace", "inner-product"],
        "missing_concepts": ["local-operator"],
        "coverage_rationale": (
            "For any grid vector and any complex matrix a on a region A, the inner "
            "product <Omega, (a lifted to the grid) Omega> equals tr(a rho_A) with rho_A "
            "the actual reduced matrix. Neither normalization nor Hermiticity is "
            "required (the zero vector is an allowed instance), so this is a trace "
            "identity, not by itself a Born-rule or observable statement."
        ),
    },
    {
        "path": Q + "GridLocalityWitness.lean",
        "required_concepts": ["hamiltonian", "entanglement", "qubit", "graph-basics",
                              "vn-entropy"],
        "missing_concepts": ["local-hamiltonian", "parent-hamiltonian", "bell-state"],
        "coverage_rationale": (
            "An operator supported on a set has zero matrix entries between basis "
            "configurations that differ outside the set, so a sum of onsite and "
            "forward-edge terms cannot connect configurations differing at two distinct "
            "nonadjacent sites. The opposite-corner Bell pair on the 2 x 2 qubit grid "
            "(endpoints at graph distance two) violates this for its projector-"
            "complement parent 1 - |Omega><Omega|, whose indicated entry is -1/2; its "
            "corner entropy is computed. A finite witness about that one parent matrix; "
            "other parents and asymptotic families are not addressed here."
        ),
    },
    {
        "path": Q + "GridMaximalCut.lean",
        "required_concepts": ["vn-entropy", "entanglement", "density-operator",
                              "entanglement-area-law", "logarithm"],
        "missing_concepts": ["maximally-entangled-state"],
        "coverage_rationale": (
            "For a balanced cut (|A| = |A^c|) and q > 0, embedding a maximally entangled "
            "ket through the grid's configuration split gives a normalized vector whose "
            "actual reduced matrix on A is maximally mixed, with entropy exactly |A| "
            "log q, the volume bound. Kinematic only: no locality, Hamiltonian, ground "
            "state or gap property is asserted, and the header states it does not "
            "refute the gapped ground-state area-law target. " + GRID
        ),
    },
    {
        "path": Q + "GridOrthogonalGapFidelity.lean",
        "required_concepts": ["spectral-gap", "eigenvalue-eigenvector",
                              "self-adjoint-operator", "inner-product", "quantum-state"],
        "missing_concepts": ["fidelity"],
        "coverage_rationale": (
            "For a Hermitian grid matrix, a normalized target with a normalized "
            "orthogonal partner of equal energy limits the squared overlap with any "
            "exact normalized eigenvector satisfying the full-system gap inequality: "
            "Delta |<Psi,Omega>|^2 <= 2 ||H|| (1 - |<Psi,Omega>|^2), giving an "
            "infidelity lower bound for Delta > 0 and a squared-distance bound for every "
            "complex multiple of the target. Phase-insensitive. The caller must "
            "construct the partner and prove equal energy; no residual estimate and no "
            "optimal constants."
        ),
    },
    {
        "path": Q + "GridOrthogonalGapStability.lean",
        "required_concepts": ["spectral-gap", "eigenvalue-eigenvector", "inner-product",
                              "normed-space"],
        "missing_concepts": [],
        "coverage_rationale": (
            "Abstract form of the Bell stability bound: a normalized target with an "
            "actual normalized orthogonal partner of the same real energy forces a "
            "vector-distance lower bound (gap over twice the operator norm plus gap) "
            "on any exact normalized eigenvector satisfying the full-system gap "
            "inequality. Does not assert that arbitrary targets have such partners; "
            "ordinary vector distance, not trace distance or entropy continuity; "
            "constants not claimed optimal."
        ),
    },
    {
        "path": Q + "GridParentHamiltonian.lean",
        "required_concepts": ["hamiltonian", "ground-state-vacuum", "spectral-gap",
                              "orthogonal-projection", "self-adjoint-operator"],
        "missing_concepts": ["parent-hamiltonian", "local-hamiltonian"],
        "coverage_rationale": (
            "For every normalized grid vector Omega, the global matrix 1 - |Omega><Omega| "
            "is Hermitian, has Omega as unique zero-energy ground state up to phase, "
            "satisfies the full-system gap inequality with gap one (as an identity), has "
            "operator norm at most one, and its expectation is the squared norm outside "
            "span(Omega). A global matrix on the whole grid space: no onsite or "
            "nearest-neighbour decomposition or support property is asserted. In "
            "dimension one the gap inequality holds without an excited eigenvector."
        ),
    },
    {
        "path": Q + "GridPureRegion.lean",
        "required_concepts": ["density-operator", "quantum-state", "quantum-product-state",
                              "vn-entropy"],
        "missing_concepts": [],
        "coverage_rationale": (
            "If the actual marginal of a normalized grid vector on a region E is pure, "
            "the marginal on any cut A factors as the product of the marginals on A n E "
            "and A \\ E, and S(A) = S(A n E) + S(A \\ E); the product and the entropy "
            "identity are conclusions, built from PureMarginal and an existing "
            "product-entropy theorem. The product factors may be mixed. No Bell-pair "
            "counting formula and no ground-state area law are asserted."
        ),
    },
    {
        "path": Q + "GridVariational.lean",
        "required_concepts": ["eigenvalue-eigenvector", "self-adjoint-operator",
                              "ground-state-vacuum", "positive-semidefinite",
                              "inner-product"],
        "missing_concepts": ["rayleigh-ritz-variational-principle"],
        "coverage_rationale": (
            "For a Hermitian grid matrix with a global quadratic-form lower bound E, any "
            "vector attaining <psi, H psi> = E ||psi||^2 is an eigenvector with "
            "eigenvalue E (no normalization needed; the proof uses positive "
            "semidefiniteness of H - E). Hence a normalized orthogonal vector with the "
            "same energy rules out a unique ground ray, with no gap assumption. Finite "
            "matrices only. The glossary's variational-principle entry concerns action "
            "functionals and is not the Rayleigh-Ritz principle used here."
        ),
    },
    {
        "path": Q + "PageWoottersFiniteHamiltonian.lean",
        "required_concepts": ["page-wootters", "wheeler-dewitt", "schrodinger-equation",
                              "hamiltonian", "unitary-operator", "operator-exponential",
                              "born-rule", "entanglement"],
        "missing_concepts": [],
        "coverage_rationale": (
            "Finite clock-system matrices with the noninteracting constraint "
            "HC Psi + Psi HS^T = 0 (a finite analogue of a zero-energy Hamiltonian "
            "constraint, not the Wheeler-DeWitt equation of geometry). Proved: "
            "exponential intertwining, unitarity of exp(-itH) for Hermitian H, joint "
            "stationarity, conditional system vectors obey their own Schrodinger "
            "equation (HasDerivAt), constant clock-event Born mass, normalization on "
            "positive-mass events, Cauchy-Schwarz probability bounds, and explicit "
            "3 x 2 examples with entanglement, changing readout probabilities, a null "
            "event and a product state that only acquires a global phase; dropping "
            "the constraint gives a countercontrol. hbar = 1; no positivity of either "
            "Hamiltonian. Clock kets need not be orthogonal or a complete time POVM; no "
            "ideal continuous clock, cosmological constraint or infinite-dimensional "
            "result. A zero constraint on one state does not make the total Hamiltonian "
            "zero."
        ),
    },
    {
        "path": Q + "PureMarginal.lean",
        "required_concepts": ["density-operator", "quantum-state", "quantum-product-state",
                              "entanglement", "hilbert-tensor-product"],
        "missing_concepts": [],
        "coverage_rationale": (
            "Finite density-matrix identities on Lean-QuantumInfo states. If a partial "
            "trace of a pure bipartite state is pure, the global density matrix is the "
            "product of the two marginals (an equality of density matrices, so no "
            "global phase of the ket is chosen). Regrouping a product on (a x b) x "
            "(c x d) as (a x c) x (b x d) and tracing out either side gives the product "
            "of the partial traces, for arbitrary mixed factors. No grid coordinates "
            "and no multi-pair cut entropy formula."
        ),
    },
    {
        "path": Q + "QuantumInfoBridge.lean",
        "required_concepts": ["density-operator", "density-matrix", "vn-entropy",
                              "positive-semidefinite", "trace", "orthonormal-basis",
                              "equiv-iso", "quantum-state", "entanglement",
                              "quantum-product-state"],
        "missing_concepts": [],
        "coverage_rationale": (
            "Finite-dimensional interface bridge. For a finite-dimensional complex "
            "Hilbert space with a chosen orthonormal basis, the project's "
            "DensityOperator and Lean-QuantumInfo's MState are equivalent (a "
            "basis-dependent Equiv) preserving Hermiticity, positive semidefiniteness, "
            "unit trace, purity (as idempotence) and von Neumann entropy; pure iff "
            "entropy zero. The actual reduced matrix of a normalized grid vector is "
            "packaged as a DensityOperator with complex trace one, nonnegative entropy "
            "and pure-iff-zero-entropy. Computational-basis product states have pure "
            "regional marginals and the 2 x 2 Bell grid state has a non-pure site "
            "marginal. Per the integration scope note, 'productGround' states involve "
            "no Hamiltonian or vacuum. No infinite-dimensional statement."
        ),
    },
]

MISSING = [
    {"id": "conditional-entropy", "title": "Quantum conditional entropy S(A|B) = S(AB) - S(B)",
     "kind": "new-entry",
     "note": "Can be negative for entangled states; the grid modules bound the actual difference without defining it separately."},
    {"id": "conditional-mutual-information", "title": "Conditional mutual information I(A:C|B)",
     "kind": "new-entry",
     "note": "strong-subadditivity mentions I(A;C|B) >= 0 only in passing; the four-entropy expression for overlapping regions is not nonnegative, which a reader needs separated from SSA."},
    {"id": "entropy-region-inequalities", "title": "Subadditivity, submodularity and posimodularity of regional entropy",
     "kind": "extend-existing:strong-subadditivity",
     "note": "Could be an added paragraph on strong-subadditivity rather than a new entry: region-function forms S(A u B) + S(A n B) <= S(A) + S(B) and S(A \\ B) + S(B \\ A) <= S(A) + S(B) for a pure global state."},
    {"id": "maximally-entangled-state", "title": "Maximally entangled state / maximally mixed marginal",
     "kind": "new-entry", "note": "Volume-law saturation S(A) = |A| log q."},
    {"id": "bell-state", "title": "Bell state (Bell pair)",
     "kind": "new-entry",
     "note": "Distinct from bell-theorem and chsh, which concern correlation inequalities, not the two-qubit state itself."},
    {"id": "local-hamiltonian", "title": "Geometrically local Hamiltonian (onsite and nearest-neighbour terms)",
     "kind": "new-entry",
     "note": "Support of an operator on a region and the matrix-entry consequence; the area-law target also presupposes it."},
    {"id": "local-operator", "title": "Local operator (operator supported on a region)",
     "kind": "extend-existing-or-merge:local-hamiltonian",
     "note": "Could be one entry with local-hamiltonian."},
    {"id": "parent-hamiltonian", "title": "Parent Hamiltonian",
     "kind": "new-entry",
     "note": "Global 1 - |Omega><Omega| always exists; the question the modules ask is whether a local, gapped one exists."},
    {"id": "fidelity", "title": "Fidelity / state overlap (infidelity)",
     "kind": "new-entry",
     "note": "Phase-insensitive squared overlap |<Psi, Omega>|^2."},
    {"id": "rayleigh-ritz-variational-principle", "title": "Rayleigh quotient / Rayleigh-Ritz variational principle",
     "kind": "new-entry",
     "note": "Distinct from the existing variational-principle entry (action functionals)."},
    {"id": "entropy-continuity-bound", "title": "Continuity of von Neumann entropy (Fannes-Audenaert)",
     "kind": "new-entry",
     "note": "GridEntropyContinuity proves only qualitative continuity; an entry should say what an explicit modulus would add."},
    {"id": "quantum-logic-gate", "title": "Quantum logic gate (Hadamard, CNOT)",
     "kind": "new-entry",
     "note": "circuit-boundary-budget names nearest-neighbour unitary gates but defines no gate set."},
    {"id": "zeta-function-regularization", "title": "Zeta-function regularization",
     "kind": "new-entry",
     "note": "The entry must say that assigning zeta(-3) to sum n^3 is a regularization rule; CasimirModeSum uses it as a definition, not a derived identity."},
    {"id": "zero-point-energy", "title": "Zero-point (vacuum) energy of field modes",
     "kind": "new-entry", "note": "hbar omega/2 per mode; differences of regularized sums give the Casimir energy."},
    {"id": "schwarzschild-metric", "title": "Schwarzschild metric (lapse f = 1 - 2M/r, geometric units G = c = 1)",
     "kind": "new-entry",
     "note": "Also needed by the pending SchwarzschildPPN.lean (schwarzschild-isotropic-ppn); geometric units are not covered by planck-units, which sets hbar = c = 1."},
    {"id": "photon-sphere", "title": "Photon sphere (null effective potential, unstable circular light orbit)",
     "kind": "new-entry", "note": "r = 3M for Schwarzschild."},
    {"id": "black-hole-shadow", "title": "Black-hole shadow and critical impact parameter",
     "kind": "new-entry",
     "note": "black-hole-horizon already warns that a shadow is not the horizon; a dedicated entry would carry b_crit = sqrt(27) M and the small-angle diameter 2 b_crit / D."},
]

GRAVITY_DOMAIN = {
    "PhysProof/Physics/Gravity": {
        "terms": ["general-relativity", "black-hole-horizon"],
        "scope": (
            "One module, PhotonSphere.lean, not a theory of gravity. It does calculus on "
            "the Schwarzschild null effective potential V(r) = (1 - 2M/r)/r^2 in geometric "
            "units: the photon-sphere radius r = 3M, peak 1/(27 M^2), critical impact "
            "parameter sqrt(27) M and a definitional small-angle shadow diameter. The "
            "Schwarzschild metric and the geodesic reduction are cited, not derived from "
            "Einstein's equations; no Kerr, lensing, dynamics or horizon causal "
            "structure. Further modules in this directory, such as SchwarzschildPPN.lean "
            "from the schwarzschild-isotropic-ppn task, need their own module records "
            "and a revised scope when they land."
        ),
    }
}

QUANTUM_ADDENDUM = {
    "PhysProof/Physics/Quantum": {
        "status": "proposal for the integrator; the existing record already passes, and this text is optional",
        "proposed_additional_terms": ["vn-entropy", "density-operator", "strong-subadditivity",
                                      "mutual-information", "spectral-gap", "ground-state-vacuum",
                                      "hamiltonian", "casimir-effect", "page-wootters"],
        "proposed_scope_append": (
            "Session 1061 review (META/glossary-module-review-2026-11-15/quantum-gravity.json) "
            "inventories 24 further modules: on the finite open L x L qudit grid, identities "
            "and inequalities for the entropy of actual reduced states (subadditivity, "
            "submodularity from Lean-QuantumInfo strong subadditivity, conditional-entropy and "
            "region-change bounds, qualitative continuity, volume-saturating states); finite "
            "gap and locality obstructions for one explicit 2 x 2 opposite-corner Bell state; a "
            "global parent Hamiltonian 1 - |Omega><Omega| for every normalized vector, for "
            "which neither a locality decomposition nor a nonlocality theorem is asserted (its "
            "failure to be a sum of onsite and nearest-neighbour terms is proved only for the "
            "2 x 2 opposite-corner Bell parent, in GridLocalityWitness; a global matrix is not "
            "thereby nonlocal, since for L = 1 the grid is a single site); an ideal "
            "parallel-plate Casimir formula whose zeta-regularization step is a definition; and "
            "finite-matrix Page-Wootters conditional dynamics. No area law, asymptotic family or "
            "infinite-volume statement, no continuum field-theory derivation (the Casimir energy "
            "is defined, not derived from the mode sum) and no explicit entropy-continuity "
            "modulus is claimed."
        ),
    }
}


def main() -> int:
    entries = json.loads(show("dashboard/src/data/glossary-entries.json"))
    ids = {e["id"] for e in entries}
    cov = json.loads(COV.read_text())
    expected = sorted(e["detail"] for e in cov["shard_findings"]
                      if e["code"] == "new-module-review"
                      and (e["detail"].startswith(Q) or e["detail"].startswith(G)))
    expected_domains = sorted(e["detail"] for e in cov["shard_findings"]
                              if e["code"] == "unmapped-domain"
                              and e["detail"].startswith("PhysProof/Physics/Gravity"))
    got = sorted(m["path"] for m in MODULES)
    problems = []
    if got != expected:
        problems.append(f"module set mismatch: extra={sorted(set(got)-set(expected))} missing={sorted(set(expected)-set(got))}")
    if sorted(GRAVITY_DOMAIN) != expected_domains:
        problems.append(f"domain mismatch {sorted(GRAVITY_DOMAIN)} vs {expected_domains}")
    missing_ids = {m["id"] for m in MISSING}
    for m in MODULES:
        for t in m["required_concepts"]:
            if t not in ids:
                problems.append(f"{m['path']}: unknown concept {t}")
        if len(set(m["required_concepts"])) != len(m["required_concepts"]):
            problems.append(f"{m['path']}: duplicate concept")
        for t in m["missing_concepts"]:
            if t in ids:
                problems.append(f"{m['path']}: 'missing' concept {t} already exists")
            if t not in missing_ids:
                problems.append(f"{m['path']}: missing concept {t} not in top-level list")
    for rec in list(GRAVITY_DOMAIN.values()):
        for t in rec["terms"]:
            if t not in ids:
                problems.append(f"domain: unknown concept {t}")
    for t in QUANTUM_ADDENDUM["PhysProof/Physics/Quantum"]["proposed_additional_terms"]:
        if t not in ids:
            problems.append(f"addendum: unknown concept {t}")
    for mc in MISSING:
        if mc["id"] in ids:
            problems.append(f"missing concept {mc['id']} already exists")
    if problems:
        print("\n".join(problems), file=sys.stderr)
        return 1

    new_modules = []
    for m in sorted(MODULES, key=lambda x: x["path"]):
        raw = show(m["path"])
        new_modules.append({
            "path": m["path"],
            "sha256": hashlib.sha256(raw).hexdigest(),
            "lines": raw.count(b"\n"),
            "required_concepts": m["required_concepts"],
            "coverage_rationale": m["coverage_rationale"],
            "missing_concepts": m["missing_concepts"],
        })
    needed_by = {mc["id"]: [] for mc in MISSING}
    for m in new_modules:
        for t in m["missing_concepts"]:
            needed_by[t].append(m["path"])
    missing = [dict(mc, needed_by=needed_by[mc["id"]]) for mc in MISSING]
    usage = Counter(t for m in new_modules for t in m["required_concepts"])
    summary = {
        "modules_reviewed": len(new_modules),
        "quantum_modules": sum(m["path"].startswith(Q) for m in new_modules),
        "gravity_modules": sum(m["path"].startswith(G) for m in new_modules),
        "source_domain_records": len(GRAVITY_DOMAIN),
        "document_records": 0,
        "hard_findings_resolved_if_integrated": len(new_modules) + len(GRAVITY_DOMAIN),
        "distinct_required_concepts": len(usage),
        "required_concept_usage": dict(sorted(usage.items(), key=lambda kv: (-kv[1], kv[0]))),
        "modules_with_missing_concepts": sum(bool(m["missing_concepts"]) for m in new_modules),
        "modules_fully_covered_by_existing_entries": sum(not m["missing_concepts"] for m in new_modules),
        "missing_concepts": len(missing),
        "missing_concepts_new_entry": sum(mc["kind"] == "new-entry" for mc in missing),
        "header_overstatements_noted": [G + "PhotonSphere.lean", Q + "CasimirModeSum.lean"],
    }
    doc = {
        "schema_version": 1,
        "recorded_at": datetime.now(timezone.utc).isoformat(),
        "session_id": "1061",
        "investigation_id": "claude-glossary-review-quantum-gravity-2026-11-15",
        "author": "Claude Code worker (Opus 5.5)",
        "base_revision": BASE,
        "scope": (
            "Coverage review of the module headers, docstrings and principal statements of "
            "the 24 Physics/Quantum modules and the single Physics/Gravity module that the "
            "coverage checker reported as new-module-review at the base revision, plus the "
            "unmapped PhysProof/Physics/Gravity domain. This records vocabulary "
            "requirements, not independent scientific verification, kernel replay, a fresh "
            "build or an axiom census. Hashes are of the files at base_revision. Concept ids "
            "are limited to entries present at base_revision; concepts with no fitting "
            "entry are listed as missing instead of being mapped to a near neighbour."
        ),
        "baseline": {
            "entries": len(ids),
            "checker_hard_findings_total": cov["hard_findings"],
            "checker_hard_findings_measured_in": cov["hard_findings_measured_in"],
            "checker_structural_errors_total": cov["structural_error_total"],
            "checker_coverage_errors_total": cov["coverage_error_total"],
            "checker_new_module_findings_total": cov["coverage_error_codes"]["new-module-review"],
            "sparse_worktree_artefact": cov["sparse_worktree_artefact"],
            "checker_findings_in_this_shard": len(expected) + len(expected_domains),
            "glossary_inputs_sha256": cov["input_sha256"],
        },
        "summary": summary,
        "new_modules": new_modules,
        "source_domains": GRAVITY_DOMAIN,
        "documents": {},
        "domain_scope_addenda": QUANTUM_ADDENDUM,
        "missing_concepts": missing,
        "followups": [
            "PhysProof/Physics/Gravity/SchwarzschildPPN.lean (task schwarzschild-isotropic-ppn) is not on base_revision; when integrated it needs its own module record and the Gravity domain scope must be revised.",
            "PhotonSphere.lean and CasimirModeSum.lean @dashboard 'desc' fields say 'first-principles derivation'; the rationales above record what is actually established. Changing those headers is outside this data-only task.",
        ],
        "integration_note": (
            "To clear this shard's findings the integrator appends the 25 paths to "
            "module_inventory and adds the source_domains record to "
            "dashboard/src/data/glossary-coverage.json. The domain_scope_addenda entry is "
            "optional. No dashboard data, docs or scripts were edited by this task."
        ),
    }
    if "--write" in sys.argv[1:]:
        OUT.parent.mkdir(parents=True, exist_ok=True)
        OUT.write_text(json.dumps(doc, indent=2, ensure_ascii=False) + "\n")
        print(json.dumps(summary, indent=1))
        return 0
    # Default: rebuild in memory and compare with the committed shard,
    # ignoring only the generation timestamp.
    committed = json.loads(OUT.read_text())
    committed.pop("recorded_at", None)
    doc.pop("recorded_at", None)
    same = committed == doc
    print("shard matches rebuild from base:", same)
    return 0 if same else 1


if __name__ == "__main__":
    sys.exit(main())
