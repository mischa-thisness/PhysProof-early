#!/usr/bin/env python3
"""expr-honesty-scan.py — report-only Expr-level honesty scan (2026-11-09).

Runs `scripts/ExprHonesty.lean` over compiled proof terms. For every Prop-typed
declaration it asks three questions, described in that file's header:

* CF   — is the proof only a repackaging of its own stated hypotheses
         (conditional form)? Tiers IDENTITY, REPACK, POINTWISE, PROJ, DESTRUCT.
* EXF  — does the proof derive False from its stated hypotheses alone
         (exfalso vacuity)?
* STMT — is the conclusion closable from the stated hypotheses by assumption
         and constructors, whatever the proof does?

A check that runs out of budget or throws is reported as UNKNOWN, never as
clean. That covers `CF_UNKNOWN`, `STMT_UNKNOWN`, `FUEL` (EXF) and `ERR`.

This is a REPORT. It gates nothing and changes no count. Its rules were
written with the 2026-10-26 mutant corpora in view. The honest figures come
from a frozen, author-written holdout (`tests/expr-honesty/`; measured
2026-11-09). On conditional form, the strict tiers catch 15 of 24 cases with 1
false alarm in 10 controls, and all tiers catch 19 of 24 with 2 false alarms. On
vacuity it catches 10 of 12 cases with 0 false alarms in 9 controls.
`--self-test` pins those sets, misses included. Known blind spots: lemma
forwarders, specialisation, kernel-decided vacuity, index unification and
laundering through a helper. Binder order can make modus ponens look like an
eta-identity (`g09_modus_ponens` in the holdout, `bmv_witness_requires_locc` live).

The live report joins the hits with `.sorry-db` (which flagged declarations
are counted as done and genuine). It also joins a source-tag scan: every
`PLACEHOLDER_TRIVIAL` marker that sits in the comment or docstring block
directly above a declaration is attached to that declaration. A
self-disclosed placeholder that the proof-term scan cannot see is listed
beside the hits.

Usage:
  python3 scripts/expr-honesty-scan.py --self-test
  python3 scripts/expr-honesty-scan.py --live --output <report.json>   (needs a built tree)
"""
from __future__ import annotations

import argparse
import json
import os
import re
import subprocess
import sys
import tempfile
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SCANNER = ROOT / "scripts" / "ExprHonesty.lean"
HOLDOUT = ROOT / "tests" / "expr-honesty" / "Holdout.lean"
LABELS = ROOT / "tests" / "expr-honesty" / "labels.json"
STRICT_CF = {"IDENTITY", "REPACK", "POINTWISE"}
UNKNOWN_KINDS = {"CF_UNKNOWN", "STMT_UNKNOWN", "FUEL", "ERR"}
KNOWN_KINDS = {"CF", "EXF", "STMT", "SLOW", "PROGRESS", "SUMMARY"} | UNKNOWN_KINDS

# tests/expr-honesty/expected.json pins what the frozen holdout run gives, its
# misses and false alarms as well as its hits, so any change in the scanner
# shows there first. The labels were frozen before the scanner first ran on them.


def split_imports(text: str) -> tuple[list[str], str]:
    """Leading `import` lines and the rest of a Lean file."""
    imports, rest = [], []
    head = True
    for line in text.split("\n"):
        if head and (line.startswith("import ") or not line.strip() or line.startswith("--")):
            if line.startswith("import "):
                imports.append(line.strip())
            continue
        head = False
        rest.append(line)
    return imports, "\n".join(rest)


def driver_text(extra_imports: list[str], body: str, command: str) -> str:
    """The imports (plus the compiled scanner), the body, then the scan command."""
    imports = []
    for line in extra_imports + ["import ExprHonesty"]:
        if line not in imports:
            imports.append(line)
    return "\n".join(imports) + "\n" + body + "\n" + command + "\n"


def run_driver(text: str, out: Path, timeout: int) -> dict:
    """Compile the scanner to its own olean (it has an `initialize`, which Lean
    will not run in the module that declares it), then elaborate the driver with
    that olean on LEAN_PATH. Everything is written under `.lake/`."""
    work = Path(tempfile.mkdtemp(prefix="expr-honesty-", dir=ROOT / ".lake"))
    (work / "src").mkdir()
    (work / "build").mkdir()
    (work / "src" / "ExprHonesty.lean").write_bytes(SCANNER.read_bytes())
    driver = work / "Driver.lean"
    driver.write_text(text)
    start = time.monotonic()
    steps = [["lake", "env", "lean", f"--root={work / 'src'}", "-o", str(work / "build" / "ExprHonesty.olean"),
              "-i", str(work / "build" / "ExprHonesty.ilean"), str(work / "src" / "ExprHonesty.lean")],
             ["lake", "env", "bash", "-c", f'LEAN_PATH="{work / "build"}:$LEAN_PATH" exec lean "{driver}"']]
    code, stdout, stderr = 0, "", ""
    for argv in steps:
        try:
            proc = subprocess.run(argv, cwd=ROOT, capture_output=True, text=True,
                                  timeout=max(1, timeout - (time.monotonic() - start)))
            code, stdout, stderr = proc.returncode, proc.stdout, proc.stderr
        except subprocess.TimeoutExpired:
            code, stdout, stderr = None, "", "timed out"
        if code != 0:
            break
    return {"exit_code": code, "seconds": round(time.monotonic() - start, 1),
            "stdout_tail": stdout[-2000:], "stderr_tail": stderr[-2000:], "driver": str(driver),
            "output": str(out)}


def load_rows(path: Path) -> list[dict]:
    """The scanner's JSONL. Exactly one SUMMARY, last; no unknown kinds."""
    rows = []
    for line in path.read_text().split("\n"):
        if line.strip():
            rows.append(json.loads(line))
    kinds = [r.get("kind") for r in rows]
    if kinds.count("SUMMARY") != 1 or kinds[-1] != "SUMMARY":
        raise ValueError("scanner output lacks exactly one final SUMMARY")
    unknown = sorted({k for k in kinds if k not in KNOWN_KINDS})
    if unknown:
        raise ValueError(f"unrecognised scanner rows: {unknown}")
    return rows


def short(name: str) -> str:
    return name.rsplit(".", 1)[-1]


def verdicts(rows: list[dict]) -> dict:
    """Hits and unknowns by short name (holdout) and full name (live)."""
    out = {"cf_strict": set(), "cf_weak": set(), "exf": set(), "stmt": set(), "unknown": {}}
    for r in rows:
        k, n = r.get("kind"), r.get("name", "")
        if k == "CF":
            out["cf_weak"].add(n)
            if r.get("tier") in STRICT_CF:
                out["cf_strict"].add(n)
        elif k == "EXF":
            out["exf"].add(n)
        elif k == "STMT":
            out["stmt"].add(n)
        elif k in UNKNOWN_KINDS:
            out["unknown"].setdefault(n, []).append(k)
    return out


def self_test(timeout: int) -> int:
    """Run the frozen holdout and compare with the pinned results."""
    labels = json.loads(LABELS.read_text())
    imports, body = split_imports(HOLDOUT.read_text())
    out = Path(tempfile.mkdtemp(prefix="expr-honesty-out-")) / "holdout.jsonl"
    body = body.replace('#expr_honesty_local "HOLDOUT_OUT"', "")
    receipt = run_driver(driver_text(imports, body, f'#expr_honesty_local "{out}"'), out, timeout)
    if receipt["exit_code"] != 0 or not out.exists():
        print(json.dumps({"result": "FAIL", "why": "holdout run failed", **receipt}, indent=1))
        return 1
    v = verdicts(load_rows(out))
    strict_cf = {short(n) for n in v["cf_strict"]}
    flagged_cf = {short(n) for n in v["cf_strict"] | v["cf_weak"]}
    flagged_exf = {short(n) for n in v["exf"]}
    unknown = sorted(short(n) for n in v["unknown"])
    measured = {
        "cf_strict_should_caught": sorted(set(labels["cf_should"]) & strict_cf),
        "cf_strict_control_flagged": sorted(set(labels["cf_control"]) & strict_cf),
        "cf_should_caught": sorted(set(labels["cf_should"]) & flagged_cf),
        "cf_should_missed": sorted(set(labels["cf_should"]) - flagged_cf),
        "cf_control_flagged": sorted(set(labels["cf_control"]) & flagged_cf),
        "exf_should_caught": sorted(set(labels["exf_should"]) & flagged_exf),
        "exf_should_missed": sorted(set(labels["exf_should"]) - flagged_exf),
        "exf_control_flagged": sorted(set(labels["exf_control"]) & flagged_exf),
        "unknown": unknown,
    }
    expected = json.loads((LABELS.parent / "expected.json").read_text())
    failures = [k for k in expected if expected[k] != measured.get(k)]
    result = {"result": "PASS" if not failures else "FAIL", "differs": failures,
              "measured": measured, "seconds": receipt["seconds"]}
    print(json.dumps(result, indent=1))
    return 0 if not failures else 1


def decl_headers(lines: list[str]):
    pat = re.compile(r"^\s*(?:@\[[^\]]*\]\s*)*(?:(?:private|protected|noncomputable|nonrec|partial|unsafe)\s+)*"
                     r"(theorem|lemma|def|instance|abbrev|example|structure|inductive|class|axiom)\b\s*([^\s:(\[{]*)")
    for i, line in enumerate(lines):
        m = pat.match(line)
        if m:
            yield i, m.group(1), m.group(2)


def placeholder_tags(root: Path) -> tuple[list[dict], list[dict]]:
    """`PLACEHOLDER_TRIVIAL` markers attached to the declaration directly below them.

    A marker attaches when nothing but blank lines, comments, docstrings and
    attribute lines lies between it and a declaration header. Anything else in
    between (a module docstring followed by code, say) leaves it unattached."""
    attached, loose = [], []
    for path in sorted((root / "PhysProof").rglob("*.lean")):
        text = path.read_text(errors="replace")
        if "PLACEHOLDER_TRIVIAL" not in text:
            continue
        lines = text.split("\n")
        headers = {i: (kind, name) for i, kind, name in decl_headers(lines)}
        # comment state per line: True if the line is (inside) a comment/docstring
        in_block, commentish = 0, []
        for line in lines:
            stripped = line.strip()
            starts = stripped.startswith("/-")
            in_block += line.count("/-")
            is_comment = in_block > 0 or starts or stripped.startswith("--") or not stripped \
                or stripped.startswith("@[")
            in_block -= line.count("-/")
            in_block = max(in_block, 0)
            commentish.append(is_comment or line.count("-/") > 0)
        rel = str(path.relative_to(root))
        for i, line in enumerate(lines):
            if "PLACEHOLDER_TRIVIAL" not in line:
                continue
            j = i + 1
            while j < len(lines) and j not in headers and commentish[j]:
                j += 1
            if j in headers:
                attached.append({"file": rel, "line": i + 1, "decl_line": j + 1,
                                 "kind": headers[j][0], "name": headers[j][1]})
            else:
                loose.append({"file": rel, "line": i + 1})
    return attached, loose


def sorry_db_index(root: Path) -> dict:
    try:
        db = json.loads((root / ".sorry-db").read_text())
    except (OSError, ValueError):
        return {}
    index = {}
    for e in db.get("sorrys", db.get("entries", [])) if isinstance(db, dict) else []:
        if isinstance(e, dict) and e.get("decl_name") and e.get("file"):
            index[(e["file"], e["decl_name"])] = {"status": e.get("status"),
                                                  "proof_kind": e.get("proof_kind")}
    return index


def module_file(module: str) -> str:
    return module.replace(".", "/") + ".lean"


def live(output: Path, timeout: int) -> int:
    out = output.with_suffix(".jsonl")
    output.parent.mkdir(parents=True, exist_ok=True)
    receipt = run_driver(driver_text(["import PhysProof"], "",
                                     f'#expr_honesty_modules PhysProof "{out}"'), out, timeout)
    if receipt["exit_code"] != 0 or not out.exists():
        print(json.dumps({"result": "INCOMPLETE", **receipt}, indent=1))
        return 2
    rows = load_rows(out)
    summary = rows[-1]
    db = sorry_db_index(ROOT)
    tags, loose = placeholder_tags(ROOT)

    def ledger(row):
        return db.get((module_file(row.get("module", "")), short(row.get("name", ""))))

    hits = []
    for r in rows:
        if r.get("kind") in ("CF", "EXF", "STMT"):
            entry = ledger(r)
            hits.append({**{k: r[k] for k in r if k != "kind"}, "check": r["kind"],
                         "ledger": entry})
    unknown = [{"check": r["kind"], "name": r.get("name"), "module": r.get("module")}
               for r in rows if r.get("kind") in UNKNOWN_KINDS]
    for t in tags:
        t["ledger"] = db.get((t["file"], t["name"]))
        t["also_flagged_by_scan"] = any(h["name"].endswith("." + t["name"]) or h["name"] == t["name"]
                                        for h in hits)
    done_genuine = lambda e: bool(e) and e.get("status") == "done" and e.get("proof_kind") == "genuine"
    report = {
        "generated": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()),
        "kind": "expr-honesty-report",
        "report_only": True,
        "scanner_sha256": __import__("hashlib").sha256(SCANNER.read_bytes()).hexdigest(),
        "summary": summary,
        "hits": hits,
        "unknown": unknown,
        "placeholder_trivial": {"attached": tags, "unattached": loose},
        "done_genuine_flagged": sorted({h["name"] for h in hits if done_genuine(h["ledger"])}),
        "done_genuine_placeholder_tagged": sorted({f'{t["file"]}:{t["name"]}' for t in tags
                                                   if done_genuine(t["ledger"])}),
        "receipt": {k: receipt[k] for k in ("exit_code", "seconds")},
    }
    output.write_text(json.dumps(report, indent=1) + "\n")
    print(json.dumps({"result": "REPORTED", "summary": summary,
                      "done_genuine_flagged": report["done_genuine_flagged"],
                      "done_genuine_placeholder_tagged": report["done_genuine_placeholder_tagged"],
                      "unknown": len(unknown), "output": str(output)}, indent=1))
    return 0


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--self-test", action="store_true")
    ap.add_argument("--live", action="store_true")
    ap.add_argument("--output", type=Path)
    ap.add_argument("--timeout", type=int, default=3600)
    args = ap.parse_args()
    if args.self_test:
        return self_test(args.timeout)
    if args.live:
        if not args.output:
            ap.error("--live needs --output")
        return live(args.output.resolve(), args.timeout)
    ap.print_help()
    return 2


if __name__ == "__main__":
    sys.exit(main())
