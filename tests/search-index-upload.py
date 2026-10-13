#!/usr/bin/env python3
"""Search serialization and private curl transport regression tests; no network."""
import importlib.util
import json
from pathlib import Path
import subprocess
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parent.parent
spec = importlib.util.spec_from_file_location("search_upload", ROOT / "scripts/build-search-index.py")
upload = importlib.util.module_from_spec(spec)
spec.loader.exec_module(upload)


class SearchUploadTests(unittest.TestCase):
    def test_compact_utf8_preserves_chunks_and_guards_real_bytes(self):
        chunks = [{"text": "∀ x, 界 😀", "name": "identity", "file": "PhysProof/Test.lean",
                   "lineStart": 1, "lineEnd": 2}]
        encoded = upload.encode_payload(chunks)
        self.assertEqual(json.loads(encoded), {"chunks": chunks})
        self.assertIn("∀ x, 界 😀".encode(), encoded)
        self.assertLess(len(encoded), len(json.dumps({"chunks": chunks}).encode()))
        with patch.object(upload, "MAX_INDEX_BYTES", len(encoded)):
            self.assertEqual(upload.encode_payload(chunks), encoded)
        with patch.object(upload, "MAX_INDEX_BYTES", len(encoded) - 1):
            with self.assertRaisesRegex(ValueError, "No upload attempted"):
                upload.encode_payload(chunks)

    def test_secret_not_in_argv_and_private_files_are_cleaned(self):
        key = "fixture-secret-do-not-log"
        payload = b'{"chunks":[]}'
        files = []

        def fake_run(argv, **kwargs):
            self.assertFalse(any(key in arg for arg in argv))
            self.assertNotIn("input", kwargs)
            headers = Path(argv[argv.index("-H") + 1][1:])
            body = Path(argv[argv.index("--data-binary") + 1][1:])
            files.extend([headers, body])
            self.assertEqual(headers.read_text(), "Content-Type: application/json\nX-Sync-Key: " + key + "\n")
            self.assertEqual(body.read_bytes(), payload)
            for path in [headers, body]:
                self.assertEqual(path.stat().st_mode & 0o777, 0o600)
            self.assertEqual(body.parent.stat().st_mode & 0o777, 0o700)
            return subprocess.CompletedProcess(argv, 0, b'{"ok":true}\n200', b'')

        with patch.object(upload.subprocess, "run", side_effect=fake_run):
            result = upload.upload_payload("https://example.test", key, payload)
        self.assertEqual(result.returncode, 0)
        self.assertTrue(files and all(not path.exists() for path in files))
        def failed_run(argv, **kwargs):
            fake_run(argv, **kwargs)
            raise RuntimeError("transport failed")

        with patch.object(upload.subprocess, "run", side_effect=failed_run):
            with self.assertRaisesRegex(RuntimeError, "transport failed"):
                upload.upload_payload("https://example.test", key, payload)
        self.assertTrue(all(not path.exists() for path in files), "failed transports also remove private files")
        with patch.object(upload.subprocess, "run") as run:
            with self.assertRaisesRegex(ValueError, "single header value"):
                upload.upload_payload("https://example.test", "bad\nheader", payload)
            run.assert_not_called()


if __name__ == "__main__":
    unittest.main()
