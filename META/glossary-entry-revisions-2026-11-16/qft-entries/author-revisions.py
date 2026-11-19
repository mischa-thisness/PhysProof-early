#!/usr/bin/env python3
"""Author three revised glossary entries (wightman, cluster-expansion, forward-tube) and their
version-2 review receipts.

Run from the worktree root:
  python3 META/glossary-entry-revisions-2026-11-16/qft-entries/author-revisions.py

Each revision starts from the entry as it stands in dashboard/src/data/glossary-entries.json at
BASE (read from Git, not the working tree) and applies an explicit list of (old, new) text
replacements to its html. Every `old` must occur exactly once in the base html, or the run
aborts, so the recorded change list reproduces the new wording from the old one exactly.
Only html, source_references, editorial_review and review change; id, title, category,
aliases, match_terms and code_terms are copied unchanged.

Every local source is read from Git at BASE, its SHA-256 is recorded, and every cited
declaration is located by line in that exact content (a missing one aborts the run). External
pages are recorded with the date they were fetched in this review (2026-11-18) and, for the two
PDFs and the arXiv paper, the SHA-256 of the bytes fetched. Outputs:

  reviews/<id>.json   authored review receipt (immutable once hashed)
  entries/<id>.json   full replacement entry for dashboard/src/data/glossary-entries.json,
                      carrying the schema_version 2 binding to its receipt

The binding fields follow scripts/check-glossary-coverage.py (review_freshness).
"""
from __future__ import annotations

import copy
import hashlib
import importlib.util
import json
import re
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
WORKTREE = HERE.parents[2]
OUT_REL = "META/glossary-entry-revisions-2026-11-16/qft-entries"
BASE = "d1e7780fc2626629b561abfc788240c4de5af4c3"
DATE = "2026-11-18"
IDS = ["wightman", "cluster-expansion", "forward-tube"]

SCOPE = ("Direct inspection of the cited local definitions, theorem statements and module headers at "
         "the recorded revision, plus the external sources fetched on 2026-11-18. The review checks the "
         "glossary wording against those sources; it is not a new kernel replay, compiler run, axiom census "
         "or independent confirmation of imported dependencies. A separate single-file check of the cited "
         "declarations against main's build is recorded in the package receipt.")
EDITORIAL = ("Revision of an existing entry: text the base revision still supports kept verbatim; only "
             "sentences the current sources contradict or leave incomplete were replaced or added, each "
             "recorded with its old and new text. Definition, scope paragraphs, analogy and matching phrases "
             "re-read together for overclaim, stale status and collisions.")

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


def web(url: str, sections: str, supports: str, fetched_sha256: str | None = None) -> dict:
    row = {"path_or_url": url, "revision_or_access_date": f"Accessed {DATE} (fetched in this review)",
           "lines_or_sections": sections, "supports": supports}
    if fetched_sha256:
        row["fetched_bytes_sha256"] = fetched_sha256
    return row


_leaves: list[str] = []


def code(*paths: str) -> str:
    """Visible file names: the leaf, plus the parent when the leaf is not unique in PhysProof/ at
    BASE or the parent is the TubeDensity or HKClustering family (precedent: glossary-new-concepts)."""
    if not _leaves:
        listing = subprocess.run(["git", "-C", str(WORKTREE), "ls-tree", "-r", "--name-only", BASE, "PhysProof"],
                                 check=True, capture_output=True, text=True).stdout.split()
        _leaves.extend(path.rsplit("/", 1)[-1] for path in listing)

    def short(p: str) -> str:
        parts = p.split("/")
        keep_parent = _leaves.count(parts[-1]) != 1 or parts[-2] in ("TubeDensity", "HKClustering")
        return "/".join(parts[-2:]) if keep_parent else parts[-1]
    return ", ".join(f"<code>{short(p)}</code>" for p in paths)


def link(url: str, label: str) -> str:
    return f'<a href="{url}" target="_blank" rel="noopener">{label}</a>'


def load_checker():
    spec = importlib.util.spec_from_file_location("glossary_coverage", WORKTREE / "scripts/check-glossary-coverage.py")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


# --------------------------------------------------------------------------- shared paths and urls

AX = "PhysProof/Physics/QFT/Axioms/"
FF = "PhysProof/Physics/QFT/FreeField/"
WIGHTMAN_AX = AX + "WightmanAxioms.lean"
WFR = "PhysProof/Physics/QFT/HKClustering/WightmanFreeRealization.lean"
FSST = FF + "FreeScalarSchwartzTie.lean"
CLUSTER = "PhysProof/Physics/QFT/Constructive/ClusterExpansion.lean"
FTC = FF + "FreeScalarFutureTubeCorrelation.lean"
CPT = AX + "CPTTheorem.lean"
FTG = FF + "FreeScalarFiniteTubeGeometry.lean"
TDR = FF + "TubeDensity/Reduction.lean"
FCL = "PhysProof/Analysis/ComplexAnalysis/ForwardConeLaplace.lean"
FCLW3 = AX + "ForwardConeLaplaceW3.lean"

CLAY = "https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf"
WIKI_WIGHTMAN = "https://en.wikipedia.org/wiki/Wightman_axioms"
WIKI_TUBE = "https://en.wikipedia.org/wiki/Tube_domain"
FERPRO = "https://webspace.science.uu.nl/~ferna107/papers/ferpro07.pdf"
UELTSCHI = "https://arxiv.org/abs/math-ph/0304003"
UELTSCHI_PDF = "https://arxiv.org/pdf/math-ph/0304003"
# SHA-256 of the bytes fetched on 2026-11-18 (recorded for identity only; nothing re-fetches them).
CLAY_SHA = "3558403ca14c11e382f73a09e548222708540bfdf478cf96aa11c52d43e23e09"
FERPRO_SHA = "00d94815cba4766ad6de568da0206880adb7b48c7c7e118e3dd265a6ebf98401"
UELTSCHI_SHA = "2cc3e036af5b2a46afe95acf0b5863fe5c7d31554debb10a2a5cade4122bdbfc"

REVISIONS: list[dict] = []

# 1 ------------------------------------------------------------------ wightman
WIGHTMAN_SCOPE = (
    '<p class="entry-scope">No stored condition of the record forces a quantum field to be nonzero. '
    '<code>WightmanTie.zeroFieldTheory</code> keeps any theory’s vacuum, Poincaré representation and '
    'spectral data, takes the whole space as domain and sets every smeared field $\\phi_\\alpha(f)$ to $0$; '
    'the result is again a <code>WightmanTheory</code>. It fails <code>isNontrivial</code>, the separate '
    'predicate that some $\\phi_\\alpha(f)\\Omega$ is not a multiple of $\\Omega$ '
    '(<code>zeroFieldTheory_not_isNontrivial</code>). Built from the free scalar theory, it still satisfies '
    'the Euclidean Yukawa two-point tie and the existential Euclidean mass-gap form '
    '(<code>zeroFieldTheory_schwartzTwoPointTie</code>, <code>zeroFieldTheory_euclidean_massGap</code>), so '
    'those constrain the vacuum and Hamiltonian, not the fields; the free theory itself is nontrivial '
    '(<code>freeWightman_isNontrivial</code>).</p>')
CLAY_LINK_TAIL = "Source: https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf</a></p>"
REVISIONS.append({
    "id": "wightman",
    "changes": [
        {"where": "after the entry-definition paragraph",
         "old": "construction.</p>\n<p><a href=",
         "new": "construction.</p>\n" + WIGHTMAN_SCOPE + "\n<p><a href=",
         "reason": "Target 1 (module-review qft-hk note on this entry): the base text says the record does "
                   "not impose every cyclicity condition; WightmanFreeRealization and FreeScalarSchwartzTie now "
                   "make that concrete with a zero-field theory that keeps every stored condition, fails "
                   "isNontrivial, and still satisfies the Euclidean tie. Added; no base sentence removed."},
        {"where": "end of entry (new reference line)",
         "old": CLAY_LINK_TAIL,
         "new": CLAY_LINK_TAIL + '\n<p class="entry-references">Also reviewed: ' + code(WFR, FSST) + "; "
                + link(WIKI_WIGHTMAN, "Wightman axioms") + " (textbook list, including vacuum cyclicity).</p>",
         "reason": "Visible binding of the two new local sources, and of a fetched textbook list that states "
                   "the cyclicity condition the definition already mentions (the Clay text does not list it)."},
    ],
    "source_references": [WIGHTMAN_AX, WFR, FSST, CLAY, WIKI_WIGHTMAN],
    "review_source": WIGHTMAN_AX,
    "review_sources": [WFR, FSST, CLAY, WIKI_WIGHTMAN],
    "evidence": [
        local(WIGHTMAN_AX, ["WightmanTheory", "field:fieldMap", "field:covariance", "field:locality",
                            "WightmanTheory.hasMassGap", "WightmanTheory.isNontrivial"],
              "The record's stored fields (no field for vacuum cyclicity and none for continuity of f ↦ φ(f); "
              "fieldMap is not typed as linear or continuous in f; locality is bosonic commutation). hasMassGap "
              "is a separate spectral predicate. isNontrivial is the separate predicate ∃ α f, φ_α(f)Ω is not "
              "a multiple of Ω. The file changed since the 2026-10-11 review (c439412e → this hash) in "
              "docstrings, references and imports only; the structure fields are unchanged."),
        local(WFR, ["freeWightman", "freeWightman_isNontrivial", "zeroFieldTheory",
                    "zeroFieldTheory_not_isNontrivial"],
              "zeroFieldTheory qft (any WightmanTheory qft): commonDomain := ⊤, fieldMap := fun _ _ => 0, every "
              "other datum copied from qft (vacuum, poincareRep and its laws, vacuum_unique, energyMomentumOp, "
              "spectral measures, spectralCondition, spinRep); covariance by simp and locality by rfl. "
              "zeroFieldTheory_not_isNontrivial: it is not isNontrivial. freeWightman_isNontrivial: the free "
              "scalar theory is. Header: WightmanTheory has no field for tempered continuity of f ↦ φ(f)."),
        local(FSST, ["freeScalar_schwartzTwoPointTie", "freeWightman_euclidean_massGap",
                     "zeroFieldTheory_schwartzTwoPointTie", "zeroFieldTheory_euclidean_massGap"],
              "Header scope: SchwartzTwoPointTie constrains only the vacuum, the stored spectral measure and an "
              "existential map R, never fieldMap. zeroFieldTheory_schwartzTwoPointTie (line 632) ties "
              "yukawaSchwartzTwoPoint (2πm) to zeroFieldTheory (freeWightman m hm) and proves it not "
              "isNontrivial; zeroFieldTheory_euclidean_massGap (line 641) does the same for the existential "
              "form ∃ T, SchwartzOSMassGapHypotheses T (2πm) ∧ SchwartzTwoPointTie T _."),
        web(CLAY, "Section 3 (Quantum Fields: Hilbert space, Poincaré representation, positive energy, unique "
                  "vacuum, covariance, commuting at spacelike separation); Section 4 (mass gap defined "
                  "separately; the problem asks for a non-trivial theory)",
            "Textbook field requirements, mass gap as an additional requirement, nontriviality required by the "
            "problem statement. Cyclicity is not listed in this text (it defers to Streater–Wightman [45]).",
            CLAY_SHA),
        web(WIKI_WIGHTMAN, "Axioms W0–W3 (W1: fields as operator-valued tempered distributions; the cyclicity "
                           "condition; W0: unique invariant vacuum, spectrum in the forward cone; W2 "
                           "covariance; W3 local commutativity)",
            "The textbook list the definition paraphrases, including vacuum cyclicity."),
    ],
    "findings": (
        "Revision of an existing entry. The base definition paragraph is kept verbatim: WightmanTheory at the "
        "base revision still has no cyclicity field and no continuity field for f ↦ φ(f), and its fields are "
        "unchanged since the 2026-10-11 review (only docstrings, references and imports changed, which made "
        "that review stale by hash). Added one scope paragraph: zeroFieldTheory keeps every stored condition "
        "with all smeared fields zero, and fails isNontrivial; the Euclidean Yukawa tie and its existential "
        "mass-gap form hold for it, so they say nothing about the fields; the free theory is nontrivial. The "
        "net-realization analogue (free_net_realizes_zero_field) and the zero-energy nondegeneracy remark of "
        "the qft-hk note are not added: the work item names only the zero-field fact, and the net version "
        "would bring in Haag–Kastler material this package does not review. HaagKastler.lean is not cited."),
    "disposition": "source-reviewed",
})

# 2 ------------------------------------------------------------------ cluster-expansion
CLUSTER_SCOPE = (
    '<p class="entry-scope">Not the <a href="#clustering-of-correlations">cluster property</a>, despite the '
    'shared word. Here a cluster is a family of polymers whose incompatibility graph is connected, and the '
    'expansion is a method for computing or bounding $\\log Z$ and connected correlations. The cluster property '
    'is a property of a state: truncated correlations of two observables vanish as their separation grows. A '
    'convergent expansion with distance-weighted bounds is one standard way to prove such decay.</p>')
REVISIONS.append({
    "id": "cluster-expansion",
    "changes": [
        {"where": "after the first entry-scope paragraph, before the intuition panel",
         "old": "or a Hamiltonian mass gap.</p>\n<!--P:cluster-expansion-->",
         "new": "or a Hamiltonian mass gap.</p>\n" + CLUSTER_SCOPE + "\n<!--P:cluster-expansion-->",
         "reason": "Target 2 (module-review qft-hk note): the clustering-of-correlations entry (added "
                   "2026-11-15) links here, but this entry did not link back or state the difference, while "
                   "ClusterExpansion.lean's own header names exponential clustering as a goal. Added; no base "
                   "sentence removed."},
        {"where": "reference line",
         "old": "ferpro07.pdf</a>.</p>",
         "new": "ferpro07.pdf</a>; " + link(UELTSCHI, "Ueltschi 2004") + ".</p>",
         "reason": "Source for the sentence that a convergent expansion with distance-weighted bounds is one "
                   "standard route to decay of correlations (Theorem 3, Decay of correlations)."},
    ],
    "source_references": [CLUSTER, FERPRO, UELTSCHI],
    "review_source": CLUSTER,
    "review_sources": [FERPRO, UELTSCHI],
    "evidence": [
        local(CLUSTER, ["PolymerModel", "field:incomp_irrefl", "pressure", "cluster_expansion_convergence",
                        "polymerDistance", "cluster_expansion_exponentialDecay", "weakCoupling_massGap"],
              "Unchanged since the 2026-10-11 review (same hash). The existing scope paragraph re-checked: "
              "pressure is the finite sum of absolute activities; cluster_expansion_convergence bounds it by "
              "a finite exponential-weight sum; incompatibility is irreflexive; polymerDistance is the constant "
              "1; weakCoupling_massGap is a finite activity estimate. The header lists exponential clustering "
              "of connected correlations as a goal (lines 38, 59), which no theorem here proves; hence the "
              "need to separate the two notions."),
        web(FERPRO, "Section 1 (cluster expansions express thermodynamic potentials as power series in "
                    "activities); Section 2, equations (2.1)-(2.5) (every polymer incompatible with itself; "
                    "log Ξ expansion (2.3); clusters are families whose incompatibility graph is connected, "
                    "after (2.4)); Kotecký–Preiss condition (2.12), (2.15), with the sum including γ0",
            "Standard hard-core convention, the cluster expansion of log Z, the definition of a cluster, and "
            "the KP criterion including self-incompatibility.", FERPRO_SHA),
        web(UELTSCHI, "Abstract; Theorem 3 (Decay of correlations); Section 4.1, equations (27)-(28) "
                      "(truncated two-point correlation bounded via Theorem 3); full text read from "
                      + UELTSCHI_PDF,
            "A convergent cluster expansion, under a KP-type criterion strengthened by distance weights "
            "b and c, yields decay estimates for truncated correlation functions: one standard route from the "
            "method to the cluster property.", UELTSCHI_SHA),
    ],
    "findings": (
        "Revision of an existing entry. The definition and the existing scope paragraph are kept verbatim; "
        "ClusterExpansion.lean is byte-identical to the 2026-10-11 review and still supports them. Added a "
        "scope paragraph that links to clustering-of-correlations (link text 'cluster property', one of that "
        "entry's match terms) and states the difference: method versus property of a state, and what a "
        "'cluster' means here. The claim that a convergent expansion is one standard route to decay is "
        "supported by Ueltschi 2004, Theorem 3; it is not a claim about any PhysProof module, which the "
        "existing scope paragraph already says proves no spatial decay. No match term is added: 'cluster "
        "property' stays with clustering-of-correlations."),
    "disposition": "source-reviewed",
})

# 3 ------------------------------------------------------------------ forward-tube
FT_MEASURE = (
    "For any finite positive measure carried by the closed forward cone, <code>ForwardConeLaplace</code> proves "
    "its Fourier–Laplace transform analytic on the tube and continuous on the closed tube, with "
    "$L^1$-smeared boundary values (<code>analyticOn_coneLaplace</code>, <code>tendsto_coneLaplace_smeared</code>); "
    "no theory’s Wightman function is identified with such a transform. Both results take one variable; no "
    "general n-point analyticity is proved.")
REVISIONS.append({
    "id": "forward-tube",
    "changes": [
        {"where": "first entry-scope paragraph, last sentence",
         "old": "This covers one variable in one model; no general n-point analyticity is proved.",
         "new": FT_MEASURE,
         "reason": "Target 3 (module-review session-other note): 'one model' is no longer the whole in-tree "
                   "picture; ForwardConeLaplace proves the model-free, measure-level statement. The one-variable "
                   "limit and the no-n-point sentence are kept."},
        {"where": "second entry-scope paragraph",
         "old": "carries no analytic content.",
         "new": "carries no analytic content; neither result above retires it.",
         "reason": "Target 3: wightman_forward_tube_analyticity_axiom is still declared at the base revision; "
                   "ForwardConeLaplace's 'What is not claimed' and ForwardConeLaplaceW3's header both say it is "
                   "not retired."},
        {"where": "reference line",
         "old": "<code>TubeDensity/Reduction.lean</code>;",
         "new": "<code>TubeDensity/Reduction.lean</code>, " + code(FCL, FCLW3) + ";",
         "reason": "Visible binding of the two new local sources."},
    ],
    "source_references": [FTC, CPT, FTG, TDR, FCL, FCLW3],
    "review_source": FTC,
    "review_sources": [CPT, FTG, TDR, FCL, FCLW3, WIKI_TUBE, WIKI_WIGHTMAN],
    "evidence": [
        local(FTC, ["futureTube", "closedFutureTube", "norm_correlation_le", "differentiableOn_correlation",
                    "observableCorrelation_boundary_value"],
              "Unchanged since the 2026-11-15 review (same hash): the one-variable future tube and the "
              "free-scalar holomorphy, bound and boundary values kept verbatim in the entry."),
        local(CPT, ["WightmanForwardTubeProperty", "wightman_forward_tube_analyticity_axiom"],
              "Unchanged since 2026-11-15. The property's analytic conjunct is ∃ F analytic on the open tube "
              "with F 0 = ‖Ω‖²; the origin is outside the tube. The axiom is still declared (line 805), so it "
              "is not retired."),
        local(FTG, ["tube", "tubeSequence"],
              "Unchanged since 2026-11-15: the thin timelike tubes are real spacetime regions."),
        local(TDR, ["OneParticleTubeDensity"],
              "Unchanged since 2026-11-15: TubeDensity's tubes are tubeSequence n, real regions."),
        local(FCL, ["closedForwardCone", "forwardTube", "closedForwardTube", "coneLaplace",
                    "coneLaplace_hasFDerivAt", "continuousOn_coneLaplace_closedTube", "analyticOn_coneLaplace",
                    "tendsto_coneLaplace_smeared"],
              "For every finite measure μ with μ-a.e. support in the closed cone: complex Fréchet derivative on "
              "the open tube, analyticity in all four variables (analyticOn_coneLaplace), continuity on the "
              "closed tube, and ∫ F(x+iεη) g dν → ∫ F(x) g dν as ε → 0⁺ for η in the closed cone and g ∈ L¹(ν). "
              "Header 'What is not claimed': finite measures only, one complex 4-vector variable, L¹ (not "
              "Schwartz) boundary values, and nothing here retires wightman_forward_tube_analyticity_axiom or "
              "identifies any theory's Wightman function with such a transform."),
        local(FCLW3, ["forwardLightCone_eq_closedForwardCone", "forwardTube_eq_lorentz",
                      "analyticOn_coneLaplace_W3"],
              "The coordinate tube is literally the tube of WightmanForwardTubeProperty and the W3 spectral set "
              "is the coordinate closed cone; the headline theorems restated under the W3 hypothesis. Header: "
              "nothing here retires the axiom (no WightmanTheory's two-point function is identified with a "
              "spectral-measure transform). The header's 'proposal, not in the build' status line is stale: at "
              "BASE the file is under PhysProof/ and imported by PhysProof.lean."),
        web(WIKI_TUBE, "Definition; Hardy spaces; Tubes over cones",
            "Tube-domain notion; the future tube placed over the past null cone in the real part, with other "
            "conventions putting the cone in the imaginary part (kept in the definition's conventions clause)."),
        web(WIKI_WIGHTMAN, "W0 (spectral condition: joint energy-momentum spectrum in the forward cone)",
            "Spectral condition behind the definition's analytic-continuation sentence. The page does not "
            "discuss tubes."),
    ],
    "findings": (
        "Revision of an existing entry. Every sentence except one is kept verbatim. The sentence 'This covers "
        "one variable in one model' was made incomplete by ForwardConeLaplace (2026-11-15 landing), which proves "
        "holomorphy, analyticity, closed-tube continuity and L¹-smeared boundary values for the transform of "
        "any finite positive measure carried by the closed forward cone, with no identification with a Wightman "
        "function; it is replaced by one sentence saying so, keeping the one-variable and no-n-point limits. The "
        "degenerate-axiom sentence gains 'neither result above retires it' (the axiom is still declared at BASE). "
        "ForwardConeLaplaceW3 is bound because it is where the literal tube of WightmanForwardTubeProperty is "
        "identified; a later edit there that identifies a Wightman function would mark this review stale."),
    "disposition": "corrected-and-source-reviewed",
})


# --------------------------------------------------------------------------- build


def main() -> int:
    cov = load_checker()
    base_entries = {e["id"]: e for e in json.loads(base_bytes("dashboard/src/data/glossary-entries.json"))}
    (HERE / "entries").mkdir(exist_ok=True)
    (HERE / "reviews").mkdir(exist_ok=True)
    for rev in REVISIONS:
        old = base_entries[rev["id"]]
        html = old["html"]
        for change in rev["changes"]:
            if html.count(change["old"]) != 1:
                sys.exit(f"{rev['id']}: change anchor occurs {html.count(change['old'])} times: {change['old']!r}")
            html = html.replace(change["old"], change["new"], 1)
        entry = copy.deepcopy(old)
        entry["html"] = html
        entry["source_references"] = rev["source_references"]
        entry["editorial_review"] = {"date": DATE, "scope": EDITORIAL}
        review_meta = {"date": DATE, "source_revision": BASE, "source": rev["review_source"],
                       "sources": rev["review_sources"], "scope": SCOPE}
        entry["review"] = copy.deepcopy(review_meta)
        authored_entry = copy.deepcopy(entry)
        receipt = {
            "id": rev["id"],
            "entry": authored_entry,
            "evidence": {
                "sources": rev["evidence"],
                "findings": rev["findings"],
                "disposition": rev["disposition"],
                "base_entry_sha256": hashlib.sha256(json.dumps(old, ensure_ascii=False, sort_keys=True,
                                                               separators=(",", ":")).encode()).hexdigest(),
                "base_content_sha256": cov.entry_fingerprint(old),
                "changes": rev["changes"],
                "verification_limit": "Source inspection at BASE, plus fetched external pages. Not a kernel "
                                      "replay, axiom census, experiment, or proof of empirical premises.",
            },
        }
        receipt_rel = f"{OUT_REL}/reviews/{rev['id']}.json"
        receipt_bytes = (json.dumps(receipt, indent=1, ensure_ascii=False) + "\n").encode()
        (WORKTREE / receipt_rel).write_bytes(receipt_bytes)
        snapshots = [{"path": s["path_or_url"], "sha256": s["sha256_if_local"]}
                     for s in rev["evidence"] if not s["path_or_url"].startswith("https://")]
        entry["review"].update({
            "schema_version": 2,
            "content_sha256": cov.entry_fingerprint(entry),
            "receipt": {"path": receipt_rel, "sha256": hashlib.sha256(receipt_bytes).hexdigest()},
            "source_snapshots": snapshots,
        })
        (HERE / "entries" / f"{rev['id']}.json").write_text(json.dumps(entry, indent=1, ensure_ascii=False) + "\n")
        print(rev["id"], entry["review"]["content_sha256"][:12], entry["review"]["receipt"]["sha256"][:12])
    return 0


if __name__ == "__main__":
    sys.exit(main())
