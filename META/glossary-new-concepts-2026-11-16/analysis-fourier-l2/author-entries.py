#!/usr/bin/env python3
"""Author three new glossary entry fragments and their version-2 review receipts.

Run from the worktree root:
  python3 META/glossary-new-concepts-2026-11-16/analysis-fourier-l2/author-entries.py

Adapted from META/glossary-new-concepts-2026-11-15/author-entries.py (same receipt and
binding format) with BASE = d1e7780fc. Every local source is read from Git at BASE (not
the working tree), its SHA-256 is recorded, and every cited declaration is located by
line in that exact content; a missing declaration aborts the run. External URLs are
recorded with the date they were fetched in this review (2026-11-19 UTC). Outputs:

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
WORKTREE = HERE.parent.parent.parent
OUT_REL = "META/glossary-new-concepts-2026-11-16/analysis-fourier-l2"
BASE = "d1e7780fc2626629b561abfc788240c4de5af4c3"
DATE = "2026-11-19"
MATHLIB = "9d581dfff2e41de989072ea63abf3daf69311520"
RAW = f"https://raw.githubusercontent.com/leanprover-community/mathlib4/{MATHLIB}/"

SCOPE = ("Direct inspection of the cited local definitions, theorem statements and module headers "
         "at the recorded revision, plus the external pages fetched on 2026-11-19 (UTC) for the general "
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
    return {"path_or_url": url, "revision_or_access_date": f"Accessed {DATE} UTC (fetched in this review)",
            "lines_or_sections": sections, "supports": supports}


_leaves: list[str] = []


def code(*paths: str) -> str:
    """Compact file names for the visible reference line (full paths stay in source_references).

    The leaf is used alone when it is unique in PhysProof/ at BASE, else parent/leaf."""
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


# --------------------------------------------------------------------------- entries

WIKI_FT = "https://en.wikipedia.org/wiki/Fourier_transform"
WIKI_RL = "https://en.wikipedia.org/wiki/Riemann%E2%80%93Lebesgue_lemma"
WIKI_LP = "https://en.wikipedia.org/wiki/Lp_space"
WIKI_SOT = "https://en.wikipedia.org/wiki/Strong_operator_topology"
ML_FT = RAW + "Mathlib/Analysis/Fourier/FourierTransform.lean"
ML_RL = RAW + "Mathlib/Analysis/Fourier/RiemannLebesgueLemma.lean"
ML_CIRCLE = RAW + "Mathlib/Analysis/Fourier/AddCircle.lean"
ML_LP = RAW + "Mathlib/MeasureTheory/Function/LpSpace/Basic.lean"
ML_L2 = RAW + "Mathlib/MeasureTheory/Function/L2Space.lean"
ML_PW = RAW + "Mathlib/Topology/Algebra/Module/Spaces/PointwiseConvergenceCLM.lean"

FF = "PhysProof/Physics/QFT/FreeField/"
UO = "PhysProof/Analysis/UnboundedOperator/"
SHELL = FF + "ScalarMassShell.lean"
PHASE = UO + "PhaseMultiplicationOnL2.lean"
PVM = UO + "MeasurableMapPVMOnL2.lean"
CYL = "PhysProof/Analysis/Measure/Cylindrical.lean"

ENTRIES = []

# 1 ------------------------------------------------------------------ Fourier transform
src = [SHELL, "PhysProof/Physics/QFT/HKClustering/WightmanFreeRealization.lean",
       "PhysProof/Physics/QFT/HKClustering/Commutation.lean", UO + "MomentumOperatorSpectrum.lean", "PhysProof/Analysis/Measure/GaussianTimeLocalization.lean",
       "PhysProof/Analysis/ComplexAnalysis/UniformStripFourierExtension.lean", UO + "WeightedPhaseWeakMixing.lean",
       CYL]
ENTRIES.append(dict(
    id="fourier-transform",
    title="Fourier transform (2π convention) and Fourier series",
    category={"id": "sec-math", "title": "Mathematical foundations"},
    aliases=["Fourier analysis", "Fourier coefficients", "Fourier integral", "inverse Fourier transform"],
    match_terms=["Fourier transform", "Fourier transforms", "Fourier series", "Riemann–Lebesgue lemma"],
    code_terms=["fourierIntegral", "fourierInv", "fourierCoeff"],
    html=(
        '<p class="entry-definition">The <strong>Fourier transform</strong> splits a function into plane '
        r'waves. In the ordinary-frequency convention $\hat f(\xi)=\int f(x)\,e^{-2\pi i\langle x,\xi\rangle}dx$, '
        r'with the opposite sign in the inverse and no prefactors, so $\xi$ counts cycles per unit; angular '
        r'conventions put $\omega=2\pi\xi$. A <strong>Fourier series</strong> is the periodic analogue, with '
        r'coefficients $\int_0^1e^{-2\pi ikt}f(t)\,dt$. The <strong>Riemann–Lebesgue lemma</strong> '
        r'says $\hat f(\xi)\to0$ as $|\xi|\to\infty$ for integrable $f$, with no rate.</p>' '\n'
        r'<p class="entry-scope">Mathlib’s transform uses this convention; on the free scalar field its $2\pi$ sets '
        r'mass units. On the mass shell, time shifts by $t$ multiply inverse transforms of '
        r'<a href="#schwartz-space">Schwartz</a> test functions by $e^{2\pi it\omega_p}$ '
        r'(<code>massShellRestrictionFn_timeTranslation</code>), so one-particle energy is $2\pi\omega_p\ge2\pi m$, '
        r'and the allowed <a href="#mass-gap">gap</a> and commutation-clustering rates are exactly '
        r'$0&lt;\Delta\le2\pi m$ (<code>freeWightman_hasMassGap_iff</code>, <code>hasCommutationClustering_iff</code>). '
        r'<code>momentumOperator</code>, built from Mathlib’s $L^2$ Fourier isometry, is momentum at '
        r'$\hbar=1/2\pi$.</p>' '\n'
        r'<p class="entry-scope">Some docstrings’ Fourier transforms are angular: '
        r'<a href="#characteristic-function">characteristic functions</a> (<code>charFn_eq_of_extends</code>) use '
        r'$e^{+i\langle x,\xi\rangle}$. <code>kernel_fourier</code> takes a '
        r'Gaussian of variance $2\varepsilon$ to $e^{-4\pi^2\varepsilon\xi^2}$, not the angular '
        r'$e^{-\varepsilon\xi^2}$ (<code>kernel_fourier_angular</code>). <code>coefficient_eq_fourierCoeff</code> '
        'and <code>tendsto_inner_phaseL2_atTop</code> use Mathlib’s circle coefficients and '
        'Riemann–Lebesgue.</p>\n'
        + details("fourier-transform",
                  'A chord heard as separate notes: the transform says how much of each pure tone is present. '
                  'Measuring pitch in cycles per second instead of radians per second is the 2π convention, so '
                  'any rate read off a phase gains a factor 2π when it is converted into the angular units of a '
                  'Hamiltonian. The picture leaves out convergence, the L² extension and the choice of sign. '
                  'Fidelity: 80/100.') + '\n'
        f'<p class="entry-references">Source review: {code(*src)}; {link(ML_FT, "Mathlib FourierTransform.lean")}; '
        f'{link(WIKI_FT, "Fourier transform")}.</p>'
        '\n'),
    source_references=src,
    sources_evidence=[
        local(src[0], ["massShellMeasure", "massShellRestrictionFn", "massShellRestrictionFn_timeTranslation"],
              "massShellRestrictionFn is FourierTransform.fourierInv of the complexified test function on the "
              "forward shell (docstring: kernel e^{+2 pi i <x,xi>}); a time shift by t multiplies it by "
              "exp(i * 2 pi t omega_p) (statement); the docstring derives the generator 2 pi omega_p >= 2 pi m and "
              "says 'with Mathlib's 2 pi normalisation the one-particle energy is 2 pi omega_p, so the sharp mass "
              "gap of the intended model is 2 pi m'."),
        local(src[1], ["freeWightman", "freeWightman_hasMassGap_iff"],
              "(freeWightman m hm).hasMassGap Delta <-> 0 < Delta and Delta <= 2 * Real.pi * m (statement); "
              "#print axioms line present for it, not replayed here."),
        local(src[2], ["HasCommutationClustering", "hasCommutationClustering_iff"],
              "HasCommutationClustering (theory m hm) Delta <-> 0 < Delta and Delta <= 2 * Real.pi * m for the "
              "free net (statement)."),
        local(src[3], ["momentumOperator"],
              "momentumOperator := conjugate (Lp.fourierTransformₗᵢ ℝ ℂ).symm positionOperator; header honesty "
              "note: under Mathlib's e^{-2 pi i x xi} convention it is the physicist's momentum with hbar = 1/(2 pi); "
              "the derivative characterization is not proved there."),
        local(src[4], ["kernel", "kernel_fourier_angular", "kernel_fourier"],
              "kernel eps = gaussianPDFReal 0 (2 eps) (variance 2 eps); its integral against exp(i xi s) is "
              "exp(-eps xi^2) and against exp(i (-2 pi xi) s) is exp(-4 pi^2 eps xi^2); docstring: 'Mathlib's Fourier "
              "frequency is multiplied by 2 pi, including the minus sign'."),
        local(src[5], ["character", "character_real", "coefficient", "coefficient_eq_fourierCoeff"],
              "character k z = exp(2 pi i k z) agrees with Mathlib's fourier k on the unit circle; the unit-interval "
              "coefficient int_0^1 character(-k) t * F t equals fourierCoeff g k."),
        local(src[6], ["tendsto_inner_phaseL2_atTop", "intervalPacket_zero_frequency_not_mixing"],
              "For e != 0 the matrix coefficient <f, phaseL2 (2 pi <p,e>) t g> tends to 0 as t -> infinity, via "
              "Mathlib's tendsto_integral_exp_inner_smul_cocompact (Riemann-Lebesgue); zero frequency does not mix."),
        local(src[7], ["charFn_eq_of_extends"],
              "Docstring: 'the characteristic functional of mu at f : E equals the Fourier transform "
              "∫ ω, exp(ω(f) · i) dν(ω)'; statement: μ.charFn f = ∫ ω, Complex.exp (↑(ω f) * Complex.I) ∂ν. An "
              "in-tree integral called a Fourier transform that uses the angular kernel e^{+i<x,xi>} with no 2 pi, "
              "so 'PhysProof uses Mathlib's convention' is not true of every in-tree Fourier transform.",
              header=False),
        web(ML_FT, "module docstring (Real.fourierChar = fun x => exp((2 * pi * x) * I)); instFourierTransform; "
            "fourier_eq'; fourierInv_eq'",
            "Mathlib's 𝓕 f w = ∫ exp(-2 pi i <v,w>) f v (volume measure, no prefactor) and 𝓕⁻ with +2 pi i; same "
            "text as the local Mathlib checkout at the lake-manifest revision."),
        web(ML_RL, "module docstring; Real.zero_at_infty_fourier; tendsto_integral_exp_inner_smul_cocompact",
            "Riemann-Lebesgue lemma in Mathlib for finite-dimensional real spaces, same 2 pi convention; "
            "'only interesting for L¹ functions'."),
        web(ML_CIRCLE, "module docstring: fourier n = exp(2 pi i n x / T); haarAddCircle total measure 1; "
            "fourierBasis; hasSum_fourier_series_L2",
            "Fourier series convention on AddCircle T with probability Haar measure."),
        web(WIKI_FT, "definition (Eq. 1); angular-frequency conventions; Plancherel and unitarity; "
            "Riemann-Lebesgue lemma",
            "Ordinary-frequency convention with e^{-i 2 pi xi x}, conventions with omega = 2 pi xi, unitarity on L² "
            "without renormalizing the measure, decay of the transform of an integrable function."),
        web(WIKI_RL, "statement; interval version for Fourier coefficients",
            "f in L¹ implies f-hat continuous and vanishing at infinity; the page states only the limit, no rate."),
    ],
    findings=("New entry. The convention is quoted from pinned Mathlib (fourier_eq', fourierInv_eq') and checked "
              "against the local checkout. The definition paragraph states the ordinary-frequency convention as a "
              "convention and names no PhysProof object; the scope paragraphs say where PhysProof applies Mathlib's "
              "transform. Every '2 pi m' claim is the literal statement of the cited declaration "
              "(freeWightman_hasMassGap_iff, hasCommutationClustering_iff) or the "
              "massShellRestrictionFn_timeTranslation phase (its test function f : SchwartzSpace4); the generator "
              "reading 2 pi omega_p >= 2 pi m is the docstring's derivation and is consistent with the gap theorem. "
              "A third 2 pi m instance, the matching Euclidean Yukawa mass "
              "(FreeScalarSchwartzTie.yukawaDispersion_two_pi_mul), was cut from the page for popup length and is "
              "not part of this review's bound sources. "
              "momentumOperator's hbar = 1/(2 pi) reading is its own header's honesty note. Rejected wording: an "
              "earlier draft said 'no L² Fourier transform is used in PhysProof'; grep found "
              "MomentumOperatorSpectrum and FreeKineticCore using Lp.fourierTransformₗᵢ, so the clause was replaced "
              "by the momentumOperator sentence. Rejected wording: 'in angular units the gap is m' is false; the "
              "Stone generator is already angular and its gap is 2 pi m. Repair round (independent verifiers, "
              "2026-11-19): (1) the definition paragraph said 'Mathlib's version, which PhysProof uses'; that is "
              "false as a universal, since in-tree docstrings also call angular integrals Fourier transforms "
              "(Cylindrical.lean CylindricalMeasure.charFn_eq_of_extends, bound here; also GaussianMeasure.lean "
              "GaussianMeasure.charFun_withDensity and charFun_map_translate, Mathlib's charFun with "
              "exp(<x,xi> I), seen at the base revision but not bound, for popup length) and "
              "kernel_fourier_angular integrates against exp(i xi s). The claim was moved out of the definition, "
              "narrowed to 'Mathlib's transform uses this convention; on the free scalar field its 2 pi sets mass "
              "units', and a scope sentence now names the angular counterexample. (2) 'a gap M needs m = M/2 pi' "
              "contradicted the iff stated just before it (hasMassGap M holds for every M in (0, 2 pi m], so a gap "
              "M needs only m >= M/2 pi; m = M/2 pi holds for the sharp gap). The clause was removed rather than "
              "restated, because the exact iff 0 < Delta <= 2 pi m it paraphrased is on the page. The Schwartz-space "
              "and mass-gap links moved inline from the Related line, and the characteristic-function link now "
              "sits on the angular counterexample."),
))

# 2 ------------------------------------------------------------------ L²(μ)
src = [PHASE, PVM, SHELL]
ENTRIES.append(dict(
    id="l2-function-space",
    title="L²(μ) space (square-integrable functions)",
    category={"id": "sec-math", "title": "Mathematical foundations"},
    aliases=["L² space", "L2 space", "Lebesgue space L²", "Lp ℂ 2 μ", "square-integrable"],
    match_terms=["L²(μ)", "square-integrable function", "square-integrable functions"],
    code_terms=[],
    html=(
        r'<p class="entry-definition">For a measure $\mu$, <strong>$L^2(\mu)$</strong> consists of the measurable '
        r'functions with $\int|f|^2\,d\mu&lt;\infty$, two functions being the same element when they agree '
        r'$\mu$-almost everywhere; without that identification $\|f\|_2=(\int|f|^2d\mu)^{1/2}$ would not be a '
        r'norm. With $\langle f,g\rangle=\int\overline f\,g\,d\mu$ it is complete, a '
        '<a href="#hilbert-space">Hilbert space</a>. The <a href="#lp-space">ℓ² space</a> of sequences is the '
        'counting-measure case.</p>\n'
        '<p class="entry-scope">Mathlib’s <code>Lp ℂ 2 μ</code> is this quotient for any measure, finite or not. '
        'Its elements have values only almost everywhere, so formulas for representatives hold a.e. '
        '(<code>phaseL2_coeFn</code>, <code>indicatorOp_coeFn</code>), and on Lebesgue measure the multiplication '
        r'projection for the point $\{0\}$ is zero (<code>singleton_zero</code>). The free scalar’s '
        r'one-particle space is $L^2$ of the mass-shell measure $d^3p/2\omega_p$ (<code>OneParticleSpace</code>), '
        r'and multiplication by $e^{it\omega}$ for a measurable, even unbounded, real $\omega$ is an isometry of '
        r'$L^2$ of any measure (<code>isometry_phaseL2</code>).</p>' '\n'
        + details("l2-function-space",
                  'Two recordings that differ only at isolated instants carry the same energy, and an energy '
                  'measurement cannot tell them apart; L² keeps exactly what such measurements see, so functions '
                  'that differ on a set of measure zero are one vector. The picture leaves out completeness, '
                  'which is what makes it a Hilbert space. Fidelity: 78/100.') + '\n'
        r'<p><strong>Example.</strong> The indicator of $[0,1)$ is a unit vector of $L^2(\mathbb R)$ '
        '(<code>norm_packet</code>); the indicator of the rationals is its zero vector, because the rationals '
        'form a null set.</p>\n'
        f'<p class="entry-references">Source review: {code(*src)}; {link(ML_LP, "Mathlib LpSpace/Basic.lean")}; '
        f'{link(WIKI_LP, "Lp space")}.</p>'
        '<p>Related: <a href="#measure-theory">measure theory</a> · '
        '<a href="#orthogonal-projection">orthogonal projection</a> · '
        '<a href="#diagonal-operator">multiplication operator</a>.</p>\n'),
    source_references=src,
    sources_evidence=[
        local(src[0], ["lp2_norm_sq_integral", "phaseSymbol", "phaseL2", "phaseL2_coeFn", "isometry_phaseL2"],
              "Phase multiplication on Lp ℂ 2 μ for an arbitrary measure: the representative formula holds only "
              "=ᵐ[μ]; ||f||² = ∫ ||f x||² dμ; the operator is an isometry for every measurable real frequency "
              "(header: no finite measure or bounded frequency assumed)."),
        local(src[1], ["indicatorOp", "indicatorOp_coeFn", "packet", "norm_packet", "singleton_zero"],
              "Indicator multipliers on Lp ℂ 2 μ act a.e.; packet = indicatorConstLp of Ico 0 1 in L²(ℝ, volume) "
              "with norm 1; the pulled-back spectral projection of the singleton {0} is zero on Lebesgue measure "
              "(proof via Measure.ae_ne)."),
        local(src[2], ["massShellMeasure", "OneParticleSpace"],
              "massShellMeasure = volume.withDensity (1/(2 omega_p)) on R^3; OneParticleSpace m hm := "
              "Lp ℂ 2 (massShellMeasure m hm) with Mathlib's L² inner product and completeness instances."),
        web(ML_LP, "module docstring: Lp E p μ as subtype of α →ₘ[μ] E with finite eLpNorm; notation α →₂[μ] E; "
            "ext via a.e. equality of coercions",
            "Mathlib's Lp is a space of a.e.-equivalence classes; equality is a.e. equality."),
        web(ML_L2, "module docstring; inner_def",
            "Lp E 2 μ is an inner product space with inner f g = ∫ ⟪f a, g a⟫ dμ (Mathlib's inner product is "
            "conjugate-linear in the first slot, RCLike.inner_apply' in the local checkout)."),
        web(WIKI_LP, "Lp spaces and Lebesgue integrals (quotient by null functions); Hilbert space p = 2; "
            "Riesz-Fischer; counting measure gives sequence spaces",
            "a.e. quotient needed for a norm; L² is a Hilbert space; completeness; ℓ² as the counting-measure case."),
    ],
    findings=("New entry. The lp-space entry keeps the sequence space ℓ² and its match term 'ℓ² space'; this "
              "entry takes 'L²(μ)' and 'square-integrable function(s)', never bare 'L2' or 'Lp' (bare 'L2' is also "
              "rejected by the coverage checker as a short match term, see the validator control). The proposed "
              "match terms 'L² space' and 'L² spaces' were moved to search aliases: the browser matcher and the "
              "coverage checker normalize with NFC and keep 'L² space' distinct from lp-space's 'ℓ² space', but "
              "scripts/check-glossary-semantic.py normalizes link labels with NFKC, which folds both to 'l2 space', "
              "so as match terms they would make the semantic linter blind to a link labelled 'ℓ² space' or "
              "'L² space' that targets the wrong one of the two entries (validator: semantic-label-conflation and "
              "its controls). Corpus reach of 'L² space' was 1 mention, 'L² spaces' 0, against 21 for 'L²(μ)'. The inner-product formula follows Mathlib's convention (conjugate in "
              "the first slot), which differs from the fetched Wikipedia page's ∫ f conj(g); both define the same "
              "Hilbert space. The example's 'rationals are a null set' is elementary measure theory, not a cited "
              "PhysProof theorem; the in-tree example is norm_packet. 'Infinite measure' is not claimed for the "
              "mass-shell measure, since no cited declaration states it."),
))

# 3 ------------------------------------------------------------------ strong operator topology
src = ["PhysProof/Analysis/CStarAlgebra/StrongExponentialApproximation.lean", PVM,
       UO + "StonesTheorem.lean", PHASE]
ENTRIES.append(dict(
    id="strong-operator-topology",
    title="Strong operator topology (strong convergence of operators)",
    category={"id": "sec-math", "title": "Mathematical foundations"},
    aliases=["SOT", "pointwise convergence of operators", "strong convergence"],
    match_terms=["strong operator topology", "strong operator convergence"],
    code_terms=[],
    html=(
        r'<p class="entry-definition">Bounded operators $T_a$ converge to $T$ in the <strong>strong operator '
        r'topology</strong> when $\|T_ax-Tx\|\to0$ for every fixed vector $x$: the topology of pointwise '
        r'convergence, generated by the seminorms $T\mapsto\|Tx\|$. It is weaker than the operator-norm topology, '
        r'which needs $\sup_{\|x\|\le1}\|T_ax-Tx\|\to0$. On $\ell^2$ the projections $P_n$ onto the first $n$ '
        r'coordinates converge strongly to the identity, yet $\|I-P_n\|=1$ for every $n$.</p>' '\n'
        '<p class="entry-scope">Mathlib gives continuous linear maps the operator-norm topology; the strong one is '
        r'the separate type <code>PointwiseConvergenceCLM</code>. The PhysProof results below state it directly, as '
        r'$T_av\to T_0v$ for each $v$ along a filter. Countable additivity of indicator projections on $L^2$ is such '
        'a limit (<code>indicatorOp_iUnion_disjoint</code>), and a <a href="#one-parameter-unitary-group">strongly '
        r'continuous unitary group</a> has $t\mapsto U(t)x$ continuous for each $x$ '
        '(<code>StronglyContUnitaryGroup</code>), as phase multiplication does (<code>continuous_phaseL2_apply</code>).'
        '</p>\n'
        '<p class="entry-scope"><code>tendsto_exp_apply_of_uniform_bound</code> carries strong convergence through '
        r'the exponential series, $e^{T_a}v\to e^{T_0}v$, under a uniform bound $\|T_a\|\le C$ and with no '
        r'norm-convergence premise. The $P_n$ example is a textbook fact, not a cited PhysProof theorem.</p>' '\n'
        + details("strong-operator-topology",
                  'Checking a set of lenses scene by scene: for every fixed scene the image eventually comes into '
                  'focus, but there may be no single moment at which all scenes are sharp together, which is what '
                  'norm convergence demands. The picture leaves out the uniform bound that the exponential '
                  'result assumes. Fidelity: 75/100.') + '\n'
        f'<p class="entry-references">Source review: {code(*src)}; {link(ML_PW, "Mathlib PointwiseConvergenceCLM.lean")}; '
        f'{link(WIKI_SOT, "Strong operator topology")}.</p>'
        '<p>Related: <a href="#pvm">projection-valued measure</a> · '
        '<a href="#bounded-unbounded-operator">bounded operator</a> · '
        '<a href="#filter-tendsto">Tendsto</a>.</p>\n'),
    source_references=src,
    sources_evidence=[
        local(src[0], ["tendsto_apply_of_bound", "tendsto_pow_apply", "tendsto_exp_apply_of_uniform_bound",
                       "tendsto_expRealPart_apply"],
              "Strong convergence written as ∀ v, Tendsto (fun a => T a v) l (𝓝 (T₀ v)) along an arbitrary filter "
              "l; with hbound : ∀ a, ‖T a‖ ≤ C it passes to varying vectors, powers and exp; "
              "tendsto_expRealPart_apply's docstring: 'with no norm-convergence premise'."),
        local(src[1], ["indicatorOp_iUnion_disjoint"],
              "Partial sums of indicator projections converge to the projection of the union, vector by vector "
              "(docstring: 'Countable disjoint additivity is strong convergence in the completed L² norm').",
              header=False),
        local(src[2], ["StronglyContUnitaryGroup", "field:strong_continuity"],
              "Structure docstring: continuous in the strong operator topology; field strong_continuity : "
              "∀ (x : H), Continuous (fun t => (U t).toClm x).", header=False),
        local(src[3], ["continuous_phaseL2_apply"],
              "Every orbit t ↦ phaseL2 ω hω t f is norm-continuous even for unbounded frequency (strong continuity)."),
        web(ML_PW, "docstring of PointwiseConvergenceCLM; notation E →SLₚₜ[σ] F; tendsto_iff_forall_tendsto",
            "Mathlib's topology of pointwise convergence on continuous linear maps, 'sometimes also called the "
            "strong operator topology'; the canonical map from E →SL[σ] F is continuous (bounded convergence is "
            "stronger)."),
        web(WIKI_SOT, "lead and definition",
            "Locally convex topology induced by seminorms T ↦ ‖Tx‖; topology of pointwise convergence; weaker than "
            "the norm topology. The page gives no strong-but-not-norm example."),
    ],
    findings=("New entry. The P_n example is verified by hand, not sourced: ‖(I−P_n)x‖² = Σ_{k>n}|x_k|² → 0 for "
              "x ∈ ℓ², while (I−P_n)e_{n+1} = e_{n+1} gives ‖I−P_n‖ = 1; the entry labels it a textbook fact. A grep "
              "of PhysProof/ at the base revision finds no use of PointwiseConvergenceCLM as an operator topology "
              "(only the tempered-distribution docstrings mention →Lₚₜ) and no formalized strong-but-not-norm "
              "counterexample; the entry does not assert either negative, so it cannot go stale on them. "
              "'strongly continuous unitary group' remains a match term of one-parameter-unitary-group and is "
              "linked there, not claimed here. The one-parameter-unitary-group and pvm entries already use the "
              "phrase 'strong operator topology'; this entry gives them a definition to point at. 'Mathlib gives "
              "continuous linear maps the operator-norm topology' was checked in the local Mathlib checkout, "
              "Mathlib/Analysis/Normed/Operator/Basic.lean: the operator-norm PseudoMetricSpace instance is built "
              "with .replaceUniformity and uniformity_eq_seminorm, so for normed spaces it induces the existing "
              "(bounded-convergence) topology on E →SL[σ] F."),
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
