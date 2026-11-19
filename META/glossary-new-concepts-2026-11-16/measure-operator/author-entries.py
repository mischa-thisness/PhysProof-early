#!/usr/bin/env python3
"""Author four new glossary entry fragments and their version-2 review receipts.

Concepts: Haar measure, Jentzsch's theorem (Perron-Frobenius for positivity-improving
operators), Minlos's theorem, white noise.

Run from the worktree root:
  python3 META/glossary-new-concepts-2026-11-16/measure-operator/author-entries.py

Every local source is read from Git at BASE (not the working tree), its SHA-256 is
recorded, and every cited declaration is located by line in that exact content; a
missing declaration aborts the run. External URLs are recorded with the date they
were fetched in this review (2026-11-18). Outputs:

  reviews/<id>.json   authored review receipt (immutable once hashed)
  entries/<id>.json   insert-ready entry for dashboard/src/data/glossary-entries.json,
                      carrying the schema_version 2 binding to its receipt

The binding fields follow scripts/check-glossary-coverage.py (review_freshness). The
layout follows the precedent package META/glossary-new-concepts-2026-11-15/.
"""
from __future__ import annotations

import hashlib
import json
import re
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
WORKTREE = HERE.parents[2]
OUT_REL = "META/glossary-new-concepts-2026-11-16/measure-operator"
BASE = "d1e7780fc2626629b561abfc788240c4de5af4c3"
DATE = "2026-11-18"
MATHLIB = "9d581dfff2e41de989072ea63abf3daf69311520"
RAW = f"https://raw.githubusercontent.com/leanprover-community/mathlib4/{MATHLIB}/"

SCOPE = ("Direct inspection of the cited local definitions, theorem statements and module headers "
         "at the recorded revision, plus the external pages fetched on 2026-11-18 for the general "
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
    adding the parent directory when the leaf is not unique in PhysProof/ at BASE."""
    if not _leaves:
        listing = subprocess.run(["git", "-C", str(WORKTREE), "ls-tree", "-r", "--name-only", BASE, "PhysProof"],
                                 check=True, capture_output=True, text=True).stdout.split()
        _leaves.extend(path.rsplit("/", 1)[-1] for path in listing)

    def short(p: str) -> str:
        parts = p.split("/")
        keep_parent = _leaves.count(parts[-1]) != 1
        return "/".join(parts[-2:]) if keep_parent else parts[-1]
    return ", ".join(f"<code>{short(p)}</code>" for p in paths)


def link(url: str, label: str) -> str:
    return f'<a href="{url}" target="_blank" rel="noopener">{label}</a>'


def details(id: str, text: str) -> str:
    return (f'<!--P:{id}--><details><summary>Intuition and limits</summary><div class="plain">'
            f'<p class="plain-text">{text}</p></div></details><!--/P-->')


# --------------------------------------------------------------------------- entries

WIKI_HAAR = "https://en.wikipedia.org/wiki/Haar_measure"
WIKI_PF = "https://en.wikipedia.org/wiki/Perron%E2%80%93Frobenius_theorem"
WIKI_KR = "https://en.wikipedia.org/wiki/Krein%E2%80%93Rutman_theorem"
COOK_JENTZSCH = "https://www.johndcook.com/blog/2017/11/21/a-circle-of-zeros-jentzschs-theorem/"
WIKI_NUCLEAR = "https://en.wikipedia.org/wiki/Nuclear_space"
WIKI_NOISE = "https://en.wikipedia.org/wiki/White_noise"
ML_HAAR = RAW + "Mathlib/MeasureTheory/Measure/Haar/Basic.lean"

QFT = "PhysProof/Physics/QFT/Constructive/"
MEAS = "PhysProof/Analysis/Measure/"

ENTRIES = []

# 1 ------------------------------------------------------------------ Haar measure
src = [QFT + "WilsonConfiguration.lean", QFT + "WilsonTorusGaugeMeasure.lean",
       "PhysProof/Targets/MassGapFromLattice.lean"]
ENTRIES.append(dict(
    id="haar-measure",
    title="Haar measure",
    category={"id": "sec-math", "title": "Mathematical foundations"},
    aliases=["invariant measure on a group", "uniform measure on a compact group"],
    match_terms=["Haar measure", "Haar measures", "normalized Haar measure", "normalised Haar measure",
                 "product Haar measure", "Haar probability measure", "Haar probability"],
    code_terms=["suHaar", "normalizedHaar", "haarMeasure"],
    html=(
        '<p class="entry-definition">A <strong>Haar measure</strong> on a locally compact Hausdorff group $G$ is '
        'a nonzero regular Borel measure that is finite on compact sets and invariant under left translation, '
        r'$\mu(gS)=\mu(S)$. Haar’s theorem gives existence and uniqueness up to a positive constant. On a compact '
        'group the total mass is finite, so there is exactly one Haar probability measure, and it is also '
        r'right-invariant. <a href="#measure-theory">Lebesgue measure</a> is a Haar measure on $(\mathbb R^n,+)$.</p>' '\n'
        '<p class="entry-scope"><code>suHaar N</code> is Mathlib’s <code>haarMeasure</code> normalized on the whole '
        'group $SU(N)$: total mass one is proved (<code>suHaar_univ</code>), and right invariance follows from '
        'uniqueness of probability Haar (<code>suHaar_right_invariant</code>). <code>configMeasure N E</code> is its '
        'product over a finite edge set, the base measure of the Wilson <a href="#gibbs-measure">Gibbs measure</a>; '
        'site gauge transformations of the periodic lattice preserve it (<code>measurePreserving_siteGauge_haar</code>). '
        '<code>normalizedHaar G</code> is the same normalization for any compact group.</p>\n'
        '<p class="entry-scope">Mathlib’s <code>Measure.haar</code> instead gives mass one to a choice-selected '
        'compact set, so its total mass on a compact group is not determined; these modules normalize on the whole '
        'group. The products are finite: the reviewed modules construct no infinite-volume or continuum gauge-field '
        'measure.</p>\n'
        + details("haar-measure",
                  'Haar measure is the uniform distribution on a group: shifting everything by one group element '
                  'moves no probability, so no element is favoured. Drawing a random SU(2) link “uniformly” means '
                  'drawing from it. The picture fails on a non-compact group such as the real line, which has no '
                  'uniform probability, only an invariant measure of infinite total mass. Fidelity: 82/100.') + '\n'
        r'<p><strong>Example.</strong> On the circle group the normalized Haar measure is $d\theta/2\pi$. '
        r'<code>su2_lattice_anchor</code> checks total mass one for $SU(2)$ on eight edges, the edge count of the '
        r'$2\times2$ periodic lattice.</p>' '\n'
        f'<p class="entry-references">Source review: {code(*src)}; {link(WIKI_HAAR, "Haar measure")}; '
        f'{link(ML_HAAR, "Mathlib Haar/Basic.lean")}.</p>'
        '<p>Related: <a href="#gibbs-measure">Gibbs measure</a> · <a href="#lattice-gauge">lattice gauge theory</a> '
        '· <a href="#compact-simple-lie-group">compact simple Lie group</a>.</p>\n'),
    source_references=src,
    sources_evidence=[
        local(src[0], ["GaugeGroup", "suHaar", "suHaar_univ", "suHaar_isProbability", "suHaar_isMulLeftInvariant",
                       "ConfigSpace", "configMeasure", "configMeasure_univ", "su2_lattice_anchor"],
              "suHaar N = haarMeasure (top : PositiveCompacts (SU(N))); suHaar_univ proves mass one; left "
              "invariance is re-exported; configMeasure N E = Measure.pi (fun _ => suHaar N) over a Fintype edge "
              "set; su2_lattice_anchor is configMeasure 2 (Fin 8) univ = 1. Pure-kernel guards present."),
        local(src[1], ["suHaar_right_invariant", "measurePreserving_siteGauge_haar",
                       "measurePreserving_siteGauge_wilsonGibbs"],
              "Right invariance from Measure.isHaarMeasure_eq_of_isProbabilityMeasure; site gauge "
              "transformations preserve the product Haar law and the finite-torus Wilson Gibbs law; header "
              "disclaims continuum limit and mass gap."),
        local(src[2], ["normalizedHaar", "normalizedHaar_univ", "normalizedHaar_isHaarMeasure",
                       "spatialHaarMeasure"],
              "normalizedHaar G = haarMeasure top for any compact topological group G with Borel structure; mass "
              "one proved; its docstring explains that Mathlib's Measure.haar normalizes on a choice-selected "
              "positive compact so only 1 <= haar univ is provable. Cited for these declarations only; the "
              "module's dashboard header (integrity 45, lattice mass-gap strategy) is not relied on.",
              header=False),
        web(WIKI_HAAR, "lead; Haar's theorem; compact groups (normalization, unimodularity); examples "
                       "(Lebesgue measure on R, circle group)",
            "Definition (left invariance, finite on compacts, regularity, nontrivial); existence and uniqueness up "
            "to a positive constant; compact groups normalizable to mass 1 and unimodular; Lebesgue measure and "
            "d(theta)/2pi on the circle as Haar measures."),
        web(ML_HAAR, "module docstring; def haarMeasure (K0 : PositiveCompacts G); haarMeasure_self; abbrev haar",
            "haarMeasure K0 is normalized so that K0 has mass one; Measure.haar = haarMeasure (Classical.arbitrary _) "
            "(cross-checked against the local Mathlib checkout at the lake-manifest revision)."),
    ],
    findings=("New entry. The work item's scope note ('finite products of SU(N) only') was checked and is too "
              "narrow: MassGapFromLattice.normalizedHaar is the same whole-group normalization for any compact "
              "group, and Mathlib's additive Haar measure (Lebesgue measure) is used in several analysis files "
              "(IntegratedStability, MyrheimMeyer*, TemperedWightman, ZeroMomentumVacuum, TubeDensity/Lerch). The "
              "entry therefore says 'these modules' and 'the reviewed modules' rather than claiming that every "
              "Haar measure in the tree is on SU(N). Mathlib's Measure.haar appears in the tree only in comments "
              "and docstrings at this revision (grep). Right invariance is stated only for suHaar, where "
              "suHaar_right_invariant proves it; it is not claimed for normalizedHaar. The bare phrase 'Lebesgue "
              "measure' stays with the existing measure-theory entry (linked, not added as a match term)."),
))

# 2 ------------------------------------------------------------------ Jentzsch / Perron-Frobenius
src = ["PhysProof/Analysis/PerronFrobenius.lean", "PhysProof/Analysis/JentzschSimplicity.lean",
       QFT + "WilsonTransferL2Real.lean", QFT + "WilsonGramPerronFrobenius.lean"]
ENTRIES.append(dict(
    id="jentzsch-theorem",
    title="Jentzsch’s theorem (Perron–Frobenius for positivity-improving operators)",
    category={"id": "sec-math", "title": "Mathematical foundations"},
    aliases=["Perron root", "Perron eigenvector", "positivity improvement", "Perron–Frobenius–Jentzsch theorem"],
    match_terms=["Jentzsch's theorem", "Jentzsch’s theorem", "Jentzsch theorem", "Perron–Frobenius theorem",
                 "Perron–Frobenius theory", "positivity-improving"],
    code_terms=["IsPositivityImproving", "IsPositivityPreserving"],
    html=(
        '<p class="entry-definition">The <strong>Perron–Frobenius theorem</strong>: a square matrix with strictly '
        'positive entries has a simple positive eigenvalue $r$ with a positive eigenvector, exceeding the modulus of '
        'every other eigenvalue (for irreducible nonnegative matrices, other eigenvalues of modulus $r$ can occur). '
        '<strong>Jentzsch’s theorem</strong> carries this to integral operators with positive kernel. In operator '
        r'form, $T$ on real $L^2(X,\mu)$ is <em>positivity-improving</em> if every nonzero $f\ge0$ goes to '
        r'$Tf&gt;0$ a.e.; then an eigenvalue $\|T\|$ is simple, with an a.e. strictly positive eigenvector.</p>' '\n'
        r'<p class="entry-scope"><code>IsPositivityImproving.topEigenspace_simple</code> proves that simplicity from '
        r'positivity improvement alone, given one nonzero eigenvector for $\|T\|$. For compact self-adjoint $T\neq0$, '
        r'<code>jentzsch_of_positivityImproving</code> adds existence, an a.e. positive unit eigenvector $v_0$ and '
        r'$|\lambda|&lt;\|T\|$ for every eigenvector orthogonal to it; <code>jentzsch_uniformGap_of_positivityImproving</code> '
        r'adds one bound $\delta&lt;\|T\|$ on $v_0^\perp$. Positivity-preserving is not enough: the identity on two '
        'points has a two-dimensional top eigenspace.</p>\n'
        '<p class="entry-scope">The only lattice-gauge operator proved positivity-improving at this revision is the '
        r'link-reflection Gram operator of the Wilson weight on the 4D side-four torus, $\beta\ge0$ '
        '(<code>realTransfer_isPositivityImproving</code>); <code>wilsonGram_groundState</code> gives it a simple '
        r'a.e.-positive top eigenvector with every other eigenvalue strictly below $\|T\|$. It is not the '
        '<a href="#transfer-matrix">transfer matrix</a>, no gap size is estimated, and no Yang–Mills mass gap '
        'follows.</p>\n'
        + details("jentzsch-theorem",
                  'If every part of a system passes some influence to every other part, the most persistent pattern '
                  'cannot split into a positive camp and a negative camp: merging the camps scores at least as '
                  'well, so the top pattern has one sign everywhere, and two one-signed patterns are never '
                  'orthogonal, so there is only one. The picture suggests mixing over time; the theorem is an '
                  'inequality about one fixed operator. Fidelity: 74/100.') + '\n'
        f'<p class="entry-references">Source review: {code(*src)}; {link(WIKI_PF, "Perron–Frobenius theorem")}.</p>'
        '<p>Related: <a href="#eigenvalue-eigenvector">eigenvalue</a> · <a href="#compact-operator">compact '
        'operator</a> · <a href="#reflection-positivity">reflection positivity</a>.</p>\n'),
    source_references=src,
    sources_evidence=[
        local(src[0], ["IsPositivityImproving", "transferKernel_pos", "perronFrobenius_simpleLargestEigenvalue",
                       "perronFrobenius_gap"],
              "IsPositivityImproving: a.e. nonnegative nonzero f in real L2 goes to an a.e. strictly positive Tf. "
              "transferKernel_pos is pointwise kernel positivity only; its 2026-11 docstring update names "
              "WilsonTransferL2Real.realTransfer_isPositivityImproving as the one operator instance and says it is "
              "the link-reflection Gram operator, not Constructive.transferMatrix."),
        local(src[1], ["IsPositivityPreserving", "IsPositivityImproving.topEigenvector_ae_pos_or_neg",
                       "IsPositivityImproving.topEigenspace_simple", "perronFrobenius_gap_of_positivityImproving",
                       "jentzsch_of_positivityImproving", "jentzsch_uniformGap_of_positivityImproving",
                       "jentzsch_fails_for_positivityPreserving", "signedOp_not_hpos", "twoPointSigned_control"],
              "Simplicity from positivity improvement plus one nonzero top eigenvector (no compactness or "
              "self-adjointness); a.e. strict sign; existence, per-eigenvalue bound |ev| < ||T|| and uniform "
              "delta < ||T|| for compact self-adjoint T != 0; identity on Fin 2 refutes 'preserving'; the "
              "[[1,2],[2,1]] kernel is positivity-improving but not a positive quadratic form. References in the "
              "header: Reed & Simon IV Thm XIII.43-44 and R. Jentzsch, 'Ueber Integralgleichungen mit positivem "
              "Kern', J. reine angew. Math. 141 (1912) (in-repo citation; not fetched in this review)."),
        local(src[2], ["realTransfer", "kernel_ge_of_compact", "realTransfer_isPositivityImproving",
                       "not_isPositivityImproving_zero"],
              "Real L2 Wilson glued-kernel operator on halfMeasure N nu (normalized product Haar on half-link "
              "configurations of the 4D side-four torus), at 0 <= beta; positivity improvement via a uniform "
              "positive kernel lower bound; header: link-reflection Gram operator, not the transfer matrix."),
        local(src[3], ["realTransfer_eq_realKernelOperator", "realTransfer_isCompactOperator",
                       "wilsonGram_groundState"],
              "Jentzsch applied (perronFrobenius_gap_of_positivityImproving) to the compact, self-adjoint, "
              "positive, nonzero, positivity-improving Wilson Gram operator: simple a.e.-positive top eigenvector "
              "and strict per-eigenvalue gap; header: no gap size, nothing uniform in volume, coupling or N, not "
              "the transfer matrix, no Yang-Mills spectral gap."),
        web(WIKI_PF, "Perron's theorem for positive matrices; Frobenius's extension to irreducible nonnegative "
                     "matrices (period h); generalizations (Krein-Rutman link)",
            "Positive matrix: Perron root positive, simple, positive eigenvector, strictly dominant; irreducible "
            "nonnegative: still simple with positive eigenvector, but h eigenvalues of modulus r for period h. The "
            "page does not mention Jentzsch or positivity-improving operators."),
        web(WIKI_KR, "lead; statement",
            "Krein-Rutman (1948): a nonzero compact operator preserving a total cone has r(T) as an eigenvalue "
            "with a positive eigenvector; the page states existence, not simplicity, so it is not used for the "
            "simplicity claims."),
        web(COOK_JENTZSCH, "statement",
            "Homonym check: a different 'Jentzsch theorem' says the zeros of the partial sums of a power series "
            "are dense around its circle of convergence."),
    ],
    findings=("New entry. The operator-form sentence of the definition is exactly what "
              "IsPositivityImproving.topEigenspace_simple and topEigenvector_ae_pos_or_neg prove (no compactness or "
              "self-adjointness needed for simplicity and sign), and the attribution of the kernel version to "
              "Jentzsch rests on the in-repo reference list of JentzschSimplicity.lean; no external page fetched "
              "in this review states Jentzsch's kernel theorem (Wikipedia's Perron-Frobenius page does not mention "
              "him, Krein-Rutman states only existence). 'The only lattice-gauge operator proved "
              "positivity-improving' was checked by grep of PhysProof/ at the base revision: outside "
              "PerronFrobenius.lean and JentzschSimplicity.lean (whose instances are the Fin 2 and rank-one "
              "controls), IsPositivityImproving is concluded only in WilsonTransferL2Real.lean, for realTransfer and "
              "operators with the same integral action (isPositivityImproving_of_coeFn). "
              "jentzsch_uniformGap_of_positivityImproving has no user outside its module at this revision, so the "
              "entry says the Wilson instance carries the per-eigenvalue bound and gives no gap size. Kept apart "
              "from mass-gap and spectral-gap: no gap vocabulary in the match terms and no link to those entries; "
              "the page says no Yang-Mills mass gap follows. Homonym: Jentzsch's power-series zeros theorem "
              "(fetched page) is a different result; the corpus uses 'Jentzsch's theorem' only in the operator "
              "sense (grep), so the match terms are kept and the homonym is recorded here rather than on the page. "
              "Side observation: Reed & Simon IV carries two different DOIs in-repo, one in PerronFrobenius.lean's "
              "dashboard links (line 21) and another in its REFERENCES block (lines 103-108), the latter also used by "
              "JentzschSimplicity.lean; neither DOI is reproduced here and neither was checked."),
))

# 3 ------------------------------------------------------------------ Minlos
src = [MEAS + "Minlos.lean", MEAS + "CylindricalBasic.lean", MEAS + "CylindricalExtension.lean",
       MEAS + "GaussianCylindrical.lean", MEAS + "MinlosSupport.lean", MEAS + "RapidDecreaseNuclear.lean"]
ENTRIES.append(dict(
    id="minlos-theorem",
    title="Minlos’s theorem (Bochner–Minlos theorem)",
    category={"id": "sec-math", "title": "Mathematical foundations"},
    aliases=["characteristic functional", "nuclear space", "cylindrical measure", "Bochner–Minlos–Sazonov theorem"],
    match_terms=["Minlos's theorem", "Minlos’s theorem", "Minlos theorem", "Bochner–Minlos theorem",
                 "Bochner–Minlos"],
    code_terms=["minlos_extension", "IsHilbertNuclear"],
    html=(
        '<p class="entry-definition"><strong>Minlos’s theorem</strong> (Bochner–Minlos): on a nuclear space $A$, '
        r'every continuous positive-definite functional $C$ with $C(0)=1$ is the Fourier transform of a unique '
        r"probability measure $\mu$ on the dual $A'$: $C(f)=\int e^{i\omega(f)}\,d\mu(\omega)$. It is used to "
        'build probability measures on spaces of distributions; the '
        r'Gaussian case $C(f)=e^{-\|f\|^2/2}$ gives the white-noise measure.</p>' '\n'
        '<p class="entry-scope"><code>minlos_extension</code> starts from a <code>CylindricalMeasure</code>, a '
        'linearly consistent family of finite-dimensional marginals, rather than from a bare functional, so the '
        'finite-dimensional Bochner step is avoided. If its characteristic functional is continuous and the '
        'separable space $E$ satisfies <code>IsHilbertNuclear</code> (countably many Hilbertian seminorms generating '
        'the topology, with Hilbert–Schmidt inclusions), some probability measure on <code>WeakDual ℝ E</code> has exactly those '
        'marginals, unique by <code>eq_of_extends</code>. The σ-algebra is the cylinder σ-algebra, not a Borel '
        'one.</p>\n'
        r'<p class="entry-scope">The spaces proved <code>IsHilbertNuclear</code> at this revision are $\mathbb R$ and '
        'the rapidly decreasing sequences $s$ (<code>isHilbertNuclear_rapidDecrease</code>). '
        r'On such spaces <code>minlos_gaussian</code> gives the centred Gaussian with characteristic functional $e^{-B(f,f)/2}$ for '
        'a symmetric positive semidefinite form $B$ with continuous $f\\mapsto B(f,f)$. Schwartz space is not shown '
        r'nuclear (no Hermite isomorphism $\mathcal S(\mathbb R)\cong s$), so no free-field measure on tempered '
        'distributions follows yet.</p>\n'
        + details("minlos-theorem",
                  'A characteristic functional answers every question of the form “what is the average of '
                  'exp(i times measurement f)?”. Minlos says that on a nuclear space a consistent, continuous set of '
                  'answers comes from one genuine random linear functional. Nuclearity keeps that random object a '
                  'functional on the test space instead of something too rough to evaluate. Fidelity: 70/100.') + '\n'
        f'<p class="entry-references">Source review: {code(*src)}; {link(WIKI_NUCLEAR, "Nuclear space")}.</p>'
        '<p>Related: <a href="#characteristic-function">characteristic function</a> · <a href="#gaussian-measure">'
        'Gaussian measure</a> · <a href="#schwartz-space">Schwartz space</a>.</p>\n'),
    source_references=src,
    sources_evidence=[
        local(src[0], ["minlos_extension", "minlos_gaussianLine"],
              "Minlos with given cylindrical marginals: continuous charFn on a separable IsHilbertNuclear E gives a "
              "probability measure on WeakDual R E (cylinder sigma-algebra) extending the marginals; header: port of "
              "Douglas and Hoback's Apache-2.0 'bochner' construction (commit 58405ecd...), no finite-dimensional "
              "Bochner existence theorem or projective-family axiom used. Pure-kernel guards present."),
        local(src[1], ["IsHilbertNuclear", "WeakDual.cylinderMeasurableSpace", "CylindricalMeasure", "charFn",
                       "Extends"],
              "IsHilbertNuclear: countable Hilbertian seminorm family generating the topology with Hilbert-Schmidt "
              "successive inclusions; cylinder sigma-algebra on the weak dual; CylindricalMeasure = marginals plus "
              "one linear consistency law; header: given marginals avoid finite-dimensional Bochner reconstruction."),
        local(src[2], ["extendsAlg_unique", "re_sum_charFn_sub_nonneg"],
              "Uniqueness of extensions on E -> R; positive-definiteness of every cylindrical charFn (proved, so "
              "the classical positive-definite hypothesis is a consequence of the given marginals).",
              header=False),
        local(src[3], ["gaussian", "gaussian_charFn", "eq_of_extends", "minlos_gaussian", "minlos_gaussian_unique",
                       "minlos_gaussian_real"],
              "Gaussian cylindrical measure from a symmetric PSD bilinear form; Gaussian Minlos corollary and "
              "uniqueness among extensions, cylinder sigma-algebra only. Its header still says the only "
              "IsHilbertNuclear instance is R (stale at this revision, see findings)."),
        local(src[4], ["isHilbertNuclear_real"], "Nuclearity of R (first in-tree instance).", header=False),
        local(src[5], ["RapidDecrease", "isHilbertNuclear_rapidDecrease", "separableSpace_rapidDecrease",
                       "minlos_rapidDecrease", "not_finiteDimensional"],
              "s with Hilbertian weighted l2 seminorms is separable countably-Hilbert nuclear and infinite-dimensional; "
              "Minlos specialised to s; header: Schwartz nuclearity and the Hermite isomorphism are not proved, "
              "completeness not proved, cylinder sigma-algebra only."),
        web(WIKI_NUCLEAR, "section Bochner-Minlos theorem; Examples (rapidly decreasing sequences)",
            "Characteristic functional (continuous, positive-definite, C(0)=1) on a nuclear space; existence and "
            "uniqueness of the probability measure on the dual with C as Fourier-Stieltjes transform; Gaussian "
            "case called white noise measure; rapidly decreasing sequences listed as a nuclear space. Fetched via "
            "the redirect https://en.wikipedia.org/wiki/Bochner%E2%80%93Minlos_theorem. The page does not name "
            "the sigma-algebra."),
        web(WIKI_NOISE, "section on white noise measure",
            "Gaussian white noise on S'(R) has characteristic functional exp(-||phi||_2^2/2); existence and "
            "uniqueness attributed to the Bochner-Minlos-Sazanov theorem."),
    ],
    findings=("New entry. The in-tree theorem differs in input from the classical one, and the entry says so: "
              "it takes consistent finite-dimensional marginals (CylindricalMeasure) whose characteristic "
              "functional is then positive-definite by re_sum_charFn_sub_nonneg, instead of a bare positive-definite "
              "functional. Nuclear instances were checked by grep of 'IsHilbertNuclear' over PhysProof/ at the base "
              "revision: isHilbertNuclear_real (MinlosSupport.lean) and isHilbertNuclear_rapidDecrease (with its "
              "instance) only; no Schwartz-space instance. The work item's note 'only nuclear instance is s' is "
              "corrected to 'R and s'. GaussianCylindrical.lean's header and minlos_gaussian scope note still say R "
              "is the only instance; that is stale at d1e7780fc because RapidDecreaseNuclear.lean was written in "
              "parallel in session 1061 (reported, not edited: outside this claim). Uniqueness on the page refers to "
              "eq_of_extends, which holds for every cylindrical measure (not only Gaussian), on the cylinder "
              "sigma-algebra. The bare 'Bochner–Minlos' match term is kept because every corpus occurrence found "
              "refers to this theorem or its hypotheses; it does not collide with bochner-integral's 'Bochner "
              "integral'."),
))

# 4 ------------------------------------------------------------------ white noise
src = [MEAS + "RapidDecreaseWhiteNoise.lean", MEAS + "RapidDecreaseNuclear.lean", MEAS + "GaussianCylindrical.lean",
       "PhysProof/Physics/QFT/HKClustering/WhiteNoise.lean",
       "PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcastPointerAlgebra.lean"]
ENTRIES.append(dict(
    id="white-noise",
    title="White noise (Gaussian white noise)",
    category={"id": "sec-math", "title": "Mathematical foundations"},
    aliases=["white-noise measure", "uncorrelated noise", "i.i.d. noise"],
    match_terms=["white noise", "white-noise", "Gaussian white noise", "discrete white noise"],
    code_terms=["whiteNoise_exists", "whiteNoise_unique"],
    html=(
        '<p class="entry-definition"><strong>White noise</strong> is a random signal whose values at distinct times '
        'or indices have mean zero, a common variance and no correlation, so its power spectrum is flat. In '
        '<strong>Gaussian white noise</strong> the values are jointly Gaussian, hence independent. In continuous '
        r'time it is not a function: Gaussian white noise on $\mathbb R$ is a random tempered distribution $w$ with '
        r'$\mathbb E\,e^{i\langle w,\varphi\rangle}=e^{-\|\varphi\|_2^2/2}$ and formal covariance $\delta(t-s)$; its '
        'law exists and is unique by the Bochner–Minlos theorem.</p>\n'
        '<p class="entry-scope"><code>whiteNoise_exists</code> and <code>whiteNoise_unique</code> give exactly one '
        "probability measure on the dual $s'$ of the rapidly decreasing sequences (cylinder σ-algebra) whose finite "
        'marginals are the centred Gaussians with covariance <code>ell2Cov</code> $(f,g)=\\sum_n f_ng_n$; its '
        r'characteristic functional is $e^{-\sum_n f_n^2/2}$. This is discrete white noise. That the coordinates '
        r'$\omega(\delta_n)$ are independent standard Gaussians is the classical reading, not a stated theorem, and '
        r"nothing carries the measure to $\mathcal S'(\mathbb R)$.</p>" '\n'
        '<p class="entry-scope">The phrase is also used loosely: <code>noisyZ</code> is an equal mixture of a Z-basis '
        'record state and the maximally mixed two-qubit state, and the coin net in <code>HKClustering/WhiteNoise.lean</code> puts '
        'independent fair coins at the points of Minkowski space. Neither is the Gaussian measure above.</p>\n'
        + details("white-noise",
                  'White noise is static with no memory: the hiss at one instant says nothing about the next, and '
                  'every pitch is equally loud. The picture fails in continuous time, where a single instant would '
                  'have infinite variance; only averages against test functions are genuine random numbers. '
                  'Fidelity: 80/100.') + '\n'
        f'<p class="entry-references">Source review: {code(*src)}; {link(WIKI_NOISE, "White noise")}; '
        f'{link(WIKI_NUCLEAR, "Nuclear space")}.</p>'
        '<p>Related: <a href="#gaussian-measure">Gaussian measure</a> · <a href="#characteristic-function">'
        'characteristic function</a> · <a href="#distribution">distribution theory</a>.</p>\n'),
    source_references=src,
    sources_evidence=[
        local(src[0], ["whiteNoise_exists", "whiteNoise_unique"],
              "Existence and uniqueness of the probability measure on WeakDual R RapidDecrease (cylinder "
              "sigma-algebra) extending gaussian ell2Cov, with charFn exp(-(ell2Cov f f)/2). The header's sentence "
              "'In coordinates this is a sequence of independent standard Gaussians' is prose, not a theorem; the "
              "header disclaims Schwartz space, free field and Borel statements."),
        local(src[1], ["RapidDecrease", "unitSeq", "ell2Cov", "ell2Cov_eq_tsum", "ell2Cov_symm", "ell2Cov_nonneg",
                       "continuous_ell2Cov_self"],
              "The l2 covariance sum_n f_n g_n on s and the three hypotheses of minlos_gaussian; header: under the "
              "absent Hermite isomorphism it would be the L2(R) white-noise covariance. A concrete example checks "
              "ell2Cov (unitSeq 1) (unitSeq 1) = 1; no theorem states the identity covariance of all unit "
              "sequences or independence of coordinates."),
        local(src[2], ["gaussian", "gaussian_charFn", "minlos_gaussian_unique"],
              "Marginals of gaussian B are centred multivariate Gaussians with Gram covariance; uniqueness among "
              "extensions on the cylinder sigma-algebra; Gaussianity of the measure beyond its marginals not stated."),
        local(src[3], ["coin", "μ"],
              "A different object in a file named WhiteNoise.lean: independent fair Bool coins at every point of "
              "Minkowski space (Measure.infinitePi), used as a commutative Haag-Kastler-style net; not Gaussian, "
              "not a measure on a dual space."),
        local(src[4], ["noisyZ"],
              "Quantum-information usage: noisyZ = ensembleMean fairWeights ![zPair, uniformQubit.prod uniformQubit], "
              "docstring 'with independent white noise mixed in'; uniformQubit is (1/2) I (uniformQubit_matrix).",
              header=False),
        web(WIKI_NOISE, "mathematical definitions: white noise vector, discrete-time, continuous-time, "
                        "white noise measure",
            "Zero mean, finite common variance, uncorrelated (weak sense) or independent (strict sense); jointly "
            "Gaussian uncorrelated implies independent; continuous-time white noise is not a function, formal "
            "covariance delta; Gaussian white noise as a random tempered distribution with characteristic "
            "functional exp(-||phi||_2^2/2), existence and uniqueness by Bochner-Minlos-Sazanov."),
        web(WIKI_NUCLEAR, "section Bochner-Minlos theorem (white noise measure example)",
            "The Gaussian measure with characteristic function exp(-||y||_H0^2/2) on the dual of a countably-Hilbert "
            "nuclear space is called the white noise measure."),
    ],
    findings=("New entry. The scope paragraph does not state coordinate independence as proved: what is proved is "
              "existence and uniqueness of the extension of gaussian ell2Cov, whose finite marginals are centred "
              "Gaussians with Gram covariance (definitional, gaussian_marginal). Independence of the coordinates "
              "omega(delta_n) follows classically from identity covariance of jointly Gaussian variables, but no "
              "declaration at the base revision states either the identity covariance of all unit sequences or "
              "independence (grep for unitSeq/ell2Cov; the only related item is a concrete example at n = 1). Two "
              "other in-tree senses of the phrase are routed explicitly so the popup does not mislead there: the "
              "quantum admixture of the maximally mixed state (noisyZ) and the independent-coin net of "
              "HKClustering/WhiteNoise.lean. The information-theoretic usage in SchmidhuberCompiled.lean and "
              "BayesMixture.lean ('white noise is boring') is covered by the general definition paragraph and is "
              "not cited. Repeating the Bochner-Minlos name here links conceptually to minlos-theorem; no explicit "
              "anchor to it is written, so this fragment can be inserted without the others."),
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
