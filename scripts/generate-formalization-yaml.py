#!/usr/bin/env python3
"""Generate PhysProof's formalization.yaml (mathlib-initiative schema v0.4) from live stores.

Mischa's ruling 4y (Stacks review thread, 2026-11-09): generate the manifest
locally; it is published only on his word. So this script never writes the
repo root unless told to: it prints to stdout, or writes to --out.

Every number comes from a store the build regenerates, read at run time:
  .axiom-stratification.json   declared project axioms and their levels
  .axiom-closure-census.json   per-constant axiom closure (carriers)
  .sorry-db                    open and permanent-by-design sorrys
  docs/pillar-criteria.json    the pillars' headline theorems (main_results)
  lean-toolchain, lake-manifest.json, git HEAD

What PhysProof's honest answer looks like differs from Stacks' manifest by
design. Its sorrys include documented permanent admissions, and its axioms
include named physics axioms and opaque placeholders beyond the kernel three.
The schema has no field for permanent admissions, so the notes say it.

Usage:
    python3 scripts/generate-formalization-yaml.py [--out FILE]
        [--review-status agent-reviewed|self-assessed] [--schema v0.4.schema.json]
"""

from __future__ import annotations

import argparse
import json
import subprocess
import sys
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
KERNEL = ["propext", "Classical.choice", "Quot.sound"]


def load(rel):
    return json.load(open(ROOT / rel, encoding="utf-8"))


def git_head():
    return subprocess.run(["git", "-C", str(ROOT), "rev-parse", "HEAD"],
                          capture_output=True, text=True, check=True).stdout.strip()


def manifest_rev(name):
    for p in load("lake-manifest.json").get("packages", []):
        if p.get("name") == name:
            return p.get("url"), p.get("rev")
    return None, None


def closure_of(short, carriers):
    """Non-kernel axioms whose carrier list holds a constant named `short` (last component)."""
    hits, fulls = [], set()
    for ax, decls in carriers.items():
        for d in decls:
            if d == short or d.endswith("." + short):
                hits.append(ax)
                fulls.add(d)
                break
    return sorted(set(hits)), sorted(fulls)


def decl_names(path):
    """Short names declared in the project, from a .decl-index.json; None if unavailable."""
    if not path or not Path(path).is_file():
        return None
    d = json.load(open(path, encoding="utf-8"))
    return {row[2].split(".")[-1] for rows in d.get("o", []) for row in rows if len(row) > 2}


def build(review_status, decl_index=None):
    declared_names = decl_names(decl_index)
    strat = load(".axiom-stratification.json")
    census = load(".axiom-closure-census.json")
    sdb = load(".sorry-db")
    pillars = load("docs/pillar-criteria.json")["pillars"]
    head = git_head()
    toolchain = (ROOT / "lean-toolchain").read_text().strip()
    ml_url, ml_rev = manifest_rev("mathlib")
    qi_url, qi_rev = manifest_rev("quantumInfo")

    declared = [a["name"] for a in strat["axioms"]]
    placeholders = [n for n in declared if "placeholder" in n]
    carriers = census["carriers"]
    native_aux = sorted(k for k in carriers if "native_decide" in k)
    stats = sdb["stats"]
    sorry_total = stats["open"] + stats["permanent"]

    main_results = []
    for pid, p in pillars.items():
        for short in p.get("headline_theorems", []):
            axs, fulls = closure_of(short, carriers)
            entry = {"declaration": fulls[0] if len(fulls) == 1 else short,
                     "axioms": KERNEL + axs}
            notes = []
            if "sorryAx" in axs:
                notes.append("closure reaches sorryAx (an open or permanent admission)")
            if len(fulls) > 1:
                notes.append("short name matches %d constants: %s" % (len(fulls), ", ".join(fulls[:4])))
            elif not fulls:
                if declared_names is None:
                    notes.append("no non-kernel axiom carries this name in the census; existence "
                                 "not checked (no .decl-index.json)")
                elif short in declared_names:
                    notes.append("declared in the project; the census lists no non-kernel axiom "
                                 "in its closure")
                else:
                    notes.append("NOT FOUND in .decl-index.json: the pillar criteria name a "
                                 "declaration the tree does not have")
            notes.append("pillar %s (docs/pillar-criteria.json)" % pid)
            entry["note"] = "; ".join(notes)
            main_results.append(entry)

    yaml_doc = {
        "version": "v0.4",
        "project": {
            "name": "PhysProof",
            "description": (
                "Lean 4 library formalising physics, computation and information on Mathlib and "
                "Lean-QuantumInfo, anchored by Yang-Mills, It from Bit and AWARENESS, with a "
                "metatheory layer that classifies its own proofs (honest-count kinds, a "
                "per-constant axiom census, build-gated assertions) and companion papers."),
            "authors": ["Mischa"],
            "responsible_maintainers": ["Mischa"],
            "license": "CC0-1.0 (exceptions listed in NOTICE.md)",
        },
        "sources": [
            {"title": "Yang-Mills Existence and Mass Gap (Clay Millennium Problem statement)",
             "authors": ["Arthur Jaffe", "Edward Witten"],
             "id": "https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf",
             "type": "article",
             "relationship": "other",
             "note": ("A target statement, not a formalized source: the existence half is "
                      "assumed as constructive_yang_mills_existence_axiom"
                      if "constructive_yang_mills_existence_axiom" in declared else
                      "A target statement, not a formalized source.")},
            {"title": "PhysProof companion papers",
             "authors": ["Mischa"],
             "id": "Papers/",
             "type": "original-proof",
             "relationship": "other",
             "note": "Theorems first stated in these papers are proved, or admitted by name, in the library."},
        ],
        "related_formalizations": [
            {"id": "%s @ %s" % (ml_url, ml_rev), "relationship": "builds-on"},
            {"id": "%s @ %s" % (qi_url, qi_rev), "relationship": "builds-on"},
        ],
        "classification": {"arxiv": ["math-ph", "hep-th", "quant-ph", "math.FA", "math.OA"]},
        "status": {
            "scope": ("Physics foundations, QFT axiomatics and constructive targets, Lie groups, "
                      "quantum information, computation and metatheory. Headline targets are stated; "
                      "not all are proved."),
            "sorry_count": sorry_total,
            "axioms": KERNEL + (["sorryAx"] if "sorryAx" in carriers else []) + sorted(declared) + native_aux,
            "main_results": main_results,
        },
        "automation": {
            "methods": [
                {"method": "autonomous", "models": ["Claude"], "framework": "Claude Code (session loop and worker threads)"},
                {"method": "agent", "models": ["Codex"], "framework": "Codex"},
                {"method": "agent", "models": ["Gemini"], "framework": "Antigravity / Gemini CLI"},
                {"method": "manual", "prompting_notes": "Mischa directs the work and approves level-3 changes; he does not write the proofs."},
            ],
            "notes": "Seat attribution is per commit (trailers) and per record (continuity authors).",
        },
        "fidelity": {
            "divergences": (
                "%d of the %d sorrys are permanent by design: documented admissions that pair with "
                "the companion papers, which the schema's sorry_count cannot distinguish. %d of the "
                "%d declared axioms are opaque placeholders; %d native_decide auxiliary axioms appear "
                "in the census. Conditional-form capstones keep sorry-bodied _unconditional "
                "companions." % (stats["permanent"], sorry_total, len(placeholders), len(declared),
                                  len(native_aux))),
        },
        "review": {
            "status": review_status,
            "notes": (
                "Integration review binds each landing to its commit, tree and evidence. Validation "
                "rows carry seat reviews bound to input hashes. No human statement review is "
                "recorded. Proof-kind counts are raw source-form labels, not certification."),
        },
    }
    header = [
        "# formalization.yaml for PhysProof, GENERATED by scripts/generate-formalization-yaml.py",
        "# from live stores at %s (%s), %s." % (head[:12], toolchain,
                                                datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%MZ")),
        "# Local draft: publishing it is Mischa's decision (ruling 4y, 2026-11-09).",
        "# Do not edit by hand; regenerate.",
    ]
    return yaml_doc, header


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--out", type=Path, default=None)
    ap.add_argument("--review-status", default="agent-reviewed",
                    help='free string in v0.4; Mischa picks the published wording')
    ap.add_argument("--decl-index", type=Path, default=ROOT / ".decl-index.json",
                    help="declaration index used to confirm main_results exist (generated at deploy)")
    ap.add_argument("--schema", type=Path, default=None,
                    help="validate against this v0.4 JSON schema (needs jsonschema)")
    args = ap.parse_args()
    import yaml  # PyYAML
    doc, header = build(args.review_status, args.decl_index)
    if args.schema:
        import jsonschema
        errors = list(jsonschema.Draft7Validator(json.load(open(args.schema))).iter_errors(doc))
        for e in errors:
            print("SCHEMA: %s: %s" % (list(e.path), e.message), file=sys.stderr)
        if errors:
            return 1
        print("schema: valid against %s" % args.schema.name, file=sys.stderr)
    text = "\n".join(header) + "\n" + yaml.safe_dump(doc, sort_keys=False, allow_unicode=True, width=100)
    if args.out:
        if args.out.resolve() == (ROOT / "formalization.yaml").resolve():
            print("refusing to write the repo-root formalization.yaml: publishing is Mischa's decision",
                  file=sys.stderr)
            return 2
        args.out.write_text(text, encoding="utf-8")
    else:
        sys.stdout.write(text)
    return 0


if __name__ == "__main__":
    sys.exit(main())
