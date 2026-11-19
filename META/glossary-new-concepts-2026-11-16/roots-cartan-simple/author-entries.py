#!/usr/bin/env python3
"""Author four Lie-theory glossary entry fragments and their version-2 review receipts.

Run from the worktree root:
  python3 META/glossary-new-concepts-2026-11-16/roots-cartan-simple/author-entries.py

Concepts: root-system, cartan-matrix, cartan-subalgebra, simple-lie-algebra. They define
the general vocabulary that the existing e8-root-system, killing-form and
compact-simple-lie-group entries use without defining it, and keep the senses of the
name 'Cartan' apart (no entry matches the bare word).

Every local source is read from Git at BASE (not the working tree), its SHA-256 is
recorded, and every cited declaration is located by line in that exact content; a
missing declaration aborts the run. External URLs are recorded with the date they were
fetched in this review (2026-11-18). Outputs:

  reviews/<id>.json   authored review receipt (immutable once hashed)
  entries/<id>.json   insert-ready entry for dashboard/src/data/glossary-entries.json,
                      carrying the schema_version 2 binding to its receipt

The binding fields follow scripts/check-glossary-coverage.py (review_freshness). The
layout follows META/glossary-new-concepts-2026-11-15/author-entries.py.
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
OUT_REL = "META/glossary-new-concepts-2026-11-16/roots-cartan-simple"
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
             "kept separate from the general concept and from open targets; no bare 'Cartan' matching form.")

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
    """1-based line of a declaration in the BASE file."""
    text = base_bytes(path).decode()
    m = re.search(DECL.format(name=re.escape(name)), text, re.M)
    if not m:
        sys.exit(f"declaration not found at {BASE[:9]}: {path} :: {name}")
    return text.count("\n", 0, m.start()) + 1


def local(path: str, names: list[str], supports: str, header: bool = True) -> dict:
    data = base_bytes(path)
    parts = []
    if header:
        parts.append("module header")
    parts += [f"{n} (line {locate(path, n)})" for n in names]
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

LG = "PhysProof/Algebra/LieGroup/"
ROOTSYS = LG + "E8RootSystem.lean"
SIMPLEBASE = LG + "E8SimpleBase.lean"
CARTANGEO = LG + "E8CartanGeometry.lean"
GECK = LG + "E8GeckConstruction.lean"
ROOTID = LG + "E8GeckRootIdentification.lean"
COMPACTCARTAN = LG + "E8GeckCompactCartan.lean"
KILLING = LG + "E8GeckKillingForm.lean"
SIMPLICITY = LG + "E8GeckSimplicity.lean"
COMPACTSIMPLICITY = LG + "E8GeckCompactSimplicity.lean"
CENTROID = LG + "E8GeckScalarCentroid.lean"
SLKILLING = LG + "SpecialLinearKilling.lean"
COMPACTSIMPLE = LG + "CompactSimple.lean"
CURVATURE = "PhysProof/Geometry/FiberBundle/Curvature.lean"

WIKI_ROOT = "https://en.wikipedia.org/wiki/Root_system"
WIKI_CARTANMAT = "https://en.wikipedia.org/wiki/Cartan_matrix"
WIKI_CSA = "https://en.wikipedia.org/wiki/Cartan_subalgebra"
WIKI_SIMPLE = "https://en.wikipedia.org/wiki/Simple_Lie_algebra"
WIKI_SEMISIMPLE = "https://en.wikipedia.org/wiki/Semisimple_Lie_algebra"
WIKI_LIE = "https://en.wikipedia.org/wiki/Lie_algebra"
ML_ROOT = RAW + "Mathlib/LinearAlgebra/RootSystem/Defs.lean"
ML_BASE = RAW + "Mathlib/LinearAlgebra/RootSystem/Base.lean"
ML_RSCARTAN = RAW + "Mathlib/LinearAlgebra/RootSystem/CartanMatrix.lean"
ML_CARTANMAT = RAW + "Mathlib/LinearAlgebra/Matrix/Cartan/Basic.lean"
ML_CSA = RAW + "Mathlib/Algebra/Lie/CartanSubalgebra.lean"
ML_SEMISIMPLE = RAW + "Mathlib/Algebra/Lie/Semisimple/Defs.lean"

MATH = {"id": "sec-math", "title": "Mathematical foundations"}
ENTRIES = []

# 1 ------------------------------------------------------------------ root system
src = [ROOTSYS, SIMPLEBASE, ROOTID, COMPACTSIMPLE]
ENTRIES.append(dict(
    id="root-system",
    title="Root system (simple roots)",
    category=MATH,
    aliases=["root pairing", "base of a root system", "crystallographic root system"],
    match_terms=["root system", "root systems", "simple root", "simple roots"],
    code_terms=["RootPairing"],
    html=(
        '<p class="entry-definition">A <strong>root system</strong> is a finite set $\\Phi$ of nonzero vectors, '
        'the roots, that spans a real inner-product space and is mapped to itself by the reflection in each '
        'root’s orthogonal hyperplane. It is <em>crystallographic</em> when every '
        '$2(\\beta,\\alpha)/(\\alpha,\\alpha)$ is an integer, <em>reduced</em> when $\\pm\\alpha$ are the only '
        'roots proportional to $\\alpha$, and <em>irreducible</em> when it does not split into two nonempty '
        'orthogonal parts. <strong>Simple roots</strong> form a base: linearly independent roots in which every '
        'root has integer coefficients all $\\ge0$ or all $\\le0$. The reflections generate the finite Weyl '
        'group.</p>\n'
        '<p class="entry-scope">Mathlib’s <code>RootPairing</code> also stores coroots. '
        '<code>E8RootSystem.pairing</code> makes the 240 E8 vectors a crystallographic, reduced, irreducible '
        'root system, and <code>E8SimpleBase.base</code> gives eight simple roots from same-sign integer '
        'coordinates (<code>root_mem_or_neg_mem</code>); <code>rootEquivalence</code> identifies it with the roots '
        'of the split E8 Lie algebra. These modules use single reflections and build no Weyl group.</p>\n'
        '<p class="entry-scope"><code>CompactSimple.lean</code> has its own <code>RootSystem</code> '
        'structure, used only in <code>HasDynkinType</code>, whose body never mentions the group; so the declared '
        'axiom <code>compact_simple_classification</code> asserts only that some irreducible root system with the '
        'right rank and root count exists. No theorem relates it to the E8 pairing.</p>\n'
        + details("root-system",
                  'Think of a kaleidoscope: put a mirror perpendicular to each arrow and every mirror maps the '
                  'whole pattern of arrows to itself. Crystallographic means the arrows sit on a lattice, and the '
                  'simple roots are a minimal set of arrows from which every other arrow is built with '
                  'coefficients of one sign. The picture hides the coroots that Mathlib stores separately and says '
                  'nothing about which Lie algebra produced the arrows. Fidelity: 75/100.') + '\n'
        '<p><strong>Example.</strong> $A_2$ is six equal vectors in the plane at successive angles of 60°; two at '
        '120° form a base, and the Weyl group is the six symmetries of an equilateral triangle.</p>\n'
        f'<p class="entry-references">Source review: {code(*src)}; {link(ML_ROOT, "Mathlib RootSystem/Defs.lean")}, '
        f'{link(ML_BASE, "Base.lean")}; {link(WIKI_ROOT, "Root system")}.</p>'
        '<p>Related: <a href="#e8-root-system">E8 root system</a> · <a href="#lie-group-algebra">Lie algebra</a> '
        '· <a href="#compact-simple-lie-group">compact simple Lie group</a> · '
        '<a href="#inner-product">inner product</a>.</p>\n'),
    source_references=src,
    sources_evidence=[
        local(ROOTSYS, ["rootReflection", "pairing", "pairing_isRootSystem", "root_type_card",
                        "pairing_crystallographic", "pairing_reduced", "pairing_irreducible"],
              "RootPairing on the 240 real E8 vectors with identical coroots and the actual dot product; "
              "IsRootSystem (spanning), IsCrystallographic, IsReduced and IsIrreducible instances; reflections "
              "are built root by root, no Weyl group is named."),
        local(SIMPLEBASE, ["simple_linearIndepOn", "root_mem_or_neg_mem", "base", "base_card"],
              "Eight explicit simple roots, linearly independent, with every root or its negative in their "
              "additive closure, give a Mathlib RootPairing.Base of cardinality 8."),
        local(ROOTID, ["rootEquivalence", "actual_root_card"],
              "RootPairing.Equiv between the constructed E8 pairing and the Killing root system of the split "
              "algebra's Cartan subalgebra; 240 roots."),
        local(COMPACTSIMPLE, ["RootSystem", "IsIrreducible", "HasDynkinType", "compact_simple_classification"],
              "In-house axiomatic RootSystem structure (roots nonzero, span, reduced, reflection-stable, integral "
              "Cartan integers) and its orthogonal-decomposition irreducibility; HasDynkinType's body does not "
              "mention G (its docstring says so), so compact_simple_classification, a declared axiom, asserts "
              "only existence of such a root system with the type's rank and root count.", header=False),
        web(ML_ROOT, "module docstring; structure RootPairing; def pairing; class IsRootSystem",
            "Root pairing data (roots, coroots, root-coroot pairing 2, reflection permutations); a root system is "
            "a root pairing whose roots and coroots span."),
        web(ML_BASE, "module docstring; structure RootPairing.Base",
            "Base: linearly independent simple roots and coroots, every root or its negative in the additive "
            "closure; agrees with the informal notion for reduced pairings; Weyl-group remark."),
        web(WIKI_ROOT, "definition (four axioms); crystallographic and reduced; irreducible; positive and simple "
            "roots; Weyl group; Dynkin diagram; rank-2 example A2",
            "General definition, base of simple roots with same-sign integer coefficients, Weyl group finite and "
            "generated by reflections, A2 has six roots and a six-element Weyl group."),
    ],
    findings=("New entry. Two separate root-system formalizations exist at the base revision and both are named: "
              "Mathlib's RootPairing (used by the E8 modules) and CompactSimple.lean's in-house RootSystem "
              "structure. A read-only grep of PhysProof/ at the base finds the in-house structure used only in "
              "HasDynkinType (and a comment in Axioms/DegenerateStatements.lean), so 'no theorem relates that "
              "structure to the E8 pairing' is a tree-wide statement backed by that grep, not by a hashed "
              "source. The same grep (case-insensitive 'weyl group' and 'weylGroup') finds no Weyl group "
              "construction; the scope sentence is limited to the cited E8 modules, which use single "
              "reflections. SU2Irreps.lean has theorems titled 'Weyl reflection symmetry' of sl2 weights; they "
              "are not a Weyl group and are not cited. The matching form 'simple root' also has a polynomial "
              "sense (a root of multiplicity one); a corpus grep at the base finds only the Lie sense, recorded "
              "as a residual risk. 'E8 root system' stays with e8-root-system: the reader matcher takes the "
              "longest match at the earliest position (validated by a ported matcher control)."),
))

# 2 ------------------------------------------------------------------ Cartan matrix
src = [SIMPLEBASE, CARTANGEO, GECK, ROOTID, COMPACTSIMPLE]
ENTRIES.append(dict(
    id="cartan-matrix",
    title="Cartan matrix (Dynkin diagram)",
    category=MATH,
    aliases=["Cartan integers", "Coxeter–Dynkin diagram"],
    match_terms=["Cartan matrix", "Cartan matrices", "Dynkin diagram", "Dynkin diagrams"],
    code_terms=["CartanMatrix"],
    html=(
        '<p class="entry-definition">The <strong>Cartan matrix</strong> of a reduced crystallographic root system '
        'with simple roots $\\alpha_i$ has integer entries '
        '$A_{ij}=2(\\alpha_i,\\alpha_j)/(\\alpha_j,\\alpha_j)$ (some texts transpose it): 2 on the diagonal, '
        '$0,-1,-2$ or $-3$ elsewhere, positive definite after a positive diagonal rescaling. The '
        '<strong>Dynkin diagram</strong> draws a node per simple root, $A_{ij}A_{ji}$ edges between nodes $i$ and '
        '$j$, and an arrow toward the shorter root; diagram, matrix and root system determine one another up to '
        'isomorphism.</p>\n'
        '<p class="entry-scope">Not the Cartan subalgebra, Cartan involution, Killing–Cartan classification or '
        'modular-representation Cartan matrix.</p>\n'
        '<p class="entry-scope"><code>E8SimpleBase.cartan_matrix</code> shows the constructed E8 base has '
        'Mathlib’s Bourbaki matrix <code>CartanMatrix.E₈</code>; <code>E8CartanGeometry</code> rederives its '
        'determinant one (Mathlib also proves it) and proves it positive definite by an explicit LDL '
        '<code>factorization</code>. <code>rootEquivalence</code> identifies the E8 Lie algebra’s root system with '
        'the constructed one because the matrices agree; <code>treeSign</code> two-colours the E8 Dynkin tree, '
        '$DAD=4I-A$ for its sign matrix $D$.</p>\n'
        '<p class="entry-scope"><code>DynkinType</code> in <code>CompactSimple.lean</code> lists nine type '
        'labels, not graphs; <code>HasDynkinType</code> records only rank and root count, which cannot separate '
        '$B_n$ from $C_n$ or $E_6$ from $B_6$, $C_6$ (<code>dynkinType_dimCollision_sound</code>), though their '
        'Cartan matrices differ.</p>\n'
        + details("cartan-matrix",
                  'The Cartan matrix is the root system compressed to a table of angles and length ratios between '
                  'its simple roots, and the Dynkin diagram is the same table drawn as a graph: no edge for a right '
                  'angle, one, two or three edges as the angle opens, an arrow toward the shorter root. From the '
                  'table alone the whole root system can be rebuilt. The image hides the choice of base and of '
                  'numbering, and the transpose convention. Fidelity: 82/100.') + '\n'
        '<p><strong>Example.</strong> $A_2$ has $\\begin{pmatrix}2&amp;-1\\\\-1&amp;2\\end{pmatrix}$, determinant 3; '
        'its Dynkin diagram is two nodes and one edge.</p>\n'
        f'<p class="entry-references">Source review: {code(*src)}; {link(ML_RSCARTAN, "Mathlib RootSystem/CartanMatrix.lean")}, '
        f'{link(ML_CARTANMAT, "Matrix/Cartan/Basic.lean")}; {link(WIKI_CARTANMAT, "Cartan matrix")}.</p>'
        '<p>Related: <a href="#e8-root-system">E8 root system</a> · <a href="#matrix">matrix</a> · '
        '<a href="#determinant">determinant</a>.</p>\n'),
    source_references=src,
    sources_evidence=[
        local(SIMPLEBASE, ["base", "cartan_matrix"],
              "The Cartan matrix of the constructed base equals CartanMatrix.E₈ entrywise (Bourbaki numbering; "
              "the module's examples check an adjacent -1 and an orthogonal 0)."),
        local(CARTANGEO, ["cartan", "pivots", "factorization", "integer_det", "positive_definite"],
              "Explicit LDL factorization with eight positive pivots, determinant one over the integers and "
              "positive definiteness over the reals. The header's last sentence about 'the four original E8 "
              "axioms' is stale (retired in d05d265a7) and is not repeated."),
        local(GECK, ["treeSign", "treeSign_conjugation"],
              "Bipartition signs of the E8 Dynkin tree: diag(s) A diag(s) = 4 - A, proved by decide +kernel."),
        local(ROOTID, ["rootEquivalence"],
              "Built with Mathlib's RootPairing.Base.equivOfCartanMatrixEq: the Killing root system of the split "
              "algebra and the constructed E8 system are equivalent because their Cartan matrices agree."),
        local(COMPACTSIMPLE, ["DynkinType", "HasDynkinType", "dynkinType_rank_dim_classifies",
                              "dynkinType_dimCollision_sound"],
              "DynkinType is an inductive list of nine labels with rank and dimension formulas; HasDynkinType "
              "compares rank and root count only; the (rank, dim) fibres are singletons, the B_n/C_n pairs and "
              "the rank-6 triple {B6, C6, E6}, proved in both directions.", header=False),
        web(ML_RSCARTAN, "module docstring; def RootPairing.Base.cartanMatrixIn; abbrev cartanMatrix",
            "Mathlib's (i, j) entry is the pairing of root i with coroot j; Cartan matrix nondegenerate; a root "
            "system is determined by its Cartan matrix (equivOfCartanMatrixEq); Dynkin-diagram connectedness."),
        web(ML_CARTANMAT, "module docstring; def CartanMatrix.E; lemma E_eight_eq; E₈ alias; E₈_det; "
            "Matrix.IsFiniteCartan.exists_posDef",
            "Bourbaki E8 matrix (plate VII), E₈ is a deprecated alias of E 8, Mathlib proves det = 1, and a "
            "finite-type Cartan matrix becomes positive definite after a positive diagonal rescaling."),
        web(WIKI_CARTANMAT, "definition (Lie algebras); properties; determinants table; other meanings",
            "Integer entries, diagonal 2, nonpositive off-diagonal, A = DS with S positive definite, det E_n = "
            "9 - n so det E8 = 1, det A_n = n + 1, transpose convention a_ji, modular-representation sense."),
        web(WIKI_ROOT, "Dynkin diagram section",
            "One node per simple root; no edge, single, double, triple edges for 90, 120, 135, 150 degrees; "
            "arrow toward the shorter root."),
    ],
    findings=("New entry. Mathlib's entry convention <alpha_i, alpha_j^vee> = 2(alpha_i, alpha_j)/(alpha_j, "
              "alpha_j) matches the definition sentence; Wikipedia indexes the same number as a_ji, hence 'some "
              "texts use the transpose'. Mathlib at the pinned revision proves CartanMatrix.E₈_det, so the "
              "entry says E8CartanGeometry rederives determinant one rather than calling it the only proof; the "
              "module's comment about 'Mathlib's unproved determinant placeholder' does not describe the current "
              "pin and is not repeated (advisory for the module owner). Senses of 'Cartan' at the base: Cartan "
              "matrix, Cartan subalgebra (also 'Cartan generator/plane/element'), Cartan involution "
              "(E8GeckKillingForm 'Cartan positivity'), Killing-Cartan classification (CompactSimple), "
              "Cartan-Dieudonne (SpecialOrthogonalReflections), Maurer-Cartan (YangMillsClassical) and the "
              "Hadamard CartanBounds module; only the two full phrases owned here become matching forms. A "
              "read-only grep finds no PhysProof declaration that builds a Dynkin diagram as a graph; the "
              "CompactSimple module docstring's bullet 'DynkinDiagram' names no declaration."),
))

# 3 ------------------------------------------------------------------ Cartan subalgebra
src = [GECK, ROOTID, COMPACTCARTAN, CURVATURE]
ENTRIES.append(dict(
    id="cartan-subalgebra",
    title="Cartan subalgebra",
    category=MATH,
    aliases=["splitting Cartan subalgebra", "maximal toral subalgebra", "root space decomposition"],
    match_terms=["Cartan subalgebra", "Cartan subalgebras"],
    code_terms=["IsCartanSubalgebra"],
    html=(
        '<p class="entry-definition">A <strong>Cartan subalgebra</strong> $\\mathfrak h$ of a Lie algebra '
        '$\\mathfrak g$ is a nilpotent subalgebra equal to its own normalizer. If $\\mathfrak g$ is '
        'finite-dimensional semisimple over an algebraically closed field of characteristic zero, $\\mathfrak h$ is '
        'maximal abelian with $\\operatorname{ad}$ diagonalizable, all choices are conjugate, '
        '$\\dim\\mathfrak h$ is the rank, and $\\mathfrak g=\\mathfrak h\\oplus\\bigoplus_{\\alpha}\\mathfrak g_\\alpha$ '
        'with one-dimensional root spaces whose weights form a root system. Over $\\mathbb R$ a <em>split</em> one '
        'acts with real eigenvalues, like the traceless diagonal matrices in $\\mathfrak{sl}_n(\\mathbb R)$.</p>\n'
        '<p class="entry-scope">Mathlib’s <code>IsCartanSubalgebra</code> is this definition. '
        '<code>E8GeckConstruction.Cartan</code> is an 8-dimensional abelian one in the split real E8 '
        'algebra; <code>cartan_triangularizable</code> proves it splits over $\\mathbb R$ by self-adjointness, and '
        'its 240 one-dimensional root spaces give dimension 248. <code>compactCartan_isCartan</code> puts '
        '$i\\mathfrak h$ in the compact form, self-centralizing, its exponential rotating the simple-root '
        'planes.</p>\n'
        '<p class="entry-scope">The su(3) generators $T_3,T_8$ that the <a href="#killing-form">Killing form</a> '
        'entry calls Cartan directions span a Cartan subalgebra in the textbook sense; '
        '<code>gellMann_cartan_maximality</code> proves anything commuting with $T_3$ lies in their span, without '
        'Mathlib’s predicate.</p>\n'
        + details("cartan-subalgebra",
                  'A Cartan subalgebra is a largest set of symmetry generators that can all be diagonalized at '
                  'once, like isospin and hypercharge for su(3): their eigenvalues label the states, and every '
                  'other generator shifts those labels by a root. The picture fits semisimple and compact '
                  'algebras; for general Lie algebras the definition is nilpotent and self-normalizing, not '
                  'abelian. Fidelity: 72/100.') + '\n'
        '<p><strong>Example.</strong> In $\\mathfrak{sl}_2$, $\\mathfrak h=\\{\\operatorname{diag}(a,-a)\\}$; '
        '$\\operatorname{ad}\\operatorname{diag}(1,-1)$ has eigenvalues $2,0,-2$ on $e,h,f$.</p>\n'
        f'<p class="entry-references">Source review: {code(*src)}; {link(ML_CSA, "Mathlib Lie/CartanSubalgebra.lean")}; '
        f'{link(WIKI_CSA, "Cartan subalgebra")}.</p>'
        '<p>Related: <a href="#lie-group-algebra">Lie algebra</a> · <a href="#killing-form">Killing form</a> · '
        '<a href="#e8-root-system">E8 root system</a>.</p>\n'),
    source_references=src,
    sources_evidence=[
        local(GECK, ["matrixAlgebra", "Cartan", "cartan_isCartanSubalgebra", "cartan_isLieAbelian",
                     "cartan_dimension"],
              "Geck construction on the proved E8 base; the Cartan subalgebra cartanSubalgebra' carries Mathlib's "
              "IsCartanSubalgebra and IsLieAbelian instances and has finrank 8; header separates the 248-dimensional "
              "defining space from the algebra's dimension."),
        local(ROOTID, ["cartan_triangularizable", "rootEquivalence", "actual_root_card",
                       "actual_rootSpace_dimension", "rootDecomposition", "algebra_dimension"],
              "Self-adjoint Cartan action gives IsTriangularizable over R (split, no algebraic closure); 240 roots, "
              "one-dimensional root spaces, internal direct-sum decomposition, dimension 248."),
        local(COMPACTCARTAN, ["embedding", "compactCartan", "compactCartan_dimension", "self_centralizer",
                              "compactCartan_isCartan", "cartanExp", "rotation_skew"],
              "Imaginary-unit embedding of the split Cartan subalgebra into the compact form; dimension 8, "
              "self-centralizing, self-normalizing, IsCartanSubalgebra; continuous exponential homomorphism "
              "rotating simple-root planes; header disclaims torus and maximal-torus claims."),
        local(CURVATURE, ["gellMann_cartan_commutes", "gellMann_cartan_maximality"],
              "[e2, e7] = 0 for the rescaled su(3) structure-constant algebra, and [X, e2] = 0 forces the six "
              "non-diagonal coordinates of X to vanish, so X lies in span(e2, e7): the maximal-abelian form. No "
              "Mathlib IsCartanSubalgebra statement.", header=False),
        web(ML_CSA, "module docstring; class LieSubalgebra.IsCartanSubalgebra",
            "Cartan subalgebra = nilpotent and self-normalizing; splitting Cartan subalgebra = add "
            "LieModule.IsTriangularizable."),
        web(WIKI_CSA, "definition; semisimple characterization; root space decomposition; splitting Cartan "
            "subalgebras; conjugacy; sl(n) example; rank",
            "General definition, maximal abelian ad-diagonalizable in the algebraically closed char-0 semisimple "
            "case, conjugacy, one-dimensional root spaces forming a root system, sl(n) traceless diagonal example, "
            "rank as the common dimension."),
    ],
    findings=("New entry. Premise correction: the work item's scout said the killing-form entry's 'Cartan "
              "directions' are 'not this concept'. The two diagonal su(3) generators do span a Cartan subalgebra "
              "of su(3) in the textbook sense (su(3) is compact semisimple, and a maximal abelian subalgebra of a "
              "compact semisimple real Lie algebra is a Cartan subalgebra); in-tree, Curvature.lean proves the "
              "commuting and maximal-abelian facts, not Mathlib's predicate, and the entry says exactly that. "
              "The killing-form entry itself is not edited (outside this package). Of the E8 senses, only the "
              "split real Cartan subalgebra and its compact image are described; E8GeckRealStructure also uses "
              "self-normalization but adds nothing a reader needs here. Maximal torus is a separate missing "
              "concept and is not defined here."),
))

# 4 ------------------------------------------------------------------ simple / semisimple Lie algebra
src = [KILLING, SIMPLICITY, COMPACTSIMPLICITY, CENTROID, SLKILLING]
ENTRIES.append(dict(
    id="simple-lie-algebra",
    title="Simple and semisimple Lie algebra (Lie ideal)",
    category=MATH,
    aliases=["ideal of a Lie algebra", "radical of a Lie algebra"],
    match_terms=["simple Lie algebra", "simple Lie algebras", "semisimple Lie algebra",
                 "semisimple Lie algebras", "Lie ideal", "Lie ideals"],
    code_terms=["LieIdeal", "LieAlgebra.IsSimple", "LieAlgebra.IsSemisimple"],
    html=(
        '<p class="entry-definition">A <strong>Lie ideal</strong> of a Lie algebra $\\mathfrak g$ is a subspace '
        '$I$ with $[\\mathfrak g,I]\\subseteq I$. $\\mathfrak g$ is '
        '<strong>simple</strong> if it is non-abelian with no ideals but $0$ and $\\mathfrak g$, which excludes '
        'dimension one. A finite-dimensional $\\mathfrak g$ is <strong>semisimple</strong> if its only solvable '
        'ideal is $0$; in characteristic zero this is equivalent to being a direct sum of simple ideals, and to a nondegenerate '
        '<a href="#killing-form">Killing form</a>. The finite-dimensional simple complex Lie algebras form four '
        'infinite families and five exceptional ones, $\\mathfrak e_8$ the largest.</p>\n'
        '<p class="entry-scope">Mathlib’s <code>LieAlgebra.IsSimple</code> is the two-ideal definition and '
        '<code>IsSemisimple</code> the direct-sum form. <code>E8GeckKillingForm.isSemisimple</code> proves the '
        'split real E8 algebra semisimple from its zero center and a positive trace form; '
        '<code>E8GeckSimplicity.isSimple</code> proves it simple from its irreducible root system, and '
        '<code>E8GeckCompactSimplicity.isSimple</code> the compact form simple by another route, each with '
        '<code>product_not_simple</code> as control. <code>E8GeckScalarCentroid</code>: every adjoint-module '
        'endomorphism is a real scalar.</p>\n'
        '<p class="entry-scope">A <a href="#compact-simple-lie-group">compact simple Lie group</a> is simple in '
        'a different, group-level sense.</p>\n'
        + details("simple-lie-algebra",
                  'An ideal is a part of the algebra that bracketing with anything cannot leave, the Lie analogue '
                  'of a normal subgroup. A simple Lie algebra has no such part, so it cannot be split into '
                  'independent symmetry factors; a semisimple one is a sum of such indivisible factors with no '
                  'abelian, U(1)-like piece. The picture fits compact gauge algebras and says nothing about global '
                  'group topology. Fidelity: 78/100.') + '\n'
        '<p><strong>Example.</strong> Traceless matrices form an ideal of $\\mathfrak{gl}_n$ '
        '(<code>slIdeal</code>); <code>isSemisimple_sl</code> proves $\\mathfrak{sl}_n$ semisimple in '
        'characteristic zero, while the identity lies in the Killing radical of $\\mathfrak{gl}_n$ '
        '(<code>not_isKilling_matrix</code>). Simplicity of $\\mathfrak{sl}_n$ is not proved there.</p>\n'
        f'<p class="entry-references">Source review: {code(*src)}; {link(ML_SEMISIMPLE, "Mathlib Lie/Semisimple/Defs.lean")}; '
        f'{link(WIKI_SIMPLE, "Simple Lie algebra")}, {link(WIKI_SEMISIMPLE, "Semisimple Lie algebra")}, '
        f'{link(WIKI_LIE, "Lie algebra")}.</p>'
        '<p>Related: <a href="#lie-group-algebra">Lie algebra</a> · <a href="#killing-form">Killing form</a> · '
        '<a href="#e8-root-system">E8 root system</a>.</p>\n'),
    source_references=src,
    sources_evidence=[
        local(KILLING, ["isKilling", "killingForm_nondegenerate", "isSemisimple"],
              "IsKilling, nondegenerate Killing form and IsSemisimple for the split real E8 matrix algebra, from a "
              "positive Gram matrix, adjoint stability and zero center. The header's sentence that 'all original "
              "E8 interfaces and axioms remain unchanged' is stale and is not repeated."),
        local(SIMPLICITY, ["actual_root_irreducible", "isSimple", "ideal_dichotomy", "product_not_simple"],
              "Irreducibility transported to the algebra's root system, then Mathlib's Killing criterion gives "
              "LieAlgebra.IsSimple over R; every ideal is bottom or top; Algebra x Algebra is not simple."),
        local(COMPACTSIMPLICITY, ["ideal_dichotomy", "isSimple", "product_not_simple"],
              "Every ideal of the compact real form is zero or everything (by the scalar centroid of the split "
              "complexification); IsSimple; the product of two compact copies is not simple."),
        local(CENTROID, ["exists_scalar", "unique_scalar"],
              "Every adjoint-module endomorphism of the split algebra is a unique real scalar; header says this "
              "is stronger than simplicity over R."),
        local(SLKILLING, ["not_isKilling_matrix", "slIdeal", "isSemisimple_sl"],
              "gl(n) is not Killing for nonempty n (identity Killing-orthogonal to everything); traceless "
              "matrices form a LieIdeal of gl(n); sl(n) semisimple over every field of characteristic zero; "
              "header lists simplicity of sl n K as not proved here."),
        web(ML_SEMISIMPLE, "module docstring; class LieAlgebra.IsSimple; class LieAlgebra.HasTrivialRadical; "
            "class LieAlgebra.IsSemisimple",
            "IsSimple = every ideal bottom or top, and non-abelian; IsSemisimple = non-abelian independent atomic "
            "ideals with supremum top; trivial radical equivalent in characteristic zero."),
        web(WIKI_SIMPLE, "lead; definition; classification",
            "Simple = non-abelian with no nonzero proper ideals; four classical families and five exceptional "
            "algebras G2, F4, E6, E7, E8; semisimple = direct sum of simples in characteristic 0."),
        web(WIKI_SEMISIMPLE, "definition; equivalent conditions; examples",
            "Semisimple equivalences in characteristic 0: nondegenerate Killing form, no nonzero abelian or "
            "solvable ideals, zero radical; sl(n) semisimple, gl(n) reductive."),
        web(WIKI_LIE, "subalgebras, ideals and homomorphisms; simple and semisimple",
            "Ideal: [g, I] contained in I; ideals are exactly kernels of homomorphisms; simple excludes the "
            "one-dimensional algebra; semisimple = only solvable ideal is 0."),
    ],
    findings=("New entry. Mathlib's IsSemisimple is the direct-sum form and HasTrivialRadical the radical form; "
              "the definition sentence gives the radical form with both characteristic-zero equivalences, and the "
              "scope sentence names the Mathlib form, so neither is presented as the other. The E8 scope covers the "
              "split and the compact real algebras separately; group-level simplicity (E8GeckCompactGroupSimplicity, "
              "CompactSimpleLieGroup) is routed to compact-simple-lie-group and not described here. No "
              "classification of simple Lie algebras is formalized; the classification sentence is textbook "
              "context only. Normal subgroups and abstract simple groups belong to a sibling wave-2 package "
              "(normal-subgroup-simple-group) and are not linked, because that id does not exist at the base."),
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
        assert local_paths == spec["source_references"], (id, local_paths)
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
