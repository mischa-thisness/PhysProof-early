#!/usr/bin/env python3
"""Regression controls for scripts/evidence-receipt.py.

Deterministic log digests, the content-addressed store with dedupe and
verification, the mirror step and the commit guard, all inside temporary
directories. The repository itself is never written."""
import ast
import importlib.util
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

sys.dont_write_bytecode = True
ROOT = Path(__file__).resolve().parent.parent
SCRIPT = ROOT / "scripts" / "evidence-receipt.py"
GIT_ENV = dict(os.environ, GIT_CONFIG_GLOBAL="/dev/null", GIT_CONFIG_NOSYSTEM="1", GIT_OPTIONAL_LOCKS="0")
GIT_ID = ["-c", "user.name=fixture", "-c", "user.email=fixture@example.invalid", "-c", "commit.gpgsign=false"]


def load(name, filename):
    spec = importlib.util.spec_from_file_location(name, ROOT / "scripts" / filename)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


er = load("evidence_receipt", "evidence-receipt.py")


def git(root, *args):
    return subprocess.run(["git", *GIT_ID, *args], cwd=root, check=True, capture_output=True,
                          text=True, env=GIT_ENV).stdout


def cli(*args, env=None, cwd=None):
    env = dict(env or os.environ, PYTHONDONTWRITEBYTECODE="1")
    return subprocess.run([sys.executable, str(SCRIPT), *args], capture_output=True, text=True,
                          env=env, cwd=cwd)


def fixture_repo(root):
    """A tiny git repository with one tracked root log and one tracked store file."""
    root.mkdir(parents=True, exist_ok=True)
    git(root, "init", "-q")
    (root / ".sorry-db").write_bytes(b"{}" * (er.META_FILE_CAP + 1))
    (root / ".old-build.log").write_bytes(b"old\n")
    git(root, "add", ".sorry-db", ".old-build.log")
    git(root, "commit", "-q", "-m", "fixture")


class DigestTests(unittest.TestCase):
    def setUp(self):
        self.td = tempfile.TemporaryDirectory(prefix="evidence-digest-")
        self.root = Path(self.td.name)
        self.log = self.root / "build.log"
        self.log.write_text(er.FIXTURE_LOG, encoding="utf-8")

    def tearDown(self):
        self.td.cleanup()

    def test_same_bytes_give_the_same_digest_wherever_they_sit(self):
        first = er.digest_log(self.log, exit_code=0, command="bash scripts/lake-build.sh")
        elsewhere = self.root / "later" / "build.log"
        elsewhere.parent.mkdir()
        shutil.copyfile(self.log, elsewhere)
        os.utime(elsewhere, (0, 0))
        second = er.digest_log(elsewhere, exit_code=0, command="bash scripts/lake-build.sh")
        self.assertEqual(json.dumps(first, sort_keys=True), json.dumps(second, sort_keys=True))
        self.assertNotIn("recorded_at", first)

    def test_counts_use_the_lean_430_sorry_form(self):
        d = er.digest_log(self.log)
        self.assertEqual(d["counts"], {"error_lines": 2, "warning_lines": 6,
                                       "sorry_warnings": 3, "sorryax_mentions": 1})
        by_file = {r["file"]: r for r in d["files"]["top"]}
        self.assertEqual(by_file["PhysProof/A.lean"]["warnings"], 4)
        self.assertEqual(by_file["PhysProof/A.lean"]["sorry_warnings"], 1)
        self.assertEqual(by_file["PhysProof/B.lean"]["sorry_warnings"], 2)
        self.assertEqual(by_file["PhysProof/C.lean"]["errors"], 1)
        self.assertEqual(d["warnings_by_kind"][0], {"kind": "declaration uses `sorry`", "count": 3})
        self.assertEqual(d["lake_jobs"], 3)
        self.assertEqual(d["log"]["lines"], 12)
        self.assertEqual(d["log"]["bytes"], len(er.FIXTURE_LOG.encode("utf-8")))

    def test_sorry_regex_is_the_brute_prove_regex(self):
        tree = ast.parse((ROOT / "scripts" / "brute-prove.py").read_text(encoding="utf-8"))
        patterns = [ast.literal_eval(node.value.args[0]) for node in ast.walk(tree)
                    if isinstance(node, ast.Assign)
                    and any(getattr(t, "id", None) == "_SORRY_WARN" for t in node.targets)]

        def spelled_out(pattern):  # "‘" in a raw string and the character itself are one regex
            return re.sub(r"\\u([0-9a-fA-F]{4})", lambda m: chr(int(m.group(1), 16)), pattern)

        self.assertEqual([spelled_out(p) for p in patterns], [spelled_out(er._SORRY_WARN.pattern)])
        self.assertEqual(er._SORRY_WARN.flags & re.IGNORECASE, re.IGNORECASE)
        for spelling in ("`sorry`", "'sorry'", "‘sorry’", "sorry"):
            self.assertRegex(f"declaration uses {spelling}", er._SORRY_WARN)
        self.assertNotRegex("warning: unused variable `sorry_free`", er._SORRY_WARN)

    def test_kinds_collapse_identifiers_and_numbers(self):
        self.assertEqual(er._kind("unused variable `n`"), "unused variable `_`")
        self.assertEqual(er._kind("This line exceeds the 100 character limit, please shorten it!"),
                         "This line exceeds the N character limit, please shorten it!")
        self.assertEqual(er._kind("`Foo.bar` has been deprecated: use `Foo.baz` instead"),
                         "`_` has been deprecated: use `_` instead")
        self.assertEqual(er._parse_diag("error: ././PhysProof/X.lean:3:1: oops"),
                         ("error", "PhysProof/X.lean", "oops"))
        self.assertEqual(er._parse_diag("warning: .hidden/Y.lean:1:1: kept dot"),
                         ("warning", ".hidden/Y.lean", "kept dot"))
        self.assertIsNone(er._parse_diag("TypeError: not a diagnostic marker"))
        self.assertEqual(er._parse_diag("Error: Cannot find module"), ("error", None, "Cannot find module"))

    def test_cli_json_matches_the_library_and_output_is_create_only(self):
        out = self.root / "receipts" / "build.digest.json"
        run = cli("digest-log", str(self.log), "--exit-code", "0", "--json", "--output", str(out))
        self.assertEqual(run.returncode, 0, run.stderr)
        self.assertEqual(json.loads(run.stdout), er.digest_log(self.log, exit_code=0))
        self.assertEqual(json.loads(out.read_text()), er.digest_log(self.log, exit_code=0))
        again = cli("digest-log", str(self.log), "--output", str(out))
        self.assertEqual(again.returncode, 2)
        self.assertIn("create-only", again.stderr)
        forced = cli("digest-log", str(self.log), "--output", str(out), "--force")
        self.assertEqual(forced.returncode, 0, forced.stderr)
        self.assertIn("sorry warnings: 3", forced.stdout)


class StoreTests(unittest.TestCase):
    def setUp(self):
        self.td = tempfile.TemporaryDirectory(prefix="evidence-store-")
        self.root = Path(self.td.name) / "repo"
        self.probe = self.root / "META" / "probe"
        self.probe.mkdir(parents=True)
        self.store = self.root / er.STORE_REL
        self.manifest = self.probe / "evidence.manifest.json"
        self.log = self.probe / "build.log"
        self.log.write_text(er.FIXTURE_LOG, encoding="utf-8")

    def tearDown(self):
        self.td.cleanup()

    def blobs(self):
        return sorted(p.name for p in self.store.iterdir() if not p.name.startswith("."))

    def test_put_stores_identical_bytes_once_and_keeps_every_path(self):
        twin = self.probe / "build.console.log"
        shutil.copyfile(self.log, twin)
        res = er.put([self.log, twin], self.manifest, self.store, self.root,
                     producer="bash scripts/lake-build.sh", commit="0" * 40, exit_code=0)
        m = json.loads(self.manifest.read_text())
        self.assertEqual(m["schema"], er.MANIFEST_SCHEMA)
        self.assertEqual(m["store"], er.STORE_REL)
        self.assertEqual(len(self.blobs()), 1)
        self.assertEqual([e["original_path"] for e in m["entries"]],
                         ["META/probe/build.log", "META/probe/build.console.log"])
        self.assertEqual(m["entries"][1]["identical_to"], "META/probe/build.log")
        self.assertNotIn("identical_to", m["entries"][0])
        self.assertEqual({e["commit"] for e in m["entries"]}, {"0" * 40})
        self.assertEqual([r["status"] for r in res], ["recorded", "recorded"])
        self.assertEqual([r["blob"] for r in res], ["stored", "present"])
        self.assertEqual(oct(os.stat(self.store / m["entries"][0]["sha256"]).st_mode & 0o777), oct(0o444))
        again = er.put([self.log], self.manifest, self.store, self.root)
        self.assertEqual(again[0]["status"], "already recorded")
        self.assertEqual(len(json.loads(self.manifest.read_text())["entries"]), 2)
        self.log.write_text(er.FIXTURE_LOG + "one more line\n", encoding="utf-8")
        changed = er.put([self.log], self.manifest, self.store, self.root)
        self.assertEqual(changed[0]["status"], "recorded")
        self.assertEqual(len(self.blobs()), 2)
        self.assertEqual(len(json.loads(self.manifest.read_text())["entries"]), 3)

    def test_put_can_embed_the_digest(self):
        er.put([self.log], self.manifest, self.store, self.root, exit_code=0, with_digest=True)
        entry = json.loads(self.manifest.read_text())["entries"][0]
        self.assertEqual(entry["digest"]["counts"]["sorry_warnings"], 3)
        self.assertEqual(entry["digest"]["log"]["sha256"], entry["sha256"])

    def test_verify_reports_corrupt_and_missing_blobs_with_exit_codes(self):
        er.put([self.log], self.manifest, self.store, self.root)
        sha = json.loads(self.manifest.read_text())["entries"][0]["sha256"]
        ok = cli("--root", str(self.root), "verify", "--manifest", str(self.manifest))
        self.assertEqual(ok.returncode, 0, ok.stderr)
        self.assertIn("1/1 blob(s) intact", ok.stdout)
        blob = self.store / sha
        os.chmod(blob, 0o644)
        blob.write_bytes(b"tampered")
        bad = cli("--root", str(self.root), "verify", "--manifest", str(self.manifest), "--json")
        self.assertEqual(bad.returncode, 1)
        self.assertEqual(json.loads(bad.stdout)["problems"][0]["status"], "corrupt")
        blob.unlink()
        gone = cli("--root", str(self.root), "verify", "--manifest", str(self.manifest))
        self.assertEqual(gone.returncode, 1)
        self.assertIn("missing", gone.stdout)
        restored = er.put([self.log], self.manifest, self.store, self.root)
        self.assertEqual((restored[0]["status"], restored[0]["blob"]), ("already recorded", "stored"))
        self.assertEqual(er.verify(self.manifest, self.store, self.root)["problems"], [])

    def test_verify_refuses_a_foreign_or_malformed_manifest(self):
        other = self.probe / "other.json"
        other.write_text(json.dumps({"schema": "something-else/1", "entries": []}))
        with self.assertRaises(er.EvidenceError):
            er.verify(other, self.store, self.root)
        other.write_text(json.dumps({"schema": er.MANIFEST_SCHEMA,
                                     "entries": [{"sha256": "nothex", "bytes": 1, "original_path": "x"}]}))
        with self.assertRaises(er.EvidenceError):
            er.verify(other, self.store, self.root)

    def test_files_outside_the_repository_are_recorded_by_basename(self):
        outside = Path(self.td.name) / "elsewhere" / "console.out"
        outside.parent.mkdir()
        outside.write_text("x\n")
        er.put([outside], self.manifest, self.store, self.root)
        entry = json.loads(self.manifest.read_text())["entries"][0]
        self.assertEqual(entry["original_path"], "console.out")
        self.assertTrue(entry["outside_repository"])
        self.assertNotIn(self.td.name, self.manifest.read_text())

    def test_store_precedence_explicit_env_manifest_default(self):
        self.assertEqual(er.resolve_store(None, self.root), self.store)
        self.assertEqual(er.resolve_store(None, self.root, {"store": "elsewhere/blobs"}),
                         self.root / "elsewhere" / "blobs")
        with patch.dict(os.environ, {er.STORE_ENV: "/tmp/shared-evidence"}):
            self.assertEqual(er.resolve_store(None, self.root, {"store": "elsewhere/blobs"}),
                             Path("/tmp/shared-evidence"))
            self.assertEqual(er.resolve_store("/explicit", self.root), Path("/explicit"))
        custom = Path(self.td.name) / "custom-store"
        er.put([self.log], self.manifest, custom, self.root)
        self.assertEqual(json.loads(self.manifest.read_text())["store"], str(custom.resolve()))
        twin = self.probe / "twin.log"
        shutil.copyfile(self.log, twin)
        er.put([twin], self.manifest, None, self.root)
        self.assertEqual(len([p for p in custom.iterdir() if not p.name.startswith(".")]), 1)
        self.assertFalse(self.store.exists())

    def test_mirror_copies_once_and_dry_run_touches_nothing(self):
        er.put([self.log], self.manifest, self.store, self.root)
        sha = json.loads(self.manifest.read_text())["entries"][0]["sha256"]
        dest = Path(self.td.name) / "mirror"
        plan = er.mirror(self.manifest, str(dest), self.store, self.root, dry_run=True)
        self.assertEqual((plan["copied"], plan["remote"]), (1, False))
        self.assertFalse(dest.exists())
        first = er.mirror(self.manifest, str(dest), self.store, self.root)
        second = er.mirror(self.manifest, str(dest), self.store, self.root)
        self.assertEqual((first["copied"], second["copied"], second["skipped"]), (1, 0, 1))
        self.assertEqual(er.hash_file(dest / sha)[0], sha)
        (self.store / sha).unlink()
        missing = cli("--root", str(self.root), "mirror", "--manifest", str(self.manifest), "--dest", str(dest))
        self.assertEqual(missing.returncode, 1)
        self.assertIn("1 missing", missing.stdout)

    def test_remote_destinations_are_only_explicit_host_syntax(self):
        self.assertTrue(er.is_remote("legion-cachy:/srv/physproof-evidence"))
        self.assertTrue(er.is_remote("mischa@legion-cachy:evidence"))
        self.assertTrue(er.is_remote("rsync://legion-cachy/evidence"))
        self.assertFalse(er.is_remote(str(self.root)))
        self.assertFalse(er.is_remote("relative/dir"))
        self.assertFalse(er.is_remote("https://example.invalid/bucket"))


class GuardTests(unittest.TestCase):
    def setUp(self):
        self.td = tempfile.TemporaryDirectory(prefix="evidence-guard-")
        self.root = Path(self.td.name) / "repo"
        self.probe = self.root / "META" / "probe"
        self.probe.mkdir(parents=True)

    def tearDown(self):
        self.td.cleanup()

    def rules(self, paths, allow=()):
        rows = er.candidates_paths([str(p) for p in paths], self.root)
        return {f["path"]: f["rule"] for f in er.guard(rows, allow)["findings"]}

    def write(self, rel, size):
        p = self.root / rel
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_bytes(b"x" * size)
        return p

    def test_rules_and_their_boundaries(self):
        at_cap = self.write("META/probe/at-cap.log", er.RAW_LOG_CAP)
        over = self.write("META/probe/over-cap.out", er.RAW_LOG_CAP + 1)
        console = self.write("META/probe/deploy-console.txt", er.RAW_LOG_CAP + 1)
        big_json = self.write("META/probe/fingerprints.json", er.META_FILE_CAP + 1)
        at_mib = self.write("META/probe/fingerprints-small.json", er.META_FILE_CAP)
        big_md = self.write("META/probe/aggregate.md", er.META_FILE_CAP + 1)
        archives = [self.write(rel, 3) for rel in ("META/probe/evidence.tar.gz", "META/probe/aux.gz",
                                                   "META/probe/index-before.bin", "PhysProof/X.olean",
                                                   "PhysProof/X.ilean", "docs/bundle.zip", "a.tgz", "b.tar")]
        rules = self.rules([at_cap, over, console, big_json, at_mib, big_md, *archives])
        self.assertEqual(rules.get("META/probe/over-cap.out"), "meta-raw-log")
        self.assertEqual(rules.get("META/probe/deploy-console.txt"), "meta-raw-log")
        self.assertEqual(rules.get("META/probe/fingerprints.json"), "meta-large-file")
        for rel in ("META/probe/evidence.tar.gz", "META/probe/aux.gz", "META/probe/index-before.bin",
                    "PhysProof/X.olean", "PhysProof/X.ilean", "docs/bundle.zip", "a.tgz", "b.tar"):
            self.assertEqual(rules.get(rel), "closed-archive", rel)
        self.assertNotIn("META/probe/at-cap.log", rules)
        self.assertNotIn("META/probe/fingerprints-small.json", rules)
        self.assertNotIn("META/probe/aggregate.md", rules)

    def test_canonical_stores_and_non_meta_files_are_never_flagged(self):
        files = [self.write(rel, er.META_FILE_CAP * 3) for rel in
                 (".sorry-db", ".signature-registry", ".lei-audit.json", ".audit-db",
                  "JOURNAL/activity.log", "JOURNAL/activity-archive/activity-2026-05.log",
                  "dashboard/src/data/glossary-entries.json", ".last-build-output")]
        self.assertEqual(self.rules(files), {})

    def test_directory_arguments_are_walked(self):
        self.write("META/probe/deep/nested/full-build.log", er.RAW_LOG_CAP + 1)
        self.write("META/probe/deep/README.md", 10)
        self.assertEqual(self.rules([self.probe]), {"META/probe/deep/nested/full-build.log": "meta-raw-log"})

    def test_allowlist_globs_report_without_blocking(self):
        tar = self.write("META/probe/evidence.tar.gz", 3)
        fixture = self.write("tests/fixtures/atlas/atlas-58a9dfa82d7d.bin", 3)
        rows = er.candidates_paths([str(tar), str(fixture)], self.root)
        report = er.guard(rows, ["tests/fixtures/atlas/*.bin"])
        self.assertEqual([f["path"] for f in report["findings"]], ["META/probe/evidence.tar.gz"])
        self.assertEqual(report["allowlisted"], ["tests/fixtures/atlas/atlas-58a9dfa82d7d.bin"])
        allowlist = self.root / er.ALLOWLIST_REL
        allowlist.parent.mkdir(parents=True)
        allowlist.write_text("# standing fixtures\n\ntests/fixtures/atlas/*.bin\n*.tar.gz\n")
        self.assertEqual(er.load_allowlist(self.root), ["tests/fixtures/atlas/*.bin", "*.tar.gz"])
        run = cli("--root", str(self.root), "guard", str(tar), str(fixture))
        self.assertEqual(run.returncode, 0, run.stdout + run.stderr)
        self.assertIn("allowlisted:", run.stdout)

    def test_override_env_reports_but_exits_zero(self):
        tar = self.write("META/probe/evidence.tar.gz", 3)
        blocked = cli("--root", str(self.root), "guard", str(tar))
        self.assertEqual(blocked.returncode, 1)
        self.assertIn("closed-archive", blocked.stdout)
        self.assertIn("evidence-receipt.py put", blocked.stdout)
        allowed = cli("--root", str(self.root), "guard", str(tar), "--json",
                      env=dict(os.environ, **{er.OVERRIDE_ENV: "1"}))
        self.assertEqual(allowed.returncode, 0, allowed.stderr)
        report = json.loads(allowed.stdout)
        self.assertTrue(report["override"])
        self.assertEqual(len(report["findings"]), 1)
        off = cli("--root", str(self.root), "guard", str(tar), env=dict(os.environ, **{er.OVERRIDE_ENV: "0"}))
        self.assertEqual(off.returncode, 1)

    def test_staged_mode_uses_index_sizes_and_head_for_newness(self):
        fixture_repo(self.root)
        (self.root / ".new-build.log").write_bytes(b"new\n")
        (self.root / ".old-build.log").write_bytes(b"old, edited\n")
        self.write("META/probe/evidence.tar.gz", 3)
        self.write("META/probe/full-build.log", er.RAW_LOG_CAP + 1)
        self.write("META/probe/README.md", 50)
        git(self.root, "add", ".new-build.log", ".old-build.log", "META")
        # The working file grows after staging; the guard must judge the index bytes.
        self.write("META/probe/README.md", er.META_FILE_CAP + 1)
        staged = er.candidates_staged(self.root)
        self.assertEqual({r["path"]: r["bytes"] for r in staged if r["path"].endswith("README.md")},
                         {"META/probe/README.md": 50})
        rules = {f["path"]: f["rule"] for f in er.guard(staged)["findings"]}
        self.assertEqual(rules, {".new-build.log": "new-root-log",
                                 "META/probe/evidence.tar.gz": "closed-archive",
                                 "META/probe/full-build.log": "meta-raw-log"})
        run = cli("--root", str(self.root), "guard", "--staged", cwd=self.root)
        self.assertEqual(run.returncode, 1)
        self.assertIn("3 of 5 staged file(s)", run.stdout)
        git(self.root, "reset", "-q")
        clean = cli("--root", str(self.root), "guard", "--staged", cwd=self.root)
        self.assertEqual(clean.returncode, 0, clean.stderr)
        self.assertIn("0 staged file(s) checked, nothing to flag", clean.stdout)

    def test_path_mode_asks_head_whether_a_root_log_is_new(self):
        fixture_repo(self.root)
        (self.root / ".new-build.log").write_bytes(b"new\n")
        rules = self.rules([self.root / ".new-build.log", self.root / ".old-build.log"])
        self.assertEqual(rules, {".new-build.log": "new-root-log"})

    def test_tracked_mode_scans_head_blobs_without_a_checkout(self):
        fixture_repo(self.root)
        self.write("META/probe/aux-1.after.gz", 3)
        self.write("META/probe/report.md", 20)
        git(self.root, "add", "META")
        git(self.root, "commit", "-q", "-m", "evidence")
        shutil.rmtree(self.root / "META")
        run = cli("--root", str(self.root), "guard", "--tracked", "--json", cwd=self.root)
        self.assertEqual(run.returncode, 1, run.stderr)
        report = json.loads(run.stdout)
        self.assertEqual(report["checked"], 4)
        self.assertEqual([f["path"] for f in report["findings"]], ["META/probe/aux-1.after.gz"])

    def test_guard_without_a_mode_is_an_error(self):
        run = cli("--root", str(self.root), "guard")
        self.assertEqual(run.returncode, 2)
        self.assertIn("--staged, --tracked or at least one path", run.stderr)


class CliTests(unittest.TestCase):
    def test_self_test_passes(self):
        run = cli("--self-test")
        self.assertEqual(run.returncode, 0, run.stdout + run.stderr)
        self.assertNotIn("[FAIL]", run.stdout)
        self.assertRegex(run.stdout, r"evidence-receipt self-test: (\d+)/\1 passed")

    def test_no_subcommand_prints_help(self):
        run = cli()
        self.assertEqual(run.returncode, 2)
        self.assertIn("digest-log", run.stdout)


if __name__ == "__main__":
    unittest.main(verbosity=2)
