#!/usr/bin/env python3
"""Author six new glossary entry fragments and their version-2 review receipts.

Run from the worktree root:  python3 META/glossary-new-concepts-2026-11-15/author-entries.py

Every local source is read from Git at BASE (not the working tree), its SHA-256 is
recorded, and every cited declaration is located by line in that exact content; a
missing declaration aborts the run. External URLs are recorded with the date they
were fetched in this review (2026-11-15). Outputs:

  reviews/<id>.json   authored review receipt (immutable once hashed)
  entries/<id>.json   insert-ready entry for dashboard/src/data/glossary-entries.json,
                      carrying the schema_version 2 binding to its receipt

The binding fields follow scripts/check-glossary-coverage.py (review_freshness).
"""
from __future__ import annotations

import hashlib
import json
import re
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
WORKTREE = HERE.parent.parent
OUT_REL = "META/glossary-new-concepts-2026-11-15"
BASE = "b5e30e24cb742c50eb70d94afa2e16f18c66271c"
DATE = "2026-11-15"
MATHLIB = "9d581dfff2e41de989072ea63abf3daf69311520"
RAW = f"https://raw.githubusercontent.com/leanprover-community/mathlib4/{MATHLIB}/"

SCOPE = ("Direct inspection of the cited local definitions, theorem statements and module headers "
         "at the recorded revision, plus the external pages fetched on 2026-11-15 for the general "
         "definition. The review checks the glossary wording against those sources; it is not a new "
         "kernel replay, compiler run, axiom census or independent confirmation of imported dependencies.")
EDITORIAL = ("Definition, visible scope paragraphs, example, analogy and explicit matching phrases reviewed "
             "together for overclaim, stale status and collisions with existing vocabulary; formal results "
             "kept separate from the general concept and from open targets.")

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
    """Compact file names for the visible reference line (full paths stay in source_references).

    The reader popup shows every non-intuition paragraph, so the line names files by their leaf,
    adding the parent directory when the leaf is not unique in PhysProof/ at BASE or the parent is
    the TubeDensity family (whose leaves are generic words)."""
    if not _leaves:
        listing = subprocess.run(["git", "-C", str(WORKTREE), "ls-tree", "-r", "--name-only", BASE, "PhysProof"],
                                 check=True, capture_output=True, text=True).stdout.split()
        _leaves.extend(path.rsplit("/", 1)[-1] for path in listing)

    def short(p: str) -> str:
        parts = p.split("/")
        keep_parent = _leaves.count(parts[-1]) != 1 or parts[-2] == "TubeDensity"
        return "/".join(parts[-2:]) if keep_parent else parts[-1]
    return ", ".join(f"<code>{short(p)}</code>" for p in paths)


def link(url: str, label: str) -> str:
    return f'<a href="{url}" target="_blank" rel="noopener">{label}</a>'


def details(id: str, text: str) -> str:
    return (f'<!--P:{id}--><details><summary>Intuition and limits</summary><div class="plain">'
            f'<p class="plain-text">{text}</p></div></details><!--/P-->')


# --------------------------------------------------------------------------- entries

HK = "PhysProof/Physics/QFT/HKClustering/"
WIKI_CLUSTER = "https://en.wikipedia.org/wiki/Cluster_decomposition"
WIKI_CSTAR = "https://en.wikipedia.org/wiki/C*-algebra"
WIKI_SCHWARTZ = "https://en.wikipedia.org/wiki/Schwartz_space"
WIKI_TUBE = "https://en.wikipedia.org/wiki/Tube_domain"
WIKI_WIGHTMAN = "https://en.wikipedia.org/wiki/Wightman_axioms"
WIKI_E8 = "https://en.wikipedia.org/wiki/E8_(mathematics)"
WIKI_QEC = "https://en.wikipedia.org/wiki/Quantum_error_correction"
ML_CSTAR = RAW + "Mathlib/Analysis/CStarAlgebra/Classes.lean"
ML_SCHWARTZ = RAW + "Mathlib/Analysis/Distribution/SchwartzSpace/Basic.lean"
ML_ROOT = RAW + "Mathlib/LinearAlgebra/RootSystem/Defs.lean"

ENTRIES = []

# 1 ------------------------------------------------------------------ clustering
src = [HK + "Commutation.lean", HK + "Fredenhagen.lean", HK + "Separation.lean",
       "PhysProof/Physics/QFT/Axioms/HaagKastler.lean",
       "PhysProof/Physics/QFT/FreeField/TubeDensity/Refutation.lean",
       "PhysProof/Physics/QFT/Axioms/SchwartzOSTheory.lean",
       "PhysProof/Targets/GridThreeBoxClusterControls.lean"]
ENTRIES.append(dict(
    id="clustering-of-correlations",
    title="Clustering of correlations (cluster property)",
    category={"id": "sec-physics", "title": "Physics"},
    aliases=["cluster decomposition", "decay of correlations", "truncated correlation decay"],
    match_terms=["cluster property", "cluster properties", "cluster decomposition property",
                 "cluster decomposition principle", "clustering of correlations",
                 "exponential clustering", "commutation clustering"],
    code_terms=["HasCommutationClustering"],
    html=(
        '<p class="entry-definition">A state has the <strong>cluster property</strong> when the truncated '
        r'(connected) correlation $\omega(A\,\alpha_x(B))-\omega(A)\,\omega(B)$ of two observables tends to zero '
        r'as their separation $x$ grows. <strong>Exponential clustering</strong> asks for a bound $C\,e^{-\Delta r}$ '
        'at separation $r$; it is expected with a mass gap, while massless particles can give power-law decay.</p>\n'
        '<p class="entry-scope">It is not a <a href="#cluster-expansion">cluster expansion</a>, a series method '
        'that can prove such decay, and not the cluster states of the GridThreeBoxCluster modules.</p>\n'
        '<p class="entry-scope"><code>HKTheory.hasMassGap</code> is, despite its name, an exponential clustering '
        'bound in the spacelike interval between two regions, and it is false for the free massive scalar net at '
        'every rate (<code>free_scalar_not_hasMassGap</code>). <code>HasCommutationClustering</code> measures '
        r'separation instead by how long the time translates of one observable commute with the other; the free net '
        r'satisfies it exactly '
        r'for $0&lt;\Delta\le2\pi m$ (<code>hasCommutationClustering_iff</code>). The two are logically '
        'independent (<code>clustering_hasMassGap_independent</code>).</p>\n'
        '<p class="entry-scope"><code>fredenhagen_1985</code> proves Fredenhagen’s abstract theorem: a unit vacuum '
        r'spanning the zero-energy space, energy spectrum in $\{0\}\cup[m,\infty)$ with $m&gt;0$, and commutation of $B$ with the '
        r'time translates of $A$ for $|t|\le\tau$ bound their truncated correlation by $e^{-m\tau}$ times vector '
        'norms. It has no regions; deriving the interval from spacelike separation is a separate step. '
        '<code>SchwartzEuclideanTwoPoint</code> has a rate-free Euclidean cluster field.</p>\n'
        + details("clustering-of-correlations",
                  'Two far-apart experiments become statistically independent: learning one outcome tells you '
                  'less and less about the other as they separate, and exponential clustering says the leftover '
                  'dependence shrinks by a fixed factor per unit distance. The picture leaves out operator '
                  'ordering and the choice of separation measure, which is exactly where the formal predicates '
                  'differ. Fidelity: 80/100.') + '\n'
        f'<p class="entry-references">Source review: {code(*src)}; {link(WIKI_CLUSTER, "Cluster decomposition")}.</p>'
        '<p>Related: <a href="#mass-gap">mass gap</a> · <a href="#haag-kastler">Haag–Kastler net</a> '
        '· <a href="#correlation">connected correlation</a> · <a href="#spectral-gap">spectral gap</a>.</p>\n'),
    source_references=src,
    sources_evidence=[
        local(src[0], ["HasCommutationClustering", "commute_of_lab_collar", "hasCommutationClustering_iff"],
              "Definition of commutation clustering, its geometric feed from collars and the exact free-net "
              "rate range 0 < Delta <= 2 pi m."),
        local(src[1], ["GappedVacuum", "CommutesOnCollar", "fredenhagen_1985", "fredenhagen_1985_selfAdjoint"],
              "Abstract Fredenhagen theorem with its spectral, nondegeneracy and closed-interval commutation "
              "hypotheses and the exact geometric-mean prefactor; no regions."),
        local(src[2], ["scalar_hasMassGap", "scalar_not_clustering", "hasMassGap_not_imp_clustering",
                       "clustering_not_imp_hasMassGap", "clustering_hasMassGap_independent"],
              "Independence of hasMassGap and commutation clustering in both directions; the scalar example."),
        local(src[3], ["LocalAlgebraNet", "HKTheory", "HKTheory.hasMassGap"],
              "hasMassGap is a uniform exponential bound on truncated correlations under a pointwise "
              "spacelike-interval premise; the docstring records the free-net refutation as a known defect.",
              header=False),
        local(src[4], ["free_scalar_not_hasMassGap"],
              "Free massive scalar net fails hasMassGap for every mass and rate (guarded assert_pure_kernel in "
              "the source; not replayed in this review)."),
        local(src[5], ["SchwartzEuclideanTwoPoint", "field:cluster"],
              "Euclidean relative cluster decomposition field without a rate."),
        local(src[6], ["threeBoxClusterConfiguration", "threeBoxClusterState"],
              "The GridThreeBoxCluster family's 'cluster' is a fixed four-site entangled vector "
              "(0000 + 0011 + 1100 - 1111)/2 on the 3x3 grid (header: explicit vector and marginal calculation), "
              "not a statement about decay of correlations; cited only for the disambiguation clause."),
        web(WIKI_CLUSTER, "lead and correlation-function sections",
            "Factorization of vacuum expectation values at large separation; exponential falloff with a mass "
            "gap and possible power-law falloff with massless particles."),
    ],
    findings=("New entry. hasMassGap is described by its body (a clustering bound), not its name, and its "
              "refutation on the free net is stated. Commutation clustering, the abstract Fredenhagen theorem and "
              "the Euclidean cluster field are kept distinct. Bare 'cluster decomposition' and 'cluster theorem' "
              "are deliberately not match terms: the papers corpus uses '21-cluster decomposition' for a graph "
              "partition and journals use 'cluster theorems' for groups of theorems and for cluster-state results. "
              "Repair round: the clause separating this concept from the GridThreeBoxCluster states is now bound "
              "to GridThreeBoxClusterControls.lean, and the scope paragraphs were shortened for the reader popup "
              "(the scalar-net example folded into the independence sentence; the Fredenhagen prefactor stated as "
              "a geometric mean) with the hasMassGap refutation, the independence result and the no-regions "
              "limit of Fredenhagen's theorem all kept."),
))

# 2 ------------------------------------------------------------------ C*-algebra
src = ["PhysProof/Physics/QFT/Axioms/HaagKastler.lean",
       "PhysProof/Analysis/CStarAlgebra/FourExponentialDecomposition.lean"]
ENTRIES.append(dict(
    id="c-star-algebra",
    title="C*-algebra",
    category={"id": "sec-math", "title": "Mathematical foundations"},
    aliases=["C-star algebra", "C⋆-algebra", "operator algebra"],
    match_terms=["C*-algebra", "C*-algebras", "C⋆-algebra", "C⋆-algebras", "C-star algebra",
                 "C-star algebras"],
    code_terms=["CStarAlgebra", "NonUnitalCStarAlgebra"],
    html=(
        '<p class="entry-definition">A <strong>C*-algebra</strong> is a complex Banach algebra with an '
        r'involution $x\mapsto x^*$ (conjugate-linear, reversing products) satisfying the C*-identity '
        r'$\|x^*x\|=\|x\|^2$. Examples are the bounded operators on a <a href="#hilbert-space">Hilbert space</a> '
        'and their norm-closed *-subalgebras, and, in the commutative case, the continuous functions vanishing at '
        'infinity on a locally compact Hausdorff space. The Gelfand–Naimark theorem says every C*-algebra is '
        'isomorphic to a norm-closed *-subalgebra of the bounded operators on some Hilbert space.</p>\n'
        '<p class="entry-scope">PhysProof uses Mathlib’s <code>CStarAlgebra</code> and '
        '<code>NonUnitalCStarAlgebra</code> classes. A <a href="#haag-kastler">Haag–Kastler net</a> record gives '
        'each region a C*-algebra with star-homomorphisms into a global one, which need not be injective. Its '
        r'vacuum field asks only $\omega(1)=1$ and $\operatorname{Re}\,\omega(a^*a)\ge0$; a state also needs '
        r'$\omega(a^*a)$ to be real, so the field is weaker than positivity.</p>' '\n'
        '<p class="entry-scope"><code>exists_four_exponentials</code> proves that every element $x$ of a unital '
        r'C*-algebra is a sum $\sum_{i=1}^{4} c_i\,e^{ih_i}$ of four unitary exponentials of self-adjoint '
        r'elements $h_i$ of the same algebra, with $|c_i|\le\|x\|$, without taking the logarithm of an '
        'arbitrary unitary.</p>\n'
        + details("c-star-algebra",
                  'Think of every bounded measurement one could make on a quantum system, closed under sums, '
                  'products, adjoints and norm limits. The C*-identity ties the size of an element to the size of '
                  'its square x*x, which forces the norm to be determined by the algebra itself. The picture '
                  'omits non-unital algebras and the fact that the abstract algebra comes before any chosen '
                  'Hilbert space. Fidelity: 78/100.') + '\n'
        r'<p><strong>Example.</strong> The complex $n\times n$ matrices with conjugate transpose and the operator '
        'norm form a C*-algebra. With the Frobenius norm instead the C*-identity fails for '
        r'$n\ge2$: the identity matrix has $\|I^*I\|=\sqrt n$ but $\|I\|^2=n$.</p>' '\n'
        f'<p class="entry-references">Source review: {code(*src)}; {link(ML_CSTAR, "Mathlib CStarAlgebra/Classes.lean")}; '
        f'{link(WIKI_CSTAR, "C*-algebra")}.</p>'
        '<p>Related: <a href="#star-ring">StarRing</a> · <a href="#cfc">continuous functional calculus</a> '
        '· <a href="#bounded-unbounded-operator">bounded operator</a> · '
        '<a href="#haag-kastler">Haag–Kastler axioms</a>.</p>\n'),
    source_references=src,
    sources_evidence=[
        local(src[0], ["LocalAlgebraNet", "HKTheory", "field:vacuum_positive", "field:vacuum_normalized", "GNS_Hilbert"],
              "Each region and the global algebra carry CStarAlgebra instances; inclusions and embeddings are "
              "star-algebra homomorphisms with no injectivity field; vacuum_positive states only "
              "0 <= Re(vacuum (star a * a)), although its docstring also names Im = 0; GNS delegated to Mathlib.",
              header=False),
        local(src[1], ["norm_sub_one_lt_two", "exists_four_exponentials_ordered", "exists_four_exponentials",
                       "coefficient_sum_le", "negative_identity_control"],
              "Four-exponential decomposition with coefficient bound |c_i| <= ||x|| in any unital C*-algebra "
              "and the excluded-edge control at -1."),
        web(ML_CSTAR, "module docstring; class NonUnitalCStarAlgebra; class CStarAlgebra",
            "Mathlib's C*-algebra classes: complete normed (unital or non-unital) algebra over C with star and "
            "the C*-identity via CStarRing; same file as the local Mathlib checkout at lake-manifest revision."),
        web(WIKI_CSTAR, "lead, abstract characterization, commutative C*-algebras, states",
            "Abstract definition with the C*-identity, Gelfand-Naimark representation, C_0(X) examples."),
    ],
    findings=("New entry. General definition matches Mathlib's classes and the fetched reference; the Haag-Kastler "
              "usage is scoped to the actual record fields (no injectivity field; vacuum_positive constrains only the "
              "real part of vacuum (star a * a), which is weaker than positivity: on C^2 the continuous functional "
              "f -> (f1+f2)/2 + i(f1-f2)/2 has value 1 at 1 and nonnegative real part on every a*a, yet takes "
              "1/2 + i/2 at a*a for a = (1,0), so it is not a state; the docstring's Im = 0 clause is not in the "
              "field); the "
              "four-exponential theorem is quoted with its coefficient bound. Mathlib's expUnitary h is exp(i h), "
              "checked in Mathlib/Analysis/CStarAlgebra/Exponential.lean of the local checkout. "
              "Repair round (2026-11-15): the Haag-Kastler paragraph was shortened for the reader popup and the logarithm-chart "
              "remark dropped from the page (negative_identity_control stays in the evidence); the non-injective "
              "embeddings and the weak vacuum_positive field are still stated."),
))

# 3 ------------------------------------------------------------------ Schwartz space
src = ["PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean",
       "PhysProof/Physics/QFT/Axioms/SchwartzTestFunctions.lean",
       "PhysProof/Analysis/Distribution/SchwartzCutoffApproximation.lean"]
ENTRIES.append(dict(
    id="schwartz-space",
    title="Schwartz space (rapidly decreasing test functions)",
    category={"id": "sec-math", "title": "Mathematical foundations"},
    aliases=["rapidly decreasing functions", "Schwartz test functions", "test-function space"],
    match_terms=["Schwartz space", "Schwartz spaces", "Schwartz function", "Schwartz functions",
                 "Schwartz test function", "Schwartz test functions", "Schwartz class"],
    code_terms=["SchwartzMap", "SchwartzSpace4"],
    html=(
        r'<p class="entry-definition">The <strong>Schwartz space</strong> $\mathcal S(\mathbb R^n)$ consists of '
        'smooth functions that, together with all their derivatives, decay faster than every inverse power of '
        r'$|x|$: every seminorm $\sup_x |x|^k\,|D^j f(x)|$ is finite. These seminorms make it a complete '
        'metrizable locally convex space, the Fourier transform maps it onto itself, and its continuous dual is '
        'the space of tempered <a href="#distribution">distributions</a>.</p>\n'
        r'<p class="entry-scope">Mathlib’s <code>SchwartzMap E F</code> uses exactly this condition, '
        r'$\|x\|^k\,\|D^n f(x)\|\le C$ for all $k,n$, with the topology from those seminorms. PhysProof’s '
        'Wightman test-function type <code>SchwartzSpace4</code> is the real-valued Schwartz space on four real '
        r'coordinates, and the Osterwalder–Schrader test spaces <code>Test n</code> are real-valued Schwartz '
        r'functions on $4n$ coordinates. Complex-valued test functions therefore need an explicit bridge.</p>' '\n'
        '<p class="entry-scope"><code>tendsto_cutoff</code> proves that smooth compactly supported cutoffs of a '
        'real Schwartz function on a finite-dimensional real inner-product space converge to it in the full '
        'Schwartz topology, not only pointwise. Smoothness and integrability alone do not make a function '
        'Schwartz; every derivative must decay rapidly.</p>\n'
        + details("schwartz-space",
                  'A Schwartz function is a smooth bump whose tails, and the tails of all its slopes, vanish '
                  'faster than any polynomial grows, so pairing it with anything of polynomial growth gives a '
                  'finite answer. That is why such functions serve as probes for tempered distributions. The '
                  'picture says nothing about the topology, which is part of the definition. Fidelity: 85/100.')
        + '\n'
        r'<p><strong>Example.</strong> The Gaussian $e^{-|x|^2}$ is a Schwartz function. On $\mathbb R$, '
        r'$1/(1+x^2)$ is smooth and integrable but decays only like $x^{-2}$, so it is not.</p>' '\n'
        f'<p class="entry-references">Source review: {code(*src)}; '
        f'{link(ML_SCHWARTZ, "Mathlib SchwartzSpace/Basic.lean")}; {link(WIKI_SCHWARTZ, "Schwartz space")}.</p>'
        '<p>Related: <a href="#distribution">distribution theory</a> · <a href="#wightman">Wightman axioms</a> '
        '· <a href="#schwinger-functions">Schwinger functions</a>.</p>\n'),
    source_references=src,
    sources_evidence=[
        local(src[0], ["SchwartzSpace4"],
              "Wightman test functions are SchwartzMap (EuclideanSpace R (Fin 4)) R, real-valued.", header=False),
        local(src[1], ["Configuration", "Test", "Functional", "translate"],
              "OS test spaces are real-valued Schwartz functions on 4n coordinates with continuous functionals."),
        local(src[2], ["cutoff", "cutoff_compact", "seminorm_error_le", "tendsto_cutoff"],
              "Compact cutoffs converge in every Schwartz seminorm on a finite-dimensional real inner-product space."),
        web(ML_SCHWARTZ, "structure SchwartzMap (fields toFun, smooth', decay'); module summary on local convexity",
            "Mathlib definition: smooth, and for all k n there is C with ||x||^k ||iteratedFDeriv n f x|| <= C; "
            "locally convex topology from the seminorms."),
        web(WIKI_SCHWARTZ, "definition, topology, Fourier transform, tempered distributions",
            "Seminorm definition, Frechet topology, Fourier invariance, dual = tempered distributions."),
    ],
    findings=("New entry. General definition agrees with Mathlib's structure and the fetched reference. The "
              "real-valuedness of SchwartzSpace4 and Test n is stated because it constrains complex test functions. "
              "'Frechet space' is paraphrased as 'complete metrizable locally convex space' so the reader popup "
              "does not route it to the existing Frechet-derivative entry. Repair round (2026-11-15): wording unchanged; "
              "only the visible reference line now uses short file names."),
))

# 4 ------------------------------------------------------------------ forward tube
FT = "PhysProof/Physics/QFT/FreeField/FreeScalarFutureTubeCorrelation.lean"
src = [FT, "PhysProof/Physics/QFT/Axioms/CPTTheorem.lean",
       "PhysProof/Physics/QFT/FreeField/FreeScalarFiniteTubeGeometry.lean",
       "PhysProof/Physics/QFT/FreeField/TubeDensity/Reduction.lean"]
ENTRIES.append(dict(
    id="forward-tube",
    title="Forward tube (future tube)",
    category={"id": "sec-physics", "title": "Physics"},
    aliases=["future tube", "tube domain", "complexified spacetime"],
    match_terms=["forward tube", "forward tubes", "future tube", "future tubes"],
    code_terms=["futureTube", "WightmanForwardTubeProperty"],
    html=(
        '<p class="entry-definition">The <strong>forward tube</strong> (future tube) of one spacetime variable '
        r'is the set of complex points $z=x+iy$ whose imaginary part lies in the open forward '
        r'light cone, $y^0&gt;|\vec y|$; for example $(i,0,0,0)$, while real points lie on its boundary. If the '
        'energy-momentum spectrum lies in the closed forward cone, vacuum correlation functions extend '
        'analytically from real spacetime into the tube. Several-point versions constrain successive difference '
        'variables; conventions, including which part carries the cone, vary.</p>\n'
        '<p class="entry-scope">PhysProof’s '
        r'<code>futureTube</code> is $\{z\in\mathbb C^4:\operatorname{Im}z_0-\|\operatorname{Im}\vec z\|&gt;0\}$. '
        'For the free massive scalar field, the vacuum-subtracted correlation of two Fock vectors is '
        'holomorphic there (<code>differentiableOn_correlation</code>), bounded on the closed tube by '
        r'$e^{-2\pi m\sqrt{-\langle\operatorname{Im}z,\operatorname{Im}z\rangle}}$ times the vacuum-removed norms '
        '(<code>norm_correlation_le</code>), and has the real translation correlations as boundary values '
        '(<code>observableCorrelation_boundary_value</code>). This covers one variable in one model; no general '
        'n-point analyticity is proved.</p>\n'
        '<p class="entry-scope"><code>WightmanForwardTubeProperty</code> is degenerate: it asks only for some '
        r'function analytic on an open tube with value $\|\Omega\|^2$ at the origin, which lies outside that tube, '
        'so a constant satisfies it and <code>wightman_forward_tube_analyticity_axiom</code> carries no analytic '
        'content. The thin timelike tubes of FreeScalarFiniteTubeGeometry and TubeDensity are real '
        'spacetime regions, not this tube.</p>\n'
        + details("forward-tube",
                  'Shifting time into the imaginary direction turns oscillating phases into decaying weights when '
                  'energies are nonnegative. The forward tube lets all four coordinates take such imaginary shifts, '
                  'provided the shift points inside the future light cone, where every allowed energy-momentum '
                  'still produces decay rather than growth. The picture covers this damping only; boundary values '
                  'of general Wightman distributions need more than pointwise limits. Fidelity: 75/100.') + '\n'
        f'<p class="entry-references">Source review: {code(*src)}; {link(WIKI_TUBE, "Tube domain")}; '
        f'{link(WIKI_WIGHTMAN, "Wightman axioms")}.</p>'
        '<p>Related: <a href="#wightman-functions">Wightman functions</a> · '
        '<a href="#analytic-continuation">analytic continuation</a> · '
        '<a href="#causal-structure">light cone</a> · <a href="#wick-rotation">Wick rotation</a>.</p>\n'),
    source_references=src,
    sources_evidence=[
        local(FT, ["imagPart", "margin", "futureTube", "closedFutureTube", "isOpen_futureTube", "operator",
                   "norm_operator_le", "correlation", "correlation_eq_inner", "norm_correlation_le",
                   "hasFDerivAt_correlation", "analyticOnNhd_line", "correlation_real",
                   "operator_boundary_value", "observableCorrelation_boundary_value",
                   "differentiableOn_correlation", "temporal_mem"],
              "Open/closed future tube in C^4 via the imaginary-part margin; bounded continuation of the massive "
              "joint operator; differentiability, decay bound and real boundary values for the free scalar."),
        local(src[1], ["WightmanForwardTubeProperty", "wightman_forward_tube_analyticity_axiom"],
              "Degenerate n=2 shape (s919 scope note): nonempty tube plus some analytic F with F 0 = ||Omega||^2; "
              "origin outside the open tube; read directly, a constant F with zeta0 = (i,0,0,0) satisfies it.",
              header=False),
        local(src[2], ["tube", "tubeSequence"],
              "The tube is a thin real timelike region {|t| < T, quarter-width spatial cube at T+16}; "
              "tubeSequence n is tube (n + 8)."),
        local(src[3], ["shellVectors", "OneParticleTubeDensity", "WitnessTubeDensity"],
              "The TubeDensity family's tubes are tubeSequence n from FreeScalarFiniteTubeGeometry, real Minkowski "
              "regions whose one-particle vectors are approximated (header: reduction of the free-scalar tube "
              "refutation); nothing here is a complex analyticity domain."),
        web(WIKI_TUBE, "definition; future tube; Laplace transform and Paley-Wiener remarks",
            "Tube-domain notion and the alternative convention placing the cone on the real part (future tube "
            "over the past null cone)."),
        web(WIKI_WIGHTMAN, "axiom 0 (spectral condition), vacuum uniqueness and cluster property",
            "Spectral condition: joint energy-momentum spectrum in the forward cone. The page does not discuss "
            "tubes; it is cited only for the spectral condition."),
    ],
    findings=("New entry. The one-variable tube is defined from the actual futureTube declaration; the "
              "conventions caveat is backed by the fetched tube-domain page. The degenerate Wightman-level property "
              "was checked by reading its body. The entry explicitly separates the analytic tube from the real "
              "timelike cylinders used to refute hasMassGap. Repair round (2026-11-15): that separation now also binds "
              "TubeDensity/Reduction.lean (OneParticleTubeDensity over tubeSequence) and the tubeSequence "
              "declaration; the example point moved into the definition and the scope paragraphs were shortened, "
              "keeping the degenerate-axiom admission and the one-variable, one-model limit."),
))

# 5 ------------------------------------------------------------------ E8 root system
LG = "PhysProof/Algebra/LieGroup/"
src = [LG + "E8RootSystem.lean", LG + "E8FiniteRoots.lean", LG + "E8SimpleBase.lean",
       LG + "E8CartanGeometry.lean", LG + "E8GeckRootIdentification.lean"]
ENTRIES.append(dict(
    id="e8-root-system",
    title="E8 root system",
    category={"id": "sec-math", "title": "Mathematical foundations"},
    aliases=["E₈ root system", "E8 roots", "exceptional root system"],
    match_terms=["E8 root system", "E8 root systems", "E₈ root system", "E8 roots", "E₈ roots"],
    code_terms=[],
    html=(
        r'<p class="entry-definition">The <strong>E8 root system</strong> is a set of 240 vectors spanning '
        r'$\mathbb R^8$, all of squared length 2 in the standard normalization. In coordinates it consists of the '
        r'112 vectors with two entries $\pm1$ and six zeros, and the 128 vectors with every entry $\pm\tfrac12$ '
        'and an even number of minus signs. Reflection in any root maps the set to itself, and '
        r'$2\langle\alpha,\beta\rangle/\langle\beta,\beta\rangle$ is always an integer. It is irreducible and is '
        'the root system of the 248-dimensional exceptional simple <a href="#lie-group-algebra">Lie algebra</a> '
        r'$\mathfrak e_8$.</p>' '\n'
        '<p class="entry-scope"><code>E8FiniteRoots</code> enumerates the 240 vectors exactly, checks their '
        r'count, length and simple-reflection closure by kernel evaluation, and proves they span $\mathbb R^8$. '
        '<code>E8RootSystem.pairing</code> makes them a Mathlib <code>RootPairing</code> that is a crystallographic, '
        'reduced, irreducible root system. <code>E8SimpleBase</code> gives eight simple roots whose Cartan matrix is '
        'Mathlib’s <code>CartanMatrix.E₈</code>; <code>E8CartanGeometry</code> shows it has determinant one and is '
        'positive definite.</p>\n'
        '<p class="entry-scope">These are finite linear-algebra facts about the root system. Separate '
        'Geck-construction modules use it to build a split real Lie algebra of dimension 248 '
        '(<code>algebra_dimension</code>) and a compact group; those are further theorems, not part of what '
        'the root system is.</p>\n'
        + details("e8-root-system",
                  'Picture 240 arrows of equal length in eight dimensions, arranged so that mirroring the whole '
                  'set in the hyperplane perpendicular to any one arrow returns the same set, and any two arrows '
                  'meet at one of a few allowed angles. That rigid symmetry lets a finite list of arrows encode a '
                  '248-dimensional Lie algebra. The image does not convey the Lie algebra or group constructions, '
                  'which are separate theorems. Fidelity: 72/100.') + '\n'
        r'<p><strong>Example.</strong> $(1,-1,0,0,0,0,0,0)$ and $(\tfrac12,\dots,\tfrac12)$ are roots. '
        r'$(\tfrac12,\dots,\tfrac12,-\tfrac12)$ is not, because it has exactly one minus sign.</p>' '\n'
        f'<p class="entry-references">Source review: {code(*src)}; {link(ML_ROOT, "Mathlib RootSystem/Defs.lean")}; '
        f'{link(WIKI_E8, "E8 (mathematics)")}.</p>'
        '<p>Related: <a href="#lie-group-algebra">Lie algebra</a> · '
        '<a href="#compact-simple-lie-group">compact simple Lie group</a> · '
        '<a href="#killing-form">Killing form</a>.</p>\n'),
    source_references=src,
    sources_evidence=[
        local(src[0], ["node_mem", "all_reflections_closed", "dotForm", "pairing", "pairing_isRootSystem",
                       "root_type_card", "pairing_crystallographic", "pairing_reduced", "pairing_irreducible"],
              "RootPairing on the 240 real vectors with the dot product; root system, crystallographic, reduced, "
              "irreducible; closure under every root reflection."),
        local(src[1], ["pairVector", "halfVector", "pair_count", "half_count", "root_count", "doubled_square",
                       "reflection_closed", "real_root_count", "real_root_square", "real_reflection_closed",
                       "real_roots_span"],
              "Explicit 112 + 128 coordinates (even sign parity), count 240, squared length 2, simple-reflection "
              "closure, spanning; finite checks by decide +kernel."),
        local(src[2], ["base", "base_card", "cartan_matrix"],
              "Eight simple roots form a base whose Cartan matrix is CartanMatrix.E8."),
        local(src[3], ["integer_det", "positive_definite"],
              "Determinant one and positive definiteness of the E8 Cartan matrix; header disclaims Lie algebra and "
              "group claims."),
        local(src[4], ["algebra_dimension"],
              "The Geck split real algebra has dimension 248 (cited only as a separate downstream result)."),
        web(ML_ROOT, "module docstring; structure RootPairing; class IsRootSystem",
            "Mathlib root pairing (roots, coroots, pairing 2, reflection permutations) and root-system spanning."),
        web(WIKI_E8, "lead; root system; even coordinate system",
            "240 roots of rank 8, 112 integer and 128 half-integer roots, equal length, 248-dimensional E8."),
    ],
    findings=("New entry. Coordinate description cross-checked: the source's half-vector sign rule (product of "
              "signs positive) is the even-minus-sign rule, which agrees with the fetched even-sum description. "
              "Root-system results and downstream Lie algebra/group results are kept in separate paragraphs; "
              "SOConnectivity.lean (which defines E8 as the Geck carrier at this revision) is not cited, to keep "
              "the review bound to stable leaf modules. Repair round (2026-11-15): the scope paragraph was shortened and now "
              "says the count, length and simple-reflection closure are kernel evaluations while spanning is a "
              "separate proof (real_roots_span goes through the simple roots)."),
))

# 6 ------------------------------------------------------------------ quantum error-correcting code
PG = "PhysProof/Foundations/Pregeometry/"
TG = "PhysProof/Targets/"
src = [PG + "ThreeQutritErasureCode.lean", PG + "ThreeQutritOperatorReconstruction.lean",
       TG + "GridThreeBoxClusterDecoder.lean", TG + "GridThreeBoxClusterLogicalPauli.lean",
       TG + "GridThreeBoxClusterCodePrivacy.lean", PG + "TensorNetwork.lean"]
ENTRIES.append(dict(
    id="quantum-error-correcting-code",
    title="Quantum error-correcting code",
    category={"id": "sec-infocs", "title": "Information & computation"},
    aliases=["quantum code", "code space", "erasure code"],
    match_terms=["quantum error-correcting code", "quantum error-correcting codes", "quantum error correction",
                 "quantum error-correction", "QECC", "code subspace", "code subspaces"],
    code_terms=[],
    html=(
        '<p class="entry-definition">A <strong>quantum error-correcting code</strong> encodes the states of a '
        'logical system into a subspace, the code space, of a larger physical Hilbert space, usually by an '
        'isometry, so that a specified class of errors can be undone: after an allowed error a recovery '
        '<a href="#cptp-map">quantum channel</a> returns the original logical state, including its entanglement '
        r'with any outside reference. An $[[n,k,d]]$ code encodes $k$ logical qubits into $n$ physical qubits with '
        r'code distance $d$. Erasure, the loss of known subsystems, is one such error model.</p>' '\n'
        '<p class="entry-scope"><code>ThreeQutritErasureCode</code> builds the three-qutrit code '
        r'$|a\rangle\mapsto 3^{-1/2}\sum_b|b,a+b,a+2b\rangle$ over $\mathbb Z/3$ with an isometric encoder. A fixed '
        'decoder on any two shares recovers every logical density matrix and its entanglement with a finite '
        'reference (<code>recoverReference_erasure</code>); each single share is maximally mixed, so no one-share '
        'decoder exists (<code>no_single_share_decoder</code>).</p>\n'
        '<p class="entry-scope"><code>GridThreeBoxClusterDecoder</code> gives a CPTP decoder from three grid sites '
        'for a fixed two-dimensional cluster-state code, recovering every logical pure state; a '
        'single-site logical Z rules out reading it as distance three (<code>GridThreeBoxClusterLogicalPauli</code>). '
        'These are fixed finite codes: no general Knill–Laflamme-type correctability criterion, threshold or '
        'fault tolerance is proved, and the <a href="#tensor-network">HaPPY code</a> record’s perfection premise '
        'is an opaque Prop supplied by the axiom <code>IsPerfectHaPPY.placeholder</code>.</p>\n'
        + details("quantum-error-correcting-code",
                  'Like splitting a secret among three keepers so that any two can rebuild it while any one alone '
                  'learns nothing, a quantum code spreads information into correlations between subsystems. Unlike '
                  'a classical backup it cannot copy the state; recovery works because the information was never '
                  'stored in any single piece. Fidelity: 85/100.') + '\n'
        f'<p class="entry-references">Source review: {code(*src)}; {link(WIKI_QEC, "Quantum error correction")}.</p>'
        '<p>Related: <a href="#density-operator">partial trace</a> · <a href="#entanglement">entanglement</a> '
        '· <a href="#no-cloning">no-cloning theorem</a> · <a href="#tensor-network">tensor network</a>.</p>\n'),
    source_references=src,
    sources_evidence=[
        local(src[0], ["encoder", "encoder_formula", "encoder_isometry", "recover", "recover_erasure",
                       "single_share_uniform", "no_single_share_decoder", "recoverReference_erasure",
                       "recovered_bell_coherence"],
              "Explicit ZMod 3 encoder, isometry, erasure recovery of density matrices and of reference "
              "entanglement, single-share secrecy and impossibility of single-share decoding."),
        local(src[1], ["reconstruct_encoder", "single_compression", "three_representatives_distinct"],
              "Same logical operator represented on three different share pairs; single-site operators compress "
              "to scalars."),
        local(src[2], ["threeBoxClusterLogicalState", "threeBoxClusterDecoder", "threeBoxClusterDecoder_recovers"],
              "Actual CPTP decoder on F, G, H recovering every normalized logical ket of the fixed cluster code; "
              "header disclaims mixed/reference inputs and general codes."),
        local(src[3], ["threeBoxClusterLogicalPauli_action", "threeBoxClusterLogicalX_support_lower_bound"],
              "Logical Pauli action; X support at least three; header: singleton Z prevents a distance-three reading."),
        local(src[4], ["threeBoxClusterCoherent_code_private_iff"],
              "Exact regional privacy criterion for the fixed two-dimensional span (finite, not a recovery theorem)."),
        local(src[5], ["IsPerfectHaPPY", "IsPerfectHaPPY.placeholder", "HaPPYCode", "field:isPerfect"],
              "HaPPYCode's isPerfect field has type IsPerfectHaPPY numBulk numBoundary bondDim, an opaque Prop "
              "whose default value is the declared axiom IsPerfectHaPPY.placeholder; no perfect tensor is "
              "constructed in this file.", header=False),
        web(WIKI_QEC, "lead; encoding into a subspace of a larger Hilbert space; [[n,k,d]] notation",
            "Encoding into a code subspace and the [[n,k,d]] parameters."),
    ],
    findings=("New entry. Every PhysProof claim is bound to a reviewed source listed here, and the statements about "
              "the three-qutrit code, the grid decoder and the HaPPY record name their declarations (the HaPPY "
              "clause was added to the bound sources in the repair round; before that it rested only on the "
              "linked tensor-network entry's review). The grid code's X-support bound is "
              "kept from being read as a distance claim, as its own header requires. A grep of PhysProof/ at the "
              "base revision finds no Knill-Laflamme formalization (only a linear-optics citation in "
              "RegionCapacity.lean). Perfect tensors and quantum secret sharing remain missing as separate "
              "concepts."),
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
