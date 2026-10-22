#!/usr/bin/env python3
"""Compare exact previous/new transport on the full captured release payload."""
import gzip
import hashlib
import importlib.util
import json
from pathlib import Path
import statistics
import struct
import sys
import time
import zlib

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(ROOT / "scripts"))
spec = importlib.util.spec_from_file_location("atlas", ROOT / "scripts/build-proof-atlas.py")
atlas = importlib.util.module_from_spec(spec)
spec.loader.exec_module(atlas)


def sha(data):
    return hashlib.sha256(data).hexdigest()


def previous(blob):
    choices = [gzip.compress(blob, compresslevel=9, mtime=0)]
    for level in (5, 6, 7, 9):
        obj = zlib.compressobj(level=9, wbits=31, memLevel=level)
        choices.append(obj.compress(blob) + obj.flush())
    best = min(choices, key=len)
    return best[:9] + b"\xff" + best[10:]


blob = (HERE / "scratch/release.bin").read_bytes()
timings, outputs = {}, {}
for name, fn in (("previous", previous), ("section_candidates", atlas.compress_atlas_gzip)):
    durations, packed = [], []
    for _ in range(3):
        start = time.perf_counter()
        result = fn(blob)
        durations.append(time.perf_counter() - start)
        packed.append(result)
        assert gzip.decompress(result) == blob
    assert packed[0] == packed[1] == packed[2]
    timings[name] = {"seconds": durations, "median_seconds": statistics.median(durations)}
    outputs[name] = {"bytes": len(packed[0]), "sha256": sha(packed[0])}
    (HERE / "scratch" / (name + ".bin.gz")).write_bytes(packed[0])
assert outputs["section_candidates"]["bytes"] <= outputs["previous"]["bytes"]
assert outputs["section_candidates"]["bytes"] <= atlas.GZ_BUDGET
_, header, count, _ = struct.unpack_from("<HHII", blob, 4)
sections = []
for i in range(count):
    tag, dtype, cols, pad, n, off, length, crc = struct.unpack_from("<4sBBHIIII", blob, header + 24 * i)
    sections.append({"tag": tag.decode("ascii"), "rows": n, "bytes": length,
                     "sha256": sha(blob[off:off + length])})
report = {"raw_bytes": len(blob), "raw_sha256": sha(blob), "zlib_runtime": zlib.ZLIB_RUNTIME_VERSION,
          "budget_bytes_unchanged": atlas.GZ_BUDGET,
          "recognized_boundaries": len(atlas._patl_section_starts(blob)),
          "outputs": outputs, "timings": timings,
          "saved_bytes": outputs["previous"]["bytes"] - outputs["section_candidates"]["bytes"],
          "headroom_bytes": atlas.GZ_BUDGET - outputs["section_candidates"]["bytes"],
          "exact_roundtrip_all_runs": True, "deterministic_all_runs": True,
          "all_sections_preserved": sections}
(HERE / "payload-equivalence.json").write_text(json.dumps(report, indent=2) + "\n")
print(json.dumps({k: v for k, v in report.items() if k != "all_sections_preserved"}, indent=2))
