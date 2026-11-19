#!/usr/bin/env python3
"""atlas-size-report.py — read-only size accounting for the Proof Atlas transport.

The atlas ships as one gzip stream of a PATL container, under GZ_BUDGET
(scripts/build-proof-atlas.py). This tool measures where those bytes go and
what a build costs. It never builds, writes or deletes anything: it reads an
existing `.proof-atlas` directory (or a bare `atlas-<hash>.bin`), decodes it
through `atlas_format.parse_atlas_bin`, and takes every compressed size from
the builder's own `compress_atlas_gzip`, loaded through importlib, not copied.

Subcommands
  summary    TARGET          counts against the manifest, gzip bytes against the
                             budget, per-section bytes, per-module, per-directory
                             and per-region cost
  delta      OLD NEW         node and byte deltas: per module (matched by name),
                             per section, per directory; optional same-compressor
                             recompression of both builds (--reproduce)
  marginal   TARGET          leave-one-section-out marginal gzip bytes
  compressor TARGET          which compressor mode reproduces the stored .bin.gz
  estimate   FILE...         pre-build declaration count with the builder's
             --base REV [--head REV]   KEYWORD_RE, plus a byte estimate

TARGET is a `.proof-atlas` directory (its manifest.json names the bin) or an
`atlas-<hash>.bin` path; a `.bin.gz` beside the bin is the stored transport.

Compressor modes. Each calls the producer's compress_atlas_gzip on the same
bytes; the modes differ only in which external tools it may reach.
  zlib      every subprocess call is refused, so only its zlib candidates remain
  zlib+7z   Zopfli is disabled (its interpreter path is forced absent);
            7-Zip runs if installed, exactly as in a build
  producer  as a build on this host would run: Zopfli from --zopfli-python,
            else PHYSPROOF_ATLAS_ZOPFLI_PYTHON, else the producer's default
            .venv path; Zopfli is tried only above ZOPFLI_ABOVE
Each result records the winning candidate (zlib, 7z or zopfli).

What the numbers are and are not
  * Standalone per-section gzip (zlib level 9 on the stored section bytes) is
    an estimate: the shipped file is one stream whose window spans sections.
  * A leave-one-section-out marginal is the drop in the producer's output when
    that section's bytes are set to zero, with its directory CRC rewritten so
    the producer still recognises the container and keeps the same block
    boundaries. Removing a required section instead would make the producer
    fall back to whole-buffer compression and measure that switch. Zero bytes
    still cost a little, so a marginal slightly understates a section's cost.
    Marginals do not add up to the total; the remainder is reported.
  * Bytes per node between two builds is an aggregate over every change
    between them, including layout moves and text changes to nodes that
    already existed. It also depends on the compressor of each run: compare
    runs from the same mode (`delta --reproduce`).
  * `estimate` counts declaration keywords in source text with the builder's
    KEYWORD_RE after blanking comments; with --base it reads only files under
    the builder's own source directory (LEAN_DIR) unless --prefix says
    otherwise. Atlas nodes come from the compiled .ilean and decl index, so
    the count is calibrated, not exact (`--against`). `example` blocks are not
    atlas nodes; notation/macro/syntax commands can add auxiliary nodes. Both
    are reported separately and never counted.
"""
from __future__ import annotations

import argparse
import array
import contextlib
import gzip
import importlib.util
import json
import os
import re
import shutil
import struct
import subprocess
import sys
import zlib
from collections import Counter, defaultdict
from pathlib import Path

SCRIPTS = Path(__file__).resolve().parent
sys.path.insert(0, str(SCRIPTS))

import atlas_format as AF  # noqa: E402  (the PATL contract mirror; read-only use)

MODES = ("zlib", "zlib+7z", "producer")
ABSENT_ZOPFLI = os.path.join(os.sep, "nonexistent", "atlas-size-report", "zopfli-disabled")
_ARRAY_CODE = {AF.DTYPE["u8"]: "B", AF.DTYPE["u16"]: "H", AF.DTYPE["u32"]: "I",
               AF.DTYPE["f32"]: "f", AF.DTYPE["i16"]: "h"}
_DTYPE_SIZE = {AF.DTYPE[k]: v for k, v in AF._SIZE.items()}
_DTYPE_NAME = {v: k for k, v in AF.DTYPE.items()}
_ENCODING_NAME = {v: k for k, v in AF.ENCODING.items()}
EXAMPLE_RE = re.compile(r"^\s*(?:@\[[^\]]*\]\s*)*example\b")
# Commands that elaborate to auxiliary declarations without a KEYWORD_RE keyword. In the 2026-11-19
# calibration the only modules whose atlas node count exceeded the keyword count were explained by
# `local notation` lines (one `_aux_..._macroRules_...` node each). Counted separately, never added.
AUXILIARY_RE = re.compile(
    r"^\s*(?:@\[[^\]]*\]\s*)*(?:(?:local|scoped)\s+)*"
    r"(notation|infix|infixl|infixr|prefix|postfix|macro|macro_rules|syntax|elab|elab_rules)\b")

_PRODUCER = None


def producer():
    """scripts/build-proof-atlas.py as a module (import has no build side effects)."""
    global _PRODUCER
    if _PRODUCER is None:
        spec = importlib.util.spec_from_file_location(
            "_atlas_size_report_producer", SCRIPTS / "build-proof-atlas.py")
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        _PRODUCER = module
    return _PRODUCER


# ------------------------------------------------------------------ loading
class Atlas:
    """One decoded build: the bin, its stored .gz (if any) and its manifest (if any)."""

    def __init__(self, bin_path, blob, gz, manifest):
        self.bin_path = Path(bin_path)
        self.blob = blob
        self.gz = gz
        self.manifest = manifest
        self.version, self.rows = AF.atlas_directory(blob)
        _v, self.sections, self.meta = AF.parse_atlas_bin(blob)
        self.hash = self.bin_path.name[len("atlas-"):-len(".bin")] if self.bin_path.name.startswith("atlas-") else None
        self._cache = {}

    def values(self, tag):
        if tag not in self._cache:
            dtype = self.meta[tag][0]
            arr = array.array(_ARRAY_CODE[dtype])
            if arr.itemsize != _DTYPE_SIZE[dtype]:
                raise RuntimeError("array itemsize mismatch for " + tag)
            arr.frombytes(self.sections[tag])
            if sys.byteorder == "big":
                arr.byteswap()
            self._cache[tag] = arr
        return self._cache[tag]

    def strings(self):
        if "_strings" not in self._cache:
            strb, stro = self.sections["STRB"], self.values("STRO")
            self._cache["_strings"] = [strb[stro[i]:stro[i + 1]].decode("utf-8") for i in range(len(stro) - 1)]
        return self._cache["_strings"]

    def row_bytes(self, tag):
        dtype, cols, _n = self.meta[tag]
        return _DTYPE_SIZE[dtype] * cols


def load_target(target):
    path = Path(target)
    manifest = None
    if path.is_dir():
        mpath = path / "manifest.json"
        if mpath.is_file():
            manifest = json.loads(mpath.read_text(encoding="utf-8"))
            bin_path = path / ("atlas-%s.bin" % manifest["hash"])
        else:
            bins = sorted(path.glob("atlas-*.bin"))
            if len(bins) != 1:
                raise SystemExit("%s: no manifest.json and %d atlas-*.bin files" % (path, len(bins)))
            bin_path = bins[0]
    else:
        bin_path = path
        mpath = path.parent / "manifest.json"
        if mpath.is_file():
            candidate = json.loads(mpath.read_text(encoding="utf-8"))
            if bin_path.name == "atlas-%s.bin" % candidate.get("hash"):
                manifest = candidate
    if not bin_path.is_file():
        raise SystemExit("%s: atlas bin not found" % bin_path)
    blob = bin_path.read_bytes()
    gz_path = bin_path.with_name(bin_path.name + ".gz")
    gz = gz_path.read_bytes() if gz_path.is_file() else None
    return Atlas(bin_path, blob, gz, manifest)


# ------------------------------------------------------------------ analysis
def layout_check(atlas):
    """Header + directory + alignment padding + section bytes must equal the container length."""
    table_end = AF.HEADER_LEN + AF.TABLE_ROW * len(atlas.rows)
    pad, prev, total = 0, table_end, 0
    for row in atlas.rows:
        pad += row[5] - prev
        total += row[6]
        prev = row[5] + row[6]
    return {"header": AF.HEADER_LEN, "directory": table_end - AF.HEADER_LEN, "padding": pad,
            "sectionBytes": total, "container": len(atlas.blob),
            "ok": table_end + pad + total == len(atlas.blob)}


def counts(atlas):
    kind = atlas.values("KIND")
    star, plate = AF.KIND["star"], AF.KIND["plate"]
    n_star = sum(1 for k in kind if k == star)
    n_plate = sum(1 for k in kind if k == plate)
    depth = atlas.values("DPTH")
    decl_depths = [depth[i] for i, k in enumerate(kind) if k not in (star, plate) and depth[i] != AF.NONE_U8]
    return {"nodes": len(kind), "decls": len(kind) - n_star - n_plate, "stars": n_star, "plates": n_plate,
            "modules": atlas.meta["MNAM"][2], "clusters": atlas.meta["CNAM"][2],
            "regions": atlas.meta["RNAM"][2], "edges": atlas.meta["ETGT"][2],
            "starEdges": atlas.meta["STGT"][2], "moduleEdges": atlas.meta["METG"][2],
            "maxDepth": max(decl_depths) if decl_depths else 0}


def module_directory(file_name):
    parts = file_name.split("/")
    return "/".join(parts[:2]) if len(parts) > 2 else (parts[0] if len(parts) > 1 else "(root)")


def per_node_fixed_bytes(atlas):
    """Logical bytes every node pays regardless of its edges: node-group rows plus its
    EOFF and SOFF offsets and its name's STRO entry."""
    fixed = sum(atlas.row_bytes(t) for t in atlas.meta if AF.SECTIONS.get(t, (0, 0, 0, ""))[3] == "node")
    return fixed + atlas.row_bytes("EOFF") + atlas.row_bytes("SOFF") + atlas.row_bytes("STRO")


def modules(atlas):
    """Per-module attribution, keyed by module name (MNAM)."""
    strings = atlas.strings()
    kind, modl, name = atlas.values("KIND"), atlas.values("MODL"), atlas.values("NAME")
    flag, eoff, soff = atlas.values("FLAG"), atlas.values("EOFF"), atlas.values("SOFF")
    mnam, mfil, mreg, mcnt = atlas.values("MNAM"), atlas.values("MFIL"), atlas.values("MREG"), atlas.values("MCNT")
    rnam = atlas.values("RNAM")
    fixed = per_node_fixed_bytes(atlas)
    etgt_w, stgt_w = atlas.row_bytes("ETGT"), atlas.row_bytes("STGT")
    rows = []
    for mi in range(len(mnam)):
        reg = mreg[mi]
        rows.append({"module": strings[mnam[mi]], "file": strings[mfil[mi]],
                     "directory": module_directory(strings[mfil[mi]]),
                     "region": strings[rnam[reg]] if reg < len(rnam) else None,
                     "nodes": 0, "mcnt": mcnt[mi], "edges": 0, "starEdges": 0, "nameBytes": 0,
                     "private": 0, "mangledPrivate": 0})
    unassigned = 0
    for i in range(len(kind)):
        mi = modl[i]
        if mi == AF.NONE_U16 or mi >= len(rows):
            unassigned += 1
            continue
        r = rows[mi]
        r["nodes"] += 1
        r["edges"] += eoff[i + 1] - eoff[i]
        r["starEdges"] += soff[i + 1] - soff[i]
        nm = strings[name[i]]
        r["nameBytes"] += len(nm.encode("utf-8"))
        if flag[i] & AF.FLAG["PRIVATE"]:
            r["private"] += 1
        if nm.startswith("_private."):
            r["mangledPrivate"] += 1
    for r in rows:
        r["rawBytes"] = r["nodes"] * fixed + r["edges"] * etgt_w + r["starEdges"] * stgt_w + r["nameBytes"]
    return rows, unassigned


def section_table(atlas, standalone=True):
    out = []
    for tag, dtype, cols, enc, n, off, length, _crc in atlas.rows:
        stored = atlas.blob[off:off + length]
        spec = AF.SECTIONS.get(tag)
        out.append({"tag": tag, "group": spec[3] if spec else "unknown", "dtype": _DTYPE_NAME[dtype],
                    "cols": cols, "rows": n, "bytes": length, "encoding": _ENCODING_NAME.get(enc, str(enc)),
                    "standaloneGzip9": len(gzip.compress(stored, compresslevel=9, mtime=0)) if standalone else None})
    return out


def node_names(atlas):
    """Declaration node name -> index (stars and plates excluded)."""
    strings, kind, name = atlas.strings(), atlas.values("KIND"), atlas.values("NAME")
    skip = (AF.KIND["star"], AF.KIND["plate"])
    return {strings[name[i]]: i for i in range(len(kind)) if kind[i] not in skip}


def gz_bytes(atlas):
    if atlas.gz is not None:
        return len(atlas.gz), "stored .bin.gz"
    if atlas.manifest and atlas.manifest.get("bin", {}).get("gzBytes") is not None:
        return atlas.manifest["bin"]["gzBytes"], "manifest bin.gzBytes"
    return None, "absent"


def summary(atlas, top=25, standalone=True):
    P = producer()
    c = counts(atlas)
    mrows, unassigned = modules(atlas)
    gz, gz_source = gz_bytes(atlas)
    agreement = {}
    if atlas.manifest:
        for k, v in sorted(atlas.manifest.get("counts", {}).items()):
            if k in c:
                agreement[k] = {"decoded": c[k], "manifest": v, "equal": c[k] == v}
    by_dir = defaultdict(lambda: {"modules": 0, "nodes": 0, "edges": 0, "starEdges": 0, "nameBytes": 0, "rawBytes": 0})
    by_region = defaultdict(lambda: {"modules": 0, "nodes": 0})
    for r in mrows:
        d = by_dir[r["directory"]]
        d["modules"] += 1
        for k in ("nodes", "edges", "starEdges", "nameBytes", "rawBytes"):
            d[k] += r[k]
        g = by_region[r["region"]]
        g["modules"] += 1
        g["nodes"] += r["nodes"]
    regn, strings, rnam, rcnt = atlas.values("REGN"), atlas.strings(), atlas.values("RNAM"), atlas.values("RCNT")
    region_nodes = Counter(regn)
    regions = [{"region": strings[rnam[i]], "nodesByREGN": region_nodes.get(i, 0), "RCNT": rcnt[i],
                "modules": by_region[strings[rnam[i]]]["modules"]} for i in range(len(rnam))]
    secs = section_table(atlas, standalone)
    groups = defaultdict(lambda: {"bytes": 0, "standaloneGzip9": 0})
    for s in secs:
        groups[s["group"]]["bytes"] += s["bytes"]
        if s["standaloneGzip9"] is not None:
            groups[s["group"]]["standaloneGzip9"] += s["standaloneGzip9"]
    flag, name = atlas.values("FLAG"), atlas.values("NAME")
    budget = P.GZ_BUDGET
    index_cap = AF.NONE_U16 - 1   # the builder hard-fails when N >= NONE_U16 (u16 node indices)
    return {
        "target": str(atlas.bin_path), "hash": atlas.hash, "version": atlas.version,
        "generated": atlas.manifest.get("generated") if atlas.manifest else None,
        "counts": c, "manifestAgreement": agreement,
        "manifestAgrees": all(v["equal"] for v in agreement.values()) if agreement else None,
        "layout": layout_check(atlas),
        "bytes": {"bin": len(atlas.blob), "binGz": gz, "binGzSource": gz_source,
                  "manifestGzBytes": atlas.manifest.get("bin", {}).get("gzBytes") if atlas.manifest else None,
                  "budget": budget, "zopfliAbove": P.ZOPFLI_ABOVE,
                  "headroom": None if gz is None else budget - gz,
                  "gzPerNode": None if gz is None else round(gz / c["nodes"], 3)},
        "nodeIndex": {"cap": index_cap, "headroom": index_cap - c["nodes"]},
        "private": {"flagged": sum(1 for i in range(len(flag)) if flag[i] & AF.FLAG["PRIVATE"]),
                    "mangledNames": sum(1 for i in range(len(name)) if strings[name[i]].startswith("_private."))},
        "perNodeFixedBytes": per_node_fixed_bytes(atlas),
        "sections": secs,
        "sectionGroups": dict(sorted(groups.items())),
        "standaloneNote": "standaloneGzip9 = zlib level 9 of each stored section alone: an estimate, "
                          "because the shipped file is one gzip stream (see `marginal`).",
        "modules": sorted(mrows, key=lambda r: (-r["rawBytes"], r["module"]))[:top] if top else mrows,
        "modulesTotal": len(mrows), "nodesWithoutModule": unassigned,
        "directories": dict(sorted(by_dir.items(), key=lambda kv: -kv[1]["rawBytes"])),
        "regions": regions,
    }


# ------------------------------------------------------------------ compressor
class _Recorder:
    """Stands in for the producer module's `subprocess`; records or refuses external tools."""

    def __init__(self, refuse):
        self.refuse = refuse
        self.calls = []
        self.PIPE, self.DEVNULL = subprocess.PIPE, subprocess.DEVNULL
        self.TimeoutExpired = subprocess.TimeoutExpired
        self.CompletedProcess = subprocess.CompletedProcess

    def run(self, argv, **kw):
        tool = "zopfli" if any("zopfli" in str(a) for a in argv) else os.path.basename(str(argv[0]))
        if self.refuse:
            self.calls.append({"tool": tool, "refused": True})
            raise OSError("external compressor refused by atlas-size-report zlib mode")
        try:
            proc = subprocess.run(argv, **kw)
        except subprocess.TimeoutExpired:
            self.calls.append({"tool": tool, "timeout": True})
            raise
        self.calls.append({"tool": tool, "returncode": proc.returncode, "stdout": proc.stdout or b""})
        return proc


@contextlib.contextmanager
def _env(key, value):
    old = os.environ.get(key)
    if value is None:
        os.environ.pop(key, None)
    else:
        os.environ[key] = value
    try:
        yield
    finally:
        if old is None:
            os.environ.pop(key, None)
        else:
            os.environ[key] = old


def zopfli_python_for(mode, explicit=None):
    if mode != "producer":
        return ABSENT_ZOPFLI
    if explicit:
        return explicit
    P = producer()
    return os.environ.get("PHYSPROOF_ATLAS_ZOPFLI_PYTHON") or os.path.join(
        P.ROOT, ".venv", "atlas-compression", "bin", "python")


def compress(blob, mode, zopfli_python=None):
    """Run the producer's compress_atlas_gzip under `mode`; return (bytes, winner, tool log)."""
    if mode not in MODES:
        raise ValueError("unknown mode " + mode)
    P = producer()
    rec = _Recorder(refuse=(mode == "zlib"))
    real = P.subprocess
    P.subprocess = rec
    try:
        with _env("PHYSPROOF_ATLAS_ZOPFLI_PYTHON", zopfli_python_for(mode, zopfli_python)):
            out = P.compress_atlas_gzip(blob)
    finally:
        P.subprocess = real
    log = [{k: v for k, v in c.items() if k != "stdout"} | ({"bytes": len(c["stdout"])} if "stdout" in c else {})
           for c in rec.calls]
    return out, _winner(out, rec.calls), log


def _winner(out, calls):
    """The producer keeps a tool's deflate body and rewrites only header bytes 0-9, so the
    output came from the tool whose stdout matches from byte 10 on; otherwise from zlib."""
    winner = "zlib"
    for call in calls:
        payload = call.get("stdout")
        if payload and len(payload) >= 18 and payload[10:] == out[10:]:
            winner = call["tool"]
    return winner


def tools_available(zopfli_python=None):
    sevenz = shutil.which("7z") or ("/usr/bin/7z" if os.path.exists("/usr/bin/7z") else None)
    zp = zopfli_python_for("producer", zopfli_python)
    return {"7z": sevenz, "zopfliPython": zp,
            "zopfliPythonExecutable": os.path.isfile(zp) and os.access(zp, os.X_OK)}


def identify(atlas, modes=MODES, zopfli_python=None):
    if atlas.gz is None:
        raise SystemExit("%s has no stored .bin.gz to identify" % atlas.bin_path)
    rows, verdict = [], None
    for mode in modes:
        out, winner, log = compress(atlas.blob, mode, zopfli_python)
        same = out == atlas.gz
        rows.append({"mode": mode, "bytes": len(out), "winner": winner, "identicalToStored": same, "tools": log})
        if same and verdict is None:
            verdict = mode
    return {"target": str(atlas.bin_path), "hash": atlas.hash, "storedGz": len(atlas.gz),
            "tools": tools_available(zopfli_python), "runs": rows,
            "reproducedBy": verdict,
            "verdict": ("stored .bin.gz is reproduced byte for byte by mode %r (winner %s)"
                        % (verdict, next(r["winner"] for r in rows if r["mode"] == verdict)))
            if verdict else "no mode reproduces the stored .bin.gz on this host"}


# ------------------------------------------------------------------ marginal
def zero_fill(blob, rows, tags):
    """Zero the stored bytes of `tags` and rewrite their directory CRCs (logical bytes are zero)."""
    out = bytearray(blob)
    wanted = set(tags)
    for i, (tag, _dt, _c, _e, _n, off, length, _crc) in enumerate(rows):
        if tag in wanted:
            out[off:off + length] = bytes(length)
            struct.pack_into("<I", out, AF.HEADER_LEN + i * AF.TABLE_ROW + 20, zlib.crc32(bytes(length)) & 0xFFFFFFFF)
    return bytes(out)


def _path_preserved(blob, variant):
    P = producer()
    try:
        AF.parse_atlas_bin(variant)
    except ValueError:
        return False
    return P._patl_section_starts(variant) == P._patl_section_starts(blob) != ()


def _marginal_job(job):
    bin_path, tags, mode, zopfli_python = job
    blob = Path(bin_path).read_bytes()
    _v, rows = AF.atlas_directory(blob)
    variant = zero_fill(blob, rows, tags)
    out, winner, _log = compress(variant, mode, zopfli_python)
    return {"group": "+".join(tags), "variantGz": len(out), "winner": winner,
            "pathPreserved": _path_preserved(blob, variant)}


def marginal(atlas, mode="zlib", groups=None, jobs=1, zopfli_python=None):
    present = [r[0] for r in atlas.rows]
    if not groups:
        groups = [(t,) for t in present]
    for g in groups:
        missing = [t for t in g if t not in present]
        if missing:
            raise SystemExit("section(s) not in this container: " + ", ".join(missing))
    full, full_winner, full_log = compress(atlas.blob, mode, zopfli_python)
    jobs_list = [(str(atlas.bin_path), tuple(g), mode, zopfli_python) for g in groups]
    if jobs > 1:
        from concurrent.futures import ProcessPoolExecutor
        with ProcessPoolExecutor(max_workers=jobs) as pool:
            results = list(pool.map(_marginal_job, jobs_list))
    else:
        results = [_marginal_job(j) for j in jobs_list]
    sizes = {r[0]: r[6] for r in atlas.rows}
    for r in results:
        tags = r["group"].split("+")
        r["rawBytes"] = sum(sizes[t] for t in tags)
        r["marginal"] = len(full) - r["variantGz"]
        r["compressorSwitched"] = r["winner"] != full_winner
    singles = [r for r in results if "+" not in r["group"]]
    covers_all = sorted(r["group"] for r in singles) == sorted(present)
    return {"target": str(atlas.bin_path), "hash": atlas.hash, "mode": mode,
            "tools": tools_available(zopfli_python),
            "full": {"bytes": len(full), "winner": full_winner, "tools": full_log,
                     "identicalToStored": (full == atlas.gz) if atlas.gz is not None else None},
            "method": "zero-fill one section (or a '+'-joined group) and rewrite its CRC; "
                      "marginal = full - variant, both through the producer's compress_atlas_gzip",
            "groups": sorted(results, key=lambda r: -r["marginal"]),
            "sumOfSingleMarginals": sum(r["marginal"] for r in singles) if singles else None,
            "remainder": (len(full) - sum(r["marginal"] for r in singles)) if covers_all else None,
            "allPathsPreserved": all(r["pathPreserved"] for r in results),
            "switchedGroups": [r["group"] for r in results if r["compressorSwitched"]]}


# ------------------------------------------------------------------ delta
def delta(old, new, module_list=None, reproduce=(), zopfli_python=None):
    co, cn = counts(old), counts(new)
    go, _so = gz_bytes(old)
    gn, _sn = gz_bytes(new)
    d_nodes = cn["nodes"] - co["nodes"]
    out = {"old": {"target": str(old.bin_path), "hash": old.hash, "counts": co, "bin": len(old.blob), "binGz": go},
           "new": {"target": str(new.bin_path), "hash": new.hash, "counts": cn, "bin": len(new.blob), "binGz": gn},
           "counts": {k: cn[k] - co[k] for k in cn},
           "bytes": {"bin": len(new.blob) - len(old.blob),
                     "binGz": None if go is None or gn is None else gn - go},
           "storedGzPerNode": (round((gn - go) / d_nodes, 3)
                               if d_nodes and go is not None and gn is not None else None),
           "storedGzNote": "stored .bin.gz sizes come from whatever compressor each build ran; "
                           "use --reproduce for a same-mode comparison"}
    # sections
    so = {s["tag"]: s for s in section_table(old)}
    sn = {s["tag"]: s for s in section_table(new)}
    out["sections"] = sorted(({"tag": t, "old": so.get(t, {}).get("bytes", 0), "new": sn.get(t, {}).get("bytes", 0),
                               "delta": sn.get(t, {}).get("bytes", 0) - so.get(t, {}).get("bytes", 0),
                               "standaloneGzip9Delta": sn.get(t, {}).get("standaloneGzip9", 0)
                               - so.get(t, {}).get("standaloneGzip9", 0)}
                              for t in sorted(set(so) | set(sn))), key=lambda r: -abs(r["delta"]))
    # modules, matched by name (never by index: an inserted module shifts every later index)
    mo, _ = modules(old)
    mn, _ = modules(new)
    old_by, new_by = {r["module"]: r for r in mo}, {r["module"]: r for r in mn}
    added = sorted(({"module": m, "nodes": new_by[m]["nodes"]} for m in set(new_by) - set(old_by)),
                   key=lambda r: (-r["nodes"], r["module"]))
    removed = sorted(({"module": m, "nodes": old_by[m]["nodes"]} for m in set(old_by) - set(new_by)),
                     key=lambda r: (-r["nodes"], r["module"]))
    changed = sorted(({"module": m, "old": old_by[m]["nodes"], "new": new_by[m]["nodes"],
                       "delta": new_by[m]["nodes"] - old_by[m]["nodes"]}
                      for m in set(old_by) & set(new_by) if old_by[m]["nodes"] != new_by[m]["nodes"]),
                     key=lambda r: (-abs(r["delta"]), r["module"]))
    module_sum = sum(r["nodes"] for r in added) - sum(r["nodes"] for r in removed) + sum(r["delta"] for r in changed)
    out["modules"] = {"added": added, "removed": removed, "changed": changed,
                      "addedNodes": sum(r["nodes"] for r in added),
                      "removedNodes": sum(r["nodes"] for r in removed),
                      "changedNodes": sum(r["delta"] for r in changed),
                      "sumOfModuleDeltas": module_sum,
                      "equalsDeclDelta": module_sum == cn["decls"] - co["decls"]}
    dirs = defaultdict(int)
    for r in mn:
        dirs[r["directory"]] += r["nodes"]
    for r in mo:
        dirs[r["directory"]] -= r["nodes"]
    out["directories"] = {k: v for k, v in sorted(dirs.items(), key=lambda kv: -abs(kv[1])) if v}
    # declaration names, and how much the nodes that exist in both builds moved
    no, nn = node_names(old), node_names(new)
    added_names = set(nn) - set(no)
    new_module_names = {r["module"] for r in added}
    modl, mnam, strings = new.values("MODL"), new.values("MNAM"), new.strings()
    in_new_modules = sum(1 for nm in added_names
                         if modl[nn[nm]] != AF.NONE_U16 and strings[mnam[modl[nn[nm]]]] in new_module_names)
    common = sorted(set(no) & set(nn))
    moved = {}
    for tag in sorted(t for t in new.meta if AF.SECTIONS.get(t, (0, 0, 0, ""))[3] == "node" and t in old.meta):
        w = new.row_bytes(tag)
        if w != old.row_bytes(tag):
            continue
        a, b = old.sections[tag], new.sections[tag]
        moved[tag] = sum(1 for nm in common if a[no[nm] * w:(no[nm] + 1) * w] != b[nn[nm] * w:(nn[nm] + 1) * w])
    out["names"] = {"added": len(added_names), "removed": len(set(no) - set(nn)), "common": len(common),
                    "addedInNewModules": in_new_modules, "addedInExistingModules": len(added_names) - in_new_modules,
                    "commonNodesWithChangedRow": moved,
                    "note": "a changed row for a common node is a byte change in that section for a declaration "
                            "present in both builds (layout moves, birth/session stamps, fan-in, ...)"}
    if module_list:
        wanted = [m for m in module_list if m]
        rows = [new_by.get(m) for m in wanted]
        found = [r for r in rows if r]
        out["group"] = {"requested": len(wanted), "found": len(found),
                        "missing": [m for m, r in zip(wanted, rows) if not r],
                        "nodes": sum(r["nodes"] for r in found), "edges": sum(r["edges"] for r in found),
                        "starEdges": sum(r["starEdges"] for r in found),
                        "nameBytes": sum(r["nameBytes"] for r in found),
                        "rawBytes": sum(r["rawBytes"] for r in found),
                        "nodesInOld": sum(old_by[m]["nodes"] for m in wanted if m in old_by)}
    if reproduce:
        runs = []
        for mode in reproduce:
            a, wa, _la = compress(old.blob, mode, zopfli_python)
            b, wb, _lb = compress(new.blob, mode, zopfli_python)
            runs.append({"mode": mode, "old": len(a), "oldWinner": wa, "new": len(b), "newWinner": wb,
                         "delta": len(b) - len(a),
                         "perNode": round((len(b) - len(a)) / d_nodes, 3) if d_nodes else None,
                         "oldIdenticalToStored": (a == old.gz) if old.gz is not None else None,
                         "newIdenticalToStored": (b == new.gz) if new.gz is not None else None,
                         "newHeadroom": producer().GZ_BUDGET - len(b)})
        out["reproduce"] = {"tools": tools_available(zopfli_python), "runs": runs}
    return out


# ------------------------------------------------------------------ estimate
_CHAR_LIT = re.compile(r"'(?:\\.|[^\\'\n])'")


def strip_comments(text):
    """Blank out Lean comments (nested /- -/, docstrings, `--`) keeping every newline,
    and skip string and character literals so a quoted `/-` opens nothing."""
    out, i, n, depth = [], 0, len(text), 0
    while i < n:
        c = text[i]
        if depth:
            if text.startswith("/-", i):
                depth, i = depth + 1, i + 2
                out.append("  ")
            elif text.startswith("-/", i):
                depth, i = depth - 1, i + 2
                out.append("  ")
            else:
                out.append("\n" if c == "\n" else " ")
                i += 1
        elif text.startswith("/-", i):
            depth, i = 1, i + 2
            out.append("  ")
        elif text.startswith("--", i):
            j = text.find("\n", i)
            j = n if j < 0 else j
            out.append(" " * (j - i))
            i = j
        elif c == '"':
            j = i + 1
            while j < n and text[j] != '"':
                j += 2 if text[j] == "\\" else 1
            out.append(text[i:j + 1])
            i = j + 1
        elif c == "'" and (i == 0 or not (text[i - 1].isalnum() or text[i - 1] in "_'.!?")) \
                and _CHAR_LIT.match(text, i):
            m = _CHAR_LIT.match(text, i)
            out.append(m.group(0))
            i = m.end()
        else:
            out.append(c)
            i += 1
    return "".join(out)


def count_declarations(text):
    """Declaration keywords per the builder's KEYWORD_RE, after comments are blanked."""
    kw = producer().KEYWORD_RE
    by_kind, examples, auxiliary = Counter(), 0, 0
    for line in strip_comments(text).splitlines():
        m = kw.match(line)
        if m:
            by_kind[m.group(1)] += 1
        elif EXAMPLE_RE.match(line):
            examples += 1
        elif AUXILIARY_RE.match(line):
            auxiliary += 1
    return {"declarations": sum(by_kind.values()), "byKeyword": dict(sorted(by_kind.items())),
            "examples": examples, "auxiliaryCommands": auxiliary}


def _git(repo, *args):
    proc = subprocess.run(["git", "-C", str(repo), *args], stdout=subprocess.PIPE, stderr=subprocess.PIPE, check=False)
    return proc.returncode, proc.stdout


def _git_text(repo, rev, path):
    rc, data = _git(repo, "show", "%s:%s" % (rev, path))
    return data.decode("utf-8", errors="replace") if rc == 0 else None


def module_of(path):
    p = path[2:] if path.startswith("./") else path
    return p[:-len(".lean")].replace("/", ".") if p.endswith(".lean") else None


def source_prefix():
    """The tree the builder reads Lean sources from (build-proof-atlas.LEAN_DIR), as a git pathspec."""
    return os.path.basename(producer().LEAN_DIR.rstrip(os.sep)) + "/"


def estimate(files=(), base=None, head=None, repo=".", rates=(), measured=None, budget_target=None, against=None,
             prefix=None):
    rows, pathspec = [], None
    if base:
        prefix = source_prefix() if prefix is None else prefix
        pathspec = prefix + "*.lean"   # git's default pathspec `*` also matches `/`, so nested files count
        args = ["diff", "--name-only", "--no-renames", base] + ([head] if head else []) + ["--", pathspec]
        rc, data = _git(repo, *args)
        if rc:
            raise SystemExit("git diff failed for base %s" % base)
        for path in sorted(p for p in data.decode().splitlines() if p):
            old_text = _git_text(repo, base, path)
            if head:
                new_text = _git_text(repo, head, path)
            else:
                fp = Path(repo) / path
                new_text = fp.read_text(encoding="utf-8", errors="replace") if fp.is_file() else None
            a = count_declarations(old_text) if old_text is not None else None
            b = count_declarations(new_text) if new_text is not None else None
            rows.append({"file": path, "module": module_of(path),
                         "base": a["declarations"] if a else 0, "head": b["declarations"] if b else 0,
                         "examples": b["examples"] if b else 0, "byKeyword": b["byKeyword"] if b else {},
                         "auxiliaryCommands": b["auxiliaryCommands"] if b else 0,
                         "status": "added" if a is None else ("removed" if b is None else "changed")})
    for f in files:
        fp = Path(f)
        b = count_declarations(fp.read_text(encoding="utf-8", errors="replace"))
        try:
            rel = str(fp.resolve().relative_to(Path(repo).resolve()))
        except ValueError:
            rel = str(fp)
        rows.append({"file": str(f), "module": module_of(rel), "base": 0, "head": b["declarations"],
                     "examples": b["examples"], "byKeyword": b["byKeyword"],
                     "auxiliaryCommands": b["auxiliaryCommands"], "status": "file"})
    for r in rows:
        r["delta"] = r["head"] - r["base"]
    total = sum(r["delta"] for r in rows)
    out = {"files": rows, "base": base, "head": head or ("worktree" if base else None),
           "pathspec": pathspec,
           "declarationDelta": total, "added": sum(r["head"] for r in rows),
           "removed": sum(r["base"] for r in rows),
           "examplesSeen": sum(r["examples"] for r in rows),
           "auxiliaryCommandsSeen": sum(r["auxiliaryCommands"] for r in rows),
           "note": "declaration keywords counted with build-proof-atlas.KEYWORD_RE after blanking comments; "
                   "`example` blocks are not atlas nodes and are not counted; notation/macro/syntax commands "
                   "can add auxiliary atlas nodes and are reported separately, not counted; atlas nodes come "
                   "from the compiled .ilean, so this is an estimate (see --against)"}
    rate_rows = [{"bytesPerNode": r, "source": "given"} for r in rates]
    if measured:
        o, n = load_target(measured[0]), load_target(measured[1])
        go, _ = gz_bytes(o)
        gn, _ = gz_bytes(n)
        dn = counts(n)["nodes"] - counts(o)["nodes"]
        if go is not None and gn is not None and dn:
            rate_rows.append({"bytesPerNode": round((gn - go) / dn, 3),
                              "source": "measured: stored gz %s -> %s over %+d nodes" % (o.hash, n.hash, dn)})
    out["bytes"] = [dict(r, estimate=round(total * r["bytesPerNode"])) for r in rate_rows]
    if budget_target:
        t = load_target(budget_target)
        g, src = gz_bytes(t)
        if g is not None:
            room = producer().GZ_BUDGET - g
            out["budget"] = {"target": t.hash, "binGz": g, "source": src, "headroom": room,
                             "after": [{"bytesPerNode": r["bytesPerNode"], "headroomAfter": room - r["estimate"]}
                                       for r in out["bytes"]]}
    if against:
        t = load_target(against)
        mrows, _ = modules(t)
        by = {r["module"]: r["nodes"] for r in mrows}
        cal = []
        for r in rows:
            if r["module"] in by:
                cal.append({"module": r["module"], "keywordCount": r["head"], "atlasNodes": by[r["module"]],
                            "difference": by[r["module"]] - r["head"],
                            "auxiliaryCommands": r["auxiliaryCommands"]})
        out["calibration"] = {"target": t.hash, "modules": cal, "matched": len(cal),
                              "keywordCount": sum(c["keywordCount"] for c in cal),
                              "atlasNodes": sum(c["atlasNodes"] for c in cal),
                              "maxAbsDifference": max((abs(c["difference"]) for c in cal), default=0),
                              "differenceHistogram": dict(sorted(Counter(c["difference"] for c in cal).items()))}
    return out


# ------------------------------------------------------------------ text output
def _fmt(n):
    return "-" if n is None else ("{:,}".format(n) if isinstance(n, int) else str(n))


def print_summary(s, top):
    c, b = s["counts"], s["bytes"]
    print("atlas %s (PATL v%d)  %s" % (s["hash"], s["version"], s["target"]))
    print("  nodes %s  decls %s  stars %s  plates %s  modules %s  edges %s  starEdges %s" % tuple(
        _fmt(c[k]) for k in ("nodes", "decls", "stars", "plates", "modules", "edges", "starEdges")))
    if s["manifestAgrees"] is not None:
        print("  manifest counts agree: %s" % s["manifestAgrees"])
    print("  bin %s B  binGz %s B (%s)  budget %s  headroom %s B  gz/node %s" % (
        _fmt(b["bin"]), _fmt(b["binGz"]), b["binGzSource"], _fmt(b["budget"]), _fmt(b["headroom"]), b["gzPerNode"]))
    print("  node index cap %s, headroom %s nodes" % (_fmt(s["nodeIndex"]["cap"]), _fmt(s["nodeIndex"]["headroom"])))
    print("  layout check (header+directory+padding+sections = container): %s" % s["layout"]["ok"])
    print("  private: %s flagged, %s mangled names" % (s["private"]["flagged"], s["private"]["mangledNames"]))
    print("\n  section  group    rows        bytes   standalone-gz9 (estimate)")
    for r in sorted(s["sections"], key=lambda r: -r["bytes"]):
        print("  %-7s %-7s %9s %12s %12s" % (r["tag"], r["group"], _fmt(r["rows"]), _fmt(r["bytes"]),
                                             _fmt(r["standaloneGzip9"])))
    print("\n  top %d modules by attributed raw bytes" % top)
    for r in s["modules"][:top]:
        print("  %8s B %6d nodes %7d edges %7d star  %s" % (_fmt(r["rawBytes"]), r["nodes"], r["edges"],
                                                            r["starEdges"], r["module"]))
    print("\n  directories")
    for k, v in list(s["directories"].items())[:top]:
        print("  %8s B %6d nodes %4d modules  %s" % (_fmt(v["rawBytes"]), v["nodes"], v["modules"], k))


def print_delta(d, top):
    print("delta %s -> %s" % (d["old"]["hash"], d["new"]["hash"]))
    print("  nodes %+d  decls %+d  modules %+d  edges %+d  starEdges %+d" % tuple(
        d["counts"][k] for k in ("nodes", "decls", "modules", "edges", "starEdges")))
    print("  bin %+d B  stored binGz %s B  stored gz/node %s" % (
        d["bytes"]["bin"], _fmt(d["bytes"]["binGz"]), d["storedGzPerNode"]))
    m = d["modules"]
    print("  modules: %d added (%d nodes), %d removed (%d nodes), %d changed (%+d nodes); sum = decl delta: %s" % (
        len(m["added"]), m["addedNodes"], len(m["removed"]), m["removedNodes"], len(m["changed"]),
        m["changedNodes"], m["equalsDeclDelta"]))
    n = d["names"]
    print("  names: +%d -%d (%d in new modules, %d in existing ones)" % (
        n["added"], n["removed"], n["addedInNewModules"], n["addedInExistingModules"]))
    print("  common nodes with a changed row: " + ", ".join(
        "%s %d" % kv for kv in sorted(n["commonNodesWithChangedRow"].items(), key=lambda kv: -kv[1])[:8]))
    for r in d.get("reproduce", {}).get("runs", []):
        print("  reproduce %-8s old %s (%s) new %s (%s) delta %+d  per node %s  headroom %s" % (
            r["mode"], _fmt(r["old"]), r["oldWinner"], _fmt(r["new"]), r["newWinner"], r["delta"], r["perNode"],
            _fmt(r["newHeadroom"])))
    print("\n  section  delta-bytes  delta-standalone-gz9")
    for r in d["sections"][:top]:
        print("  %-7s %+12d %+12d" % (r["tag"], r["delta"], r["standaloneGzip9Delta"]))
    for r in m["added"][:top]:
        print("  + %5d  %s" % (r["nodes"], r["module"]))
    for r in m["changed"][:top]:
        print("  ~ %+5d  %s" % (r["delta"], r["module"]))
    for r in m["removed"][:top]:
        print("  - %5d  %s" % (r["nodes"], r["module"]))
    if "group" in d:
        g = d["group"]
        print("  group: %d/%d modules, %d nodes, %d edges, %d star edges, %d name bytes" % (
            g["found"], g["requested"], g["nodes"], g["edges"], g["starEdges"], g["nameBytes"]))


def print_marginal(m):
    f = m["full"]
    print("marginal (%s) %s: full %s B, winner %s, identical to stored: %s" % (
        m["mode"], m["hash"], _fmt(f["bytes"]), f["winner"], f["identicalToStored"]))
    print("  group          raw-bytes   marginal-gz  winner  path-preserved")
    for r in m["groups"]:
        print("  %-12s %11s %12s  %-6s  %s%s" % (r["group"], _fmt(r["rawBytes"]), _fmt(r["marginal"]), r["winner"],
                                                r["pathPreserved"], "  (compressor switched)" if r["compressorSwitched"]
                                                else ""))
    print("  sum of single-section marginals %s, remainder %s" % (_fmt(m["sumOfSingleMarginals"]),
                                                                 _fmt(m["remainder"])))


def print_compressor(r):
    print("%s stored %s B" % (r["hash"], _fmt(r["storedGz"])))
    for run in r["runs"]:
        print("  %-8s %s B winner %-6s identical %s" % (run["mode"], _fmt(run["bytes"]), run["winner"],
                                                       run["identicalToStored"]))
    print("  " + r["verdict"])


def print_estimate(e):
    for r in e["files"]:
        print("  %+5d  (%d -> %d, %d examples not counted)  %s" % (r["delta"], r["base"], r["head"], r["examples"],
                                                                  r["file"]))
    print("declarations %+d (added %d, removed %d); examples seen %d (not atlas nodes); "
          "notation-like commands %d (may add auxiliary nodes; not counted)" % (
              e["declarationDelta"], e["added"], e["removed"], e["examplesSeen"], e["auxiliaryCommandsSeen"]))
    for r in e["bytes"]:
        print("  estimate %s B at %s B/node (%s)" % (_fmt(r["estimate"]), r["bytesPerNode"], r["source"]))
    if "budget" in e:
        b = e["budget"]
        print("  budget headroom at %s: %s B" % (b["target"], _fmt(b["headroom"])))
        for r in b["after"]:
            print("    after estimate at %s B/node: %s B" % (r["bytesPerNode"], _fmt(r["headroomAfter"])))
    if "calibration" in e:
        c = e["calibration"]
        print("  calibration vs %s: %d modules, keywords %d, atlas nodes %d, max |diff| %d, histogram %s" % (
            c["target"], c["matched"], c["keywordCount"], c["atlasNodes"], c["maxAbsDifference"],
            c["differenceHistogram"]))


# ------------------------------------------------------------------ CLI
def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    sub = ap.add_subparsers(dest="cmd", required=True)
    p = sub.add_parser("summary")
    p.add_argument("target")
    p.add_argument("--top", type=int, default=25)
    p.add_argument("--all-modules", action="store_true", help="list every module, not only the --top N")
    p.add_argument("--json", action="store_true")
    p = sub.add_parser("delta")
    p.add_argument("old")
    p.add_argument("new")
    p.add_argument("--top", type=int, default=25)
    p.add_argument("--module-list", help="file with one module name per line, reported as a group")
    p.add_argument("--reproduce", default="", help="comma-separated modes: " + ",".join(MODES))
    p.add_argument("--zopfli-python")
    p.add_argument("--json", action="store_true")
    p = sub.add_parser("marginal")
    p.add_argument("target")
    p.add_argument("--mode", choices=MODES, default="zlib")
    p.add_argument("--sections", default="", help="comma-separated tags; join tags with + to zero a group")
    p.add_argument("--jobs", type=int, default=1)
    p.add_argument("--zopfli-python")
    p.add_argument("--json", action="store_true")
    p = sub.add_parser("compressor")
    p.add_argument("target")
    p.add_argument("--modes", default=",".join(MODES))
    p.add_argument("--zopfli-python")
    p.add_argument("--json", action="store_true")
    p = sub.add_parser("estimate")
    p.add_argument("files", nargs="*")
    p.add_argument("--base")
    p.add_argument("--head")
    p.add_argument("--repo", default=".")
    p.add_argument("--prefix", help="source pathspec prefix for --base (default: the builder's LEAN_DIR; '' = all)")
    p.add_argument("--bytes-per-node", type=float, action="append", default=[])
    p.add_argument("--measured", nargs=2, metavar=("OLD", "NEW"))
    p.add_argument("--budget-target")
    p.add_argument("--against")
    p.add_argument("--json", action="store_true")
    a = ap.parse_args(argv)

    def emit(obj, printer, *extra):
        if a.json:
            print(json.dumps(obj, indent=1, sort_keys=True, default=str))
        else:
            printer(obj, *extra)

    if a.cmd == "summary":
        atlas = load_target(a.target)
        s = summary(atlas, top=0 if a.all_modules else a.top)
        emit(s, print_summary, a.top)
        return 0 if s["layout"]["ok"] and s["manifestAgrees"] is not False else 1
    if a.cmd == "delta":
        names = None
        if a.module_list:
            names = [ln.strip() for ln in Path(a.module_list).read_text(encoding="utf-8").splitlines() if ln.strip()]
        modes = [m for m in a.reproduce.split(",") if m]
        for m in modes:
            if m not in MODES:
                raise SystemExit("unknown mode " + m)
        d = delta(load_target(a.old), load_target(a.new), names, modes, a.zopfli_python)
        emit(d, print_delta, a.top)
        return 0 if d["modules"]["equalsDeclDelta"] else 1
    if a.cmd == "marginal":
        groups = [tuple(g.split("+")) for g in a.sections.split(",") if g] or None
        m = marginal(load_target(a.target), a.mode, groups, a.jobs, a.zopfli_python)
        emit(m, print_marginal)
        return 0 if m["allPathsPreserved"] else 1
    if a.cmd == "compressor":
        modes = [m for m in a.modes.split(",") if m]
        for m in modes:
            if m not in MODES:
                raise SystemExit("unknown mode " + m)
        r = identify(load_target(a.target), modes, a.zopfli_python)
        emit(r, print_compressor)
        return 0
    if a.cmd == "estimate":
        if not a.files and not a.base:
            raise SystemExit("estimate needs FILE... or --base REV")
        e = estimate(a.files, a.base, a.head, a.repo, a.bytes_per_node, a.measured, a.budget_target, a.against,
                     a.prefix)
        emit(e, print_estimate)
        return 0
    return 2


if __name__ == "__main__":
    sys.exit(main())
