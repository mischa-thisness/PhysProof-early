#!/usr/bin/env python3
"""Author three new glossary entry fragments (quaternions, octonions, g2) and their
version-2 review receipts.

Run from the worktree root:
  python3 META/glossary-new-concepts-2026-11-16/division-algebras/author-entries.py

Follows META/glossary-new-concepts-2026-11-15/author-entries.py. Every local source is
read from Git at BASE (not the working tree), its SHA-256 is recorded, and every cited
declaration is located by line in that exact content; a missing declaration aborts the
run. External URLs are recorded with the date they were fetched in this review
(2026-11-18). Outputs:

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
WORKTREE = HERE.parents[2]
OUT_REL = "META/glossary-new-concepts-2026-11-16/division-algebras"
BASE = "d1e7780fc2626629b561abfc788240c4de5af4c3"
DATE = "2026-11-18"
MATHLIB = "9d581dfff2e41de989072ea63abf3daf69311520"
RAW = f"https://raw.githubusercontent.com/leanprover-community/mathlib4/{MATHLIB}/"

SCOPE = ("Direct inspection of the cited local definitions, theorem statements, guard lines and module headers at "
         "the recorded revision, plus the external pages fetched on 2026-11-18 for the general definition, plus "
         "(repair round, 2026-11-18) a #print axioms listing of every cited repository declaration, elaborated "
         "against the main checkout's compiled modules at the same revision (axiom-check.json). The review "
         "checks the glossary wording against those sources; it does not rebuild the cited modules, replay "
         "their proofs independently or confirm imported dependencies.")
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


def locate(path: str, name: str) -> int:
    """1-based line of a declaration in the BASE file. `field:<name>` is a structure field and
    `text:<line start>` an anonymous declaration (for example an unnamed instance), found by its literal text."""
    text = base_bytes(path).decode()
    if name.startswith("field:"):
        pattern = r"^[ \t]+" + re.escape(name[6:]) + r"[ \t]*:"
    elif name.startswith("text:"):
        pattern = r"^" + re.escape(name[5:])
    else:
        pattern = DECL.format(name=re.escape(name))
    m = re.search(pattern, text, re.M)
    if not m:
        sys.exit(f"declaration not found at {BASE[:9]}: {path} :: {name}")
    return text.count("\n", 0, m.start()) + 1


def label(name: str) -> str:
    """How a cited name appears in lines_or_sections and in the guard note."""
    if name.startswith("field:"):
        return "field " + name[6:]
    return name.removeprefix("text:")


GUARD_LINE = re.compile(r"^[ \t]*assert_(pure_kernel|no_sorry|not_axiom)[ \t]+(\S+)", re.M)


def guard_kinds(path: str, name: str) -> set[str]:
    """Guard commands in the BASE file whose target is `name` (possibly namespace-qualified)."""
    kinds = set()
    for kind, target in GUARD_LINE.findall(base_bytes(path).decode()):
        target = target.removeprefix("_root_.")
        if target == name or target.endswith("." + name):
            kinds.add(kind)
    return kinds


def tree_guard_targets() -> list[str]:
    """Every guard target in PhysProof/*.lean at BASE (for the optional tree-wide clause)."""
    out = subprocess.run(["git", "-C", str(WORKTREE), "grep", "-h", "-E", r"^[[:space:]]*assert_(pure_kernel|no_sorry|not_axiom)[[:space:]]",
                          BASE, "--", "PhysProof/*.lean"], capture_output=True, text=True).stdout
    return [line.split()[1].removeprefix("_root_.") for line in out.split("\n") if len(line.split()) >= 2]


def guard_note(path: str, names: list[str], tree_none: list[str] | None = None) -> str:
    """Generated statement of which cited declarations a guard in the file names. Structure fields are not
    declarations and are left out; an anonymous declaration cannot be named by a guard. `tree_none` adds a
    tree-wide clause, allowed only if no guard target anywhere in PhysProof/ ends in that name (in any
    namespace, so the clause errs toward refusing)."""
    pure, no_sorry_only, none, not_axiom = [], [], [], []
    for n in names:
        if n.startswith("field:"):
            continue
        kinds = set() if n.startswith("text:") else guard_kinds(path, n)
        (pure if "pure_kernel" in kinds else no_sorry_only if "no_sorry" in kinds else none).append(label(n))
        if "not_axiom" in kinds:
            not_axiom.append(label(n))
    parts = [f"assert_pure_kernel {', '.join(pure)}" if pure else "",
             f"assert_no_sorry only {', '.join(no_sorry_only)}" if no_sorry_only else "",
             f"no guard {', '.join(none)}" if none else "",
             f"also assert_not_axiom {', '.join(not_axiom)}" if not_axiom else ""]
    if tree_none:
        targets = tree_guard_targets()
        for n in tree_none:
            if n not in none or any(t == n or t.endswith("." + n) for t in targets):
                sys.exit(f"tree-wide 'no guard' clause refused for {n}")
        parts.append(f"no guard in PhysProof/ names {', '.join(tree_none)}")
    return "[guards in this file: " + "; ".join(p for p in parts if p) + "]"


def local(path: str, names: list[str], supports: str, header: bool = True,
          tree_none: list[str] | None = None) -> dict:
    data = base_bytes(path)
    parts = []
    if header:
        parts.append("module header")
    parts += [f"{label(n)} (line {locate(path, n)})" for n in names]
    return {"path_or_url": path,
            "sha256_if_local": hashlib.sha256(data).hexdigest(),
            "revision_or_access_date": f"Git revision {BASE}",
            "lines_or_sections": "; ".join(parts),
            "supports": supports + " " + guard_note(path, names, tree_none)}


def web(url: str, sections: str, supports: str) -> dict:
    return {"path_or_url": url, "revision_or_access_date": f"Accessed {DATE} (fetched in this review)",
            "lines_or_sections": sections, "supports": supports}


def code(*paths: str) -> str:
    """Leaf file names for the visible reference line (full paths stay in source_references)."""
    return ", ".join(f"<code>{p.rsplit('/', 1)[-1]}</code>" for p in paths)


def link(url: str, label: str) -> str:
    return f'<a href="{url}" target="_blank" rel="noopener">{label}</a>'


def details(id: str, text: str) -> str:
    return (f'<!--P:{id}--><details><summary>Intuition and limits</summary><div class="plain">'
            f'<p class="plain-text">{text}</p></div></details><!--/P-->')


# --------------------------------------------------------------------------- entries

LG = "PhysProof/Algebra/LieGroup/"
WIKI_QUAT = "https://en.wikipedia.org/wiki/Quaternion"
WIKI_OCT = "https://en.wikipedia.org/wiki/Octonion"
WIKI_CD = "https://en.wikipedia.org/wiki/Cayley%E2%80%93Dickson_construction"
WIKI_CD_RAW = "https://en.wikipedia.org/w/index.php?title=Cayley%E2%80%93Dickson_construction&action=raw"
WIKI_G2 = "https://en.wikipedia.org/wiki/G2_(mathematics)"
BAEZ_CD = "https://math.ucr.edu/home/baez/octonions/node5.html"
BAEZ_G2 = "https://math.ucr.edu/home/baez/octonions/node14.html"
ML_QUAT = RAW + "Mathlib/Algebra/Quaternion.lean"

ENTRIES = []

# 1 ------------------------------------------------------------------ quaternions
src = [LG + "SU2Sphere.lean", LG + "SpecialUnitaryQuaternionAction.lean",
       LG + "SpecialUnitaryQuaternionSurjective.lean", LG + "OctonionQuaternionStabilizer.lean",
       "PhysProof/Geometry/FiberBundle/QuaternionSphere.lean"]
ENTRIES.append(dict(
    id="quaternions",
    title="Quaternions (ℍ) and unit quaternions",
    category={"id": "sec-math", "title": "Mathematical foundations"},
    aliases=["ℍ", "Hamilton quaternions", "quaternion number system"],
    match_terms=["quaternion", "quaternions", "unit quaternion", "unit quaternions"],
    code_terms=["UnitQuaternion"],
    html=(
        r'<p class="entry-definition">The <strong>quaternions</strong> $\mathbb H$ are the numbers '
        r'$q=a+bi+cj+dk$ with real $a,b,c,d$ and Hamilton’s rules $i^2=j^2=k^2=ijk=-1$, so $ij=k=-ji$. They '
        r'form a four-dimensional real associative division algebra that is not commutative. The conjugate is '
        r'$\bar q=a-bi-cj-dk$, and $|q|^2=q\bar q=a^2+b^2+c^2+d^2$ is multiplicative. The unit quaternions form '
        r'the sphere $S^3$ as a group isomorphic to $SU(2)$, which double-covers the rotation group $SO(3)$. By '
        r'Frobenius’s theorem $\mathbb R$, $\mathbb C$ and $\mathbb H$ are the only finite-dimensional '
        r'associative real division algebras.</p>' '\n'
        '<p class="entry-scope">Mathlib’s <code>Quaternion ℝ</code> (ℍ) has a squared norm and a division-ring '
        'instance. <code>QuaternionSphere</code> makes its unit sphere a nonabelian analytic Lie group, a concrete '
        'fibre for the fibre-bundle modules. The octonion modules also build on ℍ: the octonion automorphisms '
        'fixing ℍ pointwise are exactly '
        r'$(a,b)\mapsto(a,qb)$ for unit $q$ (<code>quaternionFixerHomeomorph</code>). <code>SU2Sphere</code> '
        r'implements Hamilton’s product on $\mathbb R^4$ separately (<code>quatMul</code>) and proves that SU(2) '
        r'is isomorphic to $S^3$ as a group (<code>mulEquivSphere</code>) and as a space '
        '(<code>homeomorphSphere</code>).</p>\n'
        r'<p class="entry-scope">Under $x\mapsto a\,x\,\bar b$, SU(2)×SU(2) maps onto SO(4) '
        '(<code>quaternionAction_surjective</code>) with kernel exactly the two diagonal signs '
        '(<code>quaternionAction_eq_one_iff</code>). No in-tree theorem links <code>quatMul</code> to Mathlib’s ℍ, '
        'and Frobenius’s theorem is not formalized in PhysProof.</p>\n'
        + details("quaternions",
                  'Unit complex numbers turn the plane; unit quaternions turn three-dimensional space, but each '
                  'rotation is represented twice, by q and −q, and the order of two turns matters, as with a book '
                  'turned about two different axes. The picture omits the four-dimensional action of a pair of '
                  'unit quaternions. Fidelity: 78/100.') + '\n'
        r'<p><strong>Example.</strong> $q=\tfrac12(1+i+j+k)$ has $|q|=1$ and $q^3=-1$.</p>' '\n'
        f'<p class="entry-references">Source review: {code(*src)}; {link(ML_QUAT, "Mathlib Quaternion.lean")}; '
        f'{link(WIKI_QUAT, "Quaternion")}.</p>'
        '<p>Related: <a href="#complex-numbers">complex numbers</a> · <a href="#su-n">special unitary group</a> '
        '· <a href="#spin-group-spinor">spin group</a>.</p>\n'),
    source_references=src,
    sources_evidence=[
        local(src[0], ["S3", "quatMul", "quatMul_assoc", "norm_quatMul", "homeomorphSphere", "mulEquivSphere"],
              "Hamilton product on ℝ⁴ (associative, norm-multiplicative) and the in-house SU(2) as a group "
              "isomorphic and homeomorphic to the unit sphere S³ under that product. S3 is a type abbreviation "
              "for the sphere; the repair-round #print axioms (axiom-check.json) lists only propext, "
              "Classical.choice and Quot.sound for all six cited names."),
        local(src[1], ["quaternionEquiv", "sphereAction", "quaternionAction", "quaternionAction_eq_one_iff"],
              "Mathlib's SU(2) is group-isomorphic to S³ (quaternionEquiv); (a,b)·x = a x conj(b) defines a "
              "homomorphism into SpecialOrthogonalGroup 4 whose kernel is exactly (1,1) and (−1,−1). The file "
              "checks sphereAction through its lemmas (sphereAction_mul, sphereAction_norm and others), not by "
              "name; the repair-round #print axioms lists only the three standard axioms for all four names."),
        local(src[2], ["quaternionAction_surjective", "quotientEquiv"],
              "The SU(2)×SU(2) action is onto SO(4); the quotient by its kernel is SO(4)."),
        local(src[3], ["UnitQuaternion", "unitQuaternionEquiv", "quaternionSubalgebraFixer",
                       "quaternionFixerHomeomorph", "unitQuaternion_set_eq_sphere"],
              "UnitQuaternion is the norm-one subtype of Mathlib's Quaternion ℝ; the octonion automorphisms fixing "
              "the quaternion subalgebra pointwise are exactly (a,b) ↦ (a, q b) for unit q, homeomorphically; "
              "unit quaternions are the metric unit sphere. The repair-round #print axioms lists only the three "
              "standard axioms for all five names."),
        local(src[4], ["QuaternionSphere", "unitaryEquiv", "text:instance : LieGroup (𝓡 3) ω QuaternionSphere",
                       "noncommutative"],
              "QuaternionSphere is the metric unit sphere of Mathlib's Quaternion ℝ (header: 'a concrete manifold "
              "for unitary quaternion fibres'); unitaryEquiv identifies it with unitary ℍ as groups; an unnamed "
              "instance gives LieGroup (𝓡 3) ω QuaternionSphere, an analytic Lie group modelled on ℝ³; "
              "noncommutative is the i, j witness. The repair-round axiom check restates the unnamed instance by "
              "inferInstance as a theorem and lists only propext, Classical.choice and Quot.sound for it and for "
              "the three named declarations."),
        web(ML_QUAT, "module docstring; structure QuaternionAlgebra; abbrev Quaternion; Quaternion.normSq; "
                     "Quaternion.instDivisionRing (lines 26-36, 65, 684, 1008, 1170 in the .lake checkout of the "
                     "lake-manifest revision, read without git)",
            "ℍ[R] is QuaternionAlgebra R (−1) 0 (−1); normSq is (a * star a).re; DivisionRing ℍ[R] over a "
            "linearly ordered field."),
        web(WIKI_QUAT, "lead; conjugation, norm; unit quaternions; Frobenius",
            "a+bi+cj+dk, i²=j²=k²=ijk=−1; four-dimensional associative normed division algebra, noncommutative; "
            "multiplicative norm; unit quaternions form S³, isomorphic to SU(2), double cover of SO(3); Frobenius "
            "(1877): ℝ, ℂ, ℍ are the only associative real division algebras."),
    ],
    findings=("New entry. Two separate quaternion encodings exist in-tree: Mathlib's Quaternion ℝ (used by the "
              "octonion modules, UnitQuaternion, unitQuaternion_exists_conjugator_of_re_eq) and SU2Sphere's quatMul "
              "on EuclideanSpace ℝ (Fin 4) (used by the SU(2) modules). A search at the base revision found no "
              "file that uses both quatMul and Mathlib's Quaternion, so the entry says no in-tree theorem links them. "
              "The SU(2) ≅ S³ isomorphism is stated as proved (mulEquivSphere for the in-house SpecialUnitaryGroup 2, "
              "quaternionEquiv for Mathlib's Matrix.specialUnitaryGroup); the double cover of SO(3) is stated in the "
              "definition paragraph as the textbook fact only. No Frobenius or Hurwitz classification was found in "
              "PhysProof/ or by name in the pinned Mathlib. The pauliI and pauliJ names in SU2Sphere denote the unit "
              "quaternions i and j inside SU(2), not the Hermitian Pauli matrices; the entry does not use those names. "
              "Example checked exactly in validate-fragments.py: q=(1+i+j+k)/2 has normSq 1 and q³=−1. "
              "Repair round (2026-11-18): an independent review found that the first version of this receipt said "
              "all six SU2Sphere names carry assert_pure_kernel guards, which is false for the S3 abbreviation, "
              "and that the page did not mention PhysProof/Geometry/FiberBundle/QuaternionSphere.lean, where the "
              "match term 'quaternion' also fires. Guard statements are now generated from the guard lines of each "
              "file and checked by validate-fragments.py, every cited declaration was listed by #print axioms, and "
              "the page names QuaternionSphere's analytic Lie group structure with that file bound as a source. The "
              "other seven Geometry/FiberBundle/Quaternion*.lean modules (smooth frames, the right action, atlas "
              "lifts) are not described or bound by this entry."),
))

# 2 ------------------------------------------------------------------ octonions
src = [LG + "OctonionAutomorphism.lean"]
ENTRIES.append(dict(
    id="octonions",
    title="Octonions (𝕆) and the Cayley–Dickson construction",
    category={"id": "sec-math", "title": "Mathematical foundations"},
    aliases=["𝕆", "Cayley numbers", "Cayley–Dickson doubling"],
    match_terms=["octonion", "octonions", "Cayley–Dickson construction", "Cayley–Dickson product"],
    code_terms=["Octonion.Space", "Octonion.mul"],
    html=(
        r'<p class="entry-definition">The <strong>octonions</strong> $\mathbb O$ form an eight-dimensional real '
        r'algebra with unit, conjugation $x\mapsto\bar x$ and a positive norm $|x|^2=x\bar x$ that is '
        r'multiplicative, $|xy|=|x||y|$, so every nonzero octonion is invertible and there are no zero divisors. '
        r'The product is neither commutative nor associative, but it is alternative: $x(xy)=(xx)y$ and '
        r'$(xy)y=x(yy)$. The <strong>Cayley–Dickson construction</strong> doubles an algebra with conjugation: '
        r'pairs of quaternions with $(a,b)(c,d)=(ac-d^*b,\,da+bc^*)$ give the octonions. By Hurwitz’s theorem '
        r'$\mathbb R,\mathbb C,\mathbb H,\mathbb O$ are the only normed division algebras over $\mathbb R$.</p>' '\n'
        r'<p class="entry-scope"><code>OctonionAutomorphism</code> takes <code>Space</code> $=\mathbb H\times'
        r'\mathbb H$ with exactly that product as <code>mul</code>; Baez writes $(ac-db^*,\,a^*d+cb)$, and '
        r'$(a,b)\mapsto(a,b^*)$ carries one product to the other. <code>mul</code> is a plain function, neither '
        'the componentwise product of pairs nor a Mathlib algebra instance. Proved: dimension 8 '
        '(<code>finrank_space</code>), multiplicative norm (<code>normSq_mul</code>), no zero divisors '
        '(<code>mul_eq_zero_iff</code>), two-sided inverses (<code>inverse_formula</code>), both alternative laws '
        'and an explicit failure of associativity (<code>not_associative</code>). Hurwitz’s theorem is not '
        'formalized.</p>\n'
        + details("octonions",
                  'Each doubling step buys twice the dimensions and gives up a rule: the quaternions give up '
                  'commutativity, the octonions give up associativity but keep a multiplicative length, so '
                  'division still works. The next doubling, the sedenions, loses division as well. The picture '
                  'says what is lost, not why the norm survives. Fidelity: 80/100.') + '\n'
        r'<p><strong>Example.</strong> With $\ell=(0,1)$: $(ij)\ell=(0,k)$ but $i(j\ell)=(0,-k)$.</p>' '\n'
        f'<p class="entry-references">Source review: {code(*src)}; {link(BAEZ_CD, "Baez, The Octonions §2.2")}; '
        f'{link(WIKI_CD, "Cayley–Dickson construction")}; {link(WIKI_OCT, "Octonion")}.</p>'
        '<p>Related: <a href="#complex-numbers">complex numbers</a> · <a href="#normed-space">normed space</a>.'
        '</p>\n'),
    source_references=src,
    sources_evidence=[
        local(src[0], ["Space", "mul", "one", "normSq", "finrank_space", "conj", "mul_conj", "normSq_mul",
                       "mul_eq_zero_iff", "inverse_formula", "not_associative", "left_alternative",
                       "right_alternative"],
              "Space := Quaternion ℝ × Quaternion ℝ; mul x y = (x.1*y.1 − star y.2 * x.2, y.2*x.1 + x.2*star y.1), "
              "named mul because the product type already has componentwise multiplication (header); finrank 8; "
              "x·conj x = normSq x • one; multiplicative normSq; no zero divisors; explicit inverse; "
              "nonassociativity witness on (i,0),(j,0),(0,1); left and right alternative laws. The repair-round "
              "#print axioms (axiom-check.json) lists only propext, Classical.choice and Quot.sound for all "
              "thirteen cited names.",
              tree_none=["finrank_space", "mul_eq_zero_iff", "mul_conj", "conj"]),
        web(BAEZ_CD, "section 2.2 The Cayley-Dickson Construction",
            "Quaternion-case product (a,b)(c,d) = (ac − db*, a*d + cb), conjugation (a,b)* = (a*, −b); an octonion "
            "is a pair of quaternions; ℝ, ℂ, ℍ, 𝕆 are normed division algebras; 𝕆 is neither commutative nor "
            "associative."),
        web(WIKI_CD, "lead; synopsis; quaternions section",
            "Doubling sequence with twice the dimension at each step, losing order, commutativity, associativity "
            "and then alternativity; zero divisors first appear at the sedenions; slight variations of the "
            "formula give the same structures."),
        web(WIKI_CD_RAW, "raw wikitext, Synopsis and Quaternions sections",
            "Verbatim formula (a,b)(c,d) = (ac − d^*b, da + bc^*) and (a,b)^* = (a^*, −b), which is character for "
            "character PhysProof's mul."),
        web(WIKI_OCT, "lead; properties; automorphisms",
            "Eight-dimensional normed division algebra over ℝ, noncommutative, nonassociative, alternative; pairs of "
            "quaternions via Cayley–Dickson; Hurwitz: ℝ, ℂ, ℍ, 𝕆 are the only normed division algebras."),
    ],
    findings=("New entry. Convention cross-check: PhysProof's mul is verbatim the formula in the fetched raw "
              "wikitext of the Cayley–Dickson construction article; Baez's §2.2 formula differs, and the real-linear "
              "bijection (a,b) ↦ (a, b*) maps PhysProof's product to Baez's: φ(xy) = (ac − d*b, a*d* + cb*) = "
              "φ(x)·_Baez φ(y), using conj(pq) = conj q conj p. This agrees with the module header ('the second "
              "quaternion is conjugated relative to Baez's displayed convention'). validate-fragments.py re-checks "
              "the identity in exact rational arithmetic, with a negative control (the identity map in place of φ "
              "fails). The intertwining is the reviewer's hand check, not an in-tree theorem, and the page does not "
              "call it one. No Hurwitz theorem and no Moufang identities are formalized in PhysProof/ at the base "
              "revision; the pinned Mathlib has no octonion type (it mentions octonions only in comments). Imaginary "
              "octonions are not given their own scope sentence here; OctonionImaginaryAction is cited by the g2 "
              "entry. Repair round (2026-11-18): an independent review found that the first version of this "
              "receipt said all cited OctonionAutomorphism declarations are guarded, which is false for "
              "finrank_space, mul_eq_zero_iff, mul_conj and conj (and for the definitions Space, mul, one, normSq). "
              "The guard statement is now generated from the file's guard lines and checked by "
              "validate-fragments.py; the page's claims about those theorems rest on the repair-round #print axioms "
              "listing instead."),
))

# 3 ------------------------------------------------------------------ g2
src = [LG + "SOConnectivity.lean", LG + "CompactSimple.lean", LG + "OctonionAutomorphism.lean",
       LG + "OctonionAutomorphismNorm.lean", LG + "OctonionAutomorphismConnected.lean",
       LG + "OctonionAutomorphismNSS.lean", LG + "OctonionAutomorphismSimple.lean",
       LG + "OctonionAutomorphismGeneration.lean", LG + "OctonionImaginaryAction.lean"]
ENTRIES.append(dict(
    id="g2",
    title="Exceptional group G2 (automorphisms of the octonions)",
    category={"id": "sec-math", "title": "Mathematical foundations"},
    aliases=["G2", "G₂", "Aut(𝕆)", "automorphism group of the octonions"],
    match_terms=["exceptional group G2", "exceptional group G₂", "exceptional Lie group G2",
                 "exceptional Lie group G₂", "compact G2", "compact G₂", "octonion automorphism group",
                 "octonion automorphism groups"],
    code_terms=["Octonion.Aut"],
    html=(
        r'<p class="entry-definition"><strong>G2</strong> names the smallest of the five exceptional simple Lie '
        r'groups. Its compact real form is $\mathrm{Aut}(\mathbb O)$, the invertible real-linear maps of the '
        r'octonions with $g(xy)=g(x)g(y)$ (Cartan, 1914): a compact, simply connected Lie group of dimension 14 '
        r'and rank 2 with trivial center. Automorphisms fix 1 and preserve the seven imaginary octonions, so '
        r'$G_2\subset SO(7)$. The name also covers the complex and split forms and the Lie algebra '
        r'$\mathfrak g_2$.</p>' '\n'
        '<p class="entry-scope"><code>SOConnectivity</code> defines <code>G₂</code> as <code>Octonion.Aut</code>, '
        r'the invertible continuous linear maps of $\mathbb H\times\mathbb H$ preserving the Cayley–Dickson '
        'product. A theorem, <code>instCompactSimpleLieGroupG₂</code>, fills every '
        'field of PhysProof’s topological <a href="#compact-simple-lie-group">compact simple Lie group</a> '
        'interface: a topological group, compact, path connected, Hausdorff, nonabelian, no small subgroups, and '
        'no proper nontrivial '
        'connected normal subgroup even without closedness (<code>normal_connected_eq_bot_or_top</code>). The '
        'center is trivial '
        '(<code>center_aut_eq_bot</code>); each automorphism acts on the imaginary octonions by a 7×7 orthogonal '
        'matrix of determinant one (<code>imaginaryMatrix_det_eq_one</code>).</p>\n'
        '<p class="entry-scope">Not proved for this group: dimension 14, rank 2, a smooth structure (no small '
        'subgroups stands in; Gleason–Yamabe is not formalized), a Lie algebra of type '
        r'$G_2$, simple connectivity, or an embedding into SO(7). In <code>CompactSimple</code>, 14 and 2 are '
        'entries of a label table for the abstract Dynkin type, and <code>lieDim</code> is chosen through the '
        'axiom <code>compact_simple_classification</code>, whose content does not depend on the group. The name '
        'rests on the classical identification.</p>\n'
        + details("g2",
                  'G2 collects every rigid turning of the eight octonion directions that leaves the multiplication '
                  'table intact. Fixing 1 leaves seven imaginary directions, and the table is so rigid that only a '
                  '14-dimensional family survives of the 21-dimensional rotations of those seven. The kernel proves '
                  'that the family is compact and connected, has trivial center and has no proper nontrivial '
                  'connected normal subgroup; it does not count the 14. '
                  'Fidelity: 74/100.') + '\n'
        f'<p class="entry-references">Source review: {code(src[0], src[1])} and seven '
        f'<code>Octonion*.lean</code> modules; {link(BAEZ_G2, "Baez, The Octonions §4.1")}; '
        f'{link(WIKI_G2, "G2 (mathematics)")}.</p>\n'),
    source_references=src,
    sources_evidence=[
        local(src[0], ["G₂", "instTopologicalSpaceG₂", "instGroupG₂", "instCompactSimpleLieGroupG₂",
                       "G₂_nontrivial"],
              "def G₂ : Type := Octonion.Aut with the inherited topology and group; instCompactSimpleLieGroupG₂ is a "
              "theorem whose seven fields are the octonion proofs (topGroup is instIsTopologicalGroupAut; simple "
              "is normal_connected_eq_bot_or_top); the former axiom was retired in d05d265a7.", header=False),
        local(src[1], ["CompactSimpleLieGroup", "field:simple", "field:noSmallSubgroups", "DynkinType",
                       "DynkinType.rank", "DynkinType.dim", "HasDynkinType", "compact_simple_classification",
                       "lieDim"],
              "The interface has seven fields (topGroup, compact, connected, t2, non_abelian, simple for closed "
              "connected normal subgroups, noSmallSubgroups); NSS replaces a smooth structure and is said to be "
              "equivalent to being a Lie group by Gleason–Yamabe, which the file cites rather than proves. "
              "DynkinType.rank .G₂ = 2 and DynkinType.dim .G₂ = 14 are a table of textbook values for the abstract "
              "type; HasDynkinType G τ never mentions G; compact_simple_classification is a declared axiom "
              "(docstring: degenerate statement, s919); lieDim G is Classical.choose of that axiom, so lieDim G₂ is "
              "not shown to equal 14.",
              header=False),
        local(src[2], ["automorphismSubgroup", "Aut", "ofLinearEquiv", "gradingAut_ne_one", "not_commutative",
                       "instT2SpaceAut"],
              "Aut is the subgroup of continuous linear units of Space preserving mul, with the subspace topology; "
              "every real-linear multiplicative bijection belongs to it; nonidentity grading automorphism; "
              "nonabelian; Hausdorff."),
        local(src[3], ["equiv_normSq", "isCompact_automorphismSubgroup", "instCompactSpaceAut"],
              "Automorphisms preserve real part and norm; the group is closed and bounded among operator units, "
              "hence compact; no compactness axiom used."),
        local(src[4], ["joined_one_aut", "instPathConnectedSpaceAut", "aut_connected"],
              "Every automorphism is joined to the identity by explicit quaternion families; no orbit-surjectivity "
              "or compact-simple assumption."),
        local(src[5], ["noSmallSubgroups_of_faithful_hom", "noSmallSubgroups"],
              "No small subgroups via the faithful continuous action in a real Banach algebra."),
        local(src[6], ["normal_connected_eq_top_of_ne_bot", "normal_connected_eq_bot_or_top"],
              "Every connected normal subgroup is trivial or everything, with no closedness hypothesis."),
        local(src[7], ["exists_sixFactor_decomposition", "center_aut_eq_bot"],
              "Six-factor quaternion decomposition of every automorphism; trivial center."),
        local(src[8], ["ImaginaryCoordinates", "imaginaryAction", "imaginaryAction_mul",
                       "imaginaryMatrix_mul_transpose", "imaginaryMatrix_det_eq_one"],
              "Each automorphism acts isometrically on the seven imaginary coordinates; the matrix is orthogonal "
              "with determinant one (by connectedness). No injectivity of g ↦ imaginaryMatrix g and no subgroup "
              "of SO(7) is stated."),
        web(BAEZ_G2, "section 4.1 G2",
            "Cartan (1914): G2 is the automorphism group of the octonions; dimension 14 computed two ways; G2 sits "
            "inside SO(7) because automorphisms fix 1 and preserve Im 𝕆; Der(𝕆) is the compact real form of g2."),
        web(WIKI_G2, "lead; real forms; history",
            "Three simple Lie groups (complex, compact real, split real) and their Lie algebras; smallest of the five "
            "exceptional; rank 2, dimension 14; compact form is the automorphism group of the octonions; compact "
            "form has no center and is simply connected; Cartan 1914."),
    ],
    findings=("New entry. Premise check: at the base revision SOConnectivity.lean line 3579 proves "
              "instCompactSimpleLieGroupG₂ as a theorem (assert_pure_kernel and assert_not_axiom guards at lines "
              "3748-3749), after commit d05d265a7 retired the G₂ axioms. G2CompactSimpleConstruction.lean was read "
              "but is not cited: its header (lines 7-10) and the docstring of G₂_center_finite_constructed still "
              "describe instCompactSimpleLieGroupG₂ as an axiom and say SOConnectivity 'remains unchanged', which is "
              "stale; its witness G₂_compactSimple_constructed now duplicates the SOConnectivity theorem. "
              "OctonionAutomorphismNSS.lean's header line 12 also still mentions 'the remaining G₂ property axiom' "
              "(stale, recorded by the 2026-11-15 shard review); the entry cites only its theorem. Sideways check of "
              "'dimension 14 is not proved': CompactSimple.lean does contain DynkinType.dim .G₂ = 14 and "
              "DynkinType.rank .G₂ = 2, but as a label table for the abstract Dynkin type, and lieDim G (defined for "
              "every CompactSimpleLieGroup, hence for G₂) is Classical.choose of the axiom "
              "compact_simple_classification, whose HasDynkinType body never mentions G; the page says so rather "
              "than claiming that 14 never appears. Absence claims (no dimension-14, rank, Lie-algebra-type, "
              "smooth-structure, simple-connectivity or SO(7)-embedding theorem for G₂ or Octonion.Aut; no "
              "Gleason–Yamabe declaration) are checked by comment-stripped searches over PhysProof/ at the base "
              "revision in validate-fragments.py, with planted-declaration controls showing each search can fail. "
              "Bare 'G2' and 'G₂' "
              "are short-match-term errors and 'g2' also names the photon second-order "
              "coherence in PhotonCountingBackground.lean, so only qualified phrases are match terms; 'G2' and 'G₂' "
              "remain search aliases. 'octonion automorphism group' is a match term because in PhysProof that group "
              "is G₂ by definition. Repair round (2026-11-18): an independent review found that the first version's "
              "intuition paragraph called the group 'topologically simple' and that the scope paragraph's field "
              "list left out the topGroup field. Topological simplicity in the usual sense (no proper nontrivial "
              "closed normal subgroup) is not stated by any in-tree theorem: the interface's simple field and "
              "normal_connected_eq_bot_or_top concern connected normal subgroups, and center_aut_eq_bot gives a "
              "trivial center. The intuition now says exactly those two things, and the field list names all seven "
              "fields. The repair-round #print axioms (axiom-check.json) lists only propext, Classical.choice and "
              "Quot.sound for every cited declaration except compact_simple_classification itself and lieDim, which "
              "list PhysProof.compact_simple_classification as the page says."),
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
