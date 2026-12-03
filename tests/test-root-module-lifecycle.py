#!/usr/bin/env python3
"""Regression: the session lifecycle keys on the root module PhysProof.lean.

77aee43fd made the freshness checker's census contract include PhysProof.lean,
as axiom-closure-census.py does. Its independent review
(META/claude-sync-2026-10-10/compassionate-decision/README.md) found the same
omission at six lifecycle sites, each with a concrete failure:

  _session-lib.sh check_lean_changes   close-out derived "clean" for an unbuilt
                                       root edit (CLAUDE.md said "Build
                                       completed successfully")
  start-session.sh build cache         "Build cache hit" after pulling a
                                       root-only commit, so the newly imported
                                       module was never compiled
  closeout-build-guard.sh              no "not re-verified" warning
    (+ doc-freshness-guard.sh)         (+ regenerated CLAUDE.md as clean)
  dashboard-autosync.sh                no republish after a root-only commit
    (+ freshness-watchdog.py)          (+ no "behind HEAD" warning)
  push-dashboard.sh                    no dirty flag covering PhysProof.lean
  build-proof-atlas.py                 stage 1 passed an unbuilt root edit and
                                       failed later with the wrong diagnosis

The four build-stamp sites now ask scripts/_build_status.py, the derivation the
dashboard build pill uses; each is checked against every kind of build input,
not only the root. The publish identity lives in scripts/_tree_identity.py,
which push-dashboard.sh records with and autosync and the watchdog judge with.
Every case runs the real code: whole scripts, a function or a marked block cut
from them, or a module imported by path, in a throwaway tree or git repo. The
only stand-ins are inputs the code reads (a stamp, a record, stub doc tools,
the payload hash and fingerprint handed to the meta write). Git, in
subprocesses and in-process, runs with the user's global and system config
disabled and with no inherited GIT_* or guard-skipping variables.

Mutation check (2026-10-11), each run on a copy of scripts/ from git:
- Pre-fix scripts (cd03de8b0), with the build-cache markers added around that
  start-session.sh block so it can be cut and the current _tree_identity.py
  copied in as a fixture: 22 of the 31 tests fail or error, including a
  root-module case at every site. The 9 that pass are controls (a current
  tree stays current, a module commit still triggers, an unreadable HEAD
  gives no verdict) or exercise only the copied fixture.
- The first version of this fix, reviewed before it was pushed: 4 fail, namely
  the source_dirty flag (3) and the republish when Python cannot run the
  helper (exit 2).
"""

import contextlib
import importlib.util
import json
import os
import shutil
import subprocess
import sys
import tempfile
import time
import unittest
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import Mock, patch

ROOT = Path(__file__).resolve().parents[1]
SCRIPTS = ROOT / "scripts"


def load(name, filename):
    spec = importlib.util.spec_from_file_location(name, SCRIPTS / filename)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


# Git isolated from the user's global config (signing, hooksPath, templates)
# and from any repository the caller's environment points at (a hook exports
# GIT_DIR / GIT_INDEX_FILE). The guards' own switches are not inherited either:
# `make test STRICT=1` or an exported SKIP_* must not change what is tested.
_DROP = {"STRICT", "SKIP_CLOSEOUT_BUILD_GUARD", "SKIP_DOC_FRESHNESS",
         "CLOSEOUT_GUARD_STAGED", "DOC_GUARD_STAGED"}
GIT_ENV = {k: v for k, v in os.environ.items() if k not in _DROP and not k.startswith("GIT_")}
GIT_ENV.update(GIT_CONFIG_GLOBAL=os.devnull, GIT_CONFIG_NOSYSTEM="1",
               GIT_AUTHOR_NAME="lifecycle test", GIT_AUTHOR_EMAIL="test@example.invalid",
               GIT_COMMITTER_NAME="lifecycle test", GIT_COMMITTER_EMAIL="test@example.invalid")


@contextlib.contextmanager
def isolated_git():
    """The same isolation for code that runs git in this process."""
    with patch.dict(os.environ, GIT_ENV, clear=True):
        yield


T0 = time.time() - 10_000
STAMP_T = T0 + 10
NEWER_T = T0 + 20
INPUT_KINDS = ("PhysProof.lean", "PhysProof/A.lean", "lakefile.toml", "lean-toolchain", "lake-manifest.json")


def stamp(path, t, text="-- fixture\n"):
    path.parent.mkdir(parents=True, exist_ok=True)
    if not path.exists():
        path.write_text(text)
    os.utime(path, (t, t))


def git(root, *args):
    return subprocess.run(["git", "-C", str(root), *args], env=GIT_ENV, check=True,
                          capture_output=True, text=True).stdout.strip()


def cut(script, begin, end):
    """The text of `script` from the line starting with `begin` through the
    line starting with `end`; fails the test when the markers are missing."""
    lines = (SCRIPTS / script).read_text().splitlines()
    starts = [i for i, ln in enumerate(lines) if ln.startswith(begin)]
    if len(starts) != 1:
        raise AssertionError(f"{script}: expected one line starting {begin!r}, found {len(starts)}")
    stop = next((i for i in range(starts[0], len(lines)) if lines[i].startswith(end)), None)
    if stop is None:
        raise AssertionError(f"{script}: no line starting {end!r} after {begin!r}")
    return "\n".join(lines[starts[0]:stop + 1]) + "\n"


class Tree:
    """A throwaway project tree: Lean sources and build inputs at T0, the clean
    stamp at T0+10, and copies of the named scripts under scripts/ (they find
    the project from their own location)."""

    def __init__(self, tmp, scripts=(), repo=False):
        self.root = Path(tmp)
        for rel in INPUT_KINDS:
            stamp(self.root / rel, T0)
        stamp(self.root / ".build-clean-stamp", STAMP_T, "")
        (self.root / "scripts").mkdir()
        for name in scripts:
            shutil.copy2(SCRIPTS / name, self.root / "scripts" / name)
        if repo:
            git(self.root, "init", "-q", "-b", "main")
            git(self.root, "add", "-A")
            git(self.root, "commit", "-q", "-m", "initial")

    def touch(self, rel, t=NEWER_T):
        stamp(self.root / rel, t)

    def write_script(self, name, text):
        path = self.root / "scripts" / name
        path.write_text(text)
        path.chmod(0o755)

    def bash(self, script, env=None):
        return subprocess.run(["bash", "-c", script], cwd=self.root, capture_output=True, text=True,
                              env=dict(GIT_ENV, **(env or {})), timeout=120)


class PerInputKind:
    """Mixin: run `check(tree)` once per build-input kind, each in a fresh tree
    where only that input is newer than the stamp."""

    scripts = ()
    repo = False

    def make_tree(self, tmp):
        return Tree(tmp, scripts=self.scripts, repo=self.repo)

    def each_kind(self, check):
        for rel in INPUT_KINDS:
            with self.subTest(changed=rel), tempfile.TemporaryDirectory() as tmp:
                tree = self.make_tree(tmp)
                tree.touch(rel)
                check(tree, rel)


# ── 1. the shared input set ────────────────────────────────────────────────
class BuildInputsNewerThan(unittest.TestCase):
    """_build_status.inputs_newer_than / --newer-than: the set the four
    build-stamp sites now share with the dashboard build pill."""

    bs = load("_rml_build_status", "_build_status.py")

    def newer(self, tree):
        return self.bs.inputs_newer_than(tree.root, tree.root / ".build-clean-stamp")

    def test_control_nothing_newer(self):
        with tempfile.TemporaryDirectory() as tmp:
            self.assertEqual(self.newer(Tree(tmp)), [])

    def test_each_input_kind_is_seen_alone(self):
        for rel in INPUT_KINDS:
            with self.subTest(changed=rel), tempfile.TemporaryDirectory() as tmp:
                tree = Tree(tmp)
                tree.touch(rel)
                self.assertEqual(self.newer(tree), [rel])

    def test_agrees_with_the_pill_derivation(self):
        # The key the shell sites now follow is the one get_build_status uses,
        # including the boundary: an input exactly as old as the stamp is current.
        cases = [(None, None)] + [(rel, NEWER_T) for rel in INPUT_KINDS] + [(rel, STAMP_T) for rel in INPUT_KINDS]
        for rel, t in cases:
            with self.subTest(changed=rel, t=t), tempfile.TemporaryDirectory() as tmp:
                tree = Tree(tmp)
                if rel:
                    tree.touch(rel, t)
                status, _ = self.bs.get_build_status(tree.root)
                self.assertEqual(status, "unknown" if self.newer(tree) else "clean")
                self.assertEqual(bool(self.newer(tree)), t == NEWER_T)

    def test_cli_lists_and_fails_closed(self):
        with tempfile.TemporaryDirectory() as tmp:
            tree = Tree(tmp)
            tree.touch("PhysProof.lean")
            run = lambda ref: subprocess.run(  # noqa: E731
                [sys.executable, str(SCRIPTS / "_build_status.py"), "--root", str(tree.root),
                 "--newer-than", ref], cwd=tree.root, capture_output=True, text=True)
            ok = run(".build-clean-stamp")
            self.assertEqual((ok.returncode, ok.stdout), (0, "PhysProof.lean\n"))
            self.assertEqual(run("no-such-stamp").returncode, 2)


# ── 2. _session-lib.sh check_lean_changes (end-session derive_build_status) ─
class SessionLibCheckLeanChanges(PerInputKind, unittest.TestCase):
    scripts = ("_session-lib.sh", "_build_status.py", "_lean_sources.py")

    def changed(self, tree):
        return tree.bash(". scripts/_session-lib.sh; check_lean_changes .build-clean-stamp").returncode == 0

    def test_control_clean(self):
        with tempfile.TemporaryDirectory() as tmp:
            self.assertFalse(self.changed(self.make_tree(tmp)))

    def test_every_build_input_is_a_change(self):
        self.each_kind(lambda tree, rel: self.assertTrue(self.changed(tree)))

    def test_missing_stamp_and_unanswerable_check_assume_changes(self):
        with tempfile.TemporaryDirectory() as tmp:
            tree = self.make_tree(tmp)
            (tree.root / "scripts" / "_build_status.py").unlink()
            self.assertTrue(self.changed(tree))
            (tree.root / ".build-clean-stamp").unlink()
            self.assertTrue(self.changed(tree))


# ── 3. start-session.sh build cache ────────────────────────────────────────
class StartSessionBuildCache(PerInputKind, unittest.TestCase):
    scripts = ("_session-lib.sh", "_build_status.py", "_lean_sources.py")

    @classmethod
    def setUpClass(cls):
        cls.block = cut("start-session.sh", "# BEGIN build-cache block", "# END build-cache block")

    def run_block(self, tree, warm):
        (tree.root / "block.sh").write_text(self.block)
        r = tree.bash(". scripts/_session-lib.sh; WARM_START=%s; LOOP_BUILD_CLEAN=true; "
                      ". ./block.sh; echo \"BUILD_CACHED=$BUILD_CACHED\"" % ("true" if warm else "false"))
        self.assertEqual(r.returncode, 0, r.stderr)
        return r.stdout

    def test_control_cache_hit(self):
        for warm in (False, True):
            with self.subTest(warm=warm), tempfile.TemporaryDirectory() as tmp:
                out = self.run_block(self.make_tree(tmp), warm)
                self.assertIn("BUILD_CACHED=true", out)
                self.assertRegex(out, "build skipped|Build cache hit")

    def test_every_build_input_change_rebuilds(self):
        def check(tree, rel):
            for warm in (False, True):
                out = self.run_block(tree, warm)
                self.assertIn("BUILD_CACHED=false", out, f"warm={warm}")
                self.assertNotIn("Build cache hit", out)
        self.each_kind(check)


# ── 4. closeout-build-guard.sh, the whole script ───────────────────────────
class CloseoutBuildGuard(PerInputKind, unittest.TestCase):
    scripts = ("closeout-build-guard.sh", "_build_status.py", "_lean_sources.py")
    repo = True

    def guard(self, tree, strict=False):
        env = {"CLOSEOUT_GUARD_STAGED": "JOURNAL/session-1.md"}
        if strict:
            env["STRICT"] = "1"
        return tree.bash("bash scripts/closeout-build-guard.sh", env)

    def test_control_no_warning(self):
        with tempfile.TemporaryDirectory() as tmp:
            r = self.guard(self.make_tree(tmp), strict=True)
            self.assertEqual(r.returncode, 0, r.stdout)
            self.assertNotIn("not re-verified", r.stdout)

    def test_every_build_input_change_warns_and_names_it(self):
        def check(tree, rel):
            r = self.guard(tree)
            self.assertEqual(r.returncode, 0, r.stdout)
            self.assertIn("not re-verified", r.stdout)
            self.assertIn(rel, r.stdout)
            self.assertEqual(self.guard(tree, strict=True).returncode, 1)
        self.each_kind(check)

    def test_unanswerable_check_warns(self):
        with tempfile.TemporaryDirectory() as tmp:
            tree = self.make_tree(tmp)
            (tree.root / "scripts" / "_build_status.py").unlink()
            r = self.guard(tree)
            self.assertIn("not re-verified", r.stdout)
            self.assertIn("could not be compared", r.stdout)
            self.assertEqual(self.guard(tree, strict=True).returncode, 1)


# ── 4b. doc-freshness-guard.sh, the whole script with stubbed doc tools ────
class DocFreshnessGuard(PerInputKind, unittest.TestCase):
    scripts = ("doc-freshness-guard.sh", "_build_status.py", "_lean_sources.py")
    repo = True

    def make_tree(self, tmp):
        tree = super().make_tree(tmp)
        # Docs drift until a regeneration runs; the regeneration logs the
        # BUILD_STATUS it was given.
        tree.write_script("update-doc-state.py", "")
        tree.write_script("check-doc-freshness.py",
                          "import os, sys\nsys.exit(0 if os.path.exists('.docs-fresh') else 1)\n")
        tree.write_script("update-claude-context.sh",
                          "#!/bin/bash\necho \"$BUILD_STATUS\" >> .regen.log\ntouch .docs-fresh\n")
        return tree

    def guard(self, tree):
        r = tree.bash("bash scripts/doc-freshness-guard.sh", {"DOC_GUARD_STAGED": "JOURNAL/session-1.md"})
        log = tree.root / ".regen.log"
        return r, (log.read_text() if log.exists() else "")

    def test_control_regenerates_as_clean(self):
        with tempfile.TemporaryDirectory() as tmp:
            r, log = self.guard(self.make_tree(tmp))
            self.assertEqual((r.returncode, log), (0, "clean\n"), r.stdout)

    def test_no_build_input_change_regenerates_as_clean(self):
        def check(tree, rel):
            r, log = self.guard(tree)
            self.assertEqual(log, "")
            self.assertEqual(r.returncode, 1, r.stdout)
        self.each_kind(check)

    def test_unanswerable_check_never_regenerates_as_clean(self):
        with tempfile.TemporaryDirectory() as tmp:
            tree = self.make_tree(tmp)
            (tree.root / "scripts" / "_build_status.py").unlink()
            r, log = self.guard(tree)
            self.assertEqual((r.returncode, log), (1, ""), r.stdout)


# ── 5. dashboard-autosync.sh trigger_reason, freshness-watchdog.py ─────────
class SourceIdentityRepo:
    """A git repo with a shipped publish record; commits move the tree or the
    root module after the ship. `record` overrides fields of the record."""

    def __init__(self, tmp, legacy=False, record=None, raw=None):
        self.tree = Tree(tmp, scripts=("_tree_identity.py",), repo=True)
        self.root = self.tree.root
        # The fields push-dashboard.sh records (PushDashboardIdentity runs the
        # producer itself); a legacy record predates physproof_root.
        rec = {"nonce": "n", "git_hash_full": git(self.root, "rev-parse", "HEAD"),
               "physproof_tree": git(self.root, "rev-parse", "HEAD:PhysProof"), "tree_dirty": False}
        if not legacy:
            rec["physproof_root"] = git(self.root, "rev-parse", "HEAD:PhysProof.lean")
        rec.update(record or {})
        self.record = self.root / ".dashboard-last-sync.json"
        self.record.write_text(raw if raw is not None else json.dumps(rec))

    def commit(self, rel, text):
        (self.root / rel).write_text(text)
        git(self.root, "commit", "-q", "-am", f"edit {rel}")


# Records whose shipped root is unknown, or that cannot be read: republish.
UNKNOWN_ROOT = {
    "legacy record, git_hash_full not in this repo": dict(legacy=True, record={"git_hash_full": "0" * 40}),
    "legacy record, no git_hash_full": dict(legacy=True, record={"git_hash_full": None}),
    "physproof_root null": dict(record={"physproof_root": None}),
}
UNREADABLE = {"not JSON": dict(raw="{not json"), "not an object": dict(raw="[1, 2]")}


class AutosyncTrigger(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.function = cut("dashboard-autosync.sh", "trigger_reason() {", "}")

    def trigger(self, repo):
        (repo.root / "trigger.sh").write_text(self.function)
        r = repo.tree.bash(f'ROOT="{repo.root}"; RECORD="{repo.record}"; . ./trigger.sh; trigger_reason')
        return r.returncode == 0, r.stdout.strip()

    def test_control_current_record_does_not_trigger(self):
        for legacy in (False, True):
            with self.subTest(legacy=legacy), tempfile.TemporaryDirectory() as tmp:
                fired, why = self.trigger(SourceIdentityRepo(tmp, legacy))
                self.assertFalse(fired, why)

    def test_root_only_commit_triggers(self):
        for legacy in (False, True):
            with self.subTest(legacy=legacy), tempfile.TemporaryDirectory() as tmp:
                repo = SourceIdentityRepo(tmp, legacy)
                repo.commit("PhysProof.lean", "import PhysProof.B\n")
                fired, why = self.trigger(repo)
                self.assertTrue(fired)
                self.assertIn("PhysProof.lean", why)

    def test_submodule_commit_still_triggers(self):
        with tempfile.TemporaryDirectory() as tmp:
            repo = SourceIdentityRepo(tmp)
            repo.commit("PhysProof/A.lean", "theorem a : True := trivial\n")
            fired, why = self.trigger(repo)
            self.assertTrue(fired)
            self.assertIn("HEAD:PhysProof ", why)

    def test_unknown_or_unreadable_record_triggers(self):
        for name, kw in {**UNKNOWN_ROOT, **UNREADABLE}.items():
            with self.subTest(name), tempfile.TemporaryDirectory() as tmp:
                fired, why = self.trigger(SourceIdentityRepo(tmp, **kw))
                self.assertTrue(fired, name)
                self.assertRegex(why, "does not say which PhysProof.lean|unreadable")

    def test_failed_identity_check_republishes(self):
        # 1: a crash; 2: what Python returns when it cannot open the helper.
        for name, body in (("crash", "raise SystemExit(1)\n"), ("cannot run", None)):
            with self.subTest(name), tempfile.TemporaryDirectory() as tmp:
                repo = SourceIdentityRepo(tmp)
                helper = repo.root / "scripts" / "_tree_identity.py"
                if body is None:
                    helper.unlink()
                else:
                    helper.write_text(body)
                fired, why = self.trigger(repo)
                self.assertTrue(fired)
                self.assertIn("identity check failed", why)

    def test_unreadable_head_gives_no_identity_verdict(self):
        with tempfile.TemporaryDirectory() as tmp:
            repo = SourceIdentityRepo(tmp)
            git(repo.root, "rm", "-q", "-r", "PhysProof")
            git(repo.root, "commit", "-q", "-m", "no PhysProof tree")
            fired, why = self.trigger(repo)
            self.assertFalse(fired, why)


class WatchdogBehindHead(unittest.TestCase):
    wd = load("_rml_watchdog", "freshness-watchdog.py")

    def status(self, repo):
        with patch.object(self.wd, "PROJECT_ROOT", repo.root), isolated_git():
            level, message, _ = self.wd.check_dashboard_sync()
        return level, message

    def test_control_not_behind(self):
        for legacy in (False, True):
            with self.subTest(legacy=legacy), tempfile.TemporaryDirectory() as tmp:
                _, message = self.status(SourceIdentityRepo(tmp, legacy))
                self.assertNotIn("behind HEAD", message)

    def test_root_only_commit_is_behind(self):
        for legacy in (False, True):
            with self.subTest(legacy=legacy), tempfile.TemporaryDirectory() as tmp:
                repo = SourceIdentityRepo(tmp, legacy)
                repo.commit("PhysProof.lean", "import PhysProof.B\n")
                level, message = self.status(repo)
                self.assertEqual(level, "YELLOW")
                self.assertIn("behind HEAD", message)
                self.assertIn("PhysProof.lean", message)

    def test_submodule_commit_is_behind(self):
        with tempfile.TemporaryDirectory() as tmp:
            repo = SourceIdentityRepo(tmp)
            repo.commit("PhysProof/A.lean", "theorem a : True := trivial\n")
            level, message = self.status(repo)
            self.assertEqual(level, "YELLOW")
            self.assertIn("HEAD:PhysProof ", message)

    def test_unknown_root_is_behind(self):
        for name, kw in UNKNOWN_ROOT.items():
            with self.subTest(name), tempfile.TemporaryDirectory() as tmp:
                level, message = self.status(SourceIdentityRepo(tmp, **kw))
                self.assertEqual(level, "YELLOW")
                self.assertIn("does not say which PhysProof.lean", message)


# ── 6. push-dashboard.sh publish identity and ship record ──────────────────
class PushDashboardIdentity(unittest.TestCase):
    """Runs push-dashboard.sh's own publish block, its meta handoff and its
    record writer. The payload hash and fingerprint the handoff reads are the
    only stand-ins."""

    source = (SCRIPTS / "push-dashboard.sh").read_text()
    META_WRITE = "with open(os.environ['PUBLISH_META_FILE'], 'w') as f:"

    def publish(self, root):
        """(publish dict, meta written by the real handoff)."""
        start = self.source.index("def _git_out(")
        stop = self.source.index("sorry_db['publish'] = dict(publish)")
        m0 = self.source.index(self.META_WRITE)
        m1 = self.source.index("tree_fingerprint=_fingerprint), f)", m0) + len("tree_fingerprint=_fingerprint), f)")
        snippet = ("import json, os, subprocess, sys\n" + self.source[start:stop]
                   + "payload = {'git_hash': 'h'}\n_fingerprint = 'f'\n" + self.source[m0:m1] + "\n"
                   + "print(json.dumps(publish))\n")
        meta = root / "meta.json"
        r = subprocess.run([sys.executable, "-c", snippet], cwd=root, capture_output=True, text=True,
                           env=dict(GIT_ENV, PYTHONPATH=str(SCRIPTS), PUBLISH_META_FILE=str(meta)), timeout=60)
        self.assertEqual(r.returncode, 0, r.stderr)
        return json.loads(r.stdout), meta

    def write_record(self, root, meta):
        record_py = self.source.split("<<'RECORDPY'\n", 1)[1].split("\nRECORDPY", 1)[0]
        payload = root / "payload.json"
        payload.write_text("{}")
        r = subprocess.run([sys.executable, "-", str(meta), str(payload)], input=record_py, cwd=root,
                           capture_output=True, text=True, env=GIT_ENV, timeout=60)
        self.assertEqual(r.returncode, 0, r.stderr)
        return json.loads((root / ".dashboard-last-sync.json").read_text())

    def test_dirty_flags(self):
        # tree_dirty keeps its PhysProof/-only meaning (deployed clients word it
        # so); source_dirty covers the root module as well.
        with tempfile.TemporaryDirectory() as tmp:
            tree = Tree(tmp, repo=True)
            pub, _ = self.publish(tree.root)
            self.assertEqual((pub["tree_dirty"], pub["source_dirty"]), (False, False))
            (tree.root / "PhysProof.lean").write_text("import PhysProof.B\n")
            pub, _ = self.publish(tree.root)
            self.assertEqual((pub["tree_dirty"], pub["source_dirty"]), (False, True))
            (tree.root / "PhysProof/A.lean").write_text("theorem a : True := trivial\n")
            pub, _ = self.publish(tree.root)
            self.assertEqual((pub["tree_dirty"], pub["source_dirty"]), (True, True))

    def test_dirty_flags_are_unknown_when_git_fails(self):
        ti = load("_rml_tree_identity_dirty", "_tree_identity.py")
        with tempfile.TemporaryDirectory() as tmp, isolated_git():
            fields = ti.publish_fields(Tree(tmp).root)  # not a repository
        self.assertEqual((fields["tree_dirty"], fields["source_dirty"]), (None, None))

    def test_record_carries_the_root_and_autosync_reads_it(self):
        ti = load("_rml_tree_identity_e2e", "_tree_identity.py")
        with tempfile.TemporaryDirectory() as tmp:
            tree = Tree(tmp, repo=True)
            _, meta = self.publish(tree.root)
            record = self.write_record(tree.root, meta)
            self.assertEqual(record["physproof_root"], git(tree.root, "rev-parse", "HEAD:PhysProof.lean"))
            self.assertEqual(record["physproof_tree"], git(tree.root, "rev-parse", "HEAD:PhysProof"))
            self.assertEqual((record["tree_dirty"], record["source_dirty"]), (False, False))
            with isolated_git():
                self.assertIsNone(ti.behind_reason(record, tree.root))
            (tree.root / "PhysProof.lean").write_text("import PhysProof.B\n")
            git(tree.root, "commit", "-q", "-am", "root-only")
            with isolated_git():
                self.assertIn("PhysProof.lean", ti.behind_reason(record, tree.root) or "")


# ── 7. build-proof-atlas.py stage 1 ────────────────────────────────────────
class AtlasStageOneRootModule(unittest.TestCase):
    atlas = load("_rml_atlas", "build-proof-atlas.py")
    census = load("_rml_census", "axiom-closure-census.py")

    def stage1(self, root_ilean_t, *, complete=True):
        with tempfile.TemporaryDirectory() as td:
            root = Path(td)
            ilean_root = root / ".lake/build/lib/lean"
            stamp(root / "PhysProof/A.lean", 10)
            stamp(ilean_root / "PhysProof/A.ilean", 11)
            stamp(root / "PhysProof.lean", 10)
            stamp(ilean_root / "PhysProof.ilean", root_ilean_t)
            stamp(root / ".decl-index.json", 12, "{}")
            # Supply synthetic inputs to the real strict census evaluator, not
            # an unconditional current verdict or the obsolete cache-only API.
            binding = {"complete": True, "errors": [], "source": {"files": {
                "PhysProof.lean": "root", "PhysProof/A.lean": "module"}}}
            census = {"query_scope": self.census.QUERY_SCOPE,
                      "generated": "2026-11-04T00:00:00Z", "lean_max_mtime": 10,
                      "olean_max_mtime": 11, "scanned": 1, "pure": 1, "impure_count": 0,
                      "impure": {}, "carriers": {},
                      "module_totals": {"PhysProof.A": {"pure": 1, "impure": 0}},
                      "binding": binding, "binding_sha256": self.census.binding_digest(binding),
                      "coverage": {"complete": complete, "query_scope": self.census.QUERY_SCOPE,
                                   "modules": ["PhysProof", "PhysProof.A"], "declarations": 1}}
            pure = {"query_scope": self.census.QUERY_SCOPE, "lean_max_mtime": 10,
                    "pure_names": ["PhysProof.a"], "pure_modules": {"PhysProof.a": "PhysProof.A"},
                    "binding_sha256": census["binding_sha256"]}
            census["census_id"] = pure["census_id"] = self.census.pair_id(census, pure)
            run = lambda cmd, **kw: SimpleNamespace(returncode=0, stdout="head", stderr="")  # noqa: E731
            sha = Mock(return_value="sha")
            a = SimpleNamespace(args=SimpleNamespace(modules_prefix=["PhysProof.A"], allow_stale=False,
                                                     out=str(root / "out"), force=False, stars=2),
                                report={}, timer=SimpleNamespace(stage=lambda x: None))
            with patch.object(self.atlas, "ROOT", str(root)), \
                    patch.object(self.atlas, "ILEAN_ROOT", str(ilean_root)), \
                    patch.object(self.atlas, "lean_files", return_value=["PhysProof/A.lean"]), \
                    patch.object(self.atlas, "import_script", return_value=self.census), \
                    patch.object(self.census, "lean_max_mtime", return_value=10), \
                    patch.object(self.census, "load_cache", return_value=census), \
                    patch.object(self.census, "load_pure", return_value=pure), \
                    patch.object(self.census, "capture_binding", return_value=binding), \
                    patch.object(self.atlas, "compute_inputs_sha", sha), \
                    patch.object(self.atlas.subprocess, "run", side_effect=run):
                code = 0
                try:
                    self.atlas.stage1_freshness(a)
                except SystemExit as e:
                    code = e.code
            return code, a, sha

    def test_control_current_root_passes_and_keys_the_cache_on_it(self):
        code, a, sha = self.stage1(11)
        self.assertEqual(code, 0)
        self.assertEqual(a.report["stage1"]["staleIleans"], [])
        self.assertEqual(a.report["stage1"]["censusStatus"], "current")
        self.assertTrue(a.census_current)
        self.assertEqual(a.census_pair_sha256, a.report["stage1"]["censusPairSha256"])
        self.assertEqual(a.files, ["PhysProof/A.lean"])  # stage 2 still parses modules only
        self.assertEqual(sha.call_args.args[0], ["PhysProof.lean", "PhysProof/A.lean"])

    def test_unbuilt_root_edit_fails_stage_one_as_stale(self):
        # Checked even under a --modules-prefix that does not select the root.
        code, a, sha = self.stage1(9)
        self.assertEqual(code, 3)
        self.assertEqual(a.report["stage1"]["staleIleans"], ["PhysProof.lean"])
        self.assertFalse(a.census_current)
        sha.assert_not_called()

    def test_current_root_with_incomplete_census_fails_before_cache_key(self):
        code, a, sha = self.stage1(11, complete=False)
        self.assertEqual(code, 1)
        self.assertEqual(a.report["stage1"]["staleIleans"], [])
        self.assertEqual(a.report["stage1"]["censusStatus"], "unverified")
        self.assertIn("incomplete compiled declaration/module coverage",
                      a.report["stage1"]["censusReasons"])
        self.assertFalse(a.census_current)
        self.assertFalse(hasattr(a, "census_pair_sha256"))
        sha.assert_not_called()

    def test_root_module_moves_the_inputs_sha(self):
        with tempfile.TemporaryDirectory() as td:
            root = Path(td)
            stamp(root / "PhysProof/A.lean", 10)
            stamp(root / "PhysProof.lean", 10)
            ilean_of = lambda rel: str(root / (rel[:-5] + ".ilean"))  # noqa: E731
            with patch.object(self.atlas, "ROOT", str(root)), patch.object(self.atlas, "INPUT_FILES", {}):
                files = self.atlas.freshness_files(["PhysProof/A.lean"])
                self.assertEqual(files, ["PhysProof.lean", "PhysProof/A.lean"])
                before = self.atlas.compute_inputs_sha(files, ilean_of, [])
                stamp(root / "PhysProof.lean", 20)
                self.assertEqual(before, self.atlas.compute_inputs_sha(files, ilean_of, []))
                (root / "PhysProof.lean").write_text("import PhysProof.A\n")
                self.assertNotEqual(before, self.atlas.compute_inputs_sha(files, ilean_of, []))


if __name__ == "__main__":
    unittest.main(verbosity=2)
