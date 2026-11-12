#!/usr/bin/env python3
"""Comprehensive regression suite for Package 2 infrastructure, coordination,
honesty detector, and lifecycle fixes (all tests isolated in TemporaryDirectory).
"""

from __future__ import annotations

import fcntl
import importlib.util
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import time
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
SCRIPTS = ROOT / "scripts"
if str(SCRIPTS) not in sys.path:
    sys.path.insert(0, str(SCRIPTS))


def load_module(mod_name: str, rel_script: str):
    path = ROOT / rel_script
    spec = importlib.util.spec_from_file_location(mod_name, path)
    assert spec and spec.loader
    mod = importlib.util.module_from_spec(spec)
    sys.modules[mod_name] = mod
    spec.loader.exec_module(mod)
    return mod


def init_git_repo(repo: Path, branch: str = "main") -> None:
    repo.mkdir(parents=True, exist_ok=True)
    subprocess.run(["git", "init", "-q", "-b", branch, str(repo)], check=True)
    for k, v in (
        ("user.name", "Test User"),
        ("user.email", "test@example.invalid"),
        ("commit.gpgsign", "false"),
        ("core.hooksPath", "/dev/null"),
    ):
        subprocess.run(["git", "-C", str(repo), "config", k, v], check=True)


def git(repo: Path, *args: str) -> str:
    return subprocess.run(
        ["git", "-C", str(repo), *args],
        check=True,
        capture_output=True,
        text=True,
    ).stdout.strip()


class HeavyJobGuardWiringTests(unittest.TestCase):
    def test_reentrant_held_marker_prevents_self_deadlock(self):
        guard = ROOT / "scripts/heavy-job-guard.sh"
        with tempfile.TemporaryDirectory(prefix="physproof-hjg-reentrant-") as td:
            lock_dir = Path(td) / "locks"
            env = {
                **os.environ,
                "PHYSPROOF_HEAVY_LOCK_DIR": str(lock_dir),
                "PHYSPROOF_HEAVY_MAX_SLOTS": "1",
            }
            env.pop("PHYSPROOF_HEAVY_JOB_HELD", None)
            env.pop("PHYSPROOF_SKIP_HEAVY_GUARD", None)
            # Outer heavy-job-guard holds the single slot and invokes a nested
            # heavy-job-guard --no-wait; without PHYSPROOF_HEAVY_JOB_HELD=1
            # re-entrancy this would exit 125 (contended) or deadlock.
            inner_cmd = (
                f'test "${{PHYSPROOF_HEAVY_JOB_HELD:-0}}" = "1" && '
                f'bash "{guard}" --task inner --no-wait -- echo INNER_OK'
            )
            res = subprocess.run(
                ["bash", str(guard), "--task", "outer", "--", "bash", "-c", inner_cmd],
                env=env,
                capture_output=True,
                text=True,
                timeout=15,
            )
            self.assertEqual(res.returncode, 0, res.stderr)
            self.assertIn("INNER_OK", res.stdout)

    def test_skip_heavy_guard_and_lake_lock_wait_zero_contention(self):
        guard = ROOT / "scripts/heavy-job-guard.sh"
        lake_build = ROOT / "scripts/lake-build.sh"
        with tempfile.TemporaryDirectory(prefix="physproof-hjg-lake-") as td:
            base = Path(td)
            lock_dir = base / "locks"
            proj = base / "proj"
            (proj / "scripts").mkdir(parents=True)
            shutil.copy2(guard, proj / "scripts/heavy-job-guard.sh")
            shutil.copy2(lake_build, proj / "scripts/lake-build.sh")
            bin_dir = base / "bin"
            bin_dir.mkdir()
            (bin_dir / "lake").write_text("#!/bin/bash\necho FAKE_LAKE_OK\n")
            (bin_dir / "lake").chmod(0o755)

            # Hold the single heavy-job slot in a background process.
            env_base = {
                **os.environ,
                "PATH": f"{bin_dir}{os.pathsep}{os.environ['PATH']}",
                "PHYSPROOF_HEAVY_LOCK_DIR": str(lock_dir),
                "PHYSPROOF_HEAVY_MAX_SLOTS": "1",
                "LAKE_NO_EMIT": "1",
            }
            env_base.pop("PHYSPROOF_HEAVY_JOB_HELD", None)
            env_base.pop("PHYSPROOF_SKIP_HEAVY_GUARD", None)

            ready_file = base / "held.ready"
            holder = subprocess.Popen(
                [
                    "bash",
                    str(proj / "scripts/heavy-job-guard.sh"),
                    "--task",
                    "holder",
                    "--",
                    "bash",
                    "-c",
                    f'touch "{ready_file}"; sleep 30',
                ],
                env=env_base,
            )
            try:
                deadline = time.monotonic() + 5.0
                while not ready_file.exists() and time.monotonic() < deadline:
                    time.sleep(0.05)
                self.assertTrue(ready_file.exists(), "holder did not acquire heavy slot")

                # LAKE_LOCK_WAIT=0 must fail immediately with exit 75 when slot is held.
                contended = subprocess.run(
                    ["bash", str(proj / "scripts/lake-build.sh"), "PhysProof.Foo"],
                    cwd=proj,
                    env={**env_base, "LAKE_LOCK_WAIT": "0"},
                    capture_output=True,
                    text=True,
                    timeout=10,
                )
                self.assertEqual(contended.returncode, 75, contended.stdout + contended.stderr)

                # PHYSPROOF_SKIP_HEAVY_GUARD=1 bypasses the host heavy-job lock for unit tests.
                skipped = subprocess.run(
                    ["bash", str(proj / "scripts/lake-build.sh"), "PhysProof.Foo"],
                    cwd=proj,
                    env={**env_base, "LAKE_LOCK_WAIT": "0", "PHYSPROOF_SKIP_HEAVY_GUARD": "1"},
                    capture_output=True,
                    text=True,
                    timeout=10,
                )
                self.assertEqual(skipped.returncode, 0, skipped.stdout + skipped.stderr)
                self.assertIn("FAKE_LAKE_OK", skipped.stdout)
            finally:
                holder.terminate()
                try:
                    holder.wait(timeout=5)
                except subprocess.TimeoutExpired:
                    holder.kill()
                    holder.wait()


class CoordinationAndWorktreeToolsTests(unittest.TestCase):
    def test_status_slimming_cuts_large_registry_under_5kb(self):
        coord = load_module("coord_audit_t", "scripts/coordination.py")
        with tempfile.TemporaryDirectory(prefix="physproof-coord-slim-") as td:
            repo = Path(td) / "repo"
            init_git_repo(repo)
            (repo / "README.md").write_text("hi\n")
            git(repo, "add", "README.md")
            git(repo, "commit", "-qm", "init")

            env = {
                k: v for k, v in os.environ.items() if not k.startswith("GIT_")
            }
            env.update(
                GIT_CONFIG_NOSYSTEM="1",
                GIT_CONFIG_GLOBAL=os.devnull,
                PHYSPROOF_AGENT="Fixture worker",
            )
            with patch.dict(os.environ, env, clear=True):
                reg = coord.Registry(repo)
                for i in range(60):
                    c_row = reg.claim(f"closed-{i:03d}", "Codex", [f"PhysProof/M{i}.lean"])
                    for _ in range(6):
                        reg.operation("renew", f"closed-{i:03d}", c_row["token"])
                    reg.operation("release", f"closed-{i:03d}", c_row["token"])
                reg.claim("active-1", "Codex", ["PhysProof/Live.lean"])

            def run_status(*flags: str) -> str:
                r = subprocess.run(
                    [sys.executable, str(ROOT / "scripts/coordination.py"), "--root", str(repo), "status", *flags],
                    env=env,
                    capture_output=True,
                    text=True,
                    check=True,
                )
                return r.stdout

            full_txt = run_status("--full")
            default_txt = run_status()
            active_txt = run_status("--active")
            compact_txt = run_status("--compact")

            self.assertLess(len(default_txt), len(full_txt) * 0.5)
            self.assertLess(len(active_txt.encode("utf-8")), 5000)
            self.assertLess(len(compact_txt.encode("utf-8")), 5000)
            default_json = json.loads(default_txt)
            self.assertEqual(len(default_json["tasks"]), 61)
            by_id = {row["task"]: row for row in default_json["tasks"]}
            self.assertNotIn("history", by_id["closed-000"])
            self.assertIn("history", by_id["active-1"])

            # Verify `archive` rotation moves >7d closed tasks into secret-free archive.jsonl,
            # deduplicates on crash-recovery re-runs, and cuts default status to < 2 KB!
            from datetime import datetime, timedelta, timezone

            reg_file = repo / ".git/physproof-coordination/registry.json"
            raw_db = json.loads(reg_file.read_text(encoding="utf-8"))
            sample_secret = raw_db["tasks"]["closed-000"]["token"]
            old_iso = (datetime.now(timezone.utc) - timedelta(days=9)).isoformat()
            for i in range(60):
                raw_db["tasks"][f"closed-{i:03d}"]["released_at"] = old_iso
            reg_file.write_text(json.dumps(raw_db, indent=2) + "\n", encoding="utf-8")

            # Pre-seed closed-000 in archive.jsonl to test crash-recovery deduplication.
            seed_row = {k: v for k, v in raw_db["tasks"]["closed-000"].items() if k != "token"}
            arch_file = repo / ".git/physproof-coordination/archive.jsonl"
            arch_file.write_text(json.dumps(seed_row, sort_keys=True) + "\n", encoding="utf-8")

            arch_out = json.loads(
                subprocess.run(
                    [sys.executable, str(ROOT / "scripts/coordination.py"), "--root", str(repo), "archive"],
                    env=env,
                    capture_output=True,
                    text=True,
                    check=True,
                ).stdout
            )
            self.assertEqual(arch_out["archived_count"], 60)
            self.assertEqual(arch_out["deduplicated_existing"], 1)
            self.assertEqual(arch_out["remaining_tasks"], 1)
            self.assertEqual(arch_out["total_archived_tasks"], 60)

            arch_text = arch_file.read_text(encoding="utf-8")
            self.assertNotIn(sample_secret, arch_text)
            self.assertEqual(len([ln for ln in arch_text.splitlines() if ln.strip()]), 60)

            post_default = run_status()
            self.assertLess(len(post_default.encode("utf-8")), 2000)
            post_full = json.loads(run_status("--full"))
            self.assertEqual(len(post_full["tasks"]), 61)
            post_single = json.loads(run_status("--task", "closed-000"))
            self.assertEqual(len(post_single["tasks"]), 1)
            self.assertIn("history", post_single["tasks"][0])

    def test_pre_push_pland_gate_blocks_workers_and_allows_integrator_or_loop(self):
        hook = ROOT / ".githooks/pre-push"
        with tempfile.TemporaryDirectory(prefix="physproof-pland-") as td:
            base = Path(td)
            remote = base / "origin.git"
            subprocess.run(["git", "init", "-q", "--bare", str(remote)], check=True)
            repo = base / "repo"
            init_git_repo(repo)
            (repo / ".githooks").mkdir()
            shutil.copy2(hook, repo / ".githooks/pre-push")
            (repo / ".githooks/pre-push").chmod(0o755)
            git(repo, "config", "core.hooksPath", ".githooks")
            git(repo, "remote", "add", "origin", str(remote))
            (repo / "a.txt").write_text("v1\n")
            git(repo, "add", "a.txt")
            git(repo, "commit", "-qm", "v1")

            clean_env = {
                k: v
                for k, v in os.environ.items()
                if k not in ("PHYSPROOF_COORDINATION_ROLE", "PHYSPROOF_LOOP_ACTIVE")
            }

            # Worker pushing directly to refs/heads/main must be refused.
            blocked = subprocess.run(
                ["git", "-C", str(repo), "push", "origin", "HEAD:refs/heads/main"],
                env=clean_env,
                capture_output=True,
                text=True,
            )
            self.assertNotEqual(blocked.returncode, 0)
            self.assertIn("P-land", blocked.stderr)
            self.assertIn("coordination.py submit", blocked.stderr)

            # Worker pushing its own gemini/* branch must succeed.
            worker_branch = subprocess.run(
                ["git", "-C", str(repo), "push", "origin", "HEAD:refs/heads/gemini/test-2026-11-11"],
                env=clean_env,
                capture_output=True,
                text=True,
            )
            self.assertEqual(worker_branch.returncode, 0, worker_branch.stderr)

            # Designated integrator pushing refs/heads/main must succeed.
            allowed_integrator = subprocess.run(
                ["git", "-C", str(repo), "push", "origin", "HEAD:refs/heads/main"],
                env={**clean_env, "PHYSPROOF_COORDINATION_ROLE": "integrator"},
                capture_output=True,
                text=True,
            )
            self.assertEqual(allowed_integrator.returncode, 0, allowed_integrator.stderr)

            # Active loop pushing refs/heads/main (when not marked worker) must succeed.
            (repo / "a.txt").write_text("v2\n")
            git(repo, "add", "a.txt")
            git(repo, "commit", "-qm", "v2")
            allowed_loop = subprocess.run(
                ["git", "-C", str(repo), "push", "origin", "HEAD:refs/heads/main"],
                env={**clean_env, "PHYSPROOF_LOOP_ACTIVE": "1"},
                capture_output=True,
                text=True,
            )
            self.assertEqual(allowed_loop.returncode, 0, allowed_loop.stderr)

    def test_setup_worktree_no_lake_and_hooks_path(self):
        setup_sh = ROOT / "scripts/setup-worktree.sh"
        with tempfile.TemporaryDirectory(prefix="physproof-setup-wt-") as td:
            base = Path(td)
            main_repo = base / "main"
            init_git_repo(main_repo)
            git(main_repo, "config", "core.hooksPath", "/wrong/hooks")
            (main_repo / ".githooks").mkdir()
            (main_repo / "scripts").mkdir()
            shutil.copy2(setup_sh, main_repo / "scripts/setup-worktree.sh")
            (main_repo / ".lake/build").mkdir(parents=True)
            (main_repo / ".lake/build/heavy.olean").write_text("artifact\n")
            git(main_repo, "add", "scripts/setup-worktree.sh")
            git(main_repo, "commit", "-qm", "init")

            wt = base / "wt-nolake"
            git(main_repo, "worktree", "add", "-q", "-b", "gemini/nolake-2026-11-11", str(wt), "main")
            res = subprocess.run(
                ["bash", "scripts/setup-worktree.sh", "--no-lake"],
                cwd=wt,
                capture_output=True,
                text=True,
                check=True,
            )
            self.assertIn("--no-lake", res.stdout)
            self.assertFalse((wt / ".lake").exists())
            self.assertEqual(git(wt, "config", "--get", "core.hooksPath"), ".githooks")

    def test_prune_worktree_lakes_dry_run_and_apply_safety(self):
        coord = load_module("coord_prune_t", "scripts/coordination.py")
        prune_py = ROOT / "scripts/prune-worktree-lakes.py"
        with tempfile.TemporaryDirectory(prefix="physproof-prune-lakes-") as td:
            base = Path(td)
            origin = base / "origin.git"
            subprocess.run(["git", "init", "-q", "--bare", str(origin)], check=True)
            repo = base / "main"
            init_git_repo(repo)
            (repo / ".gitignore").write_text(".lake/\n", encoding="utf-8")
            (repo / "seed.txt").write_text("seed\n")
            git(repo, "add", ".gitignore", "seed.txt")
            git(repo, "commit", "-qm", "seed")
            git(repo, "remote", "add", "origin", str(origin))
            git(repo, "push", "-q", "origin", "main")
            git(repo, "fetch", "-q", "origin")

            wt_closed = base / "wt-closed"
            wt_active = base / "wt-active"
            wt_dirty = base / "wt-dirty"
            wt_unmerged = base / "wt-unmerged"
            for wt, br in (
                (wt_closed, "gemini/closed-2026-11-11"),
                (wt_active, "gemini/active-2026-11-11"),
                (wt_dirty, "gemini/dirty-2026-11-11"),
                (wt_unmerged, "gemini/unmerged-2026-11-11"),
            ):
                git(repo, "worktree", "add", "-q", "-b", br, str(wt), "origin/main")
                (wt / ".lake/build").mkdir(parents=True)
                (wt / ".lake/build/blob.olean").write_bytes(b"x" * 4096)

            # Dirty wt_dirty and add unmerged commit to wt_unmerged.
            (wt_dirty / "untracked.txt").write_text("dirty\n")
            (wt_unmerged / "ahead.txt").write_text("ahead\n")
            git(wt_unmerged, "add", "ahead.txt")
            git(wt_unmerged, "commit", "-qm", "ahead of main")

            env = {k: v for k, v in os.environ.items() if not k.startswith("GIT_")}
            env.update(
                GIT_CONFIG_NOSYSTEM="1",
                GIT_CONFIG_GLOBAL=os.devnull,
                PHYSPROOF_AGENT="Gemini 4 Argon (Antigravity worker)",
            )
            with patch.dict(os.environ, env, clear=True):
                c_closed = coord.Registry(wt_closed).claim(
                    "gemini-closed-2026-11-11", "Gemini 4 Argon (Antigravity worker)", ["a.lean"]
                )
                coord.Registry(wt_closed).operation("release", "gemini-closed-2026-11-11", c_closed["token"])
                coord.Registry(wt_active).claim(
                    "gemini-active-2026-11-11", "Gemini 4 Argon (Antigravity worker)", ["b.lean"]
                )
                c_dirty = coord.Registry(wt_dirty).claim(
                    "gemini-dirty-2026-11-11", "Gemini 4 Argon (Antigravity worker)", ["c.lean"]
                )
                coord.Registry(wt_dirty).operation("release", "gemini-dirty-2026-11-11", c_dirty["token"])
                c_unmerged = coord.Registry(wt_unmerged).claim(
                    "gemini-unmerged-2026-11-11", "Gemini 4 Argon (Antigravity worker)", ["d.lean"]
                )
                coord.Registry(wt_unmerged).operation("release", "gemini-unmerged-2026-11-11", c_unmerged["token"])

            # Dry-run default: reports wt_closed only, deletes nothing.
            dry = json.loads(
                subprocess.run(
                    [sys.executable, str(prune_py), "--root", str(repo), "--json"],
                    env=env,
                    capture_output=True,
                    text=True,
                    check=True,
                ).stdout
            )
            self.assertEqual(dry["mode"], "dry-run")
            self.assertEqual(dry["eligible_lake_directories"], 1)
            self.assertEqual(dry["reclaimed_lake_directories"], 0)
            self.assertTrue((wt_closed / ".lake").is_dir())

            # --apply: deletes ONLY wt_closed/.lake, preserving active/dirty/unmerged!
            applied = json.loads(
                subprocess.run(
                    [sys.executable, str(prune_py), "--root", str(repo), "--apply", "--json"],
                    env=env,
                    capture_output=True,
                    text=True,
                    check=True,
                ).stdout
            )
            self.assertEqual(applied["reclaimed_lake_directories"], 1)
            self.assertGreaterEqual(applied["savings_bytes"], 4096)
            self.assertFalse((wt_closed / ".lake").exists())
            self.assertTrue((wt_active / ".lake").is_dir())
            self.assertTrue((wt_dirty / ".lake").is_dir())
            self.assertTrue((wt_unmerged / ".lake").is_dir())


class HonestyScannerClassifierAndDetectorsTests(unittest.TestCase):
    def test_sorry_scan_indented_attributed_decls_and_block_comment_provenance(self):
        with tempfile.TemporaryDirectory(prefix="physproof-sorry-scan-") as td:
            proj = Path(td)
            init_git_repo(proj)
            (proj / "scripts").mkdir()
            for name in ("sorry-scan.sh", "_sorry_stats.py", "_atomic_json.py", "_lean_comments.py"):
                if (SCRIPTS / name).is_file():
                    shutil.copy2(SCRIPTS / name, proj / "scripts" / name)
            (proj / "PhysProof").mkdir()
            (proj / "PhysProof/Indented.lean").write_text(
                "namespace Foo\n"
                "  @[simp] theorem indented_attr_done (n : Nat) : n = n := rfl\n"
                "  @[ext] private lemma indented_attr_open (n : Nat) : n + 0 = n := by\n"
                "    sorry\n"
                "/- @[simp] theorem commented_ghost_decl : True := trivial -/\n"
                "end Foo\n",
                encoding="utf-8",
            )
            # Pre-seed .sorry-db with:
            # 1) `indented_attr_done` previously open -> now proved on an indented `@[simp]` line;
            # 2) `commented_ghost_decl` previously done -> now commented out inside `/- ... -/`.
            (proj / ".sorry-db").write_text(
                json.dumps(
                    {
                        "sorrys": [
                            {
                                "id": "PhysProof/Indented.lean:indented_attr_done",
                                "file": "PhysProof/Indented.lean",
                                "name": "theorem indented_attr_done",
                                "decl_name": "indented_attr_done",
                                "kind": "theorem",
                                "status": "open",
                                "line": 2,
                            },
                            {
                                "id": "PhysProof/Indented.lean:commented_ghost_decl",
                                "file": "PhysProof/Indented.lean",
                                "name": "theorem commented_ghost_decl",
                                "decl_name": "commented_ghost_decl",
                                "kind": "theorem",
                                "status": "done",
                                "provenance": "present",
                                "line": 5,
                            },
                        ],
                        "stats": {},
                    }
                ),
                encoding="utf-8",
            )
            res = subprocess.run(
                ["bash", "scripts/sorry-scan.sh"],
                cwd=proj,
                capture_output=True,
                text=True,
                check=True,
            )
            db = json.loads((proj / ".sorry-db").read_text(encoding="utf-8"))
            names = {row["name"]: row for row in db["sorrys"]}
            self.assertIn("theorem indented_attr_done", names, res.stdout + res.stderr)
            self.assertEqual(names["theorem indented_attr_done"]["status"], "done")
            self.assertEqual(names["theorem indented_attr_done"]["provenance"], "present")
            self.assertIn("lemma indented_attr_open", names)
            self.assertEqual(names["lemma indented_attr_open"]["status"], "open")
            self.assertEqual(names["theorem commented_ghost_decl"]["provenance"], "vanished")
            self.assertEqual(db["stats"]["done"], 1)

    def test_classify_proof_kind_no_write_and_file_scoped_homonyms(self):
        cpk = load_module("cpk_audit_t", "scripts/classify-proof-kind.py")
        with tempfile.TemporaryDirectory(prefix="physproof-cpk-") as td:
            proj = Path(td)
            (proj / "scripts").mkdir()
            for helper in ("_warrant_lib.py", "_atomic_json.py"):
                if (SCRIPTS / helper).is_file():
                    shutil.copy2(SCRIPTS / helper, proj / "scripts" / helper)
            (proj / "PhysProof").mkdir()
            (proj / "PhysProof/A.lean").write_text(
                "theorem hom_vac : True := trivial\n"
                "theorem hom_spec (h : 1 = 1) : 1 = 1 := h\n"
                "theorem hom_axd : 1 = 1 := rfl\n"
                "theorem hom_we : 1 = 1 := rfl\n"
                "theorem hom_inh : Nonempty Nat := ⟨0⟩\n"
                "theorem hom_con : 1 = 1 := rfl\n",
                encoding="utf-8",
            )
            (proj / "PhysProof/B.lean").write_text(
                "theorem hom_vac (n : Nat) : n + 0 = n := Nat.add_zero n\n"
                "theorem hom_spec (n : Nat) : n + 0 = n := Nat.add_zero n\n"
                "theorem hom_axd (n : Nat) : n + 0 = n := Nat.add_zero n\n"
                "theorem hom_we (n : Nat) : n + 0 = n := Nat.add_zero n\n"
                "theorem hom_inh (n : Nat) : n + 0 = n := Nat.add_zero n\n"
                "theorem hom_con (n : Nat) : n + 0 = n := Nat.add_zero n\n",
                encoding="utf-8",
            )
            (proj / "PhysProof.lean").write_text(
                "assert_axiom_cooccurrence_confined ax1 ax2 to PhysProof.A.hom_con\n",
                encoding="utf-8",
            )
            sorrys = []
            for idx, nm in enumerate(("hom_vac", "hom_spec", "hom_axd", "hom_we", "hom_inh", "hom_con"), start=1):
                sorrys.append({"file": "PhysProof/A.lean", "name": f"theorem {nm}", "decl_name": nm, "status": "done", "line": idx})
                sorrys.append({"file": "PhysProof/B.lean", "name": f"theorem {nm}", "decl_name": nm, "status": "done", "line": idx})
            sorry_db_path = proj / ".sorry-db"
            sorry_db_bytes = json.dumps({"sorrys": sorrys, "stats": {"done": 12}}, indent=2).encode("utf-8")
            sorry_db_path.write_bytes(sorry_db_bytes)

            (proj / ".exfalso-vacuous-report.json").write_text(
                json.dumps({"findings": [{"file": "PhysProof/A.lean", "name": "hom_vac", "severity": "high"}]}),
                encoding="utf-8",
            )
            (proj / ".conditional-form-report.json").write_text(
                json.dumps(
                    {
                        "conditional_form": [
                            {
                                "file": "PhysProof/A.lean",
                                "name": "hom_spec",
                                "counted_as_done": True,
                            }
                        ],
                        "tautological": [],
                    }
                ),
                encoding="utf-8",
            )
            (proj / ".axiom-discharge-report.json").write_text(
                json.dumps({"findings": [{"file": "PhysProof/A.lean", "theorem": "hom_axd"}]}),
                encoding="utf-8",
            )
            (proj / ".conclusion-defeq-report.json").write_text(json.dumps({"findings": []}), encoding="utf-8")
            (proj / ".refuted-axioms.json").write_text(
                json.dumps({"axioms": [{"name": "bad_ax", "status": "refuted"}]}),
                encoding="utf-8",
            )
            (proj / ".axiom-closure-census.json").write_text(
                json.dumps({"impure": {"PhysProof.A.hom_we": {"module": "PhysProof.A", "axioms": ["bad_ax"]}}}),
                encoding="utf-8",
            )
            (proj / ".inhabitation-only.json").write_text(
                json.dumps({"entries": [{"file": "PhysProof/A.lean", "name": "hom_inh"}]}),
                encoding="utf-8",
            )
            summary_path = proj / ".proof-kind-summary.json"

            with (
                patch.object(cpk, "PROJECT_DIR", str(proj)),
                patch.object(cpk, "SORRY_DB", str(sorry_db_path)),
                patch.object(cpk, "CONDITIONAL_REPORT", str(proj / ".conditional-form-report.json")),
                patch.object(cpk, "AXIOM_DISCHARGE_REPORT", str(proj / ".axiom-discharge-report.json")),
                patch.object(cpk, "CONCLUSION_DEFEQ_REPORT", str(proj / ".conclusion-defeq-report.json")),
                patch.object(cpk, "EXFALSO_REPORT", str(proj / ".exfalso-vacuous-report.json")),
                patch.object(cpk, "ROOT_LEAN", str(proj / "PhysProof.lean")),
                patch.object(cpk, "REFUTED_AXIOMS_PATH", str(proj / ".refuted-axioms.json")),
                patch.object(cpk, "AXIOM_CENSUS_PATH", str(proj / ".axiom-closure-census.json")),
                patch.object(cpk, "INHABITATION_ONLY_PATH", str(proj / ".inhabitation-only.json")),
                patch.object(cpk, "SUMMARY_PATH", str(summary_path)),
                patch.object(cpk, "subprocess") as mock_sp,
                patch.object(sys, "argv", ["classify-proof-kind.py", "--no-write", "--summary"]),
            ):
                from io import StringIO
                import contextlib

                buf = StringIO()
                err_buf = StringIO()
                with contextlib.redirect_stdout(buf), contextlib.redirect_stderr(err_buf):
                    rc = cpk.main()
                self.assertEqual(rc, 0, err_buf.getvalue())
                mock_sp.run.assert_not_called()

            # --no-write must mutate ZERO files!
            self.assertFalse(summary_path.exists())
            self.assertEqual(sorry_db_path.read_bytes(), sorry_db_bytes)

            summary_line = buf.getvalue().strip()
            # All 6 B.lean homonyms classify as genuine; A.lean's 6 classify into their exact non-genuine buckets!
            self.assertIn("genuine = 6;", summary_line)
            self.assertIn("specified = 1;", summary_line)
            self.assertIn("axiom_discharged = 1;", summary_line)
            self.assertIn("vacuous = 2;", summary_line)
            self.assertIn("warrant_empty = 1;", summary_line)
            self.assertIn("inhabitation_only = 1;", summary_line)

    def test_lean_comments_guillemets_and_raw_strings(self):
        lc = load_module("lean_comments_audit_t", "scripts/_lean_comments.py")
        src = (
            "def «/--» : Nat := 1 -- line comment\n"
            "def «a--b» : String := r#\"hello -- not comment /- not block -/\"#\n"
            "/- outer /- nested -/ comment\n"
            "   spanning line -/\n"
            "theorem after_comment : «/--» = 1 := rfl\n"
        )
        stripped = lc.strip_comments_and_strings(src)
        self.assertEqual(stripped.count("\n"), src.count("\n"))
        self.assertIn("«/--»", stripped)
        self.assertIn("«a--b»", stripped)
        self.assertNotIn("line comment", stripped)
        self.assertNotIn("not block", stripped)
        self.assertNotIn("spanning line", stripped)
        self.assertIn("theorem after_comment : «/--» = 1 := rfl", stripped)

    def test_four_detectors_multiline_and_syntax_cases(self):
        dcf = load_module("dcf_audit_t", "scripts/detect-conditional-form.py")
        dad = load_module("dad_audit_t", "scripts/detect-axiom-discharge.py")
        duh = load_module("duh_audit_t", "scripts/detect-unused-hypothesis.py")
        dv = load_module("dv_audit_t", "scripts/detect-vacuous.py")

        with tempfile.TemporaryDirectory(prefix="physproof-detectors-") as td:
            p = Path(td) / "Sample.lean"

            # 1. detect-conditional-form: default value `:=`, primed/subscripted binders, multiline tuple.
            p.write_text(
                "theorem multi_cf (n : Nat := 0) (h' : P n) (h₁ : Q n) :\n"
                "    ∃ k, P k ∧ Q k :=\n"
                "  ⟨n,\n"
                "   h',\n"
                "   h₁⟩\n",
                encoding="utf-8",
            )
            cf_thms = dcf.extract_theorems(str(p))
            cf_by_name = {t["name"]: dcf.classify_theorem(t) for t in cf_thms}
            self.assertEqual(cf_by_name.get("multi_cf", (None, None))[0], "CONDITIONAL-FORM", cf_by_name)

            # 2. detect-axiom-discharge: default binder `:=` + multiline `intro` + `exact <axiom>`.
            p.write_text(
                "axiom target_ax : ∀ n : Nat, n = n\n"
                "theorem multi_ax (k : Nat := 0) : ∀ m : Nat, m = m := by\n"
                "  intro m\n"
                "  exact target_ax m\n",
                encoding="utf-8",
            )
            clean_cache: dict = {}
            qual_map: dict = {}
            axioms = dad.collect_axioms([str(p)], clean_cache=clean_cache, qualified_map=qual_map)
            axiom_names = set(axioms.keys())
            ad_hits = {
                t["name"]: dad.classify_discharge(t["proof_text"], axiom_names, qualified_map=qual_map)
                for t in dad.extract_theorem_proofs(str(p), clean=clean_cache.get(str(p)))
            }
            self.assertEqual(ad_hits.get("multi_ax"), "target_ax", ad_hits)

            # 3. detect-unused-hypothesis: `private theorem` boundary must not leak into public theorem body.
            p.write_text(
                "axiom closed_goal : 2 = 2\n"
                "theorem pub_unused (h_unused : 1 = 1) : 2 = 2 := by\n"
                "  exact closed_goal\n"
                "private theorem priv_uses (h_unused : 1 = 1) : 1 = 1 := by\n"
                "  exact h_unused\n",
                encoding="utf-8",
            )
            uh_findings = duh.scan_all(scan_root=str(Path(td)))
            self.assertTrue(any(f["name"] == "pub_unused" for f in uh_findings), uh_findings)
            self.assertFalse(any(f["name"] == "priv_uses" for f in uh_findings), uh_findings)

            # 4. detect-vacuous: >30 line signature + `(0 : Int) = (0 : Int)` colon inside parens.
            many_binders = "\n".join(f"    (x{i} : Nat)" for i in range(60))
            p.write_text(
                f"theorem long_typed_refl\n{many_binders}\n    : (0 : Int) = (0 : Int) := rfl\n",
                encoding="utf-8",
            )
            vac_findings = dv.scan_file(str(p))
            self.assertTrue(any(f["decl_name"] == "long_typed_refl" for f in vac_findings), vac_findings)

    def test_lint_name_existence_check_records(self):
        with tempfile.TemporaryDirectory(prefix="physproof-lint-records-") as td:
            proj = Path(td)
            (proj / "PhysProof/Real").mkdir(parents=True)
            (proj / "PhysProof/Real/Mod.lean").write_text(
                "theorem genuine_thm (n : Nat) : n = n := rfl\n", encoding="utf-8"
            )
            rec_ok = proj / "ok.md"
            rec_ok.write_text(
                "Verified `PhysProof.Real.Mod` and theorem `genuine_thm` in kernel.\n",
                encoding="utf-8",
            )
            rec_bad = proj / "bad.md"
            rec_bad.write_text(
                "Proved in `PhysProof.Ghost.FakeMod` via theorem `hallucinated_s1059_thm`.\n",
                encoding="utf-8",
            )
            report_path = proj / ".name-existence-report.json"

            ok_run = subprocess.run(
                [
                    sys.executable,
                    str(ROOT / "scripts/lint-name-existence.py"),
                    "--root",
                    str(proj),
                    "--check-records",
                    str(rec_ok),
                ],
                capture_output=True,
                text=True,
            )
            self.assertEqual(ok_run.returncode, 0, ok_run.stdout + ok_run.stderr)
            self.assertFalse(report_path.exists())

            bad_run = subprocess.run(
                [
                    sys.executable,
                    str(ROOT / "scripts/lint-name-existence.py"),
                    "--root",
                    str(proj),
                    "--json",
                    "--check-records",
                    str(rec_bad),
                ],
                capture_output=True,
                text=True,
            )
            self.assertEqual(bad_run.returncode, 1)
            payload = json.loads(bad_run.stdout)
            missing_names = {m["name"] for m in payload["findings"]}
            self.assertIn("PhysProof.Ghost.FakeMod", missing_names)
            self.assertIn("hallucinated_s1059_thm", missing_names)
            self.assertFalse(report_path.exists())


class LifecycleReceiptAndRepoStateTests(unittest.TestCase):
    def test_start_and_end_session_parallel_failures_not_dead_code(self):
        start_src = (ROOT / "scripts/start-session.sh").read_text(encoding="utf-8")
        self.assertIn("exit $rc", start_src)
        # Execute the exact subshell + wait idiom used across start-session.sh / end-session.sh.
        res = subprocess.run(
            [
                "bash",
                "-c",
                "set -uo pipefail\n"
                "PARALLEL_FAILURES=0\n"
                "( false || { rc=$?; echo '(simulated check failed)' >/dev/null; exit $rc; } ) &\n"
                "PID_SIM=$!\n"
                "wait $PID_SIM || PARALLEL_FAILURES=$((PARALLEL_FAILURES + 1))\n"
                'echo "FAILURES=$PARALLEL_FAILURES"\n',
            ],
            capture_output=True,
            text=True,
            check=True,
        )
        self.assertEqual(res.stdout.strip(), "FAILURES=1")

    def test_end_session_sorry_db_flock_and_guards_precede_build_status(self):
        end_src = (ROOT / "scripts/end-session.sh").read_text(encoding="utf-8")
        # Verify PID_GUARDS is waited BEFORE DERIVED_BUILD_STATUS=$(derive_build_status).
        wait_guards_pos = end_src.index("wait $PID_GUARDS")
        derive_pos = end_src.index("DERIVED_BUILD_STATUS=$(derive_build_status)")
        pid_claude_pos = end_src.index("PID_CLAUDE=$!")
        self.assertLess(wait_guards_pos, derive_pos)
        self.assertLess(derive_pos, pid_claude_pos)

        # Verify pre-commit refresh-dashboard-metrics.sh runs BEFORE git_add_tracked + git commit in Phase D.
        phase_d = end_src[end_src.index("echo \"-> Phase D: Committing + pushing...\"") :]
        self.assertLess(
            phase_d.index("refresh-dashboard-metrics.sh"),
            phase_d.index("COMMIT_OUTPUT=$(git commit"),
        )

        # Exercise the exact flock + atomic os.replace .sorry-db vacuous_count snippet.
        vac_tail = end_src.split("# Store vacuous count in .sorry-db", 1)[1].split("# ════", 1)[0]
        vac_snippet = "python3 -c" + vac_tail.split("python3 -c", 1)[1]
        with tempfile.TemporaryDirectory(prefix="physproof-vac-flock-") as td:
            proj = Path(td)
            (proj / ".sorry-db").write_text(json.dumps({"sorrys": [], "stats": {"done": 1}}), encoding="utf-8")
            with (proj / ".sorry-db.lock").open("w") as lk:
                fcntl.flock(lk, fcntl.LOCK_EX | fcntl.LOCK_NB)
                # While lock is held, a non-blocking contender cannot grab LOCK_EX; once released, snippet updates atomically.
                fcntl.flock(lk, fcntl.LOCK_UN)
            subprocess.run(
                ["bash", "-c", "AFTER_VACUOUS=7\n" + vac_snippet],
                cwd=proj,
                check=True,
            )
            updated = json.loads((proj / ".sorry-db").read_text(encoding="utf-8"))
            self.assertEqual(updated["meta"]["vacuous_count"], 7)

    def test_session_loop_latest_journal_no_sigpipe_with_1200_files(self):
        loop_src = (ROOT / "scripts/session-loop.sh").read_text(encoding="utf-8")
        self.assertNotIn("ls -t JOURNAL/session-*.md 2>/dev/null | head -1", loop_src)
        start = loop_src.index("SVG_GATE_LATEST_J=$(")
        end = loop_src.index("\n        if [ -n \"$SVG_GATE_LATEST_J\" ]; then", start)
        snippet = loop_src[start:end]

        with tempfile.TemporaryDirectory(prefix="physproof-svg-pipefail-") as td:
            proj = Path(td)
            jdir = proj / "JOURNAL"
            jdir.mkdir()
            base_t = 1_700_000_000
            for i in range(1, 1201):
                jf = jdir / f"session-{i:04d}.md"
                jf.write_text(f"# Session {i}\n", encoding="utf-8")
                os.utime(jf, (base_t + i, base_t + i))

            res = subprocess.run(
                ["bash", "-c", f"set -euo pipefail\n{snippet}\necho \"$SVG_GATE_LATEST_J\""],
                cwd=proj,
                capture_output=True,
                text=True,
                check=True,
            )
            self.assertEqual(res.stdout.strip(), "JOURNAL/session-1200.md")


class RefreshReceiptAndRepoStateTests(unittest.TestCase):
    STEPS = [
        "sorry-scan.sh",
        "axiom-closure-census.py",
        "detect-conditional-form.py",
        "detect-axiom-discharge.py",
        "detect-exfalso-vacuous.py",
        "detect-conclusion-defeq-axiom.py",
        "classify-proof-kind.py",
        "effort-check.py",
        "export-module-import-graph.py",
        "extract-experiment-benchmark.py",
        "axiom-stratification.py",
        "pillar-progress.py",
        "compute-trust-weighted.py",
        "scan-references.py",
        "signature-registry.py",
        "rigor-summary.py",
        "test-honesty-detectors.py",
        "extract-literature.py",
        "compute-universe-metrics.py",
        "build-decl-index.py",
        "axiom-dependency-matrix.py",
        "build-progress-observatory.py",
        "build-session-continuity.py",
        "extract-heartbeats.py",
        "emission-analytics.py",
        "update-doc-state.py",
    ]

    def test_if_needed_runs_once_across_closeout_commit_and_deploy_without_mtime_ns(self):
        with tempfile.TemporaryDirectory(prefix="physproof-refresh-receipt-") as td:
            proj = Path(td) / "repo"
            init_git_repo(proj)
            for d in ("scripts", "PhysProof", "data", "JOURNAL", "tests/honesty-fraud-corpus"):
                (proj / d).mkdir(parents=True, exist_ok=True)
            shutil.copy2(ROOT / "scripts/refresh-dashboard-metrics.sh", proj / "scripts/refresh-dashboard-metrics.sh")

            call_log = Path(td) / "generator-calls.log"
            call_log.write_text("", encoding="utf-8")

            # Create lightweight deterministic stubs for the 26 generator scripts.
            for step in self.STEPS:
                target = proj / "scripts" / step
                if step.endswith(".sh"):
                    target.write_text(
                        "#!/bin/bash\n"
                        f'echo "{step}" >> "{call_log}"\n'
                        'echo \'{"sorrys":[{"name":"a","status":"done"}],"stats":{"done":1}}\' > .sorry-db\n',
                        encoding="utf-8",
                    )
                elif step == "test-honesty-detectors.py":
                    target.write_text(
                        "#!/usr/bin/env python3\n"
                        "import json, time\n"
                        f'open({str(call_log)!r}, "a").write("{step}\\n")\n'
                        'json.dump({"generated": str(time.time_ns()), "all_pass": True}, open(".honesty-self-test.json", "w"))\n',
                        encoding="utf-8",
                    )
                elif step == "compute-universe-metrics.py":
                    target.write_text(
                        "#!/usr/bin/env python3\n"
                        "import json, subprocess\n"
                        f'open({str(call_log)!r}, "a").write("{step}\\n")\n'
                        'head = subprocess.check_output(["git", "rev-parse", "HEAD"], text=True).strip()\n'
                        'print(json.dumps({"kolmogorov": {"total_raw": 10}, "provenance": {"source_revision": head}}))\n',
                        encoding="utf-8",
                    )
                else:
                    store_map = {
                        "classify-proof-kind.py": ".proof-kind-summary.json",
                        "effort-check.py": ".effort-summary.json",
                        "compute-trust-weighted.py": ".trust-weighted.json",
                        "rigor-summary.py": ".rigor-suite.json",
                        "build-progress-observatory.py": ".progress-observatory.json",
                        "build-session-continuity.py": ".session-continuity.json",
                        "extract-heartbeats.py": "heartbeats.json",
                    }
                    out_store = store_map.get(step)
                    write_line = (
                        f'json.dump({{"schema_version": 1, "ok": True}}, open({out_store!r}, "w"))\n'
                        if out_store
                        else ""
                    )
                    target.write_text(
                        "#!/usr/bin/env python3\n"
                        "import json\n"
                        f'open({str(call_log)!r}, "a").write("{step}\\n")\n'
                        f"{write_line}",
                        encoding="utf-8",
                    )
                target.chmod(0o755)

            (proj / "PhysProof/A.lean").write_text("theorem a : True := trivial\n", encoding="utf-8")
            (proj / "PhysProof.lean").write_text("import PhysProof.A\n", encoding="utf-8")
            (proj / "heartbeats.md").write_text("# Heartbeats\n", encoding="utf-8")
            (proj / "ROADMAP.md").write_text("# Roadmap\n", encoding="utf-8")
            (proj / ".session-number").write_text("1000\n", encoding="utf-8")
            git(proj, "add", ".")
            git(proj, "commit", "-qm", "baseline")

            def count_calls() -> int:
                return len([ln for ln in call_log.read_text(encoding="utf-8").splitlines() if ln.strip()])

            out1 = Path(td) / "u1.json"
            # Simulate session edit before Phase D commit in end-session.sh:
            (proj / "PhysProof/A.lean").write_text("theorem a : 1 = 1 := rfl\n", encoding="utf-8")

            # 1) Pre-commit refresh (--if-needed): MISS -> runs all 26 generators once.
            subprocess.run(
                ["bash", "scripts/refresh-dashboard-metrics.sh", str(out1), "--if-needed"],
                cwd=proj,
                check=True,
            )
            self.assertEqual(count_calls(), 26)

            receipt_file = proj / ".git/physproof-metrics-refresh.receipt"
            self.assertTrue(receipt_file.is_file())
            receipt_text = receipt_file.read_text(encoding="utf-8")
            self.assertNotIn("mtime", receipt_text.lower())

            # 2) Phase D commits the exact refreshed working tree.
            git(proj, "add", ".")
            git(proj, "commit", "-qm", "session 1000 closeout")
            new_head = git(proj, "rev-parse", "HEAD")

            # 3-6) Phase E push-dashboard.sh + deploy preflight + deploy sync + mtime touch:
            # ALL hit the content-addressed receipt (0 generator re-runs -> 1x instead of 5x!).
            os.utime(proj / "PhysProof/A.lean", None)
            for idx in range(2, 6):
                out_i = Path(td) / f"u{idx}.json"
                subprocess.run(
                    ["bash", "scripts/refresh-dashboard-metrics.sh", str(out_i), "--if-needed"],
                    cwd=proj,
                    check=True,
                )
                self.assertEqual(count_calls(), 26, f"call {idx} unexpectedly re-ran generators")
                u_data = json.loads(out_i.read_text(encoding="utf-8"))
                self.assertEqual(u_data["provenance"]["source_revision"], new_head)

            # 7) Content modification invalidates the receipt immediately.
            (proj / "PhysProof/A.lean").write_text("theorem a : 2 = 2 := rfl\n", encoding="utf-8")
            subprocess.run(
                ["bash", "scripts/refresh-dashboard-metrics.sh", str(out1), "--if-needed"],
                cwd=proj,
                check=True,
            )
            self.assertEqual(count_calls(), 52)

            # 8) --force-refresh and FORCE_METRICS_REFRESH=1 bypass a warm receipt.
            subprocess.run(
                ["bash", "scripts/refresh-dashboard-metrics.sh", str(out1), "--if-needed", "--force-refresh"],
                cwd=proj,
                check=True,
            )
            self.assertEqual(count_calls(), 78)
            subprocess.run(
                ["bash", "scripts/refresh-dashboard-metrics.sh", str(out1), "--if-needed"],
                cwd=proj,
                env={**os.environ, "FORCE_METRICS_REFRESH": "1"},
                check=True,
            )
            self.assertEqual(count_calls(), 104)

    def test_deploy_dashboard_uses_mktemp_for_atlas_build_log(self):
        deploy_src = (ROOT / "scripts/deploy-dashboard.sh").read_text(encoding="utf-8")
        self.assertNotIn(">/tmp/atlas-build.log", deploy_src)
        self.assertNotIn("tail -8 /tmp/atlas-build.log", deploy_src)
        self.assertIn("mktemp /tmp/atlas-build-XXXXXX", deploy_src)

    def test_repo_state_flags_root_build_logs_and_gitignore_covers_them(self):
        rs = load_module("repo_state_audit_t", "scripts/repo_state.py")
        for local_log in (
            ".build-full.log",
            ".s840-build.log",
            ".s9-build2.log",
            ".last-build-output",
            ".deploy-run.log",
        ):
            self.assertEqual(rs.classify(local_log), "local", local_log)
        self.assertEqual(rs.classify(".session-loop-stops.log"), "research-state")
        self.assertEqual(rs.classify(".sorry-db"), "research-state")

        with tempfile.TemporaryDirectory(prefix="physproof-repo-state-") as td:
            repo = Path(td)
            init_git_repo(repo)
            (repo / "scripts").mkdir()
            shutil.copy2(ROOT / "scripts/repo_state.py", repo / "scripts/repo_state.py")
            shutil.copy2(ROOT / ".gitignore", repo / ".gitignore")
            (repo / ".session-loop-stops.log").write_text("stop record\n", encoding="utf-8")
            git(repo, "add", ".gitignore", ".session-loop-stops.log")
            git(repo, "commit", "-qm", "clean state")

            # Verify .gitignore ignores all three build-log patterns.
            for ignored in (".build-123.log", ".s42-build.log", ".last-build-output"):
                chk = subprocess.run(
                    ["git", "-C", str(repo), "check-ignore", "-q", ignored],
                    capture_output=True,
                )
                self.assertEqual(chk.returncode, 0, f"{ignored} should be gitignored")

            clean_chk = subprocess.run(
                [sys.executable, str(repo / "scripts/repo_state.py"), "--check"],
                cwd=repo,
                capture_output=True,
                text=True,
            )
            self.assertEqual(clean_chk.returncode, 0, clean_chk.stdout)

            # Force-adding an accidental build log must make repo_state.py --check fail closed.
            (repo / ".s999-build.log").write_text("accidental log\n", encoding="utf-8")
            git(repo, "add", "-f", ".s999-build.log")
            bad_chk = subprocess.run(
                [sys.executable, str(repo / "scripts/repo_state.py"), "--check"],
                cwd=repo,
                capture_output=True,
                text=True,
            )
            self.assertEqual(bad_chk.returncode, 1)
            self.assertIn(".s999-build.log", bad_chk.stdout)


if __name__ == "__main__":
    unittest.main()
