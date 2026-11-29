#!/usr/bin/env python3
"""Generate PhysProof's formalization.yaml (mathlib-initiative schema v0.4) from live stores.

Mischa's ruling 4y (Stacks review thread, 2026-11-09): generate the manifest
locally; it is published only on his word. So this script never writes inside
a checkout. It prints to stdout, or writes --out to a path outside every git
work tree (any registered worktree of this repository, and any directory that
`git rev-parse --show-toplevel` places in a work tree). A shell redirect of
stdout is not guarded.

Every count, axiom name and declaration name is read at run time from stores
the build regenerates:
  .axiom-stratification.json   declared project axioms (cross-check)
  .axiom-closure-census.json   per-constant non-kernel axiom closure (carriers)
  .sorry-db                    open and permanent-by-design sorrys
  .decl-index.json             full names and files of the headline theorems
  docs/pillar-criteria.json    the pillars' headline theorems (main_results)
  lean-toolchain, lake-manifest.json, git HEAD
Descriptive fields (project, sources, classification, scope, automation,
review notes) are fixed text in this script.

PhysProof's honest answer differs from Stacks' manifest by design. Its sorrys
include documented permanent admissions, and its axioms include named physics
axioms and opaque placeholders beyond the kernel three. The schema has no
field for permanent admissions, so fidelity.divergences says it.

Usage:
    python3 scripts/generate-formalization-yaml.py [--out FILE]
        [--review-status agent-reviewed|self-assessed] [--schema v0.4.schema.json]
        [--decl-index FILE]
"""

from __future__ import annotations

import argparse
import hashlib
import json
import os
import subprocess
import sys
import tempfile
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
KERNEL = ["propext", "Classical.choice", "Quot.sound"]
REVIEW_CHOICES = ["agent-reviewed", "self-assessed"]


def load(rel):
    return json.load(open(ROOT / rel, encoding="utf-8"))


def git(*args, cwd=ROOT):
    """Read-only git: --no-optional-locks keeps `status` from rewriting the index."""
    env = dict(os.environ, GIT_DISCOVERY_ACROSS_FILESYSTEM="1", GIT_OPTIONAL_LOCKS="0")
    return subprocess.run(["git", "--no-optional-locks", "-C", str(cwd), *args],
                          capture_output=True, text=True, env=env)


def checkout_roots():
    """This checkout plus every worktree git knows for it (read-only query)."""
    roots = {ROOT.resolve()}
    r = git("worktree", "list", "--porcelain")
    if r.returncode == 0:
        for line in r.stdout.splitlines():
            if line.startswith("worktree "):
                roots.add(Path(line[len("worktree "):]).resolve())
    return roots


def inside_a_checkout(out: Path) -> bool:
    """True when `out` would land inside a git work tree, registered or not."""
    out = out.resolve()
    if any(out == r or r in out.parents for r in checkout_roots()):
        return True
    anc = out.parent
    while not anc.exists() and anc != anc.parent:
        anc = anc.parent
    # --show-toplevel catches work trees; --git-dir also catches .git directories and bare repos.
    return (git("rev-parse", "--show-toplevel", cwd=anc).returncode == 0
            or git("rev-parse", "--git-dir", cwd=anc).returncode == 0)


def manifest_rev(name, optional=False):
    for p in load("lake-manifest.json").get("packages", []):
        if p.get("name") == name and p.get("url") and p.get("rev"):
            return p["url"], p["rev"]
    if optional:
        return None, None
    raise SystemExit("lake-manifest.json has no url/rev for package %r" % name)


def decl_index(path):
    """({short name: [(full name, file)]}, generated stamp) from a .decl-index.json, or (None, None)."""
    if not path or not Path(path).is_file():
        return None, None
    d = json.load(open(path, encoding="utf-8"))
    ns, out = d.get("ns", []), {}
    for f, rows in zip(d.get("f", []), d.get("o", [])):
        for row in rows:
            if len(row) < 3:
                continue
            has_ns = len(row) > 3 and isinstance(row[3], int) and 0 <= row[3] < len(ns)
            full = "%s.%s" % (ns[row[3]], row[2]) if has_ns else row[2]
            out.setdefault(row[2].split(".")[-1], []).append((full, f))
    return out, d.get("generated")


def carried_by(full, carriers):
    """Non-kernel axioms whose census carrier list holds `full` (private names end with it)."""
    return sorted(ax for ax, decls in carriers.items()
                  if any(d == full or d.endswith("." + full) for d in decls))


def store_stamp(rel, d):
    dirty = " (dirty)" if git("status", "--porcelain", "--", rel).stdout.strip() else ""
    extra = ""
    if rel == ".axiom-closure-census.json":
        extra = ", census_id %s, scope %s" % (str(d.get("census_id", "?"))[:12], d.get("query_scope", "?"))
    return "#   %s: generated %s%s%s" % (rel, d.get("generated", "?"), extra, dirty)


def build(review_status, decl_index_path=None):
    index, index_stamp = decl_index(decl_index_path)
    strat = load(".axiom-stratification.json")
    census = load(".axiom-closure-census.json")
    sdb = load(".sorry-db")
    pillars = load("docs/pillar-criteria.json")["pillars"]
    r = git("rev-parse", "HEAD")
    if r.returncode != 0:
        raise SystemExit("git rev-parse HEAD failed: provenance would be blank")
    head = r.stdout.strip()
    me = Path(__file__).resolve()
    gen_sha = hashlib.sha256(me.read_bytes()).hexdigest()[:16]
    gen_dirty = " (dirty)" if git("status", "--porcelain", "--", str(me)).stdout.strip() else ""
    toolchain = (ROOT / "lean-toolchain").read_text().strip()
    ml_url, ml_rev = manifest_rev("mathlib")
    qi_url, qi_rev = manifest_rev("quantumInfo", optional=True)
    if qi_url and qi_rev:
        qi_rel = {"id": qi_url, "relationship": "builds-on",
                  "note": "pinned at %s in lake-manifest.json" % qi_rev}
    else:
        qi_rel = {"id": "https://github.com/Timeroot/Lean-QuantumInfo", "relationship": "builds-on",
                  "note": "vendored 53-file closure in vendor/lean-quantuminfo/ (Lean v4.36.0-rc2 fork rev 9eed7dc0387f29f24f6f746163d4d9613de0c680, MIT)"}

    declared = [a["name"] for a in strat["axioms"]]
    carriers = census["carriers"]
    covered = set(census.get("module_totals", {}))
    kinds = {e.get("decl_name") or e.get("name", "").split()[-1]: e.get("proof_kind")
             for e in sdb.get("sorrys", []) if e.get("proof_kind")}
    native_aux = sorted(k for k in carriers if "native_decide" in k)
    declared_carriers = [k for k in carriers if k != "sorryAx" and k not in native_aux]
    placeholders = [n for n in declared if n.endswith(".placeholder")]
    unmatched = sorted(n for n in declared
                       if sum(1 for c in declared_carriers if c == n or c.endswith("." + n)) != 1)
    stats = sdb["stats"]
    sorry_total = stats["open"] + stats["permanent"]
    uncond = sorted({e["name"].split()[-1] for e in sdb.get("sorrys", [])
                     if e.get("status") in ("open", "permanent")
                     and e.get("name", "").split()[-1:] != []
                     and e["name"].split()[-1].endswith("_unconditional")})

    main_results = []
    for pid, p in pillars.items():
        for short in p.get("headline_theorems", []):
            notes = ["pillar %s (docs/pillar-criteria.json)" % pid]
            entry = {"declaration": short}
            matches = (index or {}).get(short, [])
            if index is None:
                notes.append("not resolved: no .decl-index.json given")
            elif not matches:
                notes.append("NOT FOUND in .decl-index.json: the pillar criteria name a "
                             "declaration the tree does not have")
            elif len(matches) > 1:
                notes.append("short name matches %d declarations (%s); axioms not reported"
                             % (len(matches), ", ".join(m[0] for m in matches[:4])))
            else:
                full, f = matches[0]
                entry["declaration"], entry["file"] = full, f
                module = f[:-len(".lean")].replace("/", ".") if f.endswith(".lean") else f
                if module not in covered:
                    notes.append("module not in census coverage; axioms not reported")
                else:
                    axs = carried_by(full, carriers)
                    entry["axioms"] = KERNEL + axs
                    notes.append("the census records non-kernel axioms only; the kernel three are "
                                 "listed, not measured, per result")
                    if "sorryAx" in axs:
                        notes.append("closure reaches sorryAx (an open or permanent admission)")
            kind = kinds.get(short)
            notes.append("honest-count kind: %s (.sorry-db)" % kind if kind
                         else "not tracked in .sorry-db (no honest-count kind)")
            entry["note"] = "; ".join(notes)
            main_results.append(entry)

    divergence = (
        "%d of the %d sorrys are permanent by design: documented admissions, most paired with the "
        "companion papers, which the schema's sorry_count cannot distinguish. %d of the open or "
        "permanent sorrys sit in theorems whose names carry the _unconditional suffix (%s). %d of "
        "the %d declared axioms are named *.placeholder (opaque-Prop discharges), and %d "
        "native_decide auxiliary axioms appear in the census. Each main result's note gives its "
        "honest-count kind; a 'specified' result takes its conclusion as hypotheses."
        % (stats["permanent"], sorry_total, len(uncond), ", ".join(uncond), len(placeholders),
           len(declared), len(native_aux)))
    if len(declared_carriers) != len(declared) or unmatched:
        divergence += (" The census lists %d declared-axiom carriers but the stratification "
                       "declares %d, and %d declared names lack exactly one census match (%s); "
                       "the stores disagree." % (len(declared_carriers), len(declared),
                                                 len(unmatched), ", ".join(unmatched[:6])))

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
             "note": ("A target statement, not a formalized source: a nontrivial Wightman theory "
                      "with a positive mass gap and the classical limit is assumed as the axiom "
                      "constructive_yang_mills_existence_axiom; yang_mills_existence_and_mass_gap "
                      "takes that whole conclusion (the theory, nontriviality, the gap and the "
                      "classical limit) as hypotheses."
                      if "constructive_yang_mills_existence_axiom" in declared else
                      "A target statement, not a formalized source.")},
            {"title": "PhysProof companion papers",
             "id": "Papers/",
             "type": "original-proof",
             "relationship": "other",
             "note": ("Theorems first stated in these papers are proved, or admitted by name, in "
                      "the library. Authorship differs by paper: see the \\author line of each "
                      "Papers/<slug>/main.tex.")},
        ],
        "related_formalizations": [
            {"id": ml_url, "relationship": "builds-on",
             "note": "pinned at %s in lake-manifest.json" % ml_rev},
            qi_rel,
        ],
        "classification": {"arxiv": ["math-ph", "hep-th", "quant-ph", "math.FA", "math.OA"]},
        "status": {
            "scope": ("Physics foundations, QFT axiomatics and constructive targets, Lie groups, "
                      "quantum information, computation and metatheory. Headline targets are stated; "
                      "not all are proved."),
            "sorry_count": sorry_total,
            "axioms": KERNEL + sorted(carriers),
            "main_results": main_results,
        },
        "automation": {
            "methods": [
                {"method": "autonomous", "models": ["Claude"],
                 "framework": "Claude Code (session loop and worker threads)"},
                {"method": "autonomous", "models": ["Codex"],
                 "framework": "Codex autonomous loop (scripts/session-loop.sh) and worker tasks"},
                {"method": "autonomous", "models": ["Gemini"],
                 "framework": "Antigravity loop integrator and Gemini CLI workers"},
                {"method": "other",
                 "prompting_notes": ("Mischa directs the work and approves level-3 changes; he does "
                                     "not write the proofs.")},
            ],
            "notes": ("project.authors names the human of record, which departs from the schema's "
                      "description of authors as who did the formalization: the proofs were written "
                      "by the AI seats listed under methods. Seat attribution is per commit and per "
                      "continuity record."),
        },
        "fidelity": {"divergences": divergence},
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
        "# at %s (%s), %s; generator sha256 %s%s. Inputs:" % (
            head[:12], toolchain, datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%MZ"),
            gen_sha, gen_dirty),
        store_stamp(".axiom-stratification.json", strat),
        store_stamp(".axiom-closure-census.json", census),
        store_stamp(".sorry-db", sdb),
        ("#   %s: generated %s" % (decl_index_path, index_stamp)) if index is not None
        else "#   decl index: absent at %s" % decl_index_path,
        "# Local draft: publishing it is Mischa's decision (ruling 4y, 2026-11-09).",
        "# Do not edit by hand; regenerate.",
    ]
    return yaml_doc, header


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--out", type=Path, default=None,
                    help="write here; refused inside any git work tree")
    ap.add_argument("--review-status", default="agent-reviewed", choices=REVIEW_CHOICES,
                    help="the published wording is Mischa's choice")
    ap.add_argument("--decl-index", type=Path, default=ROOT / ".decl-index.json",
                    help="declaration index (generated at deploy) used to resolve main_results")
    ap.add_argument("--schema", type=Path, default=None,
                    help="validate against this v0.4 JSON schema (needs jsonschema)")
    args = ap.parse_args()
    if "--decl-index" in " ".join(sys.argv) and not args.decl_index.is_file():
        print("--decl-index %s does not exist" % args.decl_index, file=sys.stderr)
        return 2
    if args.out and (not args.out.resolve().parent.is_dir() or args.out.resolve().is_dir()):
        print("--out %s: parent directory missing or target is a directory" % args.out, file=sys.stderr)
        return 2
    if args.out and inside_a_checkout(args.out):
        print("refusing to write inside a git checkout (%s): output stays local; publishing is "
              "Mischa's decision" % args.out.resolve(), file=sys.stderr)
        return 2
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
        target = args.out.resolve()
        if inside_a_checkout(target):  # re-check right before writing (symlink swaps)
            print("refusing to write inside a git checkout (%s)" % target, file=sys.stderr)
            return 2
        # Write a temp file beside the target and rename it into place: a rename replaces the
        # directory entry, so a hardlink to a tracked file is never written through.
        fd, tmp = tempfile.mkstemp(prefix=".formalization-", dir=str(target.parent))
        with os.fdopen(fd, "w", encoding="utf-8") as fh:
            fh.write(text)
        os.replace(tmp, target)
    else:
        sys.stdout.write(text)
    return 0


if __name__ == "__main__":
    sys.exit(main())
