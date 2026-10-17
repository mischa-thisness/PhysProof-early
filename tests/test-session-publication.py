#!/usr/bin/env python3
"""Content and transport failures against an isolated HTTP server; no production writes."""
import argparse
from contextlib import contextmanager
import gzip
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
import importlib.util
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import threading
import time
import unittest
from unittest.mock import patch
from urllib.parse import urlsplit

ROOT = Path(__file__).resolve().parent.parent
SPEC = importlib.util.spec_from_file_location("session_publication", ROOT / "scripts/check-session-publication.py")
CHECK = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(CHECK)
MARKDOWN = "# Session 42 — A real result\n\nAn authored record, not a stub.\n"
HB = '''# Reflections
### Heartbeat 8
**2026-10-17 08:00 · session 42 · Reflection**

*Authorship: Codex*

A shipping receipt names a parcel; opening it checks the contents.
<!-- plg: conf=90 -->
<!-- haiku: one / two / three -->
<svg><text>authored art</text></svg>
'''


@contextmanager
def server(routes):
    requests = []

    class Handler(BaseHTTPRequestHandler):
        def log_message(self, *args):
            pass

        def do_GET(self):
            requests.append((self.command, self.path, dict(self.headers)))
            item = routes.get(urlsplit(self.path).path, (404, {}, b"missing"))
            status, headers, body = item() if callable(item) else item
            self.send_response(status)
            for key, value in headers.items():
                self.send_header(key, value)
            self.end_headers()
            try:
                self.wfile.write(body)
            except (BrokenPipeError, ConnectionResetError):
                pass

    http = ThreadingHTTPServer(("127.0.0.1", 0), Handler)
    thread = threading.Thread(target=http.serve_forever, daemon=True)
    thread.start()
    try:
        yield "http://127.0.0.1:" + str(http.server_port), requests
    finally:
        http.shutdown()
        http.server_close()
        thread.join()


def response(obj):
    return 200, {"Content-Type": "application/json"}, json.dumps(obj).encode()


class PublicationTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        (self.root / "JOURNAL").mkdir()
        self.journal = self.root / "JOURNAL/session-42.md"
        self.journal.write_text(MARKDOWN)
        self.journal.with_suffix(".svg").write_text("<svg>desktop</svg>")
        self.journal.with_suffix(".mobile.svg").write_text("<svg>mobile</svg>")
        (self.root / "heartbeats.md").write_text(HB)
        self.entry = CHECK.load_heartbeat_parser({})(HB)[0]
        self.published_journal = {"ok": True, "session": {
            "id": "42", "markdown": MARKDOWN, "svg": "<svg>desktop</svg>",
            "svg_mobile": "<svg>mobile</svg>", "pushed_at": "later", "goal": "derived title"}}
        self.routes = {"/api/session/42": response(self.published_journal),
                       "/api/heartbeats": response({"entries": [self.entry]})}

    def args(self, url, **kw):
        values = dict(root=self.root, url=url, session="42", journal=None,
                      heartbeat=["8"], subagent="", heartbeats=None,
                      timeout=1, max_bytes=1024 * 1024)
        values.update(kw)
        return argparse.Namespace(**values)

    def run_check(self, **kw):
        with server(self.routes) as (url, requests):
            report = CHECK.verify(self.args(url, **kw))
        return report, requests

    def test_match_checks_authored_content_and_only_sends_gets(self):
        report, requests = self.run_check()
        self.assertEqual(report["exit_code"], 0)
        self.assertEqual(report["status"], "matched")
        self.assertEqual(len(report["references"]), 8)
        self.assertTrue(all(r[0] == "GET" for r in requests))
        self.assertTrue(all("readback=" in r[1] for r in requests))
        self.assertTrue(all(r[2].get("Cache-Control") == "no-cache" for r in requests))
        self.assertTrue(all("wire_sha256" in r for r in report["requests"]))

    def test_stale_journal_is_not_verified_by_http_200(self):
        self.published_journal["session"]["markdown"] = "Old record"
        self.routes["/api/session/42"] = response(self.published_journal)
        report, _ = self.run_check()
        self.assertEqual(report["exit_code"], 1)
        self.assertEqual(report["checks"][0]["different_fields"], ["markdown"])

    def test_wrong_id_and_artwork_are_detected(self):
        self.published_journal["session"].update(id="43", svg="different", svg_mobile="different")
        self.routes["/api/session/42"] = response(self.published_journal)
        report, _ = self.run_check()
        self.assertEqual(report["checks"][0]["different_fields"], ["id", "svg", "svg_mobile"])

    def test_numeric_alias_and_crlf_follow_publisher_semantics(self):
        self.journal.write_bytes(MARKDOWN.replace("\n", "\r\n").encode())
        self.published_journal["session"]["id"] = "042"
        self.routes["/api/session/42"] = response(self.published_journal)
        report, _ = self.run_check()
        self.assertEqual(report["exit_code"], 0)

    def test_correct_heartbeat_label_with_wrong_body_fails(self):
        self.entry["body_md"] = "Different reflection"
        self.routes["/api/heartbeats"] = response({"entries": [self.entry]})
        report, _ = self.run_check()
        self.assertEqual(report["checks"][1]["different_fields"], ["body_md"])
        self.assertEqual(report["status"], "mismatch")

    def test_heartbeat_metadata_art_and_gloss_are_compared(self):
        for field, value in (("session", "43"), ("title", "wrong"), ("svg", "bad"),
                             ("authorship", "someone else"), ("plg", {"confidence": 1})):
            with self.subTest(field=field):
                entry = dict(self.entry, **{field: value})
                self.routes["/api/heartbeats"] = response({"entries": [entry]})
                report, _ = self.run_check(session=None)
                self.assertIn(field, report["checks"][0]["different_fields"])

    def test_later_entries_and_timestamp_changes_are_allowed(self):
        extra = dict(self.entry, label="9", n=9, body_md="later")
        self.routes["/api/heartbeats"] = response({"entries": [extra, self.entry],
                                                  "count": 2, "generated": "later", "latest_label": "9"})
        report, _ = self.run_check()
        self.assertEqual(report["exit_code"], 0)

    def test_subagent_namespace_is_distinct(self):
        other = dict(self.entry, subagent="helper", body_md="different")
        self.routes["/api/heartbeats"] = response({"entries": [other, self.entry]})
        report, _ = self.run_check()
        self.assertEqual(report["exit_code"], 0)

    def test_duplicate_selected_label_is_ambiguous_even_if_identical(self):
        self.routes["/api/heartbeats"] = response({"entries": [self.entry, self.entry]})
        report, _ = self.run_check()
        self.assertEqual(report["checks"][1]["status"], "mismatch")

    def test_missing_records_are_distinct_from_unavailable(self):
        self.routes["/api/session/42"] = (404, {}, b"missing")
        self.routes["/api/heartbeats"] = response({"entries": []})
        report, _ = self.run_check()
        self.assertEqual(report["status"], "missing")
        self.assertEqual(report["exit_code"], 1)

    def test_http_failure_and_invalid_shapes_fail_closed(self):
        for item in ((503, {}, b"unavailable"), (200, {}, b"not json"),
                     response({"ok": True}), response({"ok": False}),
                     (200, {}, b'{"ok":true,"ok":true}')):
            with self.subTest(item=item):
                self.routes["/api/session/42"] = item
                report, _ = self.run_check()
                self.assertEqual(report["checks"][0]["status"], "unavailable")
                self.assertEqual(report["exit_code"], 2)

    def test_missing_local_record_does_not_make_network_requests(self):
        self.journal.unlink()
        report, requests = self.run_check()
        self.assertEqual(report["exit_code"], 2)
        self.assertEqual(requests, [])

    def test_reference_change_during_request_invalidates_currency(self):
        def mutate():
            self.journal.write_text("concurrently changed")
            return response(self.published_journal)
        self.routes["/api/session/42"] = mutate
        report, _ = self.run_check()
        self.assertEqual(report["exit_code"], 2)
        self.assertIn(str(self.journal), report["references_changed_during_check"])

    def test_multiple_selected_heartbeats_share_one_get(self):
        (self.root / "heartbeats.md").write_text(HB + "\n### Heartbeat Named reflection\nDifferent.\n")
        rows = CHECK.load_heartbeat_parser({})((self.root / "heartbeats.md").read_text())
        self.routes["/api/heartbeats"] = response({"entries": list(reversed(rows))})
        report, requests = self.run_check(session=None, heartbeat=["8", "Named reflection"])
        self.assertEqual(report["exit_code"], 0)
        self.assertEqual(len(requests), 1)

    def test_local_prepend_keeps_matching_selected_entry_valid(self):
        def prepend():
            (self.root / "heartbeats.md").write_text("### Heartbeat 9\nNew reflection.\n\n" + HB)
            return response({"entries": [dict(self.entry, label="9", n=9), self.entry]})
        self.routes["/api/heartbeats"] = prepend
        report, _ = self.run_check()
        self.assertEqual(report["exit_code"], 0)
        self.assertEqual(report["unrelated_reference_changes"], [str(self.root / "heartbeats.md")])
        self.assertEqual(report["reference_changes_affecting_selection"], [])

    def test_local_selected_heartbeat_change_invalidates_old_match(self):
        def mutate():
            (self.root / "heartbeats.md").write_text(HB.replace("shipping receipt", "different receipt"))
            return response({"entries": [self.entry]})
        self.routes["/api/heartbeats"] = mutate
        report, _ = self.run_check()
        self.assertEqual(report["exit_code"], 2)
        self.assertEqual(report["checks"][1]["status"], "matched")
        self.assertEqual(report["reference_changes_affecting_selection"], [str(self.root / "heartbeats.md")])

    def test_heartbeat_tolerance_does_not_relax_overlapping_journal_reference(self):
        shared = self.root / "heartbeats.md"
        old_journal = {"ok": True, "session": {"id": "42", "markdown": HB, "svg": ""}}
        def prepend():
            shared.write_text("### Heartbeat 9\nNew reflection.\n\n" + HB)
            return response(old_journal)
        self.routes["/api/session/42"] = prepend
        report, _ = self.run_check(journal=shared, heartbeats=shared)
        self.assertEqual(report["exit_code"], 2)
        self.assertEqual(report["checks"][0]["status"], "matched")
        self.assertEqual(report["unrelated_reference_changes"], [])
        self.assertIn(str(shared), report["reference_changes_affecting_selection"])

    def test_repeated_reference_capture_cannot_replace_the_first_hash(self):
        shared = self.root / "heartbeats.md"
        original = CHECK.source
        changed = False
        def racing_source(path, references):
            nonlocal changed
            text = original(path, references)
            if path.resolve() == shared and not changed:
                shared.write_text("### Heartbeat 9\nNew reflection.\n\n" + HB)
                changed = True
            return text
        with patch.object(CHECK, "source", side_effect=racing_source):
            report, requests = self.run_check(journal=shared, heartbeats=shared)
        self.assertEqual(report["exit_code"], 2)
        self.assertIn("reference changed between captures", report["input_error"])
        self.assertEqual(requests, [])

    def test_receipt_cannot_create_an_absent_reference_svg(self):
        artwork = self.journal.with_suffix(".mobile.svg")
        artwork.unlink()
        del self.published_journal["session"]["svg_mobile"]
        self.routes["/api/session/42"] = response(self.published_journal)
        with server(self.routes) as (url, _):
            result = subprocess.run([sys.executable, str(ROOT / "scripts/check-session-publication.py"),
                                     "--root", str(self.root), "--url", url, "--session", "42",
                                     "--output", str(artwork)], capture_output=True, text=True)
        self.assertEqual(result.returncode, 2)
        self.assertFalse(artwork.exists())

    def test_wire_and_decoded_limits_and_malformed_gzip(self):
        for body, headers in ((b"x" * 1025, {}),
                              (gzip.compress(b"x" * 2048), {"Content-Encoding": "gzip"}),
                              (b"invalid", {"Content-Encoding": "gzip"})):
            with self.subTest(headers=headers, size=len(body)):
                self.routes["/api/session/42"] = (200, headers, body)
                report, _ = self.run_check(heartbeat=[], max_bytes=1024)
                self.assertEqual(report["exit_code"], 2)

    def test_valid_gzip_is_decoded_and_hashed(self):
        raw = json.dumps(self.published_journal).encode()
        self.routes["/api/session/42"] = (200, {"Content-Encoding": "gzip"}, gzip.compress(raw))
        report, _ = self.run_check(heartbeat=[])
        self.assertEqual(report["exit_code"], 0)
        self.assertEqual(report["requests"][0]["decoded_sha256"], CHECK.digest(raw))

    def test_redirect_is_not_followed(self):
        self.routes["/api/session/42"] = (302, {"Location": "/unexpected"}, b"")
        report, requests = self.run_check(heartbeat=[])
        self.assertEqual(report["exit_code"], 2)
        self.assertEqual(len(requests), 1)

    def test_timeout_is_unavailable(self):
        def slow():
            time.sleep(0.15)
            return response(self.published_journal)
        self.routes["/api/session/42"] = slow
        report, _ = self.run_check(heartbeat=[], timeout=0.03)
        self.assertEqual(report["exit_code"], 2)

    def test_receipt_is_create_only_and_reference_files_unchanged(self):
        before = {str(p): p.read_bytes() for p in self.root.rglob("*") if p.is_file()}
        receipt = self.root / "receipt.json"
        with server(self.routes) as (url, requests):
            command = [sys.executable, str(ROOT / "scripts/check-session-publication.py"),
                       "--root", str(self.root), "--url", url, "--session", "42",
                       "--heartbeat", "8", "--output", str(receipt)]
            result = subprocess.run(command, capture_output=True, text=True)
            self.assertEqual(result.returncode, 0, result.stderr + result.stdout)
            saved = receipt.read_bytes()
            again = subprocess.run(command, capture_output=True, text=True)
            self.assertEqual(again.returncode, 2)
            self.assertEqual(receipt.read_bytes(), saved)
        for path, data in before.items():
            self.assertEqual(Path(path).read_bytes(), data)

    def test_invalid_or_empty_selection_is_rejected(self):
        for args in ([], ["--session", "../42"], ["--session", "42", "--timeout", "nan"],
                     ["--session", "42", "--url", "https://user:secret@example.com"],
                     ["--heartbeat", "8", "--heartbeat", "8"]):
            result = subprocess.run([sys.executable, str(ROOT / "scripts/check-session-publication.py"),
                                     *args], capture_output=True, text=True)
            self.assertEqual(result.returncode, 2)


if __name__ == "__main__":
    unittest.main(verbosity=2)
