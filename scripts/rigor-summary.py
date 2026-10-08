#!/usr/bin/env python3
"""
rigor-summary.py — aggregate the nine rigor detectors into one artefact.

Reads each detector's own report dotfile, extracts a uniform
{critical, high, medium, low, informational, total, scope} row, and writes
`.rigor-suite.json`. `push-dashboard.sh` folds that into
`intelligence['rigor_suite']`, which the header's `rigor` pill and its
metric-report modal render.

WHY A SEPARATE AGGREGATOR, AND NOT A ROW IN THE HONESTY SELF-TEST

`scripts/test-honesty-detectors.py` answers "do the fraud detectors still
catch their planted frauds?" — a pass/fail regression gate on the FIVE
original honest-count detectors. This suite answers a different question:
"how much unaddressed rigor debt is currently visible?" Those are different
numbers with different good directions. Honesty self-test wants 5/5 forever;
the rigor suite wants its findings to go DOWN, and a rising denominator
(more detectors) is the good direction there too. Folding them together
would average a gate with a backlog.

The one number they share is fixture health: every rigor detector ships a
planted-fraud fixture with positives AND negative controls, and
`make rigor-selftest` runs all nine. `--check-selftests` re-runs them here so
the dashboard can show "9/9 fixtures pass" beside the finding counts —
a detector whose fixture fails is not evidence of anything.

HONESTY NOTE ON THE HEADLINE NUMBER

The total is a sum over heterogeneous detectors and is NOT a quality score.
`construction-tautology` reports 190 findings of which roughly half are
DISCLOSED (the project's honest idiom working as intended), while
`measurement-hygiene`'s 2 criticals are real data defects. Summing them
produces a number that moves for the wrong reasons. `--summary` therefore
leads with the severity split and the per-detector table, and the JSON keeps
`total_findings` next to `actionable` (critical + high only) so a consumer
cannot accidentally quote the inflated figure. The dashboard modal shows
actionable, not total.

RE-MEASURING THE INPUTS (s920, R4 of META/s920-header-freshness/DESIGN.md)

Plain runs only ADD UP the nine report dotfiles. `--refresh-stale` first
re-runs, in parallel, every detector whose report is missing, unreadable,
or whose inputs changed since this aggregator last ran it, using the
detector's own `--summary` recipe (the Makefile's; it exits 0 on findings).
"Inputs changed" is an input fingerprint (scripts/_input_fingerprint.py):
PhysProof/**/*.lean by (path, size, mtime_ns), the detector script and the
shared Lean lexers it imports, plus the `sorrys[].{decl_name|name, status}`
projection of `.sorry-db` for orphan-premise (the only part it reads). The
fingerprint and the sha256 of the report it produced are kept under the
top-level `refresh` key of `.rigor-suite.json`, so a report rewritten by
anything else (`make rigor`, a merge from the other seat) is re-measured
rather than trusted. A detector that exits non-zero, or exits 0 without
rewriting its report, fails the run (exit 1) and nothing is aggregated. When no detector had to run and the aggregate is
unchanged apart from its `generated` stamp, the tracked file is left
byte-identical. The dashboard refresh helper
(scripts/refresh-dashboard-metrics.sh) runs this mode on every publish.

Usage:
    python3 scripts/rigor-summary.py                 # human table
    python3 scripts/rigor-summary.py --summary       # one line
    python3 scripts/rigor-summary.py --json
    python3 scripts/rigor-summary.py --check-selftests
    python3 scripts/rigor-summary.py --refresh-stale --summary
"""

import argparse
import hashlib
import json
import os
import subprocess
import sys
from datetime import datetime, timezone

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
REPORT_PATH = os.path.join(PROJECT_DIR, ".rigor-suite.json")
sys.path.insert(0, os.path.join(PROJECT_DIR, "scripts"))
from _input_fingerprint import fingerprint  # noqa: E402

# Shared modules the detectors import; a change to them can change findings.
SHARED_LEXERS = ["scripts/_lean_decl_re.py", "scripts/_lean_comments.py"]
DETECTOR_TIMEOUT = 600

# (key, label, script, report dotfile, family, what it asks)
DETECTORS = [
    ("dimensional-homogeneity", "Dimensional homogeneity",
     "detect-dimensional-inconsistency.py", ".dimensional-consistency-report.json",
     "physics", "Are units homogeneous, and do Measurement tags match reality?"),
    ("measurement-hygiene", "Measurement hygiene",
     "detect-measurement-hygiene.py", ".measurement-hygiene-report.json",
     "physics", "Is the experimental data metrologically coherent?"),
    ("empirical-slack", "Empirical discrimination",
     "detect-empirical-slack.py", ".empirical-slack-report.json",
     "physics", "How many decades of room did this test have before it failed?"),
    ("unfalsifiable-prediction", "Unfalsifiable prediction",
     "detect-unfalsifiable-prediction.py", ".unfalsifiable-prediction-report.json",
     "physics", "Could any experimental outcome trigger this falsifier?"),
    ("construction-tautology", "Construction tautology",
     "detect-construction-tautology.py", ".construction-tautology-report.json",
     "honesty", "Was the correspondence proved, or stipulated and read back?"),
    ("kernel-trust", "Kernel trust",
     "detect-kernel-trust-extension.py", ".kernel-trust-report.json",
     "honesty", "Machine-checked, or kernel-checked?"),
    ("conjunct-independence", "Conjunct independence",
     "detect-conjunct-dependence.py", ".conjunct-independence-report.json",
     "honesty", "Has an n-condition predicate earned its advertised arity?"),
    ("orphan-premise", "Orphan premise",
     "detect-orphan-premise.py", ".orphan-premise-report.json",
     "honesty", "Can anything in the corpus supply this hypothesis?"),
    ("phantom-enforcement", "Phantom enforcement",
     "detect-phantom-enforcement.py", ".phantom-enforcement-report.json",
     "honesty", 'Does "the type system enforces this" have a mechanism behind it?'),
]

SEVERITIES = ("critical", "high", "medium", "low", "informational")


def _iter_findings(obj, depth=0):
    """Yield every dict that looks like a finding, wherever it is nested.

    Detectors were written independently and put their findings under
    different keys (`findings`, `undisclosed`, `measurement_findings`, …).
    Rather than hardcode nine shapes — which would silently read zero the
    day one of them is renamed — walk the structure and take any dict
    carrying a `severity`.
    """
    if depth > 4:
        return
    if isinstance(obj, dict):
        if "severity" in obj and isinstance(obj.get("severity"), str):
            yield obj
            return
        for v in obj.values():
            yield from _iter_findings(v, depth + 1)
    elif isinstance(obj, list):
        for v in obj:
            yield from _iter_findings(v, depth + 1)


# Two detectors deliberately do NOT grade on the critical/high/… scale, and
# forcing them onto it would misrepresent their design:
#
#   empirical-slack        grades DISCRIMINATING / WEAK / NON_DISCRIMINATING /
#                          UNFALSIFIABLE_BY_WIDTH — a spectrum, not a defect
#                          severity. A WEAK claim is not a bug.
#   conjunct-independence  emits `evidence_strength` in {weak, moderate} and
#                          refuses on principle to assert dependence, so it has
#                          no "high" to report.
#
# Reading them through the severity walker returns 0, which would display as
# "this detector found nothing" — the exact silent-zero failure this file's
# docstring warns about. Each therefore gets an explicit adapter that reports
# its own vocabulary, and the row is tagged `scale: "native"` so the renderer
# shows a dash in the severity columns instead of a fabricated zero.

def _native_empirical_slack(data):
    prof = data.get("profile") or {}
    return {
        "count": len(data.get("findings") or []),
        "terms": dict(prof.get("counts") or {}),
        "median_approach_margin_decades": prof.get("median_approach_margin_decades"),
        "scored_claims": prof.get("scored_claims"),
        "note": "findings = claims flagged on the discrimination spectrum; "
                "see `profile` for the DISCRIMINATING/WEAK/NON_DISCRIMINATING split",
    }


def _native_conjunct_independence(data):
    preds = data.get("predicates") or []
    st = data.get("stats") or {}
    susp = [p for p in preds if p.get("suspicious_pairs")]
    return {
        "count": len(susp) + len(data.get("theorem_conjunctions") or [])
                 + len(data.get("instance_duplicates") or []),
        "terms": {
            "predicates_audited": st.get("predicates_with_arity_ge_3", len(preds)),
            "arity_earned": st.get("arity_earned", 0),
            "arity_partially_earned": st.get("arity_partially_earned", 0),
            "arity_unaudited": st.get("arity_unaudited", 0),
            "predicates_with_suspicious_pairs": len(susp),
            "theorem_conjunctions_flagged": len(data.get("theorem_conjunctions") or []),
            "instance_duplicates": len(data.get("instance_duplicates") or []),
        },
        "note": "evidence_strength is weak/moderate by design; this detector "
                "never asserts dependence, so it has no critical/high tier",
    }


NATIVE_ADAPTERS = {
    "empirical-slack": _native_empirical_slack,
    "conjunct-independence": _native_conjunct_independence,
}


def read_detector(key, label, script, report, family, asks):
    path = os.path.join(PROJECT_DIR, report)
    row = {
        "key": key, "label": label, "script": "scripts/" + script,
        "report": report, "family": family, "asks": asks,
        "present": False, "generated": None,
        "counts": {s: 0 for s in SEVERITIES},
        "total": 0, "actionable": 0, "scope": None,
        "scale": "native" if key in NATIVE_ADAPTERS else "severity",
        "native": None,
    }
    if not os.path.isfile(path):
        return row
    try:
        with open(path, "r", encoding="utf-8") as fh:
            data = json.load(fh)
    except (OSError, json.JSONDecodeError):
        return row
    row["present"] = True
    row["generated"] = data.get("generated")
    for f in _iter_findings(data):
        sev = f.get("severity")
        if sev in row["counts"]:
            row["counts"][sev] += 1
    if row["scale"] == "native":
        row["native"] = NATIVE_ADAPTERS[key](data)
        row["total"] = row["native"]["count"]
        row["actionable"] = 0        # no severity tier by design; never summed
    else:
        row["total"] = sum(row["counts"].values())
        row["actionable"] = row["counts"]["critical"] + row["counts"]["high"]
    stats = data.get("stats") or {}
    for k in ("files_scanned", "measurements_parsed", "proof_decls_scanned",
              "type_formers_found", "escape_sites", "theorems_scanned"):
        if k in stats:
            row["scope"] = {"metric": k, "value": stats[k]}
            break
    return row


def _sorry_status_projection(db):
    """The part of `.sorry-db` detect-orphan-premise.py reads (its
    `load_sorry_db`): each sorry row's decl_name-or-name and status.

    Kept in file order, not sorted: the detector keeps the FIRST status per
    base name (`setdefault`), so a reorder can change its findings and must
    move the fingerprint."""
    rows = db.get("sorrys", []) if isinstance(db, dict) else []
    return [[str(e.get("decl_name") or e.get("name") or ""), str(e.get("status"))]
            for e in rows if isinstance(e, dict)]


def detector_input_spec(key, script):
    spec = {"tag": f"rigor-detector:{key}:v1",
            "globs": ["PhysProof/**/*.lean"],
            "files": ["scripts/" + script, *SHARED_LEXERS]}
    if key == "orphan-premise":
        spec["stores"] = [{"path": ".sorry-db", "project": _sorry_status_projection}]
    return spec


def _file_sha256(path):
    try:
        with open(path, "rb") as fh:
            return hashlib.sha256(fh.read()).hexdigest()
    except OSError:
        return None


def _report_identity(path):
    """(mtime_ns, sha256) of a report, or None when it does not exist.

    A re-run counts as having rewritten its report when either part moved:
    every write sets mtime_ns, and the bytes catch a write on a filesystem
    whose timestamps are too coarse to separate two writes."""
    try:
        mtime_ns = os.stat(path).st_mtime_ns
    except OSError:
        return None
    return (mtime_ns, _file_sha256(path))


def _report_parses(path):
    try:
        with open(path, "r", encoding="utf-8") as fh:
            json.load(fh)
        return True
    except (OSError, ValueError):
        return False


def _load_previous():
    try:
        with open(REPORT_PATH, "r", encoding="utf-8") as fh:
            prev = json.load(fh)
        return prev if isinstance(prev, dict) else {}
    except (OSError, ValueError):
        return {}


def refresh_stale(prev_refresh, log=None):
    """Re-run every detector whose report is missing/unreadable or whose
    inputs moved; return (refresh_state, ran, failures).

    Fingerprints are taken BEFORE the run, so an input that changes while a
    detector runs leaves a mismatch and is re-measured next time. A detector
    that failed gets no fingerprint in the returned state, so that state can
    never mark it current (main() also writes nothing after a failure).
    """
    log = sys.stderr if log is None else log
    prev_det = (prev_refresh or {}).get("detectors") or {}
    state, todo = {}, []
    for key, _lbl, script, report, _fam, _asks in DETECTORS:
        fp = fingerprint(detector_input_spec(key, script), PROJECT_DIR)
        rpath = os.path.join(PROJECT_DIR, report)
        old = prev_det.get(key) or {}
        current = (_report_parses(rpath)
                   and old.get("inputs_fingerprint") == fp
                   and old.get("report_sha256") == _file_sha256(rpath))
        state[key] = {"inputs_fingerprint": fp, "report_sha256": old.get("report_sha256")}
        if not current:
            todo.append((key, script, rpath))
    procs = []
    for key, script, rpath in todo:
        before = _report_identity(rpath)
        procs.append((key, rpath, before, subprocess.Popen(
            [sys.executable, os.path.join(PROJECT_DIR, "scripts", script), "--summary"],
            cwd=PROJECT_DIR, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)))
    failures = []
    for key, rpath, before, proc in procs:
        fp = state[key]["inputs_fingerprint"]
        state[key]["inputs_fingerprint"] = None     # restored only on success
        try:
            out, err = proc.communicate(timeout=DETECTOR_TIMEOUT)
        except subprocess.TimeoutExpired:
            proc.kill()
            out, err = proc.communicate()
            failures.append(f"{key}: timed out after {DETECTOR_TIMEOUT} s")
            continue
        if proc.returncode != 0:
            failures.append(f"{key}: exit {proc.returncode}: {(err or out).strip()[-400:]}")
            continue
        if not _report_parses(rpath):
            failures.append(f"{key}: exit 0 but its report {os.path.basename(rpath)} "
                            f"is missing or unreadable")
            continue
        # s920 review D2: exit 0 with the report left as it was is not a
        # measurement. Recording that report's sha256 as current would also
        # stop every later run from retrying.
        if before is not None and _report_identity(rpath) == before:
            failures.append(f"{key}: exit 0 but its report {os.path.basename(rpath)} "
                            f"was not rewritten (same mtime and bytes as before the run)")
            continue
        state[key] = {"inputs_fingerprint": fp, "report_sha256": _file_sha256(rpath)}
        if out.strip():
            print(f"  [{key}] {out.strip().splitlines()[-1]}", file=log)
    return {"detectors": state}, [k for k, _s, _r in todo], failures


def _newest_lean_mtime():
    newest = 0.0
    for dirpath, _dirnames, filenames in os.walk(os.path.join(PROJECT_DIR, "PhysProof")):
        for f in filenames:
            if f.endswith(".lean"):
                try:
                    newest = max(newest, os.path.getmtime(os.path.join(dirpath, f)))
                except OSError:
                    pass
    return newest


def _iso_epoch(value):
    try:
        dt = datetime.fromisoformat(str(value).replace("Z", "+00:00"))
    except (TypeError, ValueError):
        return None
    if dt.tzinfo is None:
        dt = dt.replace(tzinfo=timezone.utc)
    return dt.timestamp()


def _input_freshness(rows):
    """Summarise how old this aggregate's INPUTS are.

    The aggregate re-reads nine detector dotfiles; it never re-runs the
    detectors. So `generated` on this file says only when the addition was
    performed, and a freshly-stamped aggregate can be a sum of months-old
    reports — the exact freshness illusion the 2026-09-07 dashboard audit was
    chasing elsewhere. Each row already carries its own `generated` and its
    `scope.files_scanned`; this rolls them up so a consumer can see the age
    without walking the rows, and so a stale input is visible on the pill's own
    payload rather than only to someone who goes looking.

    `files_scanned_min` against the live tree is the second tell: a detector
    that last ran over 342 files has never seen the 79 added since.

    s920 (R4): a row is also stale when its report's `generated` predates the
    newest PhysProof/**/*.lean mtime, or when its report is missing. The
    scope test alone can never flag a detector without a `files_scanned`
    scope (measurement-hygiene), which is how 2 of the 5 hidden actionable
    findings of 2026-10-06 went undisclosed. `stale_reasons` says which test
    fired for each listed key.
    """
    newest_lean = _newest_lean_mtime()
    stamps = [r.get("generated") for r in rows if r.get("generated")]
    scanned = [
        r["scope"]["value"]
        for r in rows
        if isinstance(r.get("scope"), dict)
        and r["scope"].get("metric") == "files_scanned"
        and isinstance(r["scope"].get("value"), int)
    ]
    live_files = 0
    lean_root = os.path.join(PROJECT_DIR, "PhysProof")
    for _dirpath, _dirnames, filenames in os.walk(lean_root):
        live_files += sum(1 for f in filenames if f.endswith(".lean"))
    reasons = {}
    for r in rows:
        why = []
        if not r.get("present"):
            why.append("report missing or unreadable")
        scope = r.get("scope")
        if (isinstance(scope, dict) and scope.get("metric") == "files_scanned"
                and isinstance(scope.get("value"), int) and scope["value"] < live_files):
            why.append(f"scanned {scope['value']} of {live_files} live .lean files")
        if r.get("present"):
            gen = _iso_epoch(r.get("generated"))
            if gen is None:
                why.append("report has no parseable `generated` stamp")
            elif gen < newest_lean:
                why.append("generated before the newest PhysProof .lean edit")
        if why:
            reasons[r["key"]] = why
    return {
        "oldest_generated": min(stamps) if stamps else None,
        "newest_generated": max(stamps) if stamps else None,
        "files_scanned_min": min(scanned) if scanned else None,
        "files_scanned_max": max(scanned) if scanned else None,
        "live_lean_files": live_files,
        "newest_lean_mtime": (datetime.fromtimestamp(newest_lean, timezone.utc).isoformat()
                              if newest_lean else None),
        "stale_detectors": sorted(reasons),
        "stale_reasons": dict(sorted(reasons.items())),
        "note": ("`generated` on this file is when the nine reports were "
                 "ADDED UP, not when they were produced. Read "
                 "`oldest_generated` and `stale_detectors` before quoting the "
                 "headline. The dashboard refresh helper runs "
                 "`rigor-summary.py --refresh-stale`, which re-runs every "
                 "detector whose inputs changed before adding up; a plain "
                 "run re-reads the reports as they are."),
    }


def run_selftests():
    results = {}
    for key, _lbl, script, _rep, _fam, _asks in DETECTORS:
        try:
            rc = subprocess.run(
                [sys.executable, os.path.join(PROJECT_DIR, "scripts", script),
                 "--self-test"],
                cwd=PROJECT_DIR, capture_output=True, timeout=300).returncode
        except (subprocess.TimeoutExpired, OSError):
            rc = 1
        results[key] = (rc == 0)
    return results


def main():
    ap = argparse.ArgumentParser(
        description="Aggregate the nine rigor detectors into .rigor-suite.json")
    ap.add_argument("--json", action="store_true")
    ap.add_argument("--summary", action="store_true")
    ap.add_argument("--check-selftests", action="store_true",
                    help="Re-run every detector's planted-fraud fixture")
    ap.add_argument("--refresh-stale", action="store_true",
                    help="First re-run (in parallel) every detector whose "
                         "report is missing or whose input fingerprint moved; "
                         "exit 1 without aggregating if any detector fails")
    args = ap.parse_args()

    prev = _load_previous()
    refresh = prev.get("refresh") if isinstance(prev.get("refresh"), dict) else None
    ran = []
    if args.refresh_stale:
        refresh, ran, failures = refresh_stale(refresh)
        if failures:
            for f in failures:
                print(f"rigor-summary: detector failed — {f}", file=sys.stderr)
            print("rigor-summary: not aggregating; .rigor-suite.json left as it was",
                  file=sys.stderr)
            return 1
        print(f"rigor-summary: re-ran {len(ran)} of {len(DETECTORS)} detectors"
              + (f" ({', '.join(ran)})" if ran else " (inputs unchanged)"),
              file=sys.stderr)

    rows = [read_detector(*d) for d in DETECTORS]
    selftests = run_selftests() if args.check_selftests else {}

    totals = {s: sum(r["counts"][s] for r in rows) for s in SEVERITIES}

    report = {
        "generated": datetime.now(timezone.utc).isoformat(),
        "detectors": rows,
        "detector_count": len(rows),
        "reports_present": sum(1 for r in rows if r["present"]),
        "by_severity": totals,
        "total_findings": sum(totals.values()),
        "actionable": totals["critical"] + totals["high"],
        "families": {
            "physics": sum(r["actionable"] for r in rows if r["family"] == "physics"),
            "honesty": sum(r["actionable"] for r in rows if r["family"] == "honesty"),
        },
        "selftests": selftests,
        "selftests_passed": sum(1 for v in selftests.values() if v) if selftests else None,
        "selftests_total": len(selftests) if selftests else None,
        "native_scale_detectors": [r["key"] for r in rows if r["scale"] == "native"],
        "inputs": _input_freshness(rows),
        "caveat": ("total_findings sums heterogeneous detectors and is not a "
                   "quality score; `actionable` (critical + high) is the "
                   "number to read. See docs/RIGOR-DETECTORS.md."),
    }
    if refresh:
        # Carried across plain runs too, so an aggregation by another caller
        # does not force all nine detectors to re-run next time. Not shipped:
        # push-dashboard.sh copies named keys only.
        report["refresh"] = refresh

    unchanged = (args.refresh_stale and not ran and not args.check_selftests
                 and {k: v for k, v in prev.items() if k != "generated"}
                 == {k: v for k, v in json.loads(json.dumps(report)).items()
                     if k != "generated"})
    if not unchanged:
        with open(REPORT_PATH, "w", encoding="utf-8") as fh:
            json.dump(report, fh, indent=2)
    else:
        report["generated"] = prev.get("generated", report["generated"])

    if args.json:
        print(json.dumps(report, indent=2))
    elif args.summary:
        st = ""
        if selftests:
            st = f" · fixtures {report['selftests_passed']}/{report['selftests_total']}"
        print(f"Rigor suite: {report['actionable']} actionable "
              f"({totals['critical']} critical / {totals['high']} high) over "
              f"{report['detector_count']} detectors"
              f" · {report['total_findings']} findings total{st}")
    else:
        print("=" * 88)
        print("RIGOR SUITE")
        print("=" * 88)
        print(f"{'detector':26} {'fam':8} {'crit':>5} {'high':>5} {'med':>5} "
              f"{'low':>5} {'info':>5} {'total':>6}")
        print("-" * 88)
        for r in rows:
            c = r["counts"]
            miss = "" if r["present"] else "  (report missing — run its make target)"
            if r["scale"] == "native":
                print(f"{r['key']:26} {r['family']:8} "
                      f"{'—':>5} {'—':>5} {'—':>5} {'—':>5} {'—':>5} "
                      f"{r['total']:6}{miss}   [own scale]")
            else:
                print(f"{r['key']:26} {r['family']:8} {c['critical']:5} {c['high']:5} "
                      f"{c['medium']:5} {c['low']:5} {c['informational']:5} "
                      f"{r['total']:6}{miss}")
        print("-" * 88)
        print(f"{'TOTAL':26} {'':8} {totals['critical']:5} {totals['high']:5} "
              f"{totals['medium']:5} {totals['low']:5} "
              f"{totals['informational']:5} {report['total_findings']:6}")
        print(f"\nactionable (critical + high): {report['actionable']}"
              f"   physics {report['families']['physics']}"
              f" · honesty {report['families']['honesty']}")
        if selftests:
            bad = [k for k, v in selftests.items() if not v]
            print(f"fixtures: {report['selftests_passed']}/"
                  f"{report['selftests_total']} pass"
                  + (f"  FAILING: {', '.join(bad)}" if bad else ""))
        for r in rows:
            if r["scale"] == "native" and r["native"]:
                terms = " · ".join(f"{k} {v}" for k, v in r["native"]["terms"].items())
                print(f"\n  {r['key']} grades on its own scale — {terms}")
                print(f"      {r['native']['note']}")
        print(f"\n{report['caveat']}")
        print(f"report: .rigor-suite.json")
    return 0


if __name__ == "__main__":
    sys.exit(main())
