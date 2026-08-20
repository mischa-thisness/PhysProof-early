#!/usr/bin/env python3
"""build-proof-atlas.py — the Proof Atlas data pipeline (session 851).

Reads what the build already computed — every `.lake/build/lib/lean/PhysProof/**/*.ilean`
(declaration ranges + reference usages whose 5th element names the enclosing
declaration = a ready-made declaration -> declaration edge list) — joins it to
the project's honesty databases (`.decl-index.json`, `.signature-registry`,
`.axiom-closure-census.json` + `.axiom-closure-pure.json`, `.sorry-db`,
`.narratives-db` + in-source `/- PLAIN -/`, `.axiom-stratification.json`,
`.kernel-trust-report.json`, git log) and writes the `/atlas` payload:

    .proof-atlas/atlas-<hash>.bin (+ .gz)     PATL v1 typed-array container
    .proof-atlas/manifest.json                 schema proof-atlas-v1
    .proof-atlas/detail-<hash>-d<k>.json       one shard per continent
    .proof-atlas/report.json                   the self-report (join rates, histograms, ...)
    .proof-atlas/kv-manifest.txt               key<TAB>file lines for deploy (manifest LAST)
    .proof-atlas/inputs.sha                    cache key

The binary contract is `scripts/atlas_format.py` (mirror of
`dashboard/src/atlas/data/format.js`); this script only *uses* it.

Stages (each appends to report.json): 1 freshness/cache · 2 ilean parse ·
3 join to decl-index · 4 edges + SCC + depth · 5 bedrock · 6 semantics
(STATUS/TRUST/FLAG) · 7 text · 8 time · 9 layout · 10 write.

CLI:
    python3 scripts/build-proof-atlas.py [--out DIR] [--summary] [--force]
        [--allow-stale] [--modules-prefix P[,P2..]] [--stars K] [--self-test]
        [--no-numpy] [--spot-check name[,name..]]

    --self-test builds the 2-module-family subset (PhysProof.Analysis.HilbertSchmidt +
    PhysProof.Foundations.ItFromBit.*) into <out>/self-test twice, asserts the structural
    invariants (CSR, contiguity, ring/sector containment, enums, unique names, byte-stable hash)
    and exits non-zero on any failure. `--summary` also prints the default spot checks.

Exit codes: 0 ok / cache hit · 1 hard failure (taxonomy, budget, invariant) ·
3 stale or missing ileans (unless --allow-stale).

Optional numpy accelerates the per-cell relaxation; a pure-Python path exists
and the script prints which one ran.
"""
from __future__ import annotations

__version__ = "1.0.0"

import argparse
import bisect
import collections
import gzip
import hashlib
import importlib.util
import json
import math
import os
import re
import subprocess
import sys
import time
import zlib
from datetime import datetime, timezone

ROOT = os.environ.get("PHYSPROOF_ROOT") or os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SCRIPTS_DIR = os.path.join(ROOT, "scripts")
LEAN_DIR = os.path.join(ROOT, "PhysProof")
ILEAN_ROOT = os.path.join(ROOT, ".lake", "build", "lib", "lean")
sys.path.insert(0, SCRIPTS_DIR)

import atlas_format as AF  # noqa: E402  (scripts/atlas_format.py — the contract mirror)

try:
    import numpy as np  # optional
except Exception:  # pragma: no cover - numpy absent
    np = None

STATUS, KIND, TRUST, FLAG, WORLD = AF.STATUS, AF.KIND, AF.TRUST, AF.FLAG, AF.WORLD
NONE_U8, NONE_U16 = AF.NONE_U8, AF.NONE_U16
R_MAX, R_CORE, R_PLATES, R_MIN = WORLD["R_MAX"], WORLD["R_CORE"], WORLD["R_PLATES"], WORLD["R_MIN"]

CLIENT_APP_REL = "dashboard/src/html/client-app.js"
HEARTBEATS_REL = "heartbeats.json"

INPUT_FILES = {
    "declIndex": ".decl-index.json",
    "signatureRegistry": ".signature-registry",
    "census": ".axiom-closure-census.json",
    "censusPure": ".axiom-closure-pure.json",
    "sorryDb": ".sorry-db",
    "narratives": ".narratives-db",
    "stratification": ".axiom-stratification.json",
    "kernelTrust": ".kernel-trust-report.json",
    "sessionNumber": ".session-number",
    "regions": "scripts/atlas-regions.json",
    "lakeManifest": "lake-manifest.json",
    # blueprint manifest inputs: the revision table reads heartbeats.json, the
    # curated pathways are parsed out of the SPA source (see extract_named_pathways)
    "heartbeats": HEARTBEATS_REL,
    "clientApp": CLIENT_APP_REL,
}
MIN_JS_RULES = 87
KERNEL_THREE = {"propext", "Classical.choice", "Quot.sound"}
COMPILER_TRUSTED_NAMES = {"Lean.ofReduceBool", "Lean.trustCompiler"}
GZ_BUDGET = 600 * 1024
S_MIN = 4.0          # minimum node spacing (world units)
RING_FLOOR = 6.0     # minimum ring width (world units)
GUTTER_REGION = math.radians(2.5)
GUTTER_CLUSTER = math.radians(0.4)
START_ANGLE = -math.pi / 2

PRIV_RE = re.compile(r"^_private\.(.+?)\.0\.(.+)$")
KIND_CODE_TO_ENUM = {"t": "theorem", "l": "lemma", "d": "def", "a": "abbrev", "s": "structure",
                     "c": "class", "i": "instance", "x": "axiom", "n": "inductive", "o": "opaque", "m": "other"}
KEYWORD_TO_CODE = {"theorem": "t", "lemma": "l", "def": "d", "abbrev": "a", "structure": "s", "class": "c",
                   "instance": "i", "axiom": "x", "inductive": "n", "opaque": "o"}
KEYWORD_RE = re.compile(
    r"^\s*(?:@\[[^\]]*\]\s*)*(?:private\s+|protected\s+|noncomputable\s+|partial\s+|unsafe\s+|scoped\s+|"
    r"local\s+|nonrec\s+|public\s+)*(theorem|lemma|def|abbrev|structure|class|instance|axiom|inductive|opaque)\b")
DOC_RE = re.compile(r"/--(.*?)-/", re.S)
PLAIN_BLOCK_RE = re.compile(r"/- PLAIN\s*\n(.*?)-/", re.DOTALL)   # = scan-references.py PLAIN_BLOCK_RE
THEOREM_LIKE = {"t", "l"}
CHECK_NAMES = {"_check", "_eval", "_example"}


# ---------------------------------------------------------------- small utils
def log(msg):
    print("[atlas] " + msg, file=sys.stderr, flush=True)


def norm_name(n):
    m = PRIV_RE.match(n)
    return m.group(2) if m else n


def is_check_name(n):
    return n in CHECK_NAMES or n.endswith("._example") or n.endswith("._check") or n.endswith("._eval")


def load_json(rel, default=None):
    p = os.path.join(ROOT, rel)
    try:
        with open(p, encoding="utf-8") as f:
            return json.load(f)
    except (OSError, json.JSONDecodeError):
        return default


def import_script(name, filename):
    """Import a hyphenated sibling script (graph-audit.py, axiom-closure-census.py) as a module."""
    spec = importlib.util.spec_from_file_location(name, os.path.join(SCRIPTS_DIR, filename))
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


def file_to_module(rel):
    return rel[:-5].replace("/", ".") if rel.endswith(".lean") else rel.replace("/", ".")


def module_to_file(mod):
    return mod.replace(".", "/") + ".lean"


def now_iso():
    return datetime.now(timezone.utc).isoformat()


class Timer:
    def __init__(self, report):
        self.report = report
        self.t0 = time.time()
        self.last = self.t0

    def stage(self, name):
        t = time.time()
        self.report.setdefault("elapsed", {})[name] = round(t - self.last, 3)
        self.last = t

    def total(self):
        self.report.setdefault("elapsed", {})["total"] = round(time.time() - self.t0, 3)


class Decl:
    __slots__ = ("name", "module", "file", "mi", "private", "d0", "d1", "sel", "line", "loc", "kind", "short",
                 "ns", "has_ilean", "has_range", "joined_by", "idx", "depth", "height", "fan_in", "fan_out",
                 "deps", "status", "trust", "flags", "closure", "in_census", "sorry", "marks", "doc", "sig",
                 "trunc", "birth", "prov", "region", "cluster", "r", "theta", "sorry_status", "proof_kind",
                 "ext", "ring")

    def __init__(self, name, module, file, sel, d0=None, d1=None, private=False, has_ilean=True, has_range=True):
        self.name = name
        self.module = module
        self.file = file
        self.mi = -1
        self.private = private
        self.d0 = sel if d0 is None else d0
        self.d1 = sel if d1 is None else d1
        self.sel = sel                 # 0-based keyword line
        self.line = sel + 1            # 1-based
        self.loc = max(1, self.d1 - self.d0 + 1)
        self.kind = "m"
        self.short = name.rsplit(".", 1)[-1]
        self.ns = ""
        self.has_ilean = has_ilean
        self.has_range = has_range
        self.joined_by = "none"
        self.idx = -1
        self.depth = 0
        self.height = 0
        self.fan_in = 0
        self.fan_out = 0
        self.deps = []
        self.status = STATUS["OTHER"]
        self.trust = TRUST["UNCENSUSED"]
        self.flags = 0
        self.closure = []
        self.in_census = False
        self.sorry = None
        self.marks = []
        self.doc = ""
        self.sig = ""
        self.trunc = False
        self.birth = 0
        self.prov = 0
        self.region = NONE_U8
        self.cluster = NONE_U16
        self.r = 0.0
        self.theta = 0.0
        self.sorry_status = ""
        self.proof_kind = ""
        self.ext = None
        self.ring = 0


class Module:
    __slots__ = ("name", "file", "mi", "decls", "region", "cluster", "topo", "phase", "tier", "birth", "last",
                 "plain", "plain_conf", "plain_breaks", "label", "desc", "ref", "milestone", "prov", "r", "theta",
                 "fresh", "a0", "a1")

    def __init__(self, name, file):
        self.name = name
        self.file = file
        self.mi = -1
        self.decls = []
        self.region = NONE_U8
        self.cluster = NONE_U16
        self.topo = 10 ** 9
        self.phase = NONE_U8
        self.tier = NONE_U8
        self.birth = 0
        self.last = 0
        self.plain = ""
        self.plain_conf = None
        self.plain_breaks = ""
        self.label = ""
        self.desc = ""
        self.ref = ""
        self.milestone = False
        self.prov = None
        self.r = 0.0
        self.theta = 0.0
        self.fresh = True
        self.a0 = 0.0
        self.a1 = 0.0


class Atlas:
    """Mutable pipeline state shared by the stages."""

    def __init__(self, args):
        self.args = args
        self.report = {"schema": "proof-atlas-report-v1", "scriptVersion": __version__, "generated": now_iso()}
        self.timer = Timer(self.report)
        self.decls = []            # list[Decl] (final order assigned in stage 9)
        self.modules = {}          # module name -> Module
        self.by_module = {}        # module -> {norm name -> Decl}
        self.aliases = {}          # module -> {norm name -> Decl} (fields/ctors/projections -> enclosing)
        self.usages = {}           # module -> list[(ref_module, ref_name, usage_line, enclosing_norm)]
        self.sources = {}          # rel path -> list[str] lines (lazy)
        self.edges = set()         # (src Decl idx, tgt Decl idx) — over provisional idx
        self.ext_usage = collections.Counter()      # const -> occurrences
        self.ext_module = {}                        # const -> declaring module
        self.ext_by_decl = collections.defaultdict(collections.Counter)  # decl idx -> {const: n}
        self.stars = []            # [(const, uses)]
        self.plates = []           # [(plate name, uses)]
        self.star_edges = {}       # decl idx -> sorted [node idx]
        self.rings = []
        self.regions = []          # list of dict from atlas-regions.json (+ computed)
        self.clusters = []         # list of dict {id, region, modules:[...]}
        self.rules = []
        self.decl_index = None
        self.session_max = 0
        self.file_birth = {}
        self.stale = []
        self.missing = []
        self.numpy_used = np is not None and not args.no_numpy

    def src(self, rel):
        lines = self.sources.get(rel)
        if lines is None:
            try:
                with open(os.path.join(ROOT, rel), encoding="utf-8", errors="replace") as f:
                    lines = f.read().split("\n")
            except OSError:
                lines = []
            self.sources[rel] = lines
        return lines


# ================================================================ stage 1: freshness + cache
def lean_files():
    out = []
    for root, _dirs, files in os.walk(LEAN_DIR):
        for f in files:
            if f.endswith(".lean"):
                out.append(os.path.relpath(os.path.join(root, f), ROOT))
    out.sort()
    return out


def module_selected(mod, prefixes):
    if not prefixes:
        return True
    for p in prefixes:
        if mod == p or mod.startswith(p if p.endswith(".") else p + "."):
            return True
    return False


def compute_inputs_sha(files, ilean_of, extra_bytes):
    """Cache key: ilean sizes+mtimes, lean sizes+mtimes, script version, regions JSON, DBs minus `generated`."""
    h = hashlib.sha256()
    h.update(("build-proof-atlas " + __version__ + " contract " + str(AF.VERSION) + "\n").encode())
    for rel in files:
        h.update(rel.encode())
        for p in (os.path.join(ROOT, rel), ilean_of(rel)):
            try:
                st = os.stat(p)
                h.update(("%d:%d" % (st.st_size, st.st_mtime_ns)).encode())
            except OSError:
                h.update(b"missing")
        h.update(b"\n")
    gen_re = re.compile(rb'"generated(?:_at)?":\s*"[^"]*"')
    for key in sorted(INPUT_FILES):
        p = os.path.join(ROOT, INPUT_FILES[key])
        h.update(key.encode())
        try:
            with open(p, "rb") as f:
                data = f.read()
            h.update(gen_re.sub(b'"generated":""', data))
        except OSError:
            h.update(b"missing")
    for b in extra_bytes:
        h.update(b)
    return h.hexdigest()


def stage1_freshness(A):
    args = A.args
    census_mod = import_script("axiom_closure_census", "axiom-closure-census.py")
    lean_max = census_mod.lean_max_mtime()
    files = [f for f in lean_files() if module_selected(file_to_module(f), args.modules_prefix)]
    ilean_of = lambda rel: os.path.join(ILEAN_ROOT, rel[:-5] + ".ilean")  # noqa: E731
    stale, missing, ilean_max = [], [], 0.0
    for rel in files:
        ip = ilean_of(rel)
        try:
            im = os.path.getmtime(ip)
        except OSError:
            missing.append(rel)
            continue
        ilean_max = max(ilean_max, im)
        if im < os.path.getmtime(os.path.join(ROOT, rel)):
            stale.append(rel)
    A.stale, A.missing = stale, missing
    A.report["stage1"] = {"leanFiles": len(files), "staleIleans": stale, "missingIleans": missing,
                          "leanMaxMtime": lean_max, "ileanMaxMtime": ilean_max}
    if (stale or missing) and not args.allow_stale:
        for rel in stale:
            log("STALE ilean: %s" % rel)
        for rel in missing:
            log("MISSING ilean: %s" % rel)
        log("%d stale / %d missing ileans — run scripts/lake-build.sh, or pass --allow-stale" % (len(stale), len(missing)))
        sys.exit(3)
    # decl-index freshness (deploy-dashboard.sh does the same before uploading it)
    di_path = os.path.join(ROOT, ".decl-index.json")
    try:
        di_m = os.path.getmtime(di_path)
    except OSError:
        di_m = 0
    if di_m < lean_max:
        log(".decl-index.json older than the newest .lean — rebuilding via scripts/build-decl-index.py")
        r = subprocess.run([sys.executable, os.path.join(SCRIPTS_DIR, "build-decl-index.py")], cwd=ROOT,
                           capture_output=True, text=True, timeout=600)
        if r.returncode != 0:
            log("build-decl-index.py failed (%d): %s" % (r.returncode, (r.stderr or r.stdout)[-400:]))
            sys.exit(1)
        A.report["stage1"]["declIndexRebuilt"] = True
    # git HEAD is part of the time stage's inputs
    try:
        head = subprocess.run(["git", "rev-parse", "HEAD"], cwd=ROOT, capture_output=True, text=True, timeout=30).stdout.strip()
    except (OSError, subprocess.SubprocessError):
        head = "?"
    A.report["stage1"]["gitHead"] = head
    extra = [head.encode(), ("prefix=%s stars=%s" % (",".join(args.modules_prefix or []), args.stars)).encode()]
    sha = compute_inputs_sha(files, ilean_of, extra)
    A.inputs_sha = sha
    A.files = files
    A.ilean_of = ilean_of
    out = args.out
    if not args.force and os.path.isdir(out):
        try:
            with open(os.path.join(out, "inputs.sha")) as f:
                prev = f.read().strip()
            with open(os.path.join(out, "manifest.json")) as f:
                man = json.load(f)
            binp = os.path.join(out, "atlas-%s.bin.gz" % man.get("hash", ""))
            if prev == sha and os.path.exists(binp):
                print("cache hit: %s unchanged (hash %s)" % (os.path.join(out, "inputs.sha"), man.get("hash")))
                sys.exit(0)
        except (OSError, json.JSONDecodeError, KeyError):
            pass
    A.timer.stage("1-freshness")


# ================================================================ stage 2: ilean parse
def find_containing(ranges, starts, line):
    """ranges: sorted list of (d0, d1, Decl); returns the innermost Decl whose [d0, d1] contains line."""
    i = bisect.bisect_right(starts, line) - 1
    best = None
    steps = 0
    while i >= 0 and steps < 8:
        d0, d1, decl = ranges[i]
        if d0 <= line <= d1:
            if best is None or (d1 - d0) < (best.d1 - best.d0):
                best = decl
        i -= 1
        steps += 1
    return best


def stage2_parse_ileans(A):
    st = {"ileansParsed": 0, "ileanDecls": 0, "privateDecls": 0, "duplicateNormNames": 0,
          "sameModuleDefsNotDecls": 0, "collapsedByContainment": 0, "uncontainedDefsAsNodes": 0,
          "uncontainedExamplesDropped": 0, "usages": 0, "usagesWithEnclosing": 0, "nonConstRefIdents": 0}
    A.report["stage2"] = st
    stale_set = set(A.stale) | set(A.missing)
    for rel in A.files:
        mod = file_to_module(rel)
        M = Module(mod, rel)
        A.modules[mod] = M
        A.by_module[mod] = {}
        A.aliases[mod] = {}
        A.usages[mod] = []
        if rel in stale_set:
            M.fresh = False
            continue
        try:
            with open(A.ilean_of(rel), encoding="utf-8") as f:
                d = json.load(f)
        except (OSError, json.JSONDecodeError) as e:
            log("cannot parse %s: %s" % (A.ilean_of(rel), e))
            M.fresh = False
            continue
        st["ileansParsed"] += 1
        names = A.by_module[mod]
        for raw, rng in d.get("decls", {}).items():
            n = norm_name(raw)
            st["ileanDecls"] += 1
            if n != raw:
                st["privateDecls"] += 1
            if n in names:
                st["duplicateNormNames"] += 1
                continue
            names[n] = Decl(n, mod, rel, rng[4], d0=rng[0], d1=rng[2], private=(n != raw))
        ranges = sorted((dc.d0, dc.d1, dc) for dc in names.values())
        starts = [r[0] for r in ranges]
        aliases = A.aliases[mod]
        usages = A.usages[mod]
        for key, ref in d.get("references", {}).items():
            try:
                c = json.loads(key)["c"]
            except (KeyError, ValueError, TypeError):
                st["nonConstRefIdents"] += 1
                continue
            rm, rn = c.get("m", ""), c.get("n", "")
            n = norm_name(rn)
            defn = ref.get("definition")
            if rm == mod and defn and n not in names:
                st["sameModuleDefsNotDecls"] += 1
                enc = find_containing(ranges, starts, defn[0])
                if enc is not None:
                    aliases[n] = enc
                    st["collapsedByContainment"] += 1
                elif is_check_name(n):
                    st["uncontainedExamplesDropped"] += 1
                else:
                    # a definition the elaborator saw but `decls` did not range (opaque X : Prop, macros...)
                    names[n] = Decl(n, mod, rel, defn[0], private=(n != rn), has_range=False)
                    st["uncontainedDefsAsNodes"] += 1
            for u in ref.get("usages", []):
                st["usages"] += 1
                if len(u) >= 5:
                    st["usagesWithEnclosing"] += 1
                    usages.append((rm, n, u[0], norm_name(u[4])))
                else:
                    usages.append((rm, n, u[0], None))
        del d
    st["modules"] = len(A.modules)
    st["modulesFresh"] = sum(1 for m in A.modules.values() if m.fresh)
    A.timer.stage("2-ilean")


# ================================================================ stage 3: join to decl-index
def stage3_join(A):
    di = load_json(".decl-index.json")
    if di is None:
        log(".decl-index.json missing and could not be rebuilt")
        sys.exit(1)
    A.decl_index = di
    files, ns_tab = di["f"], di["ns"]
    fidx = {f: i for i, f in enumerate(files)}
    st = {"declIndexRows": 0, "joinedByLine": 0, "joinedByName": 0, "inferredFromSource": 0, "kindUnknown": 0,
          "declIndexOnlyNodes": 0, "declIndexRowsInStaleFiles": 0, "kindHistogram": {}, "kindConfusion": {},
          "declIndexKindHistogram": {}}
    A.report["stage3"] = st
    rows_by_file = {}
    for i, outline in enumerate(di["o"]):
        rows_by_file[i] = outline
        st["declIndexRows"] += len(outline)
        for r in outline:
            st["declIndexKindHistogram"][r[1]] = st["declIndexKindHistogram"].get(r[1], 0) + 1
    matched = set()
    conf = collections.Counter()
    for mod, names in A.by_module.items():
        M = A.modules[mod]
        fi = fidx.get(M.file)
        outline = rows_by_file.get(fi, []) if fi is not None else []
        by_line = {r[0]: r for r in outline}
        by_qual = collections.defaultdict(list)
        for r in outline:
            ns = ns_tab[r[3]] if len(r) > 3 and r[3] is not None else ""
            qual = (ns + "." + r[2]) if ns else r[2]
            by_qual[qual].append(r)
            by_qual[r[2]].append(r)
        src = A.src(M.file)
        for n, dc in names.items():
            row = by_line.get(dc.line)
            if row is not None and (fi, row[0]) not in matched:
                dc.kind, dc.short = row[1], row[2]
                dc.ns = ns_tab[row[3]] if len(row) > 3 and row[3] is not None else ""
                dc.joined_by = "line"
                matched.add((fi, row[0]))
                st["joinedByLine"] += 1
                continue
            cands = [r for r in (by_qual.get(n) or by_qual.get(n.split(".", 1)[-1] if n.startswith("PhysProof.") else n) or [])
                     if (fi, r[0]) not in matched]
            if len(cands) == 1:
                row = cands[0]
                dc.kind, dc.short = row[1], row[2]
                dc.ns = ns_tab[row[3]] if len(row) > 3 and row[3] is not None else ""
                dc.joined_by = "name"
                matched.add((fi, row[0]))
                st["joinedByName"] += 1
                continue
            line = src[dc.sel] if 0 <= dc.sel < len(src) else ""
            m = KEYWORD_RE.match(line)
            if m:
                dc.kind = KEYWORD_TO_CODE[m.group(1)]
                dc.joined_by = "source"
                st["inferredFromSource"] += 1
            else:
                last = n.rsplit(".", 1)[-1]
                if last.startswith("inst") or n.startswith("inst"):
                    dc.kind = "i"
                else:
                    dc.kind = "m"
                dc.joined_by = "unknown"
                st["kindUnknown"] += 1
    # rows the ilean did not know: decl-index-only nodes (no edges)
    for fi, outline in rows_by_file.items():
        rel = files[fi]
        mod = file_to_module(rel)
        if mod not in A.modules:
            continue
        M = A.modules[mod]
        names = A.by_module[mod]
        for r in outline:
            if (fi, r[0]) in matched:
                continue
            ns = ns_tab[r[3]] if len(r) > 3 and r[3] is not None else ""
            qual = (ns + "." + r[2]) if ns else r[2]
            if qual in names:
                qual = qual + "#" + str(r[0])
            dc = Decl(qual, mod, rel, r[0] - 1, has_ilean=False, has_range=False)
            dc.kind, dc.short, dc.ns = r[1], r[2], ns
            dc.joined_by = "declindex-only"
            names[qual] = dc
            st["declIndexOnlyNodes"] += 1
            if not M.fresh:
                st["declIndexRowsInStaleFiles"] += 1
    # provisional flat list + kind histogram
    A.decls = []
    for mod in sorted(A.by_module):
        for n in sorted(A.by_module[mod]):
            dc = A.by_module[mod][n]
            dc.idx = len(A.decls)
            A.decls.append(dc)
            A.modules[mod].decls.append(dc)
    for dc in A.decls:
        st["kindHistogram"][KIND_CODE_TO_ENUM[dc.kind]] = st["kindHistogram"].get(KIND_CODE_TO_ENUM[dc.kind], 0) + 1
    ilean_total = A.report["stage2"]["ileanDecls"] + A.report["stage2"]["uncontainedDefsAsNodes"] - A.report["stage2"]["duplicateNormNames"]
    st["ileanNodes"] = ilean_total
    st["joinRateLine"] = round(st["joinedByLine"] / ilean_total, 4) if ilean_total else 0.0
    st["joinRate"] = round((st["joinedByLine"] + st["joinedByName"]) / ilean_total, 4) if ilean_total else 0.0
    st["nodes"] = len(A.decls)
    st["nodeCountVsDeclIndex"] = round(len(A.decls) / st["declIndexRows"], 4) if st["declIndexRows"] else 0.0
    A.report["joinRate"] = st["joinRate"]
    A.timer.stage("3-join")


# ================================================================ stage 4: edges, SCC, depth
def resolve_target(A, rm, n, uline=None, this_mod=None):
    """Resolve an internal reference (module rm, normalised name n) to a Decl or None."""
    names = A.by_module.get(rm)
    if names is None:
        return None, "unparsed"
    dc = names.get(n)
    if dc is not None:
        return dc, "exact"
    dc = A.aliases[rm].get(n)
    if dc is not None:
        return dc, "alias"
    # longest-prefix within the same module
    parts = n.split(".")
    for k in range(len(parts) - 1, 0, -1):
        p = ".".join(parts[:k])
        dc = names.get(p) or A.aliases[rm].get(p)
        if dc is not None:
            return dc, "prefix"
    return None, "orphan"


def tarjan_scc(n, out_adj):
    """Iterative Tarjan. out_adj: list[list[int]]. Returns comp id per node (0..k-1)."""
    index = [-1] * n
    low = [0] * n
    onstack = [False] * n
    stack = []
    comp = [-1] * n
    counter = 0
    ncomp = 0
    for root in range(n):
        if index[root] != -1:
            continue
        work = [(root, 0)]
        while work:
            v, pi = work[-1]
            if pi == 0:
                index[v] = low[v] = counter
                counter += 1
                stack.append(v)
                onstack[v] = True
            recurse = False
            adj = out_adj[v]
            while pi < len(adj):
                w = adj[pi]
                pi += 1
                if index[w] == -1:
                    work[-1] = (v, pi)
                    work.append((w, 0))
                    recurse = True
                    break
                elif onstack[w]:
                    low[v] = min(low[v], index[w])
            if recurse:
                continue
            work.pop()
            if work:
                u = work[-1][0]
                low[u] = min(low[u], low[v])
            if low[v] == index[v]:
                while True:
                    w = stack.pop()
                    onstack[w] = False
                    comp[w] = ncomp
                    if w == v:
                        break
                ncomp += 1
    return comp, ncomp


def stage4_edges(A):
    st = {"usageSources": 0, "checkEvalExampleDropped": 0, "sourceResolvedExact": 0, "sourceResolvedContainment": 0,
          "sourceDropped": 0, "internalUsages": 0, "externalUsages": 0, "targetExact": 0, "targetAlias": 0,
          "targetPrefix": 0, "targetOrphan": 0, "targetUnparsedModule": 0, "orphanExamples": {},
          "selfLoopsDropped": 0, "edges": 0}
    A.report["stage4"] = st
    # per-module containment index for usage sources
    ranges_by_mod = {}
    for mod, names in A.by_module.items():
        rs = sorted((dc.d0, dc.d1, dc) for dc in names.values() if dc.has_range)
        ranges_by_mod[mod] = (rs, [r[0] for r in rs])
    edges = set()
    orphan_ex = collections.Counter()
    for mod in sorted(A.usages):
        names = A.by_module[mod]
        rs, starts = ranges_by_mod[mod]
        src_cache = {}
        for rm, n, uline, enc in A.usages[mod]:
            if enc is None:
                continue
            st["usageSources"] += 1
            if is_check_name(enc):
                st["checkEvalExampleDropped"] += 1
                continue
            key = (enc, uline)
            src = src_cache.get(key)
            if src is None:
                s = names.get(enc)
                if s is not None:
                    src = (s, "exact")
                else:
                    c = find_containing(rs, starts, uline)
                    src = (c, "containment") if c is not None else (None, "dropped")
                src_cache[key] = src
            sd, how = src
            if sd is None:
                st["sourceDropped"] += 1
                continue
            st["sourceResolvedExact" if how == "exact" else "sourceResolvedContainment"] += 1
            if rm.startswith("PhysProof"):
                st["internalUsages"] += 1
                td, thow = resolve_target(A, rm, n)
                if td is None:
                    if thow == "unparsed":
                        st["targetUnparsedModule"] += 1
                    else:
                        st["targetOrphan"] += 1
                        orphan_ex[rm + " :: " + n] += 1
                    continue
                st["target" + thow.capitalize()] += 1
                if td.idx == sd.idx:
                    st["selfLoopsDropped"] += 1
                    continue
                edges.add((sd.idx, td.idx))
            else:
                st["externalUsages"] += 1
                A.ext_usage[n] += 1
                A.ext_module.setdefault(n, rm)
                A.ext_by_decl[sd.idx][n] += 1
    st["orphanExamples"] = dict(orphan_ex.most_common(25))
    st["orphanDistinct"] = len(orphan_ex)
    st["edges"] = len(edges)
    st["orphanTargetRate"] = round(st["targetOrphan"] / st["internalUsages"], 5) if st["internalUsages"] else 0.0
    A.report["orphanTargetRate"] = st["orphanTargetRate"]
    A.edges = edges
    # graph metrics over provisional indices
    n = len(A.decls)
    out_adj = [[] for _ in range(n)]
    in_adj = [[] for _ in range(n)]
    for s, t in sorted(edges):
        out_adj[s].append(t)
        in_adj[t].append(s)
    for i, dc in enumerate(A.decls):
        dc.deps = out_adj[i]
        dc.fan_out = len(out_adj[i])
        dc.fan_in = len(in_adj[i])
    comp, ncomp = tarjan_scc(n, out_adj)
    comp_size = collections.Counter(comp)
    nontrivial = [c for c, sz in comp_size.items() if sz > 1]
    st["sccCount"] = ncomp
    st["sccNontrivial"] = len(nontrivial)
    st["sccNontrivialSizes"] = sorted((comp_size[c] for c in nontrivial), reverse=True)[:10]
    st["sccExamples"] = []
    for c in nontrivial[:5]:
        st["sccExamples"].append([A.decls[i].name for i in range(n) if comp[i] == c][:6])
    A.report["sccNontrivial"] = len(nontrivial)
    # condensation
    cout = [set() for _ in range(ncomp)]
    cin = [set() for _ in range(ncomp)]
    for s, t in edges:
        cs, ct = comp[s], comp[t]
        if cs != ct:
            cout[cs].add(ct)
            cin[ct].add(cs)
    # Kahn: dependencies first (nodes with no out-edges = no deps)
    remaining = [len(cout[c]) for c in range(ncomp)]
    order = []
    ready = collections.deque(sorted(c for c in range(ncomp) if remaining[c] == 0))
    while ready:
        c = ready.popleft()
        order.append(c)
        for p in sorted(cin[c]):
            remaining[p] -= 1
            if remaining[p] == 0:
                ready.append(p)
    if len(order) != ncomp:
        log("condensation not acyclic?! %d/%d" % (len(order), ncomp))
        sys.exit(1)
    cdepth = [0] * ncomp
    for c in order:  # deps come first
        cdepth[c] = (1 + max(cdepth[t] for t in cout[c])) if cout[c] else 0
    cheight = [0] * ncomp
    for c in reversed(order):
        cheight[c] = (1 + max(cheight[p] for p in cin[c])) if cin[c] else 0
    for i, dc in enumerate(A.decls):
        dc.depth = cdepth[comp[i]]
        dc.height = cheight[comp[i]]
        if not dc.has_ilean and not A.modules[dc.module].fresh:
            dc.depth = NONE_U8    # stale/decl-index-only: unknown
    max_depth = max((dc.depth for dc in A.decls if dc.depth != NONE_U8), default=0)
    st["maxDepth"] = max_depth
    st["maxHeight"] = max((dc.height for dc in A.decls), default=0)
    hist = collections.Counter(dc.depth for dc in A.decls if dc.depth != NONE_U8)
    st["depthHistogram"] = {str(k): hist[k] for k in sorted(hist)}
    st["zeroDeps"] = sum(1 for dc in A.decls if dc.fan_out == 0)
    st["zeroFanIn"] = sum(1 for dc in A.decls if dc.fan_in == 0)
    st["topFanIn"] = [[dc.name, dc.fan_in] for dc in sorted(A.decls, key=lambda d: (-d.fan_in, d.name))[:12]]
    # transitive reach (how many declarations rest on each node) via int bitsets in topological order
    reach = [0] * n
    node_order = sorted(range(n), key=lambda i: (cheight[comp[i]], i))   # dependents (height 0) first
    # descendants-of-i in the "who depends on me" direction: process in increasing height
    for i in node_order:
        acc = 0
        for p in in_adj[i]:
            acc |= reach[p] | (1 << p)
        reach[i] = acc
    counts = [bin(x).count("1") for x in reach]
    st["topReach"] = [[A.decls[i].name, counts[i]] for i in sorted(range(n), key=lambda i: (-counts[i], i))[:12]]
    A.reach_counts = counts
    A.timer.stage("4-edges")




# ================================================================ stage 5: bedrock (stars + plates)
def plate_for_module(rm, plate_ns, other):
    parts = rm.split(".")
    for k in range(len(parts), 0, -1):
        cand = ".".join(parts[:k])
        if cand in plate_ns:
            return cand
    return other


def stage5_bedrock(A, regions_json):
    bed = regions_json.get("bedrock", {})
    K = A.args.stars if A.args.stars is not None else int(bed.get("star_count", 192))
    plate_ns = set(bed.get("plate_namespaces", []))
    plate_order = list(bed.get("plate_namespaces", []))
    other = bed.get("plate_other", "Other libraries")
    st = {"externalConstants": len(A.ext_usage), "externalPairs": sum(len(c) for c in A.ext_by_decl.values()),
          "starK": K}
    A.report["stage5"] = st
    ranked = sorted(A.ext_usage.items(), key=lambda kv: (-kv[1], kv[0]))
    A.stars = ranked[:K]
    star_set = {c for c, _ in A.stars}
    plate_uses = collections.Counter()
    plate_of_const = {}
    for c, rm in A.ext_module.items():
        plate_of_const[c] = plate_for_module(rm, plate_ns, other)
    decl_plates = {}
    decl_stars = {}
    for di, cnt in A.ext_by_decl.items():
        ps = set()
        ss = []
        for c in cnt:
            ps.add(plate_of_const[c])
            if c in star_set:
                ss.append(c)
        for p in ps:
            plate_uses[p] += 1
        decl_plates[di] = ps
        decl_stars[di] = ss
    A.plates = [(p, plate_uses[p]) for p in plate_order if plate_uses.get(p)]
    if plate_uses.get(other):
        A.plates.append((other, plate_uses[other]))
    A.decl_plates, A.decl_stars = decl_plates, decl_stars
    A.star_citers = collections.Counter()   # star -> number of citing decls
    for di, ss in decl_stars.items():
        for c in ss:
            A.star_citers[c] += 1
    st["stars"] = len(A.stars)
    st["plates"] = len(A.plates)
    st["starEdges"] = sum(len(s) for s in decl_stars.values())
    st["plateEdges"] = sum(len(p) for p in decl_plates.values())
    st["topStars"] = [[c, u] for c, u in A.stars[:15]]
    st["plateTable"] = [[p, u] for p, u in A.plates]
    st["starCoverageOfExternalUsage"] = round(sum(u for _, u in A.stars) / max(1, sum(A.ext_usage.values())), 4)
    A.timer.stage("5-bedrock")


# ================================================================ stage 6: semantics
def stage6_semantics(A):
    census = load_json(".axiom-closure-census.json") or {}
    pure = load_json(".axiom-closure-pure.json") or {}
    strat = load_json(".axiom-stratification.json") or {}
    sorry_db = load_json(".sorry-db") or {}
    di = A.decl_index
    st = {"censusGenerated": census.get("generated"), "censusScanned": census.get("scanned"),
          "censusPureNames": len(pure.get("pure_names") or []), "censusImpure": len(census.get("impure") or {})}
    A.report["stage6"] = st
    pure_set = {norm_name(n) for n in (pure.get("pure_names") or [])}
    impure = {}
    for n, v in (census.get("impure") or {}).items():
        impure[norm_name(n)] = v.get("axioms") or []
    # stratification: namespace-less names -> level; suffix match
    strat_names = {}
    for ax in strat.get("axioms") or []:
        strat_names[ax["name"]] = int(ax.get("level") or 0)
    strat_keys = sorted(strat_names, key=len, reverse=True)
    level_cache = {}

    def axiom_trust(a):
        t = level_cache.get(a)
        if t is not None:
            return t
        if a == "sorryAx":
            t = TRUST["SORRY"]
        elif a in COMPILER_TRUSTED_NAMES or "native_decide" in a or "._native." in a:
            t = TRUST["COMPILER_TRUSTED"]
        else:
            lvl = strat_names.get(a)
            if lvl is None:
                for k in strat_keys:
                    if a.endswith("." + k):
                        lvl = strat_names[k]
                        break
            if lvl is None or lvl < 2:
                t = TRUST["UNSTRATIFIED"]
            else:
                t = min(TRUST["PLACEHOLDER"], lvl - 1)   # 2 -> 1 ... 5 -> 4
        level_cache[a] = t
        return t

    # sorry-db records by (file, decl name) and (file, line)
    by_name = {}
    by_line = {}
    for rec in sorry_db.get("sorrys") or []:
        f = rec.get("file")
        if not f:
            continue
        dn = rec.get("decl_name") or ""
        if dn:
            by_name.setdefault((f, dn), rec)
            by_name.setdefault((f, dn.rsplit(".", 1)[-1]), rec)
        if rec.get("line"):
            by_line.setdefault((f, int(rec["line"])), rec)
    milestone_files = {nd.get("file") for nd in (sorry_db.get("nodes") or []) if nd.get("milestone")}
    # decl-index marks: fileIdx -> [[line, code, name]]
    files = di["f"]
    marks_by_file = {}
    for fi, lst in (di.get("marks") or {}).items():
        try:
            marks_by_file[files[int(fi)]] = lst
        except (ValueError, IndexError):
            pass
    hist_status = collections.Counter()
    hist_trust = collections.Counter()
    confusion = collections.Counter()   # (proof_kind genuine?, kernel pure?)
    n_in_census = 0
    n_sorry_rec = 0
    for dc in A.decls:
        # --- census
        cl = impure.get(dc.name)
        if cl is not None:
            dc.in_census = True
            dc.closure = [a for a in cl if a not in KERNEL_THREE]
        elif dc.name in pure_set:
            dc.in_census = True
            dc.closure = []
        else:
            dc.in_census = False
            dc.closure = []
        if dc.in_census:
            n_in_census += 1
            dc.trust = max((axiom_trust(a) for a in dc.closure), default=TRUST["KERNEL_PURE"])
        else:
            dc.trust = TRUST["UNCENSUSED"]
        # --- sorry-db
        rec = by_name.get((dc.file, dc.short)) or by_name.get((dc.file, dc.name)) \
            or by_name.get((dc.file, dc.name.split(".", 1)[-1] if dc.name.startswith("PhysProof.") else dc.name)) \
            or by_line.get((dc.file, dc.line))
        if rec is not None:
            dc.sorry = rec
            dc.sorry_status = rec.get("status") or ""
            dc.proof_kind = rec.get("proof_kind") or ""
            n_sorry_rec += 1
            for at in rec.get("attempt_history") or []:
                if at.get("result") == "success":
                    try:
                        dc.prov = max(dc.prov, int(at.get("session") or 0))
                    except (TypeError, ValueError):
                        pass
        # --- marks
        for m in marks_by_file.get(dc.file, []):
            if m[0] == dc.line or (m[2] == dc.short and abs(m[0] - dc.line) <= 3):
                if m[1] not in dc.marks:
                    dc.marks.append(m[1])
        # --- flags
        fl = 0
        if "cf" in dc.marks:
            fl |= FLAG["CONDITIONAL_FORM"]
        if "ad" in dc.marks:
            fl |= FLAG["AXIOM_DISCHARGED"]
        if "ev" in dc.marks:
            fl |= FLAG["EXFALSO_VACUOUS"]
        if "uh" in dc.marks:
            fl |= FLAG["UNUSED_HYP"]
        if dc.sorry is not None:
            fl |= FLAG["HAS_SORRY_RECORD"]
        if dc.file in milestone_files:
            fl |= FLAG["MILESTONE_FILE"]
        if dc.private:
            fl |= FLAG["PRIVATE"]
        dc.flags = fl
        # --- status precedence
        has_sorry = "sorryAx" in dc.closure
        own = dc.sorry_status
        theorem_like = dc.kind in THEOREM_LIKE
        if dc.kind == "x":
            s = STATUS["AXIOM"]
        elif own == "open" and (has_sorry or not dc.in_census):
            s = STATUS["SORRY_OPEN"]
        elif own == "permanent" and (has_sorry or not dc.in_census):
            s = STATUS["SORRY_PERMANENT"]
        elif has_sorry:
            s = STATUS["SORRY_TAINTED"]
        elif "ev" in dc.marks or dc.proof_kind == "vacuous":
            s = STATUS["VACUOUS"]
        elif "ad" in dc.marks or dc.proof_kind == "axiom_discharged":
            s = STATUS["AXIOM_DISCHARGED"]
        elif "cf" in dc.marks or dc.proof_kind == "specified":
            s = STATUS["CONDITIONAL_FORM"]
        elif theorem_like and dc.in_census and dc.closure and dc.trust != TRUST["COMPILER_TRUSTED"]:
            s = STATUS["CARRIES_AXIOM"]
        elif theorem_like and dc.in_census and dc.trust == TRUST["COMPILER_TRUSTED"]:
            s = STATUS["COMPILER_TRUSTED"]
        elif theorem_like and dc.in_census and not dc.closure:
            s = STATUS["KERNEL_PURE"]
        elif dc.kind in ("d", "a"):
            s = STATUS["DEF"]
        elif dc.kind in ("s", "c", "n"):
            s = STATUS["STRUCTURE"]
        elif dc.kind == "i":
            s = STATUS["INSTANCE"]
        elif dc.kind == "o":
            s = STATUS["OPAQUE"]
        elif theorem_like and not dc.in_census:
            s = STATUS["UNCENSUSED"]
        else:
            s = STATUS["OTHER"]
        dc.status = s
        hist_status[s] += 1
        hist_trust[dc.trust] += 1
        if theorem_like and dc.proof_kind:
            confusion[("genuine" if dc.proof_kind == "genuine" else "other:" + dc.proof_kind,
                       "pure" if (dc.in_census and not dc.closure) else ("impure" if dc.in_census else "uncensused"))] += 1
    inv_status = {v: k for k, v in STATUS.items()}
    inv_trust = {v: k for k, v in TRUST.items()}
    st["statusHistogram"] = {inv_status[k]: hist_status[k] for k in sorted(hist_status)}
    st["trustHistogram"] = {inv_trust[k]: hist_trust[k] for k in sorted(hist_trust)}
    st["inCensus"] = n_in_census
    st["notInCensus"] = len(A.decls) - n_in_census
    st["sorryRecordsJoined"] = n_sorry_rec
    st["sorryRecordsTotal"] = len(sorry_db.get("sorrys") or [])
    st["genuineByKernelPurity"] = {"%s x %s" % k: v for k, v in sorted(confusion.items())}
    unc = [dc for dc in A.decls if dc.status == STATUS["UNCENSUSED"]]
    st["uncensusedTheoremExamples"] = [dc.name for dc in unc][:15]
    # the census scans only `PhysProof.*`-rooted names: theorem-like decls outside that root are never
    # censused (its structural blind spot), the rest are simply newer than the census
    st["uncensusedOutsideCensusRoot"] = sum(1 for dc in unc if not dc.name.startswith("PhysProof."))
    st["uncensusedNewerThanCensus"] = sum(1 for dc in unc if dc.name.startswith("PhysProof."))
    st["uncensusedFiles"] = sorted({dc.file for dc in unc})
    st["unstratifiedAxioms"] = sorted({a for dc in A.decls for a in dc.closure if axiom_trust(a) == TRUST["UNSTRATIFIED"]})[:40]
    A.axiom_trust = axiom_trust
    A.census_carriers = census.get("carriers") or {}
    A.sorry_db = sorry_db
    A.timer.stage("6-semantics")


# ================================================================ stage 7: text
def collapse_ws(s):
    return re.sub(r"\s+", " ", s).strip()


def signature_from_source(lines, sel, limit=500):
    """Source slice from the keyword line to the first depth-0 `:=` / ` by` / ` where`."""
    buf = []
    depth = 0
    total = 0
    for i in range(sel, min(len(lines), sel + 60)):
        ln = lines[i]
        j = 0
        cut = None
        while j < len(ln):
            ch = ln[j]
            if ch in "([{⟨":
                depth += 1
            elif ch in ")]}⟩":
                depth = max(0, depth - 1)
            elif depth == 0:
                if ln.startswith(":=", j):
                    cut = j
                    break
                if ln.startswith("where", j) and (j == 0 or ln[j - 1] == " ") and (j + 5 >= len(ln) or not ln[j + 5].isalnum()):
                    cut = j
                    break
                if ln.startswith("by", j) and (j == 0 or ln[j - 1] == " ") and (j + 2 >= len(ln) or ln[j + 2] in " \n"):
                    if buf or j > 0:
                        cut = j
                        break
            j += 1
        piece = ln if cut is None else ln[:cut]
        buf.append(piece)
        total += len(piece)
        if cut is not None or total > limit * 2:
            break
    sig = collapse_ws(" ".join(buf))
    trunc = len(sig) > limit
    return sig[:limit], trunc


def stage7_text(A):
    reg = load_json(".signature-registry") or {}
    sigs = reg.get("signatures") or {}
    narr = (load_json(".narratives-db") or {}).get("files") or {}
    ktr = load_json(".kernel-trust-report.json") or {}
    tiers = ktr.get("module_tiers") or {}
    tier_code = {"kernel-pure": 0, "compiler-trusted-transitive": 1, "compiler-trusted-direct": 2}
    plg = None
    try:
        import plg_lib  # scripts/plg_lib.py
        plg = plg_lib
    except Exception as e:  # pragma: no cover
        log("plg_lib unavailable: %s" % e)
    st = {"signatureRegistryGenerated": reg.get("generated"), "signatureEntries": len(sigs),
          "docstrings": 0, "signaturesFromRegistry": 0, "signaturesFromSource": 0, "signaturesTruncated": 0,
          "signatureMissing": 0, "modulePlainFromNarratives": 0, "modulePlainFromSource": 0, "modulePlainMissing": 0,
          "docBytes": 0, "sigBytes": 0}
    A.report["stage7"] = st
    for dc in A.decls:
        lines = A.src(dc.file)
        # docstring
        doc = ""
        if dc.has_range and dc.d0 <= dc.sel:
            seg = "\n".join(lines[dc.d0:dc.sel + 1])
            m = DOC_RE.search(seg)
            if m:
                doc = collapse_ws(m.group(1))
        else:
            # decl-index-only: the last `/-- ... -/` closing within 30 lines above with only trivia between
            j = dc.sel - 1
            trivia = 0
            while j >= 0 and trivia < 30:
                s = lines[j].strip()
                if s.endswith("-/"):
                    k = j
                    while k >= 0 and "/--" not in lines[k] and j - k < 200:
                        k -= 1
                    if k >= 0 and "/--" in lines[k]:
                        m = DOC_RE.search("\n".join(lines[k:j + 1]))
                        if m:
                            doc = collapse_ws(m.group(1))
                    break
                if s == "" or s.startswith("@[") or s.startswith("--") or s.startswith("set_option") \
                        or s.startswith("open ") or s.startswith("noncomputable") or s.startswith("private") \
                        or s.startswith("protected") or s.startswith("scoped") or s.startswith("local"):
                    j -= 1
                    trivia += 1
                    continue
                break
        dc.doc = doc
        if doc:
            st["docstrings"] += 1
            dc.flags |= FLAG["HAS_DOC"]
            st["docBytes"] += len(doc)
        # signature
        e = sigs.get(dc.file + "::" + dc.short) if dc.short else None
        if e is None and dc.short and "." in dc.short:
            e = sigs.get(dc.file + "::" + dc.short.rsplit(".", 1)[-1])
        if e is None and dc.name:
            e = sigs.get(dc.file + "::" + dc.name.rsplit(".", 1)[-1])
        if e is not None and e.get("signature"):
            dc.sig = e["signature"]
            dc.trunc = len(dc.sig) >= 500
            st["signaturesFromRegistry"] += 1
        elif 0 <= dc.sel < len(lines):
            dc.sig, dc.trunc = signature_from_source(lines, dc.sel)
            if dc.sig:
                st["signaturesFromSource"] += 1
            else:
                st["signatureMissing"] += 1
        else:
            st["signatureMissing"] += 1
        if dc.trunc:
            st["signaturesTruncated"] += 1
        st["sigBytes"] += len(dc.sig)
    # modules: PLAIN, phase/label/desc/milestone, tier
    nodes_by_file = {}
    for nd in A.sorry_db.get("nodes") or []:
        if nd.get("file"):
            nodes_by_file[nd["file"]] = nd
    for mod, M in A.modules.items():
        n = narr.get(M.file)
        if n and (n.get("plain") or "").strip():
            M.plain = collapse_ws(n.get("plain") or "")
            try:
                M.plain_conf = int(str(n.get("plain_confidence")).strip()) if n.get("plain_confidence") not in (None, "") else None
            except ValueError:
                M.plain_conf = None
            M.plain_breaks = collapse_ws(n.get("plain_breaks") or "")
            st["modulePlainFromNarratives"] += 1
        else:
            text = "\n".join(A.src(M.file)[:400])
            m = PLAIN_BLOCK_RE.search(text)
            if m and plg is not None:
                p = plg.parse_lean_plg(m.group(1))
                if p and (p.get("text") or "").strip():
                    M.plain = collapse_ws(p["text"])
                    M.plain_conf = p.get("confidence")
                    M.plain_breaks = collapse_ws(p.get("breaks") or "")
                    st["modulePlainFromSource"] += 1
            if not M.plain:
                st["modulePlainMissing"] += 1
        nd = nodes_by_file.get(M.file)
        if nd:
            M.label = nd.get("label") or ""
            M.desc = nd.get("desc") or ""
            M.ref = nd.get("ref") or ""
            M.milestone = bool(nd.get("milestone"))
            try:
                M.phase = int(nd.get("phase")) if nd.get("phase") is not None else NONE_U8
            except (TypeError, ValueError):
                M.phase = NONE_U8
        M.tier = tier_code.get(tiers.get(mod), NONE_U8)
    st["docstringCoverage"] = round(st["docstrings"] / max(1, len(A.decls)), 4)
    st["signatureCoverage"] = round((st["signaturesFromRegistry"] + st["signaturesFromSource"]) / max(1, len(A.decls)), 4)
    st["modulePlainCoverage"] = round((st["modulePlainFromNarratives"] + st["modulePlainFromSource"]) / max(1, len(A.modules)), 4)
    A.timer.stage("7-text")


# ================================================================ stage 8: time
def stage8_time(A):
    bdi = import_script("build_decl_index", "build-decl-index.py")
    SESSION_RE = bdi.SESSION_RE
    st = {"commits": 0, "commitsWithSession": 0, "birthDirect": 0, "birthInterpolated": 0, "birthUnknown": 0,
          "renamesInherited": 0}
    A.report["stage8"] = st
    try:
        raw = subprocess.run(
            ["git", "log", "--reverse", "--format=@@@%ct|%s", "--name-status", "-M", "--diff-filter=AR", "--", "PhysProof/"],
            cwd=ROOT, capture_output=True, text=True, timeout=300).stdout
    except (OSError, subprocess.SubprocessError) as e:
        log("git log failed: %s" % e)
        raw = ""
    commits = []          # (ts, session|0)
    births = {}           # rel -> (ts, session|0)
    ts, sess = 0, 0
    for line in raw.split("\n"):
        if line.startswith("@@@"):
            head = line[3:]
            t, _, subject = head.partition("|")
            try:
                ts = int(t)
            except ValueError:
                ts = 0
            m = SESSION_RE.search(subject)
            sess = int(m.group(1)) if m else 0
            commits.append((ts, sess))
            st["commits"] += 1
            if sess:
                st["commitsWithSession"] += 1
            continue
        if not line or line[0] not in "AR":
            continue
        parts = line.split("\t")
        if line[0] == "A" and len(parts) >= 2:
            rel = parts[1].strip()
            if rel not in births:
                births[rel] = (ts, sess)
        elif line[0] == "R" and len(parts) >= 3:
            old, new = parts[1].strip(), parts[2].strip()
            if new not in births:
                if old in births:
                    births[new] = births[old]
                    st["renamesInherited"] += 1
                else:
                    births[new] = (ts, sess)
    known = sorted((t, s) for t, s in commits if s and t)
    known_ts = [t for t, _ in known]

    def session_at(t):
        i = bisect.bisect_right(known_ts, t) - 1
        if i >= 0:
            return known[i][1]
        return known[0][1] if known else 0

    for mod, M in A.modules.items():
        b = births.get(M.file)
        if b is None:
            M.birth = 0
            st["birthUnknown"] += 1
        elif b[1]:
            M.birth = b[1]
            st["birthDirect"] += 1
        else:
            M.birth = session_at(b[0]) if b[0] else 0
            st["birthInterpolated" if M.birth else "birthUnknown"] += 1
    # newest session per file from the decl-index provenance (same SESSION_RE, newest-first walk)
    di = A.decl_index
    prov = di.get("prov") or {}
    fidx = {f: i for i, f in enumerate(di["f"])}
    for mod, M in A.modules.items():
        fi = fidx.get(M.file)
        p = prov.get(str(fi)) if fi is not None else None
        if p:
            M.prov = p
            try:
                M.last = int(p[1] or 0)
            except (TypeError, ValueError):
                M.last = 0
            if not M.last and p[0]:
                M.last = session_at(int(p[0]))
    for dc in A.decls:
        dc.birth = A.modules[dc.module].birth
    try:
        A.session_max = int(open(os.path.join(ROOT, ".session-number")).read().strip())
    except (OSError, ValueError):
        A.session_max = max((M.last for M in A.modules.values()), default=0)
    st["sessionMax"] = A.session_max
    st["birthSessionRange"] = [min((M.birth for M in A.modules.values() if M.birth), default=0),
                               max((M.birth for M in A.modules.values()), default=0)]
    A.timer.stage("8-time")




# ================================================================ taxonomy: rules -> cluster -> region
def load_rules(regions_json):
    ga = import_script("graph_audit", "graph-audit.py")
    with open(os.path.join(ROOT, "dashboard", "src", "html", "client-app.js"), encoding="utf-8") as f:
        client_src = f.read()
    js_rules = ga.extract_semantic_rules(client_src)
    if len(js_rules) < MIN_JS_RULES:
        log("HARD FAIL: only %d SEMANTIC_PATH_RULES extracted from client-app.js (need >= %d)" % (len(js_rules), MIN_JS_RULES))
        sys.exit(1)
    if not js_rules or js_rules[-1][0] != ".*":
        log("HARD FAIL: SEMANTIC_PATH_RULES catch-all '.*' missing")
        sys.exit(1)
    rules = list(js_rules)
    have = {p for p, _ in rules}
    inserted = 0
    for grp in regions_json.get("extra_rules", []):
        before = grp.get("before")
        pos = next((i for i, (p, _) in enumerate(rules) if p == before), len(rules) - 1)
        for r in grp.get("rules", []):
            if r["match"] in have:
                continue
            rules.insert(pos, (r["match"], r["cluster"]))
            have.add(r["match"])
            pos += 1
            inserted += 1
    return rules, len(js_rules), inserted


def assign_taxonomy(A, regions_json):
    rules, n_js, n_extra = load_rules(regions_json)
    A.rules = rules
    compiled = [(p, re.compile(p) if p != ".*" else None, c) for p, c in rules]
    cluster_region = {}
    for ri, reg in enumerate(regions_json["regions"]):
        for c in reg["clusters"]:
            if c in cluster_region:
                log("HARD FAIL: cluster %s listed in two continents" % c)
                sys.exit(1)
            cluster_region[c] = ri
    unmapped = sorted({c for _, c in rules} - set(cluster_region))
    if unmapped:
        log("HARD FAIL: cluster(s) with no continent in scripts/atlas-regions.json: %s" % ", ".join(unmapped))
        sys.exit(1)
    catch_all = []
    cluster_ids = []
    for reg in regions_json["regions"]:
        for c in reg["clusters"]:
            cluster_ids.append(c)
    cidx = {c: i for i, c in enumerate(cluster_ids)}
    for mod in sorted(A.modules):
        M = A.modules[mod]
        short = M.file[len("PhysProof/"):] if M.file.startswith("PhysProof/") else M.file
        full = "PhysProof/" + short
        hit = None
        for p, rx, c in compiled:
            if rx is None or rx.search(full) or rx.search(short):
                hit = (p, c)
                break
        if hit is None or hit[0] == ".*":
            catch_all.append(M.file)
            hit = (".*", "other")
        M.cluster = cidx[hit[1]]
        M.region = cluster_region[hit[1]]
    A.report["taxonomy"] = {"jsRules": n_js, "extraRulesInserted": n_extra, "rules": len(rules),
                            "clusters": len(cluster_ids), "regions": len(regions_json["regions"]),
                            "catchAllFiles": catch_all}
    A.report["catchAllFiles"] = catch_all
    if catch_all:
        log("HARD FAIL: %d file(s) matched only the catch-all rule: %s" % (len(catch_all), ", ".join(catch_all[:10])))
        sys.exit(1)
    A.cluster_ids = cluster_ids
    A.cluster_region = [cluster_region[c] for c in cluster_ids]
    A.regions = regions_json["regions"]
    for dc in A.decls:
        M = A.modules[dc.module]
        dc.region, dc.cluster = M.region, M.cluster


# ================================================================ stage 9: layout
def module_topo_order(A):
    """Global topological order over the decl-index import DAG (dependencies first), ties by name."""
    di = A.decl_index
    files = di["f"]
    fidx = {f: i for i, f in enumerate(files)}
    imports = {int(k): v for k, v in (di.get("imports") or {}).items()}
    mods = sorted(A.modules)
    fi_of = {m: fidx.get(A.modules[m].file) for m in mods}
    mod_of_fi = {fi: m for m, fi in fi_of.items() if fi is not None}
    deps = {m: sorted(mod_of_fi[j] for j in imports.get(fi_of[m], []) if j in mod_of_fi and mod_of_fi[j] != m)
            if fi_of[m] is not None else [] for m in mods}
    remaining = {m: len(deps[m]) for m in mods}
    dependents = collections.defaultdict(list)
    for m in mods:
        for d in deps[m]:
            dependents[d].append(m)
    import heapq
    ready = [m for m in mods if remaining[m] == 0]
    heapq.heapify(ready)
    order = []
    while ready:
        m = heapq.heappop(ready)
        order.append(m)
        for p in dependents[m]:
            remaining[p] -= 1
            if remaining[p] == 0:
                heapq.heappush(ready, p)
    for m in mods:   # cycles / unknown -> after everything
        if m not in set(order):
            order.append(m)
    for i, m in enumerate(order):
        A.modules[m].topo = i


def compute_rings(depth_counts, max_depth):
    """Equal-area rings with a RING_FLOOR minimum width, rescaled to R_MAX. Returns list len max_depth+2."""
    N = max(1, sum(depth_counts.get(d, 0) for d in range(max_depth + 1)))
    A_unit = (R_MAX ** 2 - R_MIN ** 2) / N
    lam = 1.0
    rings = None
    for _ in range(12):
        rings = [float(R_MIN)]
        for d in range(max_depth + 1):
            r = math.sqrt(rings[-1] ** 2 + A_unit * lam * depth_counts.get(d, 0))
            r = max(r, rings[-1] + RING_FLOOR)
            rings.append(r)
        span = rings[-1] - R_MIN
        f = (R_MAX - R_MIN) / span if span > 0 else 1.0
        if abs(f - 1.0) < 1e-4:
            break
        lam *= f * f
    span = rings[-1] - R_MIN
    f = (R_MAX - R_MIN) / span if span > 0 else 1.0
    return [R_MIN + (r - R_MIN) * f for r in rings]


def polar_clamp(x, y, r_lo, r_hi, a0, a1, margin):
    r = math.hypot(x, y)
    th = math.atan2(y, x)
    lo, hi = r_lo + margin, r_hi - margin
    if hi < lo:
        lo = hi = 0.5 * (r_lo + r_hi)
    if r < lo:
        r = lo
    elif r > hi:
        r = hi
    if a1 - a0 >= 2 * math.pi - 1e-9:      # full circle: radial clamp only
        return r * math.cos(th), r * math.sin(th)
    rr = max(r, 1e-6)
    am = margin / rr
    alo, ahi = a0 + am, a1 - am
    if ahi < alo:
        alo = ahi = 0.5 * (a0 + a1)
    # bring th into the 2*pi window centred on the sector midpoint (valid for any width < 2*pi)
    mid = 0.5 * (a0 + a1)
    th = mid + ((th - mid + math.pi) % (2 * math.pi)) - math.pi
    if th < alo:
        th = alo
    elif th > ahi:
        th = ahi
    return r * math.cos(th), r * math.sin(th)


def relax_cell_numpy(P, C, bounds, iters=40, k=1.0, spring=0.02, step=0.5, cool=0.97):
    """P: (n,2) positions, C: (n,2) spring targets, bounds: per-node (r_lo, r_hi, a0, a1)."""
    n = P.shape[0]
    two = 2.0 * S_MIN
    for _ in range(iters):
        D = P[:, None, :] - P[None, :, :]
        d = np.sqrt((D * D).sum(axis=2)) + 1e-9
        np.fill_diagonal(d, 1e9)
        f = np.where(d < two, k * (two - d) / d, 0.0)
        F = (f[:, :, None] * D).sum(axis=1)
        F += spring * (C - P)
        P = P + step * F
        step *= cool
        for i in range(n):
            r_lo, r_hi, a0, a1 = bounds[i]
            P[i, 0], P[i, 1] = polar_clamp(P[i, 0], P[i, 1], r_lo, r_hi, a0, a1, 1.5)
    return P


def relax_cell_python(P, C, bounds, iters=40, k=1.0, spring=0.02, step=0.5, cool=0.97):
    n = len(P)
    two = 2.0 * S_MIN
    cell = two
    for _ in range(iters):
        grid = collections.defaultdict(list)
        for i, (x, y) in enumerate(P):
            grid[(int(math.floor(x / cell)), int(math.floor(y / cell)))].append(i)
        F = [[0.0, 0.0] for _ in range(n)]
        for (gx, gy), members in grid.items():
            for i in members:
                xi, yi = P[i]
                for dx in (-1, 0, 1):
                    for dy in (-1, 0, 1):
                        for j in grid.get((gx + dx, gy + dy), ()):
                            if j == i:
                                continue
                            ddx, ddy = xi - P[j][0], yi - P[j][1]
                            d = math.hypot(ddx, ddy) + 1e-9
                            if d < two:
                                f = k * (two - d) / d
                                F[i][0] += f * ddx
                                F[i][1] += f * ddy
        for i in range(n):
            F[i][0] += spring * (C[i][0] - P[i][0])
            F[i][1] += spring * (C[i][1] - P[i][1])
            x, y = P[i][0] + step * F[i][0], P[i][1] + step * F[i][1]
            r_lo, r_hi, a0, a1 = bounds[i]
            P[i] = list(polar_clamp(x, y, r_lo, r_hi, a0, a1, 1.5))
        step *= cool
    return P


def stage9_layout(A):
    st = {}
    A.report["stage9"] = st
    module_topo_order(A)
    # ---- rings
    depth_counts = collections.Counter(dc.depth for dc in A.decls if dc.depth != NONE_U8)
    max_depth = max(depth_counts) if depth_counts else 0
    rings = compute_rings(depth_counts, max_depth)
    A.rings = rings
    A.max_depth = max_depth
    for dc in A.decls:
        dc.ring = 0 if dc.depth == NONE_U8 else dc.depth
    st["rings"] = [round(r, 2) for r in rings]
    st["minRingWidth"] = round(min((rings[i + 1] - rings[i] for i in range(len(rings) - 1)), default=0), 3)
    # ---- angular sectors: regions ∝ sqrt(count) with gutters, clusters inside, modules inside (topo order)
    R = len(A.regions)
    reg_count = collections.Counter(dc.region for dc in A.decls)
    clu_count = collections.Counter(dc.cluster for dc in A.decls)
    sq = [math.sqrt(reg_count.get(i, 0)) for i in range(R)]
    total_sq = sum(sq) or 1.0
    avail = 2 * math.pi - R * GUTTER_REGION
    ang = START_ANGLE
    A.region_ang = []
    A.cluster_ang = [None] * len(A.cluster_ids)
    mods_by_cluster = collections.defaultdict(list)
    for m in sorted(A.modules, key=lambda m: (A.modules[m].topo, m)):
        mods_by_cluster[A.modules[m].cluster].append(m)
    for ri in range(R):
        w = avail * sq[ri] / total_sq
        a0, a1 = ang, ang + w
        A.region_ang.append((a0, a1))
        clus = [ci for ci, r in enumerate(A.cluster_region) if r == ri]
        csq = [math.sqrt(clu_count.get(ci, 0)) for ci in clus]
        nonempty = sum(1 for s in csq if s > 0)
        cavail = max(0.0, w - max(0, nonempty - 1) * GUTTER_CLUSTER)
        ctot = sum(csq) or 1.0
        ca = a0
        for ci, s in zip(clus, csq):
            cw = cavail * s / ctot if s > 0 else 0.0
            c0, c1 = ca, ca + cw
            A.cluster_ang[ci] = (c0, c1)
            # modules ∝ sqrt(count) inside the cluster, in topo order
            mods = mods_by_cluster.get(ci, [])
            msq = [math.sqrt(len(A.modules[m].decls)) for m in mods]
            mtot = sum(msq) or 1.0
            ma = c0
            for m, ms in zip(mods, msq):
                mw = cw * ms / mtot
                A.modules[m].a0, A.modules[m].a1 = ma, ma + mw
                ma += mw
            ca = c1 + (GUTTER_CLUSTER if s > 0 else 0.0)
        ang = a1 + GUTTER_REGION
    st["regionAngles"] = [[A.regions[i]["id"], round(math.degrees(a1 - a0), 2), reg_count.get(i, 0)]
                          for i, (a0, a1) in enumerate(A.region_ang)]
    # ---- initial placement per (module, ring), then relax per (cluster, ring) cell
    cells = collections.defaultdict(list)     # (cluster, ring) -> [Decl]
    for dc in A.decls:
        cells[(dc.cluster, dc.ring)].append(dc)
    n_cells = 0
    largest = 0
    disp_cell_sum = 0.0
    for (ci, d), members in sorted(cells.items()):
        r_lo, r_hi = rings[d], rings[d + 1]
        band = r_hi - r_lo
        by_mod = collections.defaultdict(list)
        for dc in members:
            by_mod[dc.module].append(dc)
        P, C, B = [], [], []
        idxs = []
        c0, c1 = A.cluster_ang[ci]
        for m in sorted(by_mod, key=lambda m: (A.modules[m].topo, m)):
            group = sorted(by_mod[m], key=lambda x: (x.line, x.name))
            M = A.modules[m]
            ma, mb = M.a0, M.a1
            n = len(group)
            r_mid = 0.5 * (r_lo + r_hi)
            arc = max(1e-6, r_mid * (mb - ma))
            rows = 1 if n * S_MIN <= arc else int(math.ceil(n * S_MIN / arc))
            rows = max(1, min(rows, max(1, int(band // S_MIN))))
            per_row = int(math.ceil(n / rows))
            tm = 0.5 * (ma + mb)
            for i, dc in enumerate(group):
                row, col = i % rows, i // rows
                th = ma + (mb - ma) * (col + 0.5 + (0.25 if row % 2 else 0.0)) / per_row
                th = min(max(th, ma), mb)
                rr = r_lo + band * (row + 0.5) / rows
                seed = zlib.crc32(dc.name.encode()) / 0xFFFFFFFF
                rr += (seed - 0.5) * min(1.0, band * 0.1)
                P.append([rr * math.cos(th), rr * math.sin(th)])
                C.append([r_mid * math.cos(tm), r_mid * math.sin(tm)])
                B.append((r_lo, r_hi, c0, c1))
                idxs.append(dc)
        n_cells += 1
        largest = max(largest, len(P))
        P0 = [list(q) for q in P]
        if len(P) > 1:
            if A.numpy_used:
                Pn = relax_cell_numpy(np.array(P, dtype=np.float64), np.array(C, dtype=np.float64), B)
                P = Pn.tolist()
            else:
                P = relax_cell_python(P, C, B)
        for dc, (x, y), (x0, y0) in zip(idxs, P, P0):
            dc.r, dc.theta = math.hypot(x, y), math.atan2(y, x)
            disp_cell_sum += math.hypot(x - x0, y - y0)
    st["cells"] = n_cells
    st["largestCell"] = largest
    st["meanCellRelaxDisplacement"] = round(disp_cell_sum / max(1, len(A.decls)), 3)
    # ---- global de-overlap (8 iters, grid bucket 8), re-clamped to the own cell
    pos = {dc.idx: [dc.r * math.cos(dc.theta), dc.r * math.sin(dc.theta)] for dc in A.decls}
    thresh = 1.5 * S_MIN
    bucket = 8.0
    moved_last = 0
    for _ in range(8):
        grid = collections.defaultdict(list)
        for i, (x, y) in pos.items():
            grid[(int(math.floor(x / bucket)), int(math.floor(y / bucket)))].append(i)
        disp = collections.defaultdict(lambda: [0.0, 0.0])
        for (gx, gy), members in grid.items():
            for i in members:
                xi, yi = pos[i]
                for dx in (0, 1):
                    for dy in (-1, 0, 1):
                        if dx == 0 and dy < 0:
                            continue
                        for j in grid.get((gx + dx, gy + dy), ()):
                            if (dx == 0 and dy == 0 and j <= i):
                                continue
                            ddx, ddy = xi - pos[j][0], yi - pos[j][1]
                            d = math.hypot(ddx, ddy)
                            if d < thresh:
                                if d < 1e-9:
                                    ddx, ddy, d = 1e-3, 0.0, 1e-3
                                push = 0.5 * (thresh - d) / d
                                disp[i][0] += ddx * push
                                disp[i][1] += ddy * push
                                disp[j][0] -= ddx * push
                                disp[j][1] -= ddy * push
        moved_last = len(disp)
        for i, (ddx, ddy) in disp.items():
            dc = A.decls[i]
            x, y = pos[i][0] + ddx, pos[i][1] + ddy
            c0, c1 = A.cluster_ang[dc.cluster]
            pos[i] = list(polar_clamp(x, y, rings[dc.ring], rings[dc.ring + 1], c0, c1, 1.5))
        if not disp:
            break
    disp_glob = 0.0
    for dc in A.decls:
        x, y = pos[dc.idx]
        disp_glob += math.hypot(x - dc.r * math.cos(dc.theta), y - dc.r * math.sin(dc.theta))
        dc.r, dc.theta = math.hypot(x, y), math.atan2(y, x)
    st["meanGlobalDeoverlapDisplacement"] = round(disp_glob / max(1, len(A.decls)), 3)
    st["globalOverlapsLastIter"] = moved_last
    # residual pair statistics (soft: < 1.5 s_min, hard: < s_min) after the de-overlap pass
    soft = hard = 0
    grid = collections.defaultdict(list)
    for i, (x, y) in pos.items():
        grid[(int(math.floor(x / bucket)), int(math.floor(y / bucket)))].append(i)
    for (gx, gy), members in grid.items():
        for i in members:
            xi, yi = pos[i]
            for dx in (0, 1):
                for dy in (-1, 0, 1):
                    if dx == 0 and dy < 0:
                        continue
                    for j in grid.get((gx + dx, gy + dy), ()):
                        if dx == 0 and dy == 0 and j <= i:
                            continue
                        d = math.hypot(xi - pos[j][0], yi - pos[j][1])
                        if d < thresh:
                            soft += 1
                            if d < S_MIN:
                                hard += 1
    st["residualPairsUnderSoftSpacing"] = soft
    st["residualPairsUnderHardSpacing"] = hard
    # ---- module centroids
    for m, M in A.modules.items():
        if M.decls:
            sx = sum(dc.r * math.cos(dc.theta) for dc in M.decls) / len(M.decls)
            sy = sum(dc.r * math.sin(dc.theta) for dc in M.decls) / len(M.decls)
            M.r, M.theta = math.hypot(sx, sy), math.atan2(sy, sx)
        else:
            M.r, M.theta = 0.5 * (R_MIN + R_MAX), 0.5 * (M.a0 + M.a1)
    # ---- bedrock stars: usage-weighted circular mean of citing decls, r = 25 + 60(1 - Rbar), then repel, r <= 85
    star_pos = {}
    star_wsum = collections.defaultdict(lambda: [0.0, 0.0, 0.0])
    plate_wsum = collections.defaultdict(lambda: [0.0, 0.0, 0.0])
    star_set = {c for c, _ in A.stars}
    plate_ns = set(p for p, _ in A.plates)
    for di, cnt in A.ext_by_decl.items():
        dc = A.decls[di]
        cs, sn = math.cos(dc.theta), math.sin(dc.theta)
        for c, w in cnt.items():
            if c in star_set:
                acc = star_wsum[c]
                acc[0] += w * cs
                acc[1] += w * sn
                acc[2] += w
        for p in A.decl_plates.get(di, ()):
            acc = plate_wsum[p]
            acc[0] += cs
            acc[1] += sn
            acc[2] += 1
    SP, SB = [], []
    star_names = [c for c, _ in A.stars]
    for c in star_names:
        C_, S_, W_ = star_wsum.get(c, [0.0, 0.0, 0.0])
        if W_ > 0:
            rbar = math.hypot(C_, S_) / W_
            th = math.atan2(S_, C_)
        else:
            rbar, th = 0.0, 0.0
        # The plan writes `r = 25 + 60*(1 - Rbar)` and glosses it "ubiquitous constants sit at the exact
        # centre; specialised constants face their users". Rbar (mean resultant length) is ~0 for a
        # constant cited from every direction and ~1 for one cited from a single sector, so the gloss
        # requires r to GROW with Rbar; the literal formula would put `Real` on the rim. Intent wins.
        r = min(85.0, 25.0 + 60.0 * rbar)
        SP.append([r * math.cos(th), r * math.sin(th)])
        SB.append((0.0, 85.0 + 1.5, -math.pi, 3 * math.pi))
    if len(SP) > 1:
        Cz = [[0.0, 0.0] for _ in SP]
        if A.numpy_used:
            SPn = relax_cell_numpy(np.array(SP), np.array(Cz), SB, iters=30, spring=0.0)
            SP = SPn.tolist()
        else:
            SP = relax_cell_python(SP, Cz, SB, iters=30, spring=0.0)
    for c, (x, y) in zip(star_names, SP):
        star_pos[c] = (min(85.0, math.hypot(x, y)), math.atan2(y, x))
    A.star_pos = star_pos
    plate_pos = {}
    for p, _ in A.plates:
        C_, S_, W_ = plate_wsum.get(p, [0.0, 0.0, 0.0])
        th = math.atan2(S_, C_) if W_ > 0 else 0.0
        plate_pos[p] = (float(R_PLATES), th)
    A.plate_pos = plate_pos
    st["numpy"] = A.numpy_used
    st["starRadiusRange"] = [round(min((r for r, _ in star_pos.values()), default=0), 2),
                             round(max((r for r, _ in star_pos.values()), default=0), 2)]
    A.timer.stage("9-layout")




# ================================================================ stage 10: write
# ------------------------------------------------- blueprint manifest additions (s856)
# The atlas reads like an engineering drawing: the drawing has to carry its own
# text. These four builders lift prose the repo already owns — the SPA's curated
# pathways, the session revision table, the module one-liners and their literature
# lines, and up to eight detail callouts — into the manifest, where the client can
# read them at band 0 without fetching a shard.

_PW_HEAD_RE = re.compile(r"var\s+NAMED_PATHWAYS\s*=\s*\[")
_PW_OBJ_RE = re.compile(r"\{(.*?)\}", re.S)
_PW_STEPS_RE = re.compile(r"\bsteps\s*:\s*\[(.*?)\]", re.S)
_PW_STR_RE = re.compile(r'"((?:[^"\\]|\\.)*)"')


def extract_named_pathways(src):
    """[{id,label,description,color,steps:[<@dashboard node id>]}] from the SPA's NAMED_PATHWAYS literal.

    `dashboard/src/html/client-app.js` is the single source of truth for the seven
    curated arcs; this pipeline only reads it (modelled on graph-audit's
    extract_semantic_rules). scripts/graph-audit.py imports THIS function for its
    drift check, so the reader and the auditor cannot disagree about what the
    source says.
    """
    m = _PW_HEAD_RE.search(src or "")
    if not m:
        return []
    i = src.index("[", m.end() - 1)
    depth, end = 0, -1
    for j in range(i, len(src)):
        ch = src[j]
        if ch == "[":
            depth += 1
        elif ch == "]":
            depth -= 1
            if depth == 0:
                end = j
                break
    if end < 0:
        return []
    block = src[i:end + 1]
    out = []
    for om in _PW_OBJ_RE.finditer(block):
        body = om.group(1)

        def field(key, _b=body):
            fm = re.search(r'\b%s\s*:\s*"((?:[^"\\]|\\.)*)"' % key, _b)
            return fm.group(1) if fm else ""
        pid = field("id")
        if not pid:
            continue
        sm = _PW_STEPS_RE.search(body)
        steps = _PW_STR_RE.findall(sm.group(1)) if sm else []
        out.append({"id": pid, "label": field("label"), "description": field("description"),
                    "color": field("color"), "steps": steps})
    return out


def truncate_words(s, limit):
    """Collapse whitespace and cut to `limit` characters at a word boundary (ellipsis included)."""
    s = collapse_ws(s or "")
    if len(s) <= limit:
        return s
    cut = s[:limit - 1]
    sp = cut.rfind(" ")
    if sp >= int(limit * 0.55):
        cut = cut[:sp]
    return cut.rstrip(" ,;:.-—") + "…"


def build_pathways(A):
    """The seven curated arcs, with each @dashboard step id resolved to its module FILE.

    Ids that no longer resolve in .sorry-db are dropped (the arc keeps its order);
    consecutive duplicates collapse, because two ids can name the same file.
    """
    try:
        with open(os.path.join(ROOT, CLIENT_APP_REL), encoding="utf-8", errors="replace") as f:
            src = f.read()
    except OSError:
        log("client-app.js unreadable — the manifest carries no pathways")
        return [], {"pathways": 0, "stepsResolved": 0, "stepsDropped": 0, "sourceRead": False}
    raw = extract_named_pathways(src)
    id_to_node = {}
    for nd in (A.sorry_db.get("nodes") or []):
        if nd.get("id") and nd.get("file"):
            id_to_node[nd["id"]] = nd
    out, kept, dropped = [], 0, 0
    for p in raw:
        steps = []
        # stops carry the guided-tour narration: one entry PER RESOLVED STEP ID
        # (consecutive same-file ids stay separate stops — two chapters of prose
        # can live in one file), while `steps` keeps the deduplicated file list
        # the route polyline draws. Keys are compact (f/l/d) because the
        # manifest is fetched before the first frame (graph-audit b3 budget).
        stops = []
        for sid in p["steps"]:
            nd = id_to_node.get(sid)
            f = nd.get("file") if nd else None
            if not f:
                dropped += 1
                continue
            stops.append({"f": f, "l": collapse_ws(nd.get("label") or "") or sid,
                          "d": truncate_words(nd.get("desc") or "", 160)})
            if steps and steps[-1] == f:
                continue
            steps.append(f)
            kept += 1
        out.append({"id": p["id"], "label": p["label"], "description": p["description"],
                    "color": p["color"], "steps": steps, "stops": stops})
    return out, {"pathways": len(out), "stepsResolved": kept, "stepsDropped": dropped, "sourceRead": True}


def _journal_revision(n):
    """Fallback row for a session with no heartbeat: the journal's own first heading."""
    try:
        with open(os.path.join(ROOT, "JOURNAL", "session-%d.md" % n), encoding="utf-8", errors="replace") as f:
            text = f.read(4000)
    except OSError:
        return None
    m = re.search(r"^#\s+(.+)$", text, re.M)
    if not m:
        return None
    head = collapse_ws(m.group(1))
    head = re.sub(r"^Session\s+%d\s*[—–-]\s*" % n, "", head)
    date = ""
    dm = re.match(r"^(\d{4}-\d{2}-\d{2})\s*$", head)
    if dm:
        date, head = dm.group(1), ""
    return {"n": n, "date": date, "title": truncate_words(head, 90)}


def build_revisions(A, limit=10):
    """The engineering-drawing revision table: the last `limit` sessions, newest first."""
    hb = load_json(HEARTBEATS_REL) or {}
    rows = {}
    for e in (hb.get("entries") or []):
        try:
            n = int(str(e.get("session") or "").strip())
        except ValueError:
            continue
        if n in rows:          # entries are newest-first: keep that session's latest heartbeat
            continue
        rows[n] = {"n": n, "date": (e.get("date") or "")[:10], "title": truncate_words(e.get("title") or "", 90)}
    nums = set(rows)
    if A.session_max:
        nums.add(int(A.session_max))
    out = []
    for n in sorted(nums, reverse=True):
        row = rows.get(n) or _journal_revision(n)
        if row is None:
            continue
        out.append(row)
        if len(out) >= limit:
            break
    return out


def label_rank(dc):
    """The client's own label-rank formula (dashboard/src/atlas/labels.js:79-80), computed pipeline-side.

    Reusing it means a callout letter lands on a declaration the label layer would also have
    chosen to name: `capstone` = nothing depends on it and it sits deep above the bedrock, which
    is what a summit looks like — fan-in alone picks helper lemmas, never the headline theorem.
    """
    fan = dc.fan_in
    d = dc.depth if dc.depth != NONE_U8 else None
    capstone = 1 if (fan == 0 and d is not None and d >= 20) else 0
    milestone = 1 if (dc.flags & FLAG["MILESTONE_FILE"]) else 0
    return (2.0 * math.log2(1 + fan) + 6.0 * milestone + 8.0 * capstone
            + 5.0 * (1 if dc.status == STATUS["SORRY_OPEN"] else 0)
            + 3.0 * (1 if dc.status == STATUS["AXIOM"] else 0)
            + (1.0 if (d is not None and d >= 27) else 0))


def build_callouts(A, decls_sorted, mods_sorted, pathways, inv_status, display, limit=8):
    """Up to `limit` circled-letter detail callouts (A..H) for the drawing's landmarks.

    Candidates: every milestone-flagged module, plus the module each curated pathway
    ends in. Each contributes its top-ranked public theorem-like declaration under the
    client's own label rank (any kind only if the module has no theorem); the picks are
    then spread one-per-continent while that is possible and filled by rank. `name` is
    the DISPLAY name written into the string table, so the client can resolve it through
    atlas.byName.
    """
    by_file = {M.file: M for M in mods_sorted}
    cand_mods = [M for M in mods_sorted if M.milestone]
    seen = {M.mi for M in cand_mods}
    for p in pathways:
        if not p["steps"]:
            continue
        M = by_file.get(p["steps"][-1])
        if M is not None and M.mi not in seen:
            cand_mods.append(M)
            seen.add(M.mi)
    best = {}
    for dc in decls_sorted:
        if dc.mi not in seen or dc.private or is_check_name(dc.name):
            continue
        key = (1 if dc.kind in THEOREM_LIKE else 0, round(label_rank(dc), 4), dc.fan_in, -len(dc.name))
        cur = best.get(dc.mi)
        if cur is None or key > cur[0]:
            best[dc.mi] = (key, dc)
    ranked = sorted((v[1] for v in best.values()), key=lambda d: (-label_rank(d), -d.fan_in, d.name))
    picked, used_regions = [], set()
    for dc in ranked:
        if len(picked) >= limit:
            break
        if dc.region in used_regions:
            continue
        picked.append(dc)
        used_regions.add(dc.region)
    if len(picked) < limit:
        for dc in ranked:
            if len(picked) >= limit:
                break
            if dc not in picked:
                picked.append(dc)
    picked.sort(key=lambda d: (-label_rank(d), -d.fan_in, d.name))
    out = []
    for k, dc in enumerate(picked[:limit]):
        out.append({"letter": chr(ord("A") + k), "name": display.get(dc.idx, dc.name), "module": dc.module,
                    "statement": truncate_words(dc.sig, 160), "status": inv_status[dc.status]})
    return out


def stage10_write(A, regions_json):
    args = A.args
    out = args.out
    os.makedirs(out, exist_ok=True)
    st = {}
    A.report["stage10"] = st
    # ---- final ordering: regions (curated) -> clusters -> modules (topo) -> decls (line)
    R = len(A.regions)
    C = len(A.cluster_ids)
    mods_sorted = sorted(A.modules.values(), key=lambda M: (M.region, M.cluster, M.topo, M.name))
    for mi, M in enumerate(mods_sorted):
        M.mi = mi
    decls_sorted = []
    for M in mods_sorted:
        for dc in sorted(M.decls, key=lambda d: (d.line, d.name)):
            decls_sorted.append(dc)
    old_to_new = {dc.idx: i for i, dc in enumerate(decls_sorted)}
    for dc in decls_sorted:
        dc.mi = A.modules[dc.module].mi
    n_decl = len(decls_sorted)
    n_star, n_plate = len(A.stars), len(A.plates)
    N = n_decl + n_star + n_plate
    if N >= NONE_U16:
        log("HARD FAIL: %d nodes exceed the u16 node index space" % N)
        sys.exit(1)
    star_idx = {c: n_decl + i for i, (c, _) in enumerate(A.stars)}
    plate_idx = {p: n_decl + n_star + i for i, (p, _) in enumerate(A.plates)}
    stt = AF.StringTable()
    # NAME must be unique (client byName map, focus=d:<name> URLs). Private declarations in two files can
    # share a normalised name; those keep Lean's own mangled `_private.<Module>.0.<name>` (the true full
    # name) — the PRIVATE flag lets the client display the short form.
    name_count = collections.Counter(dc.name for dc in decls_sorted)
    display = {}
    for dc in decls_sorted:
        if name_count[dc.name] > 1 and dc.private:
            display[dc.idx] = "_private.%s.0.%s" % (dc.module, dc.name)
        else:
            display[dc.idx] = dc.name
    st["privateNamesMangledForUniqueness"] = sum(1 for dc in decls_sorted if display[dc.idx] != dc.name)
    # ---- node sections
    POLR, DPTH, HGHT, REGN, CLUS, MODL, KINDs, STAT, TRST, FLG = [], [], [], [], [], [], [], [], [], []
    LOC, FANI, FANO, BRTH, PROV, LINE, NAME = [], [], [], [], [], [], []
    inv_kind = KIND_CODE_TO_ENUM
    for dc in decls_sorted:
        POLR += list(AF.quant_polar(dc.r, dc.theta))
        DPTH.append(min(254, dc.depth) if dc.depth != NONE_U8 else NONE_U8)
        HGHT.append(min(254, dc.height))
        REGN.append(dc.region)
        CLUS.append(dc.cluster)
        MODL.append(dc.mi)
        KINDs.append(KIND[inv_kind[dc.kind]])
        STAT.append(dc.status)
        TRST.append(dc.trust)
        FLG.append(dc.flags & 0xFF)
        LOC.append(min(65535, dc.loc))
        FANI.append(min(65535, dc.fan_in))
        FANO.append(min(65535, dc.fan_out))
        BRTH.append(min(65535, dc.birth))
        PROV.append(min(65535, dc.prov))
        LINE.append(min(65535, dc.line))
        NAME.append(stt.add(display[dc.idx]))
    for c, uses in A.stars:
        r, th = A.star_pos.get(c, (60.0, 0.0))
        POLR += list(AF.quant_polar(r, th))
        DPTH.append(NONE_U8); HGHT.append(NONE_U8); REGN.append(NONE_U8); CLUS.append(NONE_U16); MODL.append(NONE_U16)
        KINDs.append(KIND["star"]); STAT.append(STATUS["BEDROCK_STAR"]); TRST.append(TRUST["KERNEL_PURE"]); FLG.append(0)
        LOC.append(0); FANI.append(min(65535, A.star_citers.get(c, 0))); FANO.append(0)
        BRTH.append(0); PROV.append(0); LINE.append(0); NAME.append(stt.add(c))
    for p, uses in A.plates:
        r, th = A.plate_pos.get(p, (float(R_PLATES), 0.0))
        POLR += list(AF.quant_polar(r, th))
        DPTH.append(NONE_U8); HGHT.append(NONE_U8); REGN.append(NONE_U8); CLUS.append(NONE_U16); MODL.append(NONE_U16)
        KINDs.append(KIND["plate"]); STAT.append(STATUS["BEDROCK_PLATE"]); TRST.append(TRUST["KERNEL_PURE"]); FLG.append(0)
        LOC.append(0); FANI.append(min(65535, uses)); FANO.append(0)
        BRTH.append(0); PROV.append(0); LINE.append(0); NAME.append(stt.add(p))
    # ---- edges CSR (renumbered), module edges aggregated
    out_new = [[] for _ in range(N)]
    mod_edges = collections.Counter()
    for s, t in A.edges:
        ns_, nt_ = old_to_new[s], old_to_new[t]
        out_new[ns_].append(nt_)
        ms, mt = decls_sorted[ns_].mi, decls_sorted[nt_].mi
        if ms != mt:
            mod_edges[(ms, mt)] += 1
    EOFF, ETGT = [0], []
    for i in range(N):
        row = sorted(set(out_new[i]))
        ETGT += row
        EOFF.append(len(ETGT))
    SOFF, STGT = [0], []
    for i in range(N):
        if i < n_decl:
            dc = decls_sorted[i]
            tg = [star_idx[c] for c in A.decl_stars.get(dc.idx, ())]
            tg += [plate_idx[p] for p in A.decl_plates.get(dc.idx, ()) if p in plate_idx]
            STGT += sorted(set(tg))
        SOFF.append(len(STGT))
    # ---- modules
    M_ = len(mods_sorted)
    MNAM = [stt.add(M.name) for M in mods_sorted]
    MFIL = [stt.add(M.file) for M in mods_sorted]
    MREG = [M.region for M in mods_sorted]
    MCLU = [M.cluster for M in mods_sorted]
    MPOS = []
    for M in mods_sorted:
        MPOS += list(AF.quant_polar(M.r, M.theta))
    MCNT = [min(65535, len(M.decls)) for M in mods_sorted]
    MTIR = [M.tier for M in mods_sorted]
    MPHS = [M.phase if M.phase is not None else NONE_U8 for M in mods_sorted]
    MBRT = [min(65535, M.birth) for M in mods_sorted]
    MLST = [min(65535, M.last) for M in mods_sorted]
    MOFF = [0]
    for M in mods_sorted:
        MOFF.append(MOFF[-1] + len(M.decls))
    MEOF, METG, MEWT = [0], [], []
    for mi in range(M_):
        row = sorted((mt, w) for (ms, mt), w in mod_edges.items() if ms == mi)
        for mt, w in row:
            METG.append(mt)
            MEWT.append(min(65535, w))
        MEOF.append(len(METG))
    # ---- clusters / regions
    CNAM = [stt.add(c) for c in A.cluster_ids]
    CREG = list(A.cluster_region)
    CANG = []
    for ci in range(C):
        a0, a1 = A.cluster_ang[ci] or (0.0, 0.0)
        CANG += [a0, a1]
    ccount = collections.Counter(dc.cluster for dc in decls_sorted)
    CCNT = [min(65535, ccount.get(ci, 0)) for ci in range(C)]
    COFF = [0]
    for ci in range(C):
        COFF.append(COFF[-1] + sum(1 for M in mods_sorted if M.cluster == ci))
    RNAM = [stt.add(r["name"]) for r in A.regions]
    RSLG = [stt.add(r["id"]) for r in A.regions]
    RGLS = [stt.add(r.get("gloss", "")) for r in A.regions]
    RANG = []
    for a0, a1 in A.region_ang:
        RANG += [a0, a1]
    rcount = collections.Counter(dc.region for dc in decls_sorted)
    RCNT = [min(65535, rcount.get(ri, 0)) for ri in range(R)]
    ROFF = [0]
    for ri in range(R):
        ROFF.append(ROFF[-1] + sum(1 for c in A.cluster_region if c == ri))
    strb, stro = stt.encode()
    w = AF.AtlasWriter()
    w.add("POLR", "u16", 2, POLR); w.add("DPTH", "u8", 1, DPTH); w.add("HGHT", "u8", 1, HGHT)
    w.add("REGN", "u8", 1, REGN); w.add("CLUS", "u16", 1, CLUS); w.add("MODL", "u16", 1, MODL)
    w.add("KIND", "u8", 1, KINDs); w.add("STAT", "u8", 1, STAT); w.add("TRST", "u8", 1, TRST); w.add("FLAG", "u8", 1, FLG)
    w.add("LOC", "u16", 1, LOC); w.add("FANI", "u16", 1, FANI); w.add("FANO", "u16", 1, FANO)
    w.add("BRTH", "u16", 1, BRTH); w.add("PROV", "u16", 1, PROV); w.add("LINE", "u16", 1, LINE); w.add("NAME", "u32", 1, NAME)
    w.add("EOFF", "u32", 1, EOFF); w.add("ETGT", "u16", 1, ETGT); w.add("SOFF", "u32", 1, SOFF); w.add("STGT", "u16", 1, STGT)
    w.add("MNAM", "u32", 1, MNAM); w.add("MFIL", "u32", 1, MFIL); w.add("MREG", "u8", 1, MREG); w.add("MCLU", "u16", 1, MCLU)
    w.add("MPOS", "u16", 2, MPOS); w.add("MCNT", "u16", 1, MCNT); w.add("MTIR", "u8", 1, MTIR); w.add("MPHS", "u8", 1, MPHS)
    w.add("MBRT", "u16", 1, MBRT); w.add("MLST", "u16", 1, MLST); w.add("MOFF", "u32", 1, MOFF)
    w.add("MEOF", "u32", 1, MEOF); w.add("METG", "u16", 1, METG); w.add("MEWT", "u16", 1, MEWT)
    w.add("CNAM", "u32", 1, CNAM); w.add("CREG", "u8", 1, CREG); w.add("CANG", "f32", 2, CANG); w.add("CCNT", "u16", 1, CCNT); w.add("COFF", "u16", 1, COFF)
    w.add("RNAM", "u32", 1, RNAM); w.add("RSLG", "u32", 1, RSLG); w.add("RGLS", "u32", 1, RGLS); w.add("RANG", "f32", 2, RANG); w.add("RCNT", "u16", 1, RCNT); w.add("ROFF", "u16", 1, ROFF)
    w.add("RING", "f32", 1, A.rings)
    w.add_bytes("STRB", strb); w.add("STRO", "u32", 1, stro)
    blob = w.finish()
    h = w.hash
    gz = gzip.compress(blob, compresslevel=9, mtime=0)
    st["binBytes"] = len(blob)
    st["binGzBytes"] = len(gz)
    st["strings"] = len(stt)
    st["stringBytes"] = len(strb)
    if len(gz) > GZ_BUDGET:
        log("HARD FAIL: atlas bin.gz is %d bytes (> %d budget)" % (len(gz), GZ_BUDGET))
        sys.exit(1)
    # remove previous artefacts with other hashes (keep the dir tidy; deploy uploads by manifest)
    for fn in os.listdir(out):
        if (fn.startswith("atlas-") or fn.startswith("detail-")) and h not in fn:
            try:
                os.remove(os.path.join(out, fn))
            except OSError:
                pass
    with open(os.path.join(out, "atlas-%s.bin" % h), "wb") as f:
        f.write(blob)
    with open(os.path.join(out, "atlas-%s.bin.gz" % h), "wb") as f:
        f.write(gz)
    # ---- detail shards (one per region)
    inv_status = {v: k for k, v in STATUS.items()}
    name_to_new = {dc.name: i for i, dc in enumerate(decls_sorted)}
    carriers = A.census_carriers
    shard_bytes = []
    detail = []
    for ri in range(R):
        nodes = {}
        for i, dc in enumerate(decls_sorted):
            if dc.region != ri:
                continue
            # (M0, blueprint pass) "src" dropped: ~430 KB across shards, zero
            # client readers — inspect derives file:line from MFIL + LINE.
            e = {"sig": dc.sig, "trunc": bool(dc.trunc), "doc": dc.doc,
                 "closure": list(dc.closure), "marks": list(dc.marks)}
            if dc.kind == "x":
                cs = []
                for cname in (carriers.get(dc.name) or []):
                    j = name_to_new.get(norm_name(cname))
                    if j is not None:
                        cs.append(j)
                # private axioms are keyed by their mangled name in the census
                if not cs:
                    for k, lst in carriers.items():
                        if norm_name(k) == dc.name:
                            cs = [name_to_new[norm_name(x)] for x in lst if norm_name(x) in name_to_new]
                            break
                e["carriers"] = sorted(set(cs))
            if dc.sorry is not None:
                rec = dc.sorry
                e["sorry"] = {"kind": rec.get("proof_kind") or "", "status": rec.get("status") or "",
                              "attempts": [[int(a.get("session") or 0), a.get("result") or ""]
                                           for a in (rec.get("attempt_history") or []) if a.get("session")]}
            nodes[str(i)] = e
        modules = {}
        for M in mods_sorted:
            if M.region != ri:
                continue
            modules[str(M.mi)] = {"label": M.label, "desc": M.desc, "ref": M.ref, "plain": M.plain, "plainConf": M.plain_conf,
                                  "plainBreaks": M.plain_breaks, "phase": (M.phase if M.phase != NONE_U8 else None),
                                  "tier": (M.tier if M.tier != NONE_U8 else None), "prov": M.prov,
                                  "milestone": M.milestone}
        shard = {"schema": "proof-atlas-detail-v1", "hash": h, "region": ri, "nodes": nodes, "modules": modules}
        fn = "detail-%s-d%d.json" % (h, ri)
        data = json.dumps(shard, ensure_ascii=False, separators=(",", ":"), sort_keys=True).encode("utf-8")
        with open(os.path.join(out, fn), "wb") as f:
            f.write(data)
        shard_bytes.append(len(data))
        detail.append({"shard": "d%d" % ri, "url": "/api/atlas/detail/%s/d%d" % (h, ri), "bytes": len(data), "region": ri})
    st["detailBytes"] = shard_bytes
    st["detailBytesTotal"] = sum(shard_bytes)
    # ---- blueprint text (s856): curated pathways, the revision table, detail callouts
    pathways, pw_stats = build_pathways(A)
    revisions = build_revisions(A)
    callouts = build_callouts(A, decls_sorted, mods_sorted, pathways, inv_status, display)
    st["pathwayStats"] = pw_stats
    st["pathwayCount"] = len(pathways)
    st["revisionCount"] = len(revisions)
    st["calloutCount"] = len(callouts)
    # ---- report + manifest
    A.timer.stage("10-write")
    A.timer.total()
    counts = {"nodes": N, "decls": n_decl, "stars": n_star, "plates": n_plate, "modules": M_, "clusters": C,
              "regions": R, "edges": len(ETGT), "starEdges": len(STGT), "maxDepth": A.max_depth,
              "moduleEdges": len(METG)}
    st_hist = A.report["stage6"]["statusHistogram"]
    region_rows = []
    for ri, reg in enumerate(A.regions):
        th_like = [dc for dc in decls_sorted if dc.region == ri and dc.kind in THEOREM_LIKE]
        pure = sum(1 for dc in th_like if dc.status == STATUS["KERNEL_PURE"])
        region_rows.append({"id": ri, "slug": reg["id"], "name": reg["name"], "gloss": reg.get("gloss", ""),
                            # authored continent paragraph (scripts/atlas-regions.json) — the Book chapter
                            # intro and the band-0 margin text; "" when the region file has none
                            "chapter": collapse_ws(reg.get("chapter", "")),
                            "count": rcount.get(ri, 0), "theoremLike": len(th_like),
                            "pctKernelPure": round(100.0 * pure / len(th_like), 1) if th_like else 0.0,
                            "angle": [round(A.region_ang[ri][0], 5), round(A.region_ang[ri][1], 5)]})
    A.report["regions"] = region_rows
    A.report["counts"] = counts
    A.report["numpy"] = A.numpy_used
    A.report["hash"] = h
    A.report["bytes"] = {"bin": len(blob), "binGz": len(gz), "detail": shard_bytes}
    summary = {
        "hash": h, "counts": counts, "joinRate": A.report.get("joinRate"), "joinRateLine": A.report["stage3"]["joinRateLine"],
        "orphanTargetRate": A.report.get("orphanTargetRate"), "catchAllFiles": A.report.get("catchAllFiles", []),
        "sccNontrivial": A.report.get("sccNontrivial"), "statusHistogram": st_hist,
        "trustHistogram": A.report["stage6"]["trustHistogram"], "kindHistogram": A.report["stage3"]["kindHistogram"],
        "docstringCoverage": A.report["stage7"]["docstringCoverage"], "signatureCoverage": A.report["stage7"]["signatureCoverage"],
        "modulePlainCoverage": A.report["stage7"]["modulePlainCoverage"],
        "birthUnknown": A.report["stage8"]["birthUnknown"], "birthInterpolated": A.report["stage8"]["birthInterpolated"],
        "pathwayCount": len(pathways), "calloutCount": len(callouts), "revisionCount": len(revisions),
        "staleIleans": A.stale, "missingIleans": A.missing, "numpy": A.numpy_used,
        "elapsedTotal": A.report["elapsed"].get("total"),
    }
    A.report["summary"] = summary
    census = A.report["stage6"]
    bedrock_cfg = regions_json.get("bedrock", {})
    lake = load_json("lake-manifest.json") or {}
    mathlib_rev = None
    for pkg in lake.get("packages", []):
        if pkg.get("name") == "mathlib":
            mathlib_rev = pkg.get("rev")
    manifest = {
        "schema": AF.MANIFEST_SCHEMA, "version": AF.VERSION, "generated": now_iso(), "hash": h,
        "bin": {"url": "/api/atlas/bin/" + h, "bytes": len(blob), "gzBytes": len(gz)},
        "counts": counts, "sessionMax": A.session_max, "world": WORLD,
        "enums": {"status": STATUS, "kind": KIND, "trust": TRUST, "flags": FLAG,
                  "plates": [p for p, _ in A.plates]},
        "regions": [{k: v for k, v in r.items() if k != "angle"} for r in region_rows],
        # plain-language module labels (the file's @dashboard label) in module-index
        # order, so band-1 labels can read plainly before any detail shard loads
        "moduleLabels": [(M.label or "") for M in mods_sorted],
        # blueprint text, all module-index aligned with moduleLabels and all optional:
        # a client reading an older manifest must simply draw nothing.
        "moduleDescs": [truncate_words(M.desc, 90) for M in mods_sorted],
        # the literature line, capped for the drawing; the shard carries every module's full
        # citation list (some run to several hundred characters) for the long-form reader
        "moduleRefs": [truncate_words(M.ref, 120) for M in mods_sorted],
        "callouts": callouts,
        "revisions": revisions,
        "pathways": pathways,
        "bedrock": {"name": bedrock_cfg.get("name", ""), "gloss": bedrock_cfg.get("gloss", ""),
                    "chapter": collapse_ws(bedrock_cfg.get("chapter", ""))},
        "detail": detail,
        "sources": {"ileanMaxMtime": A.report["stage1"]["ileanMaxMtime"],
                    "declIndexGenerated": (A.decl_index or {}).get("generated"),
                    "sorryDbGenerated": (A.sorry_db or {}).get("generated"),
                    "censusGenerated": census.get("censusGenerated"),
                    "signatureRegistryGenerated": A.report["stage7"].get("signatureRegistryGenerated"),
                    "mathlibRev": mathlib_rev, "sessionNumber": A.session_max,
                    "gitHead": A.report["stage1"].get("gitHead"), "scriptVersion": __version__},
        "report": summary,
    }
    with open(os.path.join(out, "manifest.json"), "w", encoding="utf-8") as f:
        json.dump(manifest, f, indent=1, sort_keys=True, ensure_ascii=False)
    st["manifestBytes"] = os.path.getsize(os.path.join(out, "manifest.json"))
    A.report["bytes"]["manifest"] = st["manifestBytes"]
    write_report(A)
    with open(os.path.join(out, "kv-manifest.txt"), "w") as f:
        f.write("%s\t%s\n" % ("atlas:bin:" + h, "atlas-%s.bin.gz" % h))
        for ri in range(R):
            f.write("%s\t%s\n" % ("atlas:detail:%s:d%d" % (h, ri), "detail-%s-d%d.json" % (h, ri)))
        f.write("%s\t%s\n" % ("atlas:manifest", "manifest.json"))
    with open(os.path.join(out, "inputs.sha"), "w") as f:
        f.write(A.inputs_sha + "\n")
    A.manifest = manifest
    A.decls_sorted = decls_sorted
    return manifest


def write_report(A):
    os.makedirs(A.args.out, exist_ok=True)
    with open(os.path.join(A.args.out, "report.json"), "w", encoding="utf-8") as f:
        json.dump(A.report, f, indent=1, sort_keys=True, ensure_ascii=False)


# ================================================================ reader (self-test) + summary
def read_atlas_bin(path):
    """Minimal Python mirror of format.js parseAtlasBin (magic/version/crc/bounds)."""
    import struct
    with open(path, "rb") as f:
        buf = f.read()
    if buf[:4] != AF.MAGIC:
        raise ValueError("bad magic")
    version, header_len, count, _pad = struct.unpack_from("<HHII", buf, 4)
    if version != AF.VERSION:
        raise ValueError("bad version %d" % version)
    secs, meta = {}, {}
    fmt = {0: "B", 1: "H", 2: "I", 3: "f", 4: "h"}
    size = {0: 1, 1: 2, 2: 4, 3: 4, 4: 2}
    for i in range(count):
        o = header_len + i * AF.TABLE_ROW
        tag, dtype, cols, _p, n, off, ln, crc = struct.unpack_from("<4sBBHIIII", buf, o)
        tag = tag.rstrip(b"\0").decode()
        if off + ln > len(buf) or ln != n * cols * size[dtype] or off % size[dtype]:
            raise ValueError("bad section %s" % tag)
        data = buf[off:off + ln]
        if (zlib.crc32(data) & 0xFFFFFFFF) != crc:
            raise ValueError("crc mismatch %s" % tag)
        secs[tag] = list(struct.unpack("<%d%s" % (n * cols, fmt[dtype]), data)) if dtype != 0 else list(data)
        meta[tag] = (dtype, cols, n)
    for tag, spec in AF.SECTIONS.items():
        if spec[2] and tag not in secs:
            raise ValueError("missing section " + tag)
    return secs, meta


def print_summary(A):
    r = A.report
    s = r["summary"]
    print("Proof Atlas %s — %s" % (s["hash"], "numpy" if s["numpy"] else "pure-Python"))
    c = s["counts"]
    print("  nodes %d = decls %d + stars %d + plates %d · modules %d · clusters %d · regions %d" %
          (c["nodes"], c["decls"], c["stars"], c["plates"], c["modules"], c["clusters"], c["regions"]))
    print("  edges %d · starEdges %d · moduleEdges %d · maxDepth %d · SCC nontrivial %d" %
          (c["edges"], c["starEdges"], c["moduleEdges"], c["maxDepth"], s["sccNontrivial"]))
    print("  joinRate %.4f (line %.4f) · orphanTargetRate %.5f · catchAllFiles %d · nodes/declIndex %.4f" %
          (s["joinRate"], s["joinRateLine"], s["orphanTargetRate"], len(s["catchAllFiles"]),
           r["stage3"]["nodeCountVsDeclIndex"]))
    print("  bin %d B · gz %d B (budget %d) · manifest %d B · detail %d B in %d shards" %
          (r["bytes"]["bin"], r["bytes"]["binGz"], GZ_BUDGET, r["bytes"].get("manifest", 0),
           sum(r["bytes"]["detail"]), len(r["bytes"]["detail"])))
    pw = r["stage10"].get("pathwayStats") or {}
    print("  blueprint text: %d pathways (%d steps resolved, %d dropped) · %d callouts · %d revision rows · "
          "%d module descs · %d module refs" %
          (r["stage10"].get("pathwayCount", 0), pw.get("stepsResolved", 0), pw.get("stepsDropped", 0),
           r["stage10"].get("calloutCount", 0), r["stage10"].get("revisionCount", 0),
           sum(1 for d in (A.manifest.get("moduleDescs") or []) if d),
           sum(1 for x in (A.manifest.get("moduleRefs") or []) if x)))
    print("  status:", " ".join("%s=%d" % kv for kv in s["statusHistogram"].items()))
    print("  trust:", " ".join("%s=%d" % kv for kv in s["trustHistogram"].items()))
    print("  kind:", " ".join("%s=%d" % kv for kv in s["kindHistogram"].items()))
    print("  genuine x kernel-pure:", r["stage6"]["genuineByKernelPurity"])
    print("  coverage: doc %.3f · sig %.3f · module PLAIN %.3f · births direct %d / interpolated %d / unknown %d" %
          (s["docstringCoverage"], s["signatureCoverage"], s["modulePlainCoverage"],
           r["stage8"]["birthDirect"], s["birthInterpolated"], s["birthUnknown"]))
    print("  regions:", " · ".join("%s %d (%.0f°, %.0f%% pure)" % (x["slug"], x["count"], math.degrees(x["angle"][1] - x["angle"][0]), x["pctKernelPure"]) for x in r["regions"]))
    print("  stale ileans:", s["staleIleans"], "missing:", s["missingIleans"])
    print("  uncensused theorem-like: %d newer than census + %d outside the census root namespace" %
          (r["stage6"].get("uncensusedNewerThanCensus", 0), r["stage6"].get("uncensusedOutsideCensusRoot", 0)))
    print("  layout: %d cells (largest %d), residual pairs < %.0f wu: %d (hard < %.0f wu: %d), star r range %s" %
          (r["stage9"]["cells"], r["stage9"]["largestCell"], 1.5 * S_MIN, r["stage9"].get("residualPairsUnderSoftSpacing", -1),
           S_MIN, r["stage9"].get("residualPairsUnderHardSpacing", -1), r["stage9"]["starRadiusRange"]))
    if r.get("warnings"):
        print("  WARNINGS:", "; ".join(r["warnings"]))
    if r.get("invariantFailures"):
        print("  INVARIANT FAILURES:", "; ".join(r["invariantFailures"][:10]))
    print("  elapsed:", " ".join("%s=%.1fs" % kv for kv in r["elapsed"].items()))


def spot_check(A, names):
    inv_status = {v: k for k, v in STATUS.items()}
    inv_trust = {v: k for k, v in TRUST.items()}
    by = {dc.name: dc for dc in A.decls_sorted}
    print("  spot checks:")
    for n in names:
        dc = by.get(n)
        if dc is None:
            cands = [d for d in A.decls_sorted if d.name.endswith("." + n) or d.short == n]
            dc = cands[0] if len(cands) >= 1 else None
        if dc is None:
            print("    %s: NOT FOUND" % n)
            continue
        print("    %s: status=%s trust=%s kind=%s depth=%s height=%d region=%s cluster=%s deps=%d fanIn=%d "
              "closure=%d sorry=%s birth=%d prov=%d doc=%s sig=%s r=%.0f θ=%.0f° %s:%d" %
              (dc.name, inv_status[dc.status], inv_trust[dc.trust], KIND_CODE_TO_ENUM[dc.kind],
               dc.depth if dc.depth != NONE_U8 else "n/a", dc.height, A.regions[dc.region]["id"] if dc.region != NONE_U8 else "-",
               A.cluster_ids[dc.cluster] if dc.cluster != NONE_U16 else "-", dc.fan_out, dc.fan_in, len(dc.closure),
               dc.sorry_status or "-", dc.birth, dc.prov, "yes" if dc.doc else "no", "yes" if dc.sig else "no",
               dc.r, math.degrees(dc.theta), dc.file, dc.line))


# ================================================================ pipeline + self-test + main
def run_pipeline(args):
    A = Atlas(args)
    regions_json = load_json("scripts/atlas-regions.json")
    if not regions_json or "regions" not in regions_json:
        log("scripts/atlas-regions.json missing or malformed")
        sys.exit(1)
    stage1_freshness(A)
    write_report(A)
    stage2_parse_ileans(A)
    write_report(A)
    stage3_join(A)
    assign_taxonomy(A, regions_json)
    write_report(A)
    stage4_edges(A)
    write_report(A)
    stage5_bedrock(A, regions_json)
    stage6_semantics(A)
    write_report(A)
    stage7_text(A)
    stage8_time(A)
    write_report(A)
    stage9_layout(A)
    write_report(A)
    stage10_write(A, regions_json)
    return A


def check_invariants(A):
    """Assert the structural invariants of the written artefact (used by --self-test)."""
    out = A.args.out
    man = A.manifest
    secs, meta = read_atlas_bin(os.path.join(out, "atlas-%s.bin" % man["hash"]))
    N, nD = man["counts"]["nodes"], man["counts"]["decls"]
    fails = []

    def ok(cond, msg):
        if not cond:
            fails.append(msg)
    ok(meta["POLR"][2] == N, "POLR count = N")
    for tag, spec in AF.SECTIONS.items():
        if spec[3] == "node":
            ok(meta[tag][2] == N, "%s has N rows" % tag)
    EOFF, ETGT, SOFF, STGT = secs["EOFF"], secs["ETGT"], secs["SOFF"], secs["STGT"]
    ok(len(EOFF) == N + 1 and len(SOFF) == N + 1, "CSR offsets length N+1")
    ok(all(EOFF[i + 1] >= EOFF[i] for i in range(N)), "EOFF monotone")
    ok(EOFF[N] == len(ETGT) and SOFF[N] == len(STGT), "CSR totals")
    DPTH = secs["DPTH"]
    for i in range(N):
        row = ETGT[EOFF[i]:EOFF[i + 1]]
        ok(all(t != i for t in row), "no self loop at %d" % i)
        ok(all(t < nD for t in row), "internal targets < nDecl at %d" % i)
        ok(row == sorted(row), "row sorted at %d" % i)
        for t in row:
            if DPTH[i] != NONE_U8 and DPTH[t] != NONE_U8:
                ok(DPTH[i] >= DPTH[t], "depth(src) >= depth(tgt) at %d->%d" % (i, t))
        for j in range(SOFF[i], SOFF[i + 1]):
            ok(nD <= STGT[j] < N, "star target range at %d" % i)
        if i >= nD:
            ok(EOFF[i + 1] == EOFF[i], "bedrock rows have no internal edges")
    STAT, KINDs = secs["STAT"], secs["KIND"]
    ok(all(s <= 17 for s in STAT) and all(k <= 12 for k in KINDs), "STAT/KIND within enums")
    ok(all(STAT[i] in (STATUS["BEDROCK_STAR"], STATUS["BEDROCK_PLATE"]) for i in range(nD, N)), "bedrock statuses")
    ok(all(STAT[i] not in (STATUS["BEDROCK_STAR"], STATUS["BEDROCK_PLATE"]) for i in range(nD)), "decl statuses")
    M = meta["MNAM"][2]
    MOFF, MODL = secs["MOFF"], secs["MODL"]
    ok(len(MOFF) == M + 1 and MOFF[M] == nD, "MOFF covers decls")
    ok(all(MODL[i] == mi for mi in range(M) for i in range(MOFF[mi], MOFF[mi + 1])), "decls contiguous per module")
    R, C = meta["RNAM"][2], meta["CNAM"][2]
    ROFF, COFF = secs["ROFF"], secs["COFF"]
    ok(len(ROFF) == R + 1 and ROFF[R] == C, "ROFF covers clusters")
    ok(len(COFF) == C + 1 and COFF[C] == M, "COFF covers modules")
    CREG, MCLU, MREG = secs["CREG"], secs["MCLU"], secs["MREG"]
    ok(all(CREG[ci] == ri for ri in range(R) for ci in range(ROFF[ri], ROFF[ri + 1])), "clusters contiguous per region")
    ok(all(MCLU[mi] == ci for ci in range(C) for mi in range(COFF[ci], COFF[ci + 1])), "modules contiguous per cluster")
    ok(all(MREG[mi] == CREG[MCLU[mi]] for mi in range(M)), "module region = cluster region")
    RING = secs["RING"]
    ok(all(RING[i + 1] > RING[i] for i in range(len(RING) - 1)), "RING strictly increasing")
    ok(abs(RING[-1] - R_MAX) < 1e-2 and abs(RING[0] - R_MIN) < 1e-2, "RING spans R_MIN..R_MAX")
    ok(len(RING) == man["counts"]["maxDepth"] + 2, "RING length maxDepth+2")
    POLR, CLUS, CANG = secs["POLR"], secs["CLUS"], secs["CANG"]
    bad_ring, bad_sector = 0, 0
    for i in range(nD):
        r = POLR[2 * i] / 65535 * R_MAX
        th = POLR[2 * i + 1] / 65535 * 2 * math.pi
        d = DPTH[i] if DPTH[i] != NONE_U8 else 0
        if not (RING[d] - 0.6 <= r <= RING[d + 1] + 0.6):
            bad_ring += 1
        a0, a1 = CANG[2 * CLUS[i]], CANG[2 * CLUS[i] + 1]
        mid = 0.5 * (a0 + a1)
        t = mid + ((th - mid + math.pi) % (2 * math.pi)) - math.pi
        if not (a0 - 0.002 <= t <= a1 + 0.002):
            bad_sector += 1
    ok(bad_ring == 0, "decls inside their ring band (%d outside)" % bad_ring)
    ok(bad_sector == 0, "decls inside their cluster sector (%d outside)" % bad_sector)
    for i in range(nD, nD + man["counts"]["stars"]):
        ok(POLR[2 * i] / 65535 * R_MAX <= 85.5, "star r <= 85")
    STRB, STRO = secs["STRB"], secs["STRO"]
    ok(STRO[-1] == len(STRB), "STRO ends at STRB length")
    names = set()
    strb = bytes(STRB)
    for i in range(nD):
        s = strb[STRO[secs["NAME"][i]]:STRO[secs["NAME"][i] + 1]].decode("utf-8")
        ok(len(s) > 0, "name non-empty")
        names.add(s)
    ok(len(names) == nD, "decl names unique (%d/%d)" % (len(names), nD))
    ok(len(gzip.compress(open(os.path.join(out, "atlas-%s.bin" % man["hash"]), "rb").read())) <= GZ_BUDGET, "gz budget")
    # blueprint manifest text (s856) — every field optional for the client, but when the
    # pipeline writes one it must be well-formed
    nmod = man["counts"]["modules"]
    ok(len(man.get("moduleDescs", [])) == nmod, "moduleDescs aligned with the module index")
    ok(len(man.get("moduleRefs", [])) == nmod, "moduleRefs aligned with the module index")
    ok(all(len(d) <= 90 for d in man.get("moduleDescs", [])), "module descs capped at 90 chars")
    ok(all(len(x) <= 120 for x in man.get("moduleRefs", [])), "module refs capped at 120 chars")
    cos = man.get("callouts", [])
    ok(len(cos) <= 8, "at most 8 callouts")
    ok(len({c["letter"] for c in cos}) == len(cos), "callout letters unique")
    ok([c["letter"] for c in cos] == [chr(ord("A") + i) for i in range(len(cos))], "callout letters run A..")
    ok(all(len(c["statement"]) <= 160 for c in cos), "callout statements capped at 160 chars")
    ok(all(c["name"] in names for c in cos), "callout names resolve to declarations")
    revs = man.get("revisions", [])
    ok(len(revs) <= 10, "at most 10 revision rows")
    ok(all(revs[i]["n"] > revs[i + 1]["n"] for i in range(len(revs) - 1)), "revision rows newest first")
    pws = man.get("pathways", [])
    ok(len({p["id"] for p in pws}) == len(pws), "pathway ids unique")
    ok(all(isinstance(p.get("steps"), list) for p in pws), "pathway steps are lists")
    ok(len(man.get("regions", [])) == man["counts"]["regions"], "region rows cover the regions")
    # kv-manifest ends with the manifest
    with open(os.path.join(out, "kv-manifest.txt")) as f:
        lines = [l for l in f.read().split("\n") if l]
    ok(lines[-1].startswith("atlas:manifest\t"), "kv-manifest last line = manifest")
    ok(all(os.path.exists(os.path.join(out, l.split("\t")[1])) for l in lines), "kv-manifest files exist")
    return fails


DEFAULT_SPOT_CHECKS = ["PhysProof.Analysis.hilbertSchmidt_isCompact", "PhysProof.Awareness.physproof_isAware",
                       "PhysProof.Awareness.physproof_isAware_unconditional", "ArisesFromOrthogonalizingEvolution",
                       "PhysProof.Metatheory.HonestGaps.is_implies_ought_gap", "PhysProof.Metatheory.self_verification_chain",
                       "PhysProof.Measurement"]


def threshold_warnings(A):
    """The plan's acceptance numbers as warnings (the deploy hook keeps the previous atlas on non-zero exit,
    so only taxonomy, budget and structural invariants are hard failures)."""
    w = []
    r = A.report
    if r["joinRate"] < 0.95:
        w.append("ilean->decl-index join rate %.4f < 0.95" % r["joinRate"])
    if r["orphanTargetRate"] > 0.01:
        w.append("orphan target rate %.5f > 1%%" % r["orphanTargetRate"])
    if r["sccNontrivial"] > 5:
        w.append("%d non-trivial SCCs > 5" % r["sccNontrivial"])
    rows = r["stage3"]["declIndexRows"]
    nd = r["counts"]["decls"]
    if rows and abs(nd - rows) / rows > 0.05:
        w.append("decl count %d outside +-5%% of decl-index rows %d" % (nd, rows))
    if r["stage7"]["docstringCoverage"] < 0.8:
        w.append("docstring coverage %.3f < 0.8" % r["stage7"]["docstringCoverage"])
    return w


def self_test(args):
    # the subset atlas lands in <out>/self-test (gitignored with .proof-atlas/), or $ATLAS_SELFTEST_DIR
    tmp = os.environ.get("ATLAS_SELFTEST_DIR") or os.path.join(args.out, "self-test")
    os.makedirs(tmp, exist_ok=True)
    args.out = tmp
    args.force = True
    args.allow_stale = True
    args.modules_prefix = ["PhysProof.Analysis.HilbertSchmidt", "PhysProof.Foundations.ItFromBit"]
    log("self-test: building 2-module subset into %s" % tmp)
    A = run_pipeline(args)
    fails = check_invariants(A)
    # determinism: rebuild and compare hashes
    h1 = A.manifest["hash"]
    args2 = argparse.Namespace(**vars(args))
    A2 = run_pipeline(args2)
    if A2.manifest["hash"] != h1:
        fails.append("hash not byte-stable across rebuilds (%s vs %s)" % (h1, A2.manifest["hash"]))
    names = {dc.name for dc in A.decls_sorted}
    if "PhysProof.Analysis.hilbertSchmidt_isCompact" not in names:
        fails.append("hilbertSchmidt_isCompact missing from the subset")
    else:
        dc = next(d for d in A.decls_sorted if d.name == "PhysProof.Analysis.hilbertSchmidt_isCompact")
        if dc.status not in (STATUS["KERNEL_PURE"], STATUS["UNCENSUSED"]):
            fails.append("hilbertSchmidt_isCompact status %d unexpected" % dc.status)
    if A.report["counts"]["edges"] == 0:
        fails.append("subset has no edges")
    if A.report["counts"]["modules"] < 2:
        fails.append("subset has < 2 modules")
    print_summary(A)
    if fails:
        print("SELF-TEST FAIL (%d):" % len(fails))
        for f in fails[:40]:
            print("  - " + f)
        return 1
    print("SELF-TEST PASS (%d modules, %d decls, %d edges, hash %s, out %s)" %
          (A.report["counts"]["modules"], A.report["counts"]["decls"], A.report["counts"]["edges"], h1, tmp))
    return 0


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--out", default=os.path.join(ROOT, ".proof-atlas"))
    ap.add_argument("--summary", action="store_true", help="print the report summary")
    ap.add_argument("--force", action="store_true", help="ignore the inputs.sha cache")
    ap.add_argument("--allow-stale", action="store_true", help="stale/missing ileans -> decl-index-only nodes")
    ap.add_argument("--self-test", action="store_true", help="build a 2-module subset and assert invariants")
    ap.add_argument("--modules-prefix", default=None, help="comma-separated module prefixes to restrict to")
    ap.add_argument("--stars", type=int, default=None, help="bedrock star count (default: atlas-regions.json)")
    ap.add_argument("--no-numpy", action="store_true", help="force the pure-Python layout path")
    ap.add_argument("--spot-check", default=None, help="comma-separated declaration names to print end-to-end")
    args = ap.parse_args(argv)
    args.modules_prefix = [p.strip() for p in args.modules_prefix.split(",") if p.strip()] if args.modules_prefix else []
    if not os.path.isabs(args.out):
        args.out = os.path.join(ROOT, args.out)
    if args.self_test:
        return self_test(args)
    A = run_pipeline(args)
    log("layout path: %s" % ("numpy" if A.numpy_used else "pure-Python"))
    fails = check_invariants(A)
    warnings = threshold_warnings(A)
    A.report["invariantFailures"] = fails
    A.report["warnings"] = warnings
    write_report(A)
    if args.summary:
        print_summary(A)
        spot_check(A, [n.strip() for n in args.spot_check.split(",") if n.strip()] if args.spot_check else DEFAULT_SPOT_CHECKS)
    elif args.spot_check:
        spot_check(A, [n.strip() for n in args.spot_check.split(",") if n.strip()])
    for w in warnings:
        log("WARNING: " + w)
    if fails:
        log("HARD FAIL: %d invariant violation(s): %s" % (len(fails), "; ".join(fails[:8])))
        return 1
    print("wrote %s (hash %s, %d nodes, bin.gz %d B, %d warning(s))" % (args.out, A.manifest["hash"], A.report["counts"]["nodes"],
                                                                        A.report["bytes"]["binGz"], len(warnings)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
