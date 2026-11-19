#!/usr/bin/env python3
"""Checks behind the _content_for docstring rewrite in scripts/generate-celebration-svg.py.

The rewrite is docstring-only. This script measures each sentence of the new
docstring against the code, and that the generator's output did not move:

1. classification: over every .sorry-db entry, principle_for returns either
   PRINCIPLE[domain] for one of the 20 textbook-principle domains, a keyword
   subject line from _SUBJECT_LINES, the `info` subject line, or the
   FRONTIER_CAPTION fallback; "unclassified" must be 0. A target missing from
   the .sorry-db and an unknown domain must both get the fallback.
2. rendering: for 12 done targets spread through the .sorry-db plus one
   target that is not in it, at 3 levels x 2 viewports x {--feature,
   --no-feature} with --explain, the generator at the base revision and the
   working-tree generator print byte-equal output with equal exit codes; the
   principle line is drawn in every SVG; and no --explain payload contains it.
   The old docstring said the opposite on both counts (only the intuitive
   level drew it; the other levels carried it in [EXPLAIN]).

Negated control, `--old-doc-mutant`: the generator under test becomes a
scratch copy edited to do what the old docstring said (the principle only at
the intuitive level, and appended to the intuitive half of the --explain
payload). The rendering check must then fail: output differs from base, the
principle is missing from the non-intuitive strips, and the payload holds it.

The base generator runs from a scratch copy of scripts/ holding the base
generate-celebration-svg.py beside the working-tree svg_physics_common.py,
which this change does not touch (checked against the base revision first).

Usage (from the repository root):
    python3 META/claude-tooling-review-minors-2026-11-19/svg-docstring-check.py \
        --base 2bba46ffd --db /home/mischa/projects/PhysProof/.sorry-db --work-dir .scratch-work/svg-check
Exit 0 when every check holds.
"""

from __future__ import annotations

import argparse
import collections
import json
from pathlib import Path
import shutil
import subprocess
import sys

REPO = Path(__file__).resolve().parents[2]
GEN = REPO / "scripts" / "generate-celebration-svg.py"
COMMON = REPO / "scripts" / "svg_physics_common.py"


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--base", required=True)
    ap.add_argument("--db", required=True)
    ap.add_argument("--work-dir", required=True)
    ap.add_argument("--old-doc-mutant", action="store_true",
                    help="test a copy edited to match the old docstring (must fail)")
    args = ap.parse_args()

    same = subprocess.run(["git", "diff", "--quiet", args.base, "--", str(COMMON)], cwd=REPO)
    if same.returncode != 0:
        print("svg_physics_common.py differs from the base revision; the comparison would not isolate"
              " the docstring", file=sys.stderr)
        return 2
    work = Path(args.work_dir).absolute()
    if work.exists():
        shutil.rmtree(work)
    (work / "scripts").mkdir(parents=True)
    base_gen = work / "scripts" / "generate-celebration-svg.py"
    base_gen.write_text(subprocess.run(["git", "show", f"{args.base}:scripts/generate-celebration-svg.py"],
                                       cwd=REPO, capture_output=True, text=True, check=True).stdout,
                        encoding="utf-8")
    shutil.copy2(COMMON, work / "scripts" / "svg_physics_common.py")
    gen = GEN
    if args.old_doc_mutant:
        (work / "mutant").mkdir()
        shutil.copy2(COMMON, work / "mutant" / "svg_physics_common.py")
        text = GEN.read_text(encoding="utf-8")
        edits = [('"principle": principle, "difficulty"',
                  '"principle": principle if level == "intuitive" else "", "difficulty"'),
                 ('a = (intu["primary"] + " — " + intu["secondary"]).strip()',
                  'a = (intu["primary"] + " — " + intu["secondary"] + " — " + intu["principle"]).strip()')]
        for old, new in edits:
            if text.count(old) != 1:
                print(f"mutant anchor matched {text.count(old)} times: {old}", file=sys.stderr)
                return 2
            text = text.replace(old, new)
        gen = work / "mutant" / "generate-celebration-svg.py"
        gen.write_text(text, encoding="utf-8")

    sys.path.insert(0, str(REPO / "scripts"))
    import svg_physics_common as C  # noqa: E402

    db = C.load_db(args.db)
    entries = C.db_entries(db)
    subject = {line for _, _, line in C._SUBJECT_LINES}
    textbook = {d for d in C.PRINCIPLE if d not in ("info", "frontier")}
    cat = collections.Counter()
    for e in entries:
        dom = C.pick_domain(e)
        pr = C.principle_for(dom, e)
        if pr in subject:
            cat["keyword subject line"] += 1
        elif dom == "info" and pr == C.PRINCIPLE["info"]:
            cat["info subject line"] += 1
        elif pr == C.FRONTIER_CAPTION:
            cat["no-summary fallback"] += 1
        elif dom in textbook and pr == C.PRINCIPLE[dom]:
            cat["domain textbook principle"] += 1
        else:
            cat["unclassified"] += 1
    missing = C.principle_for("frontier", {"decl_name": "zz_not_a_decl_target",
                                           "description": C.humanize("zz_not_a_decl_target")})
    unknown = C.principle_for("no_such_domain", {"decl_name": "zz"})
    classification_ok = (cat["unclassified"] == 0 and len(textbook) == 20
                         and missing == C.FRONTIER_CAPTION and unknown == C.FRONTIER_CAPTION)

    done = [e for e in entries if e.get("status") == "done" and e.get("decl_name")]
    step = max(1, len(done) // 12)
    picks = [done[i]["decl_name"] for i in range(0, len(done), step)][:12] + ["zz_not_a_decl_target"]
    runs = diffs = drawn = explain_n = explain_has = 0
    for t in picks:
        e = C.lookup_target(db, t)
        pr = C.principle_for(C.pick_domain(e) if e else "frontier",
                             e or {"decl_name": t, "description": C.humanize(t)})
        for vp in ("desktop", "mobile"):
            for lv in ("intuitive", "undergrad", "grad"):
                for feat in ("--feature", "--no-feature"):
                    outs = []
                    for scr in (base_gen, gen):
                        p = subprocess.run([sys.executable, str(scr), t, "--level", lv, "--viewport", vp,
                                            "--db", args.db, "--explain", feat],
                                           capture_output=True, text=True, timeout=120)
                        outs.append((p.returncode, p.stdout))
                    runs += 1
                    diffs += outs[0] != outs[1]
                    svg, _, ex = outs[1][1].partition("\n[EXPLAIN]")
                    drawn += C.xesc(pr)[:20] in svg
                    explain_n += bool(ex)
                    explain_has += bool(ex) and pr[:20] in ex
    render_ok = diffs == 0 and drawn == runs and explain_has == 0 and explain_n > 0
    out = {
        "generator_under_test": "old-doc mutant" if args.old_doc_mutant else "working tree",
        "sorry_db_entries": len(entries),
        "caption_classes": dict(cat),
        "textbook_domains": len(textbook),
        "missing_target_caption": missing,
        "unknown_domain_caption": unknown,
        "classification_ok": classification_ok,
        "targets": picks,
        "renders": runs,
        "base_vs_working_tree_output_differences": diffs,
        "principle_drawn": drawn,
        "explain_payloads": explain_n,
        "explain_payloads_with_principle": explain_has,
        "render_ok": render_ok,
    }
    print(json.dumps(out, indent=2))
    return 0 if (classification_ok and render_ok) else 1


if __name__ == "__main__":
    sys.exit(main())
