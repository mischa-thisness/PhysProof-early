#!/usr/bin/env python3
"""Write coverage-proposals.json: advisory additions to dashboard/src/data/glossary-coverage.json.

Run from the worktree root:
  python3 META/glossary-new-concepts-2026-11-16/topological-groups/author-coverage-proposals.py

Two kinds of record, both advisory (the integrator decides; nothing here edits dashboard data):
  source_domain_term_additions  terms to UNION into existing source_domains records (not
                                replacements, so other wave-2 packages' additions compose)
  advisory_module_concept_links modules whose statements were read in this review, with the new
                                concept ids they use and their BASE sha256 (not a shard review)
"""
from __future__ import annotations

import hashlib
import json
import subprocess
from pathlib import Path

HERE = Path(__file__).resolve().parent
WORKTREE = HERE.parents[2]
BASE = "d1e7780fc2626629b561abfc788240c4de5af4c3"
LG = "PhysProof/Algebra/LieGroup/"


def base_bytes(path: str) -> bytes:
    return subprocess.run(["git", "-C", str(WORKTREE), "show", f"{BASE}:{path}"], check=True,
                          capture_output=True).stdout


LINKS = {
    LG + "CompactSimple.lean": ["topological-group", "normal-subgroup-simple-group", "no-small-subgroups"],
    LG + "EuclideanSpin.lean": ["topological-group"],
    LG + "EuclideanSpinCompact.lean": ["topological-group"],
    LG + "EuclideanSpinConnected.lean": ["topological-group"],
    LG + "EuclideanSpinActionKernel.lean": ["normal-subgroup-simple-group"],
    LG + "EuclideanSpinCovering.lean": ["covering-map", "topological-group"],
    LG + "EuclideanSpinNSS.lean": ["no-small-subgroups"],
    LG + "EuclideanSpinSimple.lean": ["normal-subgroup-simple-group", "topological-group"],
    LG + "SOConnectivity.lean": ["normal-subgroup-simple-group", "no-small-subgroups", "topological-group"],
    LG + "OctonionAutomorphismNSS.lean": ["no-small-subgroups"],
    LG + "E8GeckCompactExponential.lean": ["topological-group"],
    LG + "E8GeckCompactGroupSimplicity.lean": ["normal-subgroup-simple-group", "topological-group"],
    LG + "E8GeckCompactSimple.lean": ["no-small-subgroups", "normal-subgroup-simple-group"],
    LG + "SpecialUnitarySimplyConnected.lean": ["covering-map"],
    LG + "SpecialUnitarySpinLift.lean": ["covering-map"],
    LG + "SpecialOrthogonalGroup.lean": ["covering-map"],
    "PhysProof/Physics/Classical/YangMillsClassical.lean": ["normal-subgroup-simple-group", "topological-group"],
}

ADDITIONS = {
    "PhysProof/Algebra/LieGroup": {
        "add_terms": ["topological-group", "normal-subgroup-simple-group", "no-small-subgroups", "covering-map"],
        "why": "The domain's modules state compactness, connectedness, identity components, normal-subgroup "
               "dichotomies, the NSS field and the Spin(n) -> SO(n) covering; its current terms "
               "(lie-group-algebra, compact-simple-lie-group, su-n, su2-irrep, killing-form) use these words "
               "without defining them.",
    },
    "PhysProof/Topology": {
        "add_terms": ["covering-map"],
        "why": "The domain scope reads 'Topological covering and fundamental-group presentation ingredients'; "
               "TwoChartSimplyConnected and SphereCover prove SimplyConnectedSpace results, which covering-map "
               "defines. (SphereCover's two caps are an open cover, not a covering map.)",
    },
}


def main() -> None:
    links = [{"path": p, "sha256": hashlib.sha256(base_bytes(p)).hexdigest(), "concepts": c,
              "basis": "statements and headers read in this review at BASE"} for p, c in LINKS.items()]
    out = {"base": BASE, "status": "advisory; the integrator decides; no dashboard data edited",
           "source_domain_term_additions": ADDITIONS, "advisory_module_concept_links": links,
           "limits": "Union, do not replace: other wave-2 glossary packages may add terms to the same domain "
                     "records. The module links cover only modules read here; they are not a module-inventory "
                     "review and do not by themselves clear a coverage finding."}
    (HERE / "coverage-proposals.json").write_text(json.dumps(out, indent=1, ensure_ascii=False) + "\n")
    print(json.dumps({"domains": len(ADDITIONS), "modules": len(links)}))


if __name__ == "__main__":
    main()
