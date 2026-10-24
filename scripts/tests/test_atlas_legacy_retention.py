#!/usr/bin/env python3
"""Offline legacy preservation: validate everything before PUT, retain exact bytes."""
import copy
import contextlib
import io
import gzip
import json
from pathlib import Path
import sys
import tempfile
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import atlas_legacy_retention as retention


class LegacyRetention(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        out = Path(self.tmp.name)
        old, _ = retention.AF.write_fixture(out, version=1)
        self.raw = (out / ("atlas-" + old + ".bin")).read_bytes()
        self.manifest = json.loads((out / "manifest.json").read_bytes())
        shards = []
        for r in range(2):
            shard = json.loads((out / ("detail-" + old + "-d%d.json" % r)).read_bytes())
            shard.update(schema="proof-atlas-detail-v1", region=r)
            shards.append(shard)
        self.h = retention.check.bundle_hasher()(self.raw, shards)
        packed = gzip.compress(self.raw, mtime=0)
        self.store = {"atlas:bin:" + self.h: packed}
        details = []
        for s in shards:
            s["hash"] = self.h
            r = s["region"]
            data = retention.check.canonical(s)
            self.store["atlas:detail:" + self.h + ":d%d" % r] = data
            details.append({"region": r, "shard": "d%d" % r,
                            "url": "/api/atlas/detail/" + self.h + "/d%d" % r, "bytes": len(data)})
        self.manifest.update(hash=self.h, detail=details)
        self.manifest["bin"] = {"url": "/api/atlas/bin/" + self.h, "bytes": len(self.raw), "gzBytes": len(packed)}
        self.store["atlas:manifest"] = retention.check.canonical(self.manifest)
        self.original = copy.deepcopy(self.store)
        self.events = []

    def get(self, key, limit):
        self.events.append(("get", key))
        value = self.store.get(key)
        self.assertTrue(value is None or len(value) <= limit)
        return value

    def metadata(self, key):
        self.events.append(("metadata", key))
        return {"name": key}

    def put(self, key, data):
        self.events.append(("put", key))
        self.assertEqual(data, self.original[key])
        self.assertNotIn("manifest", key)
        self.store[key] = data

    def test_complete_bundle_pinned_without_changing_any_byte_or_manifest(self):
        receipt = retention.retain_legacy(self.get, self.put, self.metadata)
        self.assertEqual(receipt["status"], "preserved")
        self.assertEqual(receipt["hash"], self.h)
        self.assertFalse(receipt["manifest_written"])
        self.assertEqual(len(receipt["preserved"]), 3)
        self.assertTrue(all(x["expiration"] is None for x in receipt["preserved"]))
        self.assertEqual(self.store, self.original)
        first_put = next(i for i, e in enumerate(self.events) if e[0] == "put")
        self.assertTrue(set(self.original) <= {e[1] for e in self.events[:first_put]})

    def test_absent_legacy_never_writes(self):
        self.store.clear()
        self.assertEqual(retention.retain_legacy(self.get, self.put, self.metadata)["status"], "absent")
        self.assertEqual(self.events, [("get", "atlas:manifest")])

    def test_missing_or_corrupt_assets_abort_before_any_put(self):
        for key in self.original:
            for missing in (False, True):
                with self.subTest(key=key, missing=missing):
                    self.store = copy.deepcopy(self.original)
                    self.events.clear()
                    if missing:
                        del self.store[key]
                    else:
                        self.store[key] = b"corrupt"
                    if missing and key == "atlas:manifest":
                        continue
                    with self.assertRaises((retention.check.Failure, ValueError, retention.zlib.error)):
                        retention.retain_legacy(self.get, self.put, self.metadata)
                    self.assertFalse(any(e[0] == "put" for e in self.events))

    def test_valid_but_wrong_detail_hash_fails_before_put(self):
        key = "atlas:detail:" + self.h + ":d0"
        s = json.loads(self.store[key])
        s["nodes"]["0"]["doc"] = "x" * len(s["nodes"]["0"]["doc"])
        self.store[key] = retention.check.canonical(s)
        with self.assertRaisesRegex(retention.check.Failure, "hash mismatch"):
            retention.retain_legacy(self.get, self.put, self.metadata)
        self.assertFalse(any(e[0] == "put" for e in self.events))

    def test_v2_manifest_is_never_retained_under_legacy_key(self):
        self.manifest["version"] = 2
        self.store["atlas:manifest"] = retention.check.canonical(self.manifest)
        with self.assertRaisesRegex(retention.check.Failure, "remain v1"):
            retention.retain_legacy(self.get, self.put, self.metadata)
        self.assertFalse(any(e[0] == "put" for e in self.events))

    def test_concatenated_gzip_rejected(self):
        self.store["atlas:bin:" + self.h] += gzip.compress(b"")
        with self.assertRaises(retention.check.Failure):
            retention.retain_legacy(self.get, self.put, self.metadata)
        self.assertFalse(any(e[0] == "put" for e in self.events))

    def test_put_failure_and_readback_mismatch_abort(self):
        with self.assertRaises(OSError):
            retention.retain_legacy(self.get, lambda *_: (_ for _ in ()).throw(OSError("mock failure")), self.metadata)
        def wrong_put(key, data):
            self.store[key] = data + b"corrupt"
        with self.assertRaisesRegex(retention.check.Failure, "readback mismatch"):
            retention.retain_legacy(self.get, wrong_put, self.metadata)

    def test_changed_manifest_before_or_during_preservation_aborts(self):
        for change_on in (2, 3):
            reads = 0
            self.events.clear()
            def get(key, limit):
                nonlocal reads
                value = self.get(key, limit)
                if key == "atlas:manifest":
                    reads += 1
                    if reads == change_on:
                        return value + b" "
                return value
            with self.assertRaisesRegex(retention.check.Failure, "manifest changed"):
                retention.retain_legacy(get, self.put, self.metadata)
            if change_on == 2:
                self.assertFalse(any(e[0] == "put" for e in self.events))

    def test_retained_or_unknown_expiration_blocks_preservation(self):
        for metadata in ({"name": "wrong"}, {}, None,
                         {"name": "atlas:bin:" + self.h, "expiration": 9999999999},
                         {"name": "atlas:bin:" + self.h, "expiration": None}):
            with self.subTest(metadata=metadata):
                with self.assertRaisesRegex(retention.check.Failure, "expiration removal"):
                    retention.retain_legacy(self.get, self.put, lambda _: metadata)

    def test_exact_key_listing_is_bounded_and_rejects_missing_ambiguous_results(self):
        headers = Path(self.tmp.name) / "headers"
        headers.write_text("Authorization: Bearer test-token\n")
        kv = retention.CloudflareKV("a" * 32, "b" * 32, headers)
        key = "atlas:bin:" + self.h
        with patch.object(kv, "request_url", return_value=b'{"success":true,"result":[{"name":"' + key.encode() + b'"}]}') as request:
            self.assertEqual(kv.key_metadata(key), {"name": key})
            url, limit = request.call_args.args
            self.assertTrue(url.endswith("/keys?prefix=" + retention.urllib.parse.quote(key, safe="") + "&limit=1000"))
            self.assertEqual(limit, retention.check.MAX_MANIFEST)
        for result in ([], [{"name": "other"}], [{"name": key}, {"name": key}]):
            with patch.object(kv, "request_url", return_value=json.dumps({"success": True, "result": result}).encode()):
                with self.assertRaises(retention.check.Failure):
                    kv.key_metadata(key)

    def test_key_listing_404_fails_with_bounded_json_and_no_traceback(self):
        headers = Path(self.tmp.name) / "headers"
        headers.write_text("Authorization: Bearer test-token\n")
        kv = retention.CloudflareKV("a" * 32, "b" * 32, headers)
        with patch.object(kv, "request_url", return_value=None):
            with self.assertRaisesRegex(retention.check.Failure, "HTTP 404"):
                kv.key_metadata("atlas:bin:" + self.h)
        output = io.StringIO()
        args = ["retain", "--account-id", "a" * 32, "--namespace-id", "b" * 32,
                "--headers-file", str(headers)]
        with patch.object(sys, "argv", args), patch.object(retention.CloudflareKV, "get", side_effect=self.get), \
             patch.object(retention.CloudflareKV, "put", side_effect=self.put), \
             patch.object(retention.CloudflareKV, "request_url", return_value=None), \
             contextlib.redirect_stdout(output):
            self.assertEqual(retention.main(), 1)
        self.assertLess(len(output.getvalue()), 500)
        self.assertEqual(json.loads(output.getvalue())["status"], "failed")
        self.assertIn("HTTP 404", json.loads(output.getvalue())["reason"])

    def test_api_put_omits_expiration_and_preserves_bytes(self):
        headers = Path(self.tmp.name) / "headers"
        headers.write_text("Authorization: Bearer test-token\n")
        kv = retention.CloudflareKV("a" * 32, "b" * 32, headers)
        body = b'{"success":true}'
        class Response:
            status = 200
            headers = {"Content-Length": str(len(body))}
            def __enter__(self): return self
            def __exit__(self, *args): pass
            def read(self, limit): return body
        with patch.object(kv.opener, "open", return_value=Response()) as opened:
            kv.put("atlas:bin:" + self.h, self.original["atlas:bin:" + self.h])
        request = opened.call_args.args[0]
        self.assertEqual(request.method, "PUT")
        self.assertNotIn("?", request.full_url)
        self.assertEqual(request.data, self.original["atlas:bin:" + self.h])
        self.assertTrue(request.full_url.endswith("atlas%3Abin%3A" + self.h))


if __name__ == "__main__":
    unittest.main()
