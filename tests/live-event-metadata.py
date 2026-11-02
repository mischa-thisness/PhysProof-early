#!/usr/bin/env python3
"""Offline deployment controls: synthetic API responses and synthetic secrets.

No credentials, API calls, Worker upload, or actual deployment are involved.
"""

import copy
import importlib.util
import json
import os
from pathlib import Path
import stat
import subprocess
import sys
import tempfile
import tomllib
import unittest

sys.dont_write_bytecode = True
ROOT = Path(__file__).resolve().parents[1]
HELPER = ROOT / "scripts/dashboard-worker-metadata.py"
SPEC = importlib.util.spec_from_file_location("worker_metadata", HELPER)
metadata = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(metadata)
PRIMARY = "physproof-dash"
EXTRA = "physproof-argon"
KV = "0123456789abcdef0123456789abcdef"
DATE = "2025-12-01"


def response(result):
    return {"success": True, "errors": [], "result": result}


def service(worker=PRIMARY, tag=None):
    script = {"id": worker}
    if tag is not None:
        script["migration_tag"] = tag
    return response({"id": worker, "default_environment": {"script": script}})


def settings(bindings=None, **values):
    return response({"bindings": bindings or [], "compatibility_date": DATE, **values})


def build(worker=PRIMARY, tag=None, **kwargs):
    return metadata.build_metadata(
        **{"worker_name": worker, "primary_worker": PRIMARY, "kv_namespace_id": KV,
           "compatibility_date": DATE, "settings_response": settings(),
           "service_response": service(worker, tag), **kwargs})


def named(result, name):
    return next(binding for binding in result["bindings"] if binding["name"] == name)


class MetadataTests(unittest.TestCase):
    def test_first_primary_migration_creates_sqlite_class(self):
        result = build()
        self.assertEqual(result["migrations"], {
            "new_tag": "live-events-v1", "steps": [{"new_sqlite_classes": ["PhysProofEventStore"]}]})
        self.assertEqual(named(result, "LIVE_EVENTS"), {
            "name": "LIVE_EVENTS", "type": "durable_object_namespace", "class_name": "PhysProofEventStore"})
        self.assertEqual(named(result, "PHYSPROOF")["namespace_id"], KV)
        self.assertEqual(result["compatibility_date"], DATE)
        self.assertEqual(result["main_module"], "index.js")

    def test_repeated_primary_deploy_omits_migration(self):
        binding = {"name": "LIVE_EVENTS", "type": "durable_object_namespace",
                   "class_name": "PhysProofEventStore"}
        for existing in ([], [binding], [{**binding, "script_name": PRIMARY}]):
            with self.subTest(existing=existing):
                result = build(tag="live-events-v1", settings_response=settings(existing))
                self.assertNotIn("migrations", result)
                self.assertNotIn("script_name", named(result, "LIVE_EVENTS"))

    def test_extra_always_uses_primary_namespace_without_migration(self):
        first = build(EXTRA)
        binding = named(first, "LIVE_EVENTS")
        self.assertEqual(binding["script_name"], PRIMARY)
        self.assertNotIn("migrations", first)
        repeated = build(EXTRA, settings_response=settings([binding]))
        self.assertEqual(named(repeated, "LIVE_EVENTS"), binding)
        self.assertNotIn("migrations", repeated)

    def test_preserves_all_unreplaced_bindings_and_flags_without_values(self):
        original = settings([
            {"name": "PHYSPROOF", "type": "kv_namespace", "namespace_id": "old"},
            {"name": "SYNC_KEY", "type": "secret_text"},
            {"name": "CF_ANALYTICS_TOKEN", "type": "secret_text"},
            {"name": "CF_ACCOUNT_TAG", "type": "plain_text", "text": "synthetic-account"},
            {"name": "CF_SITE_TAG", "type": "plain_text", "text": "synthetic-site"},
            {"name": "OTHER_STORE", "type": "kv_namespace", "namespace_id": "synthetic-store"},
        ], compatibility_flags=["nodejs_compat"])
        unchanged = copy.deepcopy(original)
        result = build(settings_response=original)
        for name in ("SYNC_KEY", "CF_ANALYTICS_TOKEN", "CF_ACCOUNT_TAG", "CF_SITE_TAG", "OTHER_STORE"):
            self.assertEqual(named(result, name), {"name": name, "type": "inherit"})
        self.assertEqual(result["keep_bindings"], ["secret_text", "secret_key"])
        self.assertEqual(result["compatibility_flags"], ["nodejs_compat"])
        self.assertEqual(original, unchanged)
        self.assertNotIn("synthetic-account", json.dumps(result))

    def test_analytics_token_is_structurally_encoded_and_replaced_once(self):
        synthetic = 'test-only-quote"slash\\newline\nend'
        result = build(analytics_token=synthetic, settings_response=settings([
            {"name": "CF_ANALYTICS_TOKEN", "type": "secret_text"}]))
        parsed = json.loads(json.dumps(result))
        self.assertEqual(named(parsed, "CF_ANALYTICS_TOKEN"), {
            "name": "CF_ANALYTICS_TOKEN", "type": "secret_text", "text": synthetic})
        self.assertEqual(sum(b["name"] == "CF_ANALYTICS_TOKEN" for b in parsed["bindings"]), 1)

    def test_unexpected_tags_never_replay_or_reset_migration(self):
        for worker, tag in ((PRIMARY, "old-migration"), (PRIMARY, "live-events-v2"),
                            (EXTRA, "live-events-v1"), (EXTRA, "other-migration")):
            with self.subTest(worker=worker, tag=tag), self.assertRaises(metadata.MetadataError):
                build(worker, tag)

    def test_malformed_api_envelopes_fail_closed(self):
        invalid = [None, [], {}, {"success": False, "result": {}},
                   {"success": 1, "result": {}}, {"success": True, "result": []},
                   {"success": True, "result": {}, "errors": [{"code": 10000}]},
                   {"success": True, "result": {}, "errors": None}]
        for bad in invalid:
            for key in ("settings_response", "service_response"):
                with self.subTest(key=key, bad=bad), self.assertRaises(metadata.MetadataError):
                    build(**{key: bad})

    def test_malformed_service_identity_or_tag_fails_closed(self):
        invalid = [response({}), response({"id": PRIMARY}),
                   response({"id": EXTRA, "default_environment": {"script": {"id": PRIMARY}}}),
                   response({"id": PRIMARY, "default_environment": {"script": {}}}),
                   service(EXTRA), service(PRIMARY, ""), service(PRIMARY, " "),
                   service(PRIMARY, []), service(PRIMARY, 0), service(PRIMARY, False)]
        wrong_script = service()
        wrong_script["result"]["default_environment"]["script"]["id"] = EXTRA
        invalid.append(wrong_script)
        for bad in invalid:
            with self.subTest(bad=bad), self.assertRaises(metadata.MetadataError):
                build(service_response=bad)

    def test_missing_or_invalid_binding_lists_and_flags_fail_closed(self):
        invalid = [response({}), response({"bindings": None}), response({"bindings": {}}),
                   settings([None]), settings([{}]), settings([{"name": "X", "type": None}]),
                   settings([{"name": "", "type": "secret_text"}]),
                   settings([{"name": "X", "type": "secret_text"}] * 2),
                   settings(compatibility_flags="nodejs_compat"), settings(compatibility_flags=[None])]
        for bad in invalid:
            with self.subTest(bad=bad), self.assertRaises(metadata.MetadataError):
                build(settings_response=bad)

    def test_conflicting_live_namespace_never_gets_replaced_silently(self):
        good = {"name": "LIVE_EVENTS", "type": "durable_object_namespace", "class_name": "PhysProofEventStore"}
        invalid = [{**good, "type": "kv_namespace"}, {**good, "class_name": "OtherStore"},
                   {**good, "script_name": EXTRA}]
        for binding in invalid:
            with self.subTest(binding=binding), self.assertRaises(metadata.MetadataError):
                build(tag="live-events-v1", settings_response=settings([binding]))
        # Existing local namespaces with no matching primary migration or on
        # an extra Worker are ambiguous; do not silently transfer their data.
        for worker in (PRIMARY, EXTRA):
            with self.subTest(worker=worker), self.assertRaises(metadata.MetadataError):
                build(worker, settings_response=settings([good]))

    def test_invalid_structured_inputs_fail_closed(self):
        for key, value in (("worker_name", "../bad"), ("primary_worker", "bad name"),
                           ("kv_namespace_id", "bad"), ("compatibility_date", "2025-99-99"),
                           ("analytics_token", {})):
            with self.subTest(key=key), self.assertRaises(metadata.MetadataError):
                build(**{key: value})

    def test_local_config_uses_same_class_migration_and_date(self):
        config = tomllib.loads((ROOT / "dashboard/wrangler.toml").read_text())
        self.assertEqual(config["name"], PRIMARY)
        self.assertEqual(config["compatibility_date"], DATE)
        self.assertIn({"name": metadata.EVENT_BINDING, "class_name": metadata.EVENT_CLASS},
                      config["durable_objects"]["bindings"])
        self.assertEqual(config["migrations"], [{"tag": metadata.MIGRATION_TAG,
                                                "new_sqlite_classes": [metadata.EVENT_CLASS]}])


class CliTests(unittest.TestCase):
    def run_helper(self, work, settings_text=None, **environment):
        (work / "settings.json").write_text(settings_text if settings_text is not None else json.dumps(settings()))
        (work / "service.json").write_text(json.dumps(service()))
        return subprocess.run(
            [sys.executable, str(HELPER), "--worker", PRIMARY, "--primary", PRIMARY,
             "--kv-namespace", KV, "--compatibility-date", DATE,
             "--settings", str(work / "settings.json"), "--service", str(work / "service.json"),
             "--output", str(work / "metadata.json")],
            # Only synthetic credentials enter the child, never the caller's environment.
            env={"PATH": os.defpath, **environment}, capture_output=True, text=True, timeout=10)

    def test_cli_writes_private_json_and_prints_no_secrets(self):
        with tempfile.TemporaryDirectory(prefix="event-metadata-test-") as tmp:
            work = Path(tmp)
            output = work / "metadata.json"
            output.touch(mode=0o644)
            synthetic = 'test-only-secret"\\\nend'
            result = self.run_helper(work, CF_ANALYTICS_TOKEN=synthetic)
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertEqual(result.stdout, "")
            self.assertEqual(result.stderr, "")
            self.assertEqual(stat.S_IMODE(output.stat().st_mode), 0o600)
            self.assertEqual(named(json.loads(output.read_text()), "CF_ANALYTICS_TOKEN")["text"], synthetic)

    def test_cli_does_not_print_invalid_json_or_secret(self):
        with tempfile.TemporaryDirectory(prefix="event-metadata-test-") as tmp:
            work = Path(tmp)
            result = self.run_helper(work, '{"test-only-response-secret": invalid}',
                                     CF_ANALYTICS_TOKEN="test-only-environment-secret")
            self.assertEqual(result.returncode, 1)
            self.assertEqual(result.stdout, "")
            self.assertNotIn("test-only", result.stderr)
            self.assertIn("metadata validation failed", result.stderr)
            self.assertFalse((work / "metadata.json").exists())

    def test_cli_refuses_symlink_output(self):
        with tempfile.TemporaryDirectory(prefix="event-metadata-test-") as tmp:
            work = Path(tmp)
            (work / "untouched").write_text("original")
            (work / "metadata.json").symlink_to(work / "untouched")
            result = self.run_helper(work)
            self.assertEqual(result.returncode, 1)
            self.assertEqual((work / "untouched").read_text(), "original")


class DeploymentPreflightTests(unittest.TestCase):
    """Execute the shipped read-only preflight with a curl double, offline."""

    def run_preflight(self, extra_service=None, transport_failure=False):
        source = (ROOT / "scripts/deploy-dashboard.sh").read_text()
        cleanup = source[source.index('SMOKE_WRANGLER_PID=""'):source.index('trap deploy_cleanup EXIT')]
        start = source.index('WORKER_METADATA_DIR=$(umask 077')
        block = source[start:source.index('kv_put_file() {', start)]
        with tempfile.TemporaryDirectory(prefix="event-preflight-test-") as tmp:
            work = Path(tmp)
            (work / "bin").mkdir()
            fixtures = {f"{worker}/{kind}": value for worker in (PRIMARY, EXTRA)
                        for kind, value in (("settings", settings()), ("service", service(worker)))}
            if extra_service is not None:
                fixtures[f"{EXTRA}/service"] = extra_service
            (work / "fixtures.json").write_text(json.dumps(fixtures))
            curl = work / "bin/curl"
            curl.write_text(f'#!{sys.executable}\n' + '''import json, os, sys
from pathlib import Path
args = sys.argv[1:]
assert "-X" not in args, "preflight must never mutate an API"
url = next(arg for arg in args if arg.startswith("https://"))
kind = "settings" if url.endswith("/settings") else "service"
worker = url.split("/")[-2 if kind == "settings" else -1]
work = Path(os.environ["TEST_WORK"])
with (work / "requests").open("a") as stream:
    stream.write(worker + "/" + kind + "\\n")
if os.environ.get("TEST_TRANSPORT_FAILURE") == "1" and worker == "physproof-argon":
    sys.exit(22)
fixture = json.loads((work / "fixtures.json").read_text())[worker + "/" + kind]
Path(args[args.index("-o") + 1]).write_text(json.dumps(fixture))
''')
            curl.chmod(0o755)
            script = "set -euo pipefail\n" + cleanup + '''
trap 'printf "%s" "$WORKER_METADATA_DIR" > "$TEST_WORK/private-path"; deploy_cleanup' EXIT
''' + block + '''
cp -R "$WORKER_METADATA_DIR" "$TEST_WORK/result"
echo PREPARED_ALL
'''
            result = subprocess.run(["bash", "-c", script], capture_output=True, text=True, timeout=10,
                                    env={"PATH": str(work / "bin") + os.pathsep + os.defpath,
                                         "TEST_WORK": str(work), "TEST_TRANSPORT_FAILURE": str(int(transport_failure)),
                                         "PROJECT_DIR": str(ROOT), "ACCOUNT_ID": "synthetic-account",
                                         "WORKER_NAME": PRIMARY, "KV_NAMESPACE_ID": KV,
                                         "CF_ANALYTICS_TOKEN": "test-only-analytics"})
            payloads = {}
            for path in (work / "result").glob("*/metadata.json"):
                payloads[path.parent.name] = json.loads(path.read_text())
            private_path = work / "private-path"
            cleaned = private_path.exists() and not Path(private_path.read_text()).exists()
            requests = (work / "requests").read_text().splitlines()
        return result, payloads, requests, cleaned

    def test_all_targets_preflight_with_separate_metadata_and_cleanup(self):
        result, payloads, requests, cleaned = self.run_preflight()
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("PREPARED_ALL", result.stdout)
        self.assertNotIn("test-only-analytics", result.stdout + result.stderr)
        self.assertEqual(requests, [f"{worker}/{kind}" for worker in (PRIMARY, EXTRA)
                                    for kind in ("settings", "service")])
        self.assertIn("migrations", payloads[PRIMARY])
        self.assertNotIn("migrations", payloads[EXTRA])
        self.assertEqual(named(payloads[EXTRA], "LIVE_EVENTS")["script_name"], PRIMARY)
        self.assertTrue(cleaned)

    def test_bad_extra_migration_blocks_before_any_upload(self):
        result, payloads, _, cleaned = self.run_preflight(service(EXTRA, "unexpected"))
        self.assertEqual(result.returncode, 1)
        self.assertNotIn("PREPARED_ALL", result.stdout)
        self.assertIn("nothing uploaded", result.stdout)
        self.assertEqual(payloads, {})
        self.assertTrue(cleaned)

    def test_transport_failure_is_not_an_absent_migration(self):
        result, payloads, _, cleaned = self.run_preflight(transport_failure=True)
        self.assertEqual(result.returncode, 1)
        self.assertIn("nothing uploaded", result.stdout)
        self.assertEqual(payloads, {})
        self.assertTrue(cleaned)


if __name__ == "__main__":
    unittest.main()
