#!/usr/bin/env python3
"""Build META/glossary-module-review-2026-11-15/analysis-misc.json (shard analysis-misc).

Hashes are taken from the base commit with `git show BASE:path`; every concept id is
validated against main's dashboard/src/data/glossary-entries.json. Read-only on the repo
except for the single output path given on the command line.
"""
import hashlib, json, subprocess, sys
from datetime import datetime, timezone

WT = "/home/mischa/projects/PhysProof-worktrees/claude-glossary-review-analysis-misc-2026-11-15"
MAIN = "/home/mischa/projects/PhysProof"
BASE = "b5e30e24cb742c50eb70d94afa2e16f18c66271c"
OUT = sys.argv[1]

def base_bytes(path):
    return subprocess.run(["git", "-C", WT, "show", f"{BASE}:{path}"], check=True, capture_output=True).stdout

ids = {e["id"] for e in json.load(open(f"{MAIN}/dashboard/src/data/glossary-entries.json"))}

# ---------------------------------------------------------------- missing concepts
MISSING = [
    {"proposed_id": "c-star-algebra", "concept": "C-star algebra (unital, abstract)", "priority": "high",
     "nearest_existing": ["star-ring", "unitary-operator", "self-adjoint-operator", "normed-space"],
     "note": "Domain PhysProof/Analysis/CStarAlgebra is built on Mathlib's CStarAlgebra class. The unitary-operator and self-adjoint-operator entries define Hilbert-space operators; here unitaries and self-adjoint elements live in an abstract algebra with no Hilbert space."},
    {"proposed_id": "joint-spectral-measure", "concept": "Joint spectral measure of commuting self-adjoint operators / strong commutation", "priority": "high",
     "nearest_existing": ["pvm", "spectral-theorem", "functional-calculus"],
     "note": "Four modules work with several commuting PVMs at once. The entries describe one operator. The source is explicit that the joint measure is supplied (BorelPVM4*), only its rectangle layer is built (JointBorelRectangles), or only commutation is proved (UnitaryBorelConjugation); an entry must keep those three grades apart."},
    {"proposed_id": "invariant-subspace", "concept": "Invariant and reducing closed subspace", "priority": "high",
     "nearest_existing": ["orthogonal-projection", "hilbert-space"],
     "note": "Central hypothesis or conclusion of three spectral modules (subspace invariance, isometric compression, evolution-invariant subspaces)."},
    {"proposed_id": "l2-function-space", "concept": "L^2(mu): square-integrable functions modulo a.e. equality", "priority": "high",
     "nearest_existing": ["lp-space", "measure-theory", "hilbert-space"],
     "note": "The lp-space entry defines the sequence space l^2(I, C). Five modules here use Mathlib's Lp C 2 mu of a.e. classes, often for an infinite measure; representative-level statements (indicatorOp_coeFn, phaseL2_coeFn) only make sense with that distinction."},
    {"proposed_id": "fourier-transform", "concept": "Fourier transform and Fourier series (with the Riemann-Lebesgue lemma)", "priority": "high",
     "nearest_existing": ["characteristic-function", "free-field"],
     "note": "Used by four modules: torus Fourier series (UniformStripFourierExtension), Gaussian Fourier multiplier with the 2 pi convention (GaussianTimeLocalization), inverse transform of a translation (PhaseMultiplicationOnL2), Riemann-Lebesgue decay (WeightedPhaseWeakMixing). Normalization and sign conventions are load-bearing in all four."},
    {"proposed_id": "stacks-project-tag", "concept": "Stacks Project tag (four-character immutable locator) and tag attributes", "priority": "high",
     "nearest_existing": ["citation", "lean-attribute"],
     "note": "Four modules: PhysTagAttribute validates STACKS locators and keeps PP-xxxx tags distinct; the two StacksCore ports register tags; StacksLabelFidelityTest measures how often an upstream tag label claims more than the declaration proves."},
    {"proposed_id": "headline-scope-grade", "concept": "Headline scope grade (whole, more_general, clauses, special_case, conditional_on, toy_model, statement_only, refutes)", "priority": "high",
     "nearest_existing": ["witness-depth", "conditional-form", "pillar", "axiom-closure"],
     "note": "A closed vocabulary defined in Util/HeadlineScope and applied to all 26 pillar headlines in Validation/HeadlineScopeLedger. The build checks the axiom footprint beside each grade, never the grade."},
    {"proposed_id": "compiler-trust-tier", "concept": "Compiler-trust tier (kernel-pure, compiler-trusted-direct, compiler-trusted-transitive) and escape site", "priority": "high",
     "nearest_existing": ["kernel-pure", "native-decide", "trust-level"],
     "note": "The kernel-trust report tiers modules by whether a native-evaluation escape token is reachable through imports, an over-approximation by its own methodology. The kernel-pure entry is defined by measured axiom closure, a different instrument; the two can disagree (AssertNativeCount is tiered compiler-trusted-direct for a Name literal it never executes)."},
    {"proposed_id": "schwartz-space", "concept": "Schwartz space and its seminorm topology", "priority": "medium",
     "nearest_existing": ["distribution"],
     "note": "The distribution entry mentions Schwartz test functions in one sentence. SchwartzCutoffApproximation proves convergence in every Schwartz seminorm; the topology is the content."},
    {"proposed_id": "strong-operator-topology", "concept": "Strong operator convergence (pointwise on vectors) versus norm convergence", "priority": "medium",
     "nearest_existing": ["pvm", "one-parameter-unitary-group", "filter-tendsto"],
     "note": "pvm and one-parameter-unitary-group use the phrase without a defining entry. StrongExponentialApproximation is the module whose content is the distinction (strong convergence, expressly no norm convergence); the spectral modules' strong countable additivity is read through the pvm entry and is not counted here."},
    {"proposed_id": "contraction-semigroup", "concept": "One-parameter contraction semigroup on nonnegative (Euclidean) time, e^{-tH}", "priority": "medium",
     "nearest_existing": ["transfer-matrix", "one-parameter-unitary-group", "reflection-positivity"],
     "note": "BorelPVMBridge proves Laplace-symbol contraction and decay; SmoothHorizontalLift types the semigroup on {t >= 0} and refutes totalizing it to all of R."},
    {"proposed_id": "spectral-sequence", "concept": "Spectral sequence, double complex and exact couple (homological algebra)", "priority": "medium",
     "nearest_existing": ["category-functor", "sheaf-cohomology"],
     "note": "StacksCoreSpectralSequence is general abelian-category homological algebra; sheaf-cohomology is about sheaves on a space and is not claimed."},
    {"proposed_id": "open-cover-compactness", "concept": "Compactness, open covers, shrinking and basis refinement", "priority": "medium",
     "nearest_existing": ["interval-topology"],
     "note": "interval-topology covers open, closed and closure only."},
    {"proposed_id": "cyclic-vector", "concept": "Cyclic vector (dense span of field words applied to it)", "priority": "medium",
     "nearest_existing": ["wightman", "vacuum-state", "dense-domain-set"],
     "note": "CyclicCovariance takes cyclicity as an explicit premise; the wightman entry lists a cyclic vacuum among the axioms but does not define cyclicity."},
    {"proposed_id": "label-fidelity", "concept": "Label fidelity: a source label that claims more of its source than the declaration proves", "priority": "medium",
     "nearest_existing": ["vericoding", "extractable-fraction", "citation"],
     "note": "The quantity measured by StacksLabelFidelityTest and the motivation of HeadlineScopeLedger; distinct from a failed proof or a weak specification."},
    {"proposed_id": "axiom-census", "concept": "Environment-wide live axiom inventory (declared axioms, not per-theorem closures)", "priority": "medium",
     "nearest_existing": ["axiom-closure", "axiom-debt", "mathlib-debt"],
     "note": "LiveAxiomInventory counts declared axiom constants (91 at base) and syncs them with the environment at the root; axiom-closure is a per-declaration dependency set."},
    {"proposed_id": "seat-mailbox", "concept": "Seat mailbox and its evidence states (queued, queue accepted, offered, acknowledged)", "priority": "medium",
     "nearest_existing": ["verified-handoff", "coordination-integrator", "verification-receipt"],
     "note": "docs/AGENT-MAILBOX.md; acknowledgment is explicitly not agreement, completion, verification or publication. verified-handoff is nearest in vocabulary only and is not mapped to the document: it moves an owned task to another worktree at the committed tip and rotates the owner token, while the document's 'explicit route handoff' (lines 174-196 at base) changes which conversation a seat's mail reaches, and the verified-handoff entry expressly excludes recipient acknowledgement, the mailbox's central state."},
    {"proposed_id": "evidence-admission", "concept": "Evidence admission: selected-closure external-kernel certification and release admission", "priority": "medium",
     "nearest_existing": ["kernel-replay", "verification-receipt", "release-audit"],
     "note": "docs/PROOF-EVIDENCE.md. release-audit is the pillar-criteria SHAPED verdict, a different check; kernel-replay does not cover the six-checker selected-closure policy or the admission checker's refusal semantics."},
    {"proposed_id": "phragmen-lindelof", "concept": "Phragmen-Lindelof principle (maximum modulus on unbounded strips)", "priority": "low",
     "nearest_existing": ["analytic-continuation"],
     "note": "Only AnalyticCollarDecay."},
    {"proposed_id": "morera-theorem", "concept": "Morera's theorem and continuous gluing across a real segment (one-variable edge-of-the-wedge step)", "priority": "low",
     "nearest_existing": ["analytic-continuation"],
     "note": "Only RealAxisGluing; the several-variable edge-of-the-wedge theorem is not proved there."},
    {"proposed_id": "inter-rater-agreement", "concept": "Inter-rater agreement (Cohen's kappa)", "priority": "low",
     "nearest_existing": ["measurement-struct"],
     "note": "Only StacksLabelFidelityTest."},
    {"proposed_id": "atlas-binary-encoding", "concept": "Atlas binary container (PATL v2 byte planes, CRC, gzip transport budget)", "priority": "low",
     "nearest_existing": ["proof-atlas", "kolmogorov-density"],
     "note": "docs/ATLAS-COMPRESSION.md. kolmogorov-density is a compression statistic of source bytes per declaration, a different object, so it is not mapped."},
]
MISSING_IDS = {m["proposed_id"] for m in MISSING}
assert not (MISSING_IDS & ids), MISSING_IDS & ids

# ---------------------------------------------------------------- modules
M = []
def mod(path, req, miss, rationale):
    M.append((path, req, miss, rationale))

A = "PhysProof/Analysis/"
U = A + "UnboundedOperator/"
S = A + "SpectralTheory/"
F = "PhysProof/Geometry/FiberBundle/"

mod(A + "CStarAlgebra/FourExponentialDecomposition.lean",
    ["unitary-operator", "self-adjoint-operator", "operator-exponential", "star-ring"], ["c-star-algebra"],
    "In any unital C-star algebra every element x is a sum of four terms c_i exp(i h_i) with h_i self-adjoint and |c_i| <= ||x|| (total coefficient norm at most 4||x||). Normalizing by 2||x|| keeps the constructed unitaries strictly inside the logarithm chart ||u - 1|| < 2; negative_identity_control shows -1 sits on the excluded edge. No logarithm of an arbitrary unitary and no connectedness of the unitary group is assumed. Abstract algebra only: no Hilbert space, field or dynamics. The unitary and self-adjoint entries are written for Hilbert-space operators; the C-star setting itself has no entry.")

mod(A + "CStarAlgebra/StrongExponentialApproximation.lean",
    ["operator-exponential", "continuous-linear-map", "filter-tendsto", "unitary-operator", "self-adjoint-operator"],
    ["strong-operator-topology", "c-star-algebra"],
    "If bounded operators T_a converge strongly to T_0 along an arbitrary filter and obey a uniform norm bound C, then exp(T_a) v -> exp(T_0) v for every vector, by dominated convergence of the factorial series. On a Hilbert space, if the adjoints also converge strongly, the unitaries exp(i Re T_a) and their adjoints converge strongly. The uniform bound and the strong convergence of adjoints are hypotheses; no norm convergence and no separability is assumed. Exponentiation inside a closed star-subalgebra agrees with the ambient one. Bounded operators only; the unbounded exponential described in the operator-exponential entry is not touched.")

mod(A + "ComplexAnalysis/AnalyticCollarDecay.lean",
    ["complex-numbers", "analytic-continuation"], ["phragmen-lindelof"],
    "A function analytic on the collar domain (the plane minus the closed real rays outside (-r, r)) with envelope ||F z|| <= C exp(-mu |Im z|) satisfies ||F 0|| <= C exp(-mu r). The proof maps a vertical strip onto the collar by sine and applies Phragmen-Lindelof on closed substrips whose width tends to pi. Analyticity on the collar and the exponential envelope are hypotheses; the header calls them a locality collar and a spectral bound, but no operator, field or spectrum appears in the file. Controls: an explicit analytic witness saturates the bound, and a merely continuous profile has no centre decay. analytic-continuation fits only as the domain on which the hypothesis is posed; the decay itself is a maximum-principle estimate with no entry.")

mod(A + "ComplexAnalysis/RealAxisGluing.lean",
    ["analytic-continuation", "complex-numbers"], ["morera-theorem"],
    "Functions continuous on the closed upper and lower half-planes, analytic in the open half-planes and equal on the real interval (-r, r) glue to a function analytic on the collar domain. Proof: Cauchy-Goursat off the axis, rectangles split at height zero, and the rectangle form of Morera. One complex variable; continuity up to the real axis and matching on the interval are hypotheses. Controls: a nonconstant bounded example, and unequal boundary constants that break continuity at zero. This is the one-variable gluing step behind edge-of-the-wedge arguments; the several-variable theorem is not proved, and neither name has an entry.")

mod(A + "ComplexAnalysis/RealCenteredBallGluing.lean",
    ["analytic-continuation", "complex-numbers"], [],
    "Two complex-differentiable functions on balls in C^n centred at real points that agree at the real points of the overlap agree on the whole overlap: the one-variable identity theorem is run along each imaginary direction, and no several-variable isolated-zeros principle is assumed. Compatible local functions then glue by the set-union lift with the same norm bound; an upper half-plane uniqueness result from continuous boundary matching on the whole real axis is included. Controls: real centres are essential (a ball around an imaginary point misses the real axis) and a nonconstant gluing exists. analytic-continuation, whose match terms include the identity theorem, covers this; no continuation beyond the given patches is asserted.")

mod(A + "ComplexAnalysis/UniformStripFourierExtension.lean",
    ["analytic-continuation", "complex-numbers", "tsum-summable", "deriv-fderiv"], ["fourier-transform"],
    "A continuous function on the four-torus whose one-variable slices extend to period-one analytic functions bounded by C on a closed strip of half-width sigma has an absolutely convergent joint Fourier series. That series is jointly Frechet-differentiable on the smaller product domain |Im z_i| < sigma/8, keeps the bound C there, and commutes with powers by uniqueness. Contour shifting fixes the normalization and the sign of the decay. Fixed dimension four; the slice-strip property is a hypothesis; the domain shrinks, and full_product_strip_control shows the original product strip cannot in general keep the slice bound. Fourier series have no entry.")

mod(A + "Distribution/GraphRestrictionDensity.lean",
    ["distribution"], ["schwartz-space"],
    "Every smooth compactly supported function on a real normed space is the restriction of a Schwartz function on one extra real coordinate to the graph of any continuous real function; a time cutoff equal to one on the support supplies the extension. Control: a genuinely nonlinear graph with a nonzero packet whose central value is preserved. The header calls it an ingredient for density of free-field mass-shell restrictions, but the file uses no field, representation or spectral assumption and proves no density theorem itself. The distribution entry mentions Schwartz test functions only in passing.")

mod(A + "Distribution/SchwartzCutoffApproximation.lean",
    ["distribution", "filter-tendsto"], ["schwartz-space"],
    "On a finite-dimensional real inner-product space (the standing hypothesis of the main statements; two helper lemmas omit it), multiplying a real-valued Schwartz function by dilations of one fixed smooth bump gives compactly supported cutoffs that converge to it in the full Schwartz topology, with a quantitative estimate in every Schwartz seminorm (one inverse-radius factor). Support is preserved for an arbitrary region, and compactly supported tests are eventually fixed exactly. An approximation statement about test functions only: no distribution is evaluated and no field enters.")

mod(A + "MargolusLevitinBound.lean",
    ["margolus-levitin", "quantum-speed-limit", "survival-probability", "measure-theory", "probability-expectation"], [],
    "For a probability measure on the energy axis supported on nonnegative energies with finite mean E, vanishing cosine and sine integrals at time tau (the real and imaginary parts of zero survival amplitude) give pi hbar / 2 <= E tau. The proof integrates the scalar inequality cos x >= 1 - (2/pi)(x + sin x) of Margolus and Levitin, section 2.1, equation (8); continuous and discrete spectra are both covered. Nothing is subtracted: energies are measured from zero and the support must lie in [0, infinity) almost everywhere, so for a spectrum starting above zero the bound is weaker than Margolus and Levitin's E - E_0 form unless the measure is first shifted to put the ground energy at zero; no shifted statement is in the file. A measure-level inequality: no Hilbert space or Hamiltonian is constructed here, and no orthogonalization bound is a premise. Control: the nonnegativity condition is necessary for the scalar estimate.")

mod(A + "Measure/GaussianTimeLocalization.lean",
    ["gaussian-measure", "measure-theory", "bochner-integral"], ["fourier-transform", "l2-function-space"],
    "Explicit estimates for the normalized one-dimensional Gaussian heat kernel of variance 2 epsilon: positivity and unit mass, tail bounds across a gap, a weighted Cauchy-Schwarz L^2 bound for Gaussian-dominated kernels, exponential suppression between separated measurable cutoffs in L^2, and the Fourier multiplier with the 2 pi convention explicit. Control: a compact smooth signal vanishing near zero has strictly positive Gaussian convolution there at every width, so smoothing destroys exact localization. Quantitative ingredients only; the header says the later unique-continuation estimate is not proved here. gaussian-measure fits only in its finite-dimensional sense: the Gaussian is a smoothing kernel, not a field measure.")

mod(A + "OrthogonalizingSpectralEvolution.lean",
    ["margolus-levitin", "quantum-speed-limit", "survival-probability", "one-parameter-unitary-group", "unitary-operator", "fundamental-constants"], ["l2-function-space"],
    "For any probability measure on nonnegative energies with finite first moment, multiplication by exp(-i t epsilon / hbar) on its complex L^2 space is a strongly continuous unitary group, and the survival overlap of the normalized constant vector is the measure's characteristic integral. Witness records zero overlap at time tau; the structure OrthogonalizingEvolution carries such a witness in joules and seconds, and margolus_levitin_action_lower_bound_axiom, a theorem that keeps its historical name for compatibility, proves E tau >= pi hbar / 2 from it. E is the measure's mean measured from zero (support in [0, infinity) almost everywhere; nothing is subtracted), whereas the margolus-levitin and quantum-speed-limit entries state the E - E_0 form; the field docstring's 'Mean energy above ground state' reading holds only after the measure is shifted to put the ground energy at zero, which nothing in the file enforces. The two-level measure saturates the bound for every positive energy. Only the first moment is finite, so the constant vector need not lie in the energy operator's domain; identifying a laboratory system with this model is a separate physical premise. Imports Axioms.MathLibDebt, where the counterexample to bare positivity is recorded; the declarations here carry assert_pure_kernel guards.")

mod(S + "BorelPVM4FunctionalCalculus.lean",
    ["pvm", "projection-valued-measure-form", "functional-calculus", "borel-sigma-algebra", "polarization-identity"], ["joint-spectral-measure"],
    "Given a joint Borel PVM on four real coordinates, a measurable standard-Borel code into the real line transports the existing scalar bounded calculus: bounded measurable symbols give bounded operators with the norm bound, multiplicativity, a change of variables under pushforward, compatibility with each coordinate marginal, and strong (not operator-norm) continuity in uniformly bounded pointwise-convergent symbols. Indicator symbols recover the original PVM on every Borel set, not only rectangles. Bounded symbols only; the joint PVM is an input, not constructed from commuting generators, and no all-sets extension is used.")

mod(S + "BorelPVM4SubspaceInvariance.lean",
    ["pvm", "borel-sigma-algebra", "orthogonal-projection", "hilbert-space"], ["invariant-subspace", "joint-spectral-measure"],
    "For a joint Borel PVM on four coordinates and a closed subspace, the Borel sets whose projections preserve the subspace form a sigma-algebra (complements by additivity, intersections by the product law, countable unions by disjointification and strong convergence). Coordinate slabs generate the product Borel sigma-algebra, so invariance under the coordinate marginal projections gives invariance under every joint projection. No full joint invariance, spectral support or generator relation is assumed. Control: an atomic example on C^2 with a proper nonzero invariant axis; the file makes no continuous-spectrum or free-field claim.")

mod(S + "BorelPVMIsometricCompression.lean",
    ["pvm", "orthogonal-projection", "adjoint-operator", "functional-calculus", "one-parameter-unitary-group"], ["invariant-subspace"],
    "An isometric embedding whose range is invariant under every ambient joint Borel projection pulls the PVM back to the completed source Hilbert space; projections, coordinate scalar measures, the bounded measurable calculus and the coordinate spectral evolutions intertwine exactly with the ambient ones. Range invariance is an explicit premise, and the header says it is not established for any Fock realization. Controls: a proper non-surjective embedding, and a noninvariant compression that destroys idempotence.")

mod(S + "DirectSumBorelCalculus.lean",
    ["hilbert-direct-sum", "functional-calculus", "pvm", "one-parameter-unitary-group", "bochner-integral"], [],
    "On the Hilbert direct sum of sectors carrying Borel PVMs, the scalar measure of a state is the sum of its sector measures (no countability restriction on sectors), and the full bounded Borel calculus equals the explicit coordinatewise sector operator. In particular the Stone exponential of the sum is the sector time evolution, and a one-sector state evolves by that sector's dynamics at every time. Bounded symbols; the sector PVMs are inputs.")

mod(S + "DirectSumBorelPVM.lean",
    ["hilbert-direct-sum", "pvm", "orthogonal-projection", "projection-valued-measure-form", "tsum-summable"], [],
    "Coordinatewise orthogonal projections of a family of Borel PVMs define a Borel PVM on the l^2 direct sum; strong countable additivity is proved by dominated convergence of squared coordinate errors, since pointwise convergence alone is not enough. Scalar marginals sum over sectors, including states with infinitely many nonzero sectors. General Hilbert sectors: the header's particle-sector reading is an intended use, not a Fock-space construction in this file.")

mod(U + "BorelPVMBridge.lean",
    ["pvm", "projection-valued-measure-form", "functional-calculus", "polarization-identity", "spectral-gap"], ["contraction-semigroup"],
    "Restricting a legacy all-sets ProjectionValuedMeasure to BorelPVM preserves its scalar and off-diagonal measures, polarized integrals and step approximations; pushforward has identity and composition laws. Diagonal real-symbol spectral integrals are real, nonnegative, monotone and norm-bounded. For PVMs supported in [0, infinity) the Laplace symbol exp(-t lambda) is a contraction for t >= 0, and support in [Delta, infinity) gives exp(-t Delta) decay. The support condition (SupportedOnIci) is a hypothesis, not a derived spectral gap; for Delta > 0 it describes a vacuum-subtracted sector, since a zero-energy vacuum carries weight at zero. Atomic control: the Dirac PVM.")

mod(U + "BorelPVMInvariantSubspace.lean",
    ["one-parameter-unitary-group", "stones-theorem", "pvm", "orthogonal-projection", "spectral-theorem"], ["invariant-subspace"],
    "A closed complex subspace invariant under the spectral exponential at every real time is reducing (negative times give adjoint invariance), so its orthogonal projection commutes with the evolution, with the Stone generator, and, by spectral uniqueness, with every Borel spectral projection. The zero Hilbert space is included; no projection invariance, physical model or all-sets spectral-measure axiom is assumed. Controls: a proper axis in C^2 preserved by a nonconstant single-atom phase that is not the identity.")

mod(U + "CyclicCovariance.lean",
    ["continuous-linear-map", "dense-domain-set", "operator-domain", "group-representation"], ["cyclic-vector"],
    "Fields are arbitrary maps preserving a common set D. Two continuous linear maps that agree on a distinguished vector and intertwine the same field relabelling agree on every finite field word, hence on its span, hence everywhere when the span is dense. Consequence: covariance, invariance of the distinguished vector and cyclicity force the homomorphism law U(gh) = U(g)U(h) for a family of bounded maps, given only multiplicativity of the label action. Cyclicity is an explicit premise, not a property asserted of any quantum field. Controls on C^2 show intertwining and cyclicity are each needed.")

mod(U + "JointBorelRectangles.lean",
    ["pvm", "orthogonal-projection", "borel-sigma-algebra", "measure-theory"], ["joint-spectral-measure"],
    "For finitely many Borel PVMs whose projections commute across coordinates, the product over a measurable rectangle is an orthogonal projection independent of ordering; it obeys the intersection law and strong countable additivity in each coordinate separately, and its scalar mass is dominated by every marginal. The header states this is only the rectangle layer: no extension to arbitrary Borel subsets of the product is asserted, and separate countable additivity is not treated as a constructed joint measure. Control: commuting coordinates can be correlated, so rectangle mass need not factor into marginals.")

mod(U + "MeasurableMapPVMOnL2.lean",
    ["pvm", "diagonal-operator", "orthogonal-projection", "functional-calculus", "borel-sigma-algebra"], ["l2-function-space"],
    "Multiplication by measurable indicators is an orthogonal projection on L^2 of an arbitrary, possibly infinite, measure, with strong countable additivity by dominated convergence. Pulling Borel sets back through a measurable real or four-component map gives a Borel PVM (borelPVM, borelPVM4); its bounded Borel calculus is pointwise multiplication and its spectral exponential is the positive-frequency phase. Ambient multiplication model only: the header says no Fock subspace or specified generator is tied in. Controls: a continuous-spectrum example where singletons have zero projection, and a moved two-frequency state.")

mod(U + "PhaseMultiplicationOnL2.lean",
    ["one-parameter-unitary-group", "unitary-operator", "diagonal-operator", "measure-theory"], ["fourier-transform", "l2-function-space"],
    "Multiplication by exp(i t omega(x)) for a real measurable, possibly unbounded, frequency omega is an isometric, strongly continuous additive group on L^2 of an arbitrary measure, by dominated convergence against the squared input. Representative-level bridges and a multi-parameter version are included, and, in one lemma posed on a finite-dimensional real inner-product space, the inverse Fourier transform sends a spatial translation to the positive phase. No finite measure, bounded frequency or Stone identification is assumed. Control: frequencies 0 and 1 move a nonzero vector at time pi.")

mod(U + "UnitaryBorelConjugation.lean",
    ["unitary-operator", "pvm", "spectral-theorem", "stones-theorem", "one-parameter-unitary-group", "operator-domain"], ["joint-spectral-measure"],
    "Conjugating a represented Borel spectral measure by a unitary that preserves the operator graph in both directions preserves the representation, so by spectral uniqueness every spectral projection commutes with that unitary. A bounded intertwiner of a strongly continuous unitary group intertwines its Stone generator through the difference quotient. Together: commuting unitary groups have commuting Borel spectral projections (strong commutation). The header calls this support for a finite joint spectral theorem; it neither constructs the joint measure nor retires the free-field joint-measure axiom. Controls: a non-involutive unitary is allowed, and a coordinate swap shows unitarity alone does not fix projections.")

mod(U + "WeightedPhaseWeakMixing.lean",
    ["measure-theory", "bochner-integral", "filter-tendsto", "diagonal-operator"], ["fourier-transform", "l2-function-space"],
    "On a finite-dimensional real inner-product space with its volume (Lebesgue) measure, for a measurable density finite almost everywhere (it may vanish, and the weighted measure may be infinite), every matrix coefficient <f, U_t g> of the phase multiplier exp(2 pi i t <x, e>), e nonzero, tends to zero as t -> infinity. The coefficient is identified with the Fourier transform of a genuinely integrable function and Riemann-Lebesgue applies, without relying on the zero value of non-integrable Bochner integrals. Decay of all matrix coefficients is mixing, which implies the weak mixing in the file name. Control: a zero frequency fixes every vector. No spectral or quantum-field assumption.")

mod(F + "BundleAtlasBridge.lean",
    ["principal-bundle", "gauge-connection", "horizontal-lift", "su-n"], [],
    "A connection on a locally trivial unitary(A)-bundle over a real normed base is given chartwise by skew-adjoint local potentials obeying the inhomogeneous gauge law against the bundle's own transitions (BundleConnection). Star chart coordinates turn it into a NormedTransportAtlas, so existence and uniqueness of P-valued horizontal lifts on compact intervals transfer from the atlas theorem; lifts are continuous and right-equivariant. These are corrected counterparts of the legacy horizontalLift pair, explicitly not proofs of the legacy statements. Scope: real normed base, not a manifold; real-analytic transitions; C^1 paths. Witness: a globally trivial R^4 x SU(2) bundle with two frame-twisted charts and a nonconstant transition; a mutant control shows the unstarred coordinate has no left transition law.")

mod(F + "NormedAtlasHolonomy.lean",
    ["parallel-transport", "holonomy", "horizontal-lift", "gauge-connection", "su-n", "group"], [],
    "On a normed-base transport atlas with structure group unitary(A), parallel transport is the endpoint of the unique horizontal lift: the identity along constant paths, right-equivariant, and left multiplication by one unitary when read in a chart. Holonomies of piecewise-C^1 loop chains at a point, read in one chart, form a subgroup of unitary(A), anti-multiplicative in travel order. Control: a constant non-commuting su(2)-valued form on R^2 has holonomy -1 around the pi/2 x pi/2 square; mutant: the left action read in a chart is chart-dependent. The header states what is not shown: closedness, Lie-subgroup structure, chart independence up to conjugation, any curvature relation (Ambrose-Singer), or closing the legacy markers (open decision s920-horizontal-lift-restatement). Real normed base, not a manifold.")

mod(F + "NormedAtlasLegacyShape.lean",
    ["horizontal-lift", "parallel-transport", "su-n", "matrix", "unitary-operator"], [],
    "States the legacy horizontal-lift pair in its shape (fix the bundle, quantify over every path) on the corrected normed-atlas types, as the two halves of existsUnique_horizontal under a bundle-level cover, with constant-path consumers. Instantiates the structure-group carrier on n x n complex matrices with the L^2 operator norm for every finite n, and builds an su(2) four-form over R^4 whose chart-level lift stays in SU(2). Mutants: with an empty-chart atlas, uniqueness and the constant-path theorem fail; horizontality discriminates sections; a horizontal section over a nonconstant path is not constant. It does not prove, close or re-point the legacy markers (open decision s920-horizontal-lift-restatement); real normed base, not a manifold; no atlas with n >= 3 is built.")

mod(F + "SmoothHorizontalLift.lean",
    ["horizontal-lift", "matrix", "su-n", "deriv-fderiv", "trace"], ["contraction-semigroup"],
    "Choice-free pointwise-derivative specification of matrix horizontal lifts, gamma'(t) = -A(t) gamma(t) on n x n complex matrices, with C^1 regularity when A is continuous; uniqueness via a left-invertible dual frame and, for skew-Hermitian A, via conservation of the Gram matrix and Frobenius norm (trace form). Constant and time-varying su(2) connections give C^1 SU(2) witnesses. A separate section types Euclidean semigroups on nonnegative times and refutes the junk totalization to all of R (S(t) = 1 for t < 0) with the scalar mass semigroup exp(-m tau), m > 0. Single-chart ODE: no bundle, atlas or gluing.")

mod("PhysProof/Axioms/LiveAxiomInventory.lean",
    ["formal-proof-axiom", "axiom-debt", "mathlib-debt", "axiom-closure", "declaration", "candor-degenerate-witness"],
    ["axiom-census", "compiler-trust-tier"],
    "A hand-typed ledger of the 91 live project axiom names at base, split into 14 active Mathlib-debt, 57 active frontier-research and 20 unlisted items (five category sublists), with kernel proofs of exact lengths, Nodup, pairwise disjointness, and where the 9 degenerate-statement register entries sit (4 Mathlib-debt, 5 unlisted). It defines elaborators comparing the ledger with axiom constants declared in PhysProof modules: the in-module check sees no project axiom at this layer, and the two-sided comparison runs in the root PhysProof.lean (assert_live_axiom_inventory_matches_env). Generated native-evaluation axioms are excluded by a shape test. It counts declared axioms, not any theorem's axiom closure. It imports Util.AssertNativeCount, so scripts/detect-kernel-trust-extension.py (corpus mode over the base tree) tiers it compiler-trusted-transitive.")

mod("PhysProof/CategoryTheory/StacksCoreSpectralSequence.lean",
    ["category-functor", "lean-attribute", "kernel-pure", "citation"], ["spectral-sequence", "stacks-project-tag"],
    "Port of AxiomMath/Stacks homological-algebra files (Apache-2.0, pinned upstream commits): double complexes and their equivalence with Mathlib's bicomplexes (Stacks 012Y), ungraded spectral sequences in an abelian category (011N), and exact couples with the derived couple and derivation endofunctor (011Q, 011R). Declarations carry @[phys_tier kernel_pure] and @[lit_ref] attributes from Util.PhysTagAttribute. General abelian-category algebra: no sheaf, cohomology of a space or physical model appears, so sheaf-cohomology is not claimed. Spectral sequences and exact couples have no entry.")

mod("PhysProof/Topology/StacksCoreCover.lean",
    ["interval-topology", "lean-attribute", "kernel-pure", "citation"], ["open-cover-compactness", "stacks-project-tag"],
    "Port of AxiomMath/Stacks topology files: index-preserving shrinking of an open cover of a compact Hausdorff space with closure(V i) inside U i (Stacks 09UV), refinement of an open cover by basis elements (004Q), a basis generated by a collection closed under local refinement (0D5P), and pushforward of compact open neighbourhood bases along continuous open surjections (with 0068); four Mathlib declarations are only registered under tags 005N, 08ZZ, 0BDS and 005D. Attributes from Util.PhysTagAttribute; verify_phys_tier_kernel_pure and assert_pure_kernel guards. The header motivates bundle trivializations, but no bundle or gauge object appears. interval-topology covers open, closed and closure only.")

mod("PhysProof/Util/AssertNativeCount.lean",
    ["native-decide", "tactic-decide", "axiom-closure", "check-eval-print", "formal-proof-axiom"], ["compiler-trust-tier"],
    "Defines assert_native_axiom_count foo = N, which fails the build unless foo's collected axioms are exactly N axioms of the generated native-evaluation shape (<decl>._native.<native_decide|decide|bv_decide>.ax_..., type a closed Bool equal to true) plus at most propext, Classical.choice and Quot.sound. Limits stated in source: the shape test cannot tell a hand-written axiom of the same shape from a generated one, and collectAxioms reads imported axiom tables that can drop an axiom. Proves no theorem. Its shape test names bv_decide as a Name literal (line 60); the kernel-trust detector, run in corpus mode over the base tree, counts that token as an escape site and tiers the module compiler-trusted-direct, although the module runs no native evaluation.")

mod("PhysProof/Util/HeadlineScope.lean",
    ["axiom-closure", "declaration", "sorry-keyword", "native-decide", "pillar", "witness-depth", "conditional-form"], ["headline-scope-grade"],
    "Defines the headline_scope command and its environment extension: one ledger line per declaration with pillar, named source result, a reviewer-supplied grade from a closed vocabulary of eight (whole, more_general, clauses, special_case, conditional_on, toy_model, statement_only, refutes) and an axiom list. The build checks that the declaration exists, that the listed non-standard axioms equal its kernel closure exactly (sorryAx and generated native_decide axioms included), that whole and more_general carry no axiom and statement_only carries sorryAx, and that each declaration has at most one line. Proves no theorem, and its header states the limit: the grade is not checked, and an empty axiom list measures the proof, not the statement.")

mod("PhysProof/Util/PhysTagAttribute.lean",
    ["lean-attribute", "kernel-pure", "axiom-closure", "citation"], ["stacks-project-tag"],
    "Adapted from AxiomMath/Stacks attribute code (Apache-2.0): three persistent environment extensions. @[phys_tier kernel_pure | frontier] with verify_phys_tier_kernel_pure, which fails when a kernel_pure-tagged declaration of the current file rests on anything beyond propext, Classical.choice and Quot.sound; @[phys_tag] validating PP-xxxx tags, distinct from four-character Stacks tags; and @[lit_ref] structured locators (STACKS, EGA, SGA, YM, GJ, OS, SW, ITFROMBIT, AWARENESS, ELEPHANT) with a 24-character clause comment. The tier check measures axiom closure; a lit_ref records a claimed source locator and does not check that the declaration states that source result. At base it is used by the two StacksCore ports and the root file.")

mod("PhysProof/Validation/HeadlineScopeLedger.lean",
    ["pillar", "axiom-closure", "kernel-pure", "conditional-form", "witness-depth", "proof-kind"], ["headline-scope-grade", "label-fidelity"],
    "Twenty-six headline_scope lines, one per headline theorem in docs/pillar-criteria.json, three #guard_msgs negative controls and a count pin of 26. At base (recounted from source): 20 toy_model, 5 clauses, 1 conditional_on, none whole or more_general; 17 footprints are standard-axioms-only and 9 list project axioms. The build checks the footprints exactly; the grades come from two AI review passes on 2026-11-12 at fb89bb28c, the lower grade kept on disagreement, with no human review. Its header notes that toy_model covers both substantive results about stand-in objects and statements true for trivial reasons, and that five lines with project axioms have proof kind genuine in .sorry-db. The kernel-trust detector (corpus mode over the base tree) tiers it compiler-trusted-transitive: an escape token is reachable through its imports.")

mod("PhysProof/Validation/StacksLabelFidelityTest.lean",
    ["measurement-struct", "testable-prediction-class", "falsifier", "vericoding", "extractable-fraction", "citation"],
    ["label-fidelity", "inter-rater-agreement", "stacks-project-tag"],
    "Records as exact-count Measurement values a two-pass AI review of 32 hash-sampled @[stacks] tag labels in AxiomMath/Stacks at 5ed82d14: in the unreviewed StacksFrontier tier both passes found 5 of 24 labels claiming more of their tag than the declaration proves (one pass found a sixth); in the human-reviewed StacksCore tier neither found any among 8. Also records the tiers' line counts (37,374 reviewed, 18,018,675 unreviewed), a Cohen-kappa agreement computation, bracket theorems, a TestablePrediction reusing VericodingTest's 5 to 50 percent band and a Popper-form falsifier, all by norm_num on recorded literals. The instrument is the project's own AI review, not ground truth; no Stacks code was compiled or imported, so kernel acceptance there is Axiom Math's claim.")

# ---------------------------------------------------------------- domain and documents
DOMAINS = {
    "PhysProof/Analysis/CStarAlgebra": {
        "terms": ["unitary-operator", "self-adjoint-operator", "operator-exponential", "star-ring", "continuous-linear-map"],
        "scope": "Unital C-star algebra facts: every element is a sum of four exponential unitaries with coefficients bounded by its norm, and the bounded operator exponential converges strongly under a uniform norm bound. No logarithm of an arbitrary unitary, no unitary-group connectedness and no norm convergence is assumed; the glossary has no C-star algebra entry yet.",
    }
}
DOCUMENTS = {
    "docs/AGENT-MAILBOX.md": {
        "terms": ["coordination-integrator", "path-claim", "worktree-isolation", "verification-receipt", "provenance"],
        "scope": "Bounded peer messages between seats; queued, queue-accepted, offered and acknowledged are separate evidence states, none of which shows requested work was completed, verified, integrated or published. Routes do not authenticate identity, message text grants no permission, claim or integrator role, and the dated 2026-10-30 deployment is historical, not current status.",
    },
    "docs/ATLAS-COMPRESSION.md": {
        "terms": ["proof-atlas", "verification-receipt", "reproducibility"],
        "scope": "Lossless PATL v2 byte-plane encoding, its CRC and version checks, the 1 MiB gzip transport budget and the deploy and live-publication ordering of the Proof Atlas bundle. Encoding fidelity, source freshness and live publication are separate gates; no nodes, edges or coordinates are dropped.",
    },
    "docs/PROOF-EVIDENCE.md": {
        "terms": ["axiom-closure", "kernel-pure", "kernel-replay", "verification-receipt", "proof-kind", "source-revision", "provenance", "coordination-integrator", "native-decide", "sorry-keyword", "mutation-testing", "witness-depth", "exfalso"],
        "scope": "Separate evidence states for a proof claim: compilation, environment replay, strict selected-kernel acceptance, statement review, empirical calibration and public retrieval. An unknown or failed state is never promoted by a different check; a selected closure certificate covers only its closure, and admission checks evidence consistency, not who ran it.",
    },
}

DOMAIN_OBSERVATIONS = [
    {"record": "PhysProof/CategoryTheory", "observation": "Scope reads 'Cech-style gluing and cohomological bookkeeping'; StacksCoreSpectralSequence adds general homological algebra (double complexes, spectral sequences, exact couples). Advisory only: the existing terms still fit, a scope sentence could name the new material."},
    {"record": "PhysProof/Topology", "observation": "Scope reads 'Topological covering and fundamental-group presentation ingredients'; StacksCoreCover's open-cover shrinking and basis refinement fit 'covering'. No change required."},
    {"record": "PhysProof/Analysis/SpectralTheory and PhysProof/Analysis/UnboundedOperator", "observation": "Existing terms (spectral-theorem, pvm, functional-calculus, stones-theorem) fit; neither record mentions joint (several-operator) spectral measures, now the bulk of the new modules. Advisory."},
]

# ---------------------------------------------------------------- build + validate
rows, bad = [], []
for path, req, miss, rat in M:
    raw = base_bytes(path)
    for t in req:
        if t not in ids: bad.append((path, t))
    for t in miss:
        if t not in MISSING_IDS: bad.append((path, "missing:" + t))
    rows.append({"path": path, "sha256": hashlib.sha256(raw).hexdigest(), "lines": raw.count(b"\n"),
                 "required_concepts": req, "missing_concepts": miss, "coverage_rationale": rat})
for rec in list(DOMAINS.values()) + list(DOCUMENTS.values()):
    for t in rec["terms"]:
        if t not in ids: bad.append(("record", t))
doc_hashes = {p: hashlib.sha256(base_bytes(p)).hexdigest() for p in DOCUMENTS}
assert not bad, bad
assert len(rows) == 36 and len({r["path"] for r in rows}) == 36

for m in MISSING:
    m["needed_by"] = sorted([r["path"] for r in rows if m["proposed_id"] in r["missing_concepts"]])
docs_need = {"seat-mailbox": ["docs/AGENT-MAILBOX.md"], "evidence-admission": ["docs/PROOF-EVIDENCE.md"],
             "atlas-binary-encoding": ["docs/ATLAS-COMPRESSION.md"], "c-star-algebra": ["PhysProof/Analysis/CStarAlgebra (domain record)"]}
for m in MISSING:
    m["needed_by"] += docs_need.get(m["proposed_id"], [])
    assert m["needed_by"], m["proposed_id"]

from collections import Counter
by_dir = Counter()
for r in rows:
    p = r["path"].split("/")
    key = "/".join(p[:3]) if p[1] in ("Analysis", "Geometry") and len(p) > 3 else "/".join(p[:2])
    by_dir[key] += 1
used = Counter(t for r in rows for t in r["required_concepts"])
summary = {
    "modules_reviewed": len(rows),
    "modules_by_directory": dict(sorted(by_dir.items())),
    "source_domain_records": len(DOMAINS),
    "document_records": len(DOCUMENTS),
    "hard_findings_addressed": len(rows) + len(DOMAINS) + len(DOCUMENTS),
    "required_concept_mentions": sum(used.values()),
    "distinct_existing_concepts_used": len(used),
    "most_used_concepts": dict(used.most_common(8)),
    "modules_with_missing_concepts": sum(1 for r in rows if r["missing_concepts"]),
    "modules_fully_covered_by_existing_entries": sum(1 for r in rows if not r["missing_concepts"]),
    "missing_concepts": len(MISSING),
    "missing_concepts_by_priority": dict(Counter(m["priority"] for m in MISSING)),
    "required_concepts_per_module": {"min": min(len(r["required_concepts"]) for r in rows),
                                      "max": max(len(r["required_concepts"]) for r in rows)},
}

out = {
    "schema_version": 1,
    "recorded_at": datetime.now(timezone.utc).isoformat(timespec="seconds"),
    "session_id": "1061",
    "investigation_id": "claude-glossary-review-analysis-misc-2026-11-15",
    "author": "Claude Code worker (Opus 5.5)",
    "base_revision": BASE,
    "shard": "analysis-misc",
    "scope": ("Coverage review of the 36 modules under PhysProof/Analysis, PhysProof/Geometry/FiberBundle, "
              "PhysProof/CategoryTheory, PhysProof/Topology, PhysProof/Axioms, PhysProof/Util and PhysProof/Validation that "
              "check-glossary-coverage.py reports as new-module-review at base, plus the unmapped PhysProof/Analysis/CStarAlgebra "
              "domain and the three unmapped manuals. Each rationale was written from the module header and its main statements, "
              "read at the base revision. This records vocabulary requirements; it is not a build, a kernel replay, an axiom census "
              "or a source review of any glossary entry, and it edits no dashboard data."),
    "baseline": {
        "checker": "python3 scripts/check-glossary-coverage.py --json, run read-only in the main checkout at the base revision",
        "entries": len(ids),
        "hard_findings": 408,
        "hard_findings_by_code": {"new-module-review": 400, "unmapped-domain": 5, "unmapped-document": 3},
        "shard_hard_findings": 40,
        "note": "In the sparse worker worktree the same checker reports 3532 hard findings, 3124 of them invalid-review-evidence, because META/ review evidence is absent from that checkout; the coverage counts agree.",
        "input_identity": ("Two of the checker's three hashed inputs (input_sha256: the coverage map and the entries file) and the checker "
                           "script itself are byte-identical to base in the main checkout. The third hashed input, "
                           "dashboard/src/html/glossary.js, differs in main's uncommitted working "
                           "tree (sha256 4a8443fb... against 29458990... at base). It does not affect the coverage findings: analyze() passes "
                           "only the map, the entry ids, the inventory and the root to audit_mapping, and glossary.js feeds only the generated-id "
                           "drift and UI-link checks (generated_id_drift is [] on main). The base-identical worker worktree, where glossary.js "
                           "is the base blob, reports the same 400/5/3 coverage findings."),
    },
    "new_modules": rows,
    "source_domains": DOMAINS,
    "documents": DOCUMENTS,
    "document_sha256_at_base": doc_hashes,
    "missing_concepts": MISSING,
    "domain_record_observations": DOMAIN_OBSERVATIONS,
    "summary": summary,
    "integration": {
        "coverage_map_changes": [
            "append the 36 new_modules[].path values to module_inventory",
            "add source_domains['PhysProof/Analysis/CStarAlgebra'] as recorded here, reconciled with the sibling proposal named in reconcile_with",
            "add the three documents records exactly as recorded here",
        ],
        "verified_effect": "Merging these records into a copy of the base coverage map and re-running audit_mapping removes exactly the 40 shard findings (408 -> 368) and introduces no missing-required-concept error; see the receipt controls.",
        "not_done": ("No glossary entry is added for any missing concept; that is an editorial decision for the glossary owner. "
                     "The CStarAlgebra domain record is not yet reconciled with the sibling branch's proposal for the same key; "
                     "reconcile_with says how."),
        "reconcile_with": [
            {"branch": "claude/glossary-missing-concept-entries-2026-11-15",
             "file": "META/glossary-new-concepts-2026-11-15/coverage-proposals.json",
             "observed_at": "c402a57709bbe3bb9cc9fc46067e7097abc84fb2",
             "overlap": ("That sibling proposes its own source_domains['PhysProof/Analysis/CStarAlgebra'] record (terms c-star-algebra, "
                         "unitary-operator, self-adjoint-operator, operator-exponential; a different scope sentence) and entries for "
                         "c-star-algebra and schwartz-space, the same ids proposed here. Its status line asks the integrator to prefer a "
                         "shard worker's record for the same path and add only the new ids that fit."),
             "instruction": ("Add one CStarAlgebra record, not two. Use this shard's record; if the c-star-algebra entry lands first, "
                             "add that id to its terms and keep this record's stated limits (no logarithm of an arbitrary unitary, no "
                             "unitary-group connectedness, no norm convergence), adding the sibling's 'no von Neumann closure or "
                             "representation theorem' clause if wanted. Rows here that list c-star-algebra or schwartz-space under "
                             "missing_concepts can then move them to required_concepts.")},
        ],
    },
}
json.dump(out, open(OUT, "w"), indent=1, ensure_ascii=False)
open(OUT, "a").write("\n")
print(json.dumps(summary, indent=1))
