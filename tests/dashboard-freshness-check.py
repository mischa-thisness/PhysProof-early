#!/usr/bin/env python3
"""Self-test of scripts/check-dashboard-freshness.py (s920 DESIGN §4.1).

A fixture root (git repo, two tiny .lean files, small stores, stub fresh
producers declared in a fixture manifest) is published to the REAL Worker
handler (handleApiRequest from dashboard/src/api/routes.js) running over an
in-memory KV behind a local http server (scripts/dashboard-freshness/
worker_shim.mjs serve). The shim can lag a key, overwrite it, patch it or fail
a path. Each case plants one defect and asserts WHICH rows fail and the exit
code, not just the exit code (memory fixture_must_reach_the_branch).

  M0  control: all consistent                      -> exit 0, every row OK
  M1  shipped pillars 2/6 SHAPED, fresh 3/6        -> exit 1, only pillars STALE
  M2  rigor input report older than newest .lean   -> exit 1, rigor STALE (input)
  M3  KV intelligence overwritten by an older
      publish; state.git_hash set to an ancestor   -> exit 1, intel rows FIDELITY,
                                                      revision REGRESSED
  M4a old nonce for the first 2 polls              -> exit 0 (retry does not false-alarm)
  M4b old nonce for the whole (shortened) window   -> exit 1, propagation timeout
  M5  /api/progress 500; a fresh stub exits 3;
      a JSON key missing                           -> exit 2 each time, never 0
  M6  the tree moved after the ship                -> exit 3
  M7  coverage: the sources row removed            -> exit 2, sources pill has no contract
  M8  order: real helper with pillar-progress.py
      moved before sorry-scan.sh                   -> order cross-check fails (exit 1)
  M9  a fresh stub writes into the real root       -> exit 2, isolation breach

Branch cases (review-checker.md MAJOR 3), each reaching one verdict branch
that no Mn above reaches:

  tiers      currency contracts fail (census, emission, rigor input, progress
             revision) while live = shipped: fidelity tier exit 0 with one
             advisory per contract; full tier exit 1, those rows STALE
  emission   compliance.max_session null -> advisory / STALE, never a pass
  revision   live revision unknown / diverged -> REGRESSED; a later publish ->
             FIDELITY; /api/history tail != state.git_hash -> FIDELITY
  sync       live synced_at older than the publish; lastSync != synced_at -> FIDELITY
  record     ship record nonce != payload nonce -> exit 2
  nonce ep   /api/intelligence 500 while polling -> exit 2 at once, not a timeout
  heartbeats newer stamp with a LOWER count (a behind checkout) -> FIDELITY
  seat       K/decl differs, published with another deflate library ->
             INCONCLUSIVE; same library -> STALE
  moved      .sorry-db statuses changed / a non-fingerprinted input newer than
             the refresh -> INCONCLUSIVE, each by its own reason
  building   .lake-build.lock held -> INCONCLUSIVE for inconclusive_while_building
  rewrite    a fresh producer exits 0 without rewriting its copied store -> exit 2
  mirror     a fresh producer writes an undeclared path in the real root -> exit 2
  lock       .dashboard-publish.lock held -> full tier exit 2 after --lock-wait
  ghost      a session_start event ahead of .session-number -> INCONCLUSIVE
             (the rendered latest-session pill)
  no GNU cp  cp rejects --reflink (BSD cp) -> the sandbox falls back, exit 0
  coverage   pill markup variants: attribute order and tag do not hide a pill;
             no pills, an unlabeled pill, or a manifest pill never rendered
             under the maximal variant -> exit 2

A mutant counts as a control only once it has been shown to fail (memory
disguise_test_is_the_worst_case): every case asserts its failing verdict, M0
asserts the same fixture without the plant passes, and the instrument-mutant
cases at the end break the checker itself (fresh comparison, isolation hash,
nonce wait) and show the matching Mn would then have passed — so each
assertion above is load-bearing.

Run: python3 tests/dashboard-freshness-check.py  (about 1-2 min; needs node)
"""
from __future__ import annotations

import datetime as dt
import fcntl
import gzip
import json
import os
import shutil
import signal
import socket
import subprocess
import sys
import tempfile
import time
import unittest
import urllib.request
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CHECKER = ROOT / "scripts" / "check-dashboard-freshness.py"
SHIM = ROOT / "scripts" / "dashboard-freshness" / "worker_shim.mjs"
ROUTES = ROOT / "dashboard" / "src" / "api" / "routes.js"
CLIENT = ROOT / "dashboard" / "src" / "html"
REAL_MANIFEST = ROOT / "scripts" / "dashboard-freshness" / "manifest.json"
REAL_HELPER = ROOT / "scripts" / "refresh-dashboard-metrics.sh"
SHIM_KEY = "freshness-shim-only"
LOCAL_DEFLATE = getattr(zlib, "ZLIB_RUNTIME_VERSION", None) or zlib.ZLIB_VERSION
sys.path.insert(0, str(ROOT / "scripts"))
from _input_fingerprint import tree_fingerprint  # noqa: E402

FAST_POLL = ["--poll-schedule", "0,0.3,0.3,0.3", "--poll-cap", "1.5"]
FINDING = ("STALE", "FIDELITY", "REGRESSED")


def iso(t=None):
    return dt.datetime.fromtimestamp(time.time() if t is None else t, dt.timezone.utc).isoformat()


def git(root, *args):
    return subprocess.run(["git", "-C", str(root), *args], check=True, capture_output=True, text=True,
                          env=dict(os.environ, GIT_AUTHOR_NAME="t", GIT_AUTHOR_EMAIL="t@example.invalid",
                                   GIT_COMMITTER_NAME="t", GIT_COMMITTER_EMAIL="t@example.invalid")).stdout.strip()


def set_path(doc, dotted, value):
    parts = dotted.split(".")
    cur = doc
    for p in parts[:-1]:
        if not isinstance(cur.get(p), dict):
            cur[p] = {}
        cur = cur[p]
    cur[parts[-1]] = value


STUB = r'''import json, sys
name = sys.argv[1]
truth = json.load(open("truth.json"))
if truth.get("fail") == name:
    sys.exit(3)
if truth.get("nowrite") == name:
    sys.exit(0)                                   # "succeeds" without deriving anything
def write(path, obj):
    with open(path, "w") as f:
        json.dump(obj, f)
if name == "scan":
    write(".sorry-db", {"stats": truth["stats"], "sorrys": truth.get("sorrys", [])})
    if truth.get("leak"):
        with open(truth["leak"], "w") as f:       # M9: a producer that writes the REAL tree
            f.write("leaked by a fresh producer\n")
    if truth.get("mirror"):                       # a hard-coded real-root write of an undeclared cache
        write(".scan-cache.json", {"n": 1})
        write(truth["mirror"], {"n": 1})
elif name == "pillars":
    write(".pillar-progress.json", {"pillars": truth["pillars"]})
elif name == "rigor":
    write(".rigor-suite.json", truth["rigor"])
elif name == "literature":
    write(".literature-index.json", truth["literature"])
elif name == "effort":
    write(".effort-summary.json", {"counts": truth["effort"]})
elif name == "progress":
    import subprocess
    report = dict(truth["progress"])
    # HEAD-dependent like the real producer: source_revision is the checkout's HEAD
    rev = subprocess.run(["git", "rev-parse", "HEAD"], capture_output=True, text=True).stdout.strip()
    report["source_revision"] = rev or report["source_revision"]
    write(".progress-observatory.json", report)
elif name == "heartbeats":
    write("heartbeats.json", truth["heartbeats"])
elif name == "universe":
    print(json.dumps(truth["universe"]))
'''

HELPER = '''#!/bin/bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"
python3 stubs/produce.py scan || exit $?
python3 stubs/produce.py pillars || exit $?
python3 stubs/produce.py rigor || exit $?
python3 stubs/produce.py literature || exit $?
python3 stubs/produce.py effort || exit $?
python3 stubs/produce.py progress || exit $?
python3 stubs/produce.py heartbeats || exit $?
python3 stubs/produce.py universe > /dev/null || exit $?
'''


def progress_report(rev):
    panels = {k: {"status": "available", "items": []} for k in
              ("dividends", "landmarks", "scope_gains", "reuse", "frontier", "dead_ends")}
    panels["dividends"]["items"] = [{"status": "verified", "label": "Fixture review", "session": 7,
                                     "retired_axioms": ["a"], "newly_pure": ["x", "y"]}]
    return dict(schema_version=1, generated_at=iso(), source_revision=rev,
                evidence={'build': {'status': 'unavailable', 'revision': None}}, methodology={}, **panels)


def fixture_manifest():
    endpoints = {"state": "/api/state?include=", "intelligence": "/api/intelligence",
                 "history": "/api/history", "progress": "/api/progress", "heartbeats": "/api/heartbeats",
                 "universe": "/api/universe-metrics"}
    prod = lambda name, outs, deps: {"cmd": ["python3", "stubs/produce.py", name], "outputs": outs,  # noqa: E731
                                     "helper_step": "produce.py", "depends_on": deps}
    lean = ["PhysProof/**/*.lean"]
    return {
        "schema_version": 1, "helper": "refresh.sh",
        "endpoints": dict(endpoints, state_render="/api/state?include=sessions,events"),
        "render_state_endpoint": "state_render",
        "fidelity_endpoints": list(endpoints),
        "nonce_paths": {"state": "state.sorry_db.publish.nonce", "intelligence": "publish.nonce"},
        "sandbox": {"dirs": ["PhysProof", "stubs", "docs", "JOURNAL"],
                    "root_files": {"exclude": [".dashboard-*", "*.lock", "out*.json"]}},
        "isolation": {"extra": []},
        "producers": {
            "scan": prod("scan", [".sorry-db"], []),
            "pillars": prod("pillars", [".pillar-progress.json"], ["scan"]),
            "rigor": prod("rigor", [".rigor-suite.json"], []),
            "literature": prod("literature", [".literature-index.json"], []),
            "effort": prod("effort", [".effort-summary.json"], ["scan"]),
            "progress": prod("progress", [".progress-observatory.json"], []),
            "heartbeats": prod("heartbeats", ["heartbeats.json"], []),
            "universe": dict(prod("universe", [], ["scan"]), stdout_json=True),
        },
        "rows": [
            {"stat": "closed (trust-weighted)", "pill_labels": ["closed (trust-weighted)"],
             "fields": [{"name": "raw", "live": "intelligence:trust_weighted.raw_headline_done"},
                        {"name": "weighted", "live": "intelligence:trust_weighted.trust_weighted_done"},
                        {"name": "census_current", "live": "intelligence:trust_weighted.census_current",
                         "since_publish": True}],
             "contracts": [{"name": "true", "field": "census_current", "verdict": "STALE", "reason": "census"}]},
            {"stat": "closed (tracked)", "pill_labels": ["closed (tracked)"], "inputs": {"sources": lean},
             "fields": [{"name": k, "live": f"state:state.sorry_db.stats.{k}",
                         "fresh": {"store": ".sorry-db", "path": f"stats.{k}"}} for k in ("done", "open", "total")]},
            {"stat": "the work", "pill_labels": ["the work"], "inputs": {"sources": lean},
             "fields": [{"name": k, "live": f"intelligence:effort.counts.{k}",
                         "fresh": {"store": ".effort-summary.json", "path": f"counts.{k}"}}
                        for k in ("total_attackable", "total_open")]},
            {"stat": "pillars", "pill_labels": ["pillars shaped"],
             "inputs": {"sources": lean + ["docs/*.json"], "sorry_db_statuses": True},
             "fields": [{"name": "verdicts", "live": "intelligence:pillars.pillars", "inconclusive_while_building": True,
                         "fresh": {"store": ".pillar-progress.json", "path": "pillars"}, "transform": "verdict_map"}]},
            {"stat": "K/decl", "pill_labels": ["gzip compression"], "inputs": {"sources": lean},
             "fields": [{"name": "avg_density", "live": "universe:kolmogorov.avg_density",
                         "fresh": {"stdout": "universe", "path": "kolmogorov.avg_density"}, "compare": {"abs": 0.05},
                         "seat_dependent": {"live": "universe:provenance.deflate", "local": "zlib_runtime"}}]},
            {"stat": "rigor", "pill_labels": ["rigor"], "inputs": {"sources": lean},
             "fields": [{"name": k, "live": f"intelligence:rigor_suite.{k}",
                         "fresh": {"store": ".rigor-suite.json", "path": k}} for k in ("actionable", "detector_count")],
             "contracts": [{"name": "rigor_inputs_current", "verdict": "STALE", "reason": "input"}]},
            {"stat": "sources", "pill_labels": ["sources"], "inputs": {"sources": ["JOURNAL/session-*.md"]},
             "fields": [{"name": "distinct", "live": "intelligence:literature.total_distinct",
                         "fresh": {"store": ".literature-index.json", "path": "total_distinct"}}]},
            {"stat": "latest session", "pill_labels": ["latest session"], "inputs": {"files": [".session-number"]},
             "fields": [{"name": "session", "live": "state:state.sorry_db.session", "fresh": {"derive": "session_number"}},
                        {"name": "pill", "live": "render:latest session", "transform": "leading_int",
                         "fresh": {"derive": "session_number"}, "fresh_transform": "identity", "ahead": "INCONCLUSIVE",
                         "ahead_reason": "another seat or a ghost id"}]},
            {"stat": "emission tooltip", "pill_labels": [],
             "fields": [{"name": "trend", "live": "intelligence:emission_analytics.compliance.trend"},
                        {"name": "max_session", "live": "intelligence:emission_analytics.compliance.max_session"}],
             "contracts": [{"name": "emission_current", "verdict": "STALE", "reason": "max_session behind"}]},
            {"stat": "revision", "pill_labels": [],
             "fields": [{"name": "git_hash", "live": "state:state.git_hash"}, {"name": "history_tail", "live": "history:-1.git_hash"}],
             "contracts": [{"name": "revision"}]},
            {"stat": "⧖ sync", "pill_labels": ["⧖"],
             "fields": [{"name": "synced_at", "live": "state:state.synced_at", "fidelity": False},
                        {"name": "last_sync", "live": "state:lastSync", "fidelity": False}],
             "contracts": [{"name": "sync_stamp"}]},
            {"stat": "Progress line", "pill_labels": ["Progress"], "inputs": {"sources": lean, "head": True},
             "fields": [{"name": "rendered", "live": "progress:", "fresh": {"store": ".progress-observatory.json", "path": ""},
                         "transform": "progress_text"},
                        {"name": "source_revision", "live": "progress:source_revision",
                         "fresh": {"store": ".progress-observatory.json", "path": "source_revision"}}],
             "contracts": [{"name": "progress_revision"}]},
            {"stat": "heartbeats", "pill_labels": ["heartbeats"], "inputs": {"sources": ["heartbeats.md"]},
             "fields": [{"name": "api_count", "live": "heartbeats:count", "fresh": {"store": "heartbeats.json", "path": "count"},
                         "supersede": {"count": "heartbeats:count", "stamp": "heartbeats:generated"}}]},
            {"stat": "Roadmap link", "pill_labels": ["Roadmap"], "contracts": [{"name": "roadmap_summary_static"}]},
        ],
    }


class Shim:
    def __init__(self, tmp: Path):
        self.port_file = tmp / f"port-{time.monotonic_ns()}"
        self.proc = subprocess.Popen(["node", "--no-warnings", str(SHIM), "serve", "--routes", str(ROUTES),
                                      "--port-file", str(self.port_file)],
                                     stdout=subprocess.DEVNULL, stderr=subprocess.PIPE)
        # node starts in ~0.2 s on a quiet machine; a loaded one (a lake build
        # beside this suite, load 50+) has been seen to need more than 5 s
        deadline = time.monotonic() + 60
        while time.monotonic() < deadline:
            if self.port_file.exists() and self.port_file.read_text().strip():
                break
            if self.proc.poll() is not None:
                break
            time.sleep(0.05)
        if not (self.port_file.exists() and self.port_file.read_text().strip()):
            exited = self.proc.poll() is not None
            if not exited:
                self.proc.kill()
                self.proc.wait()
            raise RuntimeError("shim did not start" + (": " + self.proc.stderr.read().decode() if exited else " within 60 s"))
        self.url = "http://127.0.0.1:" + self.port_file.read_text().strip()

    def post(self, path, body, headers=None):
        req = urllib.request.Request(self.url + path, data=json.dumps(body).encode(), method="POST",
                                     headers={"Content-Type": "application/json", **(headers or {})})
        with urllib.request.urlopen(req, timeout=30) as r:
            return r.status, json.loads(r.read())

    def sync(self, payload):
        return self.post("/api/sync", payload, {"X-Sync-Key": SHIM_KEY})

    def ctl(self, **op):
        return self.post("/__ctl", op)[1]

    def close(self):
        if self.proc.poll() is None:
            self.proc.send_signal(signal.SIGTERM)
            try:
                self.proc.wait(timeout=5)
            except subprocess.TimeoutExpired:
                self.proc.kill()
                self.proc.wait()
        if self.proc.stderr:
            self.proc.stderr.close()


class Fixture:
    """A published fixture: root on disk, payload POSTed to a fresh shim, ship record written.

    truth_overrides    the fresh producers' truth (and, unless shipped_overrides
                       says otherwise, what was shipped)
    shipped_overrides  keys of the shipped copy of the truth
    payload_overrides  {dotted payload path: value or callable(fixture)} applied
                       to the POSTed payload (contract inputs that no fresh
                       producer derives)
    """

    def __init__(self, tmp: Path, truth_overrides=None, shipped_overrides=None, payload_overrides=None,
                 manifest=None):
        self.tmp = tmp
        self.root = tmp / "root"
        self.root.mkdir()
        r = self.root
        (r / "PhysProof").mkdir()
        (r / "PhysProof" / "A.lean").write_text("theorem a : True := trivial\n")
        (r / "stubs").mkdir()
        (r / "stubs" / "produce.py").write_text(STUB)
        (r / "docs").mkdir()
        (r / "docs" / "pillar-criteria.json").write_text("{}\n")
        (r / "JOURNAL" / "continuity").mkdir(parents=True)
        (r / "JOURNAL" / "session-007.md").write_text("# Session 7\n")
        (r / "ROADMAP.md").write_text("# Roadmap\n")
        (r / "heartbeats.md").write_text("# Heartbeats\n")
        (r / ".session-number").write_text("7\n")
        (r / "refresh.sh").write_text(HELPER)
        (r / "manifest.json").write_text(json.dumps(manifest or fixture_manifest(), indent=1))
        git(r, "init", "-q", "-b", "main")
        git(r, "add", "-A")
        git(r, "commit", "-q", "-m", "A")
        self.rev_a = git(r, "rev-parse", "HEAD")
        (r / "PhysProof" / "B.lean").write_text("theorem b : True := trivial\n")
        git(r, "add", "-A")
        git(r, "commit", "-q", "-m", "B")
        self.rev_b = git(r, "rev-parse", "HEAD")
        lean_written = time.time()
        truth = {
            "stats": {"done": 5, "open": 2, "total": 2, "blocked": 0, "in_progress": 0, "ready": 2, "stuck": 0},
            "pillars": {k: {"verdict": v} for k, v in zip("abcdef", ["SHAPED", "SHAPED"] + ["BLOCKED"] * 4)},
            "rigor": {"actionable": 3, "detector_count": 9, "total_findings": 12,
                      "inputs": {"oldest_generated": iso(lean_written + 0.5), "stale_detectors": []}},
            "literature": {"total_distinct": 12, "total_citations": 20},
            "effort": {"total_attackable": 1, "total_open": 2, "red": 0, "yellow": 1},
            "progress": progress_report(self.rev_b),
            "heartbeats": {"count": 3, "latest_label": "3", "generated": iso(lean_written),
                           "entries": [{"label": str(i), "svg": ""} for i in (1, 2, 3)]},
            "universe": {"kolmogorov": {"avg_density": 800.0}},
        }
        time.sleep(0.6)  # the report generation stamps above must not postdate the ship
        for k, v in (truth_overrides or {}).items():
            truth[k] = v
        self.truth = truth
        (r / "truth.json").write_text(json.dumps(truth))
        # The stores as the (fixture) helper last left them: what was shipped.
        shipped = json.loads(json.dumps(truth))
        for k, v in (shipped_overrides or {}).items():
            shipped[k] = v
        self.shipped_truth = shipped
        (r / ".sorry-db").write_text(json.dumps({"stats": shipped["stats"], "sorrys": []}))
        time.sleep(0.05)
        self.refresh_started = iso()
        self.nonce = "n" + str(time.monotonic_ns())
        publish = {"nonce": self.nonce, "git_hash_full": self.rev_b, "physproof_tree": git(r, "rev-parse", "HEAD:PhysProof"),
                   "tree_dirty": False, "seat": socket.gethostname(), "refresh_started_at": self.refresh_started,
                   "refresh_finished_at": iso()}
        self.payload = {
            "sorry_db": {"stats": shipped["stats"], "sorrys": [], "session": 7, "publish": dict(publish)},
            "intelligence": {"publish": dict(publish), "pillars": {"pillars": shipped["pillars"]},
                             "rigor_suite": shipped["rigor"], "literature": shipped["literature"],
                             "effort": {"counts": shipped["effort"]},
                             "trust_weighted": {"raw_headline_done": 5, "trust_weighted_done": 4.5, "trust_ratio": 0.9,
                                                "census_current": True, "census_generated": iso()},
                             "emission_analytics": {"compliance": {"trend": "flat", "max_session": 7}}},
            "git_hash": self.rev_b[:9], "build_status": "unknown", "progress": shipped["progress"],
            "heartbeats": shipped["heartbeats"],
            "universe_metrics": {"kolmogorov": shipped["universe"]["kolmogorov"],
                                 "provenance": {"source_revision": self.rev_b, "deflate": LOCAL_DEFLATE,
                                                "seat": socket.gethostname()}},
        }
        for k, v in (payload_overrides or {}).items():
            set_path(self.payload, k, v(self) if callable(v) else v)
        self.shim = Shim(tmp)
        status, body = self.shim.sync(self.payload)
        assert status == 200, body
        record = {"nonce": self.nonce, "response_timestamp": body["timestamp"], "git_hash": self.rev_b[:9],
                  "physproof_tree": publish["physproof_tree"], "tree_fingerprint": tree_fingerprint(r),
                  "synced_at_local": iso(), "git_hash_full": self.rev_b, "tree_dirty": False, "seat": socket.gethostname(),
                  "refresh_started_at": publish["refresh_started_at"], "refresh_finished_at": publish["refresh_finished_at"]}
        (r / ".dashboard-last-sync.json").write_text(json.dumps(record))
        with gzip.open(r / ".dashboard-last-payload.json.gz", "wt") as f:
            json.dump(self.payload, f)
        self.record = record

    def run(self, *extra, manifest=None, tier="full", confine="none", env=None, checker=CHECKER):
        out = self.tmp / f"out-{time.monotonic_ns()}.json"
        cmd = [sys.executable, str(checker), "--tier", tier, "--root", str(self.root),
               "--manifest", str(manifest or self.root / "manifest.json"), "--url", self.shim.url,
               "--json", str(out), "--sandbox-parent", str(self.tmp / "sandboxes"),
               "--coverage-variants", "live", "--confine", confine, *FAST_POLL, *extra]
        (self.tmp / "sandboxes").mkdir(exist_ok=True)
        p = subprocess.run(cmd, capture_output=True, text=True, timeout=300, env=env)
        try:
            report = json.loads(out.read_text())
        except (OSError, ValueError):
            raise AssertionError(f"no report written (exit {p.returncode}): {p.stdout[-2000:]} {p.stderr[-2000:]}")
        report["_stdout"] = p.stdout
        return p.returncode, report

    def write_record(self, **changes):
        rec = dict(self.record, **changes)
        for k in [k for k, v in changes.items() if v is None]:
            rec.pop(k)
        (self.root / ".dashboard-last-sync.json").write_text(json.dumps(rec))

    def set_live_revision(self, rev):
        """state.git_hash and the /api/history tail both name rev, so only the
        revision contract's ancestry branch decides."""
        self.shim.ctl(op="patch", key="current-state", set={"git_hash": rev})
        hist = self.shim.ctl(op="get", key="history")["value"]
        hist[-1]["git_hash"] = rev
        self.shim.ctl(op="put", key="history", value=hist)

    def close(self):
        self.shim.close()


def verdicts(report):
    return {r["stat"]: r["verdict"] for r in report["rows"]}


def not_ok(report):
    return {k: v for k, v in verdicts(report).items() if v != "OK"}


def reasons(report, stat):
    return " | ".join(next((r["reasons"] for r in report["rows"] if r["stat"] == stat), []))


def advisories(report):
    return {r["stat"]: " | ".join(r["advisories"]) for r in report["rows"] if r.get("advisories")}


def held_flock(path: Path):
    """Hold an exclusive flock on path (another process sees it held)."""
    fd = os.open(path, os.O_RDWR | os.O_CREAT, 0o644)
    fcntl.flock(fd, fcntl.LOCK_EX)
    return fd


THREE = {k: {"verdict": v} for k, v in zip("abcdef", ["SHAPED"] * 3 + ["BLOCKED"] * 3)}
TWO = {k: {"verdict": v} for k, v in zip("abcdef", ["SHAPED"] * 2 + ["BLOCKED"] * 4)}


class Base(unittest.TestCase):
    def setUp(self):
        self._tmp = tempfile.TemporaryDirectory(prefix="freshness-test-")
        self.tmp = Path(self._tmp.name)
        self.fixtures = []
        self.fds = []

    def tearDown(self):
        for fd in self.fds:
            os.close(fd)
        for f in self.fixtures:
            f.close()
        self._tmp.cleanup()

    def fixture(self, sub="f", **kw):
        d = self.tmp / sub
        d.mkdir()
        f = Fixture(d, **kw)
        self.fixtures.append(f)
        return f

    def explain(self, code, report):
        return f"exit {code}\n{report.get('table', '')}\n{report.get('instrument_failures')}"


class FreshnessCheck(Base):
    # ── M0 ──
    def test_m0_control_all_consistent(self):
        f = self.fixture()
        code, rep = f.run()
        self.assertEqual(code, 0, self.explain(code, rep))
        self.assertEqual(not_ok(rep), {}, self.explain(code, rep))
        self.assertEqual(rep["instrument_failures"], [])
        self.assertEqual(advisories(rep), {}, self.explain(code, rep))
        stats = set(verdicts(rep))
        for stat in ("publish nonce", "pillars", "rigor", "sources", "revision", "⧖ sync", "Progress line",
                     "regeneration funnel", "closed (tracked)", "closed (trust-weighted)", "the work",
                     "latest session", "emission tooltip", "K/decl", "Roadmap link", "header coverage"):
            self.assertIn(stat, stats)
        self.assertEqual(rep["coverage"]["uncovered"], [])
        self.assertEqual(rep["coverage"]["unlabeled_pills"], [])
        self.assertEqual(rep["isolation"]["changed"], [])
        self.assertEqual(rep["isolation"]["real_counterparts_modified"], [])
        # the fresh column really came from the sandbox producers
        self.assertTrue(all(t >= 0 for t in rep["fresh"]["timings_s"].values()))
        pill = next(r for r in rep["rows"] if r["stat"] == "pillars")
        self.assertEqual(pill["fields"][0]["fresh"], pill["fields"][0]["shipped"])
        # the rendered latest-session pill was read and held to the odometer
        sess = next(r for r in rep["rows"] if r["stat"] == "latest session")
        field = next(x for x in sess["fields"] if x["name"] == "pill")
        self.assertEqual((field["live"], field["fresh"]), (7, 7), sess)
        self.assertIsNotNone(rep["shipped_materializer"]["routes"])

    def test_m0_fidelity_tier_control(self):
        f = self.fixture()
        code, rep = f.run(tier="fidelity")
        self.assertEqual(code, 0, self.explain(code, rep))
        self.assertTrue(rep["poll"]["landed"])
        self.assertNotIn("fresh", rep)
        self.assertEqual(advisories(rep), {}, self.explain(code, rep))
        sess = next(r for r in rep["rows"] if r["stat"] == "latest session")
        self.assertIn("full tier", next(x for x in sess["fields"] if x["name"] == "pill").get("note", ""))

    # ── M1 ──
    def test_m1_stale_store(self):
        f = self.fixture(truth_overrides={"pillars": THREE}, shipped_overrides={"pillars": TWO})
        code, rep = f.run()
        self.assertEqual(code, 1, self.explain(code, rep))
        self.assertEqual(not_ok(rep), {"pillars": "STALE"}, self.explain(code, rep))

    # ── M2 ──
    def test_m2_stale_input(self):
        old = {"actionable": 3, "detector_count": 9, "total_findings": 12,
               "inputs": {"oldest_generated": "2020-01-01T00:00:00+00:00", "stale_detectors": []}}
        f = self.fixture(truth_overrides={"rigor": old})
        code, rep = f.run()
        self.assertEqual(code, 1, self.explain(code, rep))
        self.assertEqual(not_ok(rep), {"rigor": "STALE"}, self.explain(code, rep))
        self.assertIn("STALE: input", reasons(rep, "rigor"))

    # ── M3 ──
    def test_m3_overwrite_and_rollback(self):
        f = self.fixture()
        old_intel = json.loads(json.dumps(f.payload["intelligence"]))
        old_intel["publish"]["nonce"] = "older-publisher"
        old_intel["literature"]["total_distinct"] = 11
        old_intel["rigor_suite"]["actionable"] = 2
        old_intel["effort"]["counts"]["total_attackable"] = 0
        f.shim.ctl(op="put", key="intelligence", value=old_intel)
        f.shim.ctl(op="patch", key="current-state", set={"git_hash": f.rev_a[:9]})
        code, rep = f.run()
        self.assertEqual(code, 1, self.explain(code, rep))
        v = verdicts(rep)
        for stat in ("sources", "rigor", "the work"):
            self.assertEqual(v[stat], "FIDELITY", self.explain(code, rep))
        self.assertEqual(v["revision"], "REGRESSED", self.explain(code, rep))
        self.assertIn("ancestor of the shipped", reasons(rep, "revision"))
        self.assertEqual(v["pillars"], "OK", "a value the overwrite did not change is not flagged")

    # ── M4 ──
    def _stage_old_nonce(self, f, count):
        intel = f.shim.ctl(op="get", key="intelligence")["value"]
        intel["publish"]["nonce"] = "previous-publish"
        f.shim.ctl(op="stage", key="intelligence", value=intel, count=count)

    def test_m4a_lag_inside_window(self):
        f = self.fixture()
        self._stage_old_nonce(f, 2)
        code, rep = f.run()
        self.assertEqual(code, 0, self.explain(code, rep))
        self.assertTrue(rep["poll"]["landed"])
        self.assertGreaterEqual(len(rep["poll"]["attempts"]), 3, rep["poll"])
        self.assertEqual(rep["poll"]["attempts"][0]["nonces"]["intelligence"], "previous-publish")

    def test_m4b_lag_beyond_window(self):
        f = self.fixture()
        self._stage_old_nonce(f, 10000)
        code, rep = f.run("--poll-cap", "1.0")
        self.assertEqual(code, 1, self.explain(code, rep))
        self.assertEqual(verdicts(rep)["publish nonce"], "FIDELITY")
        self.assertIn("propagation timeout", reasons(rep, "publish nonce"))
        self.assertFalse(rep["poll"]["landed"])

    # ── M5 ──
    def test_m5a_endpoint_500(self):
        f = self.fixture()
        f.shim.ctl(op="fail", path="/api/progress", status=500)
        code, rep = f.run()
        self.assertEqual(code, 2, self.explain(code, rep))
        self.assertEqual(verdicts(rep)["Progress line"], "INSTRUMENT")
        self.assertTrue(any("/api/progress" in x for x in rep["instrument_failures"]))
        self.assertFalse(any(v in FINDING for v in verdicts(rep).values()))

    def test_m5b_fresh_producer_crash(self):
        f = self.fixture(truth_overrides={"fail": "rigor"})
        code, rep = f.run()
        self.assertEqual(code, 2, self.explain(code, rep))
        self.assertEqual(verdicts(rep)["rigor"], "INSTRUMENT")
        self.assertTrue(any("fresh producer rigor" in x and "exit 3" in x for x in rep["instrument_failures"]))

    def test_m5c_missing_key(self):
        f = self.fixture()
        f.shim.ctl(op="patch", key="intelligence", set={"literature": {"total_citations": 20}})
        code, rep = f.run()
        self.assertEqual(code, 2, self.explain(code, rep))
        self.assertEqual(verdicts(rep)["sources"], "INSTRUMENT")
        self.assertIn("live value missing", reasons(rep, "sources"))

    # ── M6 ──
    def test_m6_tree_moved(self):
        f = self.fixture(truth_overrides={"pillars": THREE}, shipped_overrides={"pillars": TWO})
        time.sleep(0.05)
        (f.root / "PhysProof" / "A.lean").write_text("theorem a : True := trivial -- edited after the ship\n")
        code, rep = f.run()
        self.assertEqual(code, 3, self.explain(code, rep))
        self.assertEqual(verdicts(rep)["pillars"], "INCONCLUSIVE", self.explain(code, rep))
        self.assertIn("tree_fingerprint differs", reasons(rep, "pillars"))
        self.assertFalse(any(v in FINDING + ("INSTRUMENT",) for v in verdicts(rep).values()),
                         self.explain(code, rep))

    # ── M7 ──
    def test_m7_coverage(self):
        f = self.fixture()
        m = fixture_manifest()
        m["rows"] = [r for r in m["rows"] if r["stat"] != "sources"]
        mp = f.tmp / "manifest-no-sources.json"
        mp.write_text(json.dumps(m))
        code, rep = f.run(manifest=mp)
        self.assertEqual(code, 2, self.explain(code, rep))
        self.assertEqual(rep["coverage"]["uncovered"], ["sources"])
        self.assertEqual(verdicts(rep)["header coverage"], "INSTRUMENT")
        self.assertTrue(any("'sources' pill has no freshness contract" in x for x in rep["instrument_failures"]))

    def test_m7_real_manifest_covers_every_pill_of_the_maximal_header(self):
        """The real manifest has a row for every pill the shipped renderStats can
        draw, and every manifest pill renders under the maximal variant."""
        f = self.fixture()
        code, rep = f.run("--checks", "coverage", "--coverage-variants", "all", manifest=REAL_MANIFEST)
        self.assertEqual(rep["coverage"]["uncovered"], [], rep["coverage"])
        self.assertEqual(rep["coverage"]["unresolved_functions"], [])
        self.assertEqual(rep["coverage"]["rows_without_rendered_pill"], [], rep["coverage"])
        self.assertEqual(rep["coverage"]["unlabeled_pills"], [], rep["coverage"])
        for lab in ("blocked", "in progress", "derived", "build", "components", "gzip compression", "honesty",
                    "plain-lang", "heartbeats", "closed (trust-weighted)", "closed (tracked)"):
            self.assertIn(lab, rep["coverage"]["labels"])
        self.assertEqual(code, 0, self.explain(code, rep))

    # ── M8 ──
    def test_m8_order(self):
        out = self.tmp / "order.json"
        control = subprocess.run([sys.executable, str(CHECKER), "--checks", "order", "--json", str(out)],
                                 capture_output=True, text=True, timeout=120)
        rep = json.loads(out.read_text())
        self.assertEqual(control.returncode, 0, control.stdout + control.stderr)
        self.assertEqual(rep["order"]["problems"], [])
        lines = REAL_HELPER.read_text().splitlines(keepends=True)
        pillar = [i for i, x in enumerate(lines) if "pillar-progress.py" in x and not x.lstrip().startswith("#")]
        scan = [i for i, x in enumerate(lines) if "sorry-scan.sh" in x and not x.lstrip().startswith("#")]
        self.assertEqual(len(pillar), 1)
        self.assertEqual(len(scan), 1)
        moved = lines[:]
        line = moved.pop(pillar[0])
        moved.insert(scan[0], line)
        (self.tmp / "scripts").mkdir()
        (self.tmp / "heartbeats.md").write_text("# fixture\n")  # the helper runs extract-heartbeats only when it exists
        mut = self.tmp / "scripts" / "refresh-dashboard-metrics.sh"
        mut.write_text("".join(moved))
        p = subprocess.run([sys.executable, str(CHECKER), "--checks", "order", "--helper", str(mut), "--json", str(out)],
                           capture_output=True, text=True, timeout=120)
        rep = json.loads(out.read_text())
        self.assertEqual(p.returncode, 1, p.stdout)
        self.assertEqual(verdicts(rep)["regeneration funnel"], "STALE")
        # moved to the top, pillar-progress.py now precedes both of its declared inputs, and nothing else moved
        self.assertEqual(rep["order"]["problems"], [
            "pillars (pillar-progress.py, call 1) runs before its input sorry-scan (sorry-scan.sh, call 2)",
            "pillars (pillar-progress.py, call 1) runs before its input stratification (axiom-stratification.py, call 12)",
        ])
        # membership: a producer the helper never calls
        dropped = [x for x in lines if "extract-literature.py" not in x or x.lstrip().startswith("#")]
        mut.write_text("".join(dropped))
        p = subprocess.run([sys.executable, str(CHECKER), "--checks", "order", "--helper", str(mut), "--json", str(out)],
                           capture_output=True, text=True, timeout=120)
        rep = json.loads(out.read_text())
        self.assertEqual(p.returncode, 1, p.stdout)
        self.assertEqual(rep["order"]["problems"], ["literature: the helper never calls extract-literature.py"])

    # ── M9 ──
    def test_m9_isolation_breach_detected(self):
        f = self.fixture()
        target = f.root / ".sorry-db"
        before = target.read_bytes()
        truth = json.loads((f.root / "truth.json").read_text())
        truth["leak"] = str(target)
        (f.root / "truth.json").write_text(json.dumps(truth))
        code, rep = f.run(confine="none")
        self.assertEqual(code, 2, self.explain(code, rep))
        self.assertNotEqual(target.read_bytes(), before, "the plant must actually reach the real root")
        self.assertTrue(any("isolation breach" in x and ".sorry-db" in x for x in rep["instrument_failures"]),
                        rep["instrument_failures"])

    @unittest.skipUnless(shutil.which("bwrap"), "bubblewrap not installed")
    def test_m9b_isolation_breach_blocked_by_confinement(self):
        f = self.fixture()
        target = f.root / ".sorry-db"
        before = target.read_bytes()
        truth = json.loads((f.root / "truth.json").read_text())
        truth["leak"] = str(target)
        (f.root / "truth.json").write_text(json.dumps(truth))
        code, rep = f.run(confine="bwrap")
        self.assertEqual(code, 2, self.explain(code, rep))
        self.assertEqual(target.read_bytes(), before, "confinement keeps the real root read-only")
        self.assertTrue(any("fresh producer scan" in x for x in rep["instrument_failures"]), rep["instrument_failures"])

    # ── refinements that keep real use free of false alarms ──
    def test_fast_path_update_supersedes_shipped(self):
        """W2: a heartbeat POST after the sync moves /api/heartbeats ahead of
        what was shipped. A higher count is newer content, not a fidelity
        failure; the newer live value is then held to the fresh derivation."""
        four = {"count": 4, "latest_label": "4", "generated": iso(time.time() + 5),
                "entries": [{"label": str(i), "svg": ""} for i in (1, 2, 3, 4)]}
        f = self.fixture(truth_overrides={"heartbeats": four},
                         shipped_overrides={"heartbeats": {"count": 3, "latest_label": "3", "generated": iso(time.time() - 60),
                                                           "entries": [{"label": str(i), "svg": ""} for i in (1, 2, 3)]}})
        f.shim.post("/api/heartbeats", four, {"X-Sync-Key": SHIM_KEY})
        code, rep = f.run()
        self.assertEqual(code, 0, self.explain(code, rep))
        hb = next(r for r in rep["rows"] if r["stat"] == "heartbeats")
        self.assertIn("4 > shipped 3", hb["fields"][0].get("note", ""))

    def test_newer_stamp_with_a_lower_count_is_a_rollback(self):
        """A checkout that is behind re-extracts heartbeats.md and POSTs a NEWER
        stamp with a LOWER count (routes.js heartbeatsSummaryNewer). The stamp
        is not a content version: that is a rollback, so FIDELITY."""
        behind = {"count": 2, "latest_label": "2", "generated": iso(time.time() + 30),
                  "entries": [{"label": str(i), "svg": ""} for i in (1, 2)]}
        f = self.fixture()
        f.shim.post("/api/heartbeats", behind, {"X-Sync-Key": SHIM_KEY})
        code, rep = f.run(tier="fidelity")
        self.assertEqual(code, 1, self.explain(code, rep))
        self.assertEqual(not_ok(rep), {"heartbeats": "FIDELITY"}, self.explain(code, rep))
        self.assertIn("live 2 ≠ shipped 3", reasons(rep, "heartbeats"))

    def _stage_old_progress(self, f, count):
        old = json.loads(json.dumps(f.payload["progress"]))
        old["dividends"]["items"][0]["label"] = "An older review"
        f.shim.ctl(op="stage", key="progress-observatory", value=old, count=count)

    def test_settle_waits_out_a_lagging_secondary_key(self):
        f = self.fixture()
        self._stage_old_progress(f, 2)
        code, rep = f.run()
        self.assertEqual(code, 0, self.explain(code, rep))
        settle = rep["poll"]["settle"]
        self.assertEqual(settle[0]["differing"], ["progress"], settle)
        self.assertEqual(settle[-1]["differing"], [], settle)

    def test_settle_timeout_is_fidelity(self):
        f = self.fixture()
        self._stage_old_progress(f, 10000)
        code, rep = f.run()
        self.assertEqual(code, 1, self.explain(code, rep))
        self.assertEqual(not_ok(rep), {"Progress line": "FIDELITY"}, self.explain(code, rep))

    def test_progress_build_mismatch_is_detected_with_unchanged_header_and_revision(self):
        # The actual manifest must compare the build receipt, since neither
        # header text nor source_revision changes when its log is invalidated.
        actual = json.loads((ROOT / 'scripts/dashboard-freshness/manifest.json').read_text())
        row = next(r for r in actual['rows'] if r['stat'] == 'Progress line')
        field = next(f for f in row['fields'] if f['name'] == 'build_evidence')
        manifest = fixture_manifest()
        next(r for r in manifest['rows'] if r['stat'] == 'Progress line')['fields'].append(field)
        f = self.fixture(manifest=manifest, payload_overrides={
            'progress.evidence.build': {'status': 'available', 'revision': None,
                                       'fingerprint': 'formerly-matching-source',
                                       'reference': {'file': 'META/custom/build.json', 'line': 1}}})
        code, rep = f.run()
        self.assertEqual(code, 1, self.explain(code, rep))
        self.assertEqual(not_ok(rep), {'Progress line': 'STALE'}, self.explain(code, rep))
        self.assertIn('build_evidence', reasons(rep, 'Progress line'))

    def test_head_moved_is_inconclusive_not_stale(self):
        f = self.fixture()
        (f.root / "notes.txt").write_text("a commit that touches no input\n")
        git(f.root, "add", "notes.txt")
        git(f.root, "commit", "-q", "-m", "C")
        code, rep = f.run()
        self.assertEqual(code, 3, self.explain(code, rep))
        self.assertEqual(not_ok(rep), {"Progress line": "INCONCLUSIVE"}, self.explain(code, rep))
        self.assertIn("HEAD moved since the ship", reasons(rep, "Progress line"))
        # the `head` input is what makes it inconclusive: without it the same state reads STALE
        m = fixture_manifest()
        for row in m["rows"]:
            (row.get("inputs") or {}).pop("head", None)
        mp = f.tmp / "manifest-no-head.json"
        mp.write_text(json.dumps(m))
        code, rep = f.run(manifest=mp)
        self.assertEqual(code, 1, self.explain(code, rep))
        self.assertEqual(not_ok(rep), {"Progress line": "STALE"}, self.explain(code, rep))

    def test_shipped_unavailable_full_tier_compares_live_with_fresh(self):
        f = self.fixture(truth_overrides={"pillars": THREE}, shipped_overrides={"pillars": TWO})
        (f.root / ".dashboard-last-sync.json").unlink()
        (f.root / ".dashboard-last-payload.json.gz").unlink()
        code, rep = f.run()
        self.assertFalse(rep["shipped_available"])
        self.assertEqual(code, 1, self.explain(code, rep))
        self.assertEqual(not_ok(rep), {"pillars": "STALE"}, self.explain(code, rep))
        self.assertIn("live", reasons(rep, "pillars"))
        code, rep = f.run(tier="fidelity")
        self.assertEqual(code, 2, "the fidelity tier has nothing to compare without a ship record")

    def test_shipped_unavailable_foreign_seat_is_inconclusive(self):
        """Without a ship record, a difference from a publish made on another
        seat cannot be pinned on this tree's producers."""
        f = self.fixture(truth_overrides={"pillars": THREE}, shipped_overrides={"pillars": TWO})
        f.shim.ctl(op="patch", key="intelligence", set={"publish.seat": "other-seat"})
        (f.root / ".dashboard-last-sync.json").unlink()
        (f.root / ".dashboard-last-payload.json.gz").unlink()
        code, rep = f.run()
        self.assertEqual(code, 3, self.explain(code, rep))
        self.assertEqual(not_ok(rep), {"pillars": "INCONCLUSIVE"}, self.explain(code, rep))
        self.assertIn("published from seat other-seat", reasons(rep, "pillars"))


class TierAndContracts(Base):
    """BLOCKER 1 (review-checker.md): the fidelity tier blocks only on FIDELITY
    and REGRESSED. Each currency contract below fails while live = shipped."""

    PLANTS = {
        "intelligence.trust_weighted.census_current": False,
        "intelligence.emission_analytics.compliance.max_session": 3,
        "progress.source_revision": (lambda fx: fx.rev_a),
    }
    OLD_RIGOR = {"actionable": 3, "detector_count": 9, "total_findings": 12,
                 "inputs": {"oldest_generated": "2020-01-01T00:00:00+00:00", "stale_detectors": []}}

    def test_fidelity_tier_reports_currency_contracts_as_advisories(self):
        f = self.fixture(truth_overrides={"rigor": self.OLD_RIGOR}, payload_overrides=self.PLANTS)
        code, rep = f.run(tier="fidelity")
        self.assertEqual(code, 0, self.explain(code, rep))
        self.assertEqual(not_ok(rep), {}, self.explain(code, rep))
        adv = advisories(rep)
        self.assertEqual(set(adv), {"closed (trust-weighted)", "emission tooltip", "Progress line", "rigor"}, adv)
        self.assertIn("census: published census_current=False", adv["closed (trust-weighted)"])
        self.assertIn("compliance.max_session 3 < published session 7", adv["emission tooltip"])
        self.assertIn("progress source_revision", adv["Progress line"])
        self.assertIn("input: oldest detector report", adv["rigor"])
        self.assertIn("advisory", rep["table"])

    def test_full_tier_reports_the_same_contracts_as_stale(self):
        f = self.fixture(truth_overrides={"rigor": self.OLD_RIGOR}, payload_overrides=self.PLANTS)
        code, rep = f.run()
        self.assertEqual(code, 1, self.explain(code, rep))
        self.assertEqual(not_ok(rep), {"closed (trust-weighted)": "STALE", "emission tooltip": "STALE",
                                       "Progress line": "STALE", "rigor": "STALE"}, self.explain(code, rep))
        self.assertEqual(advisories(rep), {})
        self.assertIn("STALE: census", reasons(rep, "closed (trust-weighted)"))
        self.assertIn("STALE: max_session behind", reasons(rep, "emission tooltip"))
        self.assertIn("STALE: progress source_revision", reasons(rep, "Progress line"))

    def test_progress_revision_falls_back_to_git_hash(self):
        """git_hash is the P6 interface; git_hash_full is an extra."""
        f = self.fixture(payload_overrides={"progress.source_revision": lambda fx: fx.rev_a})
        f.write_record(git_hash_full=None)
        code, rep = f.run(tier="fidelity")
        self.assertEqual(code, 0, self.explain(code, rep))
        adv = advisories(rep).get("Progress line", "")
        self.assertIn(f"STALE in the full tier: progress source_revision {f.rev_a[:11]}", adv, self.explain(code, rep))
        self.assertIn(f"≠ shipped {f.rev_b[:9]}", adv, self.explain(code, rep))

    def test_currency_contract_left_inconclusive_is_an_advisory_in_the_fidelity_tier(self):
        """A currency contract that cannot conclude because the tree moved says
        nothing about whether the shipped values are live: advisory, exit 0."""
        f = self.fixture(truth_overrides={"rigor": self.OLD_RIGOR})
        time.sleep(0.05)
        (f.root / "PhysProof" / "A.lean").write_text("theorem a : True := trivial -- edited after the ship\n")
        code, rep = f.run(tier="fidelity")
        self.assertEqual(code, 0, self.explain(code, rep))
        self.assertEqual(not_ok(rep), {}, self.explain(code, rep))
        self.assertIn("INCONCLUSIVE in the full tier: input: oldest detector report", advisories(rep).get("rigor", ""))
        code, rep = f.run()
        self.assertEqual(code, 3, self.explain(code, rep))
        self.assertEqual(not_ok(rep), {"rigor": "INCONCLUSIVE"}, self.explain(code, rep))

    def test_null_max_session_is_not_a_pass(self):
        f = self.fixture(payload_overrides={"intelligence.emission_analytics.compliance.max_session": None})
        code, rep = f.run(tier="fidelity")
        self.assertEqual(code, 0, self.explain(code, rep))
        self.assertIn("not a session number", advisories(rep).get("emission tooltip", ""), self.explain(code, rep))
        code, rep = f.run()
        self.assertEqual(code, 1, self.explain(code, rep))
        self.assertEqual(not_ok(rep), {"emission tooltip": "STALE"}, self.explain(code, rep))

    # ── revision contract ──
    def test_unknown_live_revision_is_regressed(self):
        f = self.fixture()
        f.set_live_revision("deadbeefcafe")
        code, rep = f.run(tier="fidelity")
        self.assertEqual(code, 1, self.explain(code, rep))
        self.assertEqual(not_ok(rep), {"revision": "REGRESSED"}, self.explain(code, rep))
        self.assertIn("unknown in this checkout", reasons(rep, "revision"))

    def test_diverged_live_revision_is_regressed(self):
        f = self.fixture()
        # a commit on another line of history (parent A, not B), made without
        # touching the work tree, so nothing but the revision moves
        side = git(f.root, "commit-tree", f"{f.rev_a}^{{tree}}", "-p", f.rev_a, "-m", "side")
        f.set_live_revision(side[:9])
        code, rep = f.run(tier="fidelity")
        self.assertEqual(code, 1, self.explain(code, rep))
        self.assertEqual(not_ok(rep), {"revision": "REGRESSED"}, self.explain(code, rep))
        self.assertIn("has diverged from shipped", reasons(rep, "revision"))

    def test_later_publish_is_fidelity(self):
        f = self.fixture()
        (f.root / "later.txt").write_text("a later commit, published by someone else\n")
        git(f.root, "add", "later.txt")
        git(f.root, "commit", "-q", "-m", "C")
        f.set_live_revision(git(f.root, "rev-parse", "HEAD")[:9])
        code, rep = f.run(tier="fidelity")
        self.assertEqual(code, 1, self.explain(code, rep))
        self.assertEqual(not_ok(rep), {"revision": "FIDELITY"}, self.explain(code, rep))
        self.assertIn("a later publish replaced this one", reasons(rep, "revision"))

    def test_history_tail_disagreeing_with_state_is_fidelity(self):
        f = self.fixture()
        hist = f.shim.ctl(op="get", key="history")["value"]
        hist[-1]["git_hash"] = f.rev_a[:9]
        f.shim.ctl(op="put", key="history", value=hist)
        code, rep = f.run(tier="fidelity")
        self.assertEqual(code, 1, self.explain(code, rep))
        self.assertEqual(not_ok(rep), {"revision": "FIDELITY"}, self.explain(code, rep))
        self.assertIn("/api/history tail", reasons(rep, "revision"))

    # ── sync stamp contract ──
    def test_older_synced_at_is_fidelity(self):
        f = self.fixture()
        old = "2020-01-01T00:00:00.000Z"
        f.shim.ctl(op="patch", key="current-state", set={"synced_at": old})
        f.shim.ctl(op="put", key="last-sync", value=old)
        code, rep = f.run(tier="fidelity")
        self.assertEqual(code, 1, self.explain(code, rep))
        self.assertEqual(not_ok(rep), {"⧖ sync": "FIDELITY"}, self.explain(code, rep))
        self.assertIn("is older than this publish's", reasons(rep, "⧖ sync"))

    def test_interleaved_last_sync_is_fidelity(self):
        f = self.fixture()
        f.shim.ctl(op="put", key="last-sync", value="2099-01-01T00:00:00.000Z")
        code, rep = f.run(tier="fidelity")
        self.assertEqual(code, 1, self.explain(code, rep))
        self.assertEqual(not_ok(rep), {"⧖ sync": "FIDELITY"}, self.explain(code, rep))
        self.assertIn("two syncs interleaved", reasons(rep, "⧖ sync"))

    def test_settle_waits_for_sync_stamp_after_nonce_lands(self):
        f = self.fixture()
        # The current-state nonce has landed, but its aggregate endpoint reads
        # a separate last-sync KV key that is still serving the previous value.
        f.shim.ctl(op="stage", key="last-sync", value="2020-01-01T00:00:00.000Z", count=2)
        code, rep = f.run(tier="fidelity")
        self.assertEqual(code, 0, self.explain(code, rep))
        self.assertTrue(rep["poll"]["landed"])
        self.assertIn("state", rep["poll"]["settle"][0]["differing"])
        self.assertEqual(rep["poll"]["settle"][-1]["differing"], [])
        self.assertEqual(not_ok(rep), {}, self.explain(code, rep))

    # ── ship record and polling ──
    def test_ship_record_nonce_must_match_the_payload(self):
        f = self.fixture()
        f.write_record(nonce="a-different-publish")
        code, rep = f.run(tier="fidelity")
        self.assertEqual(code, 2, self.explain(code, rep))
        self.assertTrue(any("does not carry the recorded nonce" in x for x in rep["instrument_failures"]),
                        rep["instrument_failures"])

    def test_nonce_endpoint_failure_is_instrument_not_timeout(self):
        f = self.fixture()
        f.shim.ctl(op="fail", path="/api/intelligence", status=500)
        code, rep = f.run("--poll-cap", "3", tier="fidelity")
        self.assertEqual(code, 2, self.explain(code, rep))
        self.assertEqual(verdicts(rep)["publish nonce"], "INSTRUMENT", self.explain(code, rep))
        self.assertIn("/api/intelligence: HTTP 500", reasons(rep, "publish nonce"))
        self.assertLess(rep["poll"]["window_s"], 1.0, "an endpoint failure is reported at once, not waited out")
        self.assertFalse(any(v in FINDING for v in verdicts(rep).values()), self.explain(code, rep))


class MovedAndGuards(Base):
    """Each guard that turns a fresh mismatch into INCONCLUSIVE, or a run into
    an instrument failure, reached on its own (no other guard firing)."""

    def test_seat_dependent_value_from_another_library_is_inconclusive(self):
        f = self.fixture(truth_overrides={"universe": {"kolmogorov": {"avg_density": 795.0}}},
                         shipped_overrides={"universe": {"kolmogorov": {"avg_density": 800.0}}},
                         payload_overrides={"universe_metrics.provenance.deflate": "1.2.11-classic"})
        code, rep = f.run()
        self.assertEqual(code, 3, self.explain(code, rep))
        self.assertEqual(not_ok(rep), {"K/decl": "INCONCLUSIVE"}, self.explain(code, rep))
        self.assertIn("seat-dependent: published with 1.2.11-classic", reasons(rep, "K/decl"))

    def test_seat_dependent_value_from_this_library_is_stale(self):
        f = self.fixture(truth_overrides={"universe": {"kolmogorov": {"avg_density": 795.0}}},
                         shipped_overrides={"universe": {"kolmogorov": {"avg_density": 800.0}}})
        code, rep = f.run()
        self.assertEqual(code, 1, self.explain(code, rep))
        self.assertEqual(not_ok(rep), {"K/decl": "STALE"}, self.explain(code, rep))

    def test_sorry_db_status_drift_is_inconclusive(self):
        f = self.fixture(truth_overrides={"pillars": THREE}, shipped_overrides={"pillars": TWO})
        db = json.loads((f.root / ".sorry-db").read_text())
        db["sorrys"] = [{"name": "fixture_lemma", "status": "done"}]
        (f.root / ".sorry-db").write_text(json.dumps(db))
        code, rep = f.run()
        self.assertEqual(code, 3, self.explain(code, rep))
        self.assertEqual(not_ok(rep), {"pillars": "INCONCLUSIVE"}, self.explain(code, rep))
        self.assertIn(".sorry-db statuses changed since the ship (1: fixture_lemma)", reasons(rep, "pillars"))
        self.assertNotIn("tree_fingerprint", reasons(rep, "pillars"))

    def test_input_newer_than_the_refresh_is_inconclusive(self):
        f = self.fixture(truth_overrides={"pillars": THREE}, shipped_overrides={"pillars": TWO})
        (f.root / "docs" / "extra-criteria.json").write_text("{}\n")  # an input outside tree_fingerprint
        code, rep = f.run()
        self.assertEqual(code, 3, self.explain(code, rep))
        self.assertEqual(not_ok(rep), {"pillars": "INCONCLUSIVE"}, self.explain(code, rep))
        self.assertIn("input(s) changed after the refresh began: docs/extra-criteria.json", reasons(rep, "pillars"))
        self.assertNotIn("tree_fingerprint", reasons(rep, "pillars"))

    def test_build_lock_held_is_inconclusive(self):
        f = self.fixture(truth_overrides={"pillars": THREE}, shipped_overrides={"pillars": TWO})
        self.fds.append(held_flock(f.root / ".lake-build.lock"))
        code, rep = f.run()
        self.assertEqual(code, 3, self.explain(code, rep))
        self.assertEqual(not_ok(rep), {"pillars": "INCONCLUSIVE"}, self.explain(code, rep))
        self.assertIn("while a build holds .lake-build.lock", reasons(rep, "pillars"))

    def test_producer_that_does_not_rewrite_its_store_is_instrument(self):
        """The design's "fresh derives nothing" defence: a producer exiting 0
        without rewriting its copied store would hand back the shipped value."""
        f = self.fixture(truth_overrides={"pillars": THREE, "nowrite": "pillars"}, shipped_overrides={"pillars": TWO})
        (f.root / ".pillar-progress.json").write_text(json.dumps({"pillars": TWO}))  # as the helper left it
        code, rep = f.run()
        self.assertEqual(code, 2, self.explain(code, rep))
        self.assertEqual(verdicts(rep)["pillars"], "INSTRUMENT", self.explain(code, rep))
        self.assertTrue(any("fresh producer pillars" in x and "did not rewrite .pillar-progress.json" in x
                            for x in rep["instrument_failures"]), rep["instrument_failures"])
        self.assertFalse(any(v in FINDING for v in verdicts(rep).values()), self.explain(code, rep))

    def test_mirrored_write_of_an_undeclared_path_is_a_breach(self):
        f = self.fixture()
        truth = json.loads((f.root / "truth.json").read_text())
        truth["mirror"] = str(f.root / ".scan-cache.json")
        (f.root / "truth.json").write_text(json.dumps(truth))
        code, rep = f.run(confine="none")
        self.assertEqual(code, 2, self.explain(code, rep))
        self.assertEqual(rep["isolation"]["changed"], [], "the path is not in the hashed set")
        self.assertEqual(rep["isolation"]["real_counterparts_modified"], [".scan-cache.json"], rep["isolation"])
        self.assertTrue(any("isolation breach" in x and ".scan-cache.json" in x for x in rep["instrument_failures"]),
                        rep["instrument_failures"])

    def test_publish_lock_held_is_instrument(self):
        f = self.fixture()
        self.fds.append(held_flock(f.root / ".dashboard-publish.lock"))
        t0 = time.monotonic()
        code, rep = f.run("--lock-wait", "0.5")
        self.assertEqual(code, 2, self.explain(code, rep))
        self.assertTrue(any(".dashboard-publish.lock held for" in x for x in rep["instrument_failures"]),
                        rep["instrument_failures"])
        self.assertNotIn("fresh", rep, "no sandbox run while a publish holds the lock")
        self.assertLess(time.monotonic() - t0, 30)

    def test_ghost_session_start_ahead_of_the_odometer_is_inconclusive(self):
        """The latest-session pill takes the newest session_start event (capped
        at the pushed odometer + 2); one this tree has not reached is named."""
        f = self.fixture()
        f.shim.ctl(op="put", key="events", value=[{"type": "session_start", "target": "session_8",
                                                    "timestamp": iso(), "message": "fixture"}])
        code, rep = f.run()
        self.assertEqual(code, 3, self.explain(code, rep))
        self.assertEqual(not_ok(rep), {"latest session": "INCONCLUSIVE"}, self.explain(code, rep))
        self.assertIn("pill: live 8 is ahead of fresh 7 (another seat or a ghost id)", reasons(rep, "latest session"))

    def test_sandbox_without_gnu_cp(self):
        """MAJOR 4: BSD cp (macOS) rejects --reflink; the sandbox copies in Python."""
        f = self.fixture()
        fake = self.tmp / "bsd-cp"
        fake.mkdir()
        real_cp = shutil.which("cp")
        (fake / "cp").write_text("#!/bin/sh\n"
                                 "for a in \"$@\"; do case \"$a\" in --?*) echo \"cp: illegal option -- -\" >&2; exit 64;; esac; done\n"
                                 f"exec {real_cp} \"$@\"\n")
        (fake / "cp").chmod(0o755)
        code, rep = f.run(env=dict(os.environ, PATH=f"{fake}{os.pathsep}{os.environ.get('PATH', '')}"))
        self.assertEqual(code, 0, self.explain(code, rep))
        self.assertTrue(rep["fresh"]["sandbox"]["copy_mode"].startswith("python copy"), rep["fresh"]["sandbox"])
        self.assertEqual(not_ok(rep), {})

    def worktree_fixture(self):
        f = self.fixture()
        original = f.root
        linked = self.tmp / "linked"
        git(original, "worktree", "add", "--detach", str(linked), "HEAD")
        for source in original.iterdir():
            if source.name == ".git":
                continue
            if source.is_dir():
                shutil.copytree(source, linked / source.name, dirs_exist_ok=True)
            else:
                shutil.copy2(source, linked / source.name)
        gitdir = Path(git(linked, "rev-parse", "--absolute-git-dir"))
        protected = [linked / ".git", gitdir / "HEAD", gitdir / "index", original / ".git/config"]
        before = {p: p.read_bytes() for p in protected}
        f.root = linked
        return f, before

    def test_linked_worktree_gets_private_sandbox_git(self):
        f, before = self.worktree_fixture()
        code, rep = f.run()
        self.assertEqual(code, 0, self.explain(code, rep))
        self.assertEqual(not_ok(rep), {})
        self.assertEqual({p: p.read_bytes() for p in before}, before)

    def test_explicit_git_pointer_copy_fails_before_git_init(self):
        f, before = self.worktree_fixture()
        manifest = json.loads((f.root / "manifest.json").read_text())
        manifest["sandbox"]["globs"] = [".git"]
        (f.root / "manifest.json").write_text(json.dumps(manifest))
        code, rep = f.run()
        self.assertEqual(code, 2, self.explain(code, rep))
        self.assertIn("private Git directory", str(rep.get("instrument_failures")))
        self.assertEqual({p: p.read_bytes() for p in before}, before)


class CoverageMarkup(Base):
    """MAJOR 2: the coverage cross-check must not fail open when the pill markup
    changes. Runs the real manifest over a mutated copy of the shipped client."""

    def client_copy(self, edit=None):
        dst = self.tmp / f"dsrc-{time.monotonic_ns()}"
        for sub in ("html", "lib", "assets"):
            shutil.copytree(ROOT / "dashboard" / "src" / sub, dst / "src" / sub)
        shutil.copy2(ROOT / "dashboard" / "package.json", dst / "package.json")
        app = dst / "src" / "html" / "client-app.js"
        src = app.read_text()
        if edit:
            new = edit(src)
            self.assertNotEqual(new, src, "the mutation site was not found; update the case")
            app.write_text(new)
        return dst / "src" / "html"

    def coverage(self, f, client):
        return f.run("--checks", "coverage", "--coverage-variants", "all", "--client", str(client),
                     manifest=REAL_MANIFEST)

    def test_live_status_links_are_covered(self):
        code, rep = self.coverage(self.fixture(), self.client_copy())
        self.assertEqual(code, 0, self.explain(code, rep))
        self.assertTrue({'Progress', 'Roadmap'} <= set(rep['coverage']['labels']))
        self.assertEqual(rep['coverage']['summary_location_issues'], [])

    def test_missing_live_progress_link_is_instrument(self):
        client = self.client_copy(lambda s: s.replace('id="progress-summary"', 'id="missing-progress-summary"'))
        code, rep = self.coverage(self.fixture(), client)
        self.assertEqual(code, 2, self.explain(code, rep))
        self.assertIn('Progress', rep['coverage']['rows_without_rendered_pill'])
        self.assertIn('Progress link did not render in the masthead', rep['coverage']['summary_location_issues'])

    def test_empty_roadmap_container_is_instrument(self):
        client = self.client_copy(lambda s: s.replace("+ renderRoadmapSummary() +", "+ '' +"))
        code, rep = self.coverage(self.fixture(), client)
        self.assertEqual(code, 2, self.explain(code, rep))
        self.assertIn('Roadmap', rep['coverage']['rows_without_rendered_pill'])
        self.assertIn('Roadmap link did not render in the masthead', rep['coverage']['summary_location_issues'])

    def test_duplicate_shared_header_summary_is_instrument(self):
        client = self.client_copy(lambda s: s.replace(
            "  var target = document.getElementById('stats-inline')",
            "  html += '<div id=\"progress-summary\">' + renderProgressSummary() + '</div>';\n"
            "  var target = document.getElementById('stats-inline')"))
        code, rep = self.coverage(self.fixture(), client)
        self.assertEqual(code, 2, self.explain(code, rep))
        self.assertIn('Progress is duplicated in the metric strip', rep['coverage']['summary_location_issues'])

    def test_attribute_order_and_tag_do_not_hide_a_pill(self):
        f = self.fixture()
        code0, rep0 = self.coverage(f, self.client_copy())
        self.assertEqual(code0, 0, self.explain(code0, rep0))
        lit = "'<div class=\"pp-stat pp-stat-clickable\" onclick=\"showStatTip(&quot;literature&quot;)\""

        def edit(s):
            s = s.replace(lit, "'<a id=\"pp-src\" href=\"#\" class=\"pp-stat pp-stat-clickable\" "
                               "onclick=\"showStatTip(&quot;literature&quot;)\"")
            return s.replace("'<div class=\"pp-stat pp-stat-clickable\"", "'<div data-v=\"1\" class=\"pp-stat pp-stat-clickable\"")
        code, rep = self.coverage(f, self.client_copy(edit))
        self.assertEqual(code, 0, self.explain(code, rep))
        self.assertEqual(rep["coverage"]["labels"], rep0["coverage"]["labels"])
        self.assertIn("sources", rep["coverage"]["labels"])

    def test_no_pills_is_instrument(self):
        f = self.fixture()
        client = self.client_copy(
            lambda s: s.replace("class=\"pp-stat pp-stat-clickable\"", "class=\"pp-pill pp-stat-clickable\""))
        # Header groups may live in imported modules; mutate their pills too.
        physics = client / "physics-metrics.js"
        physics.write_text(physics.read_text().replace('class="pp-stat ', 'class="pp-pill '))
        code, rep = self.coverage(f, client)
        self.assertEqual(code, 2, self.explain(code, rep))
        self.assertEqual(verdicts(rep)["header coverage"], "INSTRUMENT")
        self.assertTrue(any("found no pills" in x for x in rep["instrument_failures"]), rep["instrument_failures"])

    def test_manifest_pill_never_rendered_is_instrument(self):
        f = self.fixture()
        lit = "'<div class=\"pp-stat pp-stat-clickable\" onclick=\"showStatTip(&quot;literature&quot;)\""
        code, rep = self.coverage(f, self.client_copy(
            lambda s: s.replace(lit, lit.replace("pp-stat pp-stat-clickable", "pp-pill pp-stat-clickable"))))
        self.assertEqual(code, 2, self.explain(code, rep))
        self.assertEqual(rep["coverage"]["rows_without_rendered_pill"], ["sources"], rep["coverage"])
        self.assertTrue(any("never rendered" in x and "sources" in x for x in rep["instrument_failures"]),
                        rep["instrument_failures"])

    def test_unlabeled_pill_is_instrument(self):
        f = self.fixture()
        code, rep = self.coverage(f, self.client_copy(
            lambda s: s.replace("<div class=\"pp-stat-label\">sources</div>", "<div class=\"pp-stat-caption\">sources</div>")))
        self.assertEqual(code, 2, self.explain(code, rep))
        self.assertTrue(rep["coverage"]["unlabeled_pills"], rep["coverage"])
        self.assertTrue(any("carry no pp-stat-label" in x for x in rep["instrument_failures"]), rep["instrument_failures"])


class InstrumentMutants(unittest.TestCase):
    """Break the checker on purpose; the matching case must then pass, which
    shows that case's assertion is what catches the defect."""

    MUTANTS = {
        "fresh comparison disabled": ("elif ref_v is not MISSING and not equal(ref_v, fresh_v, cmp):",
                                      "elif False:"),
        "isolation hash ignored": ("            if changed:\n                ck.failures.append(\"isolation breach",
                                   "            if False:\n                ck.failures.append(\"isolation breach"),
        "nonce wait accepts anything": ("if all(v == want for v in got.values()):", "if True:"),
    }

    def mutant_checker(self, tmp: Path, name):
        old, new = self.MUTANTS[name]
        scripts = tmp / "mutant" / "scripts"
        scripts.mkdir(parents=True)
        src = CHECKER.read_text()
        self.assertIn(old, src, f"mutation site for '{name}' not found; update the mutant")
        (scripts / CHECKER.name).write_text(src.replace(old, new, 1))
        shutil.copytree(ROOT / "scripts" / "dashboard-freshness", scripts / "dashboard-freshness",
                        ignore=shutil.ignore_patterns("__pycache__"))
        for helper in ("_input_fingerprint.py", "build-unified-validation.py", "_build_status.py",
                       "_lean_sources.py"):
            shutil.copy2(ROOT / "scripts" / helper, scripts / helper)
        return scripts / CHECKER.name

    def run_with(self, checker, fixture, *extra, confine="none"):
        out = fixture.tmp / f"mut-{time.monotonic_ns()}.json"
        (fixture.tmp / "sandboxes").mkdir(exist_ok=True)
        p = subprocess.run([sys.executable, str(checker), "--tier", "full", "--root", str(fixture.root),
                            "--manifest", str(fixture.root / "manifest.json"), "--url", fixture.shim.url,
                            "--json", str(out), "--sandbox-parent", str(fixture.tmp / "sandboxes"),
                            "--coverage-variants", "live", "--confine", confine,
                            "--routes", str(ROUTES), "--client", str(CLIENT), *FAST_POLL, *extra],
                           capture_output=True, text=True, timeout=300)
        return p.returncode, json.loads(out.read_text())

    def test_mutants_are_caught_by_their_cases(self):
        with tempfile.TemporaryDirectory(prefix="freshness-mutant-") as t:
            tmp = Path(t)
            (tmp / "m1").mkdir()
            m1 = Fixture(tmp / "m1", truth_overrides={"pillars": THREE}, shipped_overrides={"pillars": TWO})
            (tmp / "m9").mkdir()
            m9 = Fixture(tmp / "m9")
            truth = json.loads((m9.root / "truth.json").read_text())
            truth["leak"] = str(m9.root / ".sorry-db")
            (m9.root / "truth.json").write_text(json.dumps(truth))
            (tmp / "m4").mkdir()
            m4 = Fixture(tmp / "m4")
            intel = m4.shim.ctl(op="get", key="intelligence")["value"]
            intel["publish"]["nonce"] = "previous-publish"
            m4.shim.ctl(op="stage", key="intelligence", value=intel, count=10000)
            try:
                code, rep = self.run_with(self.mutant_checker(tmp / "x1", "fresh comparison disabled"), m1)
                self.assertEqual(code, 0, "with the fresh comparison disabled, M1's plant goes unseen")
                self.assertEqual(not_ok(rep), {})
                code, rep = self.run_with(self.mutant_checker(tmp / "x2", "isolation hash ignored"), m9)
                self.assertEqual(code, 0, "with the isolation hash ignored, M9's leak goes unseen")
                code, rep = self.run_with(self.mutant_checker(tmp / "x3", "nonce wait accepts anything"), m4,
                                          "--poll-cap", "1.0")
                self.assertEqual(code, 0, "with the nonce wait disabled, M4b's lag goes unseen")
            finally:
                for fx in (m1, m9, m4):
                    fx.close()


if __name__ == "__main__":
    if not shutil.which("node"):
        # The checker cannot run on a seat without node (it exits 2 there), so a
        # green suite here would claim a verification this seat cannot make.
        print("FAIL: node is not installed; scripts/check-dashboard-freshness.py cannot run on this seat",
              file=sys.stderr)
        sys.exit(1)
    unittest.main(verbosity=2)
