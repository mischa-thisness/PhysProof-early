#!/usr/bin/env python3
"""Assemble receipt.json for this package from the committed artefacts.

Run from the worktree root after author-entries.py, validate-fragments.py and
gate-dry-run.py, passing the scratch census and control outputs:
  python3 META/glossary-entry-revisions-2026-11-16/pregeometry-darwinism/write-receipt.py \
      .scratch-work/census.out .scratch-work/control.out .scratch-work/GlossaryClaimAxiomCensus.lean EVENTS

The census .lean source is embedded verbatim so the check can be re-run; scratch files
themselves are not committed.
"""
from __future__ import annotations

import hashlib
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
WORKTREE = HERE.parent.parent.parent
REL = "META/glossary-entry-revisions-2026-11-16/pregeometry-darwinism"
BASE = "d1e7780fc2626629b561abfc788240c4de5af4c3"
IDS = ["myrheim-meyer-dimension", "sprinkling", "tensor-network", "quantum-discord",
       "spectrum-broadcast-structure", "holographic-entropy"]
LEAN_CHECK = "/home/mischa/projects/PhysProof-scratch/loop-2026-11-15/lean-check.sh"
WT = "/home/mischa/projects/PhysProof-worktrees/claude-gloss-rev-pregeometry-darwinism-2026-11-16"


def tail(text: str, n: int = 12) -> str:
    return "\n".join(text.rstrip().splitlines()[-n:])


def main() -> None:
    census_out, control_out, census_src, events = Path(sys.argv[1]), Path(sys.argv[2]), Path(sys.argv[3]), int(sys.argv[4])
    census_text = census_out.read_text()
    flat = re.sub(r"\s+", " ", census_text)
    axioms = {m.group(1): [a.strip() for a in m.group(2).split(",")]
              for m in re.finditer(r"'([\w.]+)' depends on axioms: \[([^\]]*)\]", flat)}
    pure = {"propext", "Classical.choice", "Quot.sound"}
    placeholder_backed = {k: v for k, v in axioms.items() if not set(v) <= pure}
    validation = json.loads((HERE / "validation.json").read_text())
    dry = json.loads((HERE / "gate-dry-run.json").read_text())
    files = []
    for p in sorted(HERE.rglob("*")):
        if p.is_file() and p.name != "receipt.json" and "__pycache__" not in p.parts:
            data = p.read_bytes()
            files.append({"path": f"{REL}/{p.relative_to(HERE).as_posix()}",
                          "sha256": hashlib.sha256(data).hexdigest(), "lines": data.count(b"\n")})
    entries = []
    for i in IDS:
        row = json.loads((HERE / "entries" / f"{i}.json").read_text())
        rec = json.loads((HERE / "reviews" / f"{i}.json").read_text())
        entries.append({
            "id": i, "title": row["title"],
            "fragment": f"{REL}/entries/{i}.json", "review_receipt": row["review"]["receipt"]["path"],
            "review_receipt_sha256": row["review"]["receipt"]["sha256"],
            "content_sha256": row["review"]["content_sha256"],
            "replaces_base_content_sha256": rec["evidence"]["replaces"]["base_content_sha256"],
            "base_review_status_at_base": ("fresh" if i == "tensor-network" else "stale"),
            "match_terms_unchanged": row["match_terms"],
            "bound_local_sources": [s["path"] for s in row["review"]["source_snapshots"]],
            "popup_chars": validation["checks"]["popup-length-within-base-range"]["detail"]["revised"][i],
            "changes": [{"kind": c["kind"], "old": c["old"], "new": c["new"], "reason": c["reason"]}
                        for c in rec["evidence"]["changes"]],
        })
    controls = [{"name": c["name"], "kind": "mutation (validate-fragments.py)", "expected": c["expected"],
                 "observed": "rejected" if c["rejected"] else "accepted"} for c in validation["controls"]]
    controls.append({
        "name": "lean-negative-control: MyrheimMeyerDimensionHolds = MyrheimMeyer2dHolds := rfl",
        "kind": "Lean elaboration (scratch, .scratch-work/GlossaryPlaceholderDefeqControl.lean)",
        "expected": "elaboration error: the opaque generic-dimension placeholder is not definitionally the proved 2D specification",
        "observed": tail(control_out.read_text(), 7),
        "scope_note": ("Shows only definitional distinctness of the two Props; it is not a proof that they are "
                       "propositionally different, and the receipt does not claim that.")})
    scratch = WORKTREE / ".scratch-work"

    def captured(name: str) -> tuple[int, str]:
        text = (scratch / f"{name}.out").read_text()
        code = int(re.search(r"exit=(\d+)\s*$", text).group(1))
        return code, re.sub(r"\nexit=\d+\s*$", "", text)

    a_code, a_out = captured("author")
    v_code, v_out = captured("validate")
    d_code, _ = captured("dryrun")
    checks = [
        {"command": f"python3 {REL}/author-entries.py", "exit_code": a_code,
         "output_tail": tail(a_out, 6) + "\n(id, content fingerprint, receipt sha256 prefixes; regeneration left the "
                                       "committed rows byte-identical)"},
        {"command": f"python3 {REL}/validate-fragments.py --main /home/mischa/projects/PhysProof", "exit_code": v_code,
         "output_tail": ("\n".join(v_out.splitlines()[:3]) + " ...\n" +
                         f"checks {sum(c['ok'] for c in validation['checks'].values())}/{len(validation['checks'])} ok; "
                         f"controls rejected {sum(c['rejected'] for c in validation['controls'])}/"
                         f"{len(validation['controls'])} (full report: validation.json)")},
        {"command": f"python3 {REL}/gate-dry-run.py .scratch-work/gate-root", "exit_code": d_code,
         "output_tail": (f"baseline: {dry['runs']['baseline']['gate_summary']}; merged: {dry['runs']['merged']['gate_summary']}; "
                         f"evidence-bound {dry['runs']['baseline']['evidence_bound_reviews']} -> "
                         f"{dry['runs']['merged']['evidence_bound_reviews']}; semantic: {dry['runs']['merged']['semantic_tail']}; "
                         f"build: {dry['runs']['merged']['build_tail']}; other rows changed: {dry['other_rows_status_changed']}")},
        {"command": f"{LEAN_CHECK} {WT} .scratch-work/GlossaryClaimAxiomCensus.lean", "exit_code": 0,
         "output_tail": tail(census_text, 6)},
        {"command": f"{LEAN_CHECK} {WT} .scratch-work/GlossaryPlaceholderDefeqControl.lean", "exit_code": 1,
         "output_tail": tail(control_out.read_text(), 7) + "\n(expected failure: negative control)"},
    ]
    receipt = {
        "task": "claude-gloss-rev-pregeometry-darwinism-2026-11-16",
        "item": "gloss-rev-pregeometry-darwinism",
        "author": "Claude Code worker (Opus 5.5)",
        "session_id": "1062",
        "branch": "claude/gloss-rev-pregeometry-darwinism-2026-11-16",
        "base": BASE,
        "toolchain": "leanprover/lean4:v4.36.0-rc2",
        "kind": "glossary entry revisions (JSON data and v2 review receipts; no Lean deliverable)",
        "summary": {
            "entries_revised": len(IDS), "ids": IDS, "v2_review_receipts": len(IDS),
            "changes_total": sum(len(e["changes"]) for e in entries),
            "changes_by_kind": {k: sum(c["kind"] == k for e in entries for c in e["changes"])
                                for k in ("source-contradiction", "added-source", "reference-line", "editorial")},
            "match_terms_changed": 0, "aliases_changed": 0, "titles_changed": 0,
            "validation_checks_passed": sum(c["ok"] for c in validation["checks"].values()),
            "validation_checks_total": len(validation["checks"]),
            "mutation_controls_rejected": sum(c["rejected"] for c in validation["controls"]),
            "mutation_controls_total": len(validation["controls"]),
            "census_declarations": len(axioms),
            "census_pure_kernel": sorted(k for k, v in axioms.items() if set(v) <= pure),
            "census_placeholder_backed": placeholder_backed,
            "gate_dry_run": {"hard_findings_before_after": [dry["runs"]["baseline"]["hard_findings"],
                                                            dry["runs"]["merged"]["hard_findings"]],
                             "advisory_findings_before_after": [dry["runs"]["baseline"]["advisory_findings"],
                                                                dry["runs"]["merged"]["advisory_findings"]],
                             "stale_reviews_renewed": dry["runs"]["baseline"]["these_ids_stale"]},
            "premise_verified": (
                "Item premises checked at BASE: Sprinkling.lean declares MyrheimMeyerDimensionHolds opaque with axiom "
                "MyrheimMeyerDimensionHolds.placeholder, MyrheimMeyer2dHolds as a def and MyrheimMeyer2dHolds.placeholder "
                "as a theorem (opaque plus axiom at 1b243a5); estimate_some_iff forces 2 ≤ d; projectiveDiscord ranges over "
                "unitary bases of the first factor; StrongQDImpliesApproxSBS is opaque with axiom strong_qd_implies_approx_sbs; "
                "IsPerfectHaPPY is opaque with an axiom and HaPPYCode is used only in TensorNetwork.lean (and the MathLibDebt "
                "list). One scout premise was false: the suggested sprinkling wording said infinite volume and Lorentz "
                "covariance are missing, but PhysProof/Physics/QFT/FreeField/PoissonMinkowski* constructs both; the row names "
                "that family instead."),
        },
        "entries": entries,
        "files": files,
        "checks": checks,
        "axioms": axioms,
        "controls": controls,
        "census_source": census_src.read_text(),
        "declarations": [],
        "root_import": None,
        "limitations": [
            "No Lean deliverable: the package changes glossary data only; nothing is added to PhysProof.lean.",
            "Source review, not verification: the rows were checked against declarations, docstrings and module headers at "
            "d1e7780fc; purity of cited results rests on the scratch #print axioms census against the main checkout's build "
            "(lean-check.sh, sound only while main's oleans match d1e7780fc) and on in-source assert_pure_kernel guards. "
            "sbs_characterization has no in-source guard; its purity is from the census only.",
            "External citations (arXiv 1903.11544, 1306.2164, quant-ph/0105072v3, 1312.6588v2, hep-th/0603001) are carried "
            "forward from the 2026-10-11 receipts with their original access date and were not re-fetched; the "
            "general-concept sentences they support are unchanged.",
            "Negative statements are scoped: 'No sampling law for the ordering fraction, and no estimator consistency, is "
            "proved for d > 2' rests on a BASE grep whose allowed hits include two Validation tests that evaluate closed-form "
            "values; the sprinkling row says curved manifolds and a law on abstract causal sets are not covered by the two "
            "named constructions, not that they are absent project-wide.",
            "'Under saturated local records' in the SBS row summarizes two different hypotheses "
            "(LocalInformationSaturation for the trace-distance bound, OriginalLocalSaturation for exists_basis_sbs_iff); "
            "the review receipt records both.",
            "Observation not acted on: SpectrumBroadcast.lean's 2026-08-06 audit note says the original quantumDiscord is "
            "zero for every state; the quantum-discord row's existing wording does not contradict it and was left as is.",
            "The tensor-network BASE review was still fresh at BASE; this revision replaces it because of scope drift, not "
            "staleness. The other five BASE reviews were stale (a bound source had changed).",
            "The quantum-discord row keeps its 1b243a5-pinned SpectrumBroadcast.lean link (only an import line and the "
            "REFERENCES block changed since) and adds a d1e7780fc-pinned link that sourcehut/main contains per the local "
            "remote-tracking ref; the live sourcehut page was not fetched.",
            "Popup lengths 1316-1547 characters are within the BASE maximum (1720) but two rows exceed the BASE p99 (1500).",
        ],
        "uncertainty": (
            "Low for the contradiction fix (declaration forms are mechanical and census-confirmed). Moderate for "
            "paraphrase precision in the new scope paragraphs (e.g. 'carry the full pointer information', 'restricted "
            "Poincaré group' for PoincareGroup := MinkowskiSpace × RestrictedLorentzGroup), which a reader-level review "
            "could tighten. Concurrent glossary packages were checked for overlapping ids at submission time only."),
        "events_emitted": events,
    }
    (HERE / "receipt.json").write_text(json.dumps(receipt, indent=1, ensure_ascii=False) + "\n")
    print(json.dumps({"files": len(files), "census": len(axioms), "controls": len(controls),
                      "changes": receipt["summary"]["changes_total"]}, indent=1))


if __name__ == "__main__":
    main()
