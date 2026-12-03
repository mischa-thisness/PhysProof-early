#!/usr/bin/env python3
"""Scripts read single .env keys without executing or exporting .env (SEC-4).

- scripts/_dotenv.sh parses KEY=value lines: a value is never run as shell
  code, the last assignment wins (as with `source`), matching outer quotes are
  stripped, and a loaded key is not exported to children.
- No tracked shell script sources .env or `eval`s lines taken from it.
- .claude/hooks/secret-file-guard.sh blocks shell commands that name a local
  credential file and lets .env.example and look-alikes through; both agent
  configs run it, and Claude Code denies the Read tool on those files.

Offline: runs bash on temporary files only.
Run: python3 tests/test-dotenv-loader.py
"""
import json
import re
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LIB = ROOT / "scripts/_dotenv.sh"
GUARD = ROOT / ".claude/hooks/secret-file-guard.sh"
BASH = shutil.which("bash") or "/bin/bash"


def bash(script, cwd):
    return subprocess.run([BASH, "-c", script], cwd=cwd, capture_output=True,
                          text=True, timeout=30)


class DotenvLoader(unittest.TestCase):
    def test_values_are_parsed_not_executed_or_exported(self):
        with tempfile.TemporaryDirectory() as tmp:
            Path(tmp, "t.env").write_bytes(
                b"A=first\n"
                b"# B=commented\n"
                b"export B=\"two words\"\n"
                b"C=$(touch pwned)\n"
                b"D='x y'\r\n"
                b"A=last\n"
                b"UNRELATED_TOKEN=leak\n")
            out = bash(
                '. "$1"; dotenv_load t.env A B C D E; '
                'printf "[%s][%s][%s][%s][%s]\\n" "$A" "$B" "$C" "$D" "${E-unset}"; '
                'bash -c \'printf "child[%s][%s]\\n" "${A-unset}" "${UNRELATED_TOKEN-unset}"\'; '
                'dotenv_get t.env MISSING; echo "missing=$?"'.replace('"$1"', '"%s"' % LIB.as_posix()),
                tmp)
            self.assertEqual(out.returncode, 0, out.stderr)
            lines = out.stdout.splitlines()
            self.assertEqual(lines[0], "[last][two words][$(touch pwned)][x y][unset]")
            self.assertEqual(lines[1], "child[unset][unset]")
            self.assertEqual(lines[2], "missing=1")
            self.assertFalse(Path(tmp, "pwned").exists(), ".env value was executed")

    def test_missing_file_is_not_an_error(self):
        with tempfile.TemporaryDirectory() as tmp:
            out = bash('. "%s"; dotenv_load nope.env A; echo "rc=$? A=${A-unset}"' % LIB.as_posix(), tmp)
            self.assertEqual(out.stdout.strip(), "rc=0 A=unset", out.stderr)


class NoScriptSourcesDotenv(unittest.TestCase):
    SOURCE_ENV = re.compile(r'''(?:^|[;&|]\s*|\bthen\s+)(?:source|\.)\s+["']?[^\s;]*\.env["']?\s*(?:$|[;&|])''')
    EVAL_ENV = re.compile(r'''\beval\b.*\.env\b''')

    def test_no_tracked_shell_script_sources_dotenv(self):
        files = subprocess.run(["git", "ls-files", "--", "scripts", ".githooks", ".claude/hooks"],
                               cwd=ROOT, capture_output=True, text=True, check=True).stdout.split()
        offenders = []
        for rel in files:
            path = ROOT / rel
            if not path.is_file() or not (rel.endswith(".sh") or rel.startswith(".githooks/")):
                continue
            for n, line in enumerate(path.read_text(errors="replace").splitlines(), 1):
                code = line.strip()
                if code.startswith("#"):
                    continue
                if self.SOURCE_ENV.search(code) or self.EVAL_ENV.search(code):
                    offenders.append("%s:%d: %s" % (rel, n, code))
        self.assertEqual(offenders, [], "read single keys with scripts/_dotenv.sh instead")


class SecretFileGuard(unittest.TestCase):
    def decide(self, command):
        payload = json.dumps({"tool_input": {"command": command}})
        out = subprocess.run([BASH, str(GUARD)], input=payload, capture_output=True,
                             text=True, timeout=30)
        self.assertEqual(out.returncode, 0, out.stderr)
        return out.stdout.strip()

    @unittest.skipUnless(shutil.which("jq"), "jq not installed")
    def test_blocks_credential_files_and_allows_lookalikes(self):
        blocked = ["cat .env", "grep TOKEN ./.env", "head -5 $PROJECT_DIR/.env",
                   "less ~/.config/physproof/deploy.env", "cat .env.local",
                   "python3 -c 'print(open(\".env\").read())'",
                   "jq . ~/.claude/.credentials.json"]
        allowed = ["cat .env.example", "ls .venv", "bash scripts/push-dashboard.sh",
                   "grep -n dotenv_load scripts/_dotenv.sh", "grep -rn os.environ scripts",
                   "cat .envcheck-result", "git status"]
        for command in blocked:
            self.assertIn('"block"', self.decide(command), command)
        for command in allowed:
            self.assertEqual(self.decide(command), "", command)

    def test_both_agent_configs_run_the_guard(self):
        settings = json.loads((ROOT / ".claude/settings.json").read_text())
        codex = json.loads((ROOT / ".codex/hooks.json").read_text())
        for name, config in (("claude", settings), ("codex", codex)):
            commands = [h["command"] for entry in config["hooks"]["PreToolUse"]
                        if entry.get("matcher") == "Bash" for h in entry["hooks"]]
            self.assertTrue(any("secret-file-guard.sh" in c for c in commands), name)
        deny = settings["permissions"]["deny"]
        for rule in ("Read(./.env)", "Read(**/.env)", "Read(~/.claude/.credentials.json)"):
            self.assertIn(rule, deny)


if __name__ == "__main__":
    unittest.main(verbosity=1)
