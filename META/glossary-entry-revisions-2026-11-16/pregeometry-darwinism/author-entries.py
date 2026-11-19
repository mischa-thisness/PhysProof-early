#!/usr/bin/env python3
"""Revise six existing glossary entries (pregeometry and quantum Darwinism) and author
their version-2 review receipts.

Run from the worktree root:
  python3 META/glossary-entry-revisions-2026-11-16/pregeometry-darwinism/author-entries.py

Every entry starts from its exact BASE row in dashboard/src/data/glossary-entries.json
(read from Git, not the working tree). The new html is produced ONLY by applying the
change log below, each change an (old, new) substring pair whose old text must occur
exactly once at the moment it is applied; nothing else in the row is edited except
source_references, editorial_review and review. Every local source is read from Git at
BASE, its SHA-256 recorded, and every cited declaration located by line in that exact
content; a missing declaration aborts the run. External URLs are carried forward from
the 2026-10-11 receipts with their original access date and are not re-fetched.

Outputs:
  reviews/<id>.json   authored review receipt (immutable once hashed)
  entries/<id>.json   replacement row for dashboard/src/data/glossary-entries.json,
                      carrying the schema_version 2 binding to its receipt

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
WORKTREE = HERE.parent.parent.parent
OUT_REL = "META/glossary-entry-revisions-2026-11-16/pregeometry-darwinism"
BASE = "d1e7780fc2626629b561abfc788240c4de5af4c3"
DATE = "2026-11-18"
CARRIED = "2026-10-11"
SRHT = "https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/{rev}/item/{path}"
IDS = ["myrheim-meyer-dimension", "sprinkling", "tensor-network", "quantum-discord",
       "spectrum-broadcast-structure", "holographic-entropy"]

SCOPE = ("Direct inspection, at the recorded Git revision, of the cited local definitions, theorem "
         "statements, docstrings and module headers for every PhysProof-scope sentence of the entry, "
         "changed or unchanged, plus a scratch #print axioms census of each declaration the entry calls "
         "proved or placeholder, elaborated against the main checkout's build of that revision. External "
         "citations are carried forward from the 2026-10-11 receipts with their original access date; the "
         "general-concept sentences they support are unchanged. This is not a kernel replay of the sources, "
         "an axiom census of the whole project or independent confirmation of imported dependencies.")
EDITORIAL = ("Revision of an existing entry: sentences that the source at the recorded revision contradicts "
             "were replaced, and statements of separately proved finite constructions were added beside the "
             "unchanged placeholder admissions; every change is listed with old and new text in the receipt. "
             "Definition, scope, analogy and matching phrases were re-read together for overclaim, stale "
             "status and scope drift. Id, title, category, aliases and match terms are unchanged.")
LIMIT = ("Source inspection at the recorded Git revision and a scratch axiom census of the cited "
         "declarations; not a fresh kernel replay of the sources, a whole-project axiom census, an "
         "experimental replication or a proof of empirical premises.")

# --------------------------------------------------------------------------- sources

_cache: dict[str, bytes] = {}


def base_bytes(path: str) -> bytes:
    if path not in _cache:
        _cache[path] = subprocess.run(["git", "-C", str(WORKTREE), "show", f"{BASE}:{path}"],
                                      check=True, capture_output=True).stdout
    return _cache[path]


DECL = (r"^[ \t]*(?:@\[[^\]]*\][ \t]*)?(?:(?:private|protected|noncomputable|unsafe|partial)[ \t]+)*"
        r"(?:theorem|lemma|def|abbrev|structure|instance|class|axiom|inductive|opaque)[ \t]+"
        r"(?:[\w.']+\.)?{name}(?![\w'])")


def locate(path: str, name: str) -> int:
    """1-based line of a declaration in the BASE file; `text:<s>` locates a literal line."""
    text = base_bytes(path).decode()
    if name.startswith("text:"):
        pattern = r"^.*" + re.escape(name[5:])
    else:
        pattern = DECL.format(name=re.escape(name))
    m = re.search(pattern, text, re.M)
    if not m:
        sys.exit(f"declaration not found at {BASE[:9]}: {path} :: {name}")
    return text.count("\n", 0, m.start()) + 1


def local(path: str, names: list[str], supports: str, header: bool = True) -> dict:
    data = base_bytes(path)
    parts = ["module header"] if header else []
    parts += [f"{n.removeprefix('text:')} (line {locate(path, n)})" for n in names]
    return {"path_or_url": path,
            "sha256_if_local": hashlib.sha256(data).hexdigest(),
            "revision_or_access_date": f"Git revision {BASE}",
            "lines_or_sections": "; ".join(parts),
            "supports": supports}


def carried(url: str, sections: str, supports: str) -> dict:
    return {"path_or_url": url,
            "revision_or_access_date": (f"Accessed {CARRIED} (carried forward from the {CARRIED} receipt; "
                                        "not re-fetched in this revision)"),
            "lines_or_sections": sections, "supports": supports}


PG = "PhysProof/Foundations/Pregeometry/"
QD = "PhysProof/Foundations/QuantumDarwinism/"
FF = "PhysProof/Physics/QFT/FreeField/"
SPRINKLING = PG + "Sprinkling.lean"
MMDC = PG + "MyrheimMeyerDimensionConsistency.lean"
MMP = PG + "MyrheimMeyerPoisson.lean"
TN = PG + "TensorNetwork.lean"
FQPT = PG + "FourQutritPerfectTensor.lean"
TPTC = PG + "TwoPerfectTensorContraction.lean"
TQBE = PG + "ThreeQutritBulkEntropy.lean"
SB = QD + "SpectrumBroadcast.lean"
FQPD = QD + "FiniteQuantumProjectiveDiscord.lean"
SBPD = QD + "SpectrumBroadcastPointerDephasing.lean"
SBCP = QD + "SpectrumBroadcastCommonPointer.lean"
HOLO = "PhysProof/Targets/HolographicEntropy.lean"
SURYA = "https://arxiv.org/html/1903.11544"


def code(path: str) -> str:
    return f"<code>{path}</code>"


# --------------------------------------------------------------------------- change logs
# kind: source-contradiction (BASE wording the source now contradicts), added-source (a
# separately proved construction named beside unchanged wording), reference-line (visible
# source list), editorial (typography only).

MM_SCOPE_NEW = (
    "PhysProof’s generic-dimension statement <code>MyrheimMeyerDimensionHolds</code> remains an opaque "
    "placeholder asserted by axiom. The 1+1-dimensional <code>myrheimMeyer_2d</code> is instead a proved concrete "
    "statement for every nondegenerate causal diamond: comparable-pair probability 1/2, mean ordering fraction "
    "1/2 for N ≥ 2 iid uniform points, mean related-pair count r²/4 for a Poisson sample of mean size r, and "
    "mean fraction 1/2 given at least two points but below 1/2 unconditionally.</p>\n"
    "<p class=\"entry-scope\">The implemented <code>estimate</code> clips a positive observed R/N² at 1/4 before "
    "inverting the Gamma formula, so it never reports d &lt; 2; a nonpositive ratio returns no estimate. Along an "
    "iid uniform stream of points in a 2D diamond, its estimates converge almost surely to 2 "
    "(<code>ae_dimension_consistency</code>). No sampling law for the ordering fraction, and no estimator "
    "consistency, is proved for d &gt; 2. Fluctuations and manifold assumptions remain essential.</p>")

SPRINKLING_NEW = (
    "\n<p class=\"entry-scope\">Actual Poisson constructions are separate. The finite-volume sample of the "
    "PoissonSpatial modules draws a Poisson number of iid positions from a probability law: each measurable "
    "region’s count is Poisson, counts in finitely many disjoint regions are independent, and positions are "
    "almost surely distinct for an atomless law. On four-dimensional Minkowski coordinates, the PoissonMinkowski "
    "modules build a locally finite Poisson random measure with mean count density times four-volume on every "
    "measurable region and a law invariant under the restricted Poincaré group; its points are almost surely "
    "distinct, and for every sample the retained points form a countable locally finite causal set. Neither "
    "instantiates the finite Sprinkling record; curved manifolds and a probability law on abstract causal sets "
    "are not covered.</p>")

TN_NEW = (
    "\n<p class=\"entry-scope\">Explicit finite tensors are built separately. <code>FourQutritPerfectTensor</code> "
    "is the four-qutrit state with amplitude 1/3 on the nine words (i, j, i+j, i+2j) over ℤ/3: every two-site "
    "marginal is maximally mixed and each balanced flattening, rescaled by 3, is unitary. "
    "<code>TwoPerfectTensorContraction</code> contracts two copies along one qutrit bond into a normalized "
    "six-qutrit boundary state; for two specified boundary regions its entropy, computed from actual partial "
    "traces, equals the graph min-cut times log 3. Neither builds a <code>HaPPYCode</code> or discharges "
    "<code>IsPerfectHaPPY</code>, and they prove no tiling or general network theorem.</p>")

QD_NEW = (
    "\n<p class=\"entry-scope\">The separate <code>projectiveDiscord</code> (FiniteQuantumProjectiveDiscord.lean) "
    "is the optimized one-sided quantity for finite density matrices: mutual information minus the largest "
    "mutual information that survives a complete rank-one projective measurement of the first factor, the "
    "optimum over all unitary bases being attained. It lies between zero and the mutual information, vanishes "
    "on product states and on states classical on the measured factor, and equals log 2 (natural log) for a "
    "Bell pair. General POVMs are not optimized over, and the original proxy is unchanged.</p>")

QD_LINK = ("\n<p><a href=\"" + SRHT.format(rev=BASE, path=FQPD) + "\" rel=\"noopener\" target=\"_blank\">"
           "Source: " + FQPD + "</a></p>")

SBS_NEW = (
    "\n<p class=\"entry-scope\">PhysProof’s <code>SpectrumBroadcastStructure</code> record stores pointer states, "
    "weights and orthogonal fragment records but no joint state, and <code>sbs_characterization</code> only "
    "returns its orthogonality field. Separate finite modules treat three fragments in a fixed pointer basis: a "
    "state has this form there (<code>FixedPointerSBS3</code>) exactly when it has no pointer coherence, each "
    "fragment’s records carry the full pointer information, and the pointer-conditioned fragments have zero total "
    "correlation (<code>arbitrary_state_sbs_iff</code>). Under saturated local records, a trace-distance bound "
    "to an explicit SBS state and a criterion for SBS in some basis (<code>exists_basis_sbs_iff</code>) follow; "
    "a GHZ-type state has perfect local records but no SBS in any basis. The Le–Olaya-Castro approximate "
    "converse remains the opaque placeholder <code>StrongQDImpliesApproxSBS</code>, asserted by axiom.</p>")

HOLO_NEW = (
    "\n<p class=\"entry-scope\">Separate finite qutrit codes compute boundary entropies from actual partial "
    "traces and prove they equal minimal cut costs on small fixed graphs: two contracted four-qutrit perfect "
    "tensors for two boundary regions (<code>two_cut_entropy_identity</code>), and a three-qutrit code whose cut "
    "cost adds the logical state’s entropy when the cut encloses the bulk vertex, for all eight boundary regions "
    "(<code>entropy_eq_min_generalizedCost</code>). These are finite instances, not a general RT theorem.</p>")


def refs(old_tail: str, *paths: str) -> tuple[str, str]:
    return old_tail, old_tail.replace("</code>", "</code>, " + ", ".join(code(p) for p in paths), 1)


SPECS: dict[str, dict] = {}

# ---- myrheim-meyer-dimension
o, n = refs(f"Source review: {code(SPRINKLING)}", MMDC, MMP)
SPECS["myrheim-meyer-dimension"] = dict(
    changes=[
        dict(kind="source-contradiction",
             old=("PhysProof’s two named dimension results are opaque placeholder axioms, with no implemented "
                  "estimator or convergence statement in their types. Fluctuations and manifold assumptions "
                  "remain essential.</p>"),
             new=MM_SCOPE_NEW,
             reason=("At BASE only MyrheimMeyerDimensionHolds is opaque with an axiom; MyrheimMeyer2dHolds is a "
                     "def proved by MyrheimMeyer2dHolds.placeholder (a theorem), and estimate plus its almost-sure "
                     "2D consistency are implemented in MyrheimMeyerDimensionConsistency.lean.")),
        dict(kind="reference-line", old=o, new=n,
             reason="Names the two sources of the new sentences in the visible source line."),
    ],
    sources=[
        local(SPRINKLING, ["MyrheimMeyerDimensionHolds", "MyrheimMeyerDimensionHolds.placeholder",
                           "myrheimMeyerDimension", "MyrheimMeyer2dHolds", "MyrheimMeyer2dHolds.placeholder",
                           "myrheimMeyer_2d", "myrheimMeyer_2d_finite_poisson_bias"],
              "MyrheimMeyerDimensionHolds is opaque and asserted by axiom MyrheimMeyerDimensionHolds.placeholder "
              "(census: myrheimMeyerDimension depends on that axiom). MyrheimMeyer2dHolds is a concrete def over "
              "every Diamond: comparable-pair probability 1/2, mean causalFraction 1/2 under iidLaw n for n ≥ 2, "
              "mean pairCount r²/4 and mean fraction (1-exp(-r)(1+r))/2 under poissonLaw D r, and conditional "
              "mean 1/2 given at least two points for r > 0; it is proved (census: propext, Classical.choice, "
              "Quot.sound). The unconditional mean is strictly below 1/2 for every r."),
        local(MMDC, ["estimate", "estimate_none_iff", "estimate_some_iff", "estimate_above_cap",
                     "ae_dimension_consistency", "ae_eventually_estimate_exists"],
              "estimate r is none iff r ≤ 0, and some d iff 0 < r, 2 ≤ d and ratio d = min r (1/4): values above "
              "1/4 are clipped to d = 2, so no estimate is below 2. ae_dimension_consistency: under placementLaw "
              "D.law (an iid uniform stream in a 2D diamond), almost surely every ε has eventually an estimate of "
              "prefixCount n ω / n² within ε of 2. The module header states only the 2D endpoint is linked to "
              "actual sprinkling statistics."),
        local(PG + "MyrheimMeyerGammaRatio.lean", ["ratio", "ratio_two", "ratio_strictAnti", "ratio_image"],
              "ratio d = Γ(d+1)Γ(d/2)/(4Γ(3d/2)) in the directed-pair over squared-count convention; ratio 2 = 1/4; "
              "strictly decreasing on [2, ∞) with image (0, 1/4]. Header: the formula alone does not establish "
              "higher-dimensional sprinkling statistics."),
        local(PG + "MyrheimMeyerStrongLaw.lean", ["prefixCount", "ae_normalized_count_tendsto"],
              "prefixCount n ω is the raw directed causal pair count of the first n points (R); R/n² → 1/4 almost "
              "surely under the iid placement law."),
        local(PG + "MyrheimMeyerDiamondTransport.lean", ["Diamond", "law_uniform", "iidLaw",
                                                         "expected_causalFraction"],
              "Diamond is an arbitrary nondegenerate 1+1 Alexandrov interval; law is normalized ambient volume "
              "(uniform); iidLaw n is its n-fold product; mean causalFraction is 1/2 for n ≥ 2."),
        local(MMP, ["poissonLaw", "pairCount", "expected_pairCount", "expected_fraction",
                    "expected_fraction_conditioned", "unconditional_fraction_lt_half"],
              "poissonLaw D r is spatialLaw r D.law (Poisson(r) many iid uniform points); expected pairCount r²/4; "
              "unconditional mean fraction (1-exp(-r)(1+r))/2 < 1/2; conditional on at least two points, 1/2."),
        local(PG + "PoissonSpatial.lean", ["placementLaw", "spatialLaw"],
              "placementLaw μ is the infinite iid product of μ (the 'iid uniform stream' when μ = D.law).",
              header=False),
        carried(SURYA, "Sections 3 and 4.1, equations 14–18",
                "Comparable-pair ordering fraction and the Myrheim–Meyer normalization (general-concept sentences, "
                "unchanged)."),
    ],
    findings=(
        "Revision. Contradicted at BASE: 'PhysProof’s two named dimension results are opaque placeholder axioms, "
        "with no implemented estimator or convergence statement in their types.' Since commit dc418fc7a "
        "(2026-10-27, 'Refine 2D Myrheim-Meyer axiom to approved concrete diamond statistics') "
        "MyrheimMeyer2dHolds is a concrete def and MyrheimMeyer2dHolds.placeholder a pure-kernel theorem "
        "(PhysProof/Axioms/LiveAxiomInventory.lean lists it among retired frontier items); only "
        "MyrheimMeyerDimensionHolds remains opaque with its axiom, and the entry now says exactly that, with no "
        "project-wide axiom count. The estimator sentence follows estimate_some_iff (clipping at 1/4, so d ≥ 2) "
        "and ae_dimension_consistency (iid stream, d = 2 only). 'No sampling law for the ordering fraction, and no "
        "estimator consistency, is proved for d > 2' rests on a BASE git grep for causalFraction, prefixFraction "
        "and ordering-fraction: hits are the 2D MyrheimMeyer* modules, Sprinkling.lean and the two "
        "Validation/QuantumGravity MyrheimMeyer tests, which evaluate closed-form ratio values (their own PLAIN "
        "text: not the sprinkling-to-ratio derivation). The 4D PoissonMinkowski expected diamond count is a "
        "count statistic, not an ordering fraction, so the sentence is not widened to all sampling statistics. Unchanged and re-checked: the E[R]/E[N]² normalization and the values "
        "1/4 and 1/2 (ratio_two; Sprinkling.lean docstring), the analogy and the match terms."),
)

# ---- sprinkling
o, n = refs(f"Source review: {code(SPRINKLING)}", PG + "PoissonSpatial.lean",
            FF + "PoissonMinkowskiPoincareLaw.lean", FF + "PoissonMinkowskiCausalSet.lean")
SPECS["sprinkling"] = dict(
    changes=[
        dict(kind="added-source",
             old="the expected-count claim remains an opaque placeholder.</p>",
             new="the expected-count claim remains an opaque placeholder.</p>" + SPRINKLING_NEW,
             reason=("The unchanged scope paragraph correctly describes the finite Sprinkling record, but read as "
                     "a whole the entry implied that PhysProof has no Poisson law at all; two separate actual "
                     "Poisson constructions exist at BASE.")),
        dict(kind="reference-line", old=o, new=n,
             reason="Names representative sources of the new paragraph in the visible source line."),
    ],
    sources=[
        local(SPRINKLING, ["Sprinkling", "SprinklingExpectedCountHolds", "SprinklingExpectedCountHolds.placeholder",
                           "sprinklingExpectedCount", "sprinklingLocallyFinite"],
              "Unchanged sentences re-checked: Sprinkling is a finite (Fintype) point type with an injective "
              "embedding and density_pos, no probability measure; order properties come from the embedding; "
              "SprinklingExpectedCountHolds is opaque and asserted by axiom (census: sprinklingExpectedCount depends "
              "on SprinklingExpectedCountHolds.placeholder)."),
        local(PG + "PoissonSpatial.lean", ["placementLaw", "spatialLaw", "countIn", "expected_count"],
              "spatialLaw r μ: Poisson(r) sample size independent of an iid position sequence with probability law "
              "μ, retaining the first N positions with multiplicity; regional mean r·μ(A). Header: no "
              "infinite-spacetime process or Lorentz covariance in this file."),
        local(PG + "PoissonSpatialLaw.lean", ["countIn_law"],
              "The count in every measurable region has the Poisson law of intensity r·μ(A)."),
        local(PG + "PoissonSpatialFiniteIndependence.lean", ["countIn_iIndepFun_of_pairwise_disjoint"],
              "Counts in any finite family of pairwise-disjoint measurable regions are mutually independent."),
        local(PG + "PoissonSpatialNoncollision.lean", ["spatialLaw_ae_noCollisions"],
              "With null singletons (atomless law) and a measurable diagonal, retained positions are almost surely "
              "distinct."),
        local(FF + "PoissonMinkowskiLocallyFinite.lean", ["Spacetime", "samplingLaw", "sampleMeasure_isLocallyFinite",
                                                          "countingMeasureLaw"],
              "Spacetime is four-dimensional coordinate space; independent finite-volume Poisson samples on radial "
              "shells are summed into a random counting measure on all of it, locally finite for every sample."),
        local(FF + "PoissonMinkowskiFirstMoment.lean", ["expected_mass"],
              "Expected mass equals density times four-volume on every measurable region, infinite volumes included "
              "(extended nonnegative values)."),
        local(FF + "PoissonMinkowskiFiniteVolumeLaw.lean", ["finiteVolume_count_law", "finiteVolume_counts_iIndepFun"],
              "Every measurable finite-volume region has a Poisson count of mean density times volume; finitely "
              "many disjoint such regions have independent counts (the Poisson random-measure property)."),
        local(FF + "PoissonMinkowskiLorentzLaw.lean", ["countingMeasureLaw_lorentz"],
              "The whole-spacetime law of the random measure is invariant under the restricted Lorentz group."),
        local(FF + "PoissonMinkowskiPoincareLaw.lean", ["countingMeasureLaw_poincare"],
              "The law is invariant under every element of PoincareGroup, defined in "
              "Physics/QFT/Axioms/PoincareGroup.lean as MinkowskiSpace × RestrictedLorentzGroup."),
        local(FF + "PoissonMinkowskiSimplicity.lean", ["samplingLaw_ae_simple"],
              "Almost surely every singleton has mass at most one (distinct points), simultaneously for all points."),
        local(FF + "PoissonMinkowskiCausalSet.lean", ["retainedCausalSet", "retained_Icc_finite"],
              "For every sample the retained locations carry a Pregeometry.CausalSet instance (countable, locally "
              "finite causal order). Header: no measurable space or probability law on abstract causal sets is "
              "constructed."),
        carried(SURYA, "Sections 3 and 4.1, equations 14–18",
                "Poisson embedding at density ρ with mean count ρV (general-concept sentence, unchanged)."),
    ],
    findings=(
        "Revision (scope drift). The BASE scope paragraph is kept verbatim: it is true of the finite Sprinkling "
        "record, and the expected-count placeholder is unchanged. A paragraph is added for the two actual Poisson "
        "constructions. The scouts' proposed wording said the finite-volume construction still lacks infinite "
        "volume and Lorentz covariance; a BASE grep for 'Poisson' found the PhysProof/Physics/QFT/FreeField/"
        "PoissonMinkowski* family, which constructs a locally finite Poisson random measure on all of "
        "four-dimensional Minkowski coordinates with restricted-Poincaré-invariant law, almost-sure simplicity and "
        "a causal-set instance for every sample, so that wording would have been false and is not used. Neither "
        "family builds a Sprinkling value (grep: no 'Sprinkling' term in their declarations; the Minkowski sample is "
        "infinite while the record is finite). Curved manifolds and a law on abstract causal sets are stated as "
        "not covered by these constructions, per the module headers, without a project-wide negative claim."),
)

# ---- tensor-network
o, n = refs(f"Source review: {code(TN)}", FQPT, TPTC)
SPECS["tensor-network"] = dict(
    changes=[
        dict(kind="added-source",
             old="These structures alone do not derive a physical spacetime geometry or an entanglement-area law.</p>",
             new=("These structures alone do not derive a physical spacetime geometry or an entanglement-area "
                  "law.</p>") + TN_NEW,
             reason=("The unchanged paragraph is true of the TensorNetwork and HaPPYCode records, but the entry "
                     "read as if PhysProof had no explicit tensor or contraction; FourQutritPerfectTensor and "
                     "TwoPerfectTensorContraction construct both.")),
        dict(kind="reference-line", old=o, new=n,
             reason="Names the two sources of the new paragraph in the visible source line."),
    ],
    sources=[
        local(TN, ["TensorNetwork", "HaPPYCode", "IsPerfectHaPPY", "IsPerfectHaPPY.placeholder",
                   "HaPPYCode.holographicEntropy"],
              "Unchanged sentences re-checked: TensorNetwork holds a SimpleGraph and symmetric bond dimensions only; "
              "HaPPYCode's isPerfect field is the opaque IsPerfectHaPPY, supplied by axiom (census: trivialHaPPYCode "
              "depends on IsPerfectHaPPY.placeholder); holographicEntropy uses a supplied cut size. A BASE grep finds "
              "HaPPYCode and IsPerfectHaPPY only here and in PhysProof/Axioms/MathLibDebt.lean."),
        local(FQPT, ["state", "state_amplitude", "all_balanced_marginals", "scaledFlattening_unitary"],
              "state is the pure four-qutrit state with amplitude 1/3 exactly when c = a+b and d = a+2b over ZMod 3; "
              "for each of the cuts AB|CD, AC|BD, AD|BC both two-site marginals are uniform (all six pairs); each "
              "balanced flattening times 3 is unitary. Header: no network contraction, HaPPY tiling or opaque "
              "tensor-network proposition is asserted; the file does not import TensorNetwork.lean."),
        local(TPTC, ["raw", "boundaryKet", "minCut", "two_cut_entropy_identity"],
              "raw sums over one shared qutrit index of two copies; boundaryKet rescales by √3 to a normalized "
              "six-qutrit ket; two_cut_entropy_identity equates the von Neumann entropies of two specified regions "
              "with minCut × log 3 on the explicit 8-vertex graph. Header: only these two regions; no arbitrary "
              "network statement."),
        carried("https://arxiv.org/abs/1306.2164", "Abstract and tensor-network introduction",
                "Tensor-network representation by contracting shared indices (general-concept sentences, unchanged)."),
    ],
    findings=(
        "Revision (scope drift). The BASE review was still bound at BASE (TensorNetwork.lean is unchanged since "
        "1b243a5), so this replaces a fresh review rather than a stale one; the motive is the scope drift recorded "
        "in META/glossary-module-review-2026-11-15/foundations.json (entry_scope_drift). The BASE paragraph is kept "
        "verbatim because it is still true of the TensorNetwork and HaPPYCode records; the new paragraph names the "
        "explicit finite tensors and states that they neither build a HaPPYCode nor discharge IsPerfectHaPPY. "
        "Purity of the cited results is from the census (propext, Classical.choice, Quot.sound)."),
)

# ---- quantum-discord
SPECS["quantum-discord"] = dict(
    changes=[
        dict(kind="source-contradiction",
             old="PhysProof’s current quantumDiscord is a different proxy",
             new="PhysProof’s original quantumDiscord is a different proxy",
             reason=("'current' implied it is the only discord in PhysProof; FiniteQuantumProjectiveDiscord.lean now "
                     "defines the optimized projectiveDiscord. 'original' is the word the new module's header uses "
                     "for the unchanged interface.")),
        dict(kind="added-source",
             old="does not by itself establish a spectrum broadcast structure.</p>",
             new="does not by itself establish a spectrum broadcast structure.</p>" + QD_NEW,
             reason="Names the optimized projective discord and its scope limit (projective, first factor)."),
        dict(kind="reference-line",
             old="Source: https://arxiv.org/html/quant-ph/0105072v3</a></p>",
             new="Source: https://arxiv.org/html/quant-ph/0105072v3</a></p>" + QD_LINK,
             reason=("Adds a source link in the entry's existing link style, pinned to BASE, which "
                     "sourcehut/main contains.")),
    ],
    sources=[
        local(SB, ["classicalCorrelation", "quantumDiscord", "quantumDiscord_nonneg"],
              "Unchanged sentence re-checked: classicalCorrelation is an sSup over values bounded by the joint "
              "entropy, and quantumDiscord subtracts it from the joint entropy, with no conditional-entropy "
              "optimization. Between 1b243a5 (the linked revision) and BASE the file changed only in one import "
              "line and its REFERENCES block, so the pinned link shows the same definitions."),
        local(FQPD, ["projectiveInformation", "projectiveClassicalCorrelation", "projectiveDiscord",
                     "exists_optimal_basis", "correlation_attained", "discord_bounds", "product_control",
                     "cq_zero_discord", "bell_all_bases_control"],
              "projectiveInformation ρ U is the mutual information after dephasing the first factor in the basis U; "
              "projectiveDiscord = qMutualInfo − sup over all unitaries, the sup attained (compact unitary group); "
              "0 ≤ projectiveDiscord ≤ qMutualInfo; zero on products and on cq states classical on the first factor; "
              "log 2 for the Bell density. Header: complete rank-one projective measurements on the first factor, "
              "not arbitrary POVMs; natural logarithms."),
        carried("https://arxiv.org/html/quant-ph/0105072v3", "Equations 7–12 and minimization paragraph",
                "Standard one-sided measurement-optimized discord (general-concept sentence, unchanged)."),
    ],
    findings=(
        "Revision. One word changed in the definition paragraph ('current' to 'original'), because a second, "
        "optimized discord now exists at BASE; the proxy warning is otherwise verbatim. A scope paragraph names "
        "projectiveDiscord and its limits, and a source link to its module is added. Observation not acted on: the "
        "SpectrumBroadcast.lean audit note (2026-08-06) says the original quantumDiscord equals zero for every "
        "state; the entry's existing wording does not contradict that, so it is left for a later editorial pass "
        "rather than added here. No in-tree POVM-optimized discord was found (grep 'def .*[dD]iscord'), but the "
        "entry only states that projectiveDiscord does not optimize over POVMs."),
)

# ---- spectrum-broadcast-structure
SB_REF_OLD = f"<p>Source: {code(SB)}</p>"
SPECS["spectrum-broadcast-structure"] = dict(
    changes=[
        dict(kind="added-source",
             old="no universal ranking of all objectivity formalisms is asserted.</p>",
             new="no universal ranking of all objectivity formalisms is asserted.</p>" + SBS_NEW,
             reason=("The entry said nothing about what PhysProof formalizes; the record is accessor-level, finite "
                     "three-fragment criteria are proved separately, and the approximate converse is an opaque "
                     "placeholder with an axiom.")),
        dict(kind="reference-line", old=SB_REF_OLD,
             new=f"<p>Source: {code(SB)}, {code(SBPD)}, {code(SBCP)}</p>",
             reason="Names the sources of the new criteria in the visible source line."),
    ],
    sources=[
        local(SB, ["SpectrumBroadcastStructure", "sbs_characterization", "StrongQDImpliesApproxSBS",
                   "strong_qd_implies_approx_sbs"],
              "The record has pointer_states, weights, env_states and orthogonal_supports, no joint density "
              "operator; sbs_characterization returns orthogonal_supports (its docstring: accessor-level). "
              "StrongQDImpliesApproxSBS is opaque and strong_qd_implies_approx_sbs is an axiom of that type (census)."),
        local(QD + "SpectrumBroadcastDiagonalCriterion.lean", ["ActiveOrthogonal", "FixedPointerSBS3",
                                                               "totalCorrelation"],
              "FixedPointerSBS3 p ρ: three-fragment matrix reconstruction in the fixed pointer basis with normalized "
              "factor states and orthogonal records on active branches; totalCorrelation of a three-fragment state."),
        local(QD + "FiniteQuantumHolevoSaturation.lean", ["LocalInformationSaturation"],
              "Each fragment's cq record ensemble has mutual information equal to the pointer Shannon entropy."),
        local(QD + "SpectrumBroadcastQuantumCriterion.lean", ["quantumConditionalCorrelation", "quantum_sbs_iff"],
              "quantumConditionalCorrelation = weighted total correlation of the pointer-conditioned fragment states."),
        local(SBPD, ["pointerPrior", "pointerConditional", "dephasingGap", "arbitrary_state_sbs_iff",
                     "arbitrary_state_sbs_approximation"],
              "For an arbitrary finite state: FixedPointerSBS3 (pointerPrior ρ) ρ iff dephasingGap ρ = 0 (no pointer "
              "coherence), LocalInformationSaturation and zero conditional correlation; under saturation an explicit "
              "SBS reference within trace distance √gap + √C. Header: the pointer basis is fixed."),
        local(QD + "SpectrumBroadcastConditionalIndependence.lean", ["OriginalLocalSaturation"],
              "Saturation of the original single-fragment reductions, the hypothesis of exists_basis_sbs_iff."),
        local(SBCP, ["exists_basis_sbs_iff", "ghz_every_basis_obstruction"],
              "Under OriginalLocalSaturation, SBS in some basis iff zero attained common pointer loss and zero "
              "conditional total correlation; the GHZ-type coherentDensity has perfect local records and no SBS in "
              "any basis."),
        carried("https://arxiv.org/html/1312.6588v2", "Section II.1, equations 1–2; Section II.2",
                "Product conditional records and strong-independence assumptions (general-concept sentences, "
                "unchanged)."),
    ],
    findings=(
        "Revision (scope drift). The BASE review was stale at BASE (its SpectrumBroadcast.lean snapshot 1643bf6d "
        "differs; between the two revisions only one import line and the REFERENCES block changed). Definition and existing scope sentences are kept "
        "verbatim. The new paragraph separates the accessor-level record from the finite, three-fragment, "
        "fixed-pointer criteria and states the Le–Olaya-Castro converse exactly as the source does: an opaque "
        "placeholder Prop asserted by the axiom strong_qd_implies_approx_sbs; no axiom count is given. 'Under "
        "saturated local records' covers two distinct hypotheses, LocalInformationSaturation for the trace-distance "
        "bound and OriginalLocalSaturation for exists_basis_sbs_iff; both are recorded above. The source line keeps "
        "the entry's existing 'Source:' style."),
)

# ---- holographic-entropy
o, n = refs(f"Source review: {code(HOLO)}", TPTC, TQBE)
SPECS["holographic-entropy"] = dict(
    changes=[
        dict(kind="editorial", old="real area by4G.", new="real area by 4G.",
             reason="Missing space."),
        dict(kind="added-source",
             old="calculate a boundary density matrix or prove AdS/CFT.</p>",
             new="calculate a boundary density matrix or prove AdS/CFT.</p>" + HOLO_NEW,
             reason=("Optional item: finite-code entropy/min-cut identities from actual partial traces exist and are "
                     "cited as instances, not as a general RT theorem.")),
        dict(kind="reference-line", old=o, new=n,
             reason="Names the two sources of the new paragraph in the visible source line."),
    ],
    sources=[
        local(HOLO, ["RTSetup", "ryuTakayanagiEntropy", "ryuTakayanagi_nonneg", "rt_subadditivity"],
              "Unchanged sentences re-checked: RTSetup has boundarySize, G_newton and G_pos only; the entropy divides "
              "a supplied real area by 4G; nonnegativity assumes 0 ≤ area and subadditivity assumes the area "
              "inequality hmin. Between 1b243a5 and BASE only docstrings, the narrative and references changed."),
        local(TPTC, ["boundaryState", "minCut", "two_cut_entropy_identity"],
              "Two contracted four-qutrit perfect tensors: entropy from actual partial traces equals minCut × log 3 "
              "for two specified boundary regions."),
        local(TQBE, ["capacity", "generalizedCost", "entropy_eq_min_generalizedCost"],
              "Three-qutrit code on a star graph: for all eight boundary regions the subsystem entropy equals the "
              "minimum of the two cut costs, the cost enclosing the bulk vertex adding the logical state's entropy. "
              "Header: finite-code instance; no continuum gravity or general RT."),
        carried("https://arxiv.org/html/hep-th/0603001", "Section II equation 5 and static minimal-surface prescription",
                "Original area formula in an AdS/CFT setting (general-concept sentence, unchanged)."),
    ],
    findings=(
        "Revision (optional item). The BASE review was stale at BASE (HolographicEntropy.lean changed in docstrings "
        "and references; rt_subadditivity's statement is unchanged). One typographical fix ('by4G'). The added "
        "paragraph cites two finite qutrit-code identities as instances only. The analogy ('In the current record, "
        "the geometric answer is supplied as a number') still describes RTSetup and is unchanged."),
)

# --------------------------------------------------------------------------- write


def fingerprint(entry: dict) -> str:
    content = {k: entry.get(k, [] if k == "code_terms" else None)
               for k in ("id", "title", "category", "html", "aliases", "match_terms", "code_terms")}
    return hashlib.sha256(json.dumps(content, ensure_ascii=False, sort_keys=True,
                                     separators=(",", ":")).encode()).hexdigest()


def dump(obj) -> bytes:
    return (json.dumps(obj, indent=1, ensure_ascii=False) + "\n").encode()


def apply_changes(html: str, changes: list[dict], id: str) -> str:
    for c in changes:
        count = html.count(c["old"])
        if count != 1:
            sys.exit(f"{id}: change old text occurs {count} times: {c['old'][:60]!r}")
        html = html.replace(c["old"], c["new"], 1)
    return html


def main() -> None:
    base_rows = json.loads(base_bytes("dashboard/src/data/glossary-entries.json"))
    by_id = {e["id"]: e for e in base_rows}
    (HERE / "reviews").mkdir(exist_ok=True)
    (HERE / "entries").mkdir(exist_ok=True)
    for id in IDS:
        spec = SPECS[id]
        base = by_id[id]
        evidence_sources = spec["sources"]
        local_paths = [s["path_or_url"] for s in evidence_sources if not s["path_or_url"].startswith("https://")]
        urls = [s["path_or_url"] for s in evidence_sources if s["path_or_url"].startswith("https://")]
        primary = local_paths[0]
        review = {"date": DATE, "source_revision": BASE, "source": primary,
                  "sources": local_paths[1:] + urls, "scope": SCOPE}
        entry = copy.deepcopy(base)
        entry["html"] = apply_changes(base["html"], spec["changes"], id)
        entry["source_references"] = local_paths + urls
        entry["editorial_review"] = {"date": DATE, "scope": EDITORIAL}
        entry["review"] = review
        base_review = base.get("review", {})
        receipt = {"id": id, "entry": entry,
                   "evidence": {"sources": evidence_sources, "findings": spec["findings"],
                                "disposition": "corrected-and-source-reviewed",
                                "changes": spec["changes"],
                                "replaces": {"base_revision": BASE,
                                             "base_content_sha256": fingerprint(base),
                                             "base_review_receipt": base_review.get("receipt"),
                                             "base_review_date": base_review.get("date"),
                                             "base_review_source_revision": base_review.get("source_revision")},
                                "verification_limit": LIMIT}}
        receipt_bytes = dump(receipt)
        receipt_rel = f"{OUT_REL}/reviews/{id}.json"
        (HERE / "reviews" / f"{id}.json").write_bytes(receipt_bytes)
        bound = copy.deepcopy(entry)
        bound["review"] = dict(review, schema_version=2, content_sha256=fingerprint(entry),
                               receipt={"path": receipt_rel, "sha256": hashlib.sha256(receipt_bytes).hexdigest()},
                               source_snapshots=[{"path": s["path_or_url"], "sha256": s["sha256_if_local"]}
                                                 for s in evidence_sources if "sha256_if_local" in s])
        (HERE / "entries" / f"{id}.json").write_bytes(dump(bound))
        print(id, fingerprint(entry)[:12], hashlib.sha256(receipt_bytes).hexdigest()[:12])


if __name__ == "__main__":
    main()
