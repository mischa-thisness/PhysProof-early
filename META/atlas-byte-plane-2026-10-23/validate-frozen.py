#!/usr/bin/env python3
"""Reproduce lossless codec evidence from an existing v1 payload; no graph regeneration.

python3 META/atlas-byte-plane-2026-10-23/validate-frozen.py INPUT.bin OUTPUT_DIR
Then set PHYSPROOF_ATLAS_REFERENCE_BLOB=INPUT.bin and
PHYSPROOF_ATLAS_COMPRESSION_BLOB=OUTPUT_DIR/atlas-v2.bin when running
node tests/atlas-format-roundtrip.mjs and the Python compression suite.
"""
import gzip
import hashlib
import importlib.util
import json
from pathlib import Path
import sys

root = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(root / "scripts"))
import atlas_format as AF

spec = importlib.util.spec_from_file_location("atlas_builder", root / "scripts/build-proof-atlas.py")
builder = importlib.util.module_from_spec(spec)
spec.loader.exec_module(builder)
source, output = Path(sys.argv[1]), Path(sys.argv[2])
raw = source.read_bytes()
version, rows = AF.atlas_directory(raw)
assert version == 1
_, sections, meta = AF.parse_atlas_bin(raw)
encoded = {}
for version in (1, 2):
    writer = AF.AtlasWriter(version=version)
    # Retain the exact logical bytes instead of unpacking/repacking floats.
    writer._secs = [(r[0], list(AF.DTYPE)[r[1]], r[2], r[4], sections[r[0]]) for r in rows]
    encoded[version] = writer.finish()
assert encoded[1] == raw
assert AF.parse_atlas_bin(encoded[2])[1:] == (sections, meta)
packed = builder.compress_atlas_gzip(encoded[2])
assert gzip.decompress(packed) == encoded[2]
assert len(packed) <= builder.GZ_BUDGET
output.mkdir(parents=True, exist_ok=True)
for name, data in (("atlas-v2.bin", encoded[2]), ("atlas-v2.bin.gz", packed)):
    with (output / name).open("xb") as f:
        f.write(data)
print(json.dumps({"input_sha256": hashlib.sha256(raw).hexdigest(),
                  "v2_sha256": hashlib.sha256(encoded[2]).hexdigest(),
                  "raw_bytes": len(raw), "gzip_bytes": len(packed),
                  "headroom": builder.GZ_BUDGET - len(packed),
                  "sections": len(rows), "whole_v1_byte_roundtrip": True}, indent=2))
