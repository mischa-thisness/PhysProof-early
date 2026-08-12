#!/usr/bin/env python3
"""
register-axiom-discharged.py — Merge silent axiom-discharge findings into .sorry-db.

`scripts/sorry-scan.sh` only finds theorems with literal `sorry` tokens, so
theorems whose proof body is a direct axiom invocation (the "placeholder"
pattern introduced in session 244) are invisible to the tracker. Session 247's
audit flagged 60 such silent findings.

This post-processor closes that gap. It reads `.axiom-discharge-report.json`
AND the high-severity findings of `.conclusion-defeq-report.json`, diffs
against `.sorry-db`, and registers any finding not already tracked as
a new entry following the existing convention:

**s813 repair — the registrar was blind to half the classifier's input.**
Session 797 added `detect-conclusion-defeq-axiom.py` (the semantic detector
for discharge that dodges the first-token syntactic pattern) and wired its
HIGH findings into `classify-proof-kind.py`'s `axiom_discharged_set` — but
NOT into this registrar, which read only the syntactic report. A finding
that only the semantic detector sees could therefore never be registered,
so `silent_findings.axiom_discharged` could never return to 0 for that
class. It sat at 1 from s798 to s813 (`jost_cpt_theorem`, whose in-source
CLASSIFICATION comment s797 had already corrected to `axiom_discharged` —
the comment was right and nothing consumed it). One-sided wiring: the same
shape as the s803 `#axiom_carriers` private-name blind spot.

The two sources are deduped by declaration name; semantic-only findings are
tagged `conclusion-defeq` so their provenance stays visible in `.sorry-db`.

    status:          "done"
    kind:            "theorem"
    sorry_count:     0
    proof_kind:      "axiom_discharged"   (classify-proof-kind.py re-derives)

The entry schema matches what `sorry-scan.sh` produces for done-without-sorry
entries, so subsequent scans preserve it via the "already-done, no current
sorry" branch at scripts/sorry-scan.sh:400.

Idempotent: re-running only adds missing entries; existing rows are left alone.

Usage:
    python3 scripts/register-axiom-discharged.py              # merge silently
    python3 scripts/register-axiom-discharged.py --dry-run    # preview only
    python3 scripts/register-axiom-discharged.py --verbose    # list each new entry
"""

import argparse
import json
import os
import re
import sys
import tempfile
from datetime import datetime, timezone

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SORRY_DB = os.path.join(PROJECT_DIR, ".sorry-db")
REPORT = os.path.join(PROJECT_DIR, ".axiom-discharge-report.json")
CONCLUSION_DEFEQ_REPORT = os.path.join(
    PROJECT_DIR, ".conclusion-defeq-report.json")

sys.path.insert(0, os.path.join(PROJECT_DIR, "scripts"))
from _sorry_stats import recount_stats  # noqa: E402

DIFFICULTY_MARKER_RE = re.compile(r"DIFFICULTY:\s*(.+)", re.IGNORECASE)
# Longest-match-first so "very hard" beats "hard", "medium-hard" beats "hard"
DIFFICULTY_TOKENS = [
    ("clay", "clay"),
    ("very-hard", "very-hard"),
    ("very hard", "very-hard"),
    ("medium-hard", "medium-hard"),
    ("medium hard", "medium-hard"),
    ("beyond", "very-hard"),
    ("trivial", "trivial"),
    ("medium", "medium"),
    ("easy", "easy"),
    ("hard", "hard"),
]


def load_json(path):
    with open(path, "r") as fh:
        return json.load(fh)


def extract_hints(filepath, decl_line):
    """Parse docstring + nearby SORRY STATUS/DIFFICULTY/REFERENCE/STRATEGY hints.

    Returns dict with keys: description, strategy, reference, difficulty.
    """
    full_path = os.path.join(PROJECT_DIR, filepath)
    try:
        with open(full_path, "r", encoding="utf-8") as fh:
            lines = fh.readlines()
    except (OSError, UnicodeDecodeError):
        return {"description": "", "strategy": "", "reference": "", "difficulty": "unknown"}

    decl_idx = decl_line - 1

    description = ""
    for i in range(max(0, decl_idx - 15), decl_idx):
        ls = lines[i].strip()
        if ls.startswith("/--"):
            doc_lines = []
            for j in range(i, min(len(lines), decl_idx)):
                doc_lines.append(lines[j].strip())
                if "-/" in lines[j]:
                    break
            description = " ".join(doc_lines)
            description = re.sub(r"/--\s*", "", description)
            description = re.sub(r"\s*-/.*", "", description)
            description = description[:200]
            break

    context_start = decl_idx
    context_end = min(decl_idx + 15, len(lines))
    context = "".join(lines[context_start:context_end])

    difficulty = "unknown"
    dm = DIFFICULTY_MARKER_RE.search(context)
    if dm:
        tail = dm.group(1).strip().lower()
        for token, value in DIFFICULTY_TOKENS:
            if tail.startswith(token):
                difficulty = value
                break

    strategy = ""
    sm = re.search(r"STRATEGY:\s*(.+)", context)
    if sm:
        strategy = sm.group(1).strip()[:300]

    reference = ""
    rm = re.search(r"REFERENCE:\s*(.+)", context)
    if rm:
        reference = rm.group(1).strip()[:200]

    return {
        "description": description,
        "strategy": strategy,
        "reference": reference,
        "difficulty": difficulty,
    }


def build_entry(finding, hints):
    """Construct a sorry-db entry for a silent axiom-discharge finding."""
    decl = finding["theorem"]
    return {
        "file": finding["file"],
        "line": finding["line"],
        "name": f"theorem {decl}",
        "kind": "theorem",
        "decl_name": decl,
        "status": "done",
        "difficulty": hints["difficulty"],
        "sorry_count": 0,
        "description": hints["description"],
        "strategy": hints["strategy"],
        "reference": hints["reference"],
        "estimated_lines": 0,
        "blocked_by": [],
        "blocks": [],
        "attempts": 0,
        "last_attempt": None,
        "last_attempt_notes": "",
        "tags": ["axiom-discharged"] + (["conclusion-defeq"]
                 if finding.get("_source") == "conclusion-defeq" else []),
        "dummy_model_candidate": None,
        "is_axiom_candidate": False,
        "downgrade_strategy": "",
        "universe_polymorphism": [],
        "missing_typeclasses": [],
        "known_elaborator_errors": f"placeholder axiom: {finding['axiom']}",
        "required_mathlib_imports": [],
        "external_tracker_url": "",
        "statement_typechecks": True,
        "attempt_history": [],
        "proof_kind": "axiom_discharged",
    }


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--dry-run", action="store_true", help="preview without writing")
    ap.add_argument("--verbose", action="store_true", help="list each new entry")
    ap.add_argument("--strict", action="store_true",
                    help="exit nonzero if any known finding is still untracked "
                         "after the merge (one-sided-wiring gate, s813)")
    args = ap.parse_args()

    if not os.path.exists(REPORT):
        print(f"Missing report: {REPORT}", file=sys.stderr)
        print("Run `python3 scripts/detect-axiom-discharge.py` first.", file=sys.stderr)
        return 2

    if not os.path.exists(SORRY_DB):
        print(f"Missing sorry-db: {SORRY_DB}", file=sys.stderr)
        return 2

    db = load_json(SORRY_DB)
    report = load_json(REPORT)

    sorrys = db.get("sorrys", [])
    known_decls = {s.get("decl_name") for s in sorrys if s.get("decl_name")}
    known_names = {s.get("name") for s in sorrys if s.get("name")}
    known_file_line = {(s.get("file"), s.get("line")) for s in sorrys if s.get("file")}

    # s813: the classifier's axiom_discharged_set is the UNION of the
    # syntactic report and the HIGH findings of the semantic
    # conclusion-defeq report. Register against the same union, or silent
    # findings from the semantic detector can never be cleared.
    findings = list(report.get("findings", []))
    seen_decls = {f.get("theorem") for f in findings}
    defeq = load_json(CONCLUSION_DEFEQ_REPORT) if os.path.exists(
        CONCLUSION_DEFEQ_REPORT) else {}
    defeq_added = 0
    for f in defeq.get("findings", []):
        if f.get("severity") != "high":
            continue
        if f.get("theorem") in seen_decls:
            continue
        g = dict(f)
        g["_source"] = "conclusion-defeq"
        findings.append(g)
        seen_decls.add(f.get("theorem"))
        defeq_added += 1
    # s813 TRIPWIRE — always print the per-source census, not just under
    # --verbose. The bug this repairs was a source silently missing from
    # this registrar for fifteen sessions; a source that drops to 0 is now
    # visible in every `make end` log rather than only in a metric nobody
    # reads. `--strict` turns "still untracked after merging" into a
    # nonzero exit for callers that want it as a gate.
    n_syn = len(report.get("findings", []))
    n_defeq_high = sum(1 for f in defeq.get("findings", [])
                       if f.get("severity") == "high")
    print(f"register-axiom-discharged sources: syntactic={n_syn} "
          f"conclusion-defeq-high={n_defeq_high} "
          f"(+{defeq_added} not already in syntactic) union={len(findings)}")
    if n_defeq_high == 0 and os.path.exists(CONCLUSION_DEFEQ_REPORT):
        print("  NOTE: conclusion-defeq report present but contributed 0 HIGH "
              "findings — verify the detector ran, do not assume clean.")

    new_entries = []
    for f in findings:
        decl = f["theorem"]
        name_with_kind = f"theorem {decl}"
        if decl in known_decls or name_with_kind in known_names:
            continue
        if (f["file"], f["line"]) in known_file_line:
            continue
        hints = extract_hints(f["file"], f["line"])
        new_entries.append(build_entry(f, hints))

    if args.verbose or args.dry_run:
        print(f"Silent axiom-discharge findings to register: {len(new_entries)}")
        for e in new_entries:
            diff = e["difficulty"] if e["difficulty"] != "unknown" else "?"
            print(f"  [{diff:>10}] {e['file']}:{e['line']}  {e['decl_name']}")

    if not new_entries:
        print(f"Nothing to register — all {len(findings)} findings already tracked.")
        return 0

    if args.strict and args.dry_run:
        print(f"STRICT: {len(new_entries)} finding(s) untracked — a detector is "
              f"wired into the classifier but not into this registrar.",
              file=sys.stderr)
        return 1

    if args.dry_run:
        print(f"(dry-run) would add {len(new_entries)} entries.")
        return 0

    sorrys.extend(new_entries)
    sorrys.sort(key=lambda s: (s.get("file", ""), s.get("line", 0)))
    db["sorrys"] = sorrys

    # Canonical recount (shared with update-sorry.py / sorry-scan.sh semantics):
    # total = OPEN entries, done = genuine done excluding vacuous. Recounting
    # inline with total=len(all entries) corrupted the honest-count headline
    # the briefing composer reads from .sorry-db['stats'] (s647 audit).
    stats = recount_stats(db)
    stats["last_register_axiom_discharged"] = datetime.now(timezone.utc).isoformat()

    # Atomic write with JSON validation
    with tempfile.NamedTemporaryFile(
        "w", dir=PROJECT_DIR, suffix=".sorry-db.tmp", delete=False
    ) as tmp:
        json.dump(db, tmp, indent=2)
        tmp_path = tmp.name
    try:
        with open(tmp_path) as fh:
            json.load(fh)
    except json.JSONDecodeError as e:
        os.unlink(tmp_path)
        print(f"JSON validation failed after write: {e}", file=sys.stderr)
        return 1
    os.replace(tmp_path, SORRY_DB)

    print(f"Registered {len(new_entries)} silent axiom-discharge findings in .sorry-db.")
    print(f"  Total entries now: {len(sorrys)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
