#!/usr/bin/env python3
"""Run the deploy script's failure recordings, data push, final verdict and
newest-journal lookup under bash.

The warn-only checks (extra Worker shell, the primary /argon shell,
the search and declaration indexes, a Layer 2 that could not extract the
client JS) do not gate, so a deploy where one of them failed still printed a
clean "✅ Dashboard verified and live" line (integration review 2026-10-31).
Each now sets a flag where it fails, and the verdict names it. The blocks that
set the flags run here too, against stub commands, so deleting a recording
line fails a test and not only a change to the verdict's wording.

An extra Worker upload failure now fails the final verdict: the new primary
uses the Durable Object, but an old extra could still write the legacy KV
feed. Its refusal and transport-failure controls must never report a completed
cutover, even if every later primary-site check passes.

A deploy whose only failures are data (the push, KV puts, the newest journal
not served) used to end with "the site may be broken ... rollback" although no
check of the code had failed. The verdict now names the data failure and keeps
exit 2. The deploy's push sends every journal (FULL_JOURNAL_PUSH=1), so one
another checkout overwrote is repaired; make sync and make end stay
incremental.

Separately, the newest-journal lookup ran `ls JOURNAL/session-*.md` inside a
pipeline: with no journal on disk, pipefail turned ls's exit into a silent exit
of the whole deploy, so the "skip" branch after it was dead code.

Every block is cut from scripts/deploy-dashboard.sh and run under
`set -euo pipefail`, as the deploy runs them. Offline: stub curl and stub
project scripts, no network, server or credentials.
"""
from pathlib import Path
import re
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
SOURCE = (ROOT / "scripts/deploy-dashboard.sh").read_text()


def cut(start, end, include_end=True):
    """SOURCE from the first `start` to the first `end` after it."""
    i = SOURCE.index(start)
    j = SOURCE.index(end, i)
    return SOURCE[i:j + len(end) if include_end else j]


VERDICT = cut('DEPLOY_WARNINGS=""', "exit 2\nfi")
LOOKUP = cut("LATEST_SESSION=$(", "sort -n | tail -1)")
UPLOAD = cut('EXTRA_WORKERS_FAILED=""\nfor EXTRA_WORKER', "\ndone\n")
PROBES = cut("ARGON_PRIMARY_OK=true", "# Proof Atlas binary:", include_end=False)
DECL = cut('echo "-> Syncing declaration index..."', "\nfi\n")
SEARCH = cut('echo "-> Rebuilding the live search index..."', 'rm -f "$SEARCH_INDEX_LOG"')
LAYER2 = cut("LAYER2_OK=true", 'rm -f "$JS_TMP"')
SYNC = cut('echo "-> Syncing to dashboard..."', "# Layer 4: API route probes.", include_end=False)
LATEST = cut("LAYER4_ROUTES_OK=$LAYER4_OK", '\nif [ "$LAYER4_OK" = true ]; then', include_end=False)
LAYER5 = cut("# BEGIN HEADER FRESHNESS GATE", "# END HEADER FRESHNESS GATE")

# A stub curl. API uploads (.../workers/scripts/<name>) answer success, or a
# refusal for a name in STUB_BAD, or exit 7 for one in STUB_DOWN. Any other URL
# answers the Argon shell with its sanitizer tag, or a 404 page when the URL
# contains a word of STUB_BAD.
STUB_CURL = r'''#!/bin/sh
url=
metadata=
for a in "$@"; do
    case "$a" in https://*) url=$a ;; metadata=@*) metadata=${a#metadata=@}; metadata=${metadata%%;*} ;; esac
done
case "$url" in
    */workers/scripts/*)
        name=${url##*/}
        [ -r "$metadata" ] || exit 3
        case "$metadata" in */"$name"/metadata.json) ;; *) exit 3 ;; esac
        case " ${STUB_DOWN:-} " in *" $name "*) exit 7 ;; esac
        case " ${STUB_BAD:-} " in *" $name "*) echo '{"success":false,"errors":[{"message":"stub refusal"}]}'; exit 0 ;; esac
        echo '{"success":true}'; exit 0 ;;
esac
for bad in ${STUB_BAD:-}; do
    case "$url" in *"$bad"*) echo '<html>Not found</html>'; exit 0 ;; esac
done
echo '<!DOCTYPE html><html><script src="/dompurify.min.js"></script></html>'
'''


def run(script, env=None, cwd=None):
    return subprocess.run(["bash", "-c", "set -euo pipefail\n" + script],
                          capture_output=True, text=True, env=env or {"PATH": "/usr/bin:/bin"},
                          cwd=cwd, timeout=60)


class Sandbox(unittest.TestCase):
    """A scratch PROJECT_DIR and a bin/ with the stub curl first on PATH."""

    def setUp(self):
        self.tmp = Path(tempfile.mkdtemp(prefix="deploy-verdict-"))
        self.addCleanup(shutil.rmtree, self.tmp, True)
        (self.tmp / "bin").mkdir()
        (self.tmp / "scripts").mkdir()
        self.stub("bin/curl", STUB_CURL)

    def stub(self, rel, text):
        path = self.tmp / rel
        path.write_text(text)
        path.chmod(0o755)

    def bash(self, script, **env):
        base = {"PATH": f"{self.tmp}/bin:/usr/bin:/bin", "TMPDIR": str(self.tmp)}
        return run(f"PROJECT_DIR='{self.tmp}'\nDOMAIN=example.test\n" + script,
                   env={**base, **env}, cwd=self.tmp)


class FinalVerdict(unittest.TestCase):
    def verdict(self, prod_ok="true", extra_failed="", probes_failed="", search_ok="true",
                argon_ok="true", decl_ok="true", layer2_checked="true", data_failures="",
                code_ok="true", routes_ok="true", layer5_ok="true"):
        return run("DOMAIN=example.test\n"
                   f"PROD_OK={prod_ok}\n"
                   f"EXTRA_WORKERS_FAILED='{extra_failed}'\n"
                   f"EXTRA_PROBES_FAILED='{probes_failed}'\n"
                   f"SEARCH_INDEX_OK={search_ok}\n"
                   f"ARGON_PRIMARY_OK={argon_ok}\n"
                   f"DECL_INDEX_OK={decl_ok}\n"
                   f"LAYER2_CHECKED={layer2_checked}\n"
                   f"DATA_FAILURES='{data_failures}'\n"
                   f"CODE_CHECKS_OK={code_ok}\n"
                   f"LAYER4_ROUTES_OK={routes_ok}\n"
                   f"LAYER5_OK={layer5_ok}\n" + VERDICT)

    def test_clean_deploy_prints_the_plain_verdict(self):
        r = self.verdict()
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertIn("✅ Dashboard verified and live at https://example.test/", r.stdout)
        self.assertNotIn("warning", r.stdout)

    def test_each_warn_only_failure_is_named_and_the_exit_stays_zero(self):
        cases = {
            "probes_failed": (" physproof-argon", "extra Worker shell missing: physproof-argon"),
            "search_ok": ("false", "search index not rebuilt"),
            "argon_ok": ("false", "/argon shell or sanitizer tag missing on example.test"),
            "decl_ok": ("false", "declaration index not rebuilt"),
            "layer2_checked": ("false", "client JS syntax not checked"),
        }
        for field, (value, phrase) in cases.items():
            with self.subTest(field=field):
                r = self.verdict(**{field: value})
                self.assertEqual(r.returncode, 0, r.stderr)
                self.assertIn("⚠ Dashboard verified and live at https://example.test/, with warnings: ", r.stdout)
                self.assertIn(phrase, r.stdout)
                self.assertNotIn("✅", r.stdout)

    def test_all_warnings_are_listed_together(self):
        r = self.verdict(probes_failed=" a b", search_ok="false")
        self.assertEqual(r.returncode, 0, r.stderr)
        line = [l for l in r.stdout.splitlines() if "with warnings" in l][0]
        self.assertIn("with warnings: extra Worker shell missing: a b; "
                      "search index not rebuilt", line)

    def test_extra_upload_failure_never_certifies_namespace_cutover(self):
        for prod_ok, data_failure in (("true", ""), ("false", ""),
                                      ("false", "; session journal upload incomplete")):
            with self.subTest(prod_ok=prod_ok, data_failure=data_failure):
                r = self.verdict(prod_ok=prod_ok, extra_failed=" physproof-argon",
                                 data_failures=data_failure)
                self.assertEqual(r.returncode, 2, r.stderr)
                self.assertIn("live-event namespace cutover incomplete", r.stdout)
                self.assertIn("Extra Worker upload failed: physproof-argon", r.stdout)
                self.assertIn("Quiesce event writers", r.stdout)
                self.assertNotIn("verified and live", r.stdout)
                self.assertNotIn("To rollback", r.stdout)
                if data_failure:
                    self.assertIn("Data publication failed too: session journal upload incomplete", r.stdout)

    def test_a_failed_verification_still_exits_2(self):
        r = self.verdict(prod_ok="false", search_ok="false")
        self.assertEqual(r.returncode, 2)
        self.assertIn("POST-DEPLOY VERIFICATION FAILED", r.stdout)
        self.assertIn("The site may be broken", r.stdout)
        self.assertIn("Warnings: search index not rebuilt", r.stdout)
        self.assertNotIn("verified and live", r.stdout)

    def test_unset_stage_variables_do_not_trip_set_u(self):
        r = run("DOMAIN=example.test\nPROD_OK=true\n" + VERDICT)
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertIn("✅ Dashboard verified and live", r.stdout)

    def test_a_data_only_failure_is_named_without_rollback_advice(self):
        r = self.verdict(prod_ok="false", data_failures="; session journal upload incomplete", layer2_checked="false")
        self.assertEqual(r.returncode, 2, r.stdout)
        self.assertIn("-> ❌ POST-DEPLOY VERIFICATION FAILED: data publication: session journal upload incomplete",
                      r.stdout)
        self.assertIn("No check of the deployed code failed", r.stdout)
        self.assertIn("Re-run make deploy", r.stdout)
        self.assertIn("Warnings: client JS syntax not checked", r.stdout, "a skipped check is still shown")
        self.assertNotIn("To rollback", r.stdout)
        self.assertNotIn("site may be broken", r.stdout)

    def test_a_failed_code_check_keeps_the_rollback_advice_and_names_the_data_too(self):
        for field in ("code_ok", "routes_ok", "layer5_ok"):
            with self.subTest(field=field):
                r = self.verdict(prod_ok="false", data_failures="; session journal upload incomplete",
                                 **{field: "false"})
                self.assertEqual(r.returncode, 2, r.stdout)
                self.assertIn("-> ❌ POST-DEPLOY VERIFICATION FAILED\n", r.stdout)
                self.assertIn("Data publication failed too: session journal upload incomplete", r.stdout)
                self.assertIn("The site may be broken", r.stdout)
                self.assertIn("To rollback", r.stdout)
                self.assertNotIn("No check of the deployed code failed", r.stdout)


class DeploymentRecording(Sandbox):
    """The blocks that set failure and warning flags, each run against stubs."""

    PROBES_THEN_VERDICT = "PROD_OK=true\n" + PROBES + "\n" + VERDICT

    def upload(self, workers, verdict=False, **env):
        (self.tmp / "headers").write_text("")
        (self.tmp / "index.js").write_text("")
        for worker in workers.split():
            directory = self.tmp / "metadata" / worker
            directory.mkdir(parents=True, exist_ok=True)
            (directory / "metadata.json").write_text("{}")
        ending = '\nPROD_OK=true\n' + VERDICT if verdict else '\necho "failed=[$EXTRA_WORKERS_FAILED]"'
        return self.bash("ACCOUNT_ID=acct\nKV_NAMESPACE_ID=kv\n"
                         f"WORKER_METADATA_DIR='{self.tmp}/metadata'\n"
                         f"CF_HEADERS_FILE='{self.tmp}/headers'\nWORKER_FILE='{self.tmp}/index.js'\n"
                         + UPLOAD + ending,
                         PHYSPROOF_EXTRA_WORKERS=workers, **env)

    def test_the_upload_loop_records_each_refused_or_unreachable_worker(self):
        r = self.upload("good1 bad1 down1", STUB_BAD="bad1", STUB_DOWN="down1")
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertIn("failed=[ bad1 down1]", r.stdout)
        self.assertIn("✅ good1 updated", r.stdout)

    def test_refused_or_unreachable_extra_upload_reaches_a_failed_verdict(self):
        for failure in ({"STUB_BAD": "bad1"}, {"STUB_DOWN": "bad1"}):
            with self.subTest(failure=failure):
                r = self.upload("good1 bad1", verdict=True, **failure)
                self.assertEqual(r.returncode, 2, r.stderr)
                self.assertIn("✅ good1 updated", r.stdout)
                self.assertIn("live-event namespace cutover incomplete", r.stdout)
                self.assertNotIn("verified and live", r.stdout)

    def test_one_and_two_failing_extra_hosts_reach_the_verdict(self):
        for workers, bad, named in [("bad1", "bad1.", "shell missing: bad1"),
                                    ("bad1 good bad2", "bad1. bad2.", "shell missing: bad1 bad2")]:
            with self.subTest(workers=workers):
                r = self.bash("EXTRA_WORKERS_FAILED=''\n" + self.PROBES_THEN_VERDICT,
                              PHYSPROOF_EXTRA_WORKERS=workers, STUB_BAD=bad)
                self.assertEqual(r.returncode, 0, r.stderr)
                self.assertIn("with warnings: extra Worker " + named + "\n", r.stdout)

    def test_a_worker_whose_upload_failed_is_named_once(self):
        r = self.bash("EXTRA_WORKERS_FAILED=' bad1'\n" + self.PROBES_THEN_VERDICT,
                      PHYSPROOF_EXTRA_WORKERS="bad1", STUB_BAD="bad1.")
        self.assertEqual(r.returncode, 2, r.stderr)
        self.assertIn("Extra Worker upload failed: bad1.", r.stdout)
        self.assertEqual(r.stdout.count("Extra Worker upload failed: bad1"), 1)
        self.assertNotIn("shell missing", r.stdout)

    def test_the_probe_list_starts_empty(self):
        # Not inherited from the environment: a stale value would name a host
        # this deploy never probed.
        r = self.bash("EXTRA_WORKERS_FAILED=''\n" + self.PROBES_THEN_VERDICT,
                      PHYSPROOF_EXTRA_WORKERS="good", EXTRA_PROBES_FAILED=" stale")
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertIn("✅ Dashboard verified and live", r.stdout)

    def test_a_missing_primary_argon_shell_is_named(self):
        r = self.bash("EXTRA_WORKERS_FAILED=''\n" + self.PROBES_THEN_VERDICT,
                      PHYSPROOF_EXTRA_WORKERS="good", STUB_BAD="example.test/argon")
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertIn("⚠ Layer 4 (API): https://example.test/argon", r.stdout)
        self.assertIn("with warnings: /argon shell or sanitizer tag missing on example.test\n", r.stdout)

    def test_each_skipped_declaration_index_is_named(self):
        cases = {
            "build failed": ("import sys; sys.exit(1)", "decl-index build failed", False),
            "empty index": ("open('.decl-index.json', 'w').close()", ".decl-index.json empty", False),
            "built": ("open('.decl-index.json', 'w').write('{}')", "kv_put decl-index", True),
        }
        for name, (builder, line, ok) in cases.items():
            with self.subTest(name):
                (self.tmp / ".decl-index.json").unlink(missing_ok=True)
                self.stub("scripts/build-decl-index.py", builder)
                r = self.bash('kv_put() { echo "kv_put $1"; }\nPROD_OK=true\n' + DECL + "\n" + VERDICT)
                self.assertEqual(r.returncode, 0, r.stderr)
                self.assertIn(line, r.stdout)
                self.assertEqual("✅ Dashboard verified and live" in r.stdout, ok, r.stdout)
                self.assertEqual("declaration index not rebuilt" in r.stdout, not ok, r.stdout)

    def test_a_failed_search_index_rebuild_is_named(self):
        self.stub("scripts/build-search-index.py", "import sys; print('boom'); sys.exit(1)")
        r = self.bash("PROD_OK=true\n" + SEARCH + "\n" + VERDICT)
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertIn("with warnings: search index not rebuilt (live index unchanged)", r.stdout)

    def test_a_layer2_that_could_not_extract_the_client_js_is_named(self):
        r = self.bash("PROD_OK=true\nPROD_HTML=''\n" + LAYER2 + "\n" + VERDICT)
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertIn("Layer 2 (JS syntax): Could not extract client JS", r.stdout)
        self.assertIn("with warnings: client JS syntax not checked", r.stdout)

    def test_a_checked_client_js_adds_no_warning(self):
        page = "<html><script>" + "var a = 1;\n" * 200 + "</script></html>"
        r = self.bash("PROD_OK=true\nPROD_HTML=\"$PAGE\"\n" + LAYER2 + "\n" + VERDICT, PAGE=page)
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertIn("✅ Layer 2 (JS syntax)", r.stdout)
        self.assertIn("✅ Dashboard verified and live", r.stdout)


class DataPush(Sandbox):
    """The deploy's push-dashboard.sh step, against a stub push."""

    # Records the switches it was given, writes the causes in STUB_CAUSES the
    # way push-dashboard.sh does, and exits STUB_RC.
    STUB_PUSH = '''#!/bin/bash
printf 'FULL_JOURNAL_PUSH=%s REQUIRE_DASHBOARD_SYNC=%s\\n' "${FULL_JOURNAL_PUSH:-}" "${REQUIRE_DASHBOARD_SYNC:-}" > "$STUB_SEEN"
if [ -n "${DASHBOARD_FAILURE_CAUSES_OUT:-}" ]; then
    : > "$DASHBOARD_FAILURE_CAUSES_OUT"
    for c in ${STUB_CAUSES:-}; do echo "$c" >> "$DASHBOARD_FAILURE_CAUSES_OUT"; done
    echo "$DASHBOARD_FAILURE_CAUSES_OUT" > "$STUB_SEEN.causes-path"
fi
exit "${STUB_RC:-0}"
'''

    def setUp(self):
        super().setUp()
        self.stub("scripts/push-dashboard.sh", self.STUB_PUSH)

    def sync(self, rc=0, causes="", kv_fail=0, prod_ok="true"):
        r = self.bash(f"PROD_OK={prod_ok}\nKV_FAIL={kv_fail}\n" + SYNC
                      + '\necho "PROD_OK=$PROD_OK CODE_CHECKS_OK=$CODE_CHECKS_OK"\necho "DATA=[${DATA_FAILURES#; }]"',
                      STUB_RC=str(rc), STUB_CAUSES=causes, STUB_SEEN=str(self.tmp / "seen"))
        self.assertEqual(r.returncode, 0, r.stdout + r.stderr)
        return r

    def test_the_deploy_push_sends_every_journal(self):
        self.sync()
        self.assertEqual((self.tmp / "seen").read_text(), "FULL_JOURNAL_PUSH=1 REQUIRE_DASHBOARD_SYNC=1\n")

    def test_a_clean_push_leaves_no_data_failure(self):
        r = self.sync()
        self.assertIn("PROD_OK=true CODE_CHECKS_OK=true", r.stdout)
        self.assertIn("DATA=[]", r.stdout)
        causes = Path((self.tmp / "seen.causes-path").read_text().strip())
        self.assertFalse(causes.exists(), "the causes file is removed")

    def test_each_cause_the_push_records_is_named(self):
        cases = {
            "freshness": "pushed but not live (the push's fidelity check, table above)",
            "journal-upload": "session journal upload incomplete",
            "journal-not-served": "newest session journal not served after the push",
            "freshness journal-upload": "pushed but not live (the push's fidelity check, table above); "
                                        "session journal upload incomplete",
            "": "source data sync failed (push-dashboard.sh exit 1)",
        }
        for causes, named in cases.items():
            with self.subTest(causes=causes):
                r = self.sync(rc=1, causes=causes)
                self.assertIn("PROD_OK=false CODE_CHECKS_OK=true", r.stdout)
                self.assertIn("DATA=[" + named + "]", r.stdout)
                self.assertIn("❌ Source data sync failed", r.stdout)

    def test_it_reads_every_word_push_dashboard_writes(self):
        push = (ROOT / "scripts/push-dashboard.sh").read_text()
        written = set(re.findall(r"(?m)record_failure_cause ([a-z-]+)(?=\s*(?:;|$))", push))
        self.assertEqual(written, {"freshness", "journal-upload", "journal-not-served"})
        self.assertEqual(set(re.findall(r'case "\$SYNC_CAUSES" in \*" ([a-z-]+) "\*\)', SYNC)), written)

    def test_failed_kv_puts_are_a_data_failure(self):
        r = self.sync(kv_fail=3)
        self.assertIn("PROD_OK=false", r.stdout)
        self.assertIn("DATA=[3 KV put(s) failed (those keys are stale)]", r.stdout)

    def test_the_code_checks_before_the_push_are_kept_apart(self):
        r = self.sync(prod_ok="false")
        self.assertIn("PROD_OK=false CODE_CHECKS_OK=false", r.stdout)

    def test_a_journal_only_failure_ends_on_the_data_verdict(self):
        r = self.bash("PROD_OK=true\nKV_FAIL=0\n" + SYNC + "\n" + VERDICT,
                      STUB_RC="1", STUB_CAUSES="journal-upload", STUB_SEEN=str(self.tmp / "seen"))
        self.assertEqual(r.returncode, 2, r.stdout + r.stderr)
        self.assertIn("POST-DEPLOY VERIFICATION FAILED: data publication: session journal upload incomplete", r.stdout)
        self.assertNotIn("To rollback", r.stdout)


class LatestJournalProbe(Sandbox):
    def latest(self, layer4_ok="true", data_failures="", fail=""):
        return self.bash(f'probe_route() {{ [ "$1" != "{fail}" ]; }}\n'
                         f"LATEST_SESSION=12\nLAYER4_OK={layer4_ok}\nDATA_FAILURES='{data_failures}'\nPROBE_COUNT=0\n"
                         + LATEST + '\necho "L4=$LAYER4_OK ROUTES=$LAYER4_ROUTES_OK DATA=[${DATA_FAILURES#; }]"')

    def test_a_newest_journal_not_served_is_a_data_failure(self):
        r = self.latest(fail="/api/session/12")
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertIn("L4=false ROUTES=true DATA=[newest session journal not served (/api/session/12)]", r.stdout)

    def test_the_push_reporting_it_first_is_not_repeated(self):
        r = self.latest(fail="/api/session/12", data_failures="; newest session journal not served after the push")
        self.assertIn("DATA=[newest session journal not served after the push]", r.stdout)

    def test_another_layer4_failure_stays_a_route_failure(self):
        r = self.latest(layer4_ok="false")
        self.assertIn("L4=false ROUTES=false DATA=[]", r.stdout)

    def test_a_served_journal_adds_nothing(self):
        r = self.latest()
        self.assertIn("L4=true ROUTES=true DATA=[]", r.stdout)


class HeaderFreshnessFlag(Sandbox):
    def gate(self, rc=None):
        if rc is not None:
            self.stub("scripts/check-dashboard-freshness.py", f"import sys; sys.exit({rc})")
        return self.bash("PROD_OK=true\n" + LAYER5 + '\necho "PROD_OK=$PROD_OK LAYER5_OK=$LAYER5_OK"')

    def test_only_exit_0_keeps_layer5_ok(self):
        for rc, ok in [(0, "true"), (1, "false"), (2, "false"), (3, "false")]:
            with self.subTest(rc=rc):
                r = self.gate(rc)
                self.assertEqual(r.returncode, 0, r.stderr)
                self.assertIn(f"PROD_OK={ok} LAYER5_OK={ok}", r.stdout)

    def test_a_missing_checker_is_not_ok(self):
        r = self.gate()
        self.assertIn("PROD_OK=false LAYER5_OK=false", r.stdout)


class NewestJournalLookup(unittest.TestCase):
    def lookup(self, names):
        with tempfile.TemporaryDirectory() as d:
            (Path(d) / "JOURNAL").mkdir()
            for n in names:
                (Path(d) / "JOURNAL" / n).write_text("")
            return run(f"PROJECT_DIR='{d}'\n" + LOOKUP + '\necho "latest=[$LATEST_SESSION]"')

    def test_no_journal_leaves_it_empty_instead_of_killing_the_deploy(self):
        r = self.lookup([])
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertIn("latest=[]", r.stdout)

    def test_picks_the_highest_number_not_the_last_name(self):
        r = self.lookup(["session-99.md", "session-1025.md", "session-0100.md", "session-1025.mobile.svg"])
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertIn("latest=[1025]", r.stdout)


if __name__ == "__main__":
    unittest.main(verbosity=2)
