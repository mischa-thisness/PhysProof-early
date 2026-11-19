#!/usr/bin/env python3
"""Author four relativistic-kinematics glossary fragments and their version-2 review receipts.

Run from the worktree root:
  python3 META/glossary-new-concepts-2026-11-16/relativistic-kinematics/author-entries.py

Every local source is read from Git at BASE (not the working tree), its SHA-256 is
recorded, and every cited declaration is located by line in that exact content; a
missing declaration aborts the run. External URLs are recorded with the date they
were fetched in this review (2026-11-18). Outputs:

  reviews/<id>.json   authored review receipt (immutable once hashed)
  entries/<id>.json   insert-ready entry for dashboard/src/data/glossary-entries.json,
                      carrying the schema_version 2 binding to its receipt

The binding fields follow scripts/check-glossary-coverage.py (review_freshness), and
the layout follows META/glossary-new-concepts-2026-11-15/author-entries.py.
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
OUT_REL = "META/glossary-new-concepts-2026-11-16/relativistic-kinematics"
BASE = "d1e7780fc2626629b561abfc788240c4de5af4c3"
DATE = "2026-11-18"

SCOPE = ("Direct inspection of the cited local definitions, structure fields, theorem statements and module "
         "headers at the recorded revision, plus the external pages fetched on 2026-11-18 for the general "
         "definition. The review checks the glossary wording against those sources; it is not a new kernel "
         "replay, compiler run, axiom census or independent confirmation of imported dependencies.")
EDITORIAL = ("Definition, visible scope paragraphs, example, analogy and explicit matching phrases reviewed "
             "together for overclaim, stale status, sign and 2-pi conventions, and collisions with existing "
             "vocabulary; formal results kept separate from the general concept and from textbook facts that "
             "the repository does not prove.")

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
    return {"path_or_url": url,
            "revision_or_access_date": f"Accessed {DATE} (fetched in this review through a summarizing fetch tool)",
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


# --------------------------------------------------------------------------- source paths

FF = "PhysProof/Physics/QFT/FreeField/"
AX = "PhysProof/Physics/QFT/Axioms/"
SCALAR_SHELL = FF + "ScalarMassShell.lean"
SHELL_LORENTZ = FF + "MassShellLorentz.lean"
SHELL_SPECTRUM = FF + "MassShellSpectrum.lean"
WIGHTMAN = AX + "WightmanAxioms.lean"
CONE_W3 = AX + "ForwardConeLaplaceW3.lean"
TRANSLATION_SPECTRUM = FF + "FreeScalarTranslationSpectrum.lean"
HAAG_KASTLER = AX + "HaagKastler.lean"
CONVENTION = "PhysProof/Foundations/Convention.lean"
POINCARE = AX + "PoincareGroup.lean"
FOCK_CONTINUITY = FF + "FockPoincareStrongContinuity.lean"
FOCK_POINCARE = FF + "FockAntiunitaryPoincare.lean"
WAVE_EQUATION = FF + "PauliJordanWaveEquation.lean"
CLASSICAL_SOLUTION = FF + "PauliJordanClassicalSolution.lean"

WIKI_SHELL = "https://en.wikipedia.org/wiki/On_shell_and_off_shell"
WIKI_KG = "https://en.wikipedia.org/wiki/Klein%E2%80%93Gordon_equation"
WIKI_WIGHTMAN = "https://en.wikipedia.org/wiki/Wightman_axioms"
WIKI_POINCARE = "https://en.wikipedia.org/wiki/Poincar%C3%A9_group"
WIKI_LORENTZ = "https://en.wikipedia.org/wiki/Lorentz_group"

ENTRIES = []

# 1 ------------------------------------------------------------------ mass shell
src = [SCALAR_SHELL, SHELL_LORENTZ, SHELL_SPECTRUM]
ENTRIES.append(dict(
    id="mass-shell",
    title="Mass shell (mass hyperboloid)",
    category={"id": "sec-phys-found", "title": "Physical foundations"},
    aliases=["mass hyperboloid", "on-shell condition", "positive-energy hyperboloid",
             "Lorentz-invariant measure"],
    match_terms=["mass shell", "mass shells", "mass-shell", "mass hyperboloid"],
    code_terms=["onShellEnergy", "massShellEmbed", "massShellMeasure"],
    html=(
        r'<p class="entry-definition">The <strong>mass shell</strong> of a particle of mass $m&gt;0$ is the set of '
        r'four-momenta with $p_0^2-|\vec p|^2=m^2$ (units $c=1$; in signature $(-,+,+,+)$ it reads '
        r'$\langle p,p\rangle=-m^2$), a two-sheeted hyperboloid. Its positive-energy sheet is the graph '
        r'$p_0=\omega(\vec p)=\sqrt{|\vec p|^2+m^2}$ over 3-momentum; time-orientation-preserving Lorentz '
        r'transformations map it to itself, and $d^3p/(2\omega)$ is, up to normalization, the invariant measure on it. '
        r'For $m=3$, the boost along $x^1$ with $\cosh\eta=5/3$ takes the rest momentum $(3,0,0,0)$ to $(5,4,0,0)$. Momenta of real '
        'particles are on shell; virtual particles are off shell.</p>\n'
        r'<p class="entry-scope">PhysProof charts the positive sheet by $\vec p\in\mathbb R^3$: '
        r'<code>onShellEnergy</code> is $\omega$, with $\omega^2=\|\vec p\|^2+m^2$ (<code>onShellEnergy_sq</code>); <code>massShellEmbed</code> '
        r'sends $\vec p$ to $(\omega,\vec p)$, and <code>massShellMeasure</code> has density $1/(2\omega)$; '
        r'<code>OneParticleSpace</code> is $L^2$ of it. The set <code>massShell</code> is all of $\mathbb R^3$, '
        'the chart domain. <code>shell_shellMap</code> proves that each restricted Lorentz matrix keeps '
        r'$(\omega(\vec p),\vec p)$ on the sheet and <code>measurePreserving_shellMap</code> that the induced '
        r'map preserves $d^3p/(2\omega)$ (both for $m&gt;0$). In Mathlib’s Fourier convention one-particle energies are '
        r'$2\pi\omega$, so the particle threshold is $2\pi m$ (<code>positive_sector_energy_gap</code>).</p>' '\n'
        + details("mass-shell",
                  'Picture energy as height above the plane of 3-momenta: a free particle’s allowed momenta lie on '
                  'a bowl whose lowest point, the particle at rest, sits at height m. Boosts slide points along the '
                  'bowl without leaving it, and the weight 1/(2ω) is the area element that slides with them. The '
                  'bowl picture omits the lower sheet and the massless cone. Fidelity: 82/100.') + '\n'
        f'<p class="entry-references">Source review: {code(*src)}; {link(WIKI_SHELL, "On shell and off shell")}.</p>'
        '<p>Related: <a href="#free-field">free field</a> · <a href="#special-relativity">special relativity</a> '
        '· <a href="#measure-theory">measure theory</a> · <a href="#mass-gap">mass gap</a>.</p>\n'),
    source_references=src,
    sources_evidence=[
        local(SCALAR_SHELL, ["massShell", "onShellEnergy", "onShellEnergy_sq", "onShellEnergy_ge_mass",
                             "massShellMeasure", "massShellEmbed", "massShellRestrictionFn", "OneParticleSpace"],
              "Positive sheet charted by 3-momentum: onShellEnergy = sqrt(||p||^2 + m^2) with omega^2 = ||p||^2 + m^2 "
              "and omega >= m; massShellEmbed p = (omega, p) in R^4; massShellMeasure = Lebesgue with density "
              "1/(2 omega); OneParticleSpace = L^2(massShellMeasure). The def massShell is Set.univ in R^3 (its "
              "docstring describes a subset of R^4, which the body does not build). The massShellRestrictionFn "
              "docstring records the inverse-Fourier (+2 pi i) sign and that one-particle energies are 2 pi omega."),
        local(SHELL_LORENTZ, ["energy", "shell", "shellMap", "transformed_time_pos", "shell_shellMap",
                              "measurePreserving_shellMap", "rationalBoost", "rationalBoost_rest"],
              "Every RestrictedLorentzGroup matrix maps (energy m p, p) to a vector with positive time component "
              "on the same shell (shell_shellMap, m > 0), and the induced spatial map preserves the measure with "
              "density 1/(2 energy) (measurePreserving_shellMap, m > 0). The private control rationalBoost "
              "(cosh = 5/3, sinh = 4/3) sends the mass-3 rest vector to spatial momentum (4,0,0), i.e. four-momentum "
              "(5,4,0,0); checked by rationalBoost_rest."),
        local(SHELL_SPECTRUM, ["totalMomentum", "totalMomentum_mem_forwardLightCone", "positive_sector_energy_gap"],
              "totalMomentum carries the factor 2 pi; every nonempty sector has energy >= 2 pi m and every sector "
              "lies in forwardLightCone."),
        web(WIKI_SHELL, "lead (mass hyperboloid, sign conventions for both signatures); on-shell versus off-shell",
            "Mass shell as the hyperboloid E^2 - |p|^2 c^2 = m^2 c^4, the (-,+,+,+) form p.p = -m^2, real particles "
            "on shell and virtual particles off shell. The page does not discuss the positive sheet or the invariant "
            "measure; those general statements rest on MassShellLorentz.lean, where they are proved."),
    ],
    findings=("New entry. The general definition is stated in both signature conventions, matching the fetched page; "
              "the Lorentz invariance of the positive sheet and of d^3p/(2 omega) is not taken from the web page but "
              "from MassShellLorentz.lean, where both are theorems for m > 0. The numerical example (m = 3, cosh 5/3) "
              "is the file's own control rationalBoost_rest, recomputed by hand: (5/3)(3) = 5, (4/3)(3) = 4, "
              "5^2 - 4^2 = 9. The entry states that ScalarMassShell.massShell is Set.univ, the chart domain, because "
              "its docstring describes a subset of R^4. 'massShell' is deliberately not a code term: "
              "FockAntiunitary.lean also declares massShell, an antiunitary involution on Fock space, so a code "
              "popup would misfire there. 'on shell' and 'on-shell' are not match terms because the corpus also uses "
              "them for the electroweak on-shell renormalization scheme. The 2 pi threshold is stated as a "
              "convention consequence, with positive_sector_energy_gap."),
))

# 2 ------------------------------------------------------------------ spectrum condition
src = [WIGHTMAN, CONE_W3, TRANSLATION_SPECTRUM, HAAG_KASTLER, CONVENTION]
ENTRIES.append(dict(
    id="spectrum-condition",
    title="Spectrum condition (positive energy)",
    category={"id": "sec-physics", "title": "Physics"},
    aliases=["spectral condition", "positive-energy condition", "joint energy-momentum spectrum",
             "Wightman axiom W3"],
    match_terms=["spectrum condition", "spectrum conditions"],
    code_terms=["forwardLightCone", "spectralCondition"],
    html=(
        r'<p class="entry-definition">The <strong>spectrum condition</strong> requires the joint spectrum of the '
        r'energy–momentum operators $(P_0,\vec P)$, the generators of spacetime translations, to lie in the closed '
        r'forward cone $\{p:\ p_0\ge0,\ p_0^2-|\vec p|^2\ge0\}$. Energy is then nonnegative in every inertial '
        'frame and no state has spacelike total momentum. It is a stability assumption of the Wightman axioms, '
        'which call it the spectral condition, and of the Haag–Kastler framework; the positive sheet of a mass '
        'shell lies inside the cone.</p>\n'
        r'<p class="entry-scope">PhysProof’s <code>forwardLightCone</code> is $\{p:\ 0\le p_0,\ \langle p,p\rangle\le0\}$ '
        r'for the $(-,+,+,+)$ form <code>lorentzInner</code>. <code>WightmanTheory.spectralCondition</code> (W3) '
        'requires the joint Borel spectral measure of the four energy–momentum operators to vanish on every '
        'measurable set outside it, and <code>translations_generated</code> ties those operators to '
        '<code>poincareRep</code>. For the free massive scalar, the joint spectral measure generating its Fock '
        'translations satisfies this (<code>forwardCone_support</code>). For a finite measure supported in the cone, '
        'the Laplace transform is analytic on the forward tube '
        '(<code>analyticOn_coneLaplace_W3</code>); no Wightman two-point function is identified with such a '
        'transform.</p>\n'
        '<p class="entry-scope"><code>HKTheory.spectralCondition</code> states no spectrum condition: it asks only '
        'that the vacuum functional be invariant under time translations, a special case of '
        '<code>vacuum_invariant</code>, and its docstring calls it a placeholder.</p>\n'
        + details("spectrum-condition",
                  'Think of the spectrum as the catalogue of energy and momentum values the theory can carry. The '
                  'condition says every entry points into the future light cone, so no inertial observer can '
                  'extract energy from the vacuum. The picture hides that the joint spectrum is a '
                  'projection-valued measure rather than a list, and it says nothing about a gap above zero. '
                  'Fidelity: 78/100.') + '\n'
        f'<p class="entry-references">Source review: {code(*src)}; {link(WIKI_WIGHTMAN, "Wightman axioms")}.</p>'
        '<p>Related: <a href="#wightman">Wightman axioms</a> · <a href="#forward-tube">forward tube</a> '
        '· <a href="#pvm">projection-valued measure</a> · <a href="#mass-gap">mass gap</a> '
        '· <a href="#haag-kastler">Haag–Kastler axioms</a>.</p>\n'),
    source_references=src,
    sources_evidence=[
        local(WIGHTMAN, ["forwardLightCone", "WightmanTheory", "field:poincareRep", "field:energyMomentumOp",
                         "field:translations_generated", "field:jointSpectralMeasure", "field:spectralCondition"],
              "forwardLightCone = {p | 0 <= p 0 and lorentzInner p p <= 0}; W3 field spectralCondition: for every "
              "measurable S outside forwardLightCone the joint Borel PVM projection is zero; translations_generated "
              "makes each translation subgroup of poincareRep a strongly continuous unitary group whose generator "
              "is energyMomentumOp mu.", header=False),
        local(CONE_W3, ["forwardLightCone_eq_closedForwardCone", "analyticOn_coneLaplace_W3"],
              "forwardLightCone equals the coordinate closed cone; for a finite measure a.e. supported in "
              "forwardLightCone the cone Laplace transform is analytic on the open tube. The header states that no "
              "WightmanTheory two-point function is identified with the transform. (The header's first paragraph "
              "still says the file is a proposal outside the build; at this revision it is imported by PhysProof.lean "
              "line 946, so that sentence is stale.)"),
        local(TRANSLATION_SPECTRUM, ["momentumPVM", "coordinate_expOp_eq_translation", "forwardCone_support",
                                     "energy_hasGap"],
              "The explicit joint momentum PVM on the free scalar Fock space has coordinate exponentials equal to the "
              "public Fock translations and vanishes on every measurable set outside forwardLightCone; its energy "
              "marginal has HasGap (2 pi m)."),
        local(HAAG_KASTLER, ["HKTheory", "field:vacuum_invariant", "field:spectralCondition"],
              "HKTheory.spectralCondition: vacuum (poincareAction ((t,0,0,0), 1) a) = vacuum a for all t and a; its "
              "docstring says it is a placeholder weaker than HK5 and a special case of vacuum_invariant.",
              header=False),
        local(CONVENTION, ["minkowskiMetric", "lorentzInner"],
              "minkowskiMetric = diag(-1, 1, 1, 1) and lorentzInner x y = (minkowskiMetric x) . y, so the "
              "(-,+,+,+) convention.", header=False),
        web(WIKI_WIGHTMAN, "axiom W0 (spectral condition, forward cone); rationale section (stability assumption)",
            "Spectral condition: the simultaneous energy-momentum spectrum is contained in the forward cone, "
            "P0 >= 0 and P0^2 - Pj Pj >= 0, stated for the representation U(a, A) of the covering group; the "
            "rationale calls the restriction a stability assumption. The page uses the name 'spectral condition'."),
    ],
    findings=("New entry. The general definition matches the fetched page (forward cone, both inequalities, "
              "stability) and HaagKastler.lean's own description of HK5. The PhysProof paragraph quotes the W3 field "
              "body, not its name; the free-scalar instance is the explicit PVM of FreeScalarTranslationSpectrum, "
              "with its tie to the Fock translations. The forward-tube consequence is scoped to the cone Laplace "
              "transform of a finite measure, as ForwardConeLaplaceW3's header requires. HKTheory.spectralCondition "
              "is described by its body (time-translation invariance only), as the work item's risk note requires; "
              "the Borchers axioms are not described. 'spectral condition' is an alias (search only), not a match "
              "term: the corpus also uses it for the mass-gap spectrum {0} u [Delta, infinity) and for Dirichlet-form "
              "conditions, so a popup would misfire. 'spectralCondition' is a code term because both repository "
              "fields with that name are explained in the entry. 'microlocal spectrum condition' (one corpus "
              "occurrence) is a related but different curved-spacetime condition; the popup there would show this "
              "flat-space definition."),
))

# 3 ------------------------------------------------------------------ Poincare cover
src = [POINCARE, WIGHTMAN, FOCK_POINCARE, FOCK_CONTINUITY, HAAG_KASTLER]
ENTRIES.append(dict(
    id="poincare-cover",
    title="Poincaré cover (ℝ⁴ ⋊ SL(2,ℂ))",
    category={"id": "sec-phys-found", "title": "Physical foundations"},
    aliases=["inhomogeneous SL(2,C)", "universal cover of the Poincaré group", "SL(2,C) cover of the Lorentz group",
             "spinor cover of the Lorentz group"],
    match_terms=["Poincaré cover", "Poincare cover", "SL(2,ℂ)", "SL(2,C)"],
    code_terms=["PoincareCover", "SL2C", "sl2c_to_lorentz"],
    html=(
        r'<p class="entry-definition">The restricted Poincaré group $\mathbb R^4\rtimes SO^+(1,3)$ combines '
        r'translations with proper orthochronous Lorentz transformations. Its double (universal) cover, the '
        r'<strong>Poincaré cover</strong> $\mathbb R^4\rtimes SL(2,\mathbb C)$, uses the complex $2\times2$ '
        r'matrices of determinant one, acting on Minkowski vectors written as Hermitian matrices by '
        r'$X\mapsto AXA^\dagger$, which preserves $\det X=x_0^2-|\vec x|^2$. The induced map onto $SO^+(1,3)$ is '
        r'two-to-one with kernel $\{\pm I\}$: rotations by $\theta$ about $x^3$ lift continuously from $I$ to '
        r'$\mathrm{diag}(e^{-i\theta/2},e^{i\theta/2})$, which reaches $-I$ at $\theta=2\pi$. Spin-½ fields need the '
        'cover; representations of the Lorentz group itself cannot describe them.</p>\n'
        r'<p class="entry-scope"><code>PoincareCover</code> is $\mathbb R^4\times$<code>SL2C</code> with '
        r'$(a,A)(b,B)=(a+\Lambda(A)b,\,AB)$, where $\Lambda=$ <code>sl2c_to_lorentz</code> is a continuous '
        'homomorphism into <code>RestrictedLorentzGroup</code> built from that action; a private lemma gives '
        r'$\Lambda(-A)=\Lambda(A)$. No in-tree theorem proves $\Lambda$ surjective, its kernel $\{\pm I\}$ or a '
        'covering property, though PoincareGroup’s comments call it a 2:1 cover; here these are textbook facts.</p>\n'
        '<p class="entry-scope"><code>WightmanTheory.poincareRep</code> and the Haag–Kastler '
        '<code>poincareAction</code> are indexed by <code>PoincareCover</code>; the Wightman record demands strong '
        'continuity only of translations. The free scalar’s Fock family <code>poincare</code> is multiplicative '
        '(<code>poincare_mul</code>) and strongly continuous on the whole cover (<code>continuous_poincare</code>).</p>\n'
        + details("poincare-cover",
                  'The cover is a finer set of controls for the same spacetime motions: each Lorentz transformation '
                  'has two settings, A and -A. A full turn of a rotation brings spacetime back but flips the setting '
                  'from I to -I, and only a second turn restores it; spin-½ states notice the flip as a sign. The '
                  'picture leaves out boosts and the topology that makes the cover universal. Fidelity: 80/100.')
        + '\n'
        f'<p class="entry-references">Source review: {code(*src)}; {link(WIKI_POINCARE, "Poincaré group")}; '
        f'{link(WIKI_LORENTZ, "Lorentz group")}; {link(WIKI_WIGHTMAN, "Wightman axioms")}.</p>'
        '<p>Related: <a href="#special-relativity">special relativity</a> · <a href="#spin-spinor">spinor</a> '
        '· <a href="#lie-group-algebra">Lie group</a> · <a href="#wightman">Wightman axioms</a>.</p>\n'),
    source_references=src,
    sources_evidence=[
        local(POINCARE, ["RestrictedLorentzGroup", "PoincareGroup", "SL2C", "sl2cAct", "sl2cToLorentzMatrix",
                         "sl2cToLorentzMatrix_neg", "sl2c_to_lorentz", "PoincareCover"],
              "RestrictedLorentzGroup: real 4x4 matrices with L^T eta L = eta, det 1, L_00 > 0. SL2C = "
              "Matrix.SpecialLinearGroup (Fin 2) C. sl2cToLorentzMatrix is built from X -> A X A^dagger on the Pauli "
              "Hermitian encoding; sl2c_to_lorentz is a MonoidHom into RestrictedLorentzGroup (metric, det 1 and "
              "orthochronous proofs). Private lemma sl2cToLorentzMatrix_neg: the matrix of -A equals that of A. "
              "PoincareCover = MinkowskiSpace x SL2C with (a,A)(b,B) = (a + lorentzAction (sl2c_to_lorentz A) b, AB). "
              "The module header and docstrings call the map a 2:1 covering and SL(2,C) the universal cover; no "
              "theorem in the file proves surjectivity, the kernel or a covering property (checked by reading every "
              "declaration and by a repository-wide grep, below)."),
        local(WIGHTMAN, ["field:poincareRep", "field:poincareRep_mul", "field:poincareRep_unitary",
                         "field:translations_generated"],
              "WightmanTheory.poincareRep : PoincareCover -> (H ->L[C] H), multiplicative, unit-preserving and "
              "inner-product preserving; strong continuity is required only of each translation subgroup "
              "(translations_generated), although the poincareRep docstring says 'strongly continuous'.",
              header=False),
        local(FOCK_POINCARE, ["poincareOneParticle", "poincare", "poincare_mul", "poincare_one"],
              "The free scalar's explicit Fock family poincare m hm g, the second quantization of translation phase "
              "after the mass-shell Lorentz pullback through sl2c_to_lorentz, is multiplicative on PoincareCover and "
              "sends 1 to the identity."),
        local(FOCK_CONTINUITY, ["poincareCoverTopology", "continuous_sl2c_to_lorentz", "continuous_poincare",
                                "continuous_moved_vector_control"],
              "sl2c_to_lorentz is continuous in the matrix subtype topology; every Fock orbit g -> poincare m hm g x "
              "is continuous on PoincareCover; the control uses A = diag(2, 1/2) to move a nonzero vector."),
        local(HAAG_KASTLER, ["field:poincareAction"],
              "HKTheory.poincareAction : PoincareCover -> star-algebra endomorphisms of the global algebra.",
              header=False),
        web(WIKI_POINCARE, "lead and 'Poincaré symmetry' discussion of the universal cover",
            "Semidirect product of translations and the Lorentz group; in quantum field theory the universal cover "
            "R^{1,3} x| SL(2,C) matters because representations of SO(1,3) cannot describe spin-1/2 fields."),
        web(WIKI_LORENTZ, "Covering groups; Homomorphisms and isomorphisms (Weyl representation)",
            "SL(2,C) is a double covering of the restricted Lorentz group, simply connected hence universal; it acts "
            "on Hermitian matrices by X -> S X S^dagger with det X the Minkowski square; the kernel is {+I, -I} and "
            "SL(2,C)/{+-I} is isomorphic to SO+(1,3)."),
        web(WIKI_WIGHTMAN, "axiom W0",
            "The Wightman axioms represent the covering group of the Poincaré group, inhomogeneous SL(2,C)."),
    ],
    findings=("New entry. The double-cover facts (two-to-one, kernel {+-I}, simply connected, universal) are stated "
              "in the general definition with the fetched Lorentz-group page as their source and are labelled "
              "textbook in the scope paragraph, as the work item's risk note requires: a grep of PhysProof/ at the "
              "base revision for Surjective, .ker, IsCoveringMap and negated SL2C arguments next to sl2c_to_lorentz "
              "or sl2cToLorentzMatrix finds only the private lemma sl2cToLorentzMatrix_neg (the image of -A equals "
              "that of A) and, in EuclideanSpinCovering.lean, the covering theorem for the compact Euclidean "
              "Spin(n) -> SO(n) (toSpecialOrthogonal_isCoveringMap), which is not about SL(2,C); a draft sentence "
              "naming it was cut from the page for length. The rotation example was recomputed with the "
              "repository's own Hermitian encoding (toHermitian2/fromHermitian2): diag(e^{-i theta/2}, e^{i theta/2}) "
              "acts as rotation by theta in the x1-x2 plane, and theta = 2 pi gives -I acting as the identity. The "
              "Wightman record's strong-continuity gap (translations only) is stated from its fields. 'double cover', "
              "'covering space' and 'simply connected' are not claimed: the sibling package gloss-new-topological-groups "
              "owns them for a covering-map entry, which this entry does not link because it does not exist at base."),
))

# 4 ------------------------------------------------------------------ Klein-Gordon equation
src = [WAVE_EQUATION, CLASSICAL_SOLUTION, SCALAR_SHELL]
ENTRIES.append(dict(
    id="klein-gordon-equation",
    title="Klein–Gordon equation",
    category={"id": "sec-physics", "title": "Physics"},
    aliases=["Klein-Gordon equation", "relativistic scalar wave equation", "massive wave equation",
             "free scalar field equation"],
    match_terms=["Klein–Gordon equation", "Klein–Gordon equations", "Klein–Gordon operator", "Klein–Gordon"],
    code_terms=["kleinGordon"],
    html=(
        r'<p class="entry-definition">The <strong>Klein–Gordon equation</strong> '
        r'$\partial_t^2\phi-\nabla^2\phi+m^2\phi=0$, often written $(\Box+m^2)\phi=0$ with $\Box=\partial_t^2-\nabla^2$ '
        r'(units $\hbar=c=1$; restored, $\partial_t^2$ gains $1/c^2$ and $m^2$ becomes $m^2c^2/\hbar^2$), is the relativistic wave equation of a '
        r'free spin-0 field of mass $m$. A plane wave $e^{-i(Et-\vec p\cdot\vec x)}$ solves it exactly when '
        r'$E^2=|\vec p|^2+m^2$, so the spacetime Fourier transform of a solution lies on the mass shell, with '
        r'positive- and negative-frequency parts on its two sheets. For $m=0$ it is the ordinary wave equation.</p>' '\n'
        r'<p class="entry-scope">In Mathlib’s Fourier convention (phase $e^{2\pi i\langle x,\xi\rangle}$) the mass '
        r'term becomes $(2\pi m)^2$: <code>kleinGordon</code> is $\partial_0^2-\sum_i\partial_i^2+(2\pi m)^2$ on real '
        'Schwartz test functions. The equation is derived, not assumed: tests <code>kleinGordon</code> $f$ have '
        'zero Fourier restriction to the positive mass shell (<code>restriction_kleinGordon</code>), so the positive-frequency and Pauli–Jordan '
        'distributions annihilate them (<code>distribution_kleinGordon</code>), and the classical field built '
        r'from a spatial Schwartz amplitude satisfies the pointwise equation with mass $2\pi m$ '
        '(<code>classicalSolution_kleinGordon</code>). Solving the equation does not by itself give causal '
        'support; that needs Cauchy data and uniqueness.</p>\n'
        + details("klein-gordon-equation",
                  'A taut string obeys the wave equation. The mass term acts as if every point of the string were '
                  'also tied to its rest position by a spring, so waves get a lowest frequency, set by m, and '
                  'frequency and wavenumber obey E² = p² + m². The picture is classical: it leaves out that the '
                  'quantum field is operator-valued and that negative-frequency solutions are reinterpreted rather '
                  'than discarded. Fidelity: 76/100.') + '\n'
        f'<p class="entry-references">Source review: {code(*src)}; {link(WIKI_KG, "Klein–Gordon equation")}.</p>'
        '<p>Related: <a href="#free-field">free field</a> · <a href="#schrodinger-equation">Schrödinger equation</a> '
        '· <a href="#distribution">distribution theory</a> · <a href="#schwartz-space">Schwartz space</a>.</p>\n'),
    source_references=src,
    sources_evidence=[
        local(WAVE_EQUATION, ["coordinateDeriv", "restriction_coordinateDeriv_twice", "massShell_coordinate_dispersion",
                              "kleinGordon", "restriction_kleinGordon", "positiveFrequency_kleinGordon",
                              "distribution_kleinGordon"],
              "kleinGordon m = d0^2 - sum_i d_{i+1}^2 + (2 pi m)^2 id on SchwartzSpace4 (real Schwartz tests); the "
              "header explains the 2 pi from Mathlib's inverse Fourier exponent +2 pi i <x, xi>. restriction_kleinGordon: "
              "massShellRestrictionFn m hm (kleinGordon m f) = 0, proved from the second-derivative multiplier and the "
              "shell dispersion relation; positiveFrequency_kleinGordon and distribution_kleinGordon follow. The header "
              "says a homogeneous equation alone does not establish causal support (Cauchy data and a "
              "support/uniqueness argument remain necessary)."),
        local(CLASSICAL_SOLUTION, ["classicalSolution_kleinGordon"],
              "Pointwise classical Klein-Gordon equation with speed one and mass 2 pi m for the constructed smooth field "
              "classicalSolution m hm h, h a spatial Schwartz amplitude; derived, not a premise. The header states that "
              "no finite propagation or causal support is asserted there."),
        local(SCALAR_SHELL, ["onShellEnergy_sq", "massShellEmbed", "massShellRestrictionFn"],
              "The shell relation omega^2 = ||p||^2 + m^2 and the inverse-Fourier restriction used by the wave-equation "
              "module.", header=False),
        web(WIKI_KG, "lead and 'Statement'/'Solution' sections (natural units, d'Alembert operator, plane waves)",
            "Equation (1/c^2) d_t^2 phi - Laplacian phi + (m^2 c^2/hbar^2) phi = 0, natural-unit form (Box + m^2) phi = 0, "
            "plane-wave constraint E^2 - p^2 = m^2, general solution as a superposition of positive- and "
            "negative-frequency plane waves on the mass shell, spin-0 relativistic wave equation."),
    ],
    findings=("New entry. The general equation is written component-wise first so that it does not depend on a sign "
              "convention for Box; the fetched page uses the mostly-minus form (Box + m^2) phi = 0. The PhysProof "
              "paragraph quotes the operator body (with the 2 pi m mass from the Mathlib Fourier normalization) and "
              "names the three theorems that derive the equation. Not claimed: an operator identity for the Fock field "
              "segalFieldFn (it depends on f only through massShellRestriction, which restriction_kleinGordon kills, "
              "but no theorem states it; repository grep at base), and causal support, which the cited headers "
              "exclude. Match terms use the en dash once; the browser matcher and normalize_term treat hyphen and en "
              "dash alike, so 'Klein-Gordon equation' is an alias only to avoid a duplicate normalized key."),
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
        urls = []
        for s in evidence_sources:
            if s["path_or_url"].startswith("https://") and s["path_or_url"] not in urls:
                urls.append(s["path_or_url"])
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
