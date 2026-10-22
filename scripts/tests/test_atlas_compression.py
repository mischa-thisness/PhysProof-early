#!/usr/bin/env python3
"""Lossless Atlas gzip transport regressions; no build, network or source writes."""
import gzip
import importlib.util
from pathlib import Path
import random
import struct
import sys
import unittest

SCRIPTS = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(SCRIPTS))
spec = importlib.util.spec_from_file_location("build_proof_atlas", SCRIPTS / "build-proof-atlas.py")
atlas = importlib.util.module_from_spec(spec)
spec.loader.exec_module(atlas)


class AtlasCompressionTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        fixture = next((SCRIPTS.parent / "tests/fixtures/atlas").glob("atlas-*.bin"))
        cls.payloads = {
            "empty": b"",
            "single": b"\x00",
            "byte_alphabet": bytes(range(256)) * 100,
            "incompressible": random.Random(0).randbytes(65536),
            "real_patlv1_fixture": fixture.read_bytes(),
            "mixed_columns": b"".join(struct.pack("<I", i % 137) for i in range(20000))
                + b"".join(("PhysProof.Analysis.example_%d\0" % i).encode() for i in range(2000)),
        }

    def test_gzip_readers_recover_every_original_byte(self):
        for name, payload in self.payloads.items():
            with self.subTest(name=name):
                packed = atlas.compress_atlas_gzip(payload)
                self.assertEqual(gzip.decompress(packed), payload)
                self.assertEqual(struct.unpack("<I", packed[-4:])[0], len(payload))

    def test_reproducible_header_and_output(self):
        for name, payload in self.payloads.items():
            with self.subTest(name=name):
                packed = atlas.compress_atlas_gzip(payload)
                self.assertEqual(packed, atlas.compress_atlas_gzip(payload))
                self.assertEqual(packed[:4], b"\x1f\x8b\x08\x00")
                self.assertEqual(packed[4:8], b"\x00" * 4)
                self.assertEqual(packed[9], 255)

    def test_never_larger_than_previous_transport(self):
        for name, payload in self.payloads.items():
            with self.subTest(name=name):
                self.assertLessEqual(len(atlas.compress_atlas_gzip(payload)),
                                     len(gzip.compress(payload, compresslevel=9, mtime=0)))

    def test_existing_transport_budget_is_preserved(self):
        self.assertEqual(atlas.GZ_BUDGET, 768 * 1024)


if __name__ == "__main__":
    unittest.main()
