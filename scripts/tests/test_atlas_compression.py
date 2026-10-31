#!/usr/bin/env python3
"""Lossless Atlas gzip transport regressions; no build, network or source writes."""
import gzip
import importlib.util
import os
from pathlib import Path
import random
import struct
import sys
import tempfile
import unittest
from unittest.mock import patch
import zlib

SCRIPTS = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(SCRIPTS))
spec = importlib.util.spec_from_file_location("build_proof_atlas", SCRIPTS / "build-proof-atlas.py")
atlas = importlib.util.module_from_spec(spec)
spec.loader.exec_module(atlas)


def previous_transport(payload):
    """The complete 1.1.3 candidate set, including the prior memory-level search."""
    candidates = [gzip.compress(payload, compresslevel=9, mtime=0)]
    for memory in (5, 6, 7, 9):
        compressor = zlib.compressobj(level=9, wbits=31, memLevel=memory)
        candidates.append(compressor.compress(payload) + compressor.flush())
    best = min(candidates, key=len)
    return best[:9] + b"\xff" + best[10:]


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
        cls.fixture = fixture.read_bytes()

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
                                     len(previous_transport(payload)))

    def test_recognizes_actual_container_section_boundaries(self):
        _, header, count, _ = struct.unpack_from("<HHII", self.fixture, 4)
        offsets = {struct.unpack_from("<I", self.fixture, header + i * 24 + 12)[0]
                   for i in range(count)}
        expected = tuple(sorted(p for p in offsets if 0 < p < len(self.fixture)))
        self.assertTrue(expected)
        self.assertEqual(atlas._patl_section_starts(self.fixture), expected)

    def test_non_patls_keep_exact_previous_transport(self):
        for name, payload in self.payloads.items():
            if name == "real_patlv1_fixture":
                continue
            with self.subTest(name=name):
                self.assertEqual(atlas._patl_section_starts(payload), ())
                self.assertEqual(atlas.compress_atlas_gzip(payload), previous_transport(payload))

    def test_malformed_directories_and_crc_fall_back_losslessly(self):
        def change(offset, fmt, value):
            result = bytearray(self.fixture)
            struct.pack_into(fmt, result, offset, value)
            return bytes(result)

        header = atlas.AF.HEADER_LEN
        first = struct.unpack_from("<4sBBHIIII", self.fixture, header)
        missing_required = bytearray(self.fixture)
        # Replace POLR with a correctly shaped optional byte column of equal length.
        struct.pack_into("<4sBBHIIII", missing_required, header,
                         b"EMPR", 0, 1, 0, first[6], first[5], first[6], first[7])
        cases = {
            "short_header": b"PATL",
            "truncated_table": self.fixture[:header + 5],
            "unsupported_version": change(4, "<H", 3),
            "wrong_header_size": change(6, "<H", 8),
            "excessive_count": change(8, "<I", 0xFFFFFFFF),
            "empty_directory": change(8, "<I", 0),
            "header_reserved": change(12, "<I", 1),
            "unknown_tag": change(header, "<4s", b"NEXT"),
            "non_ascii_tag": change(header, "<4s", b"\xffBAD"),
            "duplicate_tag": change(header + 24, "<4s", first[0]),
            "wrong_dtype": change(header + 4, "<B", 255),
            "wrong_columns": change(header + 5, "<B", 0),
            "row_reserved": change(header + 6, "<H", 1),
            "inside_table": change(header + 12, "<I", 0),
            "past_end": change(header + 12, "<I", len(self.fixture) + 8),
            "unaligned": change(header + 12, "<I", first[5] + 1),
            "wrong_length": change(header + 16, "<I", first[6] + 1),
            "wrong_crc": change(header + 20, "<I", first[7] ^ 1),
            "truncated_payload": self.fixture[:-1],
            "trailing_bytes": self.fixture + b"extra",
            "missing_required": bytes(missing_required),
        }
        for name, payload in cases.items():
            with self.subTest(name=name):
                self.assertEqual(atlas._patl_section_starts(payload), ())
                packed = atlas.compress_atlas_gzip(payload)
                self.assertEqual(packed, previous_transport(payload))
                self.assertEqual(gzip.decompress(packed), payload)

    @unittest.skipUnless(os.environ.get("PHYSPROOF_ATLAS_COMPRESSION_BLOB"),
                         "optional full release blob supplied by the evidence run")
    def test_full_release_blob_roundtrip_determinism_and_budget(self):
        payload = Path(os.environ["PHYSPROOF_ATLAS_COMPRESSION_BLOB"]).read_bytes()
        self.assertTrue(atlas._patl_section_starts(payload))
        packed = atlas.compress_atlas_gzip(payload)
        self.assertEqual(gzip.decompress(packed), payload)
        self.assertEqual(packed, atlas.compress_atlas_gzip(payload))
        self.assertLessEqual(len(packed), len(previous_transport(payload)))
        self.assertLessEqual(len(packed), atlas.GZ_BUDGET)

    def test_transport_budget_is_one_mib(self):
        # Raised from 768 KiB on 2026-10-31; see docs/ATLAS-COMPRESSION.md.
        self.assertEqual(atlas.GZ_BUDGET, 1024 * 1024)
        self.assertEqual(atlas.ZOPFLI_ABOVE, 768 * 1024)

    def test_optional_tool_absent_never_runs_a_subprocess(self):
        with patch.object(atlas.os.path, "isfile", return_value=False), \
                patch.object(atlas.subprocess, "run") as run:
            self.assertIsNone(atlas._optional_zopfli_gzip(self.fixture))
            run.assert_not_called()

    def optional_result(self, packed, returncode=0):
        result = atlas.subprocess.CompletedProcess([], returncode, packed)
        with patch.object(atlas.os.path, "isfile", return_value=True), \
                patch.object(atlas.os, "access", return_value=True), \
                patch.object(atlas.subprocess, "run", return_value=result) as run:
            actual = atlas._optional_zopfli_gzip(self.fixture)
            self.assertEqual(run.call_args.kwargs["input"], self.fixture)
            self.assertEqual(run.call_args.kwargs["timeout"], 120)
            return actual

    def test_optional_tool_normalizes_header_and_preserves_payload(self):
        packed = gzip.compress(self.fixture, mtime=123)
        actual = self.optional_result(packed)
        self.assertIsNotNone(actual)
        self.assertEqual(gzip.decompress(actual), self.fixture)
        self.assertEqual(actual[4:8], b"\0" * 4)
        self.assertEqual(actual[9], 255)

    def test_optional_tool_rejects_failures_corruption_and_extra_members(self):
        packed = gzip.compress(self.fixture, mtime=0)
        broken_crc = bytearray(packed)
        broken_crc[-8] ^= 1
        cases = [b"not gzip", packed[:-1], bytes(broken_crc), packed + b"trailing",
                 packed + gzip.compress(b""), gzip.compress(b"wrong payload")]
        for candidate in cases:
            with self.subTest(candidate_length=len(candidate)):
                self.assertIsNone(self.optional_result(candidate))
        self.assertIsNone(self.optional_result(packed, returncode=1))

    def test_optional_tool_timeout_retains_fallback(self):
        with patch.object(atlas.os.path, "isfile", return_value=True), \
                patch.object(atlas.os, "access", return_value=True), \
                patch.object(atlas.subprocess, "run",
                             side_effect=atlas.subprocess.TimeoutExpired("zopfli", 120)):
            self.assertIsNone(atlas._optional_zopfli_gzip(self.fixture))

    def test_optional_candidate_only_runs_when_valid_payload_exceeds_budget(self):
        with patch.object(atlas, "_optional_zopfli_gzip", return_value=None) as fallback:
            baseline = atlas.compress_atlas_gzip(self.fixture)
            fallback.assert_not_called()
            with patch.object(atlas, "GZ_BUDGET", len(baseline) - 1):
                self.assertEqual(atlas.compress_atlas_gzip(self.fixture), baseline)
                fallback.assert_called_once_with(self.fixture)
            fallback.reset_mock()
            with patch.object(atlas, "GZ_BUDGET", 0):
                atlas.compress_atlas_gzip(b"not a PATL graph")
                fallback.assert_not_called()

    def test_larger_optional_candidate_never_replaces_existing_output(self):
        with patch.object(atlas, "_optional_zopfli_gzip", return_value=None):
            baseline = atlas.compress_atlas_gzip(self.fixture)
        with patch.object(atlas, "GZ_BUDGET", 0), \
                patch.object(atlas, "_optional_zopfli_gzip", return_value=baseline + b"x"):
            self.assertEqual(atlas.compress_atlas_gzip(self.fixture), baseline)


class AtlasFormatTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.tmp = tempfile.TemporaryDirectory(prefix="atlas-format-")
        cls.blobs = {}
        for version in (1, 2):
            out = Path(cls.tmp.name) / str(version)
            h, _ = atlas.AF.write_fixture(out, empirical=True, version=version)
            cls.blobs[version] = (out / ("atlas-%s.bin" % h)).read_bytes()

    @classmethod
    def tearDownClass(cls):
        cls.tmp.cleanup()

    def test_five_sections_only_and_every_logical_byte_preserved(self):
        _, old, old_meta = atlas.AF.parse_atlas_bin(self.blobs[1])
        version, new, new_meta = atlas.AF.parse_atlas_bin(self.blobs[2])
        self.assertEqual(version, 2)
        self.assertEqual(old, new)
        self.assertEqual(old_meta, new_meta)
        _, rows = atlas.AF.atlas_directory(self.blobs[2])
        self.assertEqual({r[0] for r in rows if r[3]}, set(atlas.AF.ROW_BYTE_PLANE_SECTIONS))
        self.assertTrue(atlas._patl_section_starts(self.blobs[2]))
        for row in rows:
            self.assertEqual(zlib.crc32(new[row[0]]) & 0xffffffff, row[7])
        for version in (1, 2):
            h = __import__('hashlib').sha256(self.blobs[version]).hexdigest()[:12]
            values, metadata = atlas.read_atlas_bin(Path(self.tmp.name) / str(version) / ("atlas-%s.bin" % h))
            if version == 1:
                previous = (values, metadata)
            else:
                self.assertEqual(previous, (values, metadata))
            self.assertEqual(gzip.decompress(atlas.compress_atlas_gzip(self.blobs[version])), self.blobs[version])

    def test_arbitrary_bits_and_empty_singleton_rows_are_reversible(self):
        rng = random.Random(1014)
        for width in (1, 2, 4, 8, 12):
            for count in (0, 1, 2, 257):
                with self.subTest(width=width, count=count):
                    raw = rng.randbytes(width * count)
                    encoded = atlas.AF.row_byte_plane(raw, width)
                    self.assertEqual(encoded, bytes(raw[i * width + j] for j in range(width) for i in range(count)))
                    self.assertEqual(atlas.AF.row_byte_plane(encoded, width, inverse=True), raw)
        for width, raw in ((0, b""), (3, b"1234")):
            with self.assertRaises(ValueError):
                atlas.AF.row_byte_plane(raw, width)

    def test_v2_rejects_unknown_encoding_corruption_and_huge_lengths(self):
        blob = self.blobs[2]
        _, rows = atlas.AF.atlas_directory(blob)
        first = rows[0]
        cases = []
        for off, fmt, value in ((4, "<H", 3), (12, "<I", 1), (22, "<H", 2),
                                (24, "<I", 0xffffffff), (28, "<I", 0),
                                (32, "<I", 0xffffffff), (40 + 12, "<I", first[5])):
            corrupt = bytearray(blob)
            struct.pack_into(fmt, corrupt, off, value)
            cases.append(bytes(corrupt))
        corrupt = bytearray(blob)
        corrupt[first[5]] ^= 1
        cases += [bytes(corrupt), blob[:8], blob[:-1]]
        for corrupt in cases:
            with self.subTest(header=corrupt[:40]):
                with self.assertRaises(ValueError):
                    atlas.AF.parse_atlas_bin(corrupt)
        # A raw-v2 graph is valid too; changing the version alone must not imply shuffling.
        raw_v2 = bytearray(self.blobs[1])
        struct.pack_into("<H", raw_v2, 4, 2)
        self.assertEqual(atlas.AF.parse_atlas_bin(raw_v2)[1:], atlas.AF.parse_atlas_bin(self.blobs[1])[1:])


if __name__ == "__main__":
    unittest.main()
