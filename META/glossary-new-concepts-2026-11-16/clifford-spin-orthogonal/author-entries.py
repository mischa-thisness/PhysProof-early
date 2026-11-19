#!/usr/bin/env python3
"""Author four new glossary entry fragments and their version-2 review receipts.

Run from the worktree root:
  python3 META/glossary-new-concepts-2026-11-16/clifford-spin-orthogonal/author-entries.py

Concepts: clifford-algebra, chiral-spinor, exterior-algebra (with compound matrices) and
special-orthogonal-group (with the Cartan-Dieudonne theorem and Givens rotations).

Every local source is read from Git at BASE (not the working tree), its SHA-256 is
recorded, and every cited declaration is located by line in that exact content; a
missing declaration aborts the run. External URLs are recorded with the date they
were fetched in this review (2026-11-18). Outputs:

  reviews/<id>.json   authored review receipt (immutable once hashed)
  entries/<id>.json   insert-ready entry for dashboard/src/data/glossary-entries.json,
                      carrying the schema_version 2 binding to its receipt

The binding fields follow scripts/check-glossary-coverage.py (review_freshness), as in the
precedent package META/glossary-new-concepts-2026-11-15/author-entries.py.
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
OUT_REL = "META/glossary-new-concepts-2026-11-16/clifford-spin-orthogonal"
BASE = "d1e7780fc2626629b561abfc788240c4de5af4c3"
DATE = "2026-11-18"
MATHLIB = "9d581dfff2e41de989072ea63abf3daf69311520"  # lake-manifest.json revision at BASE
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
    """1-based line of a declaration, `field:<name>` structure field or `text:<literal>` in the BASE file."""
    text = base_bytes(path).decode()
    if name.startswith("field:"):
        pattern = r"^[ \t]+" + re.escape(name[6:]) + r"[ \t]*:"
    elif name.startswith("text:"):
        pattern = re.escape(name[5:])
    else:
        pattern = DECL.format(name=re.escape(name))
    m = re.search(pattern, text, re.M)
    if not m:
        sys.exit(f"declaration not found at {BASE[:9]}: {path} :: {name}")
    return text.count("\n", 0, m.start()) + 1


def label(name: str) -> str:
    if name.startswith("field:"):
        return name[6:]
    if name.startswith("text:"):
        return repr(name[5:])
    return name


def local(path: str, names: list[str], supports: str, header: bool = True) -> dict:
    data = base_bytes(path)
    parts = []
    if header:
        parts.append("module header")
    parts += [f"{label(n)} (line {locate(path, n)})" for n in names]
    return {"path_or_url": path,
            "sha256_if_local": hashlib.sha256(data).hexdigest(),
            "revision_or_access_date": f"Git revision {BASE}",
            "lines_or_sections": "; ".join(parts),
            "supports": supports}


def web(url: str, sections: str, supports: str) -> dict:
    return {"path_or_url": url, "revision_or_access_date": f"Accessed {DATE} (fetched in this review)",
            "lines_or_sections": sections, "supports": supports}


def code(*paths: str) -> str:
    """Leaf file names for the visible reference line (full paths stay in source_references)."""
    return ", ".join(f"<code>{p.rsplit('/', 1)[-1]}</code>" for p in paths)


def link(url: str, text: str) -> str:
    return f'<a href="{url}" target="_blank" rel="noopener">{text}</a>'


def details(id: str, text: str) -> str:
    return (f'<!--P:{id}--><details><summary>Intuition and limits</summary><div class="plain">'
            f'<p class="plain-text">{text}</p></div></details><!--/P-->')


LG = "PhysProof/Algebra/LieGroup/"
SPIN = LG + "EuclideanSpin.lean"
UNITWORD = LG + "EuclideanSpinUnitFactorization.lean"
SPINOR = LG + "EuclideanSpin10Spinor.lean"
IRRED = LG + "EuclideanSpin10SpinorIrreducible.lean"
UNITARY = LG + "EuclideanSpin10SpinorUnitary.lean"
LIEACT = LG + "EuclideanSpin10LieAction.lean"
CONTRACT = LG + "EuclideanCliffordContractionKernel.lean"
EXTACT = LG + "SpecialUnitaryExteriorSquareAction.lean"
EXTKER = LG + "SpecialUnitaryExteriorSquareKernel.lean"
SOGROUP = LG + "SpecialOrthogonalGroup.lean"
SOREFL = LG + "SpecialOrthogonalReflections.lean"
GIVENS = LG + "SpecialOrthogonalGivensGeneration.lean"
COMPACTSIMPLE = LG + "CompactSimple.lean"
ACTKER = LG + "EuclideanSpinActionKernel.lean"
COVER = LG + "EuclideanSpinCovering.lean"

WIKI_CLIFFORD = "https://en.wikipedia.org/wiki/Clifford_algebra"
WIKI_SPINREP = "https://en.wikipedia.org/wiki/Spin_representation"
WIKI_DIRAC = "https://en.wikipedia.org/wiki/Dirac_spinor"
WIKI_EXTERIOR = "https://en.wikipedia.org/wiki/Exterior_algebra"
WIKI_COMPOUND = "https://en.wikipedia.org/wiki/Compound_matrix"
WIKI_ORTHO = "https://en.wikipedia.org/wiki/Orthogonal_group"
WIKI_CD = "https://en.wikipedia.org/wiki/Cartan%E2%80%93Dieudonn%C3%A9_theorem"
WIKI_GIVENS = "https://en.wikipedia.org/wiki/Givens_rotation"
ML_SPIN = RAW + "Mathlib/LinearAlgebra/CliffordAlgebra/SpinGroup.lean"
ML_STAR = RAW + "Mathlib/LinearAlgebra/CliffordAlgebra/Star.lean"
ML_CONTRACT = RAW + "Mathlib/LinearAlgebra/CliffordAlgebra/Contraction.lean"
ML_REFL = RAW + "Mathlib/Analysis/InnerProductSpace/Projection/FiniteDimensional.lean"

MATH = {"id": "sec-math", "title": "Mathematical foundations"}
ENTRIES = []

# 1 ------------------------------------------------------------------ Clifford algebra
src = [SPIN, UNITWORD, SPINOR]
ENTRIES.append(dict(
    id="clifford-algebra",
    title="Clifford algebra",
    category=MATH,
    aliases=["Cl(V,Q)", "geometric algebra", "Clifford conjugation"],
    match_terms=["Clifford algebra", "Clifford algebras", "Clifford relation", "Clifford relations",
                 "gamma matrices", "gamma matrix", "Lipschitz group"],
    code_terms=["CliffordAlgebra", "lipschitzGroup"],
    html=(
        r'<p class="entry-definition">The <strong>Clifford algebra</strong> $\mathrm{Cl}(V,Q)$ of a vector space '
        r'$V$ with a quadratic form $Q$ is the associative algebra generated by $V$ with the <strong>Clifford '
        r'relation</strong> $v^2=Q(v)$ (some authors use $-Q$). Orthogonal vectors anticommute, and products of '
        r'distinct vectors of an orthogonal basis form a basis, so the dimension is $2^n$ for $n=\dim V$. The grade involution '
        r'$v\mapsto-v$ splits it into even and odd parts; reversion reverses products, and Clifford conjugation '
        r'is their composite. Matrices $\gamma_i$ obeying these relations (gamma matrices) represent it.</p>' '\n'
        r'<p class="entry-scope">PhysProof uses Mathlib’s <code>CliffordAlgebra</code> for $Q(x)=\sum_i x_i^2$ on '
        r'$\mathbb R^n$; <code>clifford_finrank</code> proves dimension $2^n$. Mathlib’s star is Clifford '
        r'conjugation, so a unit vector has $v^*v=-1$ (<code>unit_vector_star_mul</code>) and is not unitary; '
        r'<code>mem_spin_iff_even_unit_word</code> shows that <code>spinGroup</code> consists exactly of products '
        r'of an even number of unit vectors. Mathlib’s <code>lipschitzGroup</code> is the subgroup generated by '
        r'invertible vectors.</p>' '\n'
        r'<p class="entry-scope">For $n=10$, <code>EuclideanSpin10Spinor</code> builds ten signed bit-flip '
        r'operators on $\mathbb C^{32}$ (<code>gamma_square</code>, <code>gamma_anticommute</code>) and the '
        r'algebra map <code>cliffordRep</code>. Only Euclidean signature is formalized in these modules.</p>' '\n'
        + details("clifford-algebra",
                  'Multiply vectors so that a vector times itself is its squared length and perpendicular '
                  'vectors anticommute. A product of two unit vectors then encodes a rotation as two mirror '
                  'reflections, which is how the spin group sits inside the algebra. The picture omits the '
                  'sign convention (some authors use −Q), indefinite or degenerate forms and characteristic 2. '
                  'Fidelity: 76/100.') + '\n'
        r'<p><strong>Example.</strong> For orthogonal unit vectors, $(e_1e_2)^2=-e_1e_1e_2e_2=-1$, so a '
        r'bivector squares to $-1$ like the imaginary unit (<code>pair_sq_of_orthogonal</code>). The '
        r'<a href="#pauli-matrices">Pauli matrices</a> obey the Clifford relations of $\mathbb R^3$.</p>' '\n'
        f'<p class="entry-references">Source review: {code(*src)}; {link(ML_SPIN, "Mathlib SpinGroup.lean")}, '
        f'{link(ML_STAR, "Star.lean")}; {link(WIKI_CLIFFORD, "Clifford algebra")}.</p>'
        '<p>Related: <a href="#spin-group-spinor">Spin(n)</a> · <a href="#chiral-spinor">chiral spinor</a> '
        '· <a href="#exterior-algebra">exterior algebra</a> · '
        '<a href="#special-orthogonal-group">SO(n)</a>.</p>\n'),
    source_references=src,
    sources_evidence=[
        local(SPIN, ["quadraticForm", "quadraticForm_apply", "Clifford", "clifford_finrank",
                     "unit_vector_star_mul", "vectorUnit_mem_lipschitz", "pair_mem_spin",
                     "pair_sq_of_orthogonal", "Spin"],
              "Positive Euclidean form sum_i x_i^2 with Clifford convention iota(v)^2 = Q(v); Clifford n is "
              "Mathlib's CliffordAlgebra of it; dimension 2^n; header and unit_vector_star_mul: Mathlib's star "
              "is Clifford conjugation, so star(v) * v = -1 for a unit vector; orthogonal unit-vector pairs "
              "square to -1."),
        local(UNITWORD, ["mem_spin_iff_even_unit_word", "odd_unit_word_not_spin"],
              "Complete characterization: an element of the Clifford algebra lies in spinGroup iff it is a "
              "product of an even number of unit vectors; odd unit words are excluded."),
        local(SPINOR, ["gamma", "gamma_square", "gamma_anticommute", "vector_square", "cliffordRep"],
              "Ten signed bit-flip operators on the 32-dimensional complex space with gamma_i^2 = 1 and "
              "anticommuting distinct pairs, lifted by CliffordAlgebra.lift to a real algebra map; only "
              "Euclidean signature, n = 10."),
        web(ML_SPIN, "module docstring (Main definitions, Implementation Notes, TODO); lipschitzGroup; pinGroup; "
                     "spinGroup",
            "lipschitzGroup is the subgroup closure of invertible vectors iota Q m (the docstring leaves the "
            "reverse inclusion with the stabilizer definition open); pinGroup = lipschitzGroup inf unitary; "
            "spinGroup = pinGroup inf even. Same file as the local checkout at the lake-manifest revision."),
        web(ML_STAR, "module docstring; instStarRing; star_iota",
            "star x := reverse (involute x) is Clifford conjugation and star (iota Q m) = - iota Q m."),
        web(WIKI_CLIFFORD, "lead and definition (v^2 = Q(v), footnote on the -Q convention); basis and dimension "
                           "2^n; grading and grade involution; transpose and Clifford conjugation; relation to the "
                           "exterior algebra; Lipschitz group; Pin and Spin",
            "General definition, sign conventions, dimension, even/odd grading, conjugations."),
    ],
    findings=("New entry. The general definition follows the fetched article (with its sign-convention footnote); "
              "'orthogonal vectors anticommute' is the polarization of v^2 = Q(v). The PhysProof paragraph states "
              "the Mathlib star convention exactly as unit_vector_star_mul proves it, so a single unit vector is "
              "not star-unitary (v* v = -1, not 1) and the spin group is characterized by "
              "mem_spin_iff_even_unit_word, not by an informal 'Spin is generated by pairs' claim. Mathlib's "
              "lipschitzGroup is described by its actual (generated-subgroup) definition. The Spin(10) gamma "
              "operators and cliffordRep are stated for n = 10 only; 'Only Euclidean signature is formalized in "
              "these modules' is scoped to the cited files. A scratch replay (not committed) elaborated #check and "
              "#print axioms for every cited PhysProof theorem: all depend only on propext, Classical.choice and "
              "Quot.sound. 'Anticommutator' is not a match term (ccr-car owns it); 'spin group' and 'Spin(n)' "
              "stay with spin-group-spinor."),
))

# 2 ------------------------------------------------------------------ chiral spinor
src = [SPINOR, IRRED, UNITARY, LIEACT]
ENTRIES.append(dict(
    id="chiral-spinor",
    title="Chiral (half-spin) spinor and Dirac spinor",
    category=MATH,
    aliases=["Weyl representation", "chiral representation", "16 of Spin(10)"],
    match_terms=["chiral spinor", "chiral spinors", "half-spin representation", "half-spin representations",
                 "half-spinor", "half-spinors", "Weyl spinor", "Weyl spinors", "Dirac spinor", "Dirac spinors"],
    code_terms=["chiralRep", "diracRep"],
    html=(
        r'<p class="entry-definition">For even $n=2m$ the complexified <a href="#clifford-algebra">Clifford '
        r'algebra</a> of $\mathbb R^n$ has one irreducible module $S$, of dimension $2^m$: the <strong>Dirac '
        r'spinor</strong> space. Under the spin group it splits as $S^+\oplus S^-$, two inequivalent irreducible '
        r'<strong>half-spin</strong> (chiral, Weyl) representations of dimension $2^{m-1}$. They are the '
        r'eigenspaces of the volume element $\omega=e_1\cdots e_n$, which anticommutes with vectors, so a single '
        r'vector swaps them. A Lorentzian Dirac spinor has four components and two Weyl halves.</p>' '\n'
        r'<p class="entry-scope">PhysProof’s EuclideanSpin10 modules build them for $n=10$, Euclidean: <code>DiracSpace</code> is '
        r'$\mathbb C^{32}$ on five bits (<code>dirac_dimension</code>) with <code>diracRep</code>, and '
        r'<code>chiral b</code> is the 16-dimensional span of basis spinors of one bit parity (<code>chiral_dimension</code>), '
        r'which each gamma flips (<code>parity_flip</code>). The volume element acts by $i$ on <code>chiral '
        r'false</code> and $-i$ on <code>chiral true</code> (<code>chiral_volume</code>), so every intertwiner '
        r'from the first to the second is zero (<code>chiral_intertwiner_zero</code>) and they are not '
        r'isomorphic; both are irreducible '
        r'(<code>chiralRep_isIrreducible</code>) and unitary (<code>chiralUnitary</code>).</p>' '\n'
        r'<p class="entry-scope">The $\mathfrak{so}(10)$ action $\tfrac14\sum A_{ij}\gamma_i\gamma_j$ is faithful '
        r'on $S$ (<code>diracLieHom_injective</code>) and its symmetric cubic trace vanishes on each half '
        r'(<code>chiralMatrixAction_cubic</code>). Reading a 16 as a fermion generation is physics: see '
        r'<a href="#spin10-gut">Spin(10) GUT</a>.</p>' '\n'
        + details("chiral-spinor",
                  'The 32 Dirac components split into two 16-component halves that rotations never mix, like '
                  'light split by a polarizer; the volume element plays the polarizer, and a single gamma '
                  'matrix (a reflection) swaps the halves. The picture omits that calling one half left-handed '
                  'is a convention, and that in dimensions divisible by four each half is self-dual. '
                  'Fidelity: 70/100.') + '\n'
        r'<p><strong>Example.</strong> Five bits give $2^5=32$ basis spinors: 16 with an even number of ones '
        r'(<code>chiral false</code>) and 16 with an odd number (<code>chiral true</code>).</p>' '\n'
        f'<p class="entry-references">Source review: {code(*src)}; {link(WIKI_SPINREP, "Spin representation")}, '
        f'{link(WIKI_DIRAC, "Dirac spinor")}.</p>'
        '<p>Related: <a href="#spin-group-spinor">spinor representation</a> · <a href="#spin-spinor">spinor</a> '
        '· <a href="#representation-theory">irreducible representation</a>.</p>\n'),
    source_references=src,
    sources_evidence=[
        local(SPINOR, ["DiracSpace", "gamma", "cliffordRep", "diracRep", "dirac_dimension", "parity",
                       "parity_flip", "chiral", "chiralRep", "chiral_dimension", "volume", "dirac_volume",
                       "chiral_volume", "chiral_intertwiner_zero"],
              "C^32 indexed by Fin 5 -> Bool; Clifford and Spin 10 actions; chiral b = spinors supported on "
              "occupation parity b, dimension 16; gamma flips parity; volume = product of the five coordinate "
              "pairs acts by I * grading, i.e. by i on chiral false and -i on chiral true; every C-linear T from "
              "chiral false to chiral true commuting with all chiralRep g is zero."),
        local(IRRED, ["chiralRep_isIrreducible"],
              "Both chiral representations are irreducible in Mathlib's Representation.IsIrreducible sense; "
              "header: does not identify the full canonical Spin Lie algebra."),
        local(UNITARY, ["chiralUnitary", "chiralMatrix_volume"],
              "Dirac and chiral actions land in Matrix.unitaryGroup in the occupation basis; header: no "
              "irreducibility, branching or anomaly result proved in that file."),
        local(LIEACT, ["So10", "diracAction", "diracLieHom", "diracLieHom_injective", "chiralLieHom",
                       "chiralMatrixAction_cubic"],
              "Mathlib's skew-matrix Lie algebra so(10) acts by (1/4) sum A_ij gamma_i gamma_j; the Dirac Lie "
              "map is injective; the symmetric cubic trace tr(A(BC+CB)) vanishes on each chiral half; header: "
              "no manifold or tangent identification of Spin asserted."),
        web(WIKI_SPINREP, "even-dimensional case n = 2m: Dirac module of dimension 2^m, half-spin (Weyl, chiral) "
                          "representations S+ and S- of dimension 2^(m-1), inequivalent; duality: S+ dual to S- "
                          "when m is odd, self-dual when m is even; odd-dimensional case",
            "General definition of Dirac and half-spin representations and their duality."),
        web(WIKI_DIRAC, "lead and decomposition into Weyl spinors; gamma matrices as Clifford generators",
            "Lorentzian Dirac spinors have four complex components and consist of two two-component Weyl "
            "spinors."),
    ],
    findings=("New entry. Inequivalence of the two in-tree chiral actions rests exactly on chiral_intertwiner_zero "
              "(the only nonzero-intertwiner direction needed: an isomorphism would be a nonzero intertwiner "
              "from chiral false to chiral true). 'Eigenspaces of the volume element' and 'a single vector swaps "
              "them' are the elementary consequences of omega anticommuting with each e_i when n is even (the "
              "fetched Spin representation article does not discuss the volume element); in-tree they are "
              "chiral_volume and parity_flip for n = 10. The duality of the halves (dual for n = 2 mod 4, "
              "self-dual for n = 0 mod 4) is left to the intuition panel for length. The physics use of a 16 as a fermion generation is routed to the "
              "spin10-gut entry, which another wave-2 package revises; this entry makes no claim about it. "
              "'Spinor', 'spinors' and 'spinor representation' stay with spin-spinor and spin-group-spinor. "
              "Scratch replay: every cited theorem depends only on propext, Classical.choice and Quot.sound."),
))

# 3 ------------------------------------------------------------------ exterior algebra
src = [SPIN, CONTRACT, EXTACT, EXTKER]
ENTRIES.append(dict(
    id="exterior-algebra",
    title="Exterior algebra and compound matrices",
    category=MATH,
    aliases=["wedge product", "Λ(V)", "second compound"],
    match_terms=["exterior algebra", "exterior algebras", "Grassmann algebra", "compound matrix",
                 "compound matrices"],
    code_terms=["ExteriorAlgebra", "equivExterior"],
    html=(
        r'<p class="entry-definition">The <strong>exterior algebra</strong> $\Lambda(V)$ of a vector space $V$ is '
        r'the associative algebra generated by $V$ with $v\wedge v=0$, hence $u\wedge v=-v\wedge u$. Wedges of '
        r'basis vectors in increasing order form a basis indexed by subsets, so $\dim\Lambda^kV=\binom nk$ and '
        r'$\dim\Lambda V=2^n$. A linear map $A$ induces $\Lambda^kA$, whose matrix in that basis is the '
        r'<strong>compound matrix</strong> $C_k(A)$ of $k\times k$ minors; $C_k(AB)=C_k(A)C_k(B)$ strengthens '
        r'the Cauchy–Binet formula. If 2 is invertible, a <a href="#clifford-algebra">Clifford algebra</a> is '
        r'isomorphic to $\Lambda(V)$ as a vector space, not as an algebra unless $Q=0$.</p>' '\n'
        r'<p class="entry-scope">PhysProof uses Mathlib’s <code>ExteriorAlgebra</code>: <code>cliffordBasis</code> '
        r'carries the subset basis through <code>equivExterior</code> to the $2^n$ Clifford coordinates. '
        r'<code>exteriorEuler</code>, built from wedging and contraction, multiplies each basis wedge by its '
        r'degree (<code>exteriorEuler_basis</code>), used to prove that an even Clifford element commuting '
        r'with all coordinate vectors is a real scalar (<code>even_axis_centralizer_scalar</code>).</p>'
        '\n'
        r'<p class="entry-scope">The tree’s compound matrix is the second compound of a complex $4\times4$ '
        r'matrix: <code>compound</code> lists its $2\times2$ minors, with '
        r'<code>compound_wedge</code> and <code>compound_mul</code>, and '
        r'<code>matrix_eq_sign_of_compound_eq_one</code> shows $C_2(A)=1$ forces $A=\pm I$. Fermion states use '
        r'the <a href="#symmetric-exterior-power">exterior power</a>.</p>' '\n'
        + details("exterior-algebra",
                  'Wedge products measure oriented areas and volumes: u∧v is the parallelogram of u and v with '
                  'a sign for its orientation, and it vanishes when the vectors are parallel. A compound matrix '
                  'records how a linear map scales and turns every coordinate parallelogram at once. The picture '
                  'omits the setting over general rings and how signs combine in higher degrees. '
                  'Fidelity: 74/100.') + '\n'
        r'<p><strong>Example.</strong> For $A=\mathrm{diag}(a,b,c,d)$, $C_2(A)=\mathrm{diag}(ab,ac,ad,bc,bd,cd)$. '
        r'If $C_2(A)=1$ then $ab=ac$ gives $b=c$; likewise all four entries agree, with square 1, so '
        r'$A=\pm I$.</p>' '\n'
        f'<p class="entry-references">Source review: {code(*src)}; {link(ML_CONTRACT, "Mathlib Contraction.lean")}; '
        f'{link(WIKI_EXTERIOR, "Exterior algebra")}, {link(WIKI_COMPOUND, "Compound matrix")}.</p>'
        '<p>Related: <a href="#determinant">determinant</a> · <a href="#hodge-star">Hodge star</a> '
        '· <a href="#special-orthogonal-group">SO(n)</a>.</p>\n'),
    source_references=src,
    sources_evidence=[
        local(SPIN, ["cliffordBasis", "clifford_finrank"],
              "The Clifford basis is the exterior basis (Pi.basisFun).ExteriorAlgebra transported by "
              "(equivExterior (quadraticForm n)).symm; it is indexed by Finset (Fin n), giving dimension 2^n.",
              header=False),
        local(CONTRACT, ["coordinateContract", "ExteriorCoordinates", "exteriorEuler", "exteriorEuler_basis",
                         "joint_coordinate_contraction_kernel", "even_axis_centralizer_scalar"],
              "exteriorEuler = sum_i iota(e_i) * (contraction by the i-th coordinate) acts on each exterior basis "
              "element by the cardinality of its index set; the joint contraction kernel is the scalars; an even "
              "Clifford element commuting with every coordinate vector is a real scalar (header: evenness "
              "essential)."),
        local(EXTACT, ["compound", "wedge", "compound_wedge", "compound_mul"],
              "compound A is the 6x6 matrix of 2x2 minors of a complex 4x4 matrix in the fixed order "
              "01,02,03,12,13,23; it maps wedge u v to wedge (A u) (A v) and is multiplicative."),
        local(EXTKER, ["offDiagonal_eq_zero_of_compound_eq_one", "matrix_eq_sign_of_compound_eq_one"],
              "Any complex 4x4 matrix with trivial second compound is diagonal and then plus or minus the "
              "identity."),
        web(ML_CONTRACT, "module docstring (Main definitions); equivExterior",
            "In characteristic not two (Invertible (2 : R)) CliffordAlgebra Q is isomorphic as a module to the "
            "exterior algebra."),
        web(WIKI_EXTERIOR, "definition (v wedge v = 0, anticommutativity); basis and dimension; functoriality and "
                           "minors; interior product",
            "General definition, subset basis and binomial dimensions, Lambda^k of a linear map given by k x k "
            "minors."),
        web(WIKI_COMPOUND, "definition; properties (multiplicativity, relation to Cauchy-Binet, exterior powers, "
                           "identity, inverse, transpose)",
            "C_r(A) is the matrix of r x r minors, C_r(AB) = C_r(A) C_r(B) strengthens Cauchy-Binet, and it is "
            "the matrix of the r-th exterior power."),
        web(WIKI_CLIFFORD, "relation to the exterior algebra",
            "Vector-space isomorphism with the exterior algebra outside characteristic 2; algebra isomorphism "
            "only when Q = 0."),
    ],
    findings=("New entry. 'The tree's compound matrix is the second compound of a complex 4x4 matrix' rests on a "
              "grep of PhysProof/ at the base revision: the only compound-matrix definition is "
              "SpecialUnitaryExteriorSquareAction.compound (no general k-th compound and no general Cauchy-Binet "
              "in PhysProof). The example's diagonal case is the last step of matrix_eq_sign_of_compound_eq_one "
              "(the off-diagonal step is offDiagonal_eq_zero_of_compound_eq_one). The fermionic Fock-space use is "
              "routed to symmetric-exterior-power, which owns 'exterior power'; 'wedge product' is a search alias "
              "only. Other in-tree users of Mathlib's ExteriorAlgebra (HodgeStar.lean, FockSpace.lean, "
              "Mathlib/HilbertTensorProduct.lean, Mathlib/IteratedTensor.lean) are not described here. Scratch "
              "replay: every cited theorem depends only on propext, Classical.choice and Quot.sound."),
))

# 4 ------------------------------------------------------------------ SO(n)
src = [SOGROUP, SOREFL, GIVENS, COMPACTSIMPLE, ACTKER, COVER]
ENTRIES.append(dict(
    id="special-orthogonal-group",
    title="Special orthogonal group SO(n) and its Lie algebra so(n)",
    category=MATH,
    aliases=["so(n)", "rotation matrix", "Cartan-Dieudonne"],
    match_terms=["SO(n)", "SO(3)", "special orthogonal group", "special orthogonal groups", "rotation group",
                 "rotation groups", "Cartan–Dieudonné theorem", "orthogonal reflection", "orthogonal reflections",
                 "Givens rotation", "Givens rotations"],
    code_terms=["SpecialOrthogonalGroup"],
    html=(
        r'<p class="entry-definition">The <strong>special orthogonal group</strong> $SO(n)$, or rotation group, '
        r'consists of the real $n\times n$ matrices with $AA^{\mathsf T}=1$ and $\det A=1$. It is the identity '
        r'component of $O(n)$, a compact Lie group of dimension $n(n-1)/2$ whose Lie algebra $\mathfrak{so}(n)$ is '
        r'the skew-symmetric matrices. By the <strong>Cartan–Dieudonné theorem</strong> each element of $O(n)$ is '
        r'a product of at most $n$ orthogonal reflections, each of determinant $-1$, so a rotation uses an even '
        r'number. For $n&gt;2$ the fundamental group has order 2 and Spin(n) is the universal cover.</p>' '\n'
        r'<p class="entry-scope"><code>SpecialOrthogonalGroup</code> is this matrix subtype, proved compact; '
        r"<code>liealgebra_dim'</code> gives the skew matrices dimension $n(n-1)/2$, and "
        r'<code>SU2_double_covers_SO3</code> a two-to-one surjection $SU(2)\to SO(3)$. '
        r'<code>exists_even_reflection_factorization</code> transports Mathlib’s Cartan–Dieudonné theorem: each '
        r'element is a product of an even number, at most $n$, of nonzero-normal <code>reflectionMatrix</code> '
        r'factors. Givens rotations, '
        r'each turning one coordinate plane, generate the group (<code>eq_top_of_givens_mem</code>).</p>' '\n'
        r'<p class="entry-scope">The Clifford <a href="#spin-group-spinor">Spin(n)</a> maps onto it '
        r'(<code>toSpecialOrthogonal_surjective</code>) with kernel $\{1,-1\}$ for $n&gt;0$ '
        r'(<code>toSpecialOrthogonal_kernel_set</code>), as a covering map '
        r'(<code>toSpecialOrthogonal_isCoveringMap</code>). These modules do not prove Spin(n) simply '
        r'connected.</p>' '\n'
        + details("special-orthogonal-group",
                  'Rotations are the rigid motions that fix the origin and keep handedness; each can be built '
                  'from an even number of mirror flips, at most one per dimension. The picture omits the Lie '
                  'algebra of infinitesimal rotations and the topology: in SO(3) one full turn is a loop that '
                  'cannot be shrunk to a point, though two full turns can. Fidelity: 78/100.') + '\n'
        r'<p><strong>Example.</strong> $-I\in SO(2)$ is a product of two reflections '
        r'(<code>two_dimensional_nontrivial_factorization</code>).</p>' '\n'
        f'<p class="entry-references">Source review: {code(*src)}; {link(ML_REFL, "Mathlib reflections_generate_dim")}; '
        f'{link(WIKI_ORTHO, "Orthogonal group")}, {link(WIKI_CD, "Cartan–Dieudonné theorem")}, '
        f'{link(WIKI_GIVENS, "Givens rotation")}.</p>'
        '<p>Related: <a href="#su-n">SU(N)</a> · <a href="#clifford-algebra">Clifford algebra</a>.</p>\n'),
    source_references=src,
    sources_evidence=[
        local(SOGROUP, ["SpecialOrthogonalGroup", "text:instance (n : ℕ) : CompactSpace (SpecialOrthogonalGroup n)",
                        "LieAlg", "liealgebra_dim'", "SU2_double_covers_SO3"],
              "SO(n) as the subtype {A | A * A^T = 1 and det A = 1} with the subspace topology and a CompactSpace "
              "instance; LieAlg is the skew-symmetric subtype and liealgebra_dim' gives the real dimension "
              "n(n-1)/2 of skew matrices; SU2_double_covers_SO3: a surjective homomorphism SU(2) -> SO(3) whose "
              "kernel has ncard 2 (assert_no_sorry guards in the file)."),
        local(SOREFL, ["reflectionMatrix", "reflectionMatrix_det", "exists_even_reflection_factorization",
                       "reflectionMatrix_not_specialOrthogonal", "two_dimensional_nontrivial_factorization"],
              "Header: transports Mathlib's Cartan-Dieudonne factorization; every element is a product of an "
              "even number, at most n, of reflections with nonzero normals; a single nonzero reflection has "
              "determinant -1 and is not in SO(n); -1 in SO(2) is a product of exactly two."),
        local(GIVENS, ["eq_top_of_givens_mem"],
              "A subgroup containing every coordinate Givens rotation givensRotationSO p q hpq theta is all of "
              "SO(n)."),
        local(COMPACTSIMPLE, ["givensRotation", "givensRotationSO"],
              "givensRotation p q theta has cos theta at (p,p) and (q,q), -sin theta at (p,q), sin theta at (q,p) "
              "and the identity elsewhere: a rotation of one coordinate plane; givensRotationSO bundles it into "
              "SO(n) for p != q.", header=False),
        local(ACTKER, ["toSpecialOrthogonal", "toSpecialOrthogonal_surjective", "toSpecialOrthogonal_kernel_set"],
              "The Clifford vector action gives a homomorphism Spin n -> SO(n) that is surjective, with kernel "
              "{1, minusOne i} for any i : Fin n (so n > 0)."),
        local(COVER, ["toSpecialOrthogonal_isCoveringMap", "toSpecialOrthogonal_fiber_ncard"],
              "It is a covering map for every n, with two-point fibers in positive dimension; header: no global "
              "section or universal-cover theorem asserted."),
        web(ML_REFL, "LinearIsometryEquiv.reflections_generate_dim (docstring and signature); reflections_generate",
            "Every linear isometry of a finite-dimensional real inner product space is a product of at most "
            "finrank reflections (special case of Cartan-Dieudonne); zero vectors are allowed in the list."),
        web(WIKI_ORTHO, "lead; SO(n) as determinant-one orthogonal matrices, also called the rotation group; "
                        "compact Lie groups of dimension n(n-1)/2, SO(n) the identity component; Lie algebra of "
                        "skew-symmetric matrices; reflections; fundamental group of order 2 for n > 2 and Spin(n) "
                        "as universal cover",
            "General definition, name 'rotation group', dimension, Lie algebra, reflections, covering."),
        web(WIKI_CD, "statement (non-degenerate symmetric bilinear space, characteristic not 2, at most n "
                     "reflections); low-dimensional examples",
            "Cartan-Dieudonne theorem and the two-reflection description of plane rotations."),
        web(WIKI_GIVENS, "definition (rotation in the plane of two coordinate axes; cos/sin entries); use for "
                         "zeroing entries",
            "Definition of a Givens rotation."),
    ],
    findings=("New entry. The scope separates what is proved for the in-house matrix subtype (compactness, "
              "dimension of the skew matrices, SU(2) -> SO(3), even Cartan-Dieudonne factorization, Givens "
              "generation, the surjective covering map from the Clifford Spin with kernel {1,-1}) from textbook "
              "facts (identity component, manifold dimension, fundamental group, universal cover). A grep of "
              "PhysProof/ at the base revision finds SimplyConnectedSpace instances only for SU(n) and spheres, "
              "none for Spin or SO(n), and no fundamental-group computation for SO(n); the popup scopes this to "
              "'these modules'. SOConnectivity.lean's connectedness proof (private so_connected) is not cited. "
              "'Double cover', 'universal cover' and 'simply connected' are not match terms (the covering-map "
              "entry proposed in wave 2 owns them); bare 'reflection' is avoided (reflection-positivity, "
              "e8-root-system). 'SO(3)' is added as a match term because SO(3) always names this group; the "
              "matcher is case-insensitive for it, so lower-case so(3) and so(n), the Lie algebra, also open this "
              "entry, which defines both. Scratch replay: every cited theorem depends only on propext, "
              "Classical.choice and Quot.sound."),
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
                  "sources": [p for p in dict.fromkeys(local_paths) if p != primary] + urls, "scope": SCOPE}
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
        snapshots = {}
        for s in evidence_sources:
            if "sha256_if_local" in s:
                snapshots.setdefault(s["path_or_url"], s["sha256_if_local"])
        bound = dict(entry)
        bound["review"] = dict(review, schema_version=2, content_sha256=fingerprint(entry),
                               receipt={"path": receipt_rel, "sha256": hashlib.sha256(receipt_bytes).hexdigest()},
                               source_snapshots=[{"path": p, "sha256": d} for p, d in snapshots.items()])
        (HERE / "entries" / f"{id}.json").write_bytes(dump(bound))
        print(id, fingerprint(entry)[:12], hashlib.sha256(receipt_bytes).hexdigest()[:12])


if __name__ == "__main__":
    main()
