#!/usr/bin/env python3
"""Author four new glossary entry fragments and their version-2 review receipts.

Run from the worktree root:
  python3 META/glossary-new-concepts-2026-11-16/topological-groups/author-entries.py

Concepts: topological group (identity component), normal subgroup / simple group,
no small subgroups, covering map (double cover, simply connected).

Every local source is read from Git at BASE (not the working tree), its SHA-256 is
recorded, and every cited declaration is located by line in that exact content; a
missing declaration aborts the run. External URLs are recorded with the date they
were fetched in this review (2026-11-19 UTC). Outputs:

  reviews/<id>.json   authored review receipt (immutable once hashed)
  entries/<id>.json   insert-ready entry for dashboard/src/data/glossary-entries.json,
                      carrying the schema_version 2 binding to its receipt

The binding fields follow scripts/check-glossary-coverage.py (review_freshness), as in
the precedent package META/glossary-new-concepts-2026-11-15/.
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
OUT_REL = "META/glossary-new-concepts-2026-11-16/topological-groups"
BASE = "d1e7780fc2626629b561abfc788240c4de5af4c3"
DATE = "2026-11-19"
MATHLIB = "9d581dfff2e41de989072ea63abf3daf69311520"
RAW = f"https://raw.githubusercontent.com/leanprover-community/mathlib4/{MATHLIB}/"

SCOPE = ("Direct inspection of the cited local definitions, theorem statements and module headers "
         "at the recorded revision, plus the external pages fetched on 2026-11-19 for the general "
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
    """Short file names for the visible reference line (full paths stay in source_references)."""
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
CS = LG + "CompactSimple.lean"
SOC = LG + "SOConnectivity.lean"
WIKI_TOPGROUP = "https://en.wikipedia.org/wiki/Topological_group"
WIKI_NORMAL = "https://en.wikipedia.org/wiki/Normal_subgroup"
WIKI_SIMPLE = "https://en.wikipedia.org/wiki/Simple_group"
WIKI_H5 = "https://en.wikipedia.org/wiki/Hilbert%27s_fifth_problem"
WIKI_COVER = "https://en.wikipedia.org/wiki/Covering_space"
WIKI_SPIN = "https://en.wikipedia.org/wiki/Spin_group"
ML_TOPGROUP = RAW + "Mathlib/Topology/Algebra/Group/Defs.lean"
ML_SUBGROUP = RAW + "Mathlib/Topology/Algebra/Group/Subgroup.lean"
ML_SIMPLE = RAW + "Mathlib/GroupTheory/Subgroup/Simple.lean"
ML_COVER = RAW + "Mathlib/Topology/Covering/Basic.lean"

ENTRIES = []

# 1 ------------------------------------------------------------------ topological group
src = [CS, LG + "EuclideanSpin.lean", LG + "EuclideanSpinCompact.lean", LG + "EuclideanSpinConnected.lean",
       LG + "EuclideanSpinActionKernel.lean", LG + "EuclideanSpinCovering.lean", SOC,
       LG + "E8GeckCompactExponential.lean", LG + "E8GeckCompactGroupSimplicity.lean"]
ENTRIES.append(dict(
    id="topological-group",
    title="Topological group / identity component",
    category={"id": "sec-math", "title": "Mathematical foundations"},
    aliases=["topological groups", "compact group", "identity component", "connected component of the identity"],
    match_terms=["topological group", "topological groups", "compact group", "compact groups",
                 "identity component", "identity components"],
    code_terms=["IsTopologicalGroup", "connectedComponentOfOne"],
    html=(
        '<p class="entry-definition">A <strong>topological group</strong> is a <a href="#group">group</a> with a '
        'topology in which multiplication and inversion are continuous; a <strong>compact group</strong> is one '
        'whose space is compact. Its <strong>identity component</strong>, the largest connected set containing the '
        'identity, is always a closed normal subgroup. An open subgroup is automatically closed, since its '
        'complement is a union of open cosets, so a connected group has no open subgroup but itself.</p>\n'
        '<p class="entry-scope">PhysProof uses Mathlib’s <code>IsTopologicalGroup</code>. The '
        '<code>CompactSimpleLieGroup</code> interface lists it beside compactness, connectedness and the Hausdorff '
        'property as separate fields. Concrete carriers take subspace topologies: SU(n) and SO(n) from matrices '
        '(<code>instIsTopologicalGroupSU</code>), Spin(n) from its Clifford algebra '
        '(<code>spinTopologicalGroup</code>, <code>spinCompactSpace</code>; connected for n ≥ 2 by '
        '<code>spin_connected_of_two_le</code>). The compact E8 group is the identity component '
        '<code>IdentityAut</code> of an automorphism group, and its simplicity proof uses that an open subgroup is '
        'the whole group (<code>open_subgroup_eq_top</code>).</p>\n'
        + details("topological-group",
                  'Picture the rotations of a ball: you can compose and undo them, and two rotations that differ by a '
                  'tiny twist count as close. The identity component is everything you can reach from “do nothing” '
                  'by turning continuously. The picture hides that topology and algebra are separate data that must '
                  'be checked to fit, field by field. Fidelity: 75/100.') + '\n'
        '<p><strong>Example.</strong> Spin(1) has exactly two elements, 1 and −1 '
        '(<code>spin_one_two_elements</code>): a compact group that is not connected '
        '(<code>spin_one_covering_disconnected_control</code>).</p>\n'
        f'<p class="entry-references">Source review: {code(*src)}; {link(ML_TOPGROUP, "Mathlib Group/Defs.lean")}, '
        f'{link(ML_SUBGROUP, "Group/Subgroup.lean")}; {link(WIKI_TOPGROUP, "Topological group")}.</p>'
        '<p>Related: <a href="#group">group</a> · <a href="#lie-group-algebra">Lie group</a> · '
        '<a href="#compact-simple-lie-group">compact simple Lie group</a> · <a href="#manifold">manifold</a>.</p>\n'),
    source_references=src,
    sources_evidence=[
        local(CS, ["CompactSimpleLieGroup", "field:topGroup", "field:compact", "field:connected", "field:t2"],
              "The interface bundles IsTopologicalGroup, CompactSpace, ConnectedSpace and T2Space as separate fields "
              "of a Prop class on an existing group and topology."),
        local(src[1], ["Spin", "spinTopology", "spinTopologicalGroup", "spinT2Space"],
              "Spin n is a subtype of its Clifford algebra with the subspace topology; continuity of multiplication "
              "and inversion is proved, giving IsTopologicalGroup; Hausdorff by inference."),
        local(src[2], ["isCompact_spinCarrier", "spinCompactSpace"],
              "The Spin carrier is compact for every n.", header=False),
        local(src[3], ["spin_connected_of_two_le", "spin_one_not_joined_signs"],
              "Spin n is connected for n >= 2; in Spin(1) the two signs are not joined by a path."),
        local(src[4], ["spin_one_two_elements"],
              "Every element of Spin(1) is 1 or minusOne 0, and these differ.", header=False),
        local(src[5], ["spin_one_covering_disconnected_control"],
              "Spin(1) is not a connected space.", header=False),
        local(SOC, ["instIsTopologicalGroupSU", "instIsTopologicalGroupSO"],
              "SU(n) and SO(n) are topological groups in the matrix subspace topology.", header=False),
        local(src[7], ["IdentityAut", "identityAutCompact", "identityAutConnected", "identityAutTopologicalGroup"],
              "The compact E8 carrier is the subgroup Subgroup.connectedComponentOfOne of the automorphism group, "
              "compact (closed component of a compact group), connected and a topological group.", header=False),
        local(src[8], ["open_subgroup_eq_top", "normal_subgroup_dichotomy"],
              "An open subgroup of the connected identity component is the whole group (proved from clopenness), "
              "used to conclude the normal-subgroup dichotomy."),
        web(ML_TOPGROUP, "class IsTopologicalGroup docstring",
            "A topological group is a group in which multiplication and inversion are continuous."),
        web(ML_SUBGROUP, "def Subgroup.connectedComponentOfOne",
            "The connected component of 1 is a subgroup (carrier connectedComponent 1)."),
        web(WIKI_TOPGROUP, "lead; subgroups (identity component is a closed normal subgroup; open subgroups are closed)",
            "General definition; identity component closed normal; every open subgroup is closed because its "
            "complement is a union of open cosets."),
    ],
    findings=("New entry. The definition follows the fetched pages; the consequence that a connected group has no "
              "proper open subgroup is the clopen argument that open_subgroup_eq_top formalizes for IdentityAut. "
              "The match terms avoid bare 'connected component' (owned by the graph-theoretic connectivity entry) "
              "and the definition paraphrases it ('largest connected set containing the identity'). The "
              "CompactSimpleLieGroup interface requires no smooth structure; that point is left to the "
              "no-small-subgroups entry. E8GeckCompactManifold does build charts on the E8 carrier, so the entry "
              "does not claim that no carrier has a manifold structure."),
))

# 2 ------------------------------------------------------------------ normal subgroup / simple group
src = [CS, LG + "EuclideanSpinSimple.lean", SOC, LG + "E8GeckCompactGroupSimplicity.lean",
       "PhysProof/Physics/Classical/YangMillsClassical.lean"]
ENTRIES.append(dict(
    id="normal-subgroup-simple-group",
    title="Normal subgroup / quotient group / simple group",
    category={"id": "sec-math", "title": "Mathematical foundations"},
    aliases=["normal subgroups", "quotient group", "simple group", "abstractly simple group",
             "kernel of a homomorphism", "center of a group"],
    match_terms=["normal subgroup", "normal subgroups", "quotient group", "quotient groups",
                 "simple group", "simple groups"],
    code_terms=["IsSimpleGroup"],
    html=(
        '<p class="entry-definition">A subgroup N of a <a href="#group">group</a> G is <strong>normal</strong> '
        'when gNg⁻¹ = N for every g in G; exactly then the cosets of N form the <strong>quotient group</strong> '
        'G/N. Kernels of homomorphisms are normal, and every normal subgroup is one; the center, the elements '
        'commuting with all others, is normal. A <strong>simple group</strong> is a nontrivial group whose only '
        'normal subgroups are {1} and G (Mathlib’s <code>IsSimpleGroup</code>). For Lie groups “simple” usually '
        'means a weaker condition, used by the <a href="#compact-simple-lie-group">compact simple Lie group</a> '
        'entry: no proper nontrivial normal subgroup that is connected and closed. A finite center is then '
        'allowed.</p>\n'
        '<p class="entry-scope">Spin(10) shows the gap. <code>spin10_compactSimple</code> proves the '
        'connected-closed condition, yet the kernel {1, −1} of its map to SO(10) is a proper nontrivial normal '
        'subgroup (<code>spin10_kernel_nontrivial_proper_control</code>), so Spin(10) is not simple as an abstract '
        'group. Likewise SU(2) meets the interface (<code>instCompactSimpleLieGroupSU</code>) while its two-element '
        'center is a proper nontrivial normal subgroup (<code>su2_center_ne_bot_and_ne_top</code>). '
        'For PSU(n) = SU(n)/center, n ≥ 2, every normal subgroup is trivial or the whole group '
        '(<code>psu_algebraically_simple</code>); no <code>IsSimpleGroup</code> instance is stated for it. The '
        'compact E8 group has one (<code>groupSimple</code>), with trivial center (<code>center_eq_bot</code>). '
        'The classical <code>YMGaugeGroup</code> class asks for '
        '<code>IsSimpleGroup</code>, so by the SU(2) center fact it excludes SU(2), an example its docstring '
        'lists.</p>\n'
        + details("normal-subgroup-simple-group",
                  'A normal subgroup is a sub-collection of symmetries that looks the same from every vantage point, '
                  'so collapsing it to a single point leaves a smaller group behind. A simple group admits no such '
                  'collapse. The image cannot show the topological filter that the Lie-group convention adds: a '
                  'finite, scattered normal subgroup is ignored there. Fidelity: 70/100.') + '\n'
        f'<p class="entry-references">Source review: {code(*src)}; {link(ML_SIMPLE, "Mathlib Subgroup/Simple.lean")}; '
        f'{link(WIKI_NORMAL, "Normal subgroup")}, {link(WIKI_SIMPLE, "Simple group")}.</p>'
        '<p>Related: <a href="#group">group</a> · <a href="#compact-simple-lie-group">compact simple Lie group</a> '
        '· <a href="#su-n">SU(N)</a> · <a href="#spin-group-spinor">spin group</a>.</p>\n'),
    source_references=src,
    sources_evidence=[
        local(CS, ["CompactSimpleLieGroup", "field:simple"],
              "The interface's simplicity field quantifies only over normal subgroups that are closed and connected; "
              "its docstring says finite normal subgroups such as the center are allowed.", header=False),
        local(src[1], ["spin_connected_closed_normal_eq_bot_or_top", "spin10_compactSimple",
                       "spin10_kernel_nontrivial_proper_control", "spin10_kernel_not_connected_control"],
              "Spin(10) satisfies all CompactSimpleLieGroup fields; the kernel of toSpecialOrthogonal 10 is {1, "
              "minusOne 0}, neither bottom nor top, and not connected; header: 'not abstract-group simplicity'."),
        local(SOC, ["su2_center_ncard", "su2_center_ne_bot_and_ne_top", "psu_algebraically_simple",
                    "psu2_non_abelian", "instCompactSimpleLieGroupSU"],
              "The center of SU(2) has two elements and is a proper nontrivial (normal) subgroup; every normal subgroup of "
              "SU(n)/center is bottom or top for n >= 2 (psu_algebraically_simple states this dichotomy only, not the "
              "nontriviality conjunct of IsSimpleGroup; psu2_non_abelian gives PSU(2) non-abelian); SU(n) satisfies the "
              "compact-simple interface.", header=False),
        local(src[3], ["normal_subgroup_dichotomy", "groupSimple", "center_eq_bot"],
              "Every normal subgroup of the compact E8 identity component is bottom or top, with no closedness "
              "premise; IsSimpleGroup instance; trivial center."),
        local(src[4], ["YMGaugeGroup", "field:isSimple"],
              "The classical gauge-group class has the field isSimple : IsSimpleGroup G (abstract simplicity) and a "
              "docstring listing SU(2), SU(3), SO(3), G2 as examples; it has no instances at the base revision.",
              header=False),
        web(ML_SIMPLE, "class IsSimpleGroup",
            "A group is simple when it is nontrivial and every normal subgroup is bottom or top."),
        web(WIKI_NORMAL, "lead; definitions; quotient group; normal subgroups and homomorphisms; center",
            "Normal = invariant under conjugation; cosets form G/N; normal subgroups are exactly kernels of "
            "homomorphisms; subgroups of the center are normal."),
        web(WIKI_SIMPLE, "lead",
            "A simple group is a nontrivial group whose only normal subgroups are the trivial group and itself."),
    ],
    findings=("New entry. The page says abstract simplicity and the Lie-group convention differ, and anchors the "
              "difference in two proved in-tree facts (Spin(10)'s sign kernel, SU(2)'s center) rather than in "
              "prose alone. The fetched Simple group page does not discuss Lie groups; the Lie-convention sentence "
              "rests on CompactSimple.lean's simple field and the existing compact-simple-lie-group entry. "
              "Match terms avoid bare 'kernel' (Lean kernel, stochastic and integral kernels). 'simple group' is "
              "used in the corpus for unifying GUT groups such as SU(5), which are simple only in the Lie sense; "
              "the definition paragraph names both senses so the popup is not misleading there. The E8 group is the "
              "in-tree IsSimpleGroup result found by grep (IsSimpleGroup occurs as an instance only in "
              "E8GeckCompactGroupSimplicity.lean, plus the class field YMGaugeGroup.isSimple in "
              "YangMillsClassical.lean). For PSU(n) the tree proves the normal-subgroup dichotomy only "
              "(psu_algebraically_simple); the nontriviality conjunct of IsSimpleGroup has no lemma for n >= 3 "
              "(psu2_non_abelian covers n = 2), so the entry states the dichotomy and says no IsSimpleGroup instance "
              "is stated. Repair round: the first version said 'abstract simplicity is proved for PSU(n)', one "
              "conjunct more than the Lean statement; an independent verifier caught it. That field asks for abstract simplicity although the class docstring "
              "lists SU(2) and SU(3); the entry's sentence derives the exclusion of SU(2) from the bound facts "
              "su2_center_ne_bot_and_ne_top and IsSimpleGroup, and a scratch Lean check in this review "
              "(not committed) proved not YMGaugeGroup (SpecialUnitaryGroup 2) with axioms propext, "
              "Classical.choice, Quot.sound, plus a positive control that the compact E8 group inhabits the class."),
))

# 3 ------------------------------------------------------------------ no small subgroups
src = [CS, LG + "OctonionAutomorphismNSS.lean", SOC, LG + "EuclideanSpinNSS.lean", LG + "E8GeckCompactSimple.lean"]
ENTRIES.append(dict(
    id="no-small-subgroups",
    title="No small subgroups (NSS)",
    category={"id": "sec-math", "title": "Mathematical foundations"},
    aliases=["NSS", "no-small-subgroups property", "Hilbert's fifth problem", "Gleason–Montgomery–Zippin theorem"],
    match_terms=["no small subgroups", "no-small-subgroups", "NSS", "Hilbert's fifth problem"],
    code_terms=["noSmallSubgroups"],
    html=(
        '<p class="entry-definition">A <a href="#group">group</a> with a topology has <strong>no small subgroups</strong> '
        '(NSS) when some neighbourhood of the identity contains no subgroup except {1}. The circle group has NSS; '
        'the additive p-adic integers do not, since every neighbourhood of 0 contains a subgroup '
        '$p^k\\mathbb Z_p$. Gleason, Montgomery–Zippin and Yamabe showed that among locally compact groups the '
        '<a href="#lie-group-algebra">Lie groups</a> are exactly those with NSS, which answered '
        '<strong>Hilbert’s fifth problem</strong>.</p>\n'
        '<p class="entry-scope"><code>CompactSimpleLieGroup</code> has NSS as a field (<code>noSmallSubgroups</code>) '
        'in place of a smooth structure. The Gleason–Montgomery–Zippin–Yamabe theorem is not formalized in PhysProof '
        'or the pinned Mathlib, so in Lean the field supplies no smooth or Lie-group structure, although '
        'mathematically a compact Hausdorff group with NSS is a Lie group. Inside the interface, with '
        'compactness and simplicity, it gives a finite center (<code>center_finite</code>). NSS is proved for SU(n) and SO(n) through the matrix exponential '
        '(<code>SOConnectivity</code>), for any group with a faithful continuous homomorphism into a real Banach '
        'algebra (<code>noSmallSubgroups_of_faithful_hom</code>, used for octonion automorphisms and E8), and for '
        'Spin(n), whose vector action is not faithful, by also excluding −1 '
        '(<code>spin_noSmallSubgroups</code>).</p>\n'
        + details("no-small-subgroups",
                  'In a Lie group, any element close enough to the identity eventually walks away when you keep '
                  'repeating it, so no subgroup can hide inside a tiny ball. In a p-adic group whole subgroups '
                  'live arbitrarily close to the identity. The picture says nothing about the deep converse, that '
                  'this property already forces smooth structure. Fidelity: 70/100.') + '\n'
        f'<p class="entry-references">Source review: {code(*src)}; {link(WIKI_H5, "Hilbert’s fifth problem")}.</p>'
        '<p>Related: <a href="#compact-simple-lie-group">compact simple Lie group</a> · '
        '<a href="#lie-group-algebra">Lie group</a> · <a href="#manifold">manifold</a>.</p>\n'),
    source_references=src,
    sources_evidence=[
        local(CS, ["CompactSimpleLieGroup", "field:compact", "field:t2", "field:noSmallSubgroups", "center_finite"],
              "The interface also has the fields CompactSpace and T2Space, so mathematically (by the theorem cited "
              "on the fetched page) every carrier is a Lie group, although Lean derives no such structure. "
              "NSS is the interface field exists U in nhds 1, every subgroup inside U is bottom; its docstring "
              "says it replaces a former 'smooth_structure : True' placeholder and names Gleason-Yamabe; "
              "center_finite combines NSS, compactness, center_totallyDisconnected (from simplicity) and van "
              "Dantzig's theorem."),
        local(src[1], ["exists_power_neighborhood", "noSmallSubgroups_of_faithful_hom", "noSmallSubgroups"],
              "In any real Banach algebra some neighbourhood of 1 keeps no nonidentity element with all its powers; "
              "a faithful continuous homomorphism transfers NSS; octonion automorphisms have NSS."),
        local(SOC, ["matrix_noSmallSubgroups_real", "matrix_noSmallSubgroups_complex", "su_noSmallSubgroups",
                    "so_noSmallSubgroups"],
              "Section 'No-small-subgroups for matrix groups': matrix exponential local homeomorphism; SU(n) and "
              "SO(n) NSS by pullback (private lemmas used by the compact-simple instances).", header=False),
        local(src[3], ["spin_exists_power_neighborhood", "spin_noSmallSubgroups",
                       "spin_power_neighborhood_excludes_kernel_control"],
              "Spin(n) NSS for every n from a continuous, not necessarily faithful vector action plus an open set "
              "excluding Clifford value -1; header: no simplicity or covering claimed there."),
        local(src[4], ["noSmallSubgroups", "compactSimple"],
              "The compact E8 carrier earns NSS from its faithful continuous operator homomorphism and satisfies "
              "the interface."),
        web(WIKI_H5, "No small subgroups; Solution",
            "NSS definition; circle group satisfies it; additive p-adic integers do not (subgroups p^k Z_p); "
            "Gleason, Montgomery and Zippin characterized Lie groups among locally compact groups as those with no "
            "small subgroups; Yamabe's connected-group statement."),
    ],
    findings=("New entry. The definition matches the interface field verbatim in meaning (neighbourhood of 1, every "
              "subgroup inside it trivial). The converse theorem is attributed as on the fetched page (Gleason, "
              "Montgomery-Zippin, Yamabe) without a DOI or arXiv identifier. A grep of the pinned Mathlib "
              "(9d581dfff2e4) for 'small subgroup', 'NoSmallSubgroup' and 'Hilbert's fifth' finds nothing (the "
              "'Gleason' hits are a different Gleason: projective spaces and a Haar-measure write-up); a grep of "
              "PhysProof finds the theorem only named in docstrings. The center_finite sentence is phrased with "
              "its real hypotheses (compactness, simplicity) rather than NSS alone. Private matrix lemmas are cited "
              "by module name only. Repair round: the first version said the unformalized theorem means 'the field "
              "does not make a carrier a Lie group', which reads as a false mathematical claim (the interface also "
              "requires compactness and T2Space, and by the theorem the definition paragraph cites such a group is a "
              "Lie group). The scope paragraph now says the formal point, that Lean derives no smooth or Lie "
              "structure from the field, and states the mathematical fact beside it."),
))

# 4 ------------------------------------------------------------------ covering map
src = [LG + "EuclideanSpinCovering.lean", LG + "SpecialUnitarySimplyConnected.lean",
       LG + "SpecialUnitarySpinLift.lean", LG + "SpecialOrthogonalGroup.lean",
       "PhysProof/Physics/QFT/Axioms/PoincareGroup.lean",
       "PhysProof/Physics/QFT/FreeField/FockPoincareStrongContinuity.lean"]
ENTRIES.append(dict(
    id="covering-map",
    title="Covering map / double cover / simply connected",
    category={"id": "sec-math", "title": "Mathematical foundations"},
    aliases=["covering space", "double cover", "universal cover", "simply connected", "evenly covered"],
    match_terms=["covering map", "covering maps", "covering space", "covering spaces", "double cover",
                 "double covers", "universal cover", "simply connected", "simply-connected", "simple connectivity",
                 "evenly covered"],
    code_terms=["IsCoveringMap", "IsEvenlyCovered", "SimplyConnectedSpace"],
    html=(
        '<p class="entry-definition">A continuous map p : E → B is a <strong>covering map</strong> when every point '
        'of B has an open neighbourhood U that is <strong>evenly covered</strong>: p⁻¹(U) is a disjoint union of '
        'open sheets, each mapped homeomorphically onto U, so every fibre is discrete. A <strong>double '
        'cover</strong> has two sheets. A space is <strong>simply connected</strong> when it is path connected and '
        'every loop contracts to a point; a simply connected covering space is a <strong>universal cover</strong>. '
        'Maps from a simply connected, locally path-connected space lift through a covering, uniquely once one value '
        'is fixed.</p>\n'
        '<p class="entry-scope">Mathlib’s <code>IsCoveringMap</code> does not require surjectivity. '
        '<code>toSpecialOrthogonal_isCoveringMap</code> proves Spin(n) → SO(n) a covering for every n, two-sheeted '
        'for n ≥ 1 (<code>toSpecialOrthogonal_two_sheeted</code>); Spin(1) is a disconnected double cover. '
        'SU(n) is simply connected for n ≥ 1 by a two-chart van Kampen induction '
        '(<code>simplyConnected</code>); with local path connectedness, SU(n) → SO(2n) then lifts uniquely to '
        'Spin(2n) with 1 ↦ 1 (<code>existsUnique_pointedLift</code>). Simple connectivity of Spin(n), and so its role '
        'as universal cover '
        'of SO(n) for n ≥ 3, is not proved. <code>SU2_double_covers_SO3</code> is a purely algebraic statement: a '
        'surjective homomorphism with two-element kernel. For <code>PoincareCover</code>, the map '
        '<code>sl2c_to_lorentz</code> from SL(2,ℂ) to the Lorentz group is proved continuous '
        '(<code>continuous_sl2c_to_lorentz</code>), but no covering property is stated for either.</p>\n'
        + details("covering-map",
                  'A spiral staircase over a circular courtyard: from above, each spot of the courtyard has '
                  'several steps directly over it, and near any spot the staircase looks like separate flat copies. '
                  'A double cover has exactly two steps over every spot. The image hides that a covering can be '
                  'disconnected and that lifting needs the source to be simply connected. Fidelity: 70/100.') + '\n'
        f'<p class="entry-references">Source review: {code(*src)}; {link(ML_COVER, "Mathlib Covering/Basic.lean")}; '
        f'{link(WIKI_COVER, "Covering space")}, {link(WIKI_SPIN, "Spin group")}.</p>'
        '<p>Related: <a href="#spin-group-spinor">spin group</a> · <a href="#su-n">SU(N)</a> · '
        '<a href="#manifold">manifold</a> · <a href="#lie-group-algebra">Lie group</a>.</p>\n'),
    source_references=src,
    sources_evidence=[
        local(src[0], ["toSpecialOrthogonal_kernel_finite", "toSpecialOrthogonal_isQuotientCoveringMap",
                       "toSpecialOrthogonal_isCoveringMap", "toSpecialOrthogonal_fiber_ncard",
                       "toSpecialOrthogonal_two_sheeted", "toSpecialOrthogonal_zero_one_sheeted",
                       "spin_one_covering_disconnected_control", "spin10_two_sheeted_control"],
              "IsCoveringMap for every n from compactness, continuity, surjectivity and the finite sign kernel; "
              "fibres of size 2 and IsEvenlyCovered with fiber Fin 2 for 0 < n; one sheet at n = 0; Spin(1) "
              "two-sheeted but not connected; header disclaims global sections and a universal-cover theorem."),
        local(src[1], ["simplyConnected_succ", "simplyConnected"],
              "SimplyConnectedSpace (SU n) for 1 <= n by induction from SU(1) with two product charts and the "
              "two-chart van Kampen criterion; header: no simple-connectivity axiom."),
        local(src[2], ["native_simplyConnected", "existsUnique_pointedLift"],
              "Unique continuous lift of the realification SU(n) -> SO(2n) through the Spin covering, sending 1 "
              "to 1, via IsCoveringMap.existsUnique_continuousMap_lifts with simple and local path connectivity."),
        local(src[3], ["SU2_double_covers_SO3"],
              "An SU(2) -> SO(3) homomorphism that is surjective with a two-element kernel; no topology is in the "
              "statement.", header=False),
        local(src[4], ["SL2C", "sl2c_to_lorentz", "PoincareCover"],
              "SL2C is Matrix.SpecialLinearGroup (Fin 2) C, sl2c_to_lorentz is a group homomorphism and "
              "PoincareCover is the semidirect-product type; docstrings call it the universal cover, but the file "
              "contains no IsCoveringMap or SimplyConnectedSpace statement.", header=False),
        local(src[5], ["poincareCoverTopology", "continuous_sl2c_to_lorentz"],
              "PoincareCover gets the product of the spacetime and SL(2,C) matrix-subtype topologies, and "
              "sl2c_to_lorentz is proved continuous (assert_pure_kernel guard in the file); the file states no "
              "covering property."),
        web(ML_COVER, "module docstring; def IsEvenlyCovered; def IsCoveringMap",
            "Evenly covered neighbourhood with discrete fiber; covering map; f is not assumed surjective."),
        web(WIKI_COVER, "Definition; degree of a covering; lifting properties; universal covering",
            "Evenly covered neighbourhoods, sheets, discrete fibres; degree; unique lifts of homotopies and paths; "
            "a universal covering is a simply connected covering."),
        web(WIKI_SPIN, "lead; topological considerations",
            "Spin(n) is the double cover of SO(n) with kernel {1, -1}; for n > 2 it is simply connected and the "
            "universal cover of SO(n)."),
    ],
    findings=("New entry. Every PhysProof clause names its declaration; the Spin results hold for every n with the "
              "n = 0 one-sheet and n = 1 disconnected cases kept. A grep of PhysProof at the base revision finds "
              "IsCoveringMap proved only in EuclideanSpinCovering.lean (used again in the SpecialUnitary*SpinLift "
              "files) and no SimplyConnectedSpace statement for Spin, so the universal-cover sentence is stated as "
              "not proved. The lifting sentence in the definition is the hypothesis set of Mathlib's "
              "IsCoveringMap.existsUnique_continuousMap_lifts as used in SpecialUnitarySpinLift.lean; the fetched "
              "Wikipedia page states path and homotopy lifting, not this criterion. 'double cover' also names "
              "maps with no covering statement: SU2_double_covers_SO3 (two-to-one and purely algebraic, no topology "
              "in the statement) and sl2c_to_lorentz under PoincareCover (a private lemma gives the same image for A "
              "and -A, but no surjectivity or kernel-equals-{1, -1} statement exists at base; continuous by "
              "continuous_sl2c_to_lorentz in FockPoincareStrongContinuity.lean, where PoincareCover gets its "
              "product topology); the scope paragraph says no covering property is stated for either. Repair round: the first version called "
              "both 'algebraic', which an independent verifier showed is wrong for PoincareCover. Bare 'covering' "
              "and 'lift' are not match terms."),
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
        assert set(local_paths) == set(spec["source_references"]), (id, set(local_paths) ^ set(spec["source_references"]))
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
