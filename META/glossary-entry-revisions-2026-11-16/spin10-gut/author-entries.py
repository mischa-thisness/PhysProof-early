#!/usr/bin/env python3
"""Author full replacement rows for four glossary entries whose Spin(10) wording went stale at D2.

Run from the worktree root:
  python3 META/glossary-entry-revisions-2026-11-16/spin10-gut/author-entries.py

The entries spin-group-spinor, spin10-gut, gut and gut-embeddings still say that
Spin(10), its GUT inclusions or the Baez-Huerta square are axiomatized. At BASE the
carrier is EuclideanSpin.Spin 10 and the maps and square are definitions and theorems.

Each row is rebuilt from the BASE row in dashboard/src/data/glossary-entries.json by
exact text replacements: every replaced string must occur exactly once in the BASE
html, and the old/new pairs are written into the review receipt as the change log.
Id, title, category, aliases and match terms are copied unchanged. Every local source
is read from Git at BASE (not the working tree), its SHA-256 recorded, and every cited
declaration located by line in that exact content; a missing declaration aborts the run.
External citations are carried forward from the 2026-10-11 receipts with their original
access date (the definitions they support are unchanged; they were not re-fetched).

Outputs:
  reviews/<id>.json   authored review receipt (immutable once hashed)
  entries/<id>.json   full replacement row for dashboard/src/data/glossary-entries.json,
                      carrying the schema_version 2 binding to its receipt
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
OUT_REL = "META/glossary-entry-revisions-2026-11-16/spin10-gut"
BASE = "d1e7780fc2626629b561abfc788240c4de5af4c3"
OLD_LINK_REV = "1b243a5077a9464ed7bb6b209b4407e67916832b"
DATE = "2026-11-16"
IDS = ["spin-group-spinor", "spin10-gut", "gut", "gut-embeddings"]
SRHT = "https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/{rev}/item/{path}"

SCOPE = ("Direct inspection of the cited local definitions, theorem statements, docstrings and module "
         "headers at the recorded revision, for the PhysProof-scope sentences that this revision changes and "
         "the unchanged PhysProof sentences of the same entry. External citations are carried forward from the "
         "2026-10-11 receipts with their original access date; the general-concept sentences they support are "
         "unchanged. This is not a kernel replay, compiler run, axiom census or independent confirmation of "
         "imported dependencies; purity statements rest on the assert_pure_kernel guards in the sources.")
EDITORIAL = ("Revision of an existing entry: only sentences contradicted by the source at the recorded revision "
             "were replaced (plus recorded link-revision and spacing fixes), each listed with old and new text in "
             "the receipt; definition, scope, analogy and matching phrases re-read together for overclaim, stale "
             "status and scope drift. Id, title, category, aliases and match terms are unchanged.")
LIMIT = ("Source inspection at the recorded Git revision, not a fresh kernel replay, axiom census, "
         "experimental replication or proof of empirical premises.")

M = "PhysProof/Physics/GUT/"
A = "PhysProof/Algebra/LieGroup/"
SPIN10 = M + "Spin10Model.lean"
DIAGRAM = M + "GUTStandardModelSpinDiagram.lean"
PSCAND = M + "PatiSalamHyperchargeCandidate.lean"
GG = M + "GeorgiGlashow.lean"
GU = "PhysProof/Targets/GrandUnification.lean"
YM = "PhysProof/Targets/YangMillsMassGap.lean"
LIFT = A + "SpecialUnitarySpinLift.lean"
ESPIN = A + "EuclideanSpin.lean"
COVER = A + "EuclideanSpinCovering.lean"
DIRAC = "https://web.ma.utexas.edu/users/dafr/DiracNotes.pdf"
ARXIV = "https://arxiv.org/html/0904.1556v2"
GUTS = "https://math.ucr.edu/home/baez/guts.pdf"
PRIOR = "META/glossary-source-verification-2026-10-11/batches/"

# --------------------------------------------------------------------------- sources

_cache: dict[str, bytes] = {}


def base_bytes(path: str) -> bytes:
    if path not in _cache:
        _cache[path] = subprocess.run(["git", "-C", str(WORKTREE), "show", f"{BASE}:{path}"],
                                      check=True, capture_output=True).stdout
    return _cache[path]


DECL = r"^[ \t]*(?:@\[[^\]]*\][ \t]*)?(?:(?:private|protected|noncomputable|unsafe|partial)[ \t]+)*" \
       r"(?P<kind>theorem|lemma|def|abbrev|structure|instance|class|axiom|inductive|opaque)[ \t]+(?:[\w.']+\.)?{name}(?![\w'])"


def locate(path: str, name: str) -> int:
    """1-based line of a declaration in the BASE file."""
    text = base_bytes(path).decode()
    m = re.search(DECL.format(name=re.escape(name)), text, re.M)
    if not m:
        sys.exit(f"declaration not found at {BASE[:9]}: {path} :: {name}")
    return text.count("\n", 0, m.start()) + 1


def local(path: str, names: list[str], supports: str, header: bool = True) -> dict:
    data = base_bytes(path)
    parts = ["module header"] if header else []
    parts += [f"{n} (line {locate(path, n)})" for n in names]
    return {"path_or_url": path,
            "sha256_if_local": hashlib.sha256(data).hexdigest(),
            "revision_or_access_date": f"Git revision {BASE}",
            "lines_or_sections": "; ".join(parts),
            "supports": supports}


def carried(url: str, sections: str, supports: str) -> dict:
    return {"path_or_url": url,
            "revision_or_access_date": "Accessed 2026-10-11 (carried forward from the 2026-10-11 receipt; "
                                       "not re-fetched in this revision)",
            "lines_or_sections": sections, "supports": supports}


def srht(path: str, rev: str = BASE) -> str:
    return (f'<p><a href="{SRHT.format(rev=rev, path=path)}" rel="noopener" target="_blank">'
            f'Source: {path}</a></p>')


# --------------------------------------------------------------------------- revisions
# Each change: kind (source-contradiction | link-revision | added-source | editorial), the exact
# BASE substring, its replacement, and why. 'old' must occur exactly once in the BASE html.

SPECS: dict[str, dict] = {}

SPECS["spin-group-spinor"] = dict(
    prior_receipt=PRIOR + "math/entries/spin-group-spinor.json",
    changes=[
        dict(kind="source-contradiction",
             old="PhysProof’s Spin10 is axiomatized as a group with additional structure.",
             new=("PhysProof’s <code>Spin10</code> is defined as <code>EuclideanSpin.Spin 10</code>, the spin group "
                  r"in the Clifford algebra of the positive Euclidean form on $\mathbb{R}^{10}$; its "
                  "<code>CompactSimpleLieGroup</code> instance is a theorem, not an axiom. For every $n$ the map to "
                  r"$SO(n)$ is proved to be a covering map, with two-point fibres for $n\ge1$ "
                  "(<code>toSpecialOrthogonal_two_sheeted</code>). Simple connectivity for $n\\ge3$ and the circle "
                  "at $n=2$ are textbook facts that PhysProof does not prove."),
             why=("Spin10Model.lean declares no axiom at BASE: Spin10 is a def equal to EuclideanSpin.Spin 10 "
                  "(Mathlib spinGroup of the weight-one weightedSumSquares form in EuclideanSpin.lean) and "
                  "Spin10.instCompactSimpleLieGroup is a theorem guarded by assert_pure_kernel. "
                  "EuclideanSpinCovering.lean proves toSpecialOrthogonal_isCoveringMap for every n and "
                  "toSpecialOrthogonal_two_sheeted (fibre Fin 2) for 0 < n. No SimplyConnectedSpace instance or "
                  "circle identification for EuclideanSpin.Spin exists in PhysProof/ at BASE (grep recorded in "
                  "validation.json), so the definition sentence's textbook facts are marked as not proved.")),
        dict(kind="added-source",
             old="<code>PhysProof/Physics/GUT/Spin10Model.lean</code>.</p>",
             new=("<code>PhysProof/Physics/GUT/Spin10Model.lean</code>, "
                  "<code>PhysProof/Algebra/LieGroup/EuclideanSpin.lean</code>, "
                  "<code>PhysProof/Algebra/LieGroup/EuclideanSpinCovering.lean</code>.</p>"),
             why="The new scope sentences rest on these two files; the visible reference line names them."),
    ],
    source_references=[DIRAC, SPIN10, ESPIN, COVER],
    sources_evidence=[
        carried(DIRAC, "§2.1, equations 2.1.18–2.1.20, page 26",
                "Clifford construction, double cover, simply connected for n≥3 and circle at n=2 "
                "(the unchanged definition paragraph)."),
        local(SPIN10, ["Spin10", "Spin10.instGroup", "Spin10.instCompactSimpleLieGroup", "SpinorSpace16",
                       "spinor_su5_decomposition", "spinor_ps_decomposition"],
              "Spin10 is a def equal to EuclideanSpin.Spin 10; its CompactSimpleLieGroup instance is a theorem "
              "(assert_pure_kernel guard in the file); the file has no axiom declaration. SpinorSpace16 is "
              "Fin 16 → ℂ and the two decompositions are the arithmetic identities 10+5+1=16 and 4·2+4·2=16, "
              "with the docstring stating that no branching rule is proved (the unchanged SpinorSpace16 sentence)."),
        local(ESPIN, ["quadraticForm", "Spin"],
              "Spin n is the subtype of Mathlib's spinGroup for quadraticForm n, the weightedSumSquares form "
              "with all weights 1 on Fin n → ℝ (positive Euclidean form)."),
        local(COVER, ["toSpecialOrthogonal_isCoveringMap", "toSpecialOrthogonal_fiber_ncard",
                      "toSpecialOrthogonal_two_sheeted", "toSpecialOrthogonal_zero_one_sheeted",
                      "spin10_two_sheeted_control"],
              "Covering map Spin n → SO(n) for every n; fibres of cardinality 2 and evenly covered with fibre "
              "Fin 2 for 0 < n; one sheet at n = 0; header: no universal-cover theorem is asserted."),
    ],
    findings=("Revision. The scope sentence 'PhysProof’s Spin10 is axiomatized as a group with additional "
              "structure' is contradicted at BASE: Spin10 is the def EuclideanSpin.Spin 10 and its "
              "CompactSimpleLieGroup instance is a theorem. Replaced by the construction, the proved covering "
              "with two-point fibres for n ≥ 1, and an explicit statement that simple connectivity for n ≥ 3 and "
              "Spin(2) ≅ circle (kept in the textbook definition) are not proved in PhysProof. The SpinorSpace16 "
              "sentence is unchanged and still accurate as worded ('do not themselves construct'). Not added: "
              "EuclideanSpin10Spinor and EuclideanSpin10SpinorIrreducible construct the two irreducible "
              "16-dimensional chiral representations; mentioning them would broaden the entry and is left to a "
              "separate revision. The visible reference line now names the two new bound sources."),
)

SPECS["spin10-gut"] = dict(
    prior_receipt=PRIOR + "physics/entries/spin10-gut.json",
    changes=[
        dict(kind="source-contradiction",
             old=("PhysProof currently axiomatizes Spin10 and its maps, proves dimension arithmetic, and assumes "
                  "the commuting-square identity. Its two maps are bare homomorphisms without the intended "
                  "injectivity or kernel conditions; even trivial maps satisfy those types. This is not yet a "
                  "formal construction of the intended embeddings or representation branching."),
             new=("PhysProof defines Spin10 as a Clifford spin group and both maps as homomorphisms, not axioms. "
                  "The SU(5) map <code>inclSU5_Spin10</code> is <code>GUTStandardModelSpinDiagram.su5Spin10</code>: "
                  "the continuous lift, "
                  r"through the covering Spin(10) → SO(10), of SU(5)’s real action on $\mathbb{C}^5\cong\mathbb{R}^{10}$, "
                  "followed by a fixed coordinate change, and it is proved injective. The Pati–Salam map "
                  r"<code>inclPS_Spin10</code> on SU(4)×SU(2)×SU(2) has kernel exactly $\{1,(-I_4,-I_2,-I_2)\}$. "
                  "The two routes from the Standard Model group into Spin(10) agree by theorem when the Pati–Salam "
                  "route uses the corrected map <code>betaPlus</code> "
                  "(<code>baez_huerta_commutative</code>; <code>baez_huerta_commutative_axiom</code> keeps its old "
                  "name but is also a proved theorem); with the legacy map <code>inclSM_PS</code> they differ "
                  "(<code>baez_huerta_legacy_inclSM_PS_ne</code>). In Spin10Model the branching of the 16 is still "
                  "only dimension arithmetic, and group maps are not fermion representations or dynamics."),
             why=("At BASE Spin10Model.lean has no axiom: inclSU5_Spin10 and inclPS_Spin10 are defs with "
                  "inclSU5_Spin10_injective and inclPS_Spin10_ker / inclPS_Spin10_eq_one_iff (kernel {1, "
                  "diagonalSign}); baez_huerta_commutative_axiom and baez_huerta_commutative are theorems for "
                  "betaPlus; baez_huerta_legacy_inclSM_PS_ne proves the legacy square unequal. The SU(5) map is "
                  "described from GUTStandardModelSpinDiagram.su5Spin10 = mapSpin coordinateChange ∘ "
                  "SpecialUnitarySpinLift.spinLift 5, where spinLift is the pointed continuous lift of "
                  "realification 5 through toSpecialOrthogonal_isCoveringMap; the inclSU5_Spin10 docstring "
                  "('unitary diagonalization and torus exponentiation') is not used. diagonalSign = "
                  "(minusIdentity 2, minusIdentity 1, minusIdentity 1) with minusIdentity n = -1 in "
                  "SU(2n), i.e. (-I4, -I2, -I2). spinor_su5_decomposition is 10 + 5 + 1 = 16 and its docstring "
                  "says the branching rule is not proved.")),
        dict(kind="link-revision",
             old=srht(SPIN10, OLD_LINK_REV),
             new=srht(SPIN10) + "\n" + srht(DIAGRAM) + "\n" + srht(LIFT) + "\n" + srht(PSCAND),
             why=("The visible source link pointed at revision 1b243a50, where Spin10Model.lean still declared "
                  "the axioms the old text described; it now points at BASE (sourcehut/main contains BASE at "
                  "authoring time). Links added for the three newly bound sources, in the entry's existing "
                  "one-link-per-source style.")),
    ],
    source_references=[SPIN10, DIAGRAM, LIFT, PSCAND, ARXIV],
    sources_evidence=[
        local(SPIN10, ["Spin10", "inclSU5_Spin10", "inclSU5_Spin10_injective", "inclPS_Spin10",
                       "inclPS_Spin10_ker", "inclPS_Spin10_eq_one_iff", "baez_huerta_commutative_axiom",
                       "baez_huerta_commutative", "baez_huerta_legacy_inclSM_PS_ne", "spinor_su5_decomposition",
                       "spinor_ps_decomposition"],
              "No axiom declaration in the file. Spin10 = EuclideanSpin.Spin 10 (docstring: even Clifford spin "
              "group of the positive Euclidean form); both maps are defs; SU(5) injectivity; Pati–Salam kernel "
              "equal to signSubgroup and elementwise p = 1 ∨ p = diagonalSign; the square along betaPlus proved "
              "under the historical name baez_huerta_commutative_axiom and re-exported as "
              "baez_huerta_commutative; the legacy inclSM_PS square is unequal; branching counts are arithmetic "
              "only (docstring at spinor_su5_decomposition)."),
        local(DIAGRAM, ["su5Spin10", "continuous_su5Spin10", "su5Spin10_injective", "corrected_spin_square",
                        "coordinateChange"],
              "su5Spin10 is (mapSpin coordinateChange).comp (SpecialUnitarySpinLift.spinLift 5); its injectivity "
              "and the square productSpin10 ∘ betaPlus = su5Spin10 ∘ inclSM by pointed covering uniqueness. "
              "The module header's sentence about 'original opaque inclusions' is historical and is not used.",
              header=False),
        local(LIFT, ["existsUnique_pointedLift", "pointedLift", "spinLift", "spinLift_injective",
                     "spinLift_unique"],
              "spinLift n is the unique continuous lift with identity to identity of realification n : SU n → "
              "SO(2n) through toSpecialOrthogonal_isCoveringMap, using simple connectivity of SU(n); injectivity "
              "from realification_injective."),
        local(PSCAND, ["betaPlus", "diagonalSign", "diagonalSign_ne_one"],
              "betaPlus is the corrected Standard Model → Pati–Salam homomorphism (positive SU(4) colour "
              "exponent); diagonalSign is (minusIdentity 2, minusIdentity 1, minusIdentity 1), i.e. "
              "(-I4, -I2, -I2), and is not the identity, so the kernel has two elements."),
        carried(ARXIV, "Sections 3.2–3.5, Theorems 2–7",
                "Mathematical Spin(10) representation and subgroup framework (the unchanged first two sentences)."),
    ],
    findings=("Revision. The three sentences saying PhysProof axiomatizes Spin10 and its maps, assumes the "
              "commuting square, and has only bare homomorphisms are contradicted at BASE. Replaced by the "
              "construction: Spin10 as a Clifford spin group, the SU(5) map described from "
              "GUTStandardModelSpinDiagram.su5Spin10 as a covering lift (not from the stale inclSU5_Spin10 "
              "docstring), the exact two-element Pati–Salam kernel, the square as a theorem for betaPlus with the "
              "'_axiom' name explained, and the legacy inclSM_PS non-commutation. The caveat that the branching "
              "of the 16 is dimension arithmetic and that group maps are not fermion representations or dynamics "
              "is kept. The source link now points at BASE instead of the axiomatized revision 1b243a50. The "
              "first two sentences (general concept) and the arXiv citation are unchanged."),
)

SPECS["gut"] = dict(
    prior_receipt=PRIOR + "math/entries/gut.json",
    changes=[
        dict(kind="source-contradiction",
             old=("The inspected Spin(10) carrier and inclusion are axiomatic, and the bare inclusion homomorphism "
                  "does not supply injectivity."),
             new=("PhysProof’s Spin(10) carrier is a Clifford spin group (<code>Spin10</code>), and the SU(5) "
                  "inclusion <code>inclSU5_Spin10</code> is a definition with proved injectivity "
                  "(<code>inclSU5_Spin10_injective</code>), not an axiom."),
             why=("Spin10Model.lean at BASE: Spin10 is a def equal to EuclideanSpin.Spin 10, inclSU5_Spin10 is a "
                  "def and inclSU5_Spin10_injective a theorem; the file declares no axiom.")),
        dict(kind="editorial",
             old="A Spin(10)16 includes a right-handed-neutrino degree of freedom beyond the minimal15 Weyl fields.",
             new="A Spin(10) 16 includes a right-handed-neutrino degree of freedom beyond the minimal 15 Weyl fields.",
             why=("Missing spaces in the reviewed 2026-10-11 text ('Spin(10)16', 'minimal15'); meaning unchanged. "
                  "Not source-driven; recorded so it can be reverted independently.")),
        dict(kind="added-source",
             old="<code>PhysProof/Physics/GUT/Spin10Model.lean</code>, <a",
             new=("<code>PhysProof/Physics/GUT/Spin10Model.lean</code>, "
                  "<code>PhysProof/Targets/YangMillsMassGap.lean</code>, <a"),
             why=("The unchanged sentence 'its so-called unconditional companion obtains the mass-gap component "
                  "from an imported axiom' was re-checked against the axiom declaration in YangMillsMassGap.lean, "
                  "now a bound source so that retiring that axiom makes this review stale.")),
    ],
    source_references=[GU, GG, SPIN10, YM, GUTS],
    sources_evidence=[
        local(GU, ["grand_unified_proof_su5", "grand_unified_proof_su5_unconditional",
                   "grand_unified_proof_spin10"],
              "Unchanged sentences re-checked: the SU(5) capstone takes the mass-gap existence hypothesis hym and "
              "the symmetry-breaking MulEquiv f as inputs; the _unconditional companion drops hym and obtains the "
              "mass-gap conjunct from yang_mills_existence_and_mass_gap_unconditional; the Spin(10) capstone's "
              "square conjunct is closed by baez_huerta_commutative."),
        local(GG, ["inclSM", "smKernel_le_inclSM_ker", "inclSM_quotient_injective"],
              "Concrete Standard Model → SU(5) homomorphism with injective quotient map (unchanged sentence)."),
        local(SPIN10, ["Spin10", "inclSU5_Spin10", "inclSU5_Spin10_injective"],
              "Spin10 = EuclideanSpin.Spin 10 (a Clifford spin group per its docstring); inclSU5_Spin10 is a def "
              "with injectivity proved; the file declares no axiom."),
        local(YM, ["constructive_yang_mills_existence_axiom", "yang_mills_existence_and_mass_gap_unconditional"],
              "The mass-gap conjunct of the unconditional companion comes from the declared axiom "
              "constructive_yang_mills_existence_axiom (unchanged sentence).", header=False),
        carried(GUTS, "Sections 2–3: Standard Model and grand-unified representations",
                "Minimal matter count and right-handed-neutrino extension (unchanged sentences)."),
    ],
    findings=("Revision. 'The inspected Spin(10) carrier and inclusion are axiomatic, and the bare inclusion "
              "homomorphism does not supply injectivity' is contradicted at BASE and replaced by the construction "
              "with proved injectivity. The GrandUnification and mass-gap sentences were re-checked and kept "
              "verbatim (SU(5) capstone inputs hym and f; the companion's mass gap from "
              "constructive_yang_mills_existence_axiom via yang_mills_existence_and_mass_gap_unconditional). "
              "Editorial: two missing spaces restored. YangMillsMassGap.lean added as a bound and visible source."),
)

SPECS["gut-embeddings"] = dict(
    prior_receipt=PRIOR + "math/entries/gut-embeddings.json",
    changes=[
        dict(kind="source-contradiction",
             old=("PhysProof’s SU(5) capstone includes an injective map from the quotient, while its Spin(10) "
                  "inclusion constants are only bare homomorphisms and their commuting-square equality is "
                  "axiomatized."),
             new=("PhysProof’s SU(5) capstone includes an injective map from the quotient. Its Spin(10) inclusions "
                  "are definitions, not axioms: the SU(5) map is injective, the Pati–Salam map on "
                  "SU(4)×SU(2)×SU(2) has kernel exactly the two-element sign subgroup, and the two routes from the "
                  "Standard Model group into Spin(10) agree by theorem when the Pati–Salam route uses the corrected "
                  "map <code>betaPlus</code> (<code>baez_huerta_commutative</code>; "
                  "<code>baez_huerta_commutative_axiom</code> keeps its old name but is also a proved theorem)."),
             why=("Spin10Model.lean at BASE: inclSU5_Spin10 and inclPS_Spin10 are defs, "
                  "inclSU5_Spin10_injective, inclPS_Spin10_ker and inclPS_Spin10_eq_one_iff are theorems, and the "
                  "square along betaPlus is a theorem under both names; diagonalSign ≠ 1 "
                  "(PatiSalamHyperchargeCandidate) makes the kernel exactly two elements.")),
        dict(kind="added-source",
             old="<code>PhysProof/Physics/GUT/Spin10Model.lean</code>, <a",
             new=("<code>PhysProof/Physics/GUT/Spin10Model.lean</code>, "
                  "<code>PhysProof/Physics/GUT/PatiSalamHyperchargeCandidate.lean</code>, <a"),
             why="betaPlus and the sign element are defined there; the visible reference line names it."),
    ],
    source_references=[GU, SPIN10, PSCAND, GUTS],
    sources_evidence=[
        local(GU, ["grand_unified_proof_su5", "grand_unified_proof_su5_unconditional"],
              "The SU(5) capstone's first conjunct is an injective map from the quotient by SMKernel "
              "(unchanged sentence); mass-gap inputs and the axiom-backed companion (unchanged sentence)."),
        local(SPIN10, ["inclSU5_Spin10", "inclSU5_Spin10_injective", "inclPS_Spin10", "inclPS_Spin10_ker",
                       "inclPS_Spin10_eq_one_iff", "baez_huerta_commutative_axiom", "baez_huerta_commutative"],
              "Both inclusions are defs; SU(5) injectivity; Pati–Salam kernel equal to signSubgroup, elementwise "
              "p = 1 ∨ p = diagonalSign; the square along betaPlus is a theorem under both names; no axiom "
              "declaration in the file."),
        local(PSCAND, ["betaPlus", "diagonalSign", "diagonalSign_sq", "diagonalSign_ne_one"],
              "betaPlus is the corrected Standard Model → Pati–Salam homomorphism; diagonalSign squares to 1 and "
              "is not 1, so the sign subgroup has exactly two elements."),
        carried(GUTS, "§3.1 pp 34–36; §3.2 pp 42–45; §4 commuting square of inclusions, pp 66–69",
                "Central Z6 quotient, representation restriction and SU5/Spin10/Pati–Salam inclusion distinctions "
                "(unchanged definition and the square being a standard result)."),
    ],
    findings=("Revision. 'its Spin(10) inclusion constants are only bare homomorphisms and their commuting-square "
              "equality is axiomatized' is contradicted at BASE and replaced by the constructed maps, the exact "
              "two-element Pati–Salam kernel and the square as a theorem for betaPlus, with the '_axiom' name "
              "explained. The quotient-injectivity clause, the mass-gap caveat and the right-handed-neutrino "
              "sentence are unchanged. PatiSalamHyperchargeCandidate.lean added as a bound and visible source."),
)

# --------------------------------------------------------------------------- write


def fingerprint(entry: dict) -> str:
    content = {k: entry.get(k, [] if k == "code_terms" else None)
               for k in ("id", "title", "category", "html", "aliases", "match_terms", "code_terms")}
    return hashlib.sha256(json.dumps(content, ensure_ascii=False, sort_keys=True,
                                     separators=(",", ":")).encode()).hexdigest()


def dump(obj) -> bytes:
    return (json.dumps(obj, indent=1, ensure_ascii=False) + "\n").encode()


def apply_changes(html: str, changes: list[dict]) -> str:
    for change in changes:
        n = html.count(change["old"])
        if n != 1:
            sys.exit(f"replacement source occurs {n} times (expected 1): {change['old'][:80]!r}")
        html = html.replace(change["old"], change["new"], 1)
    return html


def main() -> None:
    catalogue = {e["id"]: e for e in json.loads(base_bytes("dashboard/src/data/glossary-entries.json"))}
    (HERE / "reviews").mkdir(exist_ok=True)
    (HERE / "entries").mkdir(exist_ok=True)
    for id in IDS:
        spec = SPECS[id]
        old = catalogue[id]
        evidence_sources = spec["sources_evidence"]
        local_paths = [s["path_or_url"] for s in evidence_sources if not s["path_or_url"].startswith("https://")]
        urls = [s["path_or_url"] for s in evidence_sources if s["path_or_url"].startswith("https://")]
        primary = old["review"]["source"]  # the primary review source is kept
        review = {"date": DATE, "source_revision": BASE, "source": primary,
                  "sources": [p for p in local_paths + urls if p != primary], "scope": SCOPE}
        entry = {}
        for key in old:  # keep the BASE row's key order; unchanged reader-facing fields are copied
            if key == "html":
                entry[key] = apply_changes(old["html"], spec["changes"])
            elif key == "source_references":
                entry[key] = spec["source_references"]
            elif key == "editorial_review":
                entry[key] = {"date": DATE, "scope": EDITORIAL}
            elif key == "review":
                entry[key] = review
            else:
                entry[key] = copy.deepcopy(old[key])
        for key, value in (("source_references", spec["source_references"]),
                           ("editorial_review", {"date": DATE, "scope": EDITORIAL})):
            entry.setdefault(key, value)
        prior_path = spec["prior_receipt"]
        receipt = {"id": id, "entry": entry,
                   "evidence": {"sources": evidence_sources, "findings": spec["findings"],
                                "disposition": "corrected-and-source-reviewed",
                                "changes": spec["changes"],
                                "replaces": {"base_revision": BASE,
                                             "base_content_sha256": old["review"]["content_sha256"],
                                             "prior_receipt": old["review"]["receipt"]},
                                "verification_limit": LIMIT}}
        assert prior_path == old["review"]["receipt"]["path"], (prior_path, old["review"]["receipt"])
        receipt_bytes = dump(receipt)
        receipt_rel = f"{OUT_REL}/reviews/{id}.json"
        (HERE / "reviews" / f"{id}.json").write_bytes(receipt_bytes)
        bound = copy.deepcopy(entry)
        bound["review"] = dict(review, schema_version=2, content_sha256=fingerprint(entry),
                               receipt={"path": receipt_rel, "sha256": hashlib.sha256(receipt_bytes).hexdigest()},
                               source_snapshots=[{"path": s["path_or_url"], "sha256": s["sha256_if_local"]}
                                                 for s in evidence_sources if "sha256_if_local" in s])
        (HERE / "entries" / f"{id}.json").write_bytes(dump(bound))
        print(id, fingerprint(entry)[:12], hashlib.sha256(receipt_bytes).hexdigest()[:12],
              f"changes={len(spec['changes'])}")


if __name__ == "__main__":
    main()
