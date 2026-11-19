#!/usr/bin/env python3
"""Author replacement glossary entries for anomaly, anomaly-cancellation, su2-irrep and
lie-group-algebra (sentences that called proved results axioms), plus the work item's optional
symmetric-exterior-power renewal (one added SU(4) exterior-square paragraph), with version-2
review receipts.

Run from the worktree root:
  python3 META/glossary-entry-revisions-2026-11-16/anomaly-clebsch-gordan/author-revisions.py

Each entry starts from its text in dashboard/src/data/glossary-entries.json at BASE. Only the
sentences listed in CHANGES are replaced; every old sentence must occur exactly once in the BASE
html, or the run aborts. Every local source is read from Git at BASE (not the working tree), its
SHA-256 recorded, and every cited declaration located by line in that exact content; a missing
declaration aborts the run. External citations are carried forward from the 2026-10-11 receipts
(not re-fetched), because they support only the unchanged general definitions. The sourcehut
permalink in symmetric-exterior-power is the only link whose target changed (revision only).

Outputs (beside this script):
  reviews/<id>.json   authored review receipt (immutable once hashed)
  entries/<id>.json   full replacement entry for dashboard/src/data/glossary-entries.json,
                      carrying the schema_version 2 binding to its receipt
  changes.json        old and new text of every replaced span, per entry

The binding fields follow scripts/check-glossary-coverage.py (review_freshness).
"""
from __future__ import annotations

import copy
import hashlib
import json
import re
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
WORKTREE = HERE.parents[2]
OUT_REL = "META/glossary-entry-revisions-2026-11-16/anomaly-clebsch-gordan"
BASE = "d1e7780fc2626629b561abfc788240c4de5af4c3"
DATE = "2026-11-16"
IDS = ["anomaly", "anomaly-cancellation", "su2-irrep", "lie-group-algebra", "symmetric-exterior-power"]

SCOPE = ("Direct inspection, at the recorded revision, of the local definitions, theorem statements, "
         "docstrings and assert_pure_kernel guards cited in the per-entry evidence, plus single-file Lean "
         "elaboration of AnomalyCancellation.lean and SU2Irreps.lean against the main build at that revision, "
         "with their #print axioms output recorded in the package receipt. Only sentences that the local "
         "sources contradict were rewritten, and the reference line names the files read. External citations "
         "support the unchanged general definition and are carried forward from the 2026-10-11 review without "
         "re-fetching. No physical validation or axiom census beyond the printed declarations is claimed.")
EDITORIAL = ("Revision of an existing entry: the scope sentences that called proved results axioms were "
             "replaced and checked against the cited local sources for overclaim (trace identity versus quantum "
             "anomaly, constructed representations versus classification, retained 'placeholder' and '_axiom' "
             "names); the definition paragraph, analogy and matching phrases are unchanged.")

# symmetric-exterior-power is the work item's optional target: a renewal of a review that the
# FockSpace.lean changes had made stale, plus one scope paragraph on the SU(4) exterior square.
SCOPE_SEP = ("Direct inspection, at the recorded revision, of the FockSpace sector and Gram-form declarations "
             "and of the SU(4) exterior-square action and kernel theorems cited in the evidence, with their "
             "module headers and assert_pure_kernel guards, plus single-file Lean elaboration of "
             "SpecialUnitaryExteriorSquareKernel.lean against the main build at that revision (its #print axioms "
             "output is recorded in the package receipt). FockSpace.lean was read, not re-elaborated. No physical "
             "validation or axiom census beyond the printed declarations is claimed.")
EDITORIAL_SEP = ("Renewal of an existing entry whose review had gone stale: the definition and example were re-read "
                 "against the changed FockSpace.lean and kept; one scope paragraph on the exterior square as an "
                 "SU(4) representation was added and checked for overclaim (no statistics reading, no Spin(6) "
                 "claim); the source permalink now names the reviewed revision; matching phrases are unchanged.")
PER_ENTRY = {"symmetric-exterior-power": (SCOPE_SEP, EDITORIAL_SEP)}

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
    parts = ["module header"] if header else []
    parts += [f"{n.removeprefix('field:')} (line {locate(path, n)})" for n in names]
    return {"path_or_url": path,
            "sha256_if_local": hashlib.sha256(data).hexdigest(),
            "revision_or_access_date": f"Git revision {BASE}",
            "lines_or_sections": "; ".join(parts),
            "supports": supports}


def carried(url: str, prior: str) -> dict:
    """Copy the prior receipt's row for an external citation, marked as carried forward."""
    record = json.loads(base_bytes(prior))
    rows = [r for r in record["evidence"]["sources"] if r["path_or_url"] == url]
    if len(rows) != 1:
        sys.exit(f"prior receipt {prior} has {len(rows)} rows for {url}")
    row = rows[0]
    out = {"path_or_url": url,
           "revision_or_access_date": f"{row['revision_or_access_date']} (prior review {prior}); carried forward, "
                                      f"not re-fetched in this review",
           "lines_or_sections": row["lines_or_sections"],
           "supports": "Unchanged general definition, as recorded by the prior review: " + row["supports"]}
    if row.get("sha256_if_local"):
        out["prior_recorded_sha256"] = row["sha256_if_local"]
    return out


GUT = "PhysProof/Physics/GUT/"
LIE = "PhysProof/Algebra/LieGroup/"
ANOMALY = GUT + "AnomalyCancellation.lean"
SMGROUP = GUT + "StandardModelGroup.lean"
SPINOR = LIE + "EuclideanSpin10Spinor.lean"
SPINOR_IRR = LIE + "EuclideanSpin10SpinorIrreducible.lean"
LIE_ACTION = LIE + "EuclideanSpin10LieAction.lean"
SU2IRREPS = LIE + "SU2Irreps.lean"
SU2REP = LIE + "SU2PolynomialRepresentation.lean"
SU2IRR = LIE + "SU2PolynomialIrreducibility.lean"
SU2UNIT = LIE + "SU2PolynomialUnitarity.lean"
SU2TENSOR = LIE + "SU2PolynomialTensorIntertwiners.lean"
SU2CG = LIE + "SU2PolynomialClebschGordan.lean"
SU2UCG = LIE + "SU2PolynomialUnitaryClebschGordan.lean"
MATRIXLIE = LIE + "MatrixLieGroup.lean"
FOCK = "PhysProof/Physics/QFT/FreeField/FockSpace.lean"
EXT_ACTION = LIE + "SpecialUnitaryExteriorSquareAction.lean"
EXT_KERNEL = LIE + "SpecialUnitaryExteriorSquareKernel.lean"
SRHT = "https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/{}/item/" + FOCK
BILAL = "https://arxiv.org/html/0802.0634"
UCD = "https://www.math.ucdavis.edu/~bxn/introduction_to_qss-lecture4-su2.pdf"
ML_LIEGROUP = ("https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/"
               "Mathlib/Geometry/Manifold/Algebra/LieGroup.lean")
ML_LEFTINV = ("https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/"
              "Mathlib/Geometry/Manifold/Algebra/LeftInvariantDerivation.lean")
PRIOR = "META/glossary-source-verification-2026-10-11/batches/math/entries/{}.json"

# Lean output of this package's elaboration (lean-check.sh against main at BASE).
AXIOMS = "[propext, Classical.choice, Quot.sound]"


def spin10_sources(extra_names: list[str], extra_support: str) -> list[dict]:
    return [
        local(ANOMALY, ["anomaly_antifundamental", "anomaly_antisymmetric", "anomaly_cancels_su5",
                        "Spin10SpinorAnomalyFreeHolds", "anomaly_cancels_spin10_spinor",
                        "Spin10SpinorAnomalyFreeHolds.placeholder"] + extra_names,
              "SU(5): recorded coefficients -1 (anti-fundamental) and N-4 (antisymmetric square) summed at N=5 by "
              "simp; the docstring discloses a construction tautology. Spin(10): Spin10SpinorAnomalyFreeHolds is a "
              "def (a concrete Prop): for each chirality b, finrank 16, Representation.IsIrreducible of chiralRep b, "
              "and trace(rho(A)(rho(B)rho(C)+rho(C)rho(B)))=0 for all A,B,C in So10 with rho = chiralMatrixAction b. "
              "anomaly_cancels_spin10_spinor proves it from the three constructed facts; "
              "Spin10SpinorAnomalyFreeHolds.placeholder is a theorem equal to it ('introduces no assumption'). "
              "No axiom line in the file; assert_pure_kernel guards both. Lean elaboration in this review printed "
              f"{AXIOMS} for anomaly_cancels_spin10_spinor and for .placeholder. " + extra_support),
        local(SPINOR, ["DiracSpace", "chiral", "chiralRep", "chiral_dimension"],
              "The 32-dimensional complex Dirac space from signed bit flips, the two chiral subspaces, the group "
              "representations chiralRep b of EuclideanSpin.Spin 10 on them, and finrank 16 of each chirality."),
        local(SPINOR_IRR, ["chiralRep_isIrreducible"],
              "Representation.IsIrreducible (chiralRep b) for both chiralities, guarded by assert_pure_kernel; the "
              "header line about the 'original opaque anomaly interface' predates AnomalyCancellation's migration."),
        local(LIE_ACTION, ["So10", "chiralLieHom", "chiralMatrixAction", "chiralMatrixAction_cubic",
                           "chiral_quadratic_control", "chiral_rotation_derivative"],
              "So10 is Mathlib's real skew-symmetric 10x10 Lie algebra; chiralLieHom b is a real Lie algebra "
              "homomorphism into the endomorphisms of chirality b and chiralMatrixAction b its 16x16 matrix; the "
              "symmetric cubic trace vanishes for all A,B,C; a coordinate generator has quadratic trace -4; the "
              "generator is the derivative of the constructed Spin rotation curve. The header says no canonical "
              "tangent identification of the Spin group is asserted, and its 'original anomaly interface remains "
              "unchanged' line is stale with respect to AnomalyCancellation.lean."),
    ]


def su2_sources(lie_scope: bool) -> list[dict]:
    rows = [
        local(SU2IRREPS, ["ClebschGordanDecompHolds", "clebschGordanDecomp", "ClebschGordanEquivariantIso",
                          "field:algebraicEquiv", "field:unitaryEquiv", "field:unitary_equivariant",
                          "field:labelEquiv", "clebschGordan_equivariant_iso_inhabited_axiom",
                          "clebschGordanDecomp_unconditional"],
              "Twice-spin labels; the dimension-sum identity over clebschGordanRange; ClebschGordanEquivariantIso is "
              "a structure with four fields (algebraic Representation.Equiv from the sum representation to the tensor "
              "representation, a LinearIsometryEquiv CoupledHilbert to ProductHilbert, its SU(2)-equivariance law, "
              "and the bijection Component to clebschGordanRange). clebschGordan_equivariant_iso_inhabited_axiom is a "
              "theorem giving an explicit inhabitant for every j1 j2 despite its name. No axiom line in the file; "
              "assert_pure_kernel guards the structure and both theorems; Lean elaboration in this review printed "
              f"{AXIOMS} for clebschGordan_equivariant_iso_inhabited_axiom and clebschGordanDecomp_unconditional."),
        local(SU2REP, ["SpinLabel", "spinDim", "clebschGordanRange", "SU2", "Homogeneous", "Vec", "action"],
              "SU2 = SpecialUnitaryGroup 2; degree-n homogeneous polynomials in two variables with the substitution "
              "action, identified with coefficient vectors Vec n = Fin (n+1) -> C in monomial coordinates; "
              "clebschGordanRange is |j1-j2|, |j1-j2|+2, ..., j1+j2 in twice-spin labels."),
        local(SU2UNIT, ["normalizedRepresentation", "normalizedRepresentation_irreducible"],
              "The binomially normalized (unitary) polynomial representation and its irreducibility for every n."),
        local(SU2CG, ["tensorRepresentation", "sumRepresentation", "equivariantEquiv", "componentLabelEquiv"],
              "Tensor representation of degrees n and m; direct sum of normalized degree n+m-2r representations; the "
              "algebraic equivariant equivalence (bijective sum of intertwiners); the label bijection."),
        local(SU2UCG, ["ProductHilbert", "CoupledHilbert", "productMatrix", "unitaryEquiv", "unitaryEquiv_equivariant"],
              "Finite-dimensional Euclidean coordinate Hilbert spaces, the Kronecker product action, the unitary "
              "LinearIsometryEquiv and its equivariance. Its header sentence about a 'foreign-owned opaque CG "
              "interface' predates the SU2Irreps migration."),
        local(MATRIXLIE, ["SpecialUnitaryGroup"],
              "SpecialUnitaryGroup n is the subtype of complex n x n matrices with A A^H = 1 and det A = 1.",
              header=False),
    ]
    if lie_scope:
        rows += [
            local(SU2IRR, ["Invariant", "representation_irreducible"],
                  "Irreducibility of the raw polynomial action argued with group elements (a circle element and a "
                  "rational SU(2) matrix); no Lie-algebra object."),
            local(SU2TENSOR, [],
                  "Transvectant intertwiners built from polynomial differential operators (polarization), not from "
                  "a Lie-algebra action; no LieAlgebra, LieRing, LieModule or bracket token in this file (grep in "
                  "validate-revisions.py)."),
        ]
    return rows


# --------------------------------------------------------------------------- changes

CHANGES = {
    "anomaly": [
        ("Its Spin(10) anomaly-freedom headline is an opaque proposition supplied by a named axiom.",
         "For Spin(10) it does compute traces on constructed representations: "
         "<code>anomaly_cancels_spin10_spinor</code> proves that both 16-dimensional chiral spinor "
         r"representations are irreducible and that, for the $\mathfrak{so}(10)$ action $\rho$ on each, "
         r"$\operatorname{tr}(\rho(A)\{\rho(B),\rho(C)\})=0$ for all $A,B,C$. That is a group-theory identity, not "
         "a derivation of the anomaly from a quantized chiral gauge theory. The older name "
         "<code>Spin10SpinorAnomalyFreeHolds.placeholder</code> now labels a theorem, not an axiom."),
        ('Source review: <code>PhysProof/Physics/GUT/AnomalyCancellation.lean</code>, ',
         'Source review: <code>PhysProof/Physics/GUT/AnomalyCancellation.lean</code> with '
         '<code>EuclideanSpin10Spinor.lean</code>, <code>EuclideanSpin10SpinorIrreducible.lean</code> and '
         '<code>EuclideanSpin10LieAction.lean</code>, '),
    ],
    "anomaly-cancellation": [
        ("PhysProof proves arithmetic over recorded coefficients, while the Spin(10) spinor result is an opaque "
         "axiom. Its hypercharge-sum identities alone do not derive the quantum anomaly coefficients or their "
         "applicability.",
         "PhysProof proves arithmetic over recorded SU(5) coefficients and Standard Model hypercharges. For "
         "Spin(10) it proves a trace identity on constructed representations: on both irreducible "
         r"16-dimensional chiral spinors the symmetric cubic trace of the $\mathfrak{so}(10)$ action vanishes, "
         "while a coordinate generator has quadratic trace $-4$, so this is not the cancellation of a zero action "
         "(<code>anomaly_cancels_spin10_spinor</code>; <code>Spin10SpinorAnomalyFreeHolds.placeholder</code> keeps "
         "the name of a retired axiom but is a theorem). Neither that trace identity nor the hypercharge-sum "
         "identities derive the quantum anomaly or its applicability from a chiral gauge theory."),
        ('Source review: <code>PhysProof/Physics/GUT/AnomalyCancellation.lean</code>, ',
         'Source review: <code>PhysProof/Physics/GUT/AnomalyCancellation.lean</code> with '
         '<code>StandardModelGroup.lean</code>, <code>EuclideanSpin10Spinor.lean</code>, '
         '<code>EuclideanSpin10SpinorIrreducible.lean</code> and <code>EuclideanSpin10LieAction.lean</code>, '),
    ],
    "su2-irrep": [
        ("Its ClebschGordanEquivariantIso is an opaque type, with inhabitation supplied by an axiom: this does not "
         "yet state or construct the full equivariant isomorphism in concrete representation data.",
         "Its <code>ClebschGordanEquivariantIso</code> is a structure, built for every pair of labels by a theorem "
         "whose name, kept from the retired axiom, still ends in <code>_axiom</code> "
         "(<code>clebschGordan_equivariant_iso_inhabited_axiom</code>). It holds an $SU(2)$-equivariant "
         "isomorphism between a direct sum of homogeneous-polynomial representations (degree $2j$ carries spin "
         "$j$), one for each spin in the admissible range, and the tensor product of the spin-$j_1$ and "
         "spin-$j_2$ representations; a unitary version on the coordinate Hilbert spaces with its equivariance "
         "law; and the matching of summands to labels. The summands are proved irreducible; the inspected sources "
         "do not prove that every irreducible representation of $SU(2)$ is one of them."),
        ('<code>PhysProof/Algebra/LieGroup/SU2Irreps.lean</code>.</p>',
         '<code>PhysProof/Algebra/LieGroup/SU2Irreps.lean</code> with <code>SU2PolynomialRepresentation.lean</code>, '
         '<code>SU2PolynomialUnitarity.lean</code>, <code>SU2PolynomialClebschGordan.lean</code>, '
         '<code>SU2PolynomialUnitaryClebschGordan.lean</code> and <code>MatrixLieGroup.lean</code>.</p>'),
    ],
    "lie-group-algebra": [
        ("PhysProof’s SU2Irreps uses twice-spin natural-number labels, and its named equivariant Clebsch–Gordan "
         "existence interface still relies on a declared axiom at the inspected revision.",
         "PhysProof’s SU2Irreps uses twice-spin natural-number labels; its equivariant Clebsch–Gordan "
         "isomorphism is built by a theorem rather than assumed by an axiom, from $SU(2)$ matrices acting on "
         r"homogeneous polynomials, without constructing an $\mathfrak{su}(2)$ Lie-algebra action."),
        ('<code>PhysProof/Algebra/LieGroup/SU2Irreps.lean</code>.</p>',
         '<code>PhysProof/Algebra/LieGroup/SU2Irreps.lean</code> with the <code>SU2Polynomial*.lean</code> '
         'construction chain.</p>'),
    ],
}

CHANGES["symmetric-exterior-power"] = [
    (f'<p><a href="{SRHT.format("1b243a5077a9464ed7bb6b209b4407e67916832b")}" rel="noopener" target="_blank">'
     f'Source: {FOCK}</a></p>',
     '<p class="entry-scope">Exterior powers also serve as plain representation spaces, with no particle-statistics '
     r'reading. A $4\times4$ matrix acts on $\Lambda^2\mathbb C^4$ by its matrix of $2\times2$ minors; for $SU(4)$ '
     r'this action preserves a real six-dimensional subspace, giving a homomorphism $SU(4)\to SO(6)$ whose kernel '
     r'is exactly $\{I,-I\}$ (<code>exteriorSquareAction_eq_one_iff</code>).</p>' + "\n"
     f'<p><a href="{SRHT.format(BASE)}" rel="noopener" target="_blank">Source: {FOCK}</a>; '
     '<code>SpecialUnitaryExteriorSquareAction.lean</code>, <code>SpecialUnitaryExteriorSquareKernel.lean</code>.</p>'),
]

FINDINGS = {
    "anomaly": [
        "Stale claim corrected: the entry said the Spin(10) anomaly-freedom headline is an opaque proposition "
        "supplied by a named axiom. At the base revision AnomalyCancellation.lean has no axiom line; "
        "Spin10SpinorAnomalyFreeHolds is a concrete def proved by anomaly_cancels_spin10_spinor, and the "
        "compatibility name Spin10SpinorAnomalyFreeHolds.placeholder is a theorem. Lean elaboration printed "
        f"{AXIOMS} for both.",
        "Kept the honest boundary in the replacement: the result is a vanishing symmetric cubic trace of a "
        "constructed so(10) action on two constructed irreducible 16-dimensional spinor spaces, a group-theory "
        "identity, not a derivation of the anomaly from a quantized chiral gauge theory.",
        "Re-verified, unchanged: the SU(5) sentence. anomaly_antifundamental is -1, anomaly_antisymmetric N is N-4, "
        "and anomaly_cancels_su5 adds them at N=5 by simp; no trace is computed for SU(5).",
        "Previous review was already stale at the base revision (AnomalyCancellation.lean hash a725c6d5 at "
        "1b243a50 versus 95ea6121 at the base).",
    ],
    "anomaly-cancellation": [
        "Stale claim corrected: 'the Spin(10) spinor result is an opaque axiom'. Same source facts as the anomaly "
        "entry; the replacement adds the nonzero quadratic control (chiral_quadratic_control: trace -4 for a "
        "coordinate generator), which shows the cubic vanishing is not that of a zero action.",
        "Re-verified, not broadened: gravitational_anomaly_cancels' sums colorDim x weakIsospinDim x hypercharge "
        "over the six SMFieldType values (hypercharges 1/6, 2/3, -1/3, -1/2, -1, 0 in StandardModelGroup.lean), "
        "giving 1+2-1-1-1+0=0. The sum adds the right-handed hypercharges without the sign flip that converts "
        "them to left-handed Weyl fields, unlike the module docstring's 'over all left-handed Weyl fermions'. It "
        "still equals zero because the left-handed sum (1-1) and the right-handed sum (2-1-1+0) vanish separately, "
        "so the signed sum also vanishes; the file does not state the signed sum. Advisory source note; the entry "
        "keeps only the neutral phrase 'hypercharge-sum identities'.",
        "Kept: the hypercharge identities and the trace identity do not derive the quantum anomaly or its "
        "applicability; the first sentence on global and mixed anomalies is unchanged.",
        "Previous review was already stale at the base revision (AnomalyCancellation.lean hash changed).",
    ],
    "su2-irrep": [
        "Stale claim corrected: the entry said ClebschGordanEquivariantIso is an opaque type inhabited by an axiom "
        "and that the full equivariant isomorphism is not constructed in concrete representation data. At the "
        "base revision it is a structure whose four fields carry the algebraic Representation.Equiv, the unitary "
        "LinearIsometryEquiv with its SU(2)-equivariance law and the label bijection, and "
        "clebschGordan_equivariant_iso_inhabited_axiom (a theorem despite its name) builds it for every pair. Lean "
        f"elaboration printed {AXIOMS}.",
        "Scope boundary added in the replacement: the summands are the homogeneous-polynomial representations, "
        "proved irreducible (normalizedRepresentation_irreducible); no theorem in PhysProof/ at the base revision "
        "states that every irreducible SU(2) representation is isomorphic to one of them (grep for IsIrreducible "
        "over PhysProof/: SU(2) results only in the SU2Polynomial* chain; Representations.lean has general Schur "
        "and character-orthogonality statements, no SU(2) classification).",
        "Re-verified, unchanged: twice-spin natural-number labels and the dimension-sum identity "
        "(ClebschGordanDecompHolds, clebschGordanDecomp).",
        "Previous review was already stale at the base revision (SU2Irreps.lean hash 2652453a at 1b243a50 versus "
        "d1c65915 at the base).",
    ],
    "lie-group-algebra": [
        "Stale clause corrected: 'its named equivariant Clebsch-Gordan existence interface still relies on a "
        "declared axiom'. At the base revision the interface is a structure inhabited by a theorem with "
        f"{AXIOMS}.",
        "Added scope relevant to this entry: the construction uses SU(2) matrices acting on homogeneous "
        "polynomials (group action, polynomial differential-operator intertwiners) and builds no su(2) Lie-algebra "
        "action. Checked by reading the chain and by a token grep (LieAlgebra, LieRing, LieModule, bracket) over "
        "SU2Irreps.lean and the six SU2Polynomial*.lean files, which finds none; SU2Irreps mentions su(2) only in "
        "docstrings of numeric ladder-norm formulas.",
        "Unchanged: the general Lie group / Lie algebra definition and the Mathlib citations (pinned commit "
        "0c154d67), carried forward without re-fetching.",
        "Previous review was already stale at the base revision (SU2Irreps.lean hash changed).",
    ],
}


FINDINGS["symmetric-exterior-power"] = [
    "Renewal: the prior review was stale at the base revision (FockSpace.lean hash e1a62772 at 1b243a50 versus "
    "f40827bf at the base; 1211 insertions and 40 deletions between them). Re-read: the algebraic bosonic sector "
    "is Mathlib's symmetric power with an in-house Gram-permanent inner product (bosonGramPerm), the fermionic "
    "sector is Mathlib's exterior power with a Gram-determinant inner product (fermionGramDet), both completed "
    "(BosonNParticleSpace, FermionNParticleSpace) and summed into BoseFockSpace and FermiFockSpace. The definition "
    "paragraph and the example stay as written.",
    "Added scope paragraph (the work item's optional target, from the 2026-11-15 lie-su-gut module review note): "
    "compound is the matrix of 2x2 minors in the e_i wedge e_j coordinates (compound_wedge: compound A (u wedge v) = "
    "Au wedge Av); the conjugate-linear complement map hodge commutes with compound U for U in SU(4) "
    "(hodge_compound), and its six-dimensional real fixed space carries exteriorSquareAction : SU4 ->* "
    "SpecialOrthogonalGroup 6; exteriorSquareAction_eq_one_iff states the kernel is exactly 1 and negativeIdentity "
    "(diagonal -1). Lean elaboration of SpecialUnitaryExteriorSquareKernel.lean printed [propext, "
    "Classical.choice, Quot.sound] for exteriorSquareAction_eq_one_iff and kernel_controls.",
    "Not claimed: the Spin(6) lift and surjectivity modules were not reviewed for this paragraph; no match term "
    "was added.",
    "The source permalink revision changed from 1b243a50 to the base revision, which the local remote-tracking "
    "ref sourcehut/main contains; the link was not fetched in this review.",
]


def evidence_for(id: str) -> tuple[str, list[dict]]:
    """Primary source and evidence rows (local first, then carried-forward citations)."""
    prior = PRIOR.format(id)
    if id == "anomaly":
        rows = spin10_sources([], "")
        rows.append(carried(BILAL, prior))
        return ANOMALY, rows
    if id == "anomaly-cancellation":
        rows = spin10_sources(["gravitational_anomaly_cancels", "gravitational_anomaly_cancels'",
                               "spin10_anomaly_quadratic_control"],
                              "gravitational_anomaly_cancels' sums colorDim * weakIsospinDim * hypercharge over the "
                              "six SMFieldType values to zero; spin10_anomaly_quadratic_control gives trace -4.")
        rows.insert(1, local(SMGROUP, ["SMFieldType", "hypercharge", "colorDim", "weakIsospinDim"],
                             "Recorded hypercharges 1/6, 2/3, -1/3, -1/2, -1, 0 and the color and isospin "
                             "multiplicities used by gravitational_anomaly_cancels'.", header=False))
        rows.append(carried(BILAL, prior))
        return ANOMALY, rows
    if id == "su2-irrep":
        rows = su2_sources(lie_scope=False)
        rows.append(carried(UCD, prior))
        return SU2IRREPS, rows
    if id == "lie-group-algebra":
        rows = su2_sources(lie_scope=True)
        rows += [carried(ML_LIEGROUP, prior), carried(ML_LEFTINV, prior)]
        return ML_LIEGROUP, rows
    if id == "symmetric-exterior-power":
        rows = [
            local(FOCK, ["BosonNParticleSpaceAlg", "bosonGramPerm", "BosonNParticleSpace", "FermionNParticleSpaceAlg",
                         "fermionGramDet", "FermionNParticleSpace", "BoseFockSpace", "FermiFockSpace"],
                  "Algebraic sectors Sym[C]^n h and the exterior power; Gram permanent and Gram determinant inner "
                  "products built in-house on them; completion-typed public sectors; Fock spaces as lp sums. The "
                  "header states zero sorry and zero axiom declarations since session 919 (read, not re-measured)."),
            local(EXT_ACTION, ["SU4", "compound", "wedge", "compound_wedge", "compound_mul", "hodge", "hodge_compound",
                               "embed", "mixedAction", "exteriorSquareAction"],
                  "Second compound matrix of 2x2 minors, its action on wedge coordinates and multiplicativity; the "
                  "conjugate-linear complement involution commuting with SU(4); the real six-dimensional fixed space; "
                  "the homomorphism SU4 ->* SpecialOrthogonalGroup 6. Header: vector action only; Spin lift and "
                  "kernel are separate."),
            local(EXT_KERNEL, ["exteriorSquareAction_eq_one_iff", "mem_kernel_iff", "kernel_controls"],
                  "Kernel exactly {1, negativeIdentity}; quarterIdentity (iI) is outside it. assert_pure_kernel guards; "
                  "Lean elaboration in this review printed [propext, Classical.choice, Quot.sound] for "
                  "exteriorSquareAction_eq_one_iff and kernel_controls."),
        ]
        return FOCK, rows
    raise KeyError(id)


def fingerprint(entry: dict) -> str:
    content = {k: entry.get(k, [] if k == "code_terms" else None)
               for k in ("id", "title", "category", "html", "aliases", "match_terms", "code_terms")}
    return hashlib.sha256(json.dumps(content, ensure_ascii=False, sort_keys=True,
                                     separators=(",", ":")).encode()).hexdigest()


def dump(obj) -> bytes:
    return (json.dumps(obj, indent=1, ensure_ascii=False) + "\n").encode()


def main() -> None:
    base_entries = {e["id"]: e for e in json.loads(base_bytes("dashboard/src/data/glossary-entries.json"))}
    (HERE / "reviews").mkdir(exist_ok=True)
    (HERE / "entries").mkdir(exist_ok=True)
    change_log = {"base": BASE, "date": DATE, "entries": {}}
    for id in IDS:
        old_entry = base_entries[id]
        html = old_entry["html"]
        spans = []
        for old, new in CHANGES[id]:
            if html.count(old) != 1:
                sys.exit(f"{id}: old text occurs {html.count(old)} times at BASE: {old[:60]!r}")
            html = html.replace(old, new, 1)
            spans.append({"old": old, "new": new})
        primary, rows = evidence_for(id)
        local_paths = [r["path_or_url"] for r in rows if "sha256_if_local" in r]
        urls = [r["path_or_url"] for r in rows if "sha256_if_local" not in r]
        secondary = [p for p in local_paths + urls if p != primary]
        # Reader-visible references: the BASE list plus every local file read in this review.
        references = list(old_entry.get("source_references", []))
        for path in local_paths:
            if path not in references:
                references.append(path)
        scope, editorial = PER_ENTRY.get(id, (SCOPE, EDITORIAL))
        review = {"date": DATE, "source_revision": BASE, "source": primary, "sources": secondary, "scope": scope}
        entry = {k: copy.deepcopy(v) for k, v in old_entry.items() if k not in ("review", "editorial_review")}
        entry["html"] = html
        entry["source_references"] = references
        entry["editorial_review"] = {"date": DATE, "scope": editorial}
        entry["review"] = review
        receipt = {"id": id, "entry": entry,
                   "evidence": {"sources": rows, "findings": FINDINGS[id],
                                "disposition": "corrected-and-source-reviewed",
                                "changes": spans,
                                "supersedes": {"receipt": old_entry["review"]["receipt"],
                                               "content_sha256": old_entry["review"]["content_sha256"],
                                               "review_date": old_entry["review"]["date"],
                                               "source_revision": old_entry["review"]["source_revision"]}}}
        receipt_bytes = dump(receipt)
        (HERE / "reviews" / f"{id}.json").write_bytes(receipt_bytes)
        bound = copy.deepcopy(entry)
        bound["review"] = dict(review, schema_version=2, content_sha256=fingerprint(entry),
                               receipt={"path": f"{OUT_REL}/reviews/{id}.json",
                                        "sha256": hashlib.sha256(receipt_bytes).hexdigest()},
                               source_snapshots=[{"path": r["path_or_url"], "sha256": r["sha256_if_local"]}
                                                 for r in rows if "sha256_if_local" in r])
        (HERE / "entries" / f"{id}.json").write_bytes(dump(bound))
        change_log["entries"][id] = {"old_content_sha256": old_entry["review"]["content_sha256"],
                                     "new_content_sha256": fingerprint(entry),
                                     "changes": spans,
                                     "unchanged_fields": [k for k in ("title", "category", "aliases", "match_terms")
                                                          if old_entry.get(k) == entry.get(k)],
                                     "source_references_added": [p for p in references
                                                                 if p not in old_entry.get("source_references", [])]}
        print(id, fingerprint(entry)[:12], hashlib.sha256(receipt_bytes).hexdigest()[:12])
    (HERE / "changes.json").write_bytes(dump(change_log))


if __name__ == "__main__":
    main()
