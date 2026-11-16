#!/usr/bin/env python3
"""Build META/glossary-module-review-2026-11-15/foundations.json.

Reviewed vocabulary for the 46 Foundations modules (Pregeometry, QuantumDarwinism,
ItFromBit, Metatheory) that `scripts/check-glossary-coverage.py` reported as
`new-module-review` hard findings at base b5e30e24c. Hashes and line counts are
computed from the base commit with `git show`, never from a working tree.

Every `required_concepts` id must already exist in
dashboard/src/data/glossary-entries.json at the base commit; concepts the
glossary lacks are listed in `missing_concepts` instead of being stretched onto a
nearby id. The rationales were written from each module's header and main
statements; `validate_foundations.py` checks the mechanical parts.

Usage (from the worktree root):
    python3 META/claude-glossary-review-foundations-2026-11-15/build_foundations.py
"""
from __future__ import annotations

import datetime as _dt
import hashlib
import json
import subprocess
from pathlib import Path

BASE = "b5e30e24cb742c50eb70d94afa2e16f18c66271c"
TASK = "claude-glossary-review-foundations-2026-11-15"
OUT = Path("META/glossary-module-review-2026-11-15/foundations.json")
ENTRY_PATH = "dashboard/src/data/glossary-entries.json"
MAP_PATH = "dashboard/src/data/glossary-coverage.json"


def show(path: str) -> bytes:
    return subprocess.run(["git", "show", f"{BASE}:{path}"], capture_output=True, check=True).stdout


P = "PhysProof/Foundations/Pregeometry/"
Q = "PhysProof/Foundations/QuantumDarwinism/"
I = "PhysProof/Foundations/ItFromBit/"
M = "PhysProof/Foundations/Metatheory/"

# (path, required_concepts, coverage_rationale, missing_concepts referenced by slug)
MODULES: list[tuple[str, list[str], str, list[str]]] = [
    # ---------------- ItFromBit ----------------
    (I + "CompilerIOFree.lean",
     ["brainfuck", "register-machine-model", "fuel-bounded-execution", "turing-machine", "self-verification-chain"],
     "Structural induction shows the in-tree register-machine-to-Brainfuck compiler emits no input or output "
     "instruction at any loop depth, so every fuel-bounded run of a compiled machine, on every input, returns "
     "none or empty output (fuel exhaustion is not a divergence proof). A two-instruction I/O shim breaks the "
     "property and, with an input allowed to depend on the verdict, echoes any byte, so this certifies one "
     "candidate route for self_verification_chain rather than refuting a target; no BF-with-I/O simulation theorem "
     "exists in tree, and the existing simulation is halting-only, input-free, at most 256 instructions and small "
     "register values.",
     []),
    (I + "PinnedComputation.lean",
     ["brainfuck", "bf-gap-detector", "it-from-bit", "fuel-bounded-execution", "self-verification-chain",
      "diagonalisation-self-reference"],
     "Defines PinnedOn: one BF program, run on an input fixed by an encoder that does not mention the verdict, "
     "halts with exactly the verdict byte. Countability of BF programs, run determinism and Cantor's diagonal "
     "prove that on any domain into which the naturals inject some verdict is not pinned; the witness is "
     "non-constructive and says nothing about what BF computes. The positive control only repackages the existing "
     "gap-detector correctness theorem (the it_from_bit detector) under encodeUnary, a verdict-dependent encoder "
     "reopens the echo route, and nothing restates or advances self_verification_chain.",
     ["pinned-computation"]),
    # ---------------- Metatheory ----------------
    (M + "Lean4LeanContextErasureBoundary.lean",
     ["lean4lean", "lean4lean-typechecker", "let-have-term", "injective-surjective", "equiv-iso"],
     "Proves on concrete closed syntax that the existing adapter toVExprCtx, which keeps only declaration types, "
     "erases let values and the lambda/let distinction: it is surjective but not injective and has no left "
     "inverse, while an explicit equivalence VCtx = List (VExpr x Option VExpr) retains them losslessly and "
     "projects onto the old erasure. These are statements about local data types only; no typing judgment, "
     "well-formed environment, upstream Lean4Lean agreement or soundness theorem is assumed or discharged, and "
     "noninjectivity does not exclude a semantics-preserving adapter that carries extra data.",
     ["typing-context"]),
    # ---------------- Pregeometry: Poisson sampling ----------------
    (P + "PoissonCount.lean",
     ["sprinkling", "probability-expectation", "measure-theory", "tsum-summable"],
     "Takes the regional count law to be Mathlib's Poisson measure on the naturals with intensity density x volume "
     "(nonnegative density, finite nonnegative volume) and proves integrability, mean and variance equal to that "
     "intensity from the mass recurrence, additivity of the mean in volume, positive probability of every count "
     "at positive intensity (so the law is not a Dirac witness) and the empty count at zero volume. It supplies "
     "no positions, random measure, independent increments or Lorentz invariance, and does not discharge the "
     "opaque SprinklingExpectedCountHolds.",
     ["poisson-distribution", "variance-chebyshev"]),
    (P + "PoissonSpatial.lean",
     ["sprinkling", "probability-expectation", "measure-theory"],
     "Samples a Poisson number N and, independently, an iid sequence of positions from a probability placement "
     "law, keeps the first N, and proves each measurable region's count is integrable with expectation "
     "r mu(A), or density x volume(A) after normalizing a nonzero finite volume. Counts keep multiplicity (an "
     "ordered finite sample, not yet distinct points); the full regional Poisson law, independence of "
     "disjoint-region counts, an infinite-spacetime process and Lorentz covariance are not proved here, and the "
     "opaque sprinkling statements are unchanged.",
     ["poisson-point-process", "statistical-independence"]),
    (P + "PoissonSpatialLaw.lean",
     ["sprinkling", "characteristic-function", "probability-expectation", "measure-theory"],
     "Proves that the count in any measurable region under the finite spatial sample has exactly the Poisson law "
     "with intensity r mu(A) (Poisson thinning), as an equality of pushforward measures obtained from "
     "characteristic functions with explicit integrability and Mathlib's uniqueness theorem; a fair Boolean "
     "placement is a concrete control. Multiplicities are kept; distinct positions, independence of disjoint "
     "regions, infinite-volume consistency and Lorentz covariance are not established.",
     ["poisson-distribution", "poisson-point-process"]),
    (P + "PoissonSpatialIndependence.lean",
     ["sprinkling", "characteristic-function", "probability-expectation"],
     "Proves counts in two disjoint measurable regions are independent under the actual spatial law: their joint "
     "characteristic function factors only after averaging over the shared Poisson sample size, since coordinate "
     "placement independence alone would not suffice when both counts share the random cutoff. Repeated "
     "placements keep multiplicity; noncollision, infinite-volume consistency and Lorentz covariance are not "
     "addressed and no opaque sprinkling statement changes.",
     ["statistical-independence", "poisson-point-process"]),
    (P + "PoissonSpatialFiniteIndependence.lean",
     ["sprinkling", "characteristic-function", "probability-expectation"],
     "Extends independence to every finite family of pairwise-disjoint measurable regions as mutual, not merely "
     "pairwise, independence via a joint vector characteristic function averaged over the Poisson size, giving "
     "the full finite joint law as a product of Poisson laws; uniform placement on three sites at intensity three "
     "is a concrete product example. Multiplicities are retained; noncollision, counting-measure bundling, "
     "infinite spacetime and Lorentz covariance remain separate obligations.",
     ["statistical-independence", "poisson-point-process"]),
    (P + "PoissonSpatialCountingMeasure.lean",
     ["sprinkling", "measure-theory", "probability-expectation"],
     "Turns each sample into the finite sum of Dirac measures at its retained positions, proves the measure-valued "
     "sample is measurable for the Giry evaluation sigma-algebra on finite measures, and transfers the Poisson "
     "marginal laws and finite-family independence to the pushforward law. Multiplicity is kept and no "
     "atomlessness is assumed; there is no infinite-spacetime process, Lorentz covariance, or bridge from the "
     "legacy manifold's bare real-valued volume set function to a measure.",
     ["poisson-point-process"]),
    (P + "PoissonSpatialLaplace.lean",
     ["sprinkling", "measure-theory", "bochner-integral", "probability-expectation"],
     "Proves the constructed random counting measure has the Poisson Laplace functional "
     "E[exp(-integral f dN)] = exp(r(integral of e^-f dmu - 1)) for every measurable nonnegative mark f, after "
     "showing samplewise integrability so that the totalized Bochner fallback (value zero for nonintegrable f on "
     "arbitrary finite measures) is never used by the law. It is a transform formula for an already constructed "
     "law, not a uniqueness theorem, restriction consistency or infinite-volume construction; no topology, "
     "atomlessness or Lorentz covariance is assumed.",
     ["poisson-point-process"]),
    (P + "PoissonSpatialNoncollision.lean",
     ["sprinkling", "measure-theory", "injective-surjective"],
     "Under explicit hypotheses (measurable diagonal and an atomless placement law) the iid position sequence is "
     "almost surely injective, so every random cutoff has distinct positions and the Dirac-sum measure is almost "
     "surely simple; the unit interval gives an atomless example with positive probability of exactly two "
     "distinct points. The sample space and multiplicity-retaining measure are unchanged; infinite-spacetime "
     "consistency, Lorentz covariance and the geometric-volume interface remain open.",
     ["poisson-point-process"]),
    (P + "PoissonSpatialRestriction.lean",
     ["sprinkling", "measure-theory", "probability-expectation"],
     "Proves finite-region consistency: restricting the random finite measure to a positive-mass measurable "
     "region has the law of the same construction at the regional intensity with conditioned placement, and a "
     "null region gives the Dirac law at the zero measure, using uniqueness of finite-dimensional distributions on "
     "the Giry evaluation sigma-algebra and reduction of overlapping test regions to disjoint ones. This is "
     "finite-region consistency only; the infinite-volume construction and covariance remain separate.",
     ["poisson-point-process"]),
    (P + "SprinklingExpectedCountBoundary.lean",
     ["sprinkling", "causal-set", "measure-theory", "probability-expectation"],
     "Shows the legacy LorentzianManifold volume field, which may be normalized and monotone without being "
     "additive, cannot support positive-density regional expected counts under any probability law on subsets "
     "of a finite carrier: expected counts are additive over disjoint regions, so a two-event monotone "
     "non-additive record admits no such law at positive density, with zero density and a fair singleton law as "
     "controls. It is an interface countermodel, not a smooth Lorentzian manifold and not a refutation of the "
     "opaque expected-count proposition.",
     []),
    # ---------------- Pregeometry: Myrheim-Meyer ----------------
    (P + "MyrheimMeyerTwoDimensional.lean",
     ["myrheim-meyer-dimension", "causal-structure", "causal-interval", "probability-expectation", "measure-theory"],
     "Fixes the sampling law explicitly as independent uniform null coordinates on the unit 1+1-dimensional "
     "Minkowski causal diamond (no uniform law on unbounded Minkowski space) and proves two independent points are "
     "comparable with probability one half, the expected related-pair count n(n-1)/4, mean ordering fraction "
     "exactly one half for n >= 2 and almost-sure distinctness. The n-squared normalization keeps its "
     "finite-sample bias, a realized two-point fraction is never one half, nothing is claimed above two "
     "dimensions, and the original opaque Myrheim-Meyer interface is untouched.",
     []),
    (P + "MyrheimMeyerDiamondTransport.lean",
     ["myrheim-meyer-dimension", "causal-structure", "causal-interval", "probability-expectation", "measure-theory"],
     "Positive affine maps of the two null coordinates carry the unit diamond onto the causal interval between "
     "any chronologically separated endpoints; the transported law is proved to be normalized ambient Lebesgue "
     "volume on that region, and causal relations and finite-sample pair counts are carried through the actual "
     "maps rather than assumed invariant, giving mean ordering fraction one half for n >= 2 in every "
     "nondegenerate 1+1 diamond. Scope is flat two-dimensional diamonds with a fixed sample size.",
     []),
    (P + "MyrheimMeyerPoisson.lean",
     ["myrheim-meyer-dimension", "sprinkling", "causal-interval", "probability-expectation"],
     "Couples a genuinely Poisson sample size with iid normalized-volume positions in any 2D diamond (reusing the "
     "finite spatial construction) and proves expected pair count r^2/4, an unconditional mean ordering fraction "
     "strictly below one half because empty and singleton samples contribute zero, mean one half conditional on "
     "at least two points at positive intensity, and almost-sure distinct positions inside the region. It is a "
     "finite-volume 1+1-dimensional sprinkling; the random ordering fraction is not assumed to equal one half, "
     "and the opaque sprinkling and dimension axioms remain.",
     ["poisson-point-process"]),
    (P + "MyrheimMeyerConcentration.lean",
     ["myrheim-meyer-dimension", "correlation", "probability-expectation", "filter-tendsto"],
     "Bounds the variance of the fixed-size ordering fraction by proving scores of disjoint index pairs are "
     "independent and bounding the covariance of overlapping pairs explicitly, which gives a Chebyshev deviation "
     "bound and convergence in probability of the prefix fraction to one half under the actual iid diamond law. "
     "Overlapping pairs are not assumed independent; this is a weak-law statement for 1+1-dimensional diamonds "
     "and leaves the original opaque estimator interface unchanged.",
     ["variance-chebyshev", "convergence-of-random-variables", "statistical-independence"]),
    (P + "MyrheimMeyerStrongLaw.lean",
     ["myrheim-meyer-dimension", "probability-expectation", "filter-tendsto"],
     "Uses summable deviation probabilities along the quartic prefixes n = (k+2)^4, Borel-Cantelli, and "
     "monotonicity of the raw pair count to prove the ordering fraction tends to one half, and the count over "
     "n^2 to one quarter, almost surely for the actual infinite iid placement law in every 2D diamond, with no "
     "independence between overlapping prefixes assumed. A constant stream is an allowed but null exceptional "
     "sample; scope stays at dimension two with fixed-diamond iid sampling.",
     ["convergence-of-random-variables"]),
    (P + "MyrheimMeyerPoissonConsistency.lean",
     ["myrheim-meyer-dimension", "sprinkling", "probability-expectation", "filter-tendsto"],
     "As Poisson intensity grows, the deviation probability of the random-size ordering fraction tends to zero and "
     "its mean tends to one half, combining finite Poisson lower-tail bounds for small samples with the "
     "fixed-size Chebyshev bound. It is a limit along varying laws (convergence in probability) with no assumed "
     "almost-sure coupling across intensities, in the 1+1-dimensional diamond only.",
     ["convergence-of-random-variables", "poisson-distribution"]),
    (P + "MyrheimMeyerGammaRatio.lean",
     ["myrheim-meyer-dimension", "filter-tendsto", "logarithm"],
     "Studies the explicit ratio Gamma(d+1)Gamma(d/2)/(4 Gamma(3d/2)) on d >= 2 through log-convexity of Gamma "
     "(Bohr-Mollerup): it is strictly decreasing, equals 1/4 at d = 2 and 1/20 at d = 4, maps [2, infinity) onto "
     "(0, 1/4] so each ratio there has a unique dimension, and tends to zero. The analytic formula alone "
     "establishes no higher-dimensional sprinkling statistics; only its d = 2 value is tied to the proved "
     "count strong law.",
     ["gamma-function"]),
    (P + "MyrheimMeyerDimensionConsistency.lean",
     ["myrheim-meyer-dimension", "filter-tendsto", "probability-expectation"],
     "Defines an actual inverse estimator that returns none for nonpositive observed pair-count ratios and "
     "otherwise clips at the analytic cap 1/4 before inverting the Gamma ratio, then proves an estimate exists "
     "eventually and converges almost surely to dimension two for actual samples from every 2D diamond. Ratios at "
     "or above 1/4 return 2, so the estimator cannot report dimensions below two; consistency is proved only at "
     "the two-dimensional endpoint, and the opaque MyrheimMeyerDimensionHolds is untouched.",
     ["convergence-of-random-variables", "gamma-function"]),
    # ---------------- Pregeometry: finite qutrit codes ----------------
    (P + "FourQutritPerfectTensor.lean",
     ["tensor-network", "vn-entropy", "density-operator", "entanglement", "unitary-operator"],
     "Constructs the normalized four-qutrit state with amplitude 1/3 on the nine words (i, j, i+j, i+2j) over "
     "ZMod 3 and proves the two-site marginals under all three balanced cuts are maximally mixed, single-site "
     "marginals are uniform, the global state is pure with zero entropy, and the scaled flattenings are unitary, "
     "that is, an actual perfect tensor; a product state is the negative control. No network contraction, HaPPY "
     "tiling or discharge of the opaque IsPerfectHaPPY premise is asserted.",
     ["perfect-tensor", "qutrit"]),
    (P + "ThreeQutritErasureCode.lean",
     ["tensor-network", "density-operator", "vn-entropy", "entanglement"],
     "Scaling the perfect tensor's one-to-three flattening by sqrt 3 gives an isometric encoder "
     "|a> -> 3^(-1/2) sum_b |b, a+b, a+2b>; explicit reversible decoders show any two shares recover the full "
     "logical density matrix and its entanglement with an arbitrary finite reference, each single share is "
     "maximally mixed for every input, and no universal decoder works from one share. It is one finite "
     "one-erasure (quantum secret-sharing) instance, offered as a building block for tensor-network "
     "reconstruction, with no claim about arbitrary networks or the opaque HaPPY specification.",
     ["quantum-error-correcting-code", "isometry-dilation", "qutrit", "perfect-tensor"]),
    (P + "ThreeQutritOperatorReconstruction.lean",
     ["tensor-network", "kronecker-product", "observable-selfadjoint"],
     "Builds, through the actual encoder and its reversible decoders, physical operators on each of the three "
     "boundary pairs that reproduce any logical qutrit operator on the code (an equality of matrices through the "
     "encoder) and preserve products, adjoints and identity; single-site operators compress only to scalars, the "
     "logical algebra is noncommutative, and the three representatives of one observable are distinct matrices "
     "that agree on the code. This is the finite three-qutrit example of Harlow (arXiv:1607.03901v2) and the "
     "operator pushing of Pastawski et al. (arXiv:1503.06237v2), with no reconstruction premise assumed and no "
     "general network or continuum duality claimed.",
     ["operator-reconstruction", "quantum-error-correcting-code", "qutrit"]),
    (P + "ThreeQutritBulkEntropy.lean",
     ["holographic-entropy", "vn-entropy", "density-operator", "tensor-network"],
     "For the same encoder on a three-leg star graph, the actual partial-trace entropy of each of the eight "
     "boundary regions equals the smaller of two independently computed costs: crossing edges times log 3, plus "
     "the logical state's entropy when the bulk vertex is enclosed. Pure and mixed logical inputs therefore give "
     "different two-share entropies, and the two pair placements tie at the maximally mixed input. This is a "
     "finite-code instance of the bulk-entropy term of Harlow section 3.2 with subsystem von Neumann entropies; it "
     "asserts no continuum gravity, general Ryu-Takayanagi formula, operator-algebra center theorem or opaque HaPPY "
     "specification.",
     ["quantum-error-correcting-code", "minimum-cut", "qutrit"]),
    (P + "TwoPerfectTensorContraction.lean",
     ["tensor-network", "holographic-entropy", "vn-entropy", "density-operator"],
     "Contracts two copies of the four-qutrit perfect tensor along one qutrit bond, rescales the raw bond sum "
     "(norm squared 1/3) by sqrt 3 into a normalized six-qutrit boundary state, and shows, with entropies from "
     "actual partial traces and cuts from an independent eight-vertex graph, that the two specified boundary "
     "regions have entropy equal to min-cut x log 3 (cuts 1 and 3); a product boundary state on the same sites "
     "breaks the equality. Only these two regions are compared; no arbitrary-network discrete Ryu-Takayanagi "
     "statement is claimed.",
     ["perfect-tensor", "minimum-cut", "qutrit"]),
    # ---------------- QuantumDarwinism: finite quantum records ----------------
    (Q + "FiniteQuantumRecordDiscrimination.lean",
     ["observable-measurement", "born-rule", "density-operator", "qubit", "quantum-darwinism"],
     "Formalizes the known Holevo-Helstrom theorem for two finite density matrices with equal priors: every "
     "two-outcome POVM succeeds with Born probability at most one half plus half the trace distance, the "
     "projective Helstrom measurement on the positive part of rho - sigma attains it, and perfect readout is "
     "characterized by trace distance one; noncommuting mixed qubit states and identical states are controls. "
     "Finite-dimensional, equal-prior, two-hypothesis only; the opaque Quantum Darwinism axiom and its entropy "
     "fields are unchanged.",
     ["povm", "trace-distance-helstrom"]),
    (Q + "FiniteQuantumPerfectRecords.lean",
     ["observable-measurement", "born-rule", "density-operator", "orthogonal-projection", "quantum-darwinism"],
     "For finitely many labeled density matrices, proves a normalized POVM reads every active label with Born "
     "probability one exactly when the states' supports (ranges) are pairwise orthogonal, equivalently trace "
     "distance one for pairs, with the readout built from support projections and zero-weight labels carrying no "
     "requirement. This earns operational distinguishability of records in finite dimension without changing the "
     "opaque strong-Darwinism axiom.",
     ["povm", "trace-distance-helstrom"]),
    (Q + "FiniteQuantumRecordNondisturbance.lean",
     ["cptp-map", "observable-measurement", "orthogonal-projection", "density-operator", "quantum-darwinism"],
     "From the support projections of orthogonal records plus a complementary default outcome, builds actual "
     "completely positive Lueders branch maps and their CPTP channel and proves the correct branch returns the "
     "input density matrix unchanged while wrong-label branches vanish, so reading orthogonal records does not "
     "disturb them. No branch-normalization assumption is introduced; readout alone does not give conditional "
     "independence or SBS, and overlapping active supports are a negative control.",
     ["povm"]),
    (Q + "FiniteQuantumProjectiveDiscord.lean",
     ["quantum-discord", "mutual-information", "unitary-operator", "observable-measurement", "vn-entropy"],
     "Defines measured information for complete rank-one projective measurements on the first factor, "
     "parametrized by unitary bases, proves by compactness of the unitary group that the classical-correlation "
     "supremum is attained, and sets projective discord as quantum mutual information minus that optimum; "
     "product and classical-quantum states have zero discord and a Bell state is a control. The optimization is "
     "one-sided and over projective bases only (not arbitrary POVMs), no converse classicality classification or "
     "common-pointer claim is made, and this is distinct from the older quantumDiscord proxy.",
     ["povm"]),
    (Q + "FiniteQuantumHolevoSaturation.lean",
     ["mutual-information", "vn-entropy", "shannon-entropy", "spectrum-broadcast-structure", "density-operator",
      "quantum-darwinism"],
     "For a finite classical-quantum ensemble, proves the cq mutual information equals the Holevo quantity and is "
     "at most the pointer Shannon entropy, with equality exactly when some POVM reads every active record "
     "perfectly (orthogonal supports), and that three-fragment fixed-pointer SBS is equivalent to that "
     "saturation in every fragment together with zero quantum conditional correlation; a parity example "
     "saturates every fragment yet is not SBS. Saturation means chi equals pointer entropy, not that accessible "
     "information attains chi; singular states and zero weights are retained and opaque QD interfaces are "
     "unchanged.",
     ["holevo-quantity", "isometry-dilation", "total-correlation"]),
    (Q + "FiniteQuantumPOVMInformation.lean",
     ["observable-measurement", "born-rule", "strong-subadditivity", "mutual-information",
      "spectrum-broadcast-structure"],
     "Proves for a finite ensemble and any finite POVM that the Born-rule measured information is at most the "
     "Holevo quantity, using an explicit square-root isometric dilation, a purification entropy identity and "
     "strong subadditivity rather than a generic data-processing inequality; full prior-information saturation "
     "holds for some POVM exactly when active supports are orthogonal, which links to the fixed-pointer cq SBS "
     "criterion. It is an existence criterion for a suitable measurement, not a claim about every POVM, and not "
     "a general CPTP data-processing or optimizer theorem; entropies are in nats.",
     ["povm", "holevo-quantity", "isometry-dilation"]),
    (Q + "FiniteQuantumPOVMDecoding.lean",
     ["bayes-risk", "bayesian-posterior", "shannon-entropy", "observable-measurement", "born-rule"],
     "Builds a zero-safe Born posterior and a maximum-posterior (MAP) decoder, proves MAP is optimal among "
     "deterministic postprocessors of the outcome and its average error is at most the natural-log information "
     "deficit H(p) minus measured information, strictly below it at every positive deficit, and derives pairwise "
     "trace-distance and equal-prior Helstrom error bounds. The bound is not tight and no gap size is proved; a "
     "small deficit does not imply near-orthogonal supports, and no approximate SBS conclusion is drawn.",
     ["povm", "trace-distance-helstrom"]),
    (Q + "FiniteQuantumPOVMOrthogonalization.lean",
     ["observable-measurement", "spectrum-broadcast-structure", "density-operator", "einselection-pointer-states"],
     "Uses one rectangular isometry (the POVM dilation followed by MAP coarse-graining, shared by every label) to "
     "produce mutually orthogonal conditional records in an enlarged space, with a sharp gentle-projection "
     "trace-distance constant attained by a coherent qubit control and a weighted information-deficit bound that "
     "is not claimed sharp; inputs need not commute or have full rank. Records live only in the enlarged space; "
     "it does not tensor three fragment maps, transport the conditional-correlation estimate, or construct SBS in "
     "the original fragment dimensions.",
     ["povm", "isometry-dilation", "trace-distance-helstrom"]),
    # ---------------- QuantumDarwinism: spectrum broadcast structure ----------------
    (Q + "SpectrumBroadcastIndependenceBoundary.lean",
     ["spectrum-broadcast-structure", "quantum-darwinism", "density-operator", "qubit"],
     "Realizes, as an actual diagonal qubit plus three-qutrit state, the finite counterexample of Feller, Roussel, "
     "Frerot and Degiovanni (arXiv:2101.09186): each fragment carries a perfect record and every pair of "
     "fragments is conditionally independent, yet the conditional three-fragment parity distribution is not a "
     "product, so pairwise independence does not give the joint independence SBS requires. Claims concern the "
     "displayed pointer basis and product reference, not a minimum over all SBS states or bases, and the opaque "
     "approximation proposition is preserved.",
     ["statistical-independence", "trace-distance-helstrom", "qutrit", "povm"]),
    (Q + "SpectrumBroadcastDiagonalCriterion.lean",
     ["spectrum-broadcast-structure", "kl-divergence", "cross-entropy-kl", "mutual-information", "shannon-entropy"],
     "For finite diagonal three-fragment states in a fixed pointer basis, proves total correlation equals a "
     "support-safe KL divergence to the product of marginals and vanishes exactly at that product, and that zero "
     "weighted conditional correlation together with orthogonal active marginal records is equivalent to full "
     "fixed-pointer SBS reconstruction, keeping zero-probability coordinates without a full-support assumption. "
     "Pointer bases are not optimized, arbitrary noncommuting states are a distinct problem, and the old opaque "
     "SBS interface is unchanged.",
     ["total-correlation"]),
    (Q + "SpectrumBroadcastDiagonalApproximation.lean",
     ["spectrum-broadcast-structure", "pinsker-inequality", "kl-divergence", "total-variation-distance"],
     "Derives a support-safe finite Pinsker inequality in nats and computes the half-trace distance of diagonal "
     "matrices directly, so a finite diagonal cq state lies within sqrt(C/2) of the product of its conditional "
     "fragment marginals (C the weighted full conditional correlation), which is SBS when active records are "
     "orthogonal. Scope: finite diagonal states, three fragments, a fixed pointer basis; no admitted quantum "
     "relative entropy, arbitrary quantum state or approximate-orthogonality result.",
     ["total-correlation", "trace-distance-helstrom"]),
    (Q + "SpectrumBroadcastQuantumCriterion.lean",
     ["spectrum-broadcast-structure", "mutual-information", "kl-divergence", "density-operator", "vn-entropy"],
     "Defines Umegaki quantum relative entropy for finite density matrices, relates it to a spectral classical KL "
     "divergence under kernel domination, proves quantum mutual information and three-party total correlation "
     "vanish exactly at (marginal) product states, and that weighted conditional total correlation vanishes "
     "exactly when every active conditional state is a product, giving fixed-pointer SBS with singular supports "
     "retained. No admitted quantum data-processing inequality or joint convexity is used; opaque QD interfaces "
     "are unchanged.",
     ["quantum-relative-entropy", "total-correlation"]),
    (Q + "SpectrumBroadcastQuantumApproximation.lean",
     ["spectrum-broadcast-structure", "mutual-information", "density-operator", "pinsker-inequality"],
     "For arbitrary finite quantum conditional states with singular supports, bounds the half-trace distance from "
     "the cq state to an explicit quantum product reference (SBS under active orthogonality) by sqrt C, with C the "
     "weighted conditional total correlation in nats, through a square-root (Hellinger-type) distance and a "
     "Helstrom sign operator. Only sqrt C is proved; the sharper quantum Pinsker constant sqrt(C/2) is explicitly "
     "not claimed, and opaque QD predicates are unchanged.",
     ["quantum-relative-entropy", "trace-distance-helstrom", "total-correlation"]),
    (Q + "SpectrumBroadcastPointerDephasing.lean",
     ["einselection-pointer-states", "cptp-map", "spectrum-broadcast-structure", "density-operator",
      "orthogonal-projection", "vn-entropy"],
     "For an arbitrary finite density matrix on pointer x fragment, builds the projective dephasing channel in a "
     "fixed pointer basis as a CPTP map from a pointer POVM, its Born weights and zero-safe conditional states, and "
     "proves the dephasing entropy gap is a nonnegative relative-entropy quantity vanishing exactly when the state "
     "is already pointer-block diagonal, with a trace-distance bound and an arbitrary-state fixed-pointer SBS "
     "characterization. The pointer basis is fixed, the entropy cost is not optimized discord, and nothing asserts "
     "that dephasing preserves fragment mutual information.",
     ["dephasing-channel", "quantum-relative-entropy", "povm", "trace-distance-helstrom"]),
    (Q + "SpectrumBroadcastInformationLoss.lean",
     ["mutual-information", "strong-subadditivity", "spectrum-broadcast-structure", "vn-entropy",
      "einselection-pointer-states"],
     "Defines the actual mutual-information loss caused by measuring a fixed pointer basis, proves it is "
     "nonnegative and bounded by the dephasing gap through a copied pointer state and strong subadditivity, and "
     "shows global information over all fragments gives an SBS criterion and approximation, while a coherent "
     "example keeps every local record saturated yet loses global information. Local losses are not substituted "
     "for global loss, the loss is not identified with optimized discord, and opaque QD interfaces are unchanged.",
     ["dephasing-channel", "trace-distance-helstrom"]),
    (Q + "SpectrumBroadcastConditionalIndependence.lean",
     ["spectrum-broadcast-structure", "mutual-information", "strong-subadditivity", "einselection-pointer-states",
      "ghz"],
     "With the pointer basis fixed, defines the premeasurement conditional total correlation of the original "
     "three-fragment state, proves it nonnegative and distinct from the correlation of dephased records, and "
     "proves that under local pointer fixedness and original local saturation the state is fixed-pointer SBS "
     "exactly when that correlation is zero, with a sqrt(2C) approximation; a GHZ-type coherent state, parity and "
     "a coherent product are boundary controls. Finite dimensions and a specified pointer basis only; the opaque "
     "StrongQD assertion and entropy-oracle interfaces are unchanged.",
     ["total-correlation", "statistical-independence", "trace-distance-helstrom", "dephasing-channel"]),
    (Q + "SpectrumBroadcastCommonPointer.lean",
     ["spectrum-broadcast-structure", "einselection-pointer-states", "unitary-operator", "ghz"],
     "Minimizes, over system bases that diagonalize the actual system marginal (a compact set, so the minimum is "
     "attained), the sum of the three fragments' projective information losses, and proves that under original "
     "local saturation some basis gives fixed-pointer SBS exactly when this common pointer loss and the "
     "conditional total correlation both vanish; GHZ-type and parity states obstruct SBS in every basis despite "
     "perfect local records. One shared system basis is required; the quantity is not independently optimized "
     "discord, environment-side measurement or POVM discord, and opaque QD interfaces are unchanged.",
     ["total-correlation"]),
    (Q + "SpectrumBroadcastPointerAlgebra.lean",
     ["spectrum-broadcast-structure", "einselection-pointer-states", "matrix-diagonalization", "quantum-discord"],
     "Proves zero common pointer loss is equivalent to the system-coefficient blocks of all three local states "
     "commuting, by passing to the adjoint-closed family of Hermitian parts and simultaneous Hermitian "
     "diagonalization, so basis-existential SBS becomes an operator-commutation criterion that includes singular "
     "and degenerate marginals. A singular Z/X mixture has zero individual projective discords but positive "
     "common loss and fails local information saturation; scope is three fragments in finite dimension with "
     "opaque QD interfaces unchanged.",
     []),
    (Q + "SpectrumBroadcastIsometricApproximation.lean",
     ["spectrum-broadcast-structure", "observable-measurement", "kronecker-product", "mutual-information"],
     "For a finite cq ensemble and three finite POVMs, applies one fixed local dilation per fragment for the whole "
     "ensemble (inactive labels included) and bounds the half-trace distance from the embedded state to an SBS "
     "reference in the enlarged fragment spaces by the measurement deficit and conditional correlation; the "
     "product of embedded marginals is the intermediate state and postselection of a correlated state is not "
     "asserted to make it a product. Natural logs; the reference lives in enlarged spaces, not the original "
     "fragment dimensions.",
     ["isometry-dilation", "povm", "trace-distance-helstrom"]),
    (Q + "SpectrumBroadcastGeneralStateApproximation.lean",
     ["spectrum-broadcast-structure", "einselection-pointer-states", "density-operator", "observable-measurement"],
     "Embeds an arbitrary input density matrix, off-diagonal pointer blocks included, with the same three local "
     "isometries for all labels and bounds its distance to an enlarged-space SBS reference by the measurement "
     "deficit, the conditional correlation and a direct coherence cost (distance to pointer dephasing), with an "
     "entropy corollary through the dephasing gap; coherent, parity, noisy and mixed controls exercise each term. "
     "The common pointer basis is specified rather than discovered, and no original-dimensional SBS conclusion is "
     "asserted.",
     ["isometry-dilation", "dephasing-channel", "trace-distance-helstrom", "povm"]),
]

# Second pass, after lexical_crosscheck.py ran the glossary's own match_terms over
# each module's full source. Only hits that the header or main statements
# confirm were accepted; rejected hits are listed in LEXICAL_REJECTIONS.
_POISSON = ["PoissonCount", "PoissonSpatial", "PoissonSpatialLaw", "PoissonSpatialIndependence",
            "PoissonSpatialFiniteIndependence", "PoissonSpatialCountingMeasure", "PoissonSpatialLaplace",
            "PoissonSpatialNoncollision", "PoissonSpatialRestriction"]
_QD = ["FiniteQuantumRecordDiscrimination", "FiniteQuantumPerfectRecords", "FiniteQuantumRecordNondisturbance",
       "FiniteQuantumProjectiveDiscord", "FiniteQuantumHolevoSaturation", "FiniteQuantumPOVMInformation",
       "FiniteQuantumPOVMDecoding", "FiniteQuantumPOVMOrthogonalization", "SpectrumBroadcastIndependenceBoundary",
       "SpectrumBroadcastDiagonalCriterion", "SpectrumBroadcastDiagonalApproximation",
       "SpectrumBroadcastQuantumCriterion", "SpectrumBroadcastQuantumApproximation",
       "SpectrumBroadcastPointerDephasing", "SpectrumBroadcastInformationLoss",
       "SpectrumBroadcastConditionalIndependence", "SpectrumBroadcastCommonPointer", "SpectrumBroadcastPointerAlgebra",
       "SpectrumBroadcastIsometricApproximation", "SpectrumBroadcastGeneralStateApproximation"]
ADDITIONS: dict[str, list[str]] = {}
for _n in _POISSON:  # each header names Lorentz invariance/covariance as an open limit
    ADDITIONS.setdefault(P + _n + ".lean", []).append("special-relativity")
for _n in _QD:  # every leaf formalizes quantum-Darwinism objectivity records; opaque QD interfaces unchanged
    ADDITIONS.setdefault(Q + _n + ".lean", []).append("quantum-darwinism")
for _p in [P + "ThreeQutritErasureCode.lean"] + [Q + _n + ".lean" for _n in (
        "FiniteQuantumRecordDiscrimination", "FiniteQuantumPerfectRecords", "FiniteQuantumRecordNondisturbance",
        "FiniteQuantumHolevoSaturation", "SpectrumBroadcastQuantumCriterion", "SpectrumBroadcastPointerDephasing",
        "SpectrumBroadcastPointerAlgebra", "SpectrumBroadcastGeneralStateApproximation")]:
    ADDITIONS.setdefault(_p, []).append("density-matrix")  # header says "density matrix/matrices"
for _p in [P + "FourQutritPerfectTensor.lean", P + "TwoPerfectTensorContraction.lean"] + [Q + _n + ".lean" for _n in (
        "SpectrumBroadcastIndependenceBoundary", "SpectrumBroadcastDiagonalCriterion",
        "SpectrumBroadcastDiagonalApproximation", "SpectrumBroadcastQuantumCriterion",
        "SpectrumBroadcastQuantumApproximation", "SpectrumBroadcastIsometricApproximation")]:
    ADDITIONS.setdefault(_p, []).append("quantum-product-state")  # product controls or product references
ADDITIONS.setdefault(I + "PinnedComputation.lean", []).append("injective-surjective")  # injective domain/encoder
ADDITIONS.setdefault(Q + "FiniteQuantumPOVMOrthogonalization.lean", []).append("qubit")  # coherent qubit control
ADDITIONS.setdefault(Q + "SpectrumBroadcastPointerAlgebra.lean", []).append("qubit")  # Z/X qubit records
ADDITIONS.setdefault(Q + "FiniteQuantumPOVMInformation.lean", []).append("cptp-map")  # named scope limit
ADDITIONS.setdefault(Q + "SpectrumBroadcastInformationLoss.lean", []).append("observable-measurement")
ADDITIONS.setdefault(Q + "SpectrumBroadcastPointerDephasing.lean", []).append("mutual-information")

LEXICAL_REJECTIONS = [
    {"entry": "godel-encoding-vexpr", "modules": ["Lean4LeanContextErasureBoundary"],
     "reason": "hit on the VExpr code term; the module erases contexts and never encodes expressions as numbers"},
    {"entry": "pregeometry", "modules": ["most Pregeometry leaves (namespace)"],
     "reason": "namespace hit; the leaves do not address the broad emergence thesis, which the domain record covers"},
    {"entry": "bochner-integral", "modules": ["Poisson and Myrheim-Meyer leaves"],
     "reason": "used only for expectations; probability-expectation already states the totalization caveat "
               "(kept only for PoissonSpatialLaplace, whose header turns on it)"},
    {"entry": "correlation", "modules": ["PoissonSpatialRestriction", "SpectrumBroadcastGeneralStateApproximation"],
     "reason": "the source means information-theoretic correlation; the entry defines covariance"},
    {"entry": "entanglement", "modules": ["several QD leaves"],
     "reason": "appears only in control names or purification steps, not in the headline statements"},
    {"entry": "equiv-iso, matrix, cfc, eigenvalue-eigenvector, inner-product, logarithm and Lean tactic entries",
     "modules": ["all"],
     "reason": "Mathlib API, proof tactics or unit conventions, not reader-facing vocabulary of the results"},
]

# Concepts the glossary lacks. A proposal, not an entry: wording, sources and
# match_terms belong to a separate v2-reviewed entry task.
MISSING: dict[str, dict] = {
    "quantum-error-correcting-code": {
        "concept": "Quantum error-correcting code (erasure correction, code subspace, quantum secret sharing)",
        "why": "ThreeQutrit modules prove one-erasure recovery, single-share secrecy and logical operator algebras; "
               "tensor-network names the HaPPY code only as an opaque premise.",
        "nearest_existing": ["tensor-network", "no-cloning"],
        "coordination": "Planned by the parallel task claude-glossary-missing-concept-entries-2026-11-15.",
        "priority": "high"},
    "perfect-tensor": {
        "concept": "Perfect tensor (absolutely maximally entangled state)",
        "why": "FourQutritPerfectTensor constructs one; TwoPerfectTensorContraction contracts two. No entry defines "
               "maximal mixing across every balanced cut.",
        "nearest_existing": ["tensor-network", "entanglement"], "priority": "high"},
    "povm": {
        "concept": "POVM (positive operator-valued measure, generalized measurement)",
        "why": "Most QuantumDarwinism modules here quantify over finite POVMs (see needed_by); existing entries mention positive effects "
               "only in passing (born-rule, observable-measurement, observable-selfadjoint) and no entry has a POVM "
               "match term.",
        "nearest_existing": ["observable-measurement", "born-rule", "observable-selfadjoint"], "priority": "high"},
    "trace-distance-helstrom": {
        "concept": "Trace distance and the Helstrom measurement",
        "why": "Half-trace-norm distance between density matrices is the error metric of every SBS approximation "
               "and of the Holevo-Helstrom discrimination theorem; total-variation-distance covers only the "
               "classical (diagonal) case.",
        "nearest_existing": ["total-variation-distance", "pinsker-inequality"], "priority": "high"},
    "holevo-quantity": {
        "concept": "Holevo quantity (chi) and the Holevo bound",
        "why": "FiniteQuantumHolevoSaturation and FiniteQuantumPOVMInformation prove cq mutual information = chi "
               "and measured information <= chi.",
        "nearest_existing": ["mutual-information", "vn-entropy"], "priority": "high"},
    "quantum-relative-entropy": {
        "concept": "Quantum (Umegaki) relative entropy",
        "why": "Defined and used for product criteria and dephasing gaps; kl-divergence is classical only.",
        "nearest_existing": ["kl-divergence", "pinsker-inequality"], "priority": "medium"},
    "total-correlation": {
        "concept": "Total correlation and conditional (multipartite) mutual information",
        "why": "Weighted conditional total correlation is the central SBS quantity (see needed_by); "
               "strong-subadditivity mentions I(A;C|B) but no entry defines the three-party quantity.",
        "nearest_existing": ["mutual-information", "strong-subadditivity"], "priority": "medium"},
    "isometry-dilation": {
        "concept": "Isometry, Naimark/Stinespring dilation and purification",
        "why": "Encoders, POVM dilations and shared local embeddings are rectangular isometries V*V = 1; entries "
               "cover unitary operators and Schmidt decomposition but not isometric embeddings or purification.",
        "nearest_existing": ["unitary-operator", "schmidt-decomposition"], "priority": "medium"},
    "statistical-independence": {
        "concept": "Statistical independence (pairwise versus mutual)",
        "why": "Poisson independent increments, pair-score independence and the SBS pairwise-versus-joint "
               "counterexample all turn on it; only hidden-variable-theory mentions measurement independence.",
        "nearest_existing": ["probability-expectation", "correlation"], "priority": "medium"},
    "poisson-point-process": {
        "concept": "Poisson point process / random counting measure (with Laplace functional)",
        "why": "PoissonSpatial* construct a finite-volume Poisson process as a random finite measure; sprinkling "
               "defines the spacetime idea but states PhysProof's Sprinkling has no probability law.",
        "nearest_existing": ["sprinkling", "measure-theory"], "priority": "medium"},
    "poisson-distribution": {
        "concept": "Poisson distribution",
        "why": "PoissonCount and the consistency proofs use mean = variance = intensity and Poisson tails.",
        "nearest_existing": ["sprinkling", "probability-expectation"], "priority": "low"},
    "convergence-of-random-variables": {
        "concept": "Convergence in probability, almost-sure convergence, laws of large numbers, Borel-Cantelli",
        "why": "The Myrheim-Meyer consistency chain proves a weak law, a strong law along quartic prefixes and "
               "a varying-law limit; filter-tendsto covers deterministic limits only.",
        "nearest_existing": ["filter-tendsto", "probability-expectation"], "priority": "medium"},
    "variance-chebyshev": {
        "concept": "Variance and Chebyshev's inequality",
        "why": "PoissonCount proves the Poisson variance; MyrheimMeyerConcentration bounds a variance to get a "
               "Chebyshev deviation bound. correlation defines covariance but not variance or tail bounds.",
        "nearest_existing": ["correlation"], "priority": "low"},
    "gamma-function": {
        "concept": "Gamma function (log-convexity, Bohr-Mollerup)",
        "why": "MyrheimMeyerGammaRatio proves monotonicity and invertibility of the Gamma dimension ratio.",
        "nearest_existing": ["myrheim-meyer-dimension"], "priority": "low"},
    "qutrit": {
        "concept": "Qutrit (three-level quantum system)",
        "why": "Five Pregeometry modules and one SBS counterexample use ZMod 3 / Fin 3 local systems; qubit is the "
               "only finite-level entry.",
        "nearest_existing": ["qubit"], "priority": "low"},
    "operator-reconstruction": {
        "concept": "Operator reconstruction (operator pushing, entanglement-wedge reconstruction)",
        "why": "ThreeQutritOperatorReconstruction proves the finite three-qutrit instance; no entry names it.",
        "nearest_existing": ["holographic-entropy", "tensor-network"], "priority": "medium"},
    "minimum-cut": {
        "concept": "Minimum cut in a tensor network (discrete Ryu-Takayanagi)",
        "why": "Two modules compare actual entropies with independently computed min-cut counts; "
               "holographic-entropy describes the continuum prescription and edge-isoperimetric-inequality a grid "
               "boundary count.",
        "nearest_existing": ["holographic-entropy", "edge-isoperimetric-inequality"], "priority": "low"},
    "dephasing-channel": {
        "concept": "Dephasing (pointer-measurement) channel",
        "why": "Four SBS modules use the projective dephasing channel and its entropy gap; einselection-pointer-states "
               "covers decoherence physics but not the channel or its gap.",
        "nearest_existing": ["einselection-pointer-states", "cptp-map"], "priority": "low"},
    "pinned-computation": {
        "concept": "Pinned computation (verdict-independent input encoder)",
        "why": "PinnedComputation formalizes the 'pinned input encoding' that self-verification-chain already "
               "names in prose; a project-specific entry is optional.",
        "nearest_existing": ["self-verification-chain"], "priority": "low"},
    "typing-context": {
        "concept": "Typing (local) context of lambda and let declarations",
        "why": "Lean4LeanContextErasureBoundary is about what an adapter forgets of local contexts; let-have-term "
               "covers term-level let but not contexts.",
        "nearest_existing": ["let-have-term", "lean4lean-typechecker"], "priority": "low"},
}

# Existing reader-facing entries whose wording predates these modules. Advisory:
# each entry's statement about the opaque placeholder is still true, but it is
# now silent about an in-tree construction a reader will meet.
ENTRY_SCOPE_DRIFT = [
    {"entry": "sprinkling",
     "entry_says": "PhysProof's Sprinkling ... carries no probability measure or Poisson count law; the expected-count "
                   "claim remains an opaque placeholder.",
     "now_in_tree": "PoissonCount and PoissonSpatial* construct a finite-volume Poisson sample with regional Poisson "
                    "laws, mutual independence of disjoint counts, a random counting measure, its Laplace functional, "
                    "almost-sure noncollision and restriction consistency; SprinklingExpectedCountHolds is unchanged.",
     "suggested_action": "Keep the placeholder statement and add one sentence naming the separate finite-volume "
                         "construction and what it still lacks (infinite volume, Lorentz covariance, manifold volume "
                         "bridge)."},
    {"entry": "myrheim-meyer-dimension",
     "entry_says": "PhysProof's two named dimension results are opaque placeholder axioms, with no implemented estimator "
                   "or convergence statement in their types.",
     "now_in_tree": "MyrheimMeyerDimensionConsistency implements a clipped inverse estimator with almost-sure "
                    "consistency at d = 2, backed by the strong-law, concentration and Gamma-ratio modules; "
                    "Sprinkling.lean now imports MyrheimMeyerPoisson and states a concrete 1+1-dimensional "
                    "specification beside the unchanged opaque MyrheimMeyerDimensionHolds.",
     "suggested_action": "Distinguish the opaque placeholder from the proved 2D estimator and state that the "
                         "estimator cannot report d < 2 and has no higher-dimensional statistics."},
    {"entry": "tensor-network",
     "entry_says": "Its HaPPYCode carries an opaque perfection premise ... no vertex tensors or contraction.",
     "now_in_tree": "FourQutritPerfectTensor proves an actual four-qutrit perfect tensor and "
                    "TwoPerfectTensorContraction an actual one-bond contraction with entropy = min-cut on two "
                    "regions; HaPPYCode and IsPerfectHaPPY.placeholder are unchanged.",
     "suggested_action": "Mention the finite explicit tensors as separate from the HaPPYCode record."},
    {"entry": "quantum-discord",
     "entry_says": "PhysProof's current quantumDiscord is a different proxy ... without the standard conditional-entropy "
                   "optimization.",
     "now_in_tree": "FiniteQuantumProjectiveDiscord.projectiveDiscord optimizes over complete projective bases on one "
                    "side, attained by compactness; it is not POVM discord.",
     "suggested_action": "Name projectiveDiscord as the optimized projective version and keep the proxy warning."},
    {"entry": "holographic-entropy",
     "entry_says": "ryuTakayanagiEntropy divides an independently supplied real area by 4G ... the geometric answer is "
                   "supplied as a number.",
     "now_in_tree": "ThreeQutritBulkEntropy and TwoPerfectTensorContraction prove entropy = min-cut (plus bulk "
                    "entropy) identities for specific finite qutrit codes from actual partial traces.",
     "suggested_action": "Optionally cite the finite-code identities as instances, not as a general RT theorem."},
]

DOMAIN_TERM_PROPOSALS = {
    "PhysProof/Foundations/Pregeometry": {
        "current_terms": ["pregeometry", "causal-set", "regge", "spin-network", "tensor-network"],
        "propose_adding": ["sprinkling", "myrheim-meyer-dimension", "causal-interval", "holographic-entropy",
                           "vn-entropy"],
        "scope_note": "Finite-volume Poisson sampling, a 2D Myrheim-Meyer estimator and finite qutrit codes are "
                      "explicit constructions; the opaque sprinkling, dimension and HaPPY placeholders are unchanged."},
    "PhysProof/Foundations/QuantumDarwinism": {
        "current_terms": ["quantum-darwinism", "einselection-pointer-states", "spectrum-broadcast-structure",
                          "redundancy", "objectivity-bound"],
        "propose_adding": ["mutual-information", "quantum-discord", "density-operator", "cptp-map",
                           "strong-subadditivity", "observable-measurement"],
        "scope_note": "Finite-dimensional, fixed or basis-existential pointer, three-fragment SBS criteria and "
                      "approximations; StrongQDImpliesApproxSBS remains an opaque named axiom."},
    "PhysProof/Foundations/ItFromBit": {
        "current_terms": ["it-from-bit", "brainfuck", "bf-gap-detector", "register-machine-model",
                          "fuel-bounded-execution"],
        "propose_adding": ["self-verification-chain"],
        "scope_note": "The compiler image is I/O-free and pinned computation is a counting boundary; neither "
                      "advances self_verification_chain."},
}


def main() -> None:
    entries = json.loads(show(ENTRY_PATH))
    ids = {e["id"] for e in entries}
    rows = []
    unknown_add = sorted(set(ADDITIONS) - {m[0] for m in MODULES})
    if unknown_add:
        raise SystemExit(f"ADDITIONS for unknown modules {unknown_add}")
    for path, concepts, rationale, missing in MODULES:
        concepts = concepts + [c for c in ADDITIONS.get(path, []) if c not in concepts]
        raw = show(path)
        bad = [c for c in concepts if c not in ids]
        if bad:
            raise SystemExit(f"{path}: unknown concept ids {bad}")
        unknown_missing = [m for m in missing if m not in MISSING]
        if unknown_missing:
            raise SystemExit(f"{path}: missing-concept slugs without a record {unknown_missing}")
        rows.append({
            "path": path,
            "sha256": hashlib.sha256(raw).hexdigest(),
            "lines": raw.decode().count("\n"),
            "required_concepts": concepts,
            "coverage_rationale": rationale,
            "missing_concepts": missing,
        })
    missing_list = []
    for slug, rec in MISSING.items():
        if slug in ids:
            raise SystemExit(f"missing concept {slug} is already an entry id")
        users = sorted(r["path"] for r in rows if slug in r["missing_concepts"])
        missing_list.append({"proposed_id": slug, **rec, "needed_by": users, "needed_by_count": len(users)})
    missing_list.sort(key=lambda m: ({"high": 0, "medium": 1, "low": 2}[m["priority"]], -m["needed_by_count"],
                                     m["proposed_id"]))
    groups = {}
    for r in rows:
        g = r["path"].split("/")[2]
        groups[g] = groups.get(g, 0) + 1
    concept_use = {}
    for r in rows:
        for c in r["required_concepts"]:
            concept_use[c] = concept_use.get(c, 0) + 1
    doc = {
        "schema_version": 1,
        "recorded_at": _dt.datetime.now(_dt.timezone.utc).replace(microsecond=0).isoformat(),
        "session_id": "1061",
        "investigation_id": TASK,
        "author": "Claude Code worker (Opus 5.5)",
        "base_revision": BASE,
        "scope": ("Coverage review of the 46 Foundations modules (Pregeometry, QuantumDarwinism, ItFromBit, Metatheory) "
                  "reported as new-module-review hard findings at the base revision. Each record was written from the "
                  "module header and its main statements. It records vocabulary requirements limited to existing "
                  "entry ids, not independent scientific verification, kernel replay or a new source review of any "
                  "entry. SheafOfSorries and the in-verse-elephant paper are out of scope and untouched."),
        "baseline": {
            "check_command": "python3 scripts/check-glossary-coverage.py --json (main checkout at the base revision)",
            "entries": len(ids),
            "hard_findings": 408,
            "new_module_review_findings": 400,
            "unmapped_domains": 5,
            "unmapped_documents": 3,
            "shard_new_modules": len(rows),
            "entries_sha256": hashlib.sha256(show(ENTRY_PATH)).hexdigest(),
            "concept_map_sha256": hashlib.sha256(show(MAP_PATH)).hexdigest(),
        },
        "integration_note": ("To close these 46 findings, append every new_modules[].path to module_inventory in "
                             "dashboard/src/data/glossary-coverage.json. No new source_domains or documents record is "
                             "needed: all four directories are already mapped. domain_term_proposals and "
                             "entry_scope_drift are optional editorial follow-ups."),
        "new_modules": rows,
        "source_domains": {},
        "documents": {},
        "missing_concepts": missing_list,
        "entry_scope_drift": ENTRY_SCOPE_DRIFT,
        "domain_term_proposals": DOMAIN_TERM_PROPOSALS,
        "lexical_crosscheck": {
            "instrument": "META/claude-glossary-review-foundations-2026-11-15/lexical_crosscheck.py",
            "note": ("The glossary's own match_terms and code_terms were run over each module's full source. A hit "
                     "is not semantic coverage; accepted hits were confirmed against the header or statements, "
                     "the rest are recorded here as rejections."),
            "rejections": LEXICAL_REJECTIONS,
            "mapped_links_without_lexical_hit": ("130 of the 195 first-pass links had no lexical hit, because "
                                                 "match_terms are reader prose phrases while module sources use "
                                                 "Lean identifiers; the instrument cannot confirm or refute a "
                                                 "mapping on its own."),
            "matcher_observations": [
                {"observation": "The hyphenated module prose 'causal-set sprinkling' and the bare word 'sprinkling' "
                                "do not match the sprinkling entry, whose match_terms are 'causal set sprinkling' "
                                "and 'Poisson sprinkling'.",
                 "instrument": "term_pattern and normalize_prose in scripts/check-glossary-coverage.py",
                 "limit": "The browser createGlossaryMatcher was not exercised; the Python matcher claims alignment."},
                {"observation": "The phrase 'density matrix' in quantum-Darwinism prose routes to density-matrix "
                                "(graph-metrics category, about normalized Laplacians) rather than density-operator "
                                "(physics category, partial trace); both are mapped here because both definitions fit.",
                 "instrument": "same", "limit": "Editorial routing choice, not an error finding."}]},
        "summary": {
            "modules_reviewed": len(rows),
            "by_directory": groups,
            "source_domain_records_added": 0,
            "document_records_added": 0,
            "distinct_existing_concepts_used": len(concept_use),
            "required_concept_links": sum(len(r["required_concepts"]) for r in rows),
            "modules_with_missing_concepts": sum(1 for r in rows if r["missing_concepts"]),
            "missing_concepts": len(missing_list),
            "missing_concepts_by_priority": {p: sum(1 for m in missing_list if m["priority"] == p)
                                             for p in ("high", "medium", "low")},
            "entry_scope_drift_advisories": len(ENTRY_SCOPE_DRIFT),
            "most_used_concepts": sorted(concept_use.items(), key=lambda kv: (-kv[1], kv[0]))[:10],
            "expected_effect": "new-module-review findings 400 -> 354 once the 46 paths join module_inventory",
        },
    }
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps(doc, indent=2, ensure_ascii=False) + "\n")
    print(f"wrote {OUT}: {len(rows)} modules, {len(missing_list)} missing concepts")


if __name__ == "__main__":
    main()
