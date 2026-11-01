#!/usr/bin/env python3
"""check-dashboard-freshness.py — prove that the dashboard header is current (s920).

Design: META/s920-header-freshness/DESIGN.md §3 (standing directive
"Dashboard freshness (session 920)" in DIRECTIVES.md). For every header stat
it puts three values side by side:

  live     fetched now from the dashboard endpoints;
  shipped  what scripts/push-dashboard.sh actually POSTed
           (.dashboard-last-payload.json.gz, recorded after HTTP 200), turned
           into what the Worker serves by running the REAL handler
           (handleApiRequest from dashboard/src/api/routes.js) over an
           in-memory KV — the Worker's transform is reused, never re-implemented;
  fresh    re-derived now in a sandbox copy of this tree by the commands in
           scripts/dashboard-freshness/manifest.json — NOT by
           scripts/refresh-dashboard-metrics.sh, so a store that helper forgot
           cannot be forgotten twice and compare equal (DESIGN §3.2).

Verdicts per row:
  OK            all present columns agree;
  FIDELITY      live differs from shipped after the propagation window
                (overwrite, KV lag, write failure), or the publish nonce never
                became visible ("propagation timeout");
  STALE         shipped (or live, when nothing was recorded as shipped)
                differs from fresh, or a currency contract failed: a producer
                did not run, or ran on stale inputs;
  REGRESSED     the live revision went behind or away from what was shipped
                (without a ship record: is not HEAD or an ancestor of HEAD);
  INCONCLUSIVE  the values differ but the tree moved since the ship (the ship
                record's tree_fingerprint, or a row input newer than the
                refresh), a build is running, or a seat-dependent value came
                from another seat's library.

Tiers and blocking (DESIGN §3.6): the fidelity tier answers "is the live site
what was shipped?" and reaches exit 1 only through FIDELITY or REGRESSED. A
currency verdict it can see without a sandbox (a STALE census, emission,
rigor-input or progress-revision contract, or such a contract left
inconclusive because the tree moved) is printed as an advisory and does not
change its exit code; the full tier reports the same contract as a STALE row.

Exit codes:
  0  every row OK
  1  any FIDELITY, STALE or REGRESSED row (also: the helper calls the
     manifest's producers out of dependency order)
  2  instrument failure and no definite finding: an endpoint did not answer
     200, a body did not parse, a key or a manifest entry was missing, a pill
     has no freshness contract (or the header render found no pills, a pill
     without a label, or a manifest pill that never renders even in the
     maximal variant), a fresh producer crashed or did not write its store,
     or a tracked store in the real tree changed during the run. Never
     reported as a pass.
  3  inconclusive only

Usage:
  python3 scripts/check-dashboard-freshness.py [--tier fidelity|full] [--url URL]
          [--root DIR] [--json PATH]
  --tier fidelity  (default) live vs shipped, after polling until this
                   publish's nonce is visible (0,2,5,10,20,40 s back-off, 90 s
                   cap). ~1-3 s plus KV lag. push-dashboard.sh runs it (P7).
                   Currency contracts are advisories here (see above).
  --tier full      fidelity plus the fresh column in a sandbox, the coverage
                   cross-check (the shipped renderStats and renderLiveView
                   rendered in a node vm; every pill and Live status link must
                   have a manifest row) and the helper-order
                   cross-check (python3/bash shadowed while sourcing the
                   helper). ~1-2 min. deploy Layer 5, make end Phase E, and
                   `make dashboard-freshness` run it.
Test and debugging flags are listed by --help.
"""
from __future__ import annotations

import argparse
import concurrent.futures
import datetime as _dt
import fcntl
import gzip
import hashlib
import json
import os
import re
import shutil
import socket
import subprocess
import sys
import tempfile
import time
import urllib.error
import urllib.request
import zlib
from pathlib import Path

HERE = Path(__file__).resolve().parent
PKG = HERE / "dashboard-freshness"
REPO = HERE.parent
sys.path.insert(0, str(PKG))
sys.path.insert(0, str(HERE))
import sandbox as sbx  # noqa: E402
from _input_fingerprint import tree_fingerprint, validation_build_inputs  # noqa: E402

EXIT_OK, EXIT_FINDING, EXIT_INSTRUMENT, EXIT_INCONCLUSIVE = 0, 1, 2, 3
FINDINGS = ("REGRESSED", "FIDELITY", "STALE")
SEVERITY = {"INSTRUMENT": 5, "REGRESSED": 4, "FIDELITY": 3, "STALE": 2, "INCONCLUSIVE": 1, "OK": 0}
DEFAULT_SCHEDULE = (0, 2, 5, 10, 20, 40)
DEFAULT_CAP = 90.0
MISSING = object()
ALL_CHECKS = ("fidelity", "fresh", "coverage", "order", "isolation")
# Contracts whose question is "was the shipped value current?" (DESIGN §3.4);
# a manifest contract may override with "kind": "currency" | "fidelity".
CURRENCY_CONTRACTS = frozenset({"true", "rigor_inputs_current", "emission_current", "progress_revision"})


class Instrument(Exception):
    """The instrument could not measure (exit 2)."""


class EndpointFailed(Exception):
    def __init__(self, ep, detail):
        super().__init__(f"{ep}: {detail}")
        self.ep, self.detail = ep, detail


# ───────────────────────── small helpers ─────────────────────────

def utcnow() -> str:
    return _dt.datetime.now(_dt.timezone.utc).isoformat()


def parse_iso(s):
    if not isinstance(s, str) or not s:
        return None
    try:
        t = _dt.datetime.fromisoformat(s.replace("Z", "+00:00"))
    except ValueError:
        return None
    if t.tzinfo is None:
        t = t.replace(tzinfo=_dt.timezone.utc)
    return t.timestamp()


def short(value, width=24) -> str:
    if value is MISSING:
        return "—"
    if isinstance(value, float):
        s = repr(round(value, 6))
    elif isinstance(value, (dict, list)):
        s = json.dumps(value, sort_keys=True, separators=(",", ":"), ensure_ascii=False)
        if len(s) > width:
            s = f"[{len(value)}]#" + hashlib.sha256(s.encode()).hexdigest()[:8]
    else:
        s = str(value)
    return s if len(s) <= width else s[: width - 1] + "…"


def jsonable(value):
    if value is MISSING:
        return None
    s = json.dumps(value, sort_keys=True, ensure_ascii=False, default=str)
    if len(s) > 400:
        return {"sha256": hashlib.sha256(s.encode()).hexdigest(), "json_bytes": len(s),
                "len": len(value) if hasattr(value, "__len__") else None}
    return value


def get_path(doc, path: str):
    if path in ("", None):
        return doc
    cur = doc
    for seg in path.split("."):
        if isinstance(cur, list) and re.fullmatch(r"-?\d+", seg):
            i = int(seg)
            if -len(cur) <= i < len(cur):
                cur = cur[i]
                continue
            return MISSING
        if isinstance(cur, dict) and seg in cur:
            cur = cur[seg]
            continue
        return MISSING
    return cur


def git(root: Path, *args, timeout=30):
    try:
        r = subprocess.run(["git", "-C", str(root), *args], capture_output=True, text=True, timeout=timeout,
                           env=dict(os.environ, GIT_OPTIONAL_LOCKS="0"))
    except (OSError, subprocess.SubprocessError):
        return None
    return r.stdout.strip() if r.returncode == 0 else None


def git_rc(root: Path, *args, timeout=30):
    try:
        return subprocess.run(["git", "-C", str(root), *args], capture_output=True, timeout=timeout,
                              env=dict(os.environ, GIT_OPTIONAL_LOCKS="0")).returncode
    except (OSError, subprocess.SubprocessError):
        return None


def same_revision(a, b) -> bool:
    if not isinstance(a, str) or not isinstance(b, str) or not a or not b:
        return False
    x, y = a.lower(), b.lower()
    if x == y:
        return True
    hexy = re.fullmatch(r"[0-9a-f]{7,40}", x) and re.fullmatch(r"[0-9a-f]{7,40}", y)
    return bool(hexy) and (x.startswith(y) or y.startswith(x))


def lock_held(path: Path) -> bool:
    """True when another process holds an flock on path (never creates it)."""
    try:
        fd = os.open(path, os.O_RDONLY)
    except OSError:
        return False
    try:
        fcntl.flock(fd, fcntl.LOCK_SH | fcntl.LOCK_NB)
    except OSError:
        return True
    else:
        fcntl.flock(fd, fcntl.LOCK_UN)
        return False
    finally:
        os.close(fd)


# ───────────────────────── manifest ─────────────────────────

def load_manifest(path: Path) -> dict:
    try:
        m = json.loads(Path(path).read_text())
    except (OSError, ValueError) as exc:
        raise Instrument(f"manifest {path} unreadable: {exc}")
    if m.get("schema_version") != 1:
        raise Instrument(f"manifest {path}: unsupported schema_version {m.get('schema_version')!r}")
    for key in ("endpoints", "producers", "rows"):
        if key not in m:
            raise Instrument(f"manifest {path}: missing '{key}'")
    producers = m["producers"]
    for pid, p in producers.items():
        if not p.get("contract") and not p.get("cmd"):
            raise Instrument(f"manifest producer {pid}: needs 'cmd' or 'contract'")
        if "helper_step" not in p:
            raise Instrument(f"manifest producer {pid}: needs 'helper_step'")
        for d in p.get("depends_on", []):
            if d not in producers:
                raise Instrument(f"manifest producer {pid}: depends_on unknown producer {d}")
    writers = {}
    for pid, p in producers.items():
        for rel in list(p.get("outputs", [])) + list(p.get("also_writes", [])):
            writers.setdefault(rel, []).append(pid)
    m["_writers"] = writers
    seen = set()
    for row in m["rows"]:
        if row.get("stat") in seen:
            raise Instrument(f"manifest: duplicate row {row.get('stat')!r}")
        seen.add(row.get("stat"))
        for f in row.get("fields", []):
            if "supersede_stamp" in f:
                raise Instrument(f"manifest row {row['stat']}: 'supersede_stamp' is retired (a stamp alone is not a "
                                 "content version); use \"supersede\": {\"count\": ..., \"stamp\": ...}")
            sup = f.get("supersede")
            if sup is not None and not (isinstance(sup, dict) and isinstance(sup.get("count"), str)
                                        and isinstance(sup.get("stamp"), str)):
                raise Instrument(f"manifest row {row['stat']}: field {f.get('name')}: 'supersede' needs "
                                 "string 'count' and 'stamp' paths")
            fr = f.get("fresh")
            if fr and "store" in fr and fr["store"] not in writers and fr["store"] not in m.get("inputs_not_derived", {}):
                raise Instrument(f"manifest row {row['stat']}: fresh store {fr['store']} is written by no "
                                 "producer; a fresh value read from a copied store derives nothing")
            if fr and "stdout" in fr and fr["stdout"] not in producers:
                raise Instrument(f"manifest row {row['stat']}: unknown stdout producer {fr['stdout']}")
    # topological order (manifest order breaks ties)
    order, state = [], {}

    def visit(pid, stack=()):
        if state.get(pid) == 2:
            return
        if state.get(pid) == 1:
            raise Instrument("manifest depends_on cycle: " + " -> ".join(stack + (pid,)))
        state[pid] = 1
        for d in producers[pid].get("depends_on", []):
            visit(d, stack + (pid,))
        state[pid] = 2
        order.append(pid)

    for pid in producers:
        visit(pid)
    m["_order"] = order
    return m


# ───────────────────────── network ─────────────────────────

def fetch(base: str, ep: str, timeout=30.0) -> dict:
    url = base.rstrip("/") + ep
    req = urllib.request.Request(url, headers={"Accept-Encoding": "gzip", "Cache-Control": "no-cache",
                                               "User-Agent": "physproof-freshness-check/1"})
    t0 = time.monotonic()
    try:
        with urllib.request.urlopen(req, timeout=timeout) as r:
            raw = r.read()
            status = r.status
            if (r.headers.get("Content-Encoding") or "").lower() == "gzip":
                raw = gzip.decompress(raw)
    except urllib.error.HTTPError as exc:
        return {"status": exc.code, "body": None, "error": f"HTTP {exc.code}", "s": round(time.monotonic() - t0, 3)}
    except (urllib.error.URLError, OSError, ValueError) as exc:
        return {"status": 0, "body": None, "error": f"{type(exc).__name__}: {exc}", "s": round(time.monotonic() - t0, 3)}
    try:
        body = json.loads(raw)
    except ValueError:
        return {"status": status, "body": None, "error": "body is not JSON", "s": round(time.monotonic() - t0, 3)}
    return {"status": status, "body": body, "error": None if status == 200 else f"HTTP {status}",
            "s": round(time.monotonic() - t0, 3), "bytes": len(raw)}


def schedule_offsets(waits, cap):
    t, out = 0.0, []
    for w in waits:
        t += float(w)
        if t > cap:
            break
        out.append(t)
    if not out or out[-1] < cap:
        out.append(cap)
    return out


# ───────────────────────── node helpers ─────────────────────────

def node_bin():
    n = shutil.which("node")
    if not n:
        raise Instrument("node is not installed: the shipped column and the header render need it")
    return n


def run_node(script: str, args: list, timeout=120) -> dict:
    cmd = [node_bin(), "--no-warnings", str(PKG / script), *map(str, args)]
    r = subprocess.run(cmd, capture_output=True, text=True, timeout=timeout)
    if r.returncode != 0:
        raise Instrument(f"{script} {args[0] if args else ''} failed (exit {r.returncode}): "
                         f"{(r.stderr or r.stdout).strip()[-600:]}")
    return r


# ───────────────────────── the checker ─────────────────────────

class Checker:
    def __init__(self, args):
        self.args = args
        self.root = Path(args.root).resolve()
        self.manifest_path = Path(args.manifest) if args.manifest else PKG / "manifest.json"
        self.manifest = load_manifest(self.manifest_path)
        self.endpoints = self.manifest["endpoints"]
        self.tier = args.tier
        default = ("fidelity",) if self.tier == "fidelity" else ALL_CHECKS
        self.checks = set(args.checks.split(",")) if args.checks else set(default)
        unknown = self.checks - set(ALL_CHECKS)
        if unknown:
            raise Instrument(f"unknown --checks {sorted(unknown)}")
        self.failures: list[str] = []      # instrument failures (exit 2)
        self.notes: list[str] = []
        self.extra_rows: list[dict] = []
        self.head = git(self.root, "rev-parse", "--verify", "-q", "HEAD")
        self.hostname = socket.gethostname()
        self.shipped = None                 # {"record", "payload", "responses"}
        self.shipped_unavailable = None     # reason string
        self.live: dict = {}
        self.poll: dict = {}
        self.fresh = None                   # FreshResult
        self.coverage = None
        self.order = None
        self.isolation = None
        self._glob_cache: dict = {}
        self._derive_cache: dict = {}
        self.routes = Path(args.routes) if args.routes else self._repo_file("dashboard/src/api/routes.js")
        self.client = Path(args.client) if args.client else self._repo_file("dashboard/src/html")

    def _repo_file(self, rel):
        p = self.root / rel
        return p if p.exists() else REPO / rel

    def ep_path(self, key):
        if key not in self.endpoints:
            raise Instrument(f"manifest has no endpoint '{key}'")
        return self.endpoints[key]

    # ── shipped ──
    def load_shipped(self):
        rec_path = Path(self.args.last_sync) if self.args.last_sync else self.root / ".dashboard-last-sync.json"
        pay_path = Path(self.args.payload) if self.args.payload else self.root / ".dashboard-last-payload.json.gz"
        if not rec_path.exists() and not pay_path.exists():
            self.shipped_unavailable = (f"no ship record ({rec_path.name}, {pay_path.name}): no push from this "
                                        "checkout has recorded what it sent")
            return
        if not rec_path.exists() or not pay_path.exists():
            raise Instrument(f"ship record incomplete: {rec_path.name} {'present' if rec_path.exists() else 'missing'}, "
                             f"{pay_path.name} {'present' if pay_path.exists() else 'missing'}")
        try:
            record = json.loads(rec_path.read_text())
        except (OSError, ValueError) as exc:
            raise Instrument(f"{rec_path} unreadable: {exc}")
        for key in ("nonce", "response_timestamp", "git_hash", "physproof_tree", "tree_fingerprint", "synced_at_local"):
            if key not in record:
                raise Instrument(f"{rec_path.name} lacks '{key}' (P6 interface)")
        try:
            raw = pay_path.read_bytes()
            if pay_path.suffix == ".gz":
                raw = gzip.decompress(raw)
            payload = json.loads(raw)
        except (OSError, ValueError, EOFError, zlib.error) as exc:
            raise Instrument(f"{pay_path} unreadable: {exc}")
        nonce = get_path(payload, "sorry_db.publish.nonce")
        if nonce != record["nonce"] or get_path(payload, "intelligence.publish.nonce") != record["nonce"]:
            raise Instrument(f"{pay_path.name} does not carry the recorded nonce {record['nonce']} "
                             f"(sorry_db.publish.nonce={nonce if nonce is not MISSING else None})")
        with tempfile.TemporaryDirectory(prefix="freshness-shipped-") as tmp:
            out = Path(tmp) / "materialized.json"
            src = Path(tmp) / "payload.json"
            src.write_bytes(raw)
            eps = [self.ep_path(k) for k in self.manifest.get("fidelity_endpoints", self.endpoints)]
            argv = ["materialize", "--routes", self.routes, "--payload", src, "--out", out]
            for ep in eps:
                argv += ["--endpoint", ep]
            run_node("worker_shim.mjs", argv)
            mat = json.loads(out.read_text())
        if mat["sync"]["status"] != 200:
            raise Instrument(f"the Worker handler refuses the shipped payload: HTTP {mat['sync']['status']} "
                             f"{json.dumps(mat['sync']['body'])[:300]}")
        self.shipped = {"record": record, "payload": payload, "responses": mat["responses"],
                        "record_path": str(rec_path), "materializer": self.materializer_info()}

    def materializer_info(self):
        """Which routes.js turned the payload into the shipped column. It is the
        working-tree copy, not necessarily the deployed Worker: between an
        undeployed routes.js edit and its deploy, a FIDELITY row can be a code
        difference rather than a data one, so the state is recorded and an
        uncommitted edit is named in the notes."""
        routes = Path(self.routes).resolve()
        info = {"routes": str(routes), "git_dirty": None, "last_commit": None}
        top = git(routes.parent, "rev-parse", "--show-toplevel")
        if top:
            rel = os.path.relpath(routes, top)
            status = git(Path(top), "status", "--porcelain", "--", rel)
            info["git_dirty"] = bool(status) if status is not None else None
            info["last_commit"] = git(Path(top), "log", "-1", "--format=%H", "--", rel) or None
        if info["git_dirty"]:
            self.notes.append(f"the shipped column was materialized with {routes} which has uncommitted changes "
                              "(the deployed Worker may differ); a FIDELITY row may be a code difference, not a data one")
        return info

    # ── live ──
    def collect_live(self):
        base = self.args.url
        eps = list(self.manifest.get("fidelity_endpoints", self.endpoints))
        nonce_paths = self.manifest.get("nonce_paths", {})
        attempts = []
        landed = None
        endpoint_failure = None
        if self.shipped:
            want = self.shipped["record"]["nonce"]
            waits = [float(x) for x in self.args.poll_schedule.split(",")] if self.args.poll_schedule else DEFAULT_SCHEDULE
            cap = float(self.args.poll_cap) if self.args.poll_cap is not None else DEFAULT_CAP
            t0 = time.monotonic()
            landed = False
            for off in schedule_offsets(waits, cap):
                delay = t0 + off - time.monotonic()
                if delay > 0:
                    time.sleep(delay)
                got = {}
                for key, npath in nonce_paths.items():
                    resp = fetch(base, self.ep_path(key))
                    self.live[self.ep_path(key)] = resp
                    got[key] = get_path(resp["body"], npath) if resp["body"] is not None else MISSING
                seen = {k: (None if v is MISSING else v) for k, v in got.items()}
                attempts.append({"t": round(time.monotonic() - t0, 2), "nonces": seen})
                failed = [f"{self.ep_path(k)}: {self.live[self.ep_path(k)]['error'] or 'no body'}"
                          for k in nonce_paths
                          if self.live[self.ep_path(k)]["status"] != 200 or self.live[self.ep_path(k)]["body"] is None]
                if failed:
                    # An endpoint that does not answer 200 with JSON is an
                    # instrument failure (DESIGN §3.1, exit 2), not a
                    # propagation timeout: it is reported as such, not waited out.
                    endpoint_failure = "; ".join(failed)
                    break
                if all(v == want for v in got.values()):
                    landed = True
                    break
            self.poll = {"wanted": want, "landed": landed, "attempts": attempts,
                         "window_s": round(time.monotonic() - t0, 2), "cap_s": cap,
                         "endpoint_failure": endpoint_failure}
        for key in eps:
            ep = self.ep_path(key)
            if ep not in self.live:
                self.live[ep] = fetch(base, ep)
        if self.shipped and landed:
            self.settle(base, eps, nonce_paths)
        if self.checks & {"fidelity", "fresh"}:
            for key in eps:
                r = self.live[self.ep_path(key)]
                if r["status"] != 200 or r["body"] is None:
                    self.failures.append(f"live {self.ep_path(key)}: {r['error'] or 'no body'}")

    def settle(self, base, eps, nonce_paths):
        """The nonce proves current-state and intelligence landed. The other
        keys of the same /api/sync are written in the same Promise.all but are
        separate KV entries, so one can still be served stale for a moment:
        re-read only the endpoints whose manifest fields differ from shipped,
        on the same back-off, until they agree or the window closes."""
        waits = [float(x) for x in self.args.poll_schedule.split(",")] if self.args.poll_schedule else DEFAULT_SCHEDULE
        cap = float(self.args.poll_cap) if self.args.poll_cap is not None else DEFAULT_CAP
        cap = max(min(5.0, cap), cap - float(self.poll.get("window_s") or 0))  # one propagation budget in total
        # An aggregate endpoint can carry both a current nonce and a stale
        # secondary KV value (notably last-sync). Recheck that endpoint too.
        others = eps
        t0 = time.monotonic()
        rounds = []
        for off in [0.0] + schedule_offsets(waits[1:] or [cap], cap):
            delay = t0 + off - time.monotonic()
            if delay > 0:
                time.sleep(delay)
            if off > 0:
                for key in pending:
                    self.live[self.ep_path(key)] = fetch(base, self.ep_path(key))
            pending = [k for k in others if self.endpoint_differs(k)]
            rounds.append({"t": round(time.monotonic() - t0, 2), "differing": pending})
            if not pending:
                break
        self.poll["settle"] = rounds

    def endpoint_differs(self, key):
        r = self.live.get(self.ep_path(key)) or {}
        if r.get("status") != 200:
            return False  # a failing endpoint is reported as such, not waited out
        for row in self.manifest["rows"]:
            # Worker-authored timestamps cannot be compared to the locally
            # materialized response. They CAN be checked for same-sync
            # coherence, using the same manifest contract as the verdict.
            if any(c.get("name") == "sync_stamp" for c in row.get("contracts", [])):
                stamps = {f["name"]: f["live"] for f in row.get("fields", [])
                          if f["name"] in ("synced_at", "last_sync")}
                if len(stamps) == 2 and any(s.partition(":")[0] == key for s in stamps.values()):
                    try:
                        synced = self.resolve(stamps["synced_at"], self.live, "live")
                        last = self.resolve(stamps["last_sync"], self.live, "live")
                    except EndpointFailed:
                        pass  # endpoint errors remain instrument failures
                    else:
                        if synced is not MISSING and last is not MISSING and synced != last:
                            return True
            for f in row.get("fields", []):
                spec = f["live"]
                if not isinstance(spec, str) or spec.partition(":")[0] != key or not f.get("fidelity", True):
                    continue
                try:
                    a = self.resolve(spec, self.live, "live")
                    b = self.resolve(spec, self.shipped["responses"], "shipped")
                except EndpointFailed:
                    continue
                if a is not MISSING and b is not MISSING and not equal(a, b, f.get("compare")) \
                        and not self.superseded(f)[0]:
                    return True
        return False

    def superseded(self, f):
        """(True, note) when the live value is newer CONTENT than the shipped
        one: a legitimate fast-path write after the sync (W2: a heartbeat POST
        updates /api/heartbeats and the summary key). The Worker's own rule
        (heartbeatsSummaryNewer in routes.js) decides: heartbeats are only
        ever added, so a higher count is newer; on an equal count the newer
        stamp wins (an SVG added to an entry). The stamp alone is not a
        content version: a checkout that is behind re-extracts and POSTs a
        newer stamp with a LOWER count, and that is a rollback, not an update."""
        spec = f.get("supersede")
        if not spec or not self.shipped:
            return False, None
        try:
            ca = self.resolve(spec["count"], self.live, "live")
            cb = self.resolve(spec["count"], self.shipped["responses"], "shipped")
            a = parse_iso(self.resolve(spec["stamp"], self.live, "live"))
            b = parse_iso(self.resolve(spec["stamp"], self.shipped["responses"], "shipped"))
        except (EndpointFailed, TypeError):
            return False, None
        num = lambda v: isinstance(v, (int, float)) and not isinstance(v, bool)  # noqa: E731
        if not num(ca) or not num(cb):
            return False, None
        cname = spec["count"].split(":", 1)[1]
        if ca > cb:
            return True, f"live {cname} {ca} > shipped {cb} (a fast-path update after this sync)"
        if ca == cb and a is not None and b is not None and a > b:
            return True, (f"live {spec['stamp'].split(':', 1)[1]} is newer than shipped at the same {cname} "
                          "(a fast-path update after this sync)")
        return False, None

    # ── values ──
    def body_of(self, responses, key, side):
        ep = self.ep_path(key)
        r = responses.get(ep) if responses else None
        if r is None:
            raise EndpointFailed(ep, f"{side}: not fetched")
        if r.get("status") != 200 or r.get("body") is None:
            raise EndpointFailed(ep, f"{side}: {r.get('error') or 'HTTP ' + str(r.get('status'))}")
        return r["body"]

    def resolve(self, spec, responses, side):
        if isinstance(spec, list):
            for s in spec:
                v = self.resolve(s, responses, side)
                if v is not MISSING:
                    return v
            return MISSING
        if isinstance(spec, dict):
            return {k: self.resolve(s, responses, side) for k, s in spec.items()}
        key, _, path = spec.partition(":")
        return get_path(self.body_of(responses, key, side), path)

    def reference_side(self):
        return ("shipped", self.shipped["responses"]) if self.shipped else ("live", self.live)

    def publish_block(self, responses, side):
        try:
            p = get_path(self.body_of(responses, "intelligence", side), "publish")
        except EndpointFailed:
            return None
        return p if isinstance(p, dict) else None

    # ── fresh ──
    def run_fresh(self):
        self.fresh = Fresh(self)
        self.fresh.run()

    # ── coverage (DESIGN §3.2 cross-check 1) ──
    def run_coverage(self):
        responses = self.live if self.live else (self.shipped or {}).get("responses")
        keys = {k: self.ep_path(k) for k in ("state", "intelligence", "progress", "heartbeats") if k in self.endpoints}
        # The header renders /api/state as the page loads it, sessions and the
        # live feed included: the latest-session pill takes the largest of
        # sorry_db.session, the session ids and the session_start events.
        rkey = self.manifest.get("render_state_endpoint")
        if rkey and self.live:
            ep = self.ep_path(rkey)
            if ep not in self.live:
                self.live[ep] = fetch(self.args.url, ep)
            r = self.live[ep]
            if r["status"] != 200 or r["body"] is None:
                raise Instrument(f"coverage: live {ep}: {r['error'] or 'no body'}")
            keys["state"] = ep
        state = (responses or {}).get(keys.get("state", "")) or {}
        if state.get("status") != 200 or state.get("body") is None:
            raise Instrument("coverage: no /api/state body to render the header from")
        with tempfile.TemporaryDirectory(prefix="freshness-render-") as tmp:
            src = Path(tmp) / "responses.json"
            src.write_text(json.dumps({"responses": responses, "keys": keys}))
            out = Path(tmp) / "render.json"
            run_node("render_header.mjs", ["stats", "--variants", self.args.coverage_variants,
                                           "--responses", src, "--out", out, "--client", self.client])
            rendered = json.loads(out.read_text())
        covered = {}
        for row in self.manifest["rows"]:
            for lab in row.get("pill_labels", []):
                covered.setdefault(lab, []).append(row["stat"])
        labels = rendered["labels"]
        variants = rendered["variants"]
        missing_fn = sorted({f for v in variants.values() for f in v.get("missing", [])})
        uncovered = [lab for lab in labels if lab not in covered]
        never = sorted(set(covered) - set(labels))
        unlabeled = [dict(u, variant=name) for name, v in variants.items() for u in v.get("unlabeled", [])]
        empty = sorted(name for name, v in variants.items() if not v.get("pills"))
        location_issues = sorted({issue for v in variants.values() for issue in v.get("summary_location_issues", [])})
        # With every variant rendered (the maximal one switches every
        # conditional pill on), a manifest pill that never renders means the
        # renderer did not see it: a changed markup the parser misses would
        # otherwise read as "nothing uncovered" (the check fails open). With
        # the live variant alone a conditional pill may legitimately be off.
        maximal = self.args.coverage_variants == "all"
        unseen = never if maximal else []
        self.coverage = {"labels": labels, "uncovered": uncovered, "unresolved_functions": missing_fn,
                         "rows_without_rendered_pill": never, "variants": sorted(variants),
                         "unlabeled_pills": unlabeled, "variants_without_pills": empty,
                         "summary_location_issues": location_issues,
                         "live_values": {p["key"]: p["value"] for p in variants["live"]["pills"]}}
        problems = []
        for issue in location_issues:
            self.failures.append("coverage: " + issue)
            problems.append(issue)
        for lab in uncovered:
            self.failures.append(f"coverage: the '{lab}' pill has no freshness contract in "
                                 f"{self.manifest_path.name}")
            problems.append(f"no contract: {lab}")
        if empty:
            self.failures.append("coverage: the renderer found no pills in variant(s) " + ", ".join(empty)
                                 + "; the header markup changed or the parser no longer matches it")
            problems.append("no pills rendered: " + ", ".join(empty))
        if unlabeled:
            self.failures.append(f"coverage: {len(unlabeled)} rendered pill(s) carry no pp-stat-label, so no "
                                 "freshness contract can match them: "
                                 + "; ".join(f"<{u['tag']}> {u['title'][:60]!r} ({u['variant']})" for u in unlabeled[:4]))
            problems.append(f"unlabeled pills: {len(unlabeled)}")
        if unseen:
            self.failures.append("coverage: manifest pill(s) never rendered in any variant, including the maximal "
                                 "one: " + ", ".join(unseen) + " (the renderer missed them, or the pill was "
                                 "removed and its manifest row is now dead)")
            problems.append("never rendered: " + ", ".join(unseen))
        if missing_fn:
            self.failures.append("coverage: the header could not be rendered whole; unresolved names in the "
                                 "shipped client code: " + ", ".join(missing_fn))
            problems.append("unresolved: " + ", ".join(missing_fn))
        self.extra_rows.append({"stat": "header coverage", "pill_labels": [],
                                "verdict": "INSTRUMENT" if problems else "OK",
                                "reasons": problems
                                or [f"{len(labels)} rendered labels, each with a manifest row"
                                    + (", and every manifest pill rendered" if maximal else "")
                                    + f" (variants: {', '.join(sorted(variants))})"],
                                "fields": []})

    # ── helper order (DESIGN §3.2 cross-check 2) ──
    def run_order(self):
        helper = Path(self.args.helper) if self.args.helper else self.root / self.manifest.get(
            "helper", "scripts/refresh-dashboard-metrics.sh")
        if not helper.is_file():
            raise Instrument(f"order: helper {helper} not found")
        steps = {}
        for p in self.manifest["producers"].values():
            steps.setdefault(p["helper_step"], set()).update(p.get("outputs", []) + p.get("also_writes", []))
        calls = probe_helper(helper, {k: sorted(v) for k, v in steps.items()})
        first = {}
        for i, (name, _argv) in enumerate(calls):
            first.setdefault(name, i)
        problems = []
        producers = self.manifest["producers"]
        for pid in self.manifest["_order"]:
            step = producers[pid]["helper_step"]
            if step not in first:
                problems.append(f"{pid}: the helper never calls {step}")
        for pid in self.manifest["_order"]:
            step = producers[pid]["helper_step"]
            for dep in producers[pid].get("depends_on", []):
                dstep = producers[dep]["helper_step"]
                if dstep == step or step not in first or dstep not in first:
                    continue
                if first[dstep] > first[step]:
                    problems.append(f"{pid} ({step}, call {first[step] + 1}) runs before its input "
                                    f"{dep} ({dstep}, call {first[dstep] + 1})")
        self.order = {"helper": str(helper), "calls": [c[0] for c in calls], "problems": problems}
        verdict = "STALE" if problems else "OK"
        self.extra_rows.append({"stat": "regeneration funnel", "pill_labels": [], "verdict": verdict,
                                "reasons": [f"order: {p}" for p in problems] or
                                           [f"{len(producers)} producers present in {helper.name}, dependency order respected"],
                                "fields": []})

    # ── isolation ──
    def isolation_paths(self):
        rels = set(self.manifest.get("isolation", {}).get("extra", []))
        for p in self.manifest["producers"].values():
            rels.update(p.get("outputs", []))
            rels.update(p.get("also_writes", []))
        return sorted(rels)

    # ── moved since ship ──
    def ship_window(self):
        """(refresh_started, refresh_finished, source) as POSIX seconds."""
        if self.shipped:
            rec = self.shipped["record"]
            s, f = parse_iso(rec.get("refresh_started_at")), parse_iso(rec.get("refresh_finished_at"))
            synced = parse_iso(rec.get("response_timestamp"))
            return (s or (synced - 300 if synced else None)), (f or synced), "ship record"
        pub = self.publish_block(self.live, "live") or {}
        s, f = parse_iso(pub.get("refresh_started_at")), parse_iso(pub.get("refresh_finished_at"))
        try:
            synced = parse_iso(get_path(self.body_of(self.live, "state", "live"), "state.synced_at"))
        except EndpointFailed:
            synced = None
        if s:
            return s, f or synced, "live publish block"
        return ((synced - 300) if synced else None), synced, "live synced_at (no publish block; 300 s margin)"

    def glob_mtimes(self, pattern):
        if pattern not in self._glob_cache:
            rows = []
            for p in self.root.glob(pattern):
                try:
                    if p.is_file():
                        rows.append((p.stat().st_mtime, p.relative_to(self.root).as_posix()))
                except OSError:
                    continue
            self._glob_cache[pattern] = rows
        return self._glob_cache[pattern]

    def row_moved(self, row):
        reasons = []
        if self.shipped:
            if "_tree_fp" not in self._derive_cache:
                self._derive_cache["_tree_fp"] = tree_fingerprint(self.root)
            if self._derive_cache["_tree_fp"] != self.shipped["record"].get("tree_fingerprint"):
                reasons.append("tree_fingerprint differs from the ship record")
        else:
            pub = self.publish_block(self.live, "live")
            if pub and pub.get("seat") and pub.get("seat") != self.hostname:
                reasons.append(f"published from seat {pub.get('seat')}, not this one")
        start, finish, _src = self.ship_window()
        inputs = row.get("inputs") or {}
        if start is None:
            if inputs:
                reasons.append("ship time unknown")
            return reasons
        newer = []
        derived = self.manifest["_writers"]  # stores the refresh itself rewrites are not sources
        patterns = list(inputs.get("sources", [])) + list(inputs.get("files", []))
        if inputs.get("validation_build_receipts"):
            patterns += validation_build_inputs(self.root)
        for pattern in patterns:
            for mt, rel in self.glob_mtimes(pattern):
                if mt > start and rel not in derived:
                    newer.append(rel)
        for rel in inputs.get("stores", []):
            try:
                if finish and (self.root / rel).stat().st_mtime > finish:
                    newer.append(rel)
            except OSError:
                continue
        if newer:
            newer = sorted(set(newer))
            reasons.append(f"{len(newer)} input(s) changed after the refresh began: " + ", ".join(newer[:3])
                           + (" …" if len(newer) > 3 else ""))
        if inputs.get("head"):
            shipped_rev = (self.shipped["record"].get("git_hash_full") or self.shipped["record"].get("git_hash")) \
                if self.shipped else self.live_revision()
            if shipped_rev and self.head and not same_revision(shipped_rev, self.head):
                reasons.append(f"HEAD moved since the ship ({short(shipped_rev, 9)} -> {self.head[:9]})")
        if inputs.get("sorry_db_statuses"):
            diff = self.status_drift()
            if diff:
                reasons.append(diff)
        return reasons

    def live_revision(self):
        try:
            v = get_path(self.body_of(self.live, "state", "live"), "state.git_hash")
        except EndpointFailed:
            return None
        return v if isinstance(v, str) else None

    def status_drift(self):
        if "_status_drift" in self._derive_cache:
            return self._derive_cache["_status_drift"]
        result = None
        try:
            real = json.loads((self.root / ".sorry-db").read_text())
            side, responses = self.reference_side()
            if self.shipped:
                ref = self.shipped["payload"].get("sorry_db") or {}
            else:
                ref = get_path(self.body_of(responses, "state", side), "state.sorry_db")
            proj = lambda db: {(s.get("name") or s.get("decl_name")): s.get("status")  # noqa: E731
                               for s in (db.get("sorrys") or []) if isinstance(s, dict)}
            a, b = proj(ref if isinstance(ref, dict) else {}), proj(real)
            changed = sorted(k for k in set(a) | set(b) if a.get(k) != b.get(k))
            if changed:
                result = f".sorry-db statuses changed since the ship ({len(changed)}: {', '.join(map(str, changed[:3]))})"
        except (OSError, ValueError, EndpointFailed):
            result = None
        self._derive_cache["_status_drift"] = result
        return result

    # ── derivations (fresh column, independent of the helper) ──
    def derive(self, name):
        if name in self._derive_cache:
            return self._derive_cache[name]
        fn = getattr(self, "derive_" + name, None)
        if fn is None:
            raise Instrument(f"manifest names unknown derivation '{name}'")
        value = fn()
        self._derive_cache[name] = value
        return value

    def derive_census_contract(self):
        """Census contract on the real tree (no Lean): lean_max_mtime equals the
        newest .lean mtime and generated is at or after the newest .olean.

        Both sides include the root module, exactly as axiom-closure-census.py
        keys them (lean_max_mtime / olean_max_mtime: PhysProof.lean and
        PhysProof/**/*.lean, PhysProof.olean and PhysProof/**/*.olean). Without
        the root, an edit that leaves PhysProof.lean the newest source (adding
        an import) made this contract report a current census as STALE."""
        try:
            census = json.loads((self.root / ".axiom-closure-census.json").read_text())
        except (OSError, ValueError) as exc:
            self.notes.append(f"census contract: census store unreadable ({exc})")
            return False
        lean = [m for m, _ in self.glob_mtimes("PhysProof.lean")]
        lean += [m for m, _ in self.glob_mtimes("PhysProof/**/*.lean")]
        olean = [m for m, _ in self.glob_mtimes(".lake/build/lib/lean/PhysProof.olean")]
        olean += [m for m, _ in self.glob_mtimes(".lake/build/lib/lean/PhysProof/**/*.olean")]
        newest_lean = max(lean) if lean else None
        newest_olean = max(olean) if olean else None
        gen = parse_iso(census.get("generated"))
        lmm = census.get("lean_max_mtime")
        ok_lean = isinstance(lmm, (int, float)) and newest_lean is not None and abs(lmm - newest_lean) < 1e-3
        ok_olean = gen is not None and (newest_olean is None or gen >= newest_olean)
        strict_ok = True
        strict_status = None
        strict_reasons = []
        if (isinstance(census, dict) and (
                census.get("query_scope") == "declaring-module-v2-all-constants"
                or "binding" in census or "binding_sha256" in census
                or (self.root / ".axiom-closure-pure.json").exists())):
            census_script = self.root / "scripts" / "axiom-closure-census.py"
            if not census_script.exists():
                census_script = HERE / "axiom-closure-census.py"
            if census_script.exists():
                try:
                    import importlib.util
                    spec = importlib.util.spec_from_file_location("_freshness_census_status", census_script)
                    mod = importlib.util.module_from_spec(spec)
                    spec.loader.exec_module(mod)
                    if hasattr(mod, "census_status"):
                        st = mod.census_status(census, root=self.root)
                        strict_ok = bool(st.get("current"))
                        strict_status = st.get("status")
                        strict_reasons = list(st.get("reasons") or [])
                except Exception as exc:
                    strict_ok = False
                    strict_status = "unverified"
                    strict_reasons = [str(exc)]
        self._derive_cache["_census_detail"] = {
            "lean_max_mtime": lmm, "newest_lean_mtime": newest_lean, "generated": census.get("generated"),
            "newest_olean_mtime": newest_olean, "lean_ok": ok_lean, "olean_ok": ok_olean,
            "strict_ok": strict_ok, "strict_status": strict_status, "strict_reasons": strict_reasons}
        return bool(ok_lean and ok_olean and strict_ok)

    def derive_build_status(self):
        path = self.root / "scripts" / "_build_status.py"
        if not path.exists():
            path = HERE / "_build_status.py"
        import importlib.util
        spec = importlib.util.spec_from_file_location("_freshness_build_status", path)
        mod = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(mod)
        return mod.build_status(str(self.root))

    def derive_session_number(self):
        try:
            return int((self.root / ".session-number").read_text().strip())
        except (OSError, ValueError) as exc:
            raise Instrument(f".session-number unreadable: {exc}")

    def derive_derived_bounds(self):
        base = self.fresh.dir if self.fresh else self.root
        rx = re.compile(r"^\s*theorem\s+(\w*_matches_derived\w*)\b")
        files = sorted(base.glob("PhysProof/Validation/**/*.lean"))
        if not files:
            raise Instrument(f"derived_bounds: no PhysProof/Validation/**/*.lean under {base}; a zero here "
                             "would be an empty glob, not a measurement")
        with_files, count = set(), 0
        for f in files:
            try:
                for line in f.read_text(errors="replace").splitlines():
                    if rx.match(line):
                        count += 1
                        with_files.add(f)
            except OSError:
                continue
        return {"count": count, "files_with": len(with_files), "files_total": len(files)}

    def derive_plg_summary(self):
        if not self.fresh:
            raise Instrument("plg_summary needs the fresh sandbox")
        refs = self.fresh.store(".references-db")
        narr = self.fresh.store(".narratives-db", required=False) or {}
        hb = self.fresh.store("heartbeats.json")

        def num(v):
            return isinstance(v, (int, float)) and not isinstance(v, bool)

        def truthy(v):  # JavaScript truthiness of the client's _hasRef test
            if v is None or v is False or v == "" or (num(v) and (v == 0 or v != v)):
                return False
            return True
        vals = []
        rfiles = (refs or {}).get("files") or {}
        for v in rfiles.values():
            p = v.get("plain") if isinstance(v, dict) else None
            if isinstance(p, dict) and num(p.get("confidence")):
                vals.append(p["confidence"])
        for k, v in ((narr or {}).get("files") or {}).items():
            r = rfiles.get(k)
            has_ref = truthy(r.get("plain")) if isinstance(r, dict) else False
            c = v.get("plain_confidence") if isinstance(v, dict) else None
            if not has_ref and num(c):
                vals.append(c)
        for e in ((hb or {}).get("entries") or []):
            p = e.get("plg") if isinstance(e, dict) else None
            if isinstance(p, dict) and num(p.get("confidence")):
                vals.append(p["confidence"])
        return {"mean": (sum(vals) / len(vals)) if vals else None, "n": len(vals)}

    # ── transforms ──
    def transform(self, name, value):
        if value is MISSING or name in (None, "identity"):
            return value
        if name == "verdict_map":
            if not isinstance(value, dict):
                return MISSING
            return sorted([k, (v or {}).get("verdict") if isinstance(v, dict) else None] for k, v in value.items())
        if name == "pass_list":
            if not isinstance(value, list):
                return MISSING
            return sorted([e.get("name"), e.get("pass")] for e in value if isinstance(e, dict) and e.get("name"))
        if name == "axiom_levels":
            if not isinstance(value, list):
                return MISSING
            levels = {}
            for a in value:
                lv = a.get("level") if isinstance(a, dict) and isinstance(a.get("level"), int) else -1
                levels[str(lv)] = levels.get(str(lv), 0) + 1
            return {"count": len(value), "by_level": dict(sorted(levels.items()))}
        if name == "svg_count":
            if not isinstance(value, list):
                return MISSING
            return sum(1 for e in value if isinstance(e, dict) and str(e.get("svg") or "").strip())
        if name == "leading_int":
            m = re.match(r"\s*(\d+)", value) if isinstance(value, str) else None
            return int(m.group(1)) if m else MISSING
        if name == "sha256":
            if not isinstance(value, str):
                return MISSING
            return hashlib.sha256(value.encode("utf-8")).hexdigest()
        if name == "decision_status":
            if not isinstance(value, list):
                return MISSING
            idx = {}
            for d in value:
                if not isinstance(d, dict) or not isinstance(d.get("decision_id"), str):
                    continue
                s = "conflict" if d.get("conflict") else (d.get("effective_status") or d.get("status") or "unknown")
                prior = idx.get(d["decision_id"])
                idx[d["decision_id"]] = "conflict" if (prior is not None and prior != s) else s
            return sorted([k, v] for k, v in idx.items())
        if name == "progress_text":
            if not isinstance(value, dict):
                return MISSING
            return self.render_progress(value)
        raise Instrument(f"manifest names unknown transform '{name}'")

    def render_progress(self, report):
        with tempfile.TemporaryDirectory(prefix="freshness-progress-") as tmp:
            p = Path(tmp) / "report.json"
            p.write_text(json.dumps(report))
            r = run_node("render_header.mjs", ["progress", "--report", p, "--client", self.client])
        out = json.loads(r.stdout)
        if out.get("missing"):
            raise Instrument("progress render: unresolved names " + ", ".join(out["missing"]))
        return out["text"]

    def render_roadmap(self, roadmap, continuity):
        with tempfile.TemporaryDirectory(prefix="freshness-roadmap-") as tmp:
            a, b = Path(tmp) / "roadmap.json", Path(tmp) / "continuity.json"
            a.write_text(json.dumps(roadmap))
            b.write_text(json.dumps(continuity))
            r = run_node("render_header.mjs", ["roadmap", "--roadmap", a, "--continuity", b, "--client", self.client])
        out = json.loads(r.stdout)
        if out.get("missing"):
            raise Instrument("roadmap render: unresolved names " + ", ".join(out["missing"]))
        return out

    # ── row evaluation ──
    def evaluate(self):
        rows = []
        for row in self.manifest["rows"]:
            try:
                rows.append(self.evaluate_row(row))
            except Instrument as exc:
                rows.append({"stat": row["stat"], "pill_labels": row.get("pill_labels", []),
                             "verdict": "INSTRUMENT", "reasons": [str(exc)], "fields": []})
        if self.shipped and self.poll and self.poll.get("endpoint_failure"):
            rows.insert(0, {"stat": "publish nonce", "pill_labels": [], "verdict": "INSTRUMENT",
                            "reasons": [f"could not poll for nonce {self.poll['wanted'][:12]}: "
                                        f"{self.poll['endpoint_failure']} (after {self.poll['window_s']} s)"],
                            "fields": []})
        elif self.shipped and self.poll and not self.poll.get("landed"):
            seen = self.poll["attempts"][-1]["nonces"] if self.poll.get("attempts") else {}
            rows.insert(0, {"stat": "publish nonce", "pill_labels": [], "verdict": "FIDELITY",
                            "reasons": [f"propagation timeout: shipped nonce {self.poll['wanted'][:12]} not visible on "
                                        f"/api/state and /api/intelligence after {self.poll['window_s']} s "
                                        f"(cap {self.poll['cap_s']} s); live shows "
                                        + ", ".join(f"{k}={(v or 'none')[:12]}" for k, v in seen.items())],
                            "fields": []})
        elif self.shipped and self.poll:
            rows.insert(0, {"stat": "publish nonce", "pill_labels": [], "verdict": "OK",
                            "reasons": [f"nonce {self.poll['wanted'][:12]} visible after {self.poll['window_s']} s "
                                        f"({len(self.poll['attempts'])} poll(s))"], "fields": []})
        return rows + self.extra_rows

    def evaluate_row(self, row):
        res = {"stat": row["stat"], "pill_labels": row.get("pill_labels", []), "verdict": "OK",
               "reasons": [], "fields": []}
        verdicts = []
        ref_side, ref_resp = self.reference_side()
        live_pub = self.publish_block(self.live, "live")
        ref_pub = self.publish_block(ref_resp, ref_side)
        moved = None
        building = lock_held(self.root / ".lake-build.lock")

        def add(verdict, reason, currency=False):
            # DESIGN §3.6: the fidelity tier (P7, after every push) blocks only
            # on FIDELITY and REGRESSED: it proves that what was shipped is what
            # is live. Whether what was shipped was CURRENT (a STALE verdict,
            # or a currency contract that could not conclude because the tree
            # moved) is the full tier's question; here it is reported as an
            # advisory, loudly, and never changes the exit code. A push of an
            # honestly disclosed stale census (§1.4 step 2) must still land.
            if self.tier == "fidelity" and (verdict == "STALE" or (currency and verdict == "INCONCLUSIVE")):
                res.setdefault("advisories", []).append(f"{verdict} in the full tier: {reason}")
                return
            verdicts.append(verdict)
            res["reasons"].append(f"{verdict}: {reason}" if verdict != "OK" else reason)

        values = {}
        for f in row.get("fields", []):
            name = f["name"]
            entry = {"name": name}
            transform = f.get("transform")
            rendered = isinstance(f["live"], str) and f["live"].startswith("render:")
            if rendered and self.coverage is None:
                # the value the shipped renderStats draws: only the coverage
                # check (full tier) renders the header, so it is skipped here
                entry["note"] = "rendered pill value: checked by the full tier"
                res["fields"].append(entry)
                continue
            try:
                if rendered:
                    live_v = self.transform(transform, self.coverage["live_values"].get(f["live"][len("render:"):], MISSING))
                else:
                    live_v = self.transform(transform, self.resolve(f["live"], self.live, "live"))
            except EndpointFailed as exc:
                add("INSTRUMENT", f"{name}: {exc}")
                res["fields"].append(entry)
                continue
            shipped_v = MISSING
            # fidelity:false fields are stamped by the Worker at write time; a
            # re-materialised copy carries the shim's own stamp, so it is neither
            # shown nor compared (their contracts read the ship record instead)
            compared = f.get("fidelity", True) and not rendered
            if self.shipped and compared:
                try:
                    shipped_v = self.transform(transform, self.resolve(f["live"], self.shipped["responses"], "shipped"))
                except EndpointFailed as exc:
                    add("INSTRUMENT", f"{name}: {exc}")
            fresh_v = MISSING
            if self.fresh is not None and f.get("fresh"):
                fresh_v = self.fresh.value(f)
                ft = f.get("fresh_transform", transform)
                fresh_v = self.transform(ft, fresh_v) if fresh_v is not MISSING else MISSING
            entry.update(live=jsonable(live_v), shipped=jsonable(shipped_v), fresh=jsonable(fresh_v))
            entry["_live"], entry["_shipped"], entry["_fresh"] = live_v, shipped_v, fresh_v
            res["fields"].append(entry)
            values[name] = entry
            sup, sup_note = self.superseded(f)
            if sup:
                entry["note"] = sup_note
            # the value held to the fresh derivation: what was shipped, unless
            # nothing comparable was shipped for this field (no ship record, a
            # Worker-stamped or rendered field) or a fast-path write superseded it
            ref_is_shipped = bool(self.shipped) and compared and not sup
            ref_v = shipped_v if ref_is_shipped else live_v
            # a missing key: only an s920 interface may be absent, and only on a pre-s920 publish
            for side, v, pub in (("live", live_v, live_pub), ("shipped", shipped_v, ref_pub if self.shipped else None)):
                if side == "shipped" and (not self.shipped or not compared):
                    continue
                if v is MISSING:
                    if f.get("since_publish") and not pub:
                        entry["note"] = f"{side}: n/a (published by a pusher that predates the s920 interface)"
                    else:
                        add("INSTRUMENT", f"{name}: {side} value missing at {f['live']}")
            cmp = f.get("compare")
            if (self.shipped and compared and not sup and live_v is not MISSING
                    and shipped_v is not MISSING and not equal(live_v, shipped_v, cmp)):
                add("FIDELITY", f"{name}: live {short(live_v)} ≠ shipped {short(shipped_v)}")
            if self.fresh is not None and f.get("fresh"):
                if fresh_v is MISSING:
                    add("INSTRUMENT", f"{name}: fresh value missing ({self.fresh.why(f)})")
                elif ref_v is not MISSING and not equal(ref_v, fresh_v, cmp):
                    if moved is None:
                        moved = self.row_moved(row)
                    seat = self.seat_mismatch(f)
                    label = "shipped" if ref_is_shipped else "live"
                    ahead = f.get("ahead") if (_num(ref_v) and _num(fresh_v) and ref_v > fresh_v) else None
                    if ahead:
                        # e.g. the latest-session pill names a session this
                        # tree's odometer has not reached: another seat's
                        # session_start, or a ghost id within the client's cap
                        add(ahead, f"{name}: {label} {short(ref_v)} is ahead of fresh {short(fresh_v)} "
                                   f"({f.get('ahead_reason') or 'a value this tree has not reached'})")
                    elif seat:
                        add("INCONCLUSIVE", f"{name}: {label} {short(ref_v)} ≠ fresh {short(fresh_v)}, but {seat}")
                    elif f.get("inconclusive_while_building") and building:
                        add("INCONCLUSIVE", f"{name}: {label} {short(ref_v)} ≠ fresh {short(fresh_v)} while a "
                                            "build holds .lake-build.lock")
                    elif moved:
                        add("INCONCLUSIVE", f"{name}: {label} {short(ref_v)} ≠ fresh {short(fresh_v)}, but the "
                                            "tree moved since the ship (" + "; ".join(moved) + ")")
                    else:
                        add("STALE", f"{name}: {label} {short(ref_v)} ≠ fresh {short(fresh_v)}")
        for c in row.get("contracts", []):
            self.contract(row, c, values, add)
        if not verdicts or all(v == "OK" for v in verdicts):
            res["verdict"] = "OK"
        else:
            res["verdict"] = max(verdicts, key=lambda v: SEVERITY[v])
        if moved:
            res["moved"] = moved
        for e in res["fields"]:
            for k in ("_live", "_shipped", "_fresh"):
                e.pop(k, None)
        return res

    def seat_mismatch(self, f):
        sd = f.get("seat_dependent")
        if not sd:
            return None
        try:
            ref_side, ref_resp = self.reference_side()
            theirs = self.resolve(sd["live"], ref_resp, ref_side)
        except EndpointFailed:
            theirs = MISSING
        ours = (getattr(zlib, "ZLIB_RUNTIME_VERSION", None) or zlib.ZLIB_VERSION) if sd.get("local") == "zlib_runtime" else None
        if theirs is MISSING or theirs is None:
            return f"the published value names no {sd['live'].split('.')[-1]} (seat-dependent)"
        if theirs != ours:
            return f"seat-dependent: published with {theirs}, this seat has {ours}"
        return None

    # ── contracts ──
    def contract(self, row, c, values, add_verdict):
        name = c["name"]
        ref_side, ref_resp = self.reference_side()
        # A currency contract asks "was the published value current?" (a
        # STALE question); a fidelity contract asks "is the live site what was
        # shipped?". The fidelity tier reports the first kind as advisories.
        kind = c.get("kind") or ("currency" if name in CURRENCY_CONTRACTS else "fidelity")
        if kind not in ("currency", "fidelity"):
            raise Instrument(f"manifest contract {name}: unknown kind {kind!r}")

        def add(verdict, reason):
            add_verdict(verdict, reason, currency=(kind == "currency"))
        if name == "true":
            e = values.get(c["field"])
            if not e:
                return
            v = e["_shipped"] if self.shipped else e["_live"]
            if v is MISSING:
                return
            if v is not True:
                detail = self._derive_cache.get("_census_detail")
                add(c.get("verdict", "STALE"), f"{c.get('reason', c['field'])}: published {c['field']}={v}"
                    + (f" (contract: {detail})" if detail and self.fresh is not None else ""))
            return
        fn = getattr(self, "contract_" + name, None)
        if fn is None:
            raise Instrument(f"manifest names unknown contract '{name}'")
        fn(row, c, values, add, ref_side, ref_resp)

    def contract_rigor_inputs_current(self, row, c, values, add, ref_side, ref_resp):
        try:
            inputs = get_path(self.body_of(ref_resp, "intelligence", ref_side), "rigor_suite.inputs")
        except EndpointFailed:
            return
        if not isinstance(inputs, dict) or not inputs:
            add("STALE", "input: the published rigor suite carries no input ages (rigor_suite.inputs)")
            return
        stale = inputs.get("stale_detectors")
        if isinstance(stale, list) and stale:
            add("STALE", f"input: {len(stale)} detector report(s) flagged stale by the aggregate: {', '.join(map(str, stale[:4]))}")
        oldest = parse_iso(inputs.get("oldest_generated"))
        # PhysProof/** only, the key rigor-summary.py and its detectors use: each
        # detector walks the PhysProof/ directory as text and never reads the
        # root module. 77aee43fd had added PhysProof.lean here by analogy with
        # the census (which queries `import PhysProof`); then a root-only commit
        # made the contract call reports stale that the producer, correctly,
        # had no reason to re-run (review of 2026-10-11).
        lean = [m for m, _ in self.glob_mtimes("PhysProof/**/*.lean")]
        newest = max(lean) if lean else None
        if oldest is None:
            add("STALE", "input: rigor_suite.inputs.oldest_generated missing")
        elif newest is not None and oldest < newest:
            moved = self.row_moved(row)
            msg = (f"input: oldest detector report {inputs.get('oldest_generated')} predates the newest .lean "
                   f"({_dt.datetime.fromtimestamp(newest, _dt.timezone.utc).isoformat()})")
            if moved:
                add("INCONCLUSIVE", msg + ", but the tree moved since the ship (" + "; ".join(moved) + ")")
            else:
                add("STALE", msg)

    def contract_revision(self, row, c, values, add, ref_side, ref_resp):
        live_hash = values.get("git_hash", {}).get("_live", MISSING)
        tail = values.get("history_tail", {}).get("_live", MISSING)
        if live_hash is MISSING or not live_hash:
            add("INSTRUMENT", "live state.git_hash missing")
            return
        if tail is not MISSING and not same_revision(tail, live_hash):
            add("FIDELITY", f"/api/history tail {short(tail)} ≠ state.git_hash {short(live_hash)}")
        if self.shipped:
            target = self.shipped["record"].get("git_hash_full") or self.shipped["record"].get("git_hash")
            label = "shipped"
        else:
            target, label = self.head, "HEAD"
        if not target:
            add("INCONCLUSIVE", f"no {label} revision to compare with")
            return
        if same_revision(live_hash, target):
            res = f"live {live_hash} is the {label} revision"
            add("OK", res)
            if not self.shipped and self.head and not same_revision(live_hash, self.head):
                add("OK", f"HEAD {self.head[:9]}")
            return
        if self.head is None:
            add("INCONCLUSIVE", f"live {live_hash} ≠ {label} {short(target)} and this root is not a git checkout")
            return
        live_full = git(self.root, "rev-parse", "--verify", "-q", f"{live_hash}^{{commit}}")
        if not live_full:
            add("REGRESSED", f"live revision {live_hash} is unknown in this checkout ({label} {short(target)})")
            return
        if git_rc(self.root, "merge-base", "--is-ancestor", live_full, target) == 0:
            if self.shipped:
                add("REGRESSED", f"live revision {live_hash} is an ancestor of the shipped {short(target)}: the "
                                 "site was rolled back after this publish")
            else:
                add("OK", f"live {live_hash} is an ancestor of HEAD {short(target)} (the tree moved since)")
            return
        if git_rc(self.root, "merge-base", "--is-ancestor", target, live_full) == 0:
            if self.shipped:
                add("FIDELITY", f"live revision {live_hash} descends from the shipped {short(target)}: a later "
                                "publish replaced this one")
            else:
                add("REGRESSED", f"live revision {live_hash} is ahead of HEAD {short(target)}: this checkout is behind")
            return
        add("REGRESSED", f"live revision {live_hash} has diverged from {label} {short(target)}")

    def contract_sync_stamp(self, row, c, values, add, ref_side, ref_resp):
        synced = values.get("synced_at", {}).get("_live", MISSING)
        last = values.get("last_sync", {}).get("_live", MISSING)
        if synced is MISSING:
            add("INSTRUMENT", "live state.synced_at missing")
            return
        if last is not MISSING and last != synced:
            add("FIDELITY", f"lastSync {short(last)} ≠ state.synced_at {short(synced)} (two syncs interleaved)")
        if self.shipped:
            resp = self.shipped["record"].get("response_timestamp")
            a, b = parse_iso(synced), parse_iso(resp)
            if a is None or b is None:
                add("INSTRUMENT", f"unparseable sync stamps (live {synced!r}, shipped {resp!r})")
            elif a < b:
                add("FIDELITY", f"live state.synced_at {synced} is older than this publish's {resp}")
            else:
                add("OK", f"synced_at {synced} ≥ response {resp}")

    def contract_emission_current(self, row, c, values, add, ref_side, ref_resp):
        source_label = c.get("source_label", "compliance.max_session")
        e = values.get("max_session")
        if not e:
            return
        v = e["_shipped"] if self.shipped else e["_live"]
        # the session the same publish named (not today's odometer, which may have moved since)
        try:
            session = get_path(self.body_of(ref_resp, "state", ref_side), "state.sorry_db.session")
        except EndpointFailed:
            session = MISSING
        if not isinstance(session, int) or isinstance(session, bool):
            add("INSTRUMENT", "emission contract: the published state names no sorry_db.session")
            return
        if v is MISSING:
            return  # already reported as a missing value of the row
        if not isinstance(v, int) or isinstance(v, bool):
            # present but null (or not a number): the trend names no analysed
            # session at all, so it cannot satisfy max_session >= session - 1
            add(c.get("verdict", "STALE"), f"{c.get('reason', 'contract')}: {source_label} is {v!r}, "
                                           f"not a session number (published session {session})")
        elif v < session - 1:
            add(c.get("verdict", "STALE"), f"{c.get('reason', 'contract')}: {source_label} {v} < "
                                           f"published session {session} − 1")

    def contract_progress_revision(self, row, c, values, add, ref_side, ref_resp):
        e = values.get("source_revision")
        if not e or e["_live"] is MISSING:
            return
        rev = e["_shipped"] if self.shipped else e["_live"]
        if self.shipped:
            # git_hash is the P6 interface; git_hash_full is an extra the
            # current pusher adds (same fallback as contract_revision)
            rec = self.shipped["record"]
            target = rec.get("git_hash_full") or rec.get("git_hash")
        else:
            target = self.head
        if rev is MISSING:
            return
        if not target:
            add("INCONCLUSIVE", "progress source_revision cannot be checked: no "
                                + ("shipped git_hash in the ship record" if self.shipped else "HEAD in this root"))
            return
        if not same_revision(rev, target):
            if self.shipped:
                add("STALE", f"progress source_revision {short(rev, 12)} ≠ shipped {short(target, 12)}")
            else:
                add("INCONCLUSIVE", f"progress source_revision {short(rev, 12)} ≠ HEAD {short(target, 12)} (no ship record)")

    def contract_roadmap_summary_static(self, row, c, values, add, ref_side, ref_resp):
        if not self.coverage:
            return
        texts = set()
        if "Roadmap" not in self.coverage["labels"]:
            add("INSTRUMENT", "the roadmap Live status link did not render")
            return
        # renderRoadmapSummary() takes no data; the same text under two renders proves it static
        live_text = self.render_roadmap({"schema_version": 1, "markdown": "# x\n"}, None)["summary"]
        empty_text = self.render_roadmap(None, None)["summary"]
        texts.update([live_text, empty_text])
        if len(texts) != 1:
            add("STALE", f"the roadmap Live status link is not static: {sorted(texts)}")
        else:
            add("OK", f"roadmap link static: {live_text!r}")


def _num(v) -> bool:
    return isinstance(v, (int, float)) and not isinstance(v, bool)


def equal(a, b, cmp=None) -> bool:
    if a is MISSING or b is MISSING:
        return a is b
    if cmp and isinstance(a, (int, float)) and isinstance(b, (int, float)) and not isinstance(a, bool) and not isinstance(b, bool):
        if "abs" in cmp:
            return abs(a - b) <= float(cmp["abs"]) + 1e-12
        if "round" in cmp:
            n = int(cmp["round"])
            return round(a, n) == round(b, n)
    if isinstance(a, bool) or isinstance(b, bool):
        return a is b
    return a == b


# ───────────────────────── fresh pipeline ─────────────────────────

class Fresh:
    def __init__(self, ck: Checker):
        self.ck = ck
        self.m = ck.manifest
        self.box = None
        self.dir = None
        self.stdout = {}
        self.failed = {}       # producer -> reason
        self.timings = {}
        self.info = {}
        self._json = {}

    def run(self):
        ck = self.ck
        self.box = sbx.Sandbox(ck.root, self.m.get("sandbox", {}), parent=ck.args.sandbox_parent,
                               confine=ck.args.confine, keep=ck.args.keep_sandbox)
        self.info = self.box.build()
        self.dir = self.box.dir
        self.execute()

    def close(self):
        """Remove the sandbox (after every row has read its fresh values)."""
        if self.box is None:
            return
        self.info["kept"] = bool(self.ck.args.keep_sandbox)
        self.box.cleanup()
        if not self.ck.args.keep_sandbox:
            self.info["dir"] = None

    def write_set(self):
        """Paths the fresh producers wrote in the sandbox (mtime at or after
        the run started), excluding the sandbox's own git and the read-only
        links. A producer that hard-codes the real root would write the same
        relative paths there; the caller checks those counterparts."""
        out = []
        skip = {self.box.dir / ".git"} | {self.box.dir / rel for rel in self.box.links}
        for dirpath, dirnames, filenames in os.walk(self.box.dir):
            dirnames[:] = [d for d in dirnames if Path(dirpath) / d not in skip]
            for name in filenames:
                p = Path(dirpath) / name
                try:
                    if not p.is_symlink() and p.stat().st_mtime_ns >= self.started_ns:
                        out.append(p.relative_to(self.box.dir).as_posix())
                except OSError:
                    continue
        return sorted(out)

    def execute(self):
        self.started_ns = time.time_ns() - 2_000_000  # 2 ms slop for coarse timestamps
        producers = self.m["producers"]
        done, pending = set(), [p for p in self.m["_order"]]
        jobs = int(self.ck.args.jobs)
        timeout = float(self.ck.args.producer_timeout)
        while pending:
            ready = [p for p in pending if all(d in done for d in producers[p].get("depends_on", []))]
            if not ready:
                raise Instrument("fresh: unschedulable producers " + ", ".join(pending))
            batch = [p for p in ready if producers[p].get("parallel")] or [ready[0]]
            if not producers[batch[0]].get("parallel"):
                batch = [ready[0]]
            blocked = [p for p in batch if any(d in self.failed for d in producers[p].get("depends_on", []))]
            for p in blocked:
                self.failed[p] = "an input producer failed: " + ", ".join(
                    d for d in producers[p].get("depends_on", []) if d in self.failed)
            runnable = [p for p in batch if p not in blocked]
            with concurrent.futures.ThreadPoolExecutor(max_workers=max(1, min(jobs, len(runnable) or 1))) as ex:
                for pid, err in zip(runnable, ex.map(lambda p: self.run_one(p, timeout), runnable)):
                    if err:
                        self.failed[pid] = err
            for p in batch:
                done.add(p)
                pending.remove(p)
        for pid, why in self.failed.items():
            self.ck.failures.append(f"fresh producer {pid}: {why}")

    def run_one(self, pid, timeout):
        p = self.m["producers"][pid]
        if p.get("contract"):
            self.timings[pid] = 0.0
            return None
        outs = list(p.get("outputs", []))
        before = {}
        for rel in outs:
            try:
                before[rel] = self.box.path(rel).stat().st_mtime_ns
            except OSError:
                before[rel] = None
        t0 = time.monotonic()
        try:
            proc = self.box.popen(list(p["cmd"]))
            out, err = proc.communicate(timeout=timeout)
        except subprocess.TimeoutExpired:
            proc.kill()
            proc.communicate()
            return f"timed out after {timeout:.0f} s"
        except OSError as exc:
            return f"could not start: {exc}"
        self.timings[pid] = round(time.monotonic() - t0, 2)
        ok_rc = p.get("ok_rc", [0])
        if proc.returncode not in ok_rc:
            return f"exit {proc.returncode} (allowed {ok_rc}): {(err or out).strip()[-300:]}"
        for rel in outs:
            try:
                now = self.box.path(rel).stat().st_mtime_ns
            except OSError:
                return f"exit {proc.returncode} but {rel} does not exist"
            if before[rel] is not None and now == before[rel]:
                return f"exit {proc.returncode} but did not rewrite {rel}: a fresh value read from it would be the copied input, not a derivation"
        if p.get("stdout_json"):
            try:
                self.stdout[pid] = json.loads(out)
            except ValueError:
                return "stdout is not JSON"
        return None

    def store(self, rel, required=True):
        if rel not in self._json:
            try:
                self._json[rel] = json.loads(self.box.path(rel).read_text())
            except (OSError, ValueError) as exc:
                if not required:
                    self._json[rel] = None
                else:
                    raise Instrument(f"fresh store {rel} unreadable: {exc}")
        return self._json[rel]

    def text(self, rel):
        try:
            return self.box.path(rel).read_text()
        except OSError as exc:
            raise Instrument(f"fresh file {rel} unreadable: {exc}")

    def producer_of(self, f):
        fr = f["fresh"]
        if "store" in fr:
            return self.m["_writers"].get(fr["store"], [])
        if "stdout" in fr:
            return [fr["stdout"]]
        if "file" in fr:
            return self.m["_writers"].get(fr["file"], [])
        return []

    def why(self, f):
        bad = [p for p in self.producer_of(f) if p in self.failed]
        return ("producer failed: " + ", ".join(f"{p} ({self.failed[p]})" for p in bad)) if bad else "path absent"

    def value(self, f):
        fr = f["fresh"]
        if any(p in self.failed for p in self.producer_of(f)):
            return MISSING
        try:
            if "store" in fr:
                return get_path(self.store(fr["store"]), fr.get("path", ""))
            if "file" in fr:
                return self.text(fr["file"])
            if "stdout" in fr:
                return get_path(self.stdout.get(fr["stdout"], {}), fr.get("path", ""))
            if "derive" in fr:
                v = self.ck.derive(fr["derive"])
                return get_path(v, fr["path"]) if fr.get("path") else v
        except Instrument as exc:
            self.ck.failures.append(str(exc))
            return MISSING
        raise Instrument(f"fresh spec not understood: {fr}")


# ───────────────────────── helper probe ─────────────────────────

PROBE = r'''set -e
N=0
probe() {
    printf '%s\t%s\n' "$1" "${*:2}" >> "$CALLS"
    N=$((N + 1))
    # Stand in for the step's writes in the scratch tree, so a helper guard of
    # the form "did the producer rewrite its store" sees a new store.
    while IFS=$'\t' read -r _s _o; do
        if [ "$_s" = "${1##*/}" ]; then
            mkdir -p "$(dirname "$_o")"
            printf '{"generated": "probe-%s"}' "$N" > "$_o"
        fi
    done < "$OUTMAP"
    return 0
}
python3() { probe "$@"; }
bash() { probe "$@"; }
# Anything else a future helper line could run is recorded under its own name
# instead of executed, and a producer wrapped in one of these shows up as a
# missing call rather than silently.
for _c in python sh node git lake make curl wget timeout nice ionice env flock uv npm npx; do
    eval "$_c() { probe $_c \"\$@\"; }"
done
source "$HELPER" "$OUTPUT"
'''


def probe_helper(helper: Path, outputs_by_step: dict | None = None):
    """The helper's call sequence, read by shadowing python3, bash and other
    commands while sourcing a COPY of it in a scratch tree (the technique of
    tests/push-dashboard-prerequisites.py). Nothing the helper names is
    executed, and since the helper cds to its own parent's parent, the copy
    never reads or writes the real tree's stores. The scratch tree mirrors
    whether heartbeats.md exists beside the original (the helper's step 24 is
    conditional on it) and holds a prior stub of every declared output."""
    with tempfile.TemporaryDirectory(prefix="freshness-probe-") as tmp:
        tree = Path(tmp) / "tree"
        (tree / "scripts").mkdir(parents=True)
        copy = tree / "scripts" / helper.name
        shutil.copy2(helper, copy)
        if (helper.resolve().parent.parent / "heartbeats.md").exists():
            (tree / "heartbeats.md").write_text("probe\n")
        outmap = Path(tmp) / "outputs.tsv"
        lines = []
        for step, outs in sorted((outputs_by_step or {}).items()):
            for rel in outs:
                lines.append(f"{step}\t{rel}")
                (tree / rel).parent.mkdir(parents=True, exist_ok=True)
                (tree / rel).write_text('{"generated": "probe-before"}')
        outmap.write_text("\n".join(lines) + ("\n" if lines else ""))
        calls = Path(tmp) / "calls"
        calls.write_text("")
        env = dict(os.environ, CALLS=str(calls), HELPER=str(copy), OUTPUT=str(Path(tmp) / "universe.json"),
                   OUTMAP=str(outmap))
        # the bash on PATH, as push-dashboard.sh runs the helper with it (on a
        # macOS seat /bin/bash is 3.2 and may not parse what the helper uses)
        r = subprocess.run([shutil.which("bash") or "/bin/bash", "-c", PROBE], env=env, capture_output=True,
                           text=True, timeout=60, cwd=str(tree))
        if r.returncode != 0:
            raise Instrument(f"order: probing {helper} failed (exit {r.returncode}): {r.stderr.strip()[-300:]}")
        rows = [line.split("\t", 1) for line in calls.read_text().splitlines() if line]
    return [(Path(r[0]).name, (r[1] if len(r) > 1 else "").split()) for r in rows]


# ───────────────────────── output ─────────────────────────

def field_summary(fields, col):
    parts = []
    for f in fields:
        v = f.get(col)
        if v is None and col != "live":
            continue
        parts.append(f"{f['name']}={short(v if v is not None else MISSING, 14)}" if len(fields) > 1 else short(v if v is not None else MISSING, 22))
    s = " ".join(parts)
    return s if len(s) <= 34 else s[:33] + "…"


def render_table(report) -> str:
    lines = []
    w = (24, 34, 34, 34, 13)
    head = ("stat", "live", "shipped", "fresh", "verdict")
    lines.append("  ".join(h.ljust(n) for h, n in zip(head, w)))
    for r in report["rows"]:
        fields = r.get("fields", [])
        cells = (r["stat"][:w[0]], field_summary(fields, "live"),
                 field_summary(fields, "shipped") if report["shipped_available"] else "unavailable",
                 field_summary(fields, "fresh") if report["tier"] == "full" else "—",
                 r["verdict"])
        lines.append("  ".join(str(c).ljust(n) for c, n in zip(cells, w)))
        if r["verdict"] != "OK":
            for reason in r.get("reasons", []):
                if not reason.startswith("OK"):
                    lines.append("      " + reason)
        for adv in r.get("advisories", []):
            lines.append("      advisory (does not change this tier's exit code): " + adv)
    for f in report["instrument_failures"]:
        lines.append("INSTRUMENT: " + f)
    for n in report.get("notes") or []:
        lines.append("note: " + n)
    c = report["counts"]
    n_adv = sum(len(r.get("advisories", [])) for r in report["rows"])
    lines.append(f"exit {report['exit_code']} — {c.get('STALE', 0)} STALE, {c.get('FIDELITY', 0)} FIDELITY, "
                 f"{c.get('REGRESSED', 0)} REGRESSED, {c.get('INCONCLUSIVE', 0)} INCONCLUSIVE, "
                 f"{c.get('INSTRUMENT', 0) + len(report['instrument_failures'])} instrument failure(s)"
                 + (f", {n_adv} advisory" if n_adv else "")
                 + (f" (fidelity window {report['poll']['window_s']} s)" if report.get("poll") else ""))
    return "\n".join(lines)


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0],
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--tier", choices=("fidelity", "full"), default="fidelity")
    ap.add_argument("--url", default=None, help="dashboard base URL (default: PHYSPROOF_DASH_URL or .env, else https://physproof.thisness.us)")
    ap.add_argument("--root", default=str(REPO))
    ap.add_argument("--json", default=None, help="report path (default ROOT/.dashboard-freshness.json)")
    tst = ap.add_argument_group("test and debugging")
    tst.add_argument("--manifest", default=None)
    tst.add_argument("--helper", default=None, help="helper to probe for the order check (default: manifest 'helper' under ROOT)")
    tst.add_argument("--routes", default=None, help="Worker routes.js to materialize the shipped payload")
    tst.add_argument("--client", default=None, help="client html dir (client-app.js, progress.js, roadmap.js)")
    tst.add_argument("--last-sync", default=None)
    tst.add_argument("--payload", default=None)
    tst.add_argument("--poll-schedule", default=None, help="comma-separated waits before each poll (default 0,2,5,10,20,40)")
    tst.add_argument("--poll-cap", default=None, type=float, help="propagation window cap in seconds (default 90)")
    tst.add_argument("--checks", default=None, help="subset of fidelity,fresh,coverage,order,isolation")
    tst.add_argument("--coverage-variants", default="all", choices=("live", "all"))
    tst.add_argument("--sandbox-parent", default=None, help="where the fresh sandbox is made (default ~/.cache/physproof-freshness)")
    tst.add_argument("--keep-sandbox", action="store_true")
    tst.add_argument("--confine", default="auto", choices=("auto", "bwrap", "none"))
    tst.add_argument("--jobs", default=os.cpu_count() or 4)
    tst.add_argument("--producer-timeout", default=900)
    tst.add_argument("--lock-wait", default=900, type=float, help="full tier: wait for .dashboard-publish.lock (s)")
    tst.add_argument("--quiet", action="store_true", help="print only the summary line")
    args = ap.parse_args(argv)
    root = Path(args.root).resolve()
    if not args.url:
        args.url = os.environ.get("PHYSPROOF_DASH_URL") or env_file_url(root) or "https://physproof.thisness.us"
    json_path = Path(args.json) if args.json else root / ".dashboard-freshness.json"
    t0 = time.monotonic()
    report = {"schema_version": 1, "generated": utcnow(), "tier": args.tier, "url": args.url, "root": str(root),
              "rows": [], "instrument_failures": [], "notes": [], "shipped_available": False}
    ck = None
    lock_fd = None
    try:
        ck = Checker(args)
        report["checks"] = sorted(ck.checks)
        report["head"] = ck.head
        if "fresh" in ck.checks or "isolation" in ck.checks:
            lock_fd = take_publish_lock(root, args.lock_wait)
        if "fidelity" in ck.checks or "coverage" in ck.checks or "fresh" in ck.checks:
            ck.load_shipped()
            if ck.shipped is None and args.tier == "fidelity":
                raise Instrument(ck.shipped_unavailable + "; the fidelity tier has nothing to compare live with")
            ck.collect_live()
        before = None
        if "isolation" in ck.checks and "fresh" in ck.checks:
            before = sbx.hash_set(root, ck.isolation_paths())
        if "fresh" in ck.checks:
            try:
                ck.run_fresh()
            except sbx.SandboxError as exc:
                raise Instrument(f"sandbox: {exc}")
        if before is not None:
            after = sbx.hash_set(root, ck.isolation_paths())
            changed = sorted(k for k in before if before[k] != after.get(k))
            written, mirrored = [], []
            if ck.fresh is not None and ck.fresh.box is not None and getattr(ck.fresh, "started_ns", None):
                written = ck.fresh.write_set()
                for rel in written:
                    if rel.endswith(".lock"):
                        continue  # lock files carry no data, and concurrent real-tree runs touch them
                    try:
                        if (root / rel).stat().st_mtime_ns >= ck.fresh.started_ns and rel not in changed:
                            mirrored.append(rel)
                    except OSError:
                        continue
            declared = set(ck.isolation_paths())
            ck.isolation = {"paths": len(before), "changed": changed, "sandbox_writes": len(written),
                            "undeclared_sandbox_writes": [w for w in written if w not in declared][:50],
                            "real_counterparts_modified": mirrored}
            changed = changed + mirrored
            if changed:
                ck.failures.append("isolation breach: real-tree file(s) changed during the run: " + ", ".join(changed[:6])
                                   + (" …" if len(changed) > 6 else "")
                                   + " (a fresh producer wrote outside its sandbox, or another process rewrote "
                                     "a store mid-check; either way this run proves nothing)")
        if "coverage" in ck.checks:
            ck.run_coverage()
        if "order" in ck.checks:
            ck.run_order()
        if "fidelity" in ck.checks or "fresh" in ck.checks:
            report["rows"] = ck.evaluate()
        else:
            report["rows"] = ck.extra_rows
    except Instrument as exc:
        report["instrument_failures"].append(str(exc))
    except Exception as exc:  # noqa: BLE001 — a crash is an instrument failure, never a pass
        report["instrument_failures"].append(f"checker crashed: {type(exc).__name__}: {exc}")
    finally:
        if ck is not None and ck.fresh is not None:
            ck.fresh.close()
        if lock_fd is not None:
            os.close(lock_fd)
    if ck is not None:
        report["instrument_failures"] = list(dict.fromkeys(ck.failures + report["instrument_failures"]))
        report["notes"] = ck.notes
        report["shipped_available"] = ck.shipped is not None
        report["shipped_unavailable_reason"] = ck.shipped_unavailable
        report["poll"] = ck.poll or None
        report["coverage"] = ck.coverage
        report["order"] = ck.order
        report["isolation"] = ck.isolation
        if ck.shipped:
            report["shipped_record"] = ck.shipped["record"]
            report["shipped_materializer"] = ck.shipped.get("materializer")
        if ck.fresh is not None:
            report["fresh"] = {"sandbox": ck.fresh.info, "timings_s": ck.fresh.timings, "failed": ck.fresh.failed}
    counts = {}
    for r in report["rows"]:
        counts[r["verdict"]] = counts.get(r["verdict"], 0) + 1
    report["counts"] = counts
    report["advisories"] = [{"stat": r["stat"], "advisory": a} for r in report["rows"] for a in r.get("advisories", [])]
    if any(counts.get(v) for v in FINDINGS):
        code = EXIT_FINDING
    elif report["instrument_failures"] or counts.get("INSTRUMENT"):
        code = EXIT_INSTRUMENT
    elif counts.get("INCONCLUSIVE"):
        code = EXIT_INCONCLUSIVE
    elif not report["rows"] and not report["instrument_failures"]:
        code = EXIT_INSTRUMENT
        report["instrument_failures"].append("no rows were evaluated")
    else:
        code = EXIT_OK
    report["exit_code"] = code
    report["elapsed_s"] = round(time.monotonic() - t0, 2)
    table = render_table(report)
    report["table"] = table
    try:
        json_path.parent.mkdir(parents=True, exist_ok=True)
        tmp = json_path.with_name(json_path.name + f".{os.getpid()}.tmp")
        tmp.write_text(json.dumps(report, indent=1, ensure_ascii=False, default=str) + "\n")
        os.replace(tmp, json_path)
    except OSError as exc:
        print(f"check-dashboard-freshness: could not write {json_path}: {exc}", file=sys.stderr)
    if args.quiet:
        print(table.splitlines()[-1])
    else:
        print(f"Dashboard freshness ({args.tier} tier" + (f", checks {args.checks}" if args.checks else "") + f") against {args.url}"
              + ("" if report["shipped_available"] else f" — shipped unavailable: {report.get('shipped_unavailable_reason') or 'see failures'}"))
        print(table)
    return code


def env_file_url(root: Path):
    try:
        for line in (root / ".env").read_text().splitlines():
            m = re.match(r"\s*(?:export\s+)?PHYSPROOF_DASH_URL\s*=\s*['\"]?([^'\"\s]+)", line)
            if m:
                return m.group(1)
    except OSError:
        return None
    return None


def take_publish_lock(root: Path, wait: float):
    """Serialise the full tier with publishes on this checkout (P1's lock), so
    the isolation hashes are not confused by a concurrent helper run."""
    path = root / ".dashboard-publish.lock"
    try:
        fd = os.open(path, os.O_RDWR | os.O_CREAT, 0o644)
    except OSError as exc:
        raise Instrument(f"cannot open {path}: {exc}")
    deadline = time.monotonic() + wait
    while True:
        try:
            fcntl.flock(fd, fcntl.LOCK_EX | fcntl.LOCK_NB)
            return fd
        except OSError:
            if time.monotonic() >= deadline:
                os.close(fd)
                raise Instrument(f".dashboard-publish.lock held for {wait:.0f} s; a publish is running")
            time.sleep(1.0)


if __name__ == "__main__":
    sys.exit(main())
