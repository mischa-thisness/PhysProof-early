#!/usr/bin/env python3
"""scripts/lean-check-file.sh must hand lean every lakefile.toml [leanOptions] entry.

`lake env lean FILE` applies none of them. In s904 the missing
maxHeartbeats = 500000 produced deterministic timeouts in long-green code; in
session 1061 the missing weak.linter.mathlibStandardSet = true let a
103-character line pass a single-file check with exit 0. These tests

- pin the flag set the script derives from the real lakefile;
- show the pin is load-bearing: a lakefile copy without the weak entry yields
  a set the pin rejects;
- compare the set with the option record Lake itself wrote into a build trace,
  when one is on disk (skipped otherwise);
- check the exact command line, working directory and exit status through a
  stub `lake`;
- check every refusal (exit 2 with its message) the script states, except the
  final `cd` into the root, which fails only if the root vanishes or loses
  permission after the earlier checks. Unhandled crashes (an unreadable
  lakefile, a malformed lake-manifest.json) also exit 2, through `|| exit 2`,
  but print a traceback and are not tested;
- opt in, with PHYSPROOF_LIVE_LEAN=1 in a checkout with a built .lake, run
  Lean on a fixture whose long line only the mathlib linter set reports, once
  with the real lakefile and once with the mutant. The default run never
  invokes lake or lean.
"""
from pathlib import Path
import json
import os
import shutil
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
SCRIPT = ROOT / "scripts/lean-check-file.sh"
LAKEFILE = ROOT / "lakefile.toml"
WEAK = "-Dweak.linter.mathlibStandardSet=true"
# The [leanOptions] table of lakefile.toml as of session 1062. Update this pin
# together with the lakefile; test_flags_match_lake_build_trace checks the same
# set against Lake's own record whenever a build trace is available.
EXPECTED = {
    "-Dpp.unicode.fun=true",
    "-DautoImplicit=false",
    "-DrelaxedAutoImplicit=false",
    WEAK,
    "-DmaxSynthPendingDepth=3",
    "-DmaxHeartbeats=500000",
}
LONG_LINE_MSG = "exceeds the 100 character limit"


def run(*args, env=None, cwd=None):
    full_env = dict(os.environ)
    full_env.pop("LEAN_CHECK_FILE_LAKE", None)
    full_env.update(env or {})
    return subprocess.run(["bash", str(SCRIPT), *map(str, args)], capture_output=True,
                          text=True, env=full_env, cwd=cwd, timeout=900)


def print_flags(lakefile=LAKEFILE):
    result = run("--print-flags", "--lakefile", lakefile)
    assert result.returncode == 0, result.stderr
    return result.stdout.splitlines()


def lakefile_without_weak(directory):
    """A copy of the real lakefile with the weak.linter line removed."""
    lines = LAKEFILE.read_text().splitlines(keepends=True)
    kept = [line for line in lines if not line.lstrip().startswith("weak.linter.mathlibStandardSet")]
    assert len(kept) == len(lines) - 1, "the real lakefile no longer has exactly one weak line"
    path = Path(directory) / "lakefile.toml"
    path.write_text("".join(kept))
    return path


def options_in_trace(node):
    """The ["options", [[flag, hash], ...]] entry of a Lake .trace file, if any."""
    if isinstance(node, dict):
        for value in node.values():
            found = options_in_trace(value)
            if found is not None:
                return found
    elif isinstance(node, list):
        if (len(node) == 2 and node[0] == "options" and isinstance(node[1], list)
                and all(isinstance(e, list) and e and isinstance(e[0], str) for e in node[1])):
            return [entry[0] for entry in node[1]]
        for value in node:
            found = options_in_trace(value)
            if found is not None:
                return found
    return None


def find_trace():
    explicit = os.environ.get("PHYSPROOF_LAKE_TRACE")
    if explicit:
        return Path(explicit)
    build = ROOT / ".lake/build/lib/lean"
    for candidate in [build / "PhysProof/Linter.trace", *sorted(build.glob("PhysProof/*.trace"))[:1]]:
        if candidate.is_file():
            return candidate
    return None


class FlagDerivationTests(unittest.TestCase):
    def test_flags_from_real_lakefile_are_exactly_the_pinned_set(self):
        flags = print_flags()
        self.assertEqual(len(flags), len(set(flags)), flags)
        self.assertEqual(set(flags), EXPECTED)

    def test_default_lakefile_is_the_repository_one(self):
        result = run("--print-flags")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(set(result.stdout.splitlines()), EXPECTED)

    def test_mutant_without_weak_entry_fails_the_pin(self):
        with tempfile.TemporaryDirectory(prefix="lean-check-file-") as tmp:
            flags = print_flags(lakefile_without_weak(tmp))
        self.assertNotIn(WEAK, flags)
        self.assertEqual(set(flags), EXPECTED - {WEAK})
        self.assertNotEqual(set(flags), EXPECTED, "the pin cannot tell the mutant apart")

    @unittest.skipUnless(find_trace(), "no Lake build trace on disk (set PHYSPROOF_LAKE_TRACE)")
    def test_flags_match_lake_build_trace(self):
        trace = find_trace()
        recorded = options_in_trace(json.loads(trace.read_text()))
        self.assertIsNotNone(recorded, f"{trace} has no options record")
        # Lake's trace label quotes string values (-Dname="v"); lean -D takes the raw string.
        normalized = set()
        for flag in recorded:
            name, _, value = flag.partition("=")
            if len(value) >= 2 and value.startswith('"') and value.endswith('"'):
                value = value[1:-1]
            normalized.add(f"{name}={value}")
        self.assertEqual(set(print_flags()), normalized,
                         f"{trace} disagrees; is that build older than lakefile.toml?")

    def variant(self, text):
        with tempfile.TemporaryDirectory(prefix="lean-check-file-") as tmp:
            path = Path(tmp) / "lakefile.toml"
            path.write_text(text)
            return run("--print-flags", "--lakefile", path)

    def test_models_array_form_args_build_type_and_nesting(self):
        result = self.variant(
            'weakLeanArgs = ["-Dweak.extra=1"]\n'
            'moreLeanArgs = ["--tstack=100"]\n'
            'buildType = "debug"\n'
            'leanOptions = [["maxHeartbeats", 7], {name = "debugAssertions", value = false},'
            ' ["s", "x y"]]\n')
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(result.stdout.splitlines(), [
            "-Dweak.extra=1", "--tstack=100",
            "-DdebugAssertions=false", "-DmaxHeartbeats=7", "-Ds=x y"])
        nested = self.variant('[leanOptions]\na.b.c = 1\n[leanOptions.x]\ny = "z"\n')
        self.assertEqual(nested.returncode, 0, nested.stderr)
        self.assertEqual(nested.stdout.splitlines(), ["-Da.b.c=1", "-Dx.y=z"])
        debug = self.variant('buildType = "debug"\n')
        self.assertEqual(debug.stdout.splitlines(), ["-DdebugAssertions=true"])
        # Settings that load nothing pass: empty loader arrays, the precompile settings
        # off, srcDir at its default, and compile-side keys that never reach elaboration.
        inert = self.variant('plugins = []\nprecompileImports = false\nbackend = "c"\n'
                             'precompileModules = false\nsrcDir = "."\n'
                             '[[lean_lib]]\nname = "X"\ndynlibs = []\nmoreLinkArgs = ["-s"]\n'
                             'precompileModules = false\nprecompileLibrary = false\nsrcDir = "."\n'
                             '[[lean_exe]]\nname = "e"\nroot = "Main"\nsrcDir = "."\n')
        self.assertEqual(inert.returncode, 0, inert.stderr)
        self.assertEqual(inert.stdout, "")

    def test_refuses_what_it_does_not_model(self):
        cases = {
            "float value": ("[leanOptions]\nfoo = 1.5\n", "nonnegative integer"),
            "negative value": ("[leanOptions]\nfoo = -1\n", "nonnegative integer"),
            "array value": ("[leanOptions]\nfoo = [1]\n", "nonnegative integer"),
            "quoted dotted key": ('[leanOptions]\n"pp.unicode.fun" = true\n', "quoted key"),
            "library options": ('[[lean_lib]]\nname = "X"\n[lean_lib.leanOptions]\nfoo = true\n',
                                "package-level settings only"),
            "library args": ('[[lean_lib]]\nname = "X"\nmoreLeanArgs = ["-q"]\n',
                             "package-level settings only"),
            "library weak args": ('[[lean_lib]]\nname = "X"\nweakLeanArgs = ["-q"]\n',
                                  "package-level settings only"),
            "library build type": ('[[lean_lib]]\nname = "X"\nbuildType = "debug"\n',
                                   "package-level settings only"),
            "executable options": ('[[lean_exe]]\nname = "e"\n[lean_exe.leanOptions]\nfoo = true\n',
                                   "package-level settings only"),
            "lean_lib not an array": ('[lean_lib]\nname = "X"\n', "must be an array of tables"),
            "package plugins": ('plugins = ["Foo"]\n', "--plugin or --load-dynlib"),
            "library dynlibs": ('[[lean_lib]]\nname = "X"\ndynlibs = ["Foo"]\n',
                                "--plugin or --load-dynlib"),
            "executable plugins": ('[[lean_exe]]\nname = "e"\nplugins = ["Foo"]\n',
                                   "--plugin or --load-dynlib"),
            "precompileImports": ("precompileImports = true\n", "native libraries"),
            "library precompileImports": ('[[lean_lib]]\nname = "X"\nprecompileImports = true\n',
                                          "native libraries"),
            "package precompileModules": ("precompileModules = true\n",
                                          "implies precompileImports"),
            "library precompileModules": ('[[lean_lib]]\nname = "X"\nprecompileModules = true\n',
                                          "implies precompileImports"),
            "library precompileLibrary": ('[[lean_lib]]\nname = "X"\nprecompileLibrary = true\n',
                                          "module of another library that imports it"),
            "package srcDir": ('srcDir = "src"\n', "path below srcDir"),
            "library srcDir": ('[[lean_lib]]\nname = "X"\nsrcDir = "src"\n', "path below srcDir"),
            "executable srcDir": ('[[lean_exe]]\nname = "e"\nsrcDir = "src"\n', "path below srcDir"),
            "bad build type": ('buildType = "fast"\n', "buildType"),
            "bad entry": ('leanOptions = [["a", 1, 2]]\n', "neither"),
            "not toml": ("[leanOptions\n", "invalid TOML"),
            "leanOptions scalar": ("leanOptions = 5\n", "must be a table or an array"),
            "weakLeanArgs not strings": ("weakLeanArgs = [1]\n",
                                         "weakLeanArgs must be an array of strings"),
            "moreLeanArgs not an array": ('moreLeanArgs = "-q"\n',
                                          "moreLeanArgs must be an array of strings"),
            "empty name, array form": ('leanOptions = [["", 1]]\n', "non-empty string"),
            "non-string name": ("leanOptions = [[1, 2]]\n", "non-empty string"),
            "empty key, table form": ('[leanOptions]\n"" = 1\n', "non-empty string"),
            "newline in an argument": ('moreLeanArgs = ["a\\nb"]\n', "contains a newline"),
            "newline in a value": ('[leanOptions]\ns = "a\\nb"\n', "contains a newline"),
        }
        for label, (text, needle) in cases.items():
            with self.subTest(label):
                result = self.variant(text)
                self.assertEqual(result.returncode, 2, result.stdout)
                self.assertIn(needle, result.stderr)
                self.assertEqual(result.stdout, "")


class UsageRefusalTests(unittest.TestCase):
    """Command-line and environment refusals that stop before lake could run."""

    def assertRefused(self, result, needle):
        self.assertEqual(result.returncode, 2, result.stdout + result.stderr)
        self.assertIn(needle, result.stderr)
        self.assertEqual(result.stdout, "")

    def test_unknown_option(self):
        self.assertRefused(run("--print-flags", "--bogus"), "unknown option '--bogus'")

    def test_option_missing_its_argument(self):
        self.assertRefused(run("--print-flags", "--lakefile"), "--lakefile needs a path")
        self.assertRefused(run("--print-flags", "--root"), "--root needs a directory")

    def test_missing_root_and_missing_lakefile(self):
        with tempfile.TemporaryDirectory(prefix="lean-check-file-") as tmp:
            self.assertRefused(run("--print-flags", "--root", Path(tmp) / "absent"),
                               "no such project root")
            self.assertRefused(run("--print-flags", "--root", tmp), "no lakefile at")
            self.assertRefused(run("--print-flags", "--lakefile", Path(tmp) / "absent.toml"),
                               "no lakefile at")

    @unittest.skipIf(os.geteuid() == 0, "root can enter a directory without search permission")
    def test_root_without_search_permission(self):
        # Before the repair round this read /lakefile.toml, because the failed cd left ROOT empty.
        with tempfile.TemporaryDirectory(prefix="lean-check-file-") as tmp:
            locked = Path(tmp) / "locked"
            locked.mkdir()
            shutil.copy(LAKEFILE, locked / "lakefile.toml")
            locked.chmod(0o600)
            try:
                self.assertRefused(run("--print-flags", "--root", locked),
                                   "cannot enter project root")
            finally:
                locked.chmod(0o700)

    def test_python_without_tomllib(self):
        # A python3 on PATH whose `import tomllib` raises ModuleNotFoundError, as on Python < 3.11.
        with tempfile.TemporaryDirectory(prefix="lean-check-file-") as tmp:
            shim = Path(tmp) / "python3"
            shim.write_text(
                f"#!{sys.executable}\n"
                "import sys\n"
                "sys.modules['tomllib'] = None\n"
                "assert sys.argv[1:3] == ['-I', '-'], sys.argv\n"
                "sys.argv = ['-'] + sys.argv[3:]\n"
                "exec(compile(sys.stdin.read(), '<stdin>', 'exec'), {'__name__': '__main__'})\n")
            shim.chmod(0o755)
            result = run("--print-flags", env={"PATH": f"{tmp}{os.pathsep}{os.environ['PATH']}"})
        self.assertRefused(result, "needs Python 3.11 or later (tomllib)")


class InvocationTests(unittest.TestCase):
    """The command line through a stub lake; no Lean runs here."""

    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory(prefix="lean-check-file-")
        self.addCleanup(self.tmp.cleanup)
        self.root = Path(self.tmp.name) / "project"
        self.root.mkdir()
        shutil.copy(LAKEFILE, self.root / "lakefile.toml")
        shutil.copy(ROOT / "lake-manifest.json", self.root / "lake-manifest.json")
        manifest = json.loads((ROOT / "lake-manifest.json").read_text())
        packages = self.root / (manifest.get("packagesDir") or ".lake/packages")
        self.package_dirs = [packages / p["name"] for p in manifest["packages"]]
        for directory in self.package_dirs:
            directory.mkdir(parents=True)
        self.record = Path(self.tmp.name) / "record.json"
        self.stub = Path(self.tmp.name) / "lake"
        self.stub.write_text(
            "#!/usr/bin/env python3\n"
            "import json, os, sys\n"
            f"json.dump({{'argv': sys.argv[1:], 'cwd': os.getcwd()}}, open({str(self.record)!r}, 'w'))\n"
            "sys.exit(int(os.environ.get('STUB_EXIT', '0')))\n")
        self.stub.chmod(0o755)
        self.file = self.root / "PhysProof" / "Example.lean"
        self.file.parent.mkdir()
        self.file.write_text("example : True := trivial\n")

    def check(self, *args, stub_exit="0"):
        return run(*args, env={"LEAN_CHECK_FILE_LAKE": str(self.stub), "STUB_EXIT": stub_exit},
                   cwd=self.tmp.name)

    def test_runs_lake_env_lean_from_root_with_flags_then_file(self):
        result = self.check("--root", self.root, "project/PhysProof/Example.lean", "--", "--json")
        self.assertEqual(result.returncode, 0, result.stderr)
        call = json.loads(self.record.read_text())
        flags = call["argv"][2:-2]
        self.assertEqual(call["argv"][:2], ["env", "lean"])
        self.assertEqual(set(flags), EXPECTED)
        self.assertEqual(len(flags), len(EXPECTED))
        self.assertEqual(call["argv"][-2], "--json")
        self.assertEqual(os.path.realpath(call["argv"][-1]), os.path.realpath(self.file))
        self.assertEqual(os.path.realpath(call["cwd"]), os.path.realpath(self.root))

    def test_exit_status_is_leans(self):
        result = self.check("--root", self.root, self.file, stub_exit="7")
        self.assertEqual(result.returncode, 7)

    def test_mutant_lakefile_reaches_lean_without_the_weak_flag(self):
        mutant = lakefile_without_weak(self.tmp.name)
        result = self.check("--root", self.root, "--lakefile", mutant, self.file)
        self.assertEqual(result.returncode, 0, result.stderr)
        argv = json.loads(self.record.read_text())["argv"]
        self.assertNotIn(WEAK, argv)
        self.assertEqual(set(argv[2:-1]), EXPECTED - {WEAK})

    def test_refuses_when_a_manifest_package_is_missing(self):
        self.package_dirs[1].rmdir()
        result = self.check("--root", self.root, self.file)
        self.assertEqual(result.returncode, 2)
        self.assertIn(self.package_dirs[1].name, result.stderr)
        self.assertFalse(self.record.exists(), "lake ran despite the missing package")

    def test_refuses_without_manifest(self):
        (self.root / "lake-manifest.json").unlink()
        result = self.check("--root", self.root, self.file)
        self.assertEqual(result.returncode, 2)
        self.assertIn("lake-manifest.json", result.stderr)
        # A traceback from open() would also name the file; this part is the message's own.
        self.assertIn("would resolve and clone every dependency", result.stderr)
        self.assertFalse(self.record.exists())

    def test_refuses_lakefile_lean_beside_default(self):
        (self.root / "lakefile.lean").write_text("import Lake\n")
        result = self.check("--root", self.root, self.file)
        self.assertEqual(result.returncode, 2)
        self.assertIn("lakefile.lean", result.stderr)
        self.assertFalse(self.record.exists())

    def test_refuses_missing_file_and_second_file(self):
        missing = self.check("--root", self.root, self.root / "Nope.lean")
        self.assertEqual(missing.returncode, 2)
        self.assertIn("no such file", missing.stderr)
        two = self.check("--root", self.root, self.file, self.file)
        self.assertEqual(two.returncode, 2)
        self.assertIn("one file at a time", two.stderr)
        none = self.check("--root", self.root)
        self.assertEqual(none.returncode, 2)
        self.assertIn("no FILE given", none.stderr)
        self.assertFalse(self.record.exists())


class DocumentationTests(unittest.TestCase):
    def test_header_states_the_one_file_limit(self):
        result = run("--help")
        self.assertEqual(result.returncode, 0)
        self.assertIn("valid only for a change confined to ONE file", result.stdout)
        self.assertIn("scripts/lake-build.sh", result.stdout)

    def test_session_protocol_points_at_the_script(self):
        text = (ROOT / "docs/SESSION-PROTOCOL.md").read_text()
        self.assertTrue("bash scripts/lean-check-file.sh PhysProof/" in text,
                        "docs/SESSION-PROTOCOL.md does not show the script")
        bare = [line for line in text.splitlines() if line.startswith("lake env lean PhysProof/")]
        self.assertEqual(bare, [])


@unittest.skipUnless(os.environ.get("PHYSPROOF_LIVE_LEAN") == "1",
                     "live Lean check is opt-in: PHYSPROOF_LIVE_LEAN=1")
@unittest.skipUnless((ROOT / ".lake/packages/mathlib").is_dir(), "no built .lake in this checkout")
class LiveLongLineTests(unittest.TestCase):
    """Runs `lake env lean` twice on a two-line fixture importing Mathlib.Init."""

    FIXTURE = (
        "import Mathlib.Init\n\n"
        "def leanCheckFileLongLineFixture : Nat :=\n"
        "  " + " + ".join(["1"] * 36) + "\n")

    def test_long_line_is_reported_only_with_the_weak_entry(self):
        long_lines = [line for line in self.FIXTURE.splitlines() if len(line) > 100]
        self.assertEqual(len(long_lines), 1)
        with tempfile.TemporaryDirectory(prefix="lean-check-file-") as tmp:
            fixture = Path(tmp) / "LongLineFixture.lean"
            fixture.write_text(self.FIXTURE)
            real = run(fixture)
            mutant = run("--lakefile", lakefile_without_weak(tmp), fixture)
        self.assertEqual(real.returncode, 0, real.stdout + real.stderr)
        self.assertIn(LONG_LINE_MSG, real.stdout + real.stderr)
        self.assertEqual(mutant.returncode, 0, mutant.stdout + mutant.stderr)
        self.assertNotIn(LONG_LINE_MSG, mutant.stdout + mutant.stderr)


if __name__ == "__main__":
    unittest.main()
