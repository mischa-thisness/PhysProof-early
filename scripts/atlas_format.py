#!/usr/bin/env python3
"""Proof Atlas binary contract ("PATL" v1/v2) — Python mirror, reader and writer.

MIRROR of dashboard/src/atlas/data/format.js. The two must agree exactly;
tests/atlas-format-roundtrip.mjs compares `contract_snapshot()` with the JS
`contractSnapshot()` and round-trips a fixture written here through the JS
parser. Change both together and bump VERSION.

Usage as a library:
    from atlas_format import AtlasWriter, STATUS, KIND, TRUST, FLAG
    w = AtlasWriter()
    w.add('POLR', 'u16', 2, flat_list_of_uint16)   # cols=2 -> len must be 2*N
    ...
    blob = w.finish()          # bytes; header + table + aligned sections
    hash12 = w.hash            # 12-hex sha256 of blob

`python3 scripts/atlas_format.py --write-fixture DIR [--empirical] [--version 1|2]` writes a small
deterministic 2-module fixture (atlas-<hash>.bin + manifest.json) for the
round-trip test (default v1; `--empirical` adds the optional EMP* sections + manifest.validation);
`--snapshot` prints the contract as JSON.
"""
from __future__ import annotations

import hashlib
import json
import math
import os
import struct
import sys
import zlib

MAGIC = b"PATL"
VERSION = 2
SUPPORTED_VERSIONS = (1, 2)
ENCODING = {"RAW": 0, "ROW_BYTE_PLANE": 1}
ROW_BYTE_PLANE_SECTIONS = ("BRTH", "CLUS", "EOFF", "ETGT", "FANI", "FANO", "LINE", "LOC", "MCNT", "MEOF", "METG", "MEWT", "MFIL", "MNAM", "MODL", "MOFF", "MPOS", "NAME", "POLR", "PROV", "SOFF", "STGT", "STRO")
HEADER_LEN = 16
TABLE_ROW = 24
MANIFEST_SCHEMA = "proof-atlas-v1"
MANIFEST_PATH = "/api/atlas/manifest/v2"
MANIFEST_KEY = "atlas:manifest:v2"

DTYPE = {"u8": 0, "u16": 1, "u32": 2, "f32": 3, "i16": 4}
_STRUCT = {"u8": "B", "u16": "H", "u32": "I", "f32": "f", "i16": "h"}
_SIZE = {"u8": 1, "u16": 2, "u32": 4, "f32": 4, "i16": 2}

# tag -> (dtype, cols, required, group)   — keep in sync with format.js SECTIONS
SECTIONS = {
    "POLR": ("u16", 2, True, "node"), "DPTH": ("u8", 1, True, "node"), "HGHT": ("u8", 1, True, "node"),
    "REGN": ("u8", 1, True, "node"), "CLUS": ("u16", 1, True, "node"), "MODL": ("u16", 1, True, "node"),
    "KIND": ("u8", 1, True, "node"), "STAT": ("u8", 1, True, "node"), "TRST": ("u8", 1, True, "node"),
    "FLAG": ("u8", 1, True, "node"), "LOC": ("u16", 1, True, "node"), "FANI": ("u16", 1, True, "node"),
    "FANO": ("u16", 1, True, "node"), "BRTH": ("u16", 1, True, "node"), "PROV": ("u16", 1, True, "node"),
    "LINE": ("u16", 1, True, "node"), "NAME": ("u32", 1, True, "node"),
    # ---- the empirical layer (s888): OPTIONAL per-node sections. A client that predates them skips
    # unknown tags (format.js parseAtlasBin), and the writer only enforces required tags, so a bin
    # carrying them is readable by every published client — no VERSION bump. Absent iff the build
    # ran without data/experiment-benchmark.json; present (possibly all-zero) otherwise.
    "EMPR": ("u8", 1, False, "node"), "EMPQ": ("u8", 1, False, "node"),
    "EMPP": ("u8", 1, False, "node"), "EMPX": ("u8", 1, False, "node"),
    "EOFF": ("u32", 1, True, "edge"), "ETGT": ("u16", 1, True, "edge"),
    "SOFF": ("u32", 1, True, "star"), "STGT": ("u16", 1, True, "star"),
    "MNAM": ("u32", 1, True, "module"), "MFIL": ("u32", 1, True, "module"), "MREG": ("u8", 1, True, "module"),
    "MCLU": ("u16", 1, True, "module"), "MPOS": ("u16", 2, True, "module"), "MCNT": ("u16", 1, True, "module"),
    "MTIR": ("u8", 1, True, "module"), "MPHS": ("u8", 1, True, "module"), "MBRT": ("u16", 1, True, "module"),
    "MLST": ("u16", 1, True, "module"), "MOFF": ("u32", 1, True, "module"), "MEOF": ("u32", 1, True, "module"),
    "METG": ("u16", 1, True, "module"), "MEWT": ("u16", 1, True, "module"),
    "CNAM": ("u32", 1, True, "cluster"), "CREG": ("u8", 1, True, "cluster"), "CANG": ("f32", 2, True, "cluster"),
    "CCNT": ("u16", 1, True, "cluster"), "COFF": ("u16", 1, True, "cluster"),
    "RNAM": ("u32", 1, True, "region"), "RSLG": ("u32", 1, True, "region"), "RGLS": ("u32", 1, True, "region"),
    "RANG": ("f32", 2, True, "region"), "RCNT": ("u16", 1, True, "region"), "ROFF": ("u16", 1, True, "region"),
    "RING": ("f32", 1, True, "ring"),
    "STRB": ("u8", 1, True, "string"), "STRO": ("u32", 1, True, "string"),
}

STATUS = {
    "AXIOM": 0, "SORRY_OPEN": 1, "SORRY_PERMANENT": 2, "SORRY_TAINTED": 3, "VACUOUS": 4,
    "AXIOM_DISCHARGED": 5, "CONDITIONAL_FORM": 6, "CARRIES_AXIOM": 7, "COMPILER_TRUSTED": 8,
    "KERNEL_PURE": 9, "DEF": 10, "STRUCTURE": 11, "INSTANCE": 12, "OPAQUE": 13, "OTHER": 14,
    "BEDROCK_STAR": 15, "BEDROCK_PLATE": 16, "UNCENSUSED": 17,
}
KIND = {
    "theorem": 0, "lemma": 1, "def": 2, "abbrev": 3, "structure": 4, "class": 5, "instance": 6,
    "axiom": 7, "inductive": 8, "opaque": 9, "other": 10, "star": 11, "plate": 12,
}
TRUST = {
    "KERNEL_PURE": 0, "MATHLIB_DEBT": 1, "PHYSICS_STANDARD": 2, "PHYSICS_EXTENDED": 3,
    "PLACEHOLDER": 4, "COMPILER_TRUSTED": 5, "SORRY": 6, "UNSTRATIFIED": 7, "UNCENSUSED": 255,
}
FLAG = {
    "CONDITIONAL_FORM": 1, "AXIOM_DISCHARGED": 2, "EXFALSO_VACUOUS": 4, "UNUSED_HYP": 8,
    "HAS_DOC": 16, "HAS_SORRY_RECORD": 32, "MILESTONE_FILE": 64, "PRIVATE": 128,
}
# ---- the empirical layer (s888): how a statement touches the world. Every value is a JOIN of
# existing artefacts (the experiment benchmark, the empirical-slack report, the kernel closures,
# the ilean edges) — nothing here is authored. See scripts/build-proof-atlas.py stage7b_empirical.
EMP_ROLE = {
    "none": 0, "measurement": 1, "datum_record": 2, "prediction": 3, "falsifier": 4, "negation": 5,
    "falsifier_chain": 6, "derived": 7, "triangle": 8, "anchored": 9, "covered_axiom": 10,
    "mutant_rejected": 11, "framework": 12,
}
# EMPQ bits 0-3: the empirical-slack discrimination class of the statement's primary claim
EMP_KLASS = {
    "unscored": 0, "DISCRIMINATING": 1, "WEAK": 2, "NON_DISCRIMINATING": 3, "UNFALSIFIABLE_BY_WIDTH": 4,
    "SELF_BANDED_TAUTOLOGY": 5, "UNDEFINED_ZERO_WIDTH": 6, "NEGATED_CLAIM": 7, "HYPOTHESIS_POSITION": 8,
    "unparsed": 9,
}
EMPQ = {"KLASS_MASK": 15, "CONTAINED": 16, "NEGATED": 32, "OWN_MISS": 64, "MUTANT": 128}
# EMPX: honesty bits — each one names a way the band-dot picture could overclaim if it were hidden
EMPX = {
    "OPEN_HIGH": 1, "OPEN_LOW": 2, "APPROX_ENDPOINT": 4, "EDGE_FROM_DATA": 8, "VIA_INSTANCE": 16,
    "DEFINITIONAL": 32, "DERIVED_LOCK_IN_FILE": 64, "ALSO_NEGATED": 128,
}
# EMPP: bead position of the datum along its declared band — 0 below lo, 1..253 inside, 254 above hi, 255 n/a
WORLD = {"R_MAX": 1000, "R_CORE": 90, "R_PLATES": 100, "R_MIN": 110}
NONE_U8, NONE_U16 = 255, 65535


def contract_snapshot():
    secs = {t: {"dtype": DTYPE[v[0]], "cols": v[1], "required": v[2], "group": v[3]} for t, v in SECTIONS.items()}
    return {"magic": MAGIC.decode(), "version": VERSION, "headerLen": HEADER_LEN, "tableRow": TABLE_ROW,
            "supportedVersions": list(SUPPORTED_VERSIONS), "encoding": ENCODING,
            "rowBytePlaneSections": list(ROW_BYTE_PLANE_SECTIONS),
            "sections": secs, "STATUS": STATUS, "KIND": KIND, "TRUST": TRUST, "FLAG": FLAG,
            "EMP_ROLE": EMP_ROLE, "EMP_KLASS": EMP_KLASS, "EMPQ": EMPQ, "EMPX": EMPX,
            "WORLD": WORLD, "manifestSchema": MANIFEST_SCHEMA,
            "manifestPath": MANIFEST_PATH, "manifestKey": MANIFEST_KEY}


def quant_polar(r, theta, r_max=WORLD["R_MAX"]):
    """(r, theta) -> (u16, u16) exactly as format.js dequantises."""
    rq = max(0, min(65535, int(round(r / r_max * 65535))))
    t = theta % (2 * math.pi)
    tq = max(0, min(65535, int(round(t / (2 * math.pi) * 65535))))
    return rq, tq


class StringTable:
    """Deduplicating string table -> STRB/STRO sections."""

    def __init__(self):
        self._idx = {}
        self._items = []

    def add(self, s):
        s = "" if s is None else str(s)
        i = self._idx.get(s)
        if i is None:
            i = len(self._items)
            self._idx[s] = i
            self._items.append(s)
        return i

    def __len__(self):
        return len(self._items)

    def encode(self):
        blobs = [s.encode("utf-8") for s in self._items]
        offs = [0]
        for b in blobs:
            offs.append(offs[-1] + len(b))
        return b"".join(blobs), offs


def row_byte_plane(data, width, *, inverse=False):
    """Transpose rows of bytes, without interpreting or rounding any numeric value.

    A row has `dtype_size * cols` bytes. Encoded byte j*n+i is logical byte
    i*width+j, so POLR separates r-low/r-high/theta-low/theta-high.
    """
    if width <= 0 or len(data) % width:
        raise ValueError("invalid byte-plane row width")
    n = len(data) // width
    if not inverse:
        return b"".join(data[j::width] for j in range(width))
    decoded = bytearray(len(data))
    for j in range(width):
        decoded[j::width] = data[j * n:(j + 1) * n]
    return bytes(decoded)


def atlas_directory(blob):
    """Validate the entire directory before decoding or allocating section arrays.

    Both versions retain the same section sizes and 8-byte alignment. The v1
    row's reserved u16 must be zero; v2 uses it for an explicit encoding code.
    Unknown tags remain readable, but unknown encodings never do.
    """
    if len(blob) < HEADER_LEN:
        raise ValueError("too short")
    if blob[:4] != MAGIC:
        raise ValueError("bad magic")
    version, header_len, count, reserved = struct.unpack_from("<HHII", blob, 4)
    if version not in SUPPORTED_VERSIONS:
        raise ValueError("unsupported version %d" % version)
    if header_len != HEADER_LEN or reserved or header_len + count * TABLE_ROW > len(blob):
        raise ValueError("bad header")
    previous_end = header_len + count * TABLE_ROW
    seen, rows = set(), []
    sizes = tuple(_SIZE.values())
    for i in range(count):
        tag, dtype, cols, encoding, n, off, length, crc = struct.unpack_from(
            "<4sBBHIIII", blob, header_len + i * TABLE_ROW)
        tag = tag.rstrip(b"\0").decode("ascii")
        if not tag or tag in seen:
            raise ValueError("empty or duplicate section " + tag)
        if dtype >= len(sizes) or not cols:
            raise ValueError("bad dtype/columns for " + tag)
        if encoding not in ENCODING.values() or (version == 1 and encoding):
            raise ValueError("unsupported encoding for " + tag)
        spec = SECTIONS.get(tag)
        if spec and (dtype != DTYPE[spec[0]] or cols != spec[1]):
            raise ValueError("section schema mismatch " + tag)
        if off < previous_end or off + length > len(blob):
            raise ValueError("section out of bounds/overlapping " + tag)
        if off % 8:
            raise ValueError("section misaligned " + tag)
        if length != n * cols * sizes[dtype]:
            raise ValueError("section length mismatch " + tag)
        rows.append((tag, dtype, cols, encoding, n, off, length, crc))
        seen.add(tag)
        previous_end = off + length
    if any(spec[2] and tag not in seen for tag, spec in SECTIONS.items()):
        raise ValueError("missing required section")
    return version, rows


def decode_section(blob, row):
    """Decode a validated directory row and verify its logical (unshuffled) CRC."""
    tag, dtype, cols, encoding, _n, off, length, crc = row
    data = blob[off:off + length]
    if encoding == ENCODING["ROW_BYTE_PLANE"]:
        data = row_byte_plane(data, tuple(_SIZE.values())[dtype] * cols, inverse=True)
    if zlib.crc32(data) & 0xFFFFFFFF != crc:
        raise ValueError("crc mismatch " + tag)
    return data


def parse_atlas_bin(blob):
    """Return version, exact logical section bytes, and (dtype, cols, count) metadata."""
    version, rows = atlas_directory(blob)
    sections = {row[0]: decode_section(blob, row) for row in rows}
    meta = {row[0]: (row[1], row[2], row[4]) for row in rows}
    return version, sections, meta


class AtlasWriter:
    def __init__(self, version=VERSION):
        if version not in SUPPORTED_VERSIONS:
            raise ValueError("unsupported version %d" % version)
        self.version = version
        self._secs = []  # (tag, dtype, cols, count, bytes)
        self.hash = None

    def add(self, tag, dtype, cols, values):
        if tag not in SECTIONS:
            raise ValueError("unknown section tag %r" % tag)
        exp_dtype, exp_cols, _req, _grp = SECTIONS[tag]
        if dtype != exp_dtype or cols != exp_cols:
            raise ValueError("section %s expects (%s, %d), got (%s, %d)" % (tag, exp_dtype, exp_cols, dtype, cols))
        vals = list(values)
        if len(vals) % cols:
            raise ValueError("section %s: length %d not divisible by cols %d" % (tag, len(vals), cols))
        n = len(vals) // cols
        if dtype == "u8":
            data = bytes(bytearray(int(v) & 0xFF for v in vals))
        else:
            data = struct.pack("<%d%s" % (len(vals), _STRUCT[dtype]), *vals)
        self._secs.append((tag, dtype, cols, n, data))

    def add_bytes(self, tag, raw):
        """Raw utf-8 bytes for STRB."""
        exp_dtype, exp_cols, _r, _g = SECTIONS[tag]
        assert exp_dtype == "u8" and exp_cols == 1
        self._secs.append((tag, "u8", 1, len(raw), bytes(raw)))

    def finish(self):
        if len({s[0] for s in self._secs}) != len(self._secs):
            raise ValueError("duplicate sections")
        missing = [t for t, v in SECTIONS.items() if v[2] and t not in {s[0] for s in self._secs}]
        if missing:
            raise ValueError("missing required sections: %s" % ", ".join(missing))
        table_len = TABLE_ROW * len(self._secs)
        off = HEADER_LEN + table_len
        off = (off + 7) & ~7
        rows = []
        payload = bytearray()
        base = off
        for tag, dtype, cols, n, data in self._secs:
            cur = base + len(payload)
            pad = (-cur) % 8
            payload += b"\0" * pad
            cur += pad
            encoding = ENCODING["ROW_BYTE_PLANE"] if self.version == 2 and tag in ROW_BYTE_PLANE_SECTIONS else ENCODING["RAW"]
            rows.append((tag, dtype, cols, encoding, n, cur, len(data), zlib.crc32(data) & 0xFFFFFFFF))
            payload += row_byte_plane(data, _SIZE[dtype] * cols) if encoding else data
        head = bytearray()
        head += MAGIC
        head += struct.pack("<HHII", self.version, HEADER_LEN, len(self._secs), 0)
        for tag, dtype, cols, encoding, n, o, ln, crc in rows:
            head += struct.pack("<4sBBHIIII", tag.encode("ascii").ljust(4, b"\0"), DTYPE[dtype], cols, encoding, n, o, ln, crc)
        head += b"\0" * (base - len(head))
        blob = bytes(head) + bytes(payload)
        self.hash = hashlib.sha256(blob).hexdigest()[:12]
        return blob


# ------------------------------------------------------------------ fixture
def write_fixture(out_dir, empirical=False, version=1):
    """Deterministic 2-module, 2-region toy atlas exercising every section.

    `empirical=True` additionally writes the four OPTIONAL EMP* node sections and a
    `manifest.validation` block (the s888 empirical layer); the default output is
    byte-identical to the committed tests/fixtures/atlas so the round-trip test's
    byte-stability check keeps its meaning."""
    os.makedirs(out_dir, exist_ok=True)
    st = StringTable()
    # regions
    regions = [("Toy Analysis", "toy-analysis", "Operators and their spectra, in miniature"),
               ("Toy Physics", "toy-physics", "A tiny quantum sandbox")]
    clusters = [("toy-operators", 0), ("toy-quantum", 1)]
    modules = [("Toy.Analysis.Op", "Toy/Analysis/Op.lean", 0, 0), ("Toy.Physics.Q", "Toy/Physics/Q.lean", 1, 1)]
    # decls: (name, module, kind, status, trust, flag, depth, line, loc, edges->targets by name)
    decls = [
        ("Toy.Op",            0, KIND["structure"], STATUS["STRUCTURE"],   TRUST["KERNEL_PURE"], FLAG["HAS_DOC"], 0, 10, 4, []),
        ("Toy.Op.selfAdj",    0, KIND["def"],       STATUS["DEF"],         TRUST["KERNEL_PURE"], 0, 1, 20, 3, ["Toy.Op"]),
        ("Toy.op_spectrum",   0, KIND["theorem"],   STATUS["KERNEL_PURE"], TRUST["KERNEL_PURE"], FLAG["HAS_DOC"], 2, 30, 12, ["Toy.Op", "Toy.Op.selfAdj"]),
        ("Toy.op_gap_axiom",  0, KIND["axiom"],     STATUS["AXIOM"],       TRUST["PHYSICS_STANDARD"], 0, 0, 50, 2, []),
        ("Toy.Q.state",       1, KIND["def"],       STATUS["DEF"],         TRUST["KERNEL_PURE"], 0, 1, 8, 3, ["Toy.Op"]),
        ("Toy.Q.gap",         1, KIND["theorem"],   STATUS["CARRIES_AXIOM"], TRUST["PHYSICS_STANDARD"], 0, 3, 20, 9, ["Toy.op_spectrum", "Toy.op_gap_axiom", "Toy.Q.state"]),
        ("Toy.Q.open_claim",  1, KIND["theorem"],   STATUS["SORRY_OPEN"],  TRUST["SORRY"], FLAG["HAS_SORRY_RECORD"], 4, 40, 6, ["Toy.Q.gap"]),
    ]
    stars = [("Real", 6), ("Complex", 3)]
    plates = [("Mathlib.Data", 7), ("Init", 5)]
    n_decl, n_star, n_plate = len(decls), len(stars), len(plates)
    N = n_decl + n_star + n_plate
    name_to_idx = {d[0]: i for i, d in enumerate(decls)}
    star_idx = {s[0]: n_decl + i for i, s in enumerate(stars)}
    plate_idx = {p[0]: n_decl + n_star + i for i, p in enumerate(plates)}
    max_depth = max(d[6] for d in decls)
    # rings: equal-ish spacing
    rmin, rmax = WORLD["R_MIN"], WORLD["R_MAX"]
    ring = [rmin + (rmax - rmin) * d / (max_depth + 1) for d in range(max_depth + 2)]
    # region sectors
    rang = [(-math.pi / 2, math.pi / 2), (math.pi / 2, 3 * math.pi / 2)]
    POLR = []; DPTH = []; HGHT = []; REGN = []; CLUS = []; MODL = []; KINDs = []; STAT = []; TRST = []; FLG = []
    LOC = []; FANI = [0] * N; FANO = []; BRTH = []; PROV = []; LINE = []; NAME = []
    for i, d in enumerate(decls):
        name, m, k, s, t, f, depth, line, loc, tg = d
        reg = modules[m][2]
        a0, a1 = rang[reg]
        theta = a0 + (a1 - a0) * (0.2 + 0.6 * (i % 3) / 2.0)
        r = ring[depth] + (ring[depth + 1] - ring[depth]) * 0.5
        POLR += list(quant_polar(r, theta))
        DPTH.append(depth); HGHT.append(max_depth - depth); REGN.append(reg); CLUS.append(modules[m][3]); MODL.append(m)
        KINDs.append(k); STAT.append(s); TRST.append(t); FLG.append(f); LOC.append(loc); FANO.append(len(tg))
        BRTH.append(100 + 10 * i); PROV.append(0); LINE.append(line); NAME.append(st.add(name))
        for tname in tg:
            FANI[name_to_idx[tname]] += 1
    for name, uses in stars:
        POLR += list(quant_polar(30, 0.3)); DPTH.append(NONE_U8); HGHT.append(NONE_U8); REGN.append(NONE_U8)
        CLUS.append(NONE_U16); MODL.append(NONE_U16); KINDs.append(KIND["star"]); STAT.append(STATUS["BEDROCK_STAR"])
        TRST.append(TRUST["KERNEL_PURE"]); FLG.append(0); LOC.append(0); FANI[star_idx[name]] = uses; FANO.append(0)
        BRTH.append(0); PROV.append(0); LINE.append(0); NAME.append(st.add(name))
    for name, uses in plates:
        POLR += list(quant_polar(WORLD["R_PLATES"], 1.0)); DPTH.append(NONE_U8); HGHT.append(NONE_U8); REGN.append(NONE_U8)
        CLUS.append(NONE_U16); MODL.append(NONE_U16); KINDs.append(KIND["plate"]); STAT.append(STATUS["BEDROCK_PLATE"])
        TRST.append(TRUST["KERNEL_PURE"]); FLG.append(0); LOC.append(0); FANI[plate_idx[name]] = uses; FANO.append(0)
        BRTH.append(0); PROV.append(0); LINE.append(0); NAME.append(st.add(name))
    # CSR internal edges
    EOFF = [0]; ETGT = []
    for i in range(N):
        if i < n_decl:
            tg = sorted(name_to_idx[t] for t in decls[i][9])
            ETGT += tg
        EOFF.append(len(ETGT))
    # star edges: every theorem cites Real, the gap also Complex + plate Init
    SOFF = [0]; STGT = []
    for i in range(N):
        if i < n_decl and decls[i][2] in (KIND["theorem"], KIND["def"]):
            t = [star_idx["Real"]]
            if decls[i][0] == "Toy.Q.gap":
                t += [star_idx["Complex"], plate_idx["Init"]]
            STGT += sorted(t)
        SOFF.append(len(STGT))
    # modules
    MNAM = [st.add(m[0]) for m in modules]; MFIL = [st.add(m[1]) for m in modules]
    MREG = [m[2] for m in modules]; MCLU = [m[3] for m in modules]
    MPOS = []; MCNT = []; MOFF = [0]
    for mi, m in enumerate(modules):
        idxs = [i for i, d in enumerate(decls) if d[1] == mi]
        MCNT.append(len(idxs))
        MOFF.append(MOFF[-1] + len(idxs))
        rs = [POLR[2 * i] for i in idxs]; ts = [POLR[2 * i + 1] for i in idxs]
        MPOS += [int(sum(rs) / len(rs)), int(sum(ts) / len(ts))]
    MTIR = [0, 1]; MPHS = [1, 3]; MBRT = [100, 130]; MLST = [850, 851]
    MEOF = [0, 0, 1]; METG = [0]; MEWT = [3]   # module 1 -> module 0 with 3 decl edges
    CNAM = [st.add(c[0]) for c in clusters]; CREG = [c[1] for c in clusters]
    CANG = [rang[0][0], rang[0][1], rang[1][0], rang[1][1]]; CCNT = [4, 3]; COFF = [0, 1, 2]
    RNAM = [st.add(r[0]) for r in regions]; RSLG = [st.add(r[1]) for r in regions]; RGLS = [st.add(r[2]) for r in regions]
    RANG = [rang[0][0], rang[0][1], rang[1][0], rang[1][1]]; RCNT = [4, 3]; ROFF = [0, 1, 2]
    strb, stro = st.encode()

    w = AtlasWriter(version=version)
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
    w.add("RING", "f32", 1, ring)
    # optional empirical sections: one node per role family, incl. a proved miss and a planted mutant
    EMPR = [0] * N; EMPQv = [0] * N; EMPP = [255] * N; EMPX_ = [0] * N
    emp_shard = {}
    if empirical:
        R_, Q_, X_, K_ = EMP_ROLE, EMPQ, EMPX, EMP_KLASS
        EMPR[0] = R_["framework"]
        EMPR[1] = R_["measurement"]
        EMPR[2] = R_["prediction"]; EMPQv[2] = K_["DISCRIMINATING"] | Q_["CONTAINED"]; EMPP[2] = 120
        EMPR[3] = R_["covered_axiom"]
        EMPR[4] = R_["datum_record"]
        EMPR[5] = R_["falsifier"]; EMPQv[5] = K_["NEGATED_CLAIM"] | Q_["NEGATED"] | Q_["OWN_MISS"]; EMPP[5] = 254
        EMPR[6] = R_["derived"]; EMPQv[6] = K_["WEAK"] | Q_["CONTAINED"]; EMPP[6] = 200; EMPX_[6] = X_["DERIVED_LOCK_IN_FILE"]
        emp_shard = {1: {"r": EMPR[1], "v": "121/50", "u": "1/5", "y": 2015, "doi": "10.0000/toy", "dom": "toy"},
                     2: {"r": EMPR[2], "k": "DISCRIMINATING", "m": -0.28, "b": ["0", "3"], "p": 120},
                     5: {"r": EMPR[5], "k": "NEGATED_CLAIM", "b": ["5", "6"], "p": 254},
                     6: {"r": EMPR[6], "k": "WEAK", "b": ["0", "3"], "p": 200}}
        w.add("EMPR", "u8", 1, EMPR); w.add("EMPQ", "u8", 1, EMPQv); w.add("EMPP", "u8", 1, EMPP); w.add("EMPX", "u8", 1, EMPX_)
    w.add_bytes("STRB", strb); w.add("STRO", "u32", 1, stro)
    blob = w.finish()
    bin_name = "atlas-%s.bin" % w.hash
    with open(os.path.join(out_dir, bin_name), "wb") as f:
        f.write(blob)
    manifest = {
        "schema": MANIFEST_SCHEMA, "version": version, "generated": "fixture", "hash": w.hash,
        "bin": {"url": "/api/atlas/bin/" + w.hash, "bytes": len(blob)},
        "counts": {"nodes": N, "decls": n_decl, "stars": n_star, "plates": n_plate, "modules": len(modules),
                   "clusters": len(clusters), "regions": len(regions), "edges": len(ETGT), "starEdges": len(STGT),
                   "maxDepth": max_depth},
        "sessionMax": 851, "world": WORLD,
        "enums": {"status": STATUS, "kind": KIND, "trust": TRUST, "flags": FLAG},
        "regions": [{"id": i, "name": r[0], "slug": r[1], "gloss": r[2], "count": RCNT[i]} for i, r in enumerate(regions)],
        "detail": [{"shard": "d%d" % i, "url": "/api/atlas/detail/%s/d%d" % (w.hash, i), "region": i} for i in range(len(regions))],
        "sources": {"fixture": True},
        "report": {"joinRate": 1.0},
    }
    if empirical:
        inv_role = {v: k for k, v in EMP_ROLE.items()}
        roles = {}
        for r in EMPR[:n_decl]:
            if r:
                roles[inv_role[r]] = roles.get(inv_role[r], 0) + 1
        manifest["enums"].update({"empRole": EMP_ROLE, "empKlass": EMP_KLASS, "empq": EMPQ, "empx": EMPX})
        manifest["validation"] = {
            "region": regions[0][1], "roles": roles,
            "klass": {"DISCRIMINATING": 1, "WEAK": 1, "NEGATED_CLAIM": 1},
            "verdict": {"inside": 2, "outside": 1, "ownMiss": 1, "mutant": 0, "unscored": 0},
            "margin": {"median": 0.15, "discriminating": 1, "weak": 1, "nonDiscriminating": 0, "byConstruction": 0, "scored": 2},
            "domains": {"toy": {"n": 1, "median": 0.15}},
            "derived": {"count": 1, "joined": 1, "filesWith": 1, "filesTotal": 2, "outsideScope": 0},
            "axioms": {"closure": 1, "matrix": 0, "total": 1},
            "join": {"experiments": 1.0, "claims": 1.0, "alsoAt": 1.0, "derived": 1.0},
            "sources": {"benchmark": "fixture", "slack": "fixture", "matrix": None, "hygiene": None,
                        "slackTrackedStale": False, "slackRefreshed": False},
            "stale": [],
        }
    with open(os.path.join(out_dir, "manifest.json"), "w") as f:
        json.dump(manifest, f, indent=1, sort_keys=True)
    # detail shards (tiny)
    for i in range(len(regions)):
        shard = {"nodes": {}, "modules": {}}
        for j, d in enumerate(decls):
            if modules[d[1]][2] == i:
                shard["nodes"][str(j)] = {"sig": "%s : Prop" % d[0], "trunc": False, "doc": "Toy docstring for %s." % d[0],
                                          "src": "%s:%d" % (modules[d[1]][1], d[7]), "closure": [], "marks": []}
                if j in emp_shard:
                    shard["nodes"][str(j)]["emp"] = emp_shard[j]
        for mi, m in enumerate(modules):
            if m[2] == i:
                shard["modules"][str(mi)] = {"label": m[0].split(".")[-1], "desc": "toy", "plain": "A toy module.",
                                             "plainConf": 80, "phase": MPHS[mi], "tier": MTIR[mi]}
        with open(os.path.join(out_dir, "detail-%s-d%d.json" % (w.hash, i)), "w") as f:
            json.dump(shard, f, sort_keys=True)
    return w.hash, len(blob)


if __name__ == "__main__":
    if "--snapshot" in sys.argv:
        print(json.dumps(contract_snapshot(), sort_keys=True))
    elif "--write-fixture" in sys.argv:
        out = sys.argv[sys.argv.index("--write-fixture") + 1]
        version = int(sys.argv[sys.argv.index("--version") + 1]) if "--version" in sys.argv else 1
        h, n = write_fixture(out, empirical=("--empirical" in sys.argv), version=version)
        print("fixture %s (%d bytes) -> %s" % (h, n, out))
    else:
        print(__doc__)
