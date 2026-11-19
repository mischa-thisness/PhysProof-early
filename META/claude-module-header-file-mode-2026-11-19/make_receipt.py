"""Regenerates receipt.json: reruns every check below and records it.
Run from anywhere: python3 META/claude-module-header-file-mode-2026-11-19/make_receipt.py

Live-feed event counts are measured, not typed in: every event in the
session-1062 journal (JOURNAL/events/1062 in the main checkout, found through
git's common dir; override with PHYSPROOF_EVENTS_DIR) whose investigation_id
is this task, split into rounds by the committer times of the two pushed
commits. If the journal is absent or holds no such event, the script exits
non-zero and writes nothing.
"""
import datetime, glob, hashlib, json, os, re, subprocess, sys, tempfile, shutil
from pathlib import Path
W = Path(__file__).resolve().parents[2]
M = "META/claude-module-header-file-mode-2026-11-19"
TASK = "claude-module-header-file-mode-2026-11-19"
os.chdir(W)
BASE = "1b787c6a04d9279f7cc454d5af729be79507563d"
ROUND_COMMITS = [("first_round", "14e85cfc5"), ("repair_round", "c56b97de3")]


def _git(*args):
    return subprocess.run(["git", *args], cwd=str(W), capture_output=True,
                          text=True, check=True).stdout.strip()


def measure_events():
    common = Path(_git("rev-parse", "--path-format=absolute", "--git-common-dir"))
    d = Path(os.environ.get("PHYSPROOF_EVENTS_DIR", str(common.parent / "JOURNAL/events/1062")))
    rows = []
    for f in sorted(glob.glob(str(d / "*.json"))):
        try:
            e = json.load(open(f))
        except (OSError, ValueError):
            continue
        if isinstance(e, dict) and e.get("investigation_id") == TASK:
            rows.append(e)
    if not rows:
        sys.exit("make_receipt: no events with investigation_id %s under %s; "
                 "refusing to write a receipt with an unmeasured count" % (TASK, d))
    cuts = [(name, datetime.datetime.fromisoformat(_git("log", "-1", "--format=%cI", h)))
            for name, h in ROUND_COMMITS]
    counts = {name: 0 for name, _ in cuts}
    counts["review_round_2"] = 0
    listing = []
    for e in sorted(rows, key=lambda x: x["timestamp"]):
        t = datetime.datetime.fromisoformat(e["timestamp"])
        rnd = next((name for name, c in cuts if t <= c), "review_round_2")
        counts[rnd] += 1
        listing.append({"timestamp": e["timestamp"], "type": e.get("type"),
                        "event_id": e.get("event_id"), "round": rnd})
    return {"total": len(rows), "by_round": counts, "list": listing,
            "measured_from": "JOURNAL/events/1062 (main checkout), investigation_id == "
                             + TASK + "; rounds split at the committer times of "
                             + ", ".join(h for _, h in ROUND_COMMITS)}


EVENTS = measure_events()
checks = []
def sh(cmd, tail=12, env=None):
    e = dict(os.environ); e["PYTHONDONTWRITEBYTECODE"] = "1"
    if env: e.update(env)
    p = subprocess.run(cmd, shell=True, cwd=str(W), capture_output=True, text=True, env=e, executable="/bin/bash")
    out = (p.stdout + p.stderr).rstrip().splitlines()
    checks.append({"command": cmd, "exit_code": p.returncode, "output_tail": "\n".join(out[-tail:])})
    return p

sh("python3 -m py_compile scripts/check-module-header.py tests/test-module-header-file-mode.py %s/*.py && echo compiled; rm -rf tests/__pycache__ %s/__pycache__" % (M, M), 3)
sh("python3 scripts/check-module-header.py --self-test", 3)
p = sh("python3 tests/test-module-header-file-mode.py", 32)
sh("PHYSPROOF_MODULE_HEADER_BASE=0000000000000000000000000000000000000000 python3 tests/test-module-header-file-mode.py 2>&1 | grep -E '^(Ran|FAILED|OK)'; exit ${PIPESTATUS[0]}", 4)
sh("python3 scripts/check-module-header.py --file tests/fixtures/module-header/conforming.lean tests/fixtures/module-header/partial.lean", 12)
sh("sha256sum .module-header-report.json; python3 scripts/check-module-header.py --dir PhysProof/Util | tail -1; sha256sum .module-header-report.json", 4)
# premise: base script, partial --dir, temp root
sh("mkdir -p .scratch-work && T=$(mktemp -d .scratch-work/premise.XXXX) && mkdir -p $T/scripts $T/PhysProof/Sub && git show %s:scripts/check-module-header.py > $T/scripts/check-module-header.py && cp tests/fixtures/module-header/conforming.lean $T/PhysProof/A.lean && cp tests/fixtures/module-header/partial.lean $T/PhysProof/Sub/B.lean && (cd $T && PYTHONPATH=%s/scripts python3 scripts/check-module-header.py >/dev/null && python3 -c \"import json;print('base, full run: rollup files', json.load(open('.module-header-report.json'))['rollup']['files'])\" && PYTHONPATH=%s/scripts python3 scripts/check-module-header.py --dir PhysProof/Sub >/dev/null && python3 -c \"import json;print('base, after --dir PhysProof/Sub: rollup files', json.load(open('.module-header-report.json'))['rollup']['files'])\"); rm -rf $T" % (BASE, W, W), 3)
# real tree: base vs new with explicit --json
sh("S=.scratch-work/realtree && rm -rf $S && mkdir -p $S/base/scripts && git show %s:scripts/check-module-header.py > $S/base/scripts/check-module-header.py && PYTHONPATH=$PWD/scripts python3 $S/base/scripts/check-module-header.py --dir $PWD/PhysProof --json $S/base.json > $S/base.out && python3 scripts/check-module-header.py --dir $PWD/PhysProof --json $S/new.json > $S/new.out && python3 %s/compare_realtree.py $S $PWD" % (BASE, M), 4)
sh("python3 %s/overclaim_matrix_control.py" % M, 6)
sh("git status --short -- .module-header-report.json; echo tracked-report-clean=$([ -z \"$(git status --short -- .module-header-report.json)\" ] && echo yes || echo no)", 2)

files = []
for f in ["scripts/check-module-header.py", "tests/test-module-header-file-mode.py",
          M + "/compare_realtree.py", M + "/overclaim_matrix_control.py", M + "/make_receipt.py"]:
    b = (W / f).read_bytes()
    files.append({"path": f, "sha256": hashlib.sha256(b).hexdigest(), "lines": b.count(b"\n")})

mut = re.findall(r"mutant killed: (.*?) -> (.*)", p.stdout + p.stderr)
controls = []
for name, detail in mut:
    controls.append({"name": "mutant: " + name, "kind": "mutation (planted in a temp-root copy of the current script)",
                     "expected": "the mutant fails its own check as a property failure (kind=property), not a crash; incidental trips of other checks are pinned in CROSS_MATRIX (see the cross-matrix controls)",
                     "observed": "killed: " + (detail if len(detail) < 300 else detail[:300] + " ...")})
for name, row in re.findall(r"cross matrix: (.*?) -> (.*)", p.stdout + p.stderr):
    controls.append({"name": "cross matrix: " + name, "kind": "mutant run against all five checks (asserted equal to CROSS_MATRIX)",
                     "expected": "the pinned CROSS_MATRIX row", "observed": row})
controls += [
  {"name": "pinned overclaim in CROSS_MATRIX", "kind": "negative control on the matrix test",
   "expected": "pinning the reviewed overclaim (the wrong-class mutant fails only its own check) makes test_cross_matrix_is_as_pinned FAIL",
   "observed": [c for c in checks if "overclaim_matrix_control" in c["command"]][0]["output_tail"].replace("\n", "; ")},
  {"name": "base revision unavailable", "kind": "fail-closed control",
   "expected": "the base-comparison tests FAIL (not skip) when BASE_REV is missing",
   "observed": "PHYSPROOF_MODULE_HEADER_BASE=0000... -> FAILED, exit 1 (see checks[3])"},
  {"name": "--file combined with --dir or --json", "kind": "negative control",
   "expected": "argparse refuses, exit 2, no file written", "observed": "exit 2 both ways; x.json not created (test_file_mode_refuses_dir_and_json)"},
  {"name": "--file with an unreadable path", "kind": "negative control",
   "expected": "exit 2, UNREADABLE named, readable files still classified", "observed": "exit 2; absent.lean still ABSENT (test_file_mode_unreadable_path_exits_2_and_still_reports_the_rest)"},
  {"name": "--file --gate", "kind": "two-sided control",
   "expected": "0 on conforming.lean, 1 on partial.lean", "observed": "0 / 1 (test_file_mode_gate_keeps_its_meaning)"},
  {"name": "premise reproduction", "kind": "premise check on the BASE script",
   "expected": "base script with a partial --dir overwrites the default report with a partial rollup",
   "observed": checks[6]["output_tail"].replace("\n", "; ")},
]
receipt = {
  "task": "claude-module-header-file-mode-2026-11-19",
  "author": "Claude Code worker (Opus 5.5)",
  "session_id": "1062",
  "branch": "claude/module-header-file-mode-2026-11-19",
  "base": BASE,
  "toolchain": "leanprover/lean4:v4.36.0-rc2",
  "kind": "tooling fix (Python only; no Lean, no lean-check)",
  "files": files,
  "checks": checks,
  "axioms": {},
  "controls": controls,
  "declarations": [
    "scripts/check-module-header.py: new CLI flag --file PATH [PATH ...]",
    "scripts/check-module-header.py: file_mode(paths, gate) (new)",
    "scripts/check-module-header.py: _is_population_root(d) (new), _same_file(a, b) (new, wording only)",
    "scripts/check-module-header.py: _label(p) (lifted out of scan() unchanged)",
    "scripts/check-module-header.py: main() --json default None; default report written only when --dir resolves to LEAN_DIR or --json is explicit",
    "tests/test-module-header-file-mode.py: 13 unittest cases: 11 behaviour tests, a 5-mutant mutation control, and a test asserting the full mutant-by-check table CROSS_MATRIX",
    "META/claude-module-header-file-mode-2026-11-19: compare_realtree.py, overclaim_matrix_control.py and make_receipt.py (receipt helpers, committed so every check is reproducible)"
  ],
  "root_import": None,
  "targets": {
    "file_mode": "delivered: --file analyses only the named files, prints class + reason + position + missing sections, writes no report, exits 0 (2 on a usage error, 1 under --gate with a non-conforming file)",
    "partial_dir_no_write": "delivered: a --dir not resolving to LEAN_DIR writes nothing unless --json is explicit, and prints 'report: none written ...'",
    "default_run_unchanged": "delivered: same report path, rollup, crosscheck, stdout; verified byte-identical (except 'generated') against the base script in temp roots for 4 spellings of the population root, and on the real tree (1331 files) via explicit --json",
    "tests": "delivered: tests/test-module-header-file-mode.py, 13 cases; mutation control with 5 mutants, each failing its own check as a property failure; 2 of the 5 also trip another check, recorded in the asserted CROSS_MATRIX"
  },
  "limitations": [
    "tests/test-module-header-file-mode.py is not wired into `make test` or `make module-header-selftest`: the Makefile is not an owned path. The integrator may add `@python3 tests/test-module-header-file-mode.py` to the `test:` recipe.",
    "The script's own --self-test is unchanged and does not exercise --file or the write rule; only the new test file covers them.",
    "Every default run still rewrites the tracked .module-header-report.json with a fresh 'generated' timestamp even when nothing else moved (existing behaviour; noted in the docstring, not changed).",
    "An explicit --json naming the tracked report on a partial --dir still writes it, as the item specifies (write when --json is explicit); the script prints a warning line but does not refuse.",
    "Labels keep the existing rule: a path is shown relative to ROOT only when it lies under ROOT as given; a relative path is not resolved first, so --file/--dir run from another cwd show cwd-relative labels (unchanged behaviour, kept for byte-identity).",
    "The base-comparison tests read the base script from git at 1b787c6a0 (override with PHYSPROOF_MODULE_HEADER_BASE); without that revision they fail closed rather than skip.",
    "CROSS_MATRIX pins the incidental trips as measured at this commit. A later change to the script or to a check that moves an incidental trip fails test_cross_matrix_is_as_pinned and needs the table updated; that is deliberate, so the docstring's account cannot drift silently.",
    "The first-round live-feed events at activity.log 21:37:37 (each mutant fails only its own property) and 21:38:06 (11 tests) stand as emitted; they are corrected by repair-round events and in review_repairs below, not edited.",
    "Emission formatting: the first five live-feed events passed --plg-conf as a fraction (0.75-0.85) instead of a 0-100 integer, and emission-schema.py warned on two of them (insight, discovery); the 'struggle' type is flagged deprecated by the schema (the task asked for it). Repair-round events use integer --plg-conf values."
  ],
  "uncertainty": "Low. The change is confined to argument handling and the write decision; classification, rollup, crosscheck and baseline code are untouched, and the real-tree comparison shows identical output on 1331 files.",
  "events_emitted": EVENTS["total"],
  "events": dict(EVENTS["by_round"], measured_from=EVENTS["measured_from"], list=EVENTS["list"]),
  "review_repairs": [
    {"finding": "claims/minor: the summary, live-feed event (activity.log 21:37:37 pattern) and the test docstring said each mutant fails only / exactly its own property; the test asserted only the own check, and 2 of 5 mutants trip another check",
     "fix": "the docstring now says each mutant must fail its own check as a property failure and may trip others; the whole mutant-by-check table is pinned in CROSS_MATRIX and asserted by test_cross_matrix_is_as_pinned; overclaim_matrix_control.py shows the test fails if the old claim is pinned. Correction emitted as a live-feed discovery event"},
    {"finding": "claims/minor: receipt check 7 called .scratch-work/compare_realtree.py, which was untracked",
     "fix": "the comparator is committed as META/claude-module-header-file-mode-2026-11-19/compare_realtree.py and check 7 calls it there; the receipt generator is committed beside it"},
    {"finding": "claims/minor: live-feed event (activity.log 21:38:06 discovery) said 11 tests pass; the committed first-round file had 12",
     "fix": "stale count corrected here: 12 in the first round, 13 after this repair (the cross-matrix test). Correction emitted"}
  ],
  "review_round_2": {
    "reviewed_head": "c56b97de3b8b2adf3d428ee29a778f1d671ab50b",
    "issues": [
      {"lens": "claims", "severity": "minor",
       "issue": "tests/test-module-header-file-mode.py:172-174, the comment opening the Checks section, still said without qualification that a mutant must fail with \"property\", never \"crash\"; CROSS_MATRIX at the same commit records \"crash\" for the 'full run stops writing the default report' mutant on check_partial_dir_leaves_report. The test, and the module docstring since c56b97de3, require \"property\" only on a mutant's own check",
       "fix": "comment reworded to the reviewer's text: a mutant must fail its OWN check with \"property\", never \"crash\"; on other checks it may return any kind, as pinned in CROSS_MATRIX. Comment only; no assertion, check or CROSS_MATRIX row changed, and the test result is unchanged (13 cases, OK)"},
      {"lens": "claims", "severity": "minor",
       "issue": "make_receipt.py's docstring said it regenerates receipt.json from anywhere with no arguments, but EVENTS_REPAIR defaulted to 0, so a documented run wrote events_emitted 8 and repair_round 0 beside review_repairs saying 'Correction emitted'; the committed receipt (11 = 8 + 3) was right, only the regeneration path contradicted itself",
       "fix": "the EVENTS_REPAIR variable is gone: make_receipt.py now measures every count from JOURNAL/events/1062 by investigation_id, splits rounds at the committer times of 14e85cfc5 and c56b97de3, records each event's timestamp, type and id, and exits non-zero without writing when the journal is absent or holds no matching event. The docstring says so. A run as documented now gives the same count as the journal. Checked by hand: run from /tmp with no arguments it writes events_emitted 11 (8 + 3 + 0); with PHYSPROOF_EVENTS_DIR=/nonexistent-dir it exits 1 and receipt.json's sha256 is unchanged"}
    ],
    "lean_check": "not applicable: this task changes no .lean file (Python and JSON only), so lean-check.sh had nothing to check and there is no lean-check output, hence no warning lines",
    "events_this_round": "none emitted: neither round-2 issue concerns a live-feed event",
    "commit_messages": "neither round-2 issue concerns a pushed commit message; 14e85cfc5 and c56b97de3 stand as pushed"
  }
}
out = W / "META/claude-module-header-file-mode-2026-11-19/receipt.json"
out.write_text(json.dumps(receipt, indent=1) + "\n")
print("receipt written;", [ (c["command"][:50], c["exit_code"]) for c in checks])
