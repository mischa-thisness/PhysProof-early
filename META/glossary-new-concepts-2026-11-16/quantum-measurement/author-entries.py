#!/usr/bin/env python3
"""Author three glossary entry fragments (POVM, trace distance and the Helstrom
measurement, Holevo quantity) and their version-2 review receipts.

Run from the worktree root:
  python3 META/glossary-new-concepts-2026-11-16/quantum-measurement/author-entries.py

Every local source is read from Git at BASE (not the working tree); its SHA-256 is
recorded, and every cited declaration, structure field or binder is located by line
in that exact content. A missing declaration aborts the run. External URLs are
recorded with the date they were fetched for this review (2026-11-18). Outputs:

  reviews/<id>.json   authored review receipt (immutable once hashed)
  entries/<id>.json   insert-ready entry for dashboard/src/data/glossary-entries.json,
                      carrying the schema_version 2 binding to its receipt

The entry fingerprint is computed by the repository's own checker
(scripts/check-glossary-coverage.py, entry_fingerprint), loaded read-only.
"""
from __future__ import annotations

import hashlib
import importlib.util
import json
import re
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
WORKTREE = HERE.parents[2]
OUT_REL = "META/glossary-new-concepts-2026-11-16/quantum-measurement"
BASE = "d1e7780fc2626629b561abfc788240c4de5af4c3"
DATE = "2026-11-18"

SCOPE = ("Direct inspection of the cited local definitions, theorem statements, docstrings and module "
         "headers at the recorded revision, of the Lean-QuantumInfo dependency files at the revision "
         "pinned in lake-manifest.json (read from the local package checkout), plus the external pages "
         "fetched on 2026-11-18 for the general definitions. The review checks the glossary wording "
         "against those sources; it is not a new kernel replay, compiler run, axiom census or "
         "independent confirmation of imported dependencies.")
EDITORIAL = ("Definition, visible scope paragraphs, example, analogy and explicit matching phrases reviewed "
             "together for overclaim, stale status and collisions with existing vocabulary; formal results "
             "kept separate from the general concept and from what is not formalized.")

# --------------------------------------------------------------------------- sources

_cache: dict[str, bytes] = {}


def base_bytes(path: str) -> bytes:
    if path not in _cache:
        _cache[path] = subprocess.run(["git", "-C", str(WORKTREE), "show", f"{BASE}:{path}"],
                                      check=True, capture_output=True).stdout
    return _cache[path]


DECL = r"^[ \t]*(?:@\[[^\]]*\][ \t]*)?(?:(?:private|protected|noncomputable|unsafe|partial)[ \t]+)*" \
       r"(?:theorem|lemma|def|abbrev|structure|instance|class|axiom|inductive|opaque)[ \t]+(?:[\w.']+\.)?{name}(?![\w'])"


def pattern_for(name: str) -> str:
    """Declaration, `field:<name>` (structure field), `binder:<name>` (explicit hypothesis)
    or `text:<regex>` (a literal locator in a non-Lean file)."""
    if name.startswith("field:"):
        return r"^[ \t]+" + re.escape(name[6:]) + r"[ \t]*:"
    if name.startswith("binder:"):
        return r"\(" + re.escape(name[7:]) + r"[ \t]*:"
    if name.startswith("text:"):
        return name[5:].split("::", 1)[0]
    return DECL.format(name=re.escape(name))


def locate(path: str, name: str) -> int:
    """1-based line of a locator in the BASE file; aborts if absent."""
    text = base_bytes(path).decode()
    m = re.search(pattern_for(name), text, re.M)
    if not m:
        sys.exit(f"locator not found at {BASE[:9]}: {path} :: {name}")
    return text.count("\n", 0, m.start()) + 1


def label(name: str) -> str:
    for prefix in ("field:", "binder:"):
        if name.startswith(prefix):
            return name[len(prefix):]
    if name.startswith("text:"):
        return "entry " + name.split("::", 1)[-1] if "::" in name else "pinned entry"
    return name


def local(path: str, names: list[str], supports: str, header: bool = True) -> dict:
    data = base_bytes(path)
    parts = ["module header"] if header else []
    parts += [f"{label(n)} (line {locate(path, n)})" for n in names]
    return {"path_or_url": path,
            "sha256_if_local": hashlib.sha256(data).hexdigest(),
            "revision_or_access_date": f"Git revision {BASE}",
            "lines_or_sections": "; ".join(parts),
            "supports": supports}


def web(url: str, sections: str, supports: str) -> dict:
    return {"path_or_url": url, "revision_or_access_date": f"Accessed {DATE} (fetched in this review)",
            "lines_or_sections": sections, "supports": supports}


def link(url: str, text: str) -> str:
    return f'<a href="{url}" target="_blank" rel="noopener">{text}</a>'


def details(id: str, text: str) -> str:
    return (f'<!--P:{id}--><details><summary>Intuition and limits</summary><div class="plain">'
            f'<p class="plain-text">{text}</p></div></details><!--/P-->')


def code_files(*paths: str) -> str:
    return ", ".join(f"<code>{p.rsplit('/', 1)[-1]}</code>" for p in paths)


# --------------------------------------------------------------------------- shared locators

QD = "PhysProof/Foundations/QuantumDarwinism/"
DISC = QD + "FiniteQuantumRecordDiscrimination.lean"
INFO = QD + "FiniteQuantumPOVMInformation.lean"
DECODE = QD + "FiniteQuantumPOVMDecoding.lean"
PDISC = QD + "FiniteQuantumProjectiveDiscord.lean"
PERFECT = QD + "FiniteQuantumPerfectRecords.lean"
HOLEVO = QD + "FiniteQuantumHolevoSaturation.lean"
DEPHASE = QD + "SpectrumBroadcastPointerDephasing.lean"
DIAG = QD + "SpectrumBroadcastDiagonalApproximation.lean"
QAPPROX = QD + "SpectrumBroadcastQuantumApproximation.lean"
SBS = QD + "SpectrumBroadcast.lean"
SHARP = QD + "ObjectivitySharpness.lean"
MANIFEST = "lake-manifest.json"
QI_PIN = r'text:"rev": "9eed7dc0387f29f24f6f746163d4d9613de0c680"::quantumInfo rev 9eed7dc'

WATROUS2 = "https://cs.uwaterloo.ca/~watrous/TQI/TQI.2.pdf"
WATROUS3 = "https://cs.uwaterloo.ca/~watrous/TQI/TQI.3.pdf"
WATROUS5 = "https://cs.uwaterloo.ca/~watrous/TQI/TQI.5.pdf"
WIKI_POVM = "https://en.wikipedia.org/wiki/POVM"
WIKI_TRACE = "https://en.wikipedia.org/wiki/Trace_distance"
WIKI_HOLEVO = "https://en.wikipedia.org/wiki/Holevo%27s_theorem"

# Local dependency files read (not hash-bound into the snapshots, which must be repository
# files present in every checkout; their identity is pinned by the lake-manifest.json snapshot).
DEP = {
    "QuantumInfo/Finite/POVM.lean":
        ("3efb33dce8470e53b878a08d516004205c9298f49843ca04a372e8edd4576aad",
         "structure POVM (line 37: fields mats, nonneg, normalized; [Fintype X] [Fintype d]); "
         "POVM.measure (line 118: outcome x has weight inner(mats x, rho.M))"),
    "QuantumInfo/Finite/Distance/TraceDistance.lean":
        ("060bebe4b37f1f10d394961227493184ed2f0dc86e27e68a312fdd5c37bb665a",
         "def TrDistance (line 21: (1/2) * traceNorm (rho.m - sigma.m)); TrDistance.le_one (line 32) "
         "uses Matrix.traceNorm_triangleIneq'; Fuchs-van de Graaf and TV relation are TODO comments"),
    "QuantumInfo/ForMathlib/MatrixNorm/TraceNorm.lean":
        ("39f2eb56f30e68185ec263cc5591907bfd7b124fc241ad998dcb7d53d08e6dc3",
         "traceNorm_eq_max_tr_U (line 168) is proved by `sorry` (line 169); traceNorm_triangleIneq "
         "(line 172) and traceNorm_triangleIneq' (line 188) rest on it"),
    "QuantumInfo/Finite/Entropy/VonNeumann.lean":
        ("9e1fd24732caf9752bed82a5dd2ef2cdcb1fd56e225b460e41effb1c927adac0",
         "Sᵥₙ (line 70) is the Shannon entropy Hₛ of the spectrum (natural log via negMulLog); "
         "qMutualInfo (line 78) = S(A) + S(B) - S(AB)"),
    "QuantumInfo/Finite/Entropy/SSA.lean":
        ("ef63c6d8a577a59b44b02a44d4dd1ef784e5da411430e301811b5eb6e1edc017",
         "qMutualInfo_strong_subadditivity (line 1338); the file contains no `sorry` token"),
}


def dependency_note(*files: str) -> str:
    rows = "; ".join(f".lake/packages/quantumInfo/{f} (sha256 {DEP[f][0]}): {DEP[f][1]}" for f in files)
    return ("Dependency files read from the local package checkout at the lake-manifest.json pin "
            f"9eed7dc0387f29f24f6f746163d4d9613de0c680: {rows}.")


ENTRIES = []

# 1 ------------------------------------------------------------------ POVM
src = [DISC, INFO, DECODE, PDISC]
ENTRIES.append(dict(
    id="povm",
    title="POVM (positive operator-valued measure)",
    category={"id": "sec-phys-found", "title": "Physical foundations"},
    aliases=["generalized quantum measurement", "positive operator-valued measure", "effect operators",
             "Naimark dilation"],
    match_terms=["POVM", "POVMs", "positive operator-valued measure", "positive operator-valued measures",
                 "generalized measurement", "generalized measurements"],
    code_terms=["effectPOVM", "coarsePOVM"],
    html=(
        '<p class="entry-definition">A <strong>POVM</strong> with finitely many outcomes is a family of '
        r'positive semidefinite operators $E_x$ (effects) with $\sum_x E_x=1$; measuring a '
        '<a href="#density-operator">density operator</a> $\\rho$ gives outcome $x$ with probability '
        r'$\operatorname{tr}(\rho E_x)$. A <a href="#observable-measurement">projective measurement</a> '
        'is the case where every effect is a projection. A POVM may have more outcomes than the dimension, '
        'and Naimark’s theorem realizes it as a projective measurement on a larger space. The effects fix '
        'the outcome law, not the state after measurement.</p>\n'
        '<p class="entry-scope">PhysProof uses the Lean-QuantumInfo structure <code>POVM X d</code>: a '
        'finite outcome type, a finite dimension, and <code>POVM.measure</code> for the outcome law. '
        'The quantum Darwinism modules build binary POVMs from one effect (<code>effectPOVM</code>), '
        'merge outcomes through a function (<code>coarsePOVM</code>) and prove a square-root isometric dilation whose '
        'outcome marginal is the Born law (<code>povmDilation_isometry</code>, '
        '<code>povmEmbedded_retained</code>). <code>projectiveDiscord</code> optimizes over rank-one '
        'projective bases only, not POVMs. Continuous outcome spaces are not covered.</p>\n'
        + details("povm",
                  'A POVM turns a quantum state into weighted dice: each outcome owns a positive weight '
                  'operator, the weights add up to the whole, and the state sets the odds. A sharp '
                  'question splits the space into perpendicular rooms; a POVM may use overlapping, '
                  'blurred rooms, which can serve some tasks better. The picture leaves out what happens '
                  'to the system afterwards. Fidelity: 75/100.') + '\n'
        r'<p><strong>Example.</strong> Flip a fair coin, then measure a qubit in the $Z$ or $X$ basis: the '
        r'four effects $\tfrac12|0\rangle\langle0|$, $\tfrac12|1\rangle\langle1|$, '
        r'$\tfrac12|{+}\rangle\langle{+}|$, $\tfrac12|{-}\rangle\langle{-}|$ form a POVM that is neither '
        'projective nor commuting (<code>halfZX_operator_control</code>).</p>\n'
        f'<p class="entry-references">Source review: {code_files(*src)}; '
        f'{link(WATROUS2, "Watrous, TQI ch. 2")}; {link(WIKI_POVM, "POVM")}.</p>'
        '<p>Related: <a href="#born-rule">Born rule</a> · <a href="#cptp-map">quantum channel</a>.</p>\n'),
    source_references=src,
    sources_evidence=[
        local(DISC, ["effectPOVM", "helstromPOVM", "basisPOVM"],
              "effectPOVM turns one Hermitian effect 0 <= E <= 1 into the binary POVM ![E, 1 - E] with "
              "nonnegativity and normalization proved; the module imports QuantumInfo.Finite.POVM, so POVM "
              "here is the dependency's structure."),
        local(INFO, ["effectRoot", "povmDilation", "povmDilation_isometry", "povmEmbedded",
                     "povmEmbedded_retained", "coordinatePOVM", "uninformativePOVM", "halfZX",
                     "halfZX_operator_control"],
              "Square-root dilation V with V^H V = 1 that copies the outcome; tracing out the remnant gives "
              "the diagonal Born state (povmEmbedded_retained). halfZX: four effects (1/2) of the Z and the "
              "Hadamard-rotated basis projectors; halfZX_operator_control proves E(0,0)^2 != E(0,0) and "
              "E(0,0)E(1,0) != E(1,0)E(0,0). The module header limits the claims to finite ensembles."),
        local(DECODE, ["coarsePOVM"],
              "Classical post-processing g : X -> iota of a POVM's outcomes is again a normalized POVM."),
        local(PDISC, ["projectiveInformation", "projectiveDiscord"],
              "Header: the optimization is over complete rank-one projective measurements, not arbitrary "
              "POVMs; projectiveDiscord docstring: no arbitrary-POVM identification."),
        local(MANIFEST, [QI_PIN],
              "Pins the quantumInfo package (Lean-QuantumInfo) at revision 9eed7dc0387f, whose "
              "QuantumInfo/Finite/POVM.lean defines structure POVM (X d) [Fintype X] [Fintype d] with fields "
              "mats, nonneg, normalized and POVM.measure; read from the local package checkout (see findings).",
              header=False),
        web(WATROUS2, "Section 2.3.1, Definition 2.34 (measurement, eqs. 2.199-2.201); 'Projective measurements "
            "and Naimark's theorem': Proposition 2.40, Theorem 2.42 (Naimark), Corollary 2.43",
            "Finite measurement = positive semidefinite operators indexed by an alphabet summing to the "
            "identity, outcome probability <mu(a), rho>; projective case; Naimark isometry A = sum sqrt(mu(a)) "
            "(x) e_a."),
        web(WIKI_POVM, "Definition; Naimark's dilation theorem; Post-measurement state",
            "PVMs are the special case; number of elements can exceed the dimension; the post-measurement "
            "state is not determined by the POVM itself."),
    ],
    findings=("New entry. The general definition follows Watrous Definition 2.34 and Theorem 2.42 and the "
              "fetched POVM page. Every PhysProof clause names a declaration in a bound source: the POVM type is "
              "the dependency's structure (finite outcome type and dimension), effectPOVM and coarsePOVM are "
              "constructions, the dilation sentence claims only the isometry and the retained Born marginal "
              "that povmDilation_isometry and povmEmbedded_retained state (not the full Naimark identity "
              "E_x = V^H (P_x (x) 1) V), and halfZX_operator_control is quoted as 'neither projective nor "
              "commuting' exactly for one effect and one pair. The projectiveDiscord clause follows the "
              "risk note of the work item (projective discord is not POVM discord). The term 'projective "
              "measurement' links to observable-measurement, which owns it. A grep of PhysProof/ at the base "
              "finds no other POVM structure: every module that names POVM uses the dependency's type "
              "(PhysProof/Bridge/QuantumInfoBridge.lean is a scaffold that references no QuantumInfo term). "
              + dependency_note("QuantumInfo/Finite/POVM.lean")),
))

# 2 ------------------------------------------------------------------ trace distance
src = [DISC, PERFECT, DEPHASE, DIAG, QAPPROX, SBS]
ENTRIES.append(dict(
    id="trace-distance-helstrom",
    title="Trace distance and the Helstrom measurement",
    category={"id": "sec-infocs", "title": "Information & computation"},
    aliases=["Holevo–Helstrom theorem", "Helstrom bound", "quantum state discrimination", "trace-norm distance"],
    match_terms=["trace distance", "trace distances", "Helstrom measurement", "Helstrom measurements",
                 "Holevo–Helstrom theorem"],
    code_terms=["TrDistance", "helstromPOVM", "binarySuccess"],
    html=(
        '<p class="entry-definition">The <strong>trace distance</strong> of two density operators is '
        r'$T(\rho,\sigma)=\tfrac12\|\rho-\sigma\|_1$, half the sum of the absolute eigenvalues of '
        r'$\rho-\sigma$. It lies in $[0,1]$, equals 1 exactly for orthogonal supports, and for states '
        'diagonal in one basis is the <a href="#total-variation-distance">total variation distance</a> of '
        r'the diagonals. The Holevo–Helstrom theorem: given $\rho_0$ or $\rho_1$ with priors '
        r'$\lambda,1-\lambda$, every measurement guesses right with probability at most '
        r'$\tfrac12+\tfrac12\|\lambda\rho_0-(1-\lambda)\rho_1\|_1$, attained by a projective '
        r'<strong>Helstrom measurement</strong>; with equal priors this is $(1+T)/2$.</p>' + '\n'
        '<p class="entry-scope">PhysProof uses Lean-QuantumInfo’s <code>TrDistance</code> on finite-dimensional '
        'states and proves the equal-prior case: <code>binarySuccess_isGreatest</code> makes $(1+T)/2$ the '
        'greatest binary-POVM success, attained by <code>helstromPOVM</code>, whose accepting effect projects '
        r'onto the nonnegative eigenspace of $\rho-\sigma$. <code>traceDistance_le_one</code> and '
        '<code>state_traceDistance_triangle</code> '
        'are proved without the dependency’s admitted trace-norm lemma. The spectrum-broadcast '
        r'approximations state errors in this distance, e.g. $T\le\sqrt C$ for a conditional correlation $C$ '
        'in nats (<code>quantum_approximation</code>); the opaque <code>StrongQDImpliesApproxSBS</code> is '
        'unchanged.</p>\n'
        + details("trace-distance-helstrom",
                  'You are handed one of two sealed boxes and may make one well-chosen inspection. The trace '
                  'distance is the largest gap in odds any inspection can open between the two boxes; the '
                  'Helstrom measurement is an inspection that opens it fully. The picture hides that the '
                  'best inspection depends on both states and that only a single copy is examined. '
                  'Fidelity: 74/100.') + '\n'
        r'<p><strong>Example.</strong> Qubits with Bloch vectors $(0,0,\tfrac12)$ and $(\tfrac12,0,0)$ '
        r'do not commute; $T=\sqrt2/4\approx0.354$ and the best equal-prior guess is right with probability '
        r'$\approx0.677$ (<code>mixed_noncommuting_control</code>).</p>' + '\n'
        f'<p class="entry-references">Source review: {code_files(*src)}; '
        f'{link(WATROUS3, "Watrous, TQI ch. 3")}; {link(WIKI_TRACE, "Trace distance")}.</p>\n'),
    source_references=src,
    sources_evidence=[
        local(DISC, ["effectPOVM", "binarySuccess", "effect_inner_le_posPart", "spectral_effect_attains",
                     "difference_posPart_trace", "helstromPOVM", "binarySuccess_le", "binarySuccess_helstrom",
                     "binarySuccess_isGreatest", "helstrom_accept_projective", "binarySuccess_le_one",
                     "traceDistance_le_one", "perfect_readout_iff", "identical_control", "rotated_traceDistance",
                     "mixed_noncommuting_control"],
              "Equal-prior success binarySuccess = (P(0|rho) + P(1|sigma))/2; universal bound (1 + T)/2 and its "
              "attainment by helstromPOVM = effectPOVM (projLE 0 (rho - sigma)) (projLE_zero_cfc: indicator of "
              "eigenvalues >= 0, zero eigenvalues included), whose accepting effect is idempotent; T <= 1 earned "
              "from success <= 1; perfect readout iff T = 1. Control: zState/xState at r = 1/2 are full rank and "
              "noncommuting, T = sqrt(1/2)/2 and Helstrom success 1/2 + sqrt(1/2)/4 (about 0.677); every binary "
              "POVM stays below 1. Header: equal priors explicit; formalizes the known theorem."),
        local(PERFECT, ["traceDistance_one_iff_support_orthogonal"],
              "T = 1 iff the support of rho lies in the orthogonal complement of the support of sigma."),
        local(DEPHASE, ["state_traceDistance_triangle", "traceDistance_dephase_le"],
              "Triangle inequality for states from one attaining effect; docstring: does not use the upstream "
              "admitted generic matrix trace-norm theorem."),
        local(DIAG, ["traceDistance_classical"],
              "For diagonal states TrDistance equals half the L1 distance of the diagonals."),
        local(QAPPROX, ["traceDistance_le_sqrt_distance", "traceDistance_sq_le_relative_inner",
                        "quantum_approximation", "traceDistance_eq_zero_iff", "spectral_tv_counterexample"],
              "Approximate-SBS bound T(cq state, product reference) <= sqrt(quantumConditionalCorrelation) "
              "in natural-log units; header: the sharper quantum Pinsker bound sqrt(C/2) is not claimed; "
              "T^2 <= relative entropy is called non-sharp."),
        local(SBS, ["StrongQDImpliesApproxSBS", "strong_qd_implies_approx_sbs"],
              "The original statement is an opaque Prop asserted by a named axiom; the finite trace-distance "
              "theorems do not touch it."),
        local(MANIFEST, [QI_PIN],
              "Pins the quantumInfo package at revision 9eed7dc0387f; its TrDistance is (1/2) times the matrix "
              "trace norm of the difference, and its TrDistance.le_one goes through an admitted lemma (see "
              "findings).", header=False),
        web(WATROUS3, "Section 3.1.1, Scenario 3.2, Theorem 3.4 (Holevo-Helstrom theorem), eqs. 3.11, 3.16-3.20",
            "Success of any binary measurement <= 1/2 + 1/2 ||lambda rho0 - (1 - lambda) rho1||_1, attained by "
            "a projective measurement built from the Jordan-Hahn decomposition."),
        web(WIKI_TRACE, "Definition; Physical interpretation; Properties (Total variation distance)",
            "T = 1/2 ||rho - sigma||_1 in [0,1]; equals 1 iff orthogonal supports; equals total variation "
            "distance for commuting states; equal-prior success (1 + T)/2; contractive under CPTP maps."),
    ],
    findings=("New entry. The general statement follows Watrous Theorem 3.4 (arbitrary priors) and the fetched "
              "Trace distance page; the PhysProof paragraph is limited to the equal-prior theorem that "
              "binarySuccess formalizes (no weighted-prior Helstrom theorem is in the tree; weighted_pair_trace_bound "
              "in FiniteQuantumPOVMDecoding.lean is a different, information-deficit bound). helstromPOVM projects "
              "onto the nonnegative eigenspace (zero eigenvalues included), Watrous onto the image of the positive "
              "part; both attain. Contraction of the trace distance under general channels is not formalized "
              "(grep for TrDistance with monotone/contractive/data-processing finds nothing; isometric "
              "invariance traceDistance_embedState exists) and is not claimed on the page. A grep of PhysProof/ "
              "finds no use of the dependency's TrDistance.le_one, TrDistance.symm or traceNorm_triangleIneq. "
              + dependency_note("QuantumInfo/Finite/Distance/TraceDistance.lean",
                                "QuantumInfo/ForMathlib/MatrixNorm/TraceNorm.lean")),
))

# 3 ------------------------------------------------------------------ Holevo quantity
src = [HOLEVO, INFO, SHARP]
ENTRIES.append(dict(
    id="holevo-quantity",
    title="Holevo quantity (Holevo χ) and the Holevo bound",
    category={"id": "sec-infocs", "title": "Information & computation"},
    aliases=["Holevo chi", "Holevo information", "accessible information", "Holevo's theorem"],
    match_terms=["Holevo quantity", "Holevo information", "Holevo bound", "Holevo’s theorem", "Holevo's theorem",
                 "Holevo χ"],
    code_terms=["holevoInformation", "measuredInformation"],
    html=(
        '<p class="entry-definition">For an ensemble preparing $\\rho_i$ with probability $p_i$, the '
        r'<strong>Holevo quantity</strong> is $\chi=S\big(\sum_ip_i\rho_i\big)-\sum_ip_iS(\rho_i)$, with '
        '$S$ the <a href="#vn-entropy">von Neumann entropy</a>; it is the quantum '
        '<a href="#mutual-information">mutual information</a> between label and system in '
        r'$\sum_ip_i|i\rangle\langle i|\otimes\rho_i$. <strong>Holevo’s theorem</strong>: the classical '
        r'mutual information between the label and the outcome of any measurement is at most $\chi$, which '
        r'is itself at most $\log d$ in dimension $d$.</p>' + '\n'
        '<p class="entry-scope">PhysProof defines <code>holevoInformation</code> for finite ensembles in nats '
        'and proves it equals the cq mutual information (<code>cq_mutualInfo_eq_holevo</code>). '
        'For every finite POVM the label–outcome information $I$ obeys $0\\le I\\le\\chi\\le H(p)$, with $H(p)$ '
        'the prior’s <a href="#shannon-entropy">Shannon entropy</a> (<code>measuredInformation_bounds</code>; '
        'the Holevo step uses an explicit dilation and the dependency’s strong subadditivity). Accessible '
        'information is not defined. The top end is characterized: $\\chi=H(p)$, equivalently some POVM '
        'reads out $H(p)$, exactly when records with nonzero prior have orthogonal supports '
        '(<code>cq_mutualInfo_eq_pointerEntropy_iff</code>, <code>exists_saturating_povm_iff</code>). When '
        'a measurement attains $\\chi$ itself is not characterized. The <code>hHolevo</code> premise of '
        '<code>redundancy_le_of_capacity_classical</code> is an assumed profile inequality, not this '
        'theorem.</p>\n'
        + details("holevo-quantity",
                  'A sender writes a message by choosing which state to prepare. The Holevo quantity is how '
                  'much the uncertainty of the mixture drops once the label is known, and Holevo’s theorem '
                  'says no reading of the system recovers more than that drop: a qubit is a one-page letter '
                  'that carries at most one bit. The picture hides that the best reading can fall short of '
                  'the bound and that the bound does not name the best reading. Fidelity: 72/100.') + '\n'
        r'<p><strong>Example.</strong> Two orthogonal qubit records with equal priors have $\chi=\ln2$; '
        r'choosing a $Z$ or $X$ readout by a fair coin extracts only $\tfrac12\ln2$ '
        '(<code>halfZX_information_control</code>).</p>\n'
        f'<p class="entry-references">Source review: {code_files(*src)}; '
        f'{link(WATROUS5, "Watrous, TQI ch. 5")}; {link(WIKI_HOLEVO, "Holevo’s theorem")}.</p>'
        '<p>Related: <a href="#quantum-darwinism">quantum Darwinism</a>.</p>\n'),
    source_references=src,
    sources_evidence=[
        local(HOLEVO, ["ensembleMean", "cq_entropy", "holevoInformation", "cq_mutualInfo_eq_holevo",
                       "cq_mutualInfo_le_pointerEntropy", "cq_mutualInfo_eq_pointerEntropy_iff",
                       "cq_saturation_iff_perfect_readout", "noncommuting_information_control"],
              "holevoInformation p rho = S(ensembleMean) - sum p_i S(rho_i) (natural log); equals qMutualInfo "
              "of the cq state; at most Hs p; equality with Hs p iff pairwise products of active records "
              "vanish. Header: saturation means chi equals pointer entropy; it does not mean accessible "
              "information merely attains chi."),
        local(INFO, ["measuredInformation", "measuredInformation_le_holevo", "measuredInformation_bounds",
                     "measuredInformation_shannon", "exists_saturating_povm_iff", "halfZX",
                     "halfZX_information_control", "noisy_information_control", "noncommuting_povm_control"],
              "measuredInformation = qMutualInfo of the label-outcome readout state = Shannon mutual information "
              "of the Born joint law; Holevo bound for every finite POVM via povmDilation and "
              "qMutualInfo_strong_subadditivity; existence of a POVM reading out Hs p iff active records are "
              "orthogonal. Controls: halfZX on orthogonal qubit records gives log 2 / 2 versus chi = log 2; "
              "coordinatePOVM attains chi < Hs p on commuting noisy records; every POVM gives < log 2 on the "
              "noncommuting pair. Header: finite ensemble theorem, not a general CPTP data-processing or "
              "optimizer theorem."),
        local(SHARP, ["redundancy_le_of_capacity_classical", "binder:hHolevo"],
              "hHolevo is a hypothesis I(S:F) <= S(rho_F) on proper fragments of an abstract QDarwinismSetup "
              "profile, called the Holevo classicality premise; it is assumed, not derived from the theorem."),
        local(MANIFEST, [QI_PIN],
              "Pins the quantumInfo package at revision 9eed7dc0387f, which supplies Sᵥₙ, qMutualInfo and "
              "qMutualInfo_strong_subadditivity (see findings).", header=False),
        web(WATROUS5, "Section 5.3.3: accessible information eq. 5.248, Theorem 5.47; Holevo information eqs. "
            "5.257-5.262; Theorem 5.49 (Holevo's theorem); eq. 5.277",
            "chi as I(X:Y) of the cq state and as S(mean) - sum p S(rho); I_acc <= chi; chi <= log dim."),
        web(WIKI_HOLEVO, "Statement (Setting; Precise statement)",
            "Holevo information chi(eta) = S(sum p rho) - sum p S(rho); accessible information is bounded by "
            "chi; no general formula for accessible information."),
    ],
    findings=("New entry. The definition follows Watrous Section 5.3.3 and the fetched Holevo's theorem page "
              "(Watrous uses base-2 logarithms; PhysProof uses natural logarithms, stated as nats). The work "
              "item's phrase 'the bound those modules prove saturated' is refined: the modules characterize "
              "when chi reaches the pointer entropy H(p) (and when some POVM reads out H(p)), not when a "
              "measurement attains chi; one commuting instance (noisy_information_control) attains chi, and "
              "no theorem relates commutativity to attaining chi. Accessible information (a supremum over "
              "measurements) is not defined in the tree (grep). The library also uses 'Holevo' for the hHolevo "
              "classicality premise of ObjectivitySharpness.lean (an assumed inequality on an abstract profile) "
              "and for the validation band holevo_qubit_bound in PhysProof/Validation/InformationTheoryBenchmarksTest.lean "
              "(a textbook value with a recorded citation defect, not cited on the page); the entry separates "
              "the first and omits the second. Kernel purity of measuredInformation_le_holevo rests on the "
              "assert_pure_kernel guard in the source, not on a fresh check in this review. "
              + dependency_note("QuantumInfo/Finite/Entropy/VonNeumann.lean", "QuantumInfo/Finite/Entropy/SSA.lean")),
))

# --------------------------------------------------------------------------- write


def checker():
    spec = importlib.util.spec_from_file_location("glossary_coverage", WORKTREE / "scripts/check-glossary-coverage.py")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def dump(obj) -> bytes:
    return (json.dumps(obj, indent=1, ensure_ascii=False) + "\n").encode()


def main() -> None:
    fingerprint = checker().entry_fingerprint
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
