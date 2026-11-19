#!/usr/bin/env python3
"""scripts/lean-check-worktree.sh checks one Lean file of a worktree without .lake.

The script elaborates the file against a built checkout's oleans. These tests run
it on a fixture build root with fake oleans that carry a real-format header, a
Lake-shaped trace, and the real lakefile.toml and lake-manifest.json. A stub
`lean` records its argv, cwd and LEAN_PATH, and it can sleep, fail or report
another commit. It writes its outputs in one of two models (STUB_WRITE):

- "lean", the default, is Lean 4.36.0-rc2's own write as traced in session 1062: the
  olean goes to `<out>.tmp.<pid>` (in two steps with a pause) and is renamed over
  `<out>`, so a link at `<out>` is replaced and its target untouched; the -i ilean
  is opened in place with truncation, following a link; a failed compile writes
  nothing.
- "inplace" is a pessimistic writer that real Lean is not: it opens the -o path
  in place, following a link, and writes in two steps, so a reader can catch a
  partial file. It shows the script's guarantees do not rest on lean's own
  rename.

By default the suite runs no lake or node, and no lean except one `lean -g` (see
the end). It checks

- flags: exactly `lean-check-file.sh --print-flags` for the worktree, with the
  weak.linter.mathlibStandardSet entry; a lakefile without that entry changes
  them, so nothing is hard-coded; refusal when the worktree's lakefile, the build
  root's lakefile or the options in the build trace disagree;
- toolchain and manifest refusals: lean-toolchain, `lean -g` against the commit
  in the olean header, the header's version, package revisions and directories;
- the LEAN_PATH order, the mirror's contents, and the default build root found
  through the git common dir of a real `git worktree`;
- concurrency: two --olean writers of one worktree serialize, while writers of two
  worktrees overlap (the control); a reader that uses the script waits for a
  writer and then sees the new olean; under both write models, a reader that
  ignores the locks sees the old or the new olean, never none and never a partial
  file, and no write reaches the build root through a mirror symlink; a killed
  writer's temporary directory is cleared by the next writer;
- the stale-build refusal for a changed or added build olean, a warning only for
  a moved HEAD, and --reset-overlay;
- the slot semaphore (serial with one slot, overlapping with two) and the timeout
  (exit 124);
- mutation: 11 copies of the script, each with one guard removed or replaced by
  the scratch wrapper's behaviour (derived flags; the lakefile, trace and lean
  commit comparisons; the exclusive and the shared lock; the temporary-directory
  write, broken two ways; the stale check; the slot semaphore; the timeout). The
  matching check must then fail with its own message, not for another reason.
  The wrapper's write (remove the olean, then let lean write it) runs under the
  "lean" model and is caught by the window with no olean, the real wave-3
  failure. The direct -o write is caught only under the "inplace" model; a
  further test shows it harmless under the "lean" model, so that mutant guards
  the script's move step against a writer Lean 4.36.0-rc2 is not.

When a built canonical checkout and `lean` on PATH exist, one test (skipped
otherwise) runs the preflight against the real build; only `lean -g` executes, and
the elaboration goes to a stub. With PHYSPROOF_LIVE_LEAN=1, real Lean checks a
two-file chain through the overlay, and a second live test checks the "lean"
model's premise: real `lean -o` replaces a linked olean without touching its
target, and real `lean -i` writes through a linked ilean.
"""
from pathlib import Path
import hashlib
import json
import os
import shutil
import subprocess
import sys
import tempfile
import time
import unittest

ROOT = Path(__file__).resolve().parents[1]
SCRIPT = ROOT / "scripts/lean-check-worktree.sh"
CHECKER = ROOT / "scripts/lean-check-file.sh"
LAKEFILE = ROOT / "lakefile.toml"
TOOLCHAIN = (ROOT / "lean-toolchain").read_text().strip()
VERSION = TOOLCHAIN.rsplit(":v", 1)[-1]
WEAK = "-Dweak.linter.mathlibStandardSet=true"
COMMIT = "0123456789abcdef0123456789abcdef01234567"
GIT = ["git", "-c", "user.name=t", "-c", "user.email=t@example.invalid",
       "-c", "init.defaultBranch=main", "-c", "commit.gpgsign=false"]


def expect(condition, message):
    """An assertion that survives python -O and carries the claim it checks."""
    if not condition:
        raise AssertionError(message)


def olean_bytes(payload, version=VERSION, commit=COMMIT):
    # Lean 4.36's header layout, as in the build's own PhysProof.olean.
    return (b"olean" + bytes([2, 1]) + version.encode().ljust(33, b"\0")
            + commit.encode().ljust(40, b"\0") + payload)


def print_flags(root=None, lakefile=None):
    args = ["bash", str(CHECKER), "--print-flags"]
    args += ["--root", str(root)] if root else []
    args += ["--lakefile", str(lakefile)] if lakefile else []
    result = subprocess.run(args, capture_output=True, text=True, timeout=60)
    assert result.returncode == 0, result.stderr
    return result.stdout.splitlines()


def lakefile_without_weak():
    lines = LAKEFILE.read_text().splitlines(keepends=True)
    kept = [line for line in lines
            if not line.lstrip().startswith("weak.linter.mathlibStandardSet")]
    assert len(kept) == len(lines) - 1, "the real lakefile no longer has exactly one weak line"
    return "".join(kept)


REAL_FLAGS = print_flags(lakefile=LAKEFILE)
FLAGS_WITHOUT_WEAK = [f for f in REAL_FLAGS if f != WEAK]


def lake_trace(flags):
    """A trace shaped like Lake 4.36's: the options entry nested among the inputs."""
    return {"synthetic": False, "schemaVersion": "2025-09-10", "depHash": "0" * 16,
            "inputs": [["Lean 4.36.0, commit " + COMMIT, "0" * 16],
                       ["options", [[f, "0" * 16] for f in flags]],
                       ["Module.leanArgs: #[]", "0" * 16]]}


STUB = r'''#!{python}
import json, os, sys, time
args = sys.argv[1:]
if args == ["-g"]:
    print(os.environ.get("STUB_COMMIT", {commit!r}))
    sys.exit(int(os.environ.get("STUB_G_EXIT", "0")))
rec = {{"argv": args, "cwd": os.getcwd(), "lean_path": os.environ.get("LEAN_PATH"),
        "start": time.time()}}
probe = os.environ.get("STUB_PROBE")
if probe:
    try:
        with open(probe, "rb") as fh:
            rec["probe"] = fh.read()[80:].decode("ascii", "replace")
    except FileNotFoundError:
        rec["probe"] = None
if os.environ.get("STUB_STARTED"):
    open(os.environ["STUB_STARTED"], "w").close()
pause = float(os.environ.get("STUB_SLEEP", "0"))
model = os.environ.get("STUB_WRITE", "lean")
code = int(os.environ.get("STUB_EXIT", "0"))
out = args[args.index("-o") + 1] if "-o" in args else None
if model not in ("lean", "inplace"):
    sys.exit("stub: unknown STUB_WRITE " + model)
if out and os.environ.get("STUB_NO_OUTPUT") != "1" and (code == 0 or model == "inplace"):
    data = {header!r} + os.environ.get("STUB_PAYLOAD", "new").encode()
    # "lean": Lean 4.36.0-rc2's <out>.tmp.<pid> then rename; "inplace": open <out> itself.
    path = out + ".tmp." + str(os.getpid()) if model == "lean" else out
    with open(path, "wb") as fh:  # two steps, so a reader of path can catch a partial file
        fh.write(data[:-2])
        fh.flush()
        time.sleep(pause)
        fh.write(data[-2:])
    if model == "lean":
        os.rename(path, out)
    with open(args[args.index("-i") + 1], "w") as fh:  # in place in both models, as Lean does
        fh.write("{{}}")
else:
    time.sleep(pause)
rec["end"] = time.time()
with open({log!r}, "a") as fh:
    fh.write(json.dumps(rec) + "\n")
sys.exit(code)
'''


class Fixture:
    """A worktree without .lake, a build root with fake oleans, and a stub lean."""

    def __init__(self, base, *, wt_lakefile=None, build_lakefile=None, trace_flags=None,
                 toolchain=TOOLCHAIN, build_toolchain=None, header_version=VERSION,
                 stub_write="lean"):
        self.base = Path(base)
        self.stub_write = stub_write  # the stub's write model, see the module docstring
        self.wt = self.base / "wt"
        self.build = self.base / "build"
        self.overlays = self.base / "overlays"
        self.slots = self.base / "slots"
        self.log = self.base / "stub.log"
        self.stub = self.base / "bin" / "lean"
        self.header_version = header_version
        real = LAKEFILE.read_text()
        sides = ((self.wt, wt_lakefile or real, toolchain),
                 (self.build, build_lakefile or real, build_toolchain or toolchain))
        for root, lakefile, tc in sides:
            (root / "PhysProof").mkdir(parents=True)
            (root / "lakefile.toml").write_text(lakefile)
            (root / "lean-toolchain").write_text(tc + "\n")
            shutil.copy(ROOT / "lake-manifest.json", root / "lake-manifest.json")
        for name in ("A", "B", "Existing", "Sub/Deep"):
            path = self.wt / "PhysProof" / f"{name}.lean"
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(f"-- fixture {name}\n")
        (self.build / "PhysProof" / "A.lean").write_text("-- fixture A\n")
        self.lib = self.build / ".lake/build/lib/lean"
        self.write_olean("PhysProof", b"root")
        self.write_olean("PhysProof.Existing", b"existing-v1")
        self.write_olean("PhysProof.Sub.Deep", b"deep-v1")
        for noise in ("PhysProof.ilean", "PhysProof.olean.hash", "PhysProof/Existing.ilean",
                      "PhysProof/Existing.olean.hash", "PhysProof/Existing.trace"):
            (self.lib / noise).write_text("{}")
        flags = print_flags(root=self.build) if trace_flags is None else trace_flags
        (self.lib / "PhysProof.trace").write_text(json.dumps(lake_trace(flags)))
        manifest = json.loads((ROOT / "lake-manifest.json").read_text())
        packages_dir = manifest.get("packagesDir") or ".lake/packages"
        self.package_libs = []
        for index, package in enumerate(manifest["packages"]):
            directory = self.build / packages_dir / package["name"]
            directory.mkdir(parents=True)
            if index < len(manifest["packages"]) - 1:  # the last one is left unbuilt
                lib = directory / ".lake/build/lib/lean"
                lib.mkdir(parents=True)
                self.package_libs.append(os.path.realpath(lib))
        self.stub.parent.mkdir()
        self.stub.write_text(STUB.format(python=sys.executable, commit=COMMIT,
                                         header=olean_bytes(b""), log=str(self.log)))
        self.stub.chmod(0o755)
        (self.build / ".gitignore").write_text(".lake/\n")
        self.git("init", "-q")
        self.git("add", "-A")
        self.git("commit", "-q", "-m", "fixture")

    def git(self, *args, cwd=None):
        env = {k: v for k, v in os.environ.items() if not k.startswith("GIT_")}
        env.update(GIT_CONFIG_GLOBAL=os.devnull, GIT_CONFIG_NOSYSTEM="1")
        subprocess.run([*GIT, "-C", str(cwd or self.build), *args], check=True, env=env,
                       capture_output=True, timeout=60)

    def write_olean(self, module, payload, version=None):
        path = self.lib / (module.replace(".", "/") + ".olean")
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(olean_bytes(payload, version or self.header_version))

    def env(self, extra=None):
        env = {k: v for k, v in os.environ.items()
               if not k.startswith(("LEAN_CHECK_", "STUB_", "GIT_"))}
        env.update(LEAN_CHECK_WORKTREE_LEAN=str(self.stub), LEAN_CHECK_SLOT_POLL="0.05",
                   STUB_WRITE=self.stub_write)
        env.update(extra or {})
        return env

    def command(self, args, script, worktree, build_root):
        command = ["bash", str(script), "--worktree", str(worktree or self.wt)]
        if build_root:
            command += ["--build-root", str(self.build)]
        return command + ["--overlay-root", str(self.overlays), "--slot-dir", str(self.slots),
                          *map(str, args)]

    def run(self, *args, env=None, script=SCRIPT, worktree=None, build_root=True):
        return subprocess.run(self.command(args, script, worktree, build_root),
                              capture_output=True, text=True, env=self.env(env),
                              cwd=worktree or self.wt, timeout=120)

    def start(self, *args, env=None, script=SCRIPT, worktree=None):
        return subprocess.Popen(self.command(args, script, worktree, True), stdout=subprocess.PIPE,
                                stderr=subprocess.PIPE, text=True, env=self.env(env),
                                cwd=worktree or self.wt)

    def calls(self):
        if not self.log.exists():
            return []
        return [json.loads(line) for line in self.log.read_text().splitlines() if line.strip()]

    @property
    def overlay(self):
        wt = os.path.realpath(self.wt)
        key = hashlib.sha256(wt.encode()).hexdigest()[:12]
        return Path(os.path.realpath(self.overlays)) / f"{os.path.basename(wt)}-{key}"


def wait_for(path, seconds=30):
    deadline = time.time() + seconds
    while not Path(path).exists():
        expect(time.time() < deadline, f"{path} did not appear within {seconds} s")
        time.sleep(0.01)


def finish(*procs):
    results = []
    for proc in procs:
        try:
            results.append(proc.communicate(timeout=120))
        finally:
            if proc.poll() is None:
                proc.kill()
    return results


def overlap(a, b):
    return not (a["end"] <= b["start"] or b["end"] <= a["start"])


def writes_of(fx, rel):
    return [c for c in fx.calls() if "-o" in c["argv"] and c["argv"][-1] == rel]


def checks_of(fx, rel):
    return [c for c in fx.calls() if "-o" not in c["argv"] and c["argv"][-1] == rel]


# ---- checks shared by the tests and the mutation tests --------------------------------
# Each takes a fixture and a script and raises AssertionError naming the violated claim.

def check_flags_derived(fx, script):
    result = fx.run("PhysProof/A.lean", script=script)
    expect(result.returncode == 0, f"exit {result.returncode}: {result.stderr}")
    call = fx.calls()[-1]
    flags = call["argv"][:-2]
    expect(flags == print_flags(root=fx.wt), f"flags differ from --print-flags: {flags}")
    expect(call["argv"][-2:] == ["--root=.", "PhysProof/A.lean"], f"argv tail {call['argv'][-2:]}")
    expect(os.path.realpath(call["cwd"]) == os.path.realpath(fx.wt), f"cwd {call['cwd']}")


def check_refused(fx, script, needle, what, env=None):
    before = len(fx.calls())
    result = fx.run("PhysProof/A.lean", script=script, env=env)
    expect(result.returncode == 2 and needle in result.stderr,
           f"the {what} was not refused (exit {result.returncode}): {result.stderr}")
    expect(len(fx.calls()) == before, f"lean ran despite the {what}")
    expect(not fx.overlay.exists(), f"an overlay was created despite the {what}")


def check_lakefile_options_compared(fx, script):
    check_refused(fx, script, "options mismatch: the worktree's lakefile.toml gives",
                  "options mismatch")


def check_trace_options_compared(fx, script):
    check_refused(fx, script, "options mismatch: the build used", "options mismatch")


def check_lean_commit_compared(fx, script):
    check_refused(fx, script, "the lean that would run is commit", "toolchain mismatch",
                  env={"STUB_COMMIT": "f" * 40})


def check_writers_serialize(fx, script):
    first = fx.run("--olean", "PhysProof/Existing.lean", script=script)  # creates the overlay
    expect(first.returncode == 0, f"exit {first.returncode}: {first.stderr}")
    procs = [fx.start("--slots", "4", "--olean", f"PhysProof/{n}.lean",
                      env={"STUB_SLEEP": "1"}, script=script) for n in ("A", "B")]
    outs = finish(*procs)
    exits = [p.returncode for p in procs]
    expect(exits == [0, 0], f"writer exits {exits}: {outs}")
    a, b = writes_of(fx, "PhysProof/A.lean")[-1], writes_of(fx, "PhysProof/B.lean")[-1]
    expect(not overlap(a, b), f"two --olean writers overlapped: {a} {b}")


def check_reader_waits_for_writer(fx, script):
    first = fx.run("--olean", "PhysProof/A.lean", env={"STUB_PAYLOAD": "A-v1"}, script=script)
    expect(first.returncode == 0, f"exit {first.returncode}: {first.stderr}")
    marker = fx.base / "writer-started"
    writer = fx.start("--slots", "4", "--olean", "PhysProof/A.lean", script=script,
                      env={"STUB_SLEEP": "1.5", "STUB_PAYLOAD": "A-v2",
                           "STUB_STARTED": str(marker)})
    try:
        wait_for(marker)
        reader = fx.run("--slots", "4", "PhysProof/B.lean", script=script,
                        env={"STUB_PROBE": str(fx.overlay / "PhysProof/A.olean")})
    finally:
        finish(writer)
    expect(writer.returncode == 0 and reader.returncode == 0,
           f"exits {writer.returncode} {reader.returncode}: {reader.stderr}")
    write, check = writes_of(fx, "PhysProof/A.lean")[-1], checks_of(fx, "PhysProof/B.lean")[-1]
    expect(check["start"] >= write["end"], "the reader ran during the write")
    expect(check["probe"] == "A-v2", f"the reader saw {check['probe']!r}, not the new olean")


def check_lockfree_reader_and_build_root(fx, script):
    first = fx.run("--olean", "PhysProof/A.lean", script=script)  # creates the overlay
    expect(first.returncode == 0, f"exit {first.returncode}: {first.stderr}")
    target = fx.overlay / "PhysProof/Existing.olean"
    expect(target.is_symlink(), f"{target} is not a mirror link before the write")
    in_build = fx.lib / "PhysProof/Existing.olean"
    before = in_build.read_bytes()
    writer = fx.start("--olean", "PhysProof/Existing.lean", script=script,
                      env={"STUB_SLEEP": "1", "STUB_PAYLOAD": "existing-v2"})
    seen = set()
    try:
        while writer.poll() is None:
            try:
                seen.add(target.read_bytes()[80:].decode("ascii", "replace"))
            except FileNotFoundError:
                seen.add(None)
            time.sleep(0.005)
    finally:
        out = finish(writer)
    expect(in_build.read_bytes() == before,
           "the write reached the build root through the mirror link")
    states = sorted(map(str, seen))
    expect(None not in seen, f"a lock-free reader saw no olean (states seen: {states})")
    expect(seen <= {"existing-v1", "existing-v2"},
           f"a lock-free reader saw a partial olean (states seen: {states})")
    expect("existing-v1" in seen, "the poller never saw the old olean (the test did not race)")
    expect(writer.returncode == 0, f"writer exit {writer.returncode}: {out}")
    expect(target.read_bytes()[80:] == b"existing-v2" and not target.is_symlink(),
           "the new olean is not in place as a regular file")


def check_stale_refused(fx, script):
    first = fx.run("--olean", "PhysProof/A.lean", script=script)
    expect(first.returncode == 0, f"exit {first.returncode}: {first.stderr}")
    before = len(fx.calls())
    fx.write_olean("PhysProof.Existing", b"existing-rebuilt")
    result = fx.run("PhysProof/B.lean", script=script)
    expect(result.returncode == 2 and "stale overlay" in result.stderr,
           f"a stale overlay was used (exit {result.returncode}): {result.stderr}")
    expect(len(fx.calls()) == before, "lean ran on a stale overlay")


def concurrent_checks(fx, script, slots):
    procs = [fx.start("--slots", str(slots), f"PhysProof/{n}.lean", script=script,
                      env={"STUB_SLEEP": "1"}) for n in ("A", "B")]
    outs = finish(*procs)
    expect(all(p.returncode == 0 for p in procs), f"exits {[p.returncode for p in procs]}: {outs}")
    return overlap(checks_of(fx, "PhysProof/A.lean")[-1], checks_of(fx, "PhysProof/B.lean")[-1])


def check_one_slot_serializes(fx, script):
    expect(not concurrent_checks(fx, script, 1), "two checks ran at once with one slot")


def check_timeout(fx, script):
    started = time.time()
    result = fx.run("--timeout", "1", "PhysProof/A.lean", env={"STUB_SLEEP": "4"}, script=script)
    elapsed = time.time() - started
    expect(result.returncode == 124, f"expected exit 124 on a timeout, got {result.returncode}")
    expect("TIMEOUT" in result.stderr, f"no timeout message: {result.stderr}")
    expect(elapsed < 3.5, f"the timeout took {elapsed:.1f} s")


# ---- tests ---------------------------------------------------------------------------

class FixtureTestCase(unittest.TestCase):
    def fixture(self, **kwargs):
        tmp = tempfile.TemporaryDirectory(prefix="lean-check-worktree-")
        self.addCleanup(tmp.cleanup)
        return Fixture(tmp.name, **kwargs)


class FlagTests(FixtureTestCase):
    def test_flags_are_print_flags_of_the_real_lakefile(self):
        fx = self.fixture()
        check_flags_derived(fx, SCRIPT)
        flags = fx.calls()[-1]["argv"][:-2]
        self.assertEqual(flags, REAL_FLAGS)
        self.assertIn(WEAK, flags)

    def test_a_lakefile_without_the_weak_entry_changes_the_flags(self):
        # Nothing is hard-coded: with the entry gone from both lakefiles and the build
        # trace, lean runs without it.
        fx = self.fixture(wt_lakefile=lakefile_without_weak(),
                          build_lakefile=lakefile_without_weak(), trace_flags=FLAGS_WITHOUT_WEAK)
        check_flags_derived(fx, SCRIPT)
        self.assertNotIn(WEAK, fx.calls()[-1]["argv"])

    def test_lean_args_reach_lean_and_only_options_meet_the_trace(self):
        extra = 'moreLeanArgs = ["--tstack=100"]\n'
        text = extra + LAKEFILE.read_text()
        fx = self.fixture(wt_lakefile=text, build_lakefile=text, trace_flags=REAL_FLAGS)
        check_flags_derived(fx, SCRIPT)
        self.assertEqual(fx.calls()[-1]["argv"][0], "--tstack=100")

    def test_worktree_lakefile_differing_from_the_build_roots_is_refused(self):
        # The trace agrees with the worktree here, so only the lakefile comparison can refuse.
        fx = self.fixture(wt_lakefile=lakefile_without_weak(), trace_flags=FLAGS_WITHOUT_WEAK)
        check_lakefile_options_compared(fx, SCRIPT)

    def test_build_trace_options_differing_from_the_lakefile_are_refused(self):
        # A lakefile edited after the last build: the oleans were made without the entry.
        fx = self.fixture(trace_flags=FLAGS_WITHOUT_WEAK)
        check_trace_options_compared(fx, SCRIPT)

    def test_trace_that_quotes_string_values_still_matches(self):
        text = LAKEFILE.read_text().replace("[leanOptions]\n", '[leanOptions]\nfoo = "x y"\n')
        quoted = REAL_FLAGS + ['-Dfoo="x y"']
        fx = self.fixture(wt_lakefile=text, build_lakefile=text, trace_flags=quoted)
        check_flags_derived(fx, SCRIPT)
        self.assertIn("-Dfoo=x y", fx.calls()[-1]["argv"])

    def test_missing_trace_or_options_record_is_refused(self):
        fx = self.fixture()
        (fx.lib / "PhysProof.trace").write_text(json.dumps({"inputs": []}))
        check_refused(fx, SCRIPT, "has no options record", "missing options record")
        (fx.lib / "PhysProof.trace").unlink()
        check_refused(fx, SCRIPT, "cannot tell which options the build used", "missing trace")

    def test_a_lakefile_refusal_of_lean_check_file_is_passed_on(self):
        fx = self.fixture()
        (fx.wt / "lakefile.lean").write_text("import Lake\n")
        check_refused(fx, SCRIPT, "lakefile.lean", "lakefile.lean")


class ToolchainAndManifestTests(FixtureTestCase):
    def test_toolchain_file_mismatch_is_refused(self):
        fx = self.fixture(toolchain="leanprover/lean4:v4.0.0", build_toolchain=TOOLCHAIN)
        check_refused(fx, SCRIPT, "the worktree pins", "toolchain mismatch")

    def test_lean_commit_mismatch_is_refused(self):
        check_lean_commit_compared(self.fixture(), SCRIPT)

    def test_header_version_mismatch_is_refused(self):
        fx = self.fixture(header_version="4.0.0")
        check_refused(fx, SCRIPT, "was written by Lean 4.0.0", "toolchain mismatch")

    def test_unversioned_toolchain_compares_the_commit_only(self):
        fx = self.fixture(toolchain="leanprover/lean4:nightly-2026-11-01")
        result = fx.run("PhysProof/A.lean")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("warning: cannot read a version", result.stderr)
        check_lean_commit_compared(fx, SCRIPT)

    def test_lean_failures_and_bad_headers_are_refused(self):
        fx = self.fixture()
        check_refused(fx, SCRIPT, "-g` exited 3", "failing lean -g", env={"STUB_G_EXIT": "3"})
        check_refused(fx, SCRIPT, "cannot run lean", "missing lean",
                      env={"LEAN_CHECK_WORKTREE_LEAN": str(fx.base / "absent")})
        (fx.lib / "PhysProof.olean").write_bytes(b"not an olean")
        check_refused(fx, SCRIPT, "does not start with an olean header", "bad header")
        (fx.lib / "PhysProof.olean").unlink()
        check_refused(fx, SCRIPT, "has no built PhysProof.olean", "missing build")

    def test_manifest_mismatch_is_refused(self):
        fx = self.fixture()
        manifest = json.loads((fx.wt / "lake-manifest.json").read_text())
        name = manifest["packages"][1]["name"]
        manifest["packages"][1]["rev"] = "0" * 40
        (fx.wt / "lake-manifest.json").write_text(json.dumps(manifest))
        check_refused(fx, SCRIPT, "manifest mismatch", "manifest mismatch")
        self.assertIn(name, fx.run("PhysProof/A.lean").stderr)

    def test_missing_package_directory_is_refused(self):
        fx = self.fixture()
        shutil.rmtree(Path(fx.package_libs[0]).parents[3])
        check_refused(fx, SCRIPT, "lacks the package directory", "missing package")


class LeanPathAndOverlayTests(FixtureTestCase):
    def test_lean_path_order_without_and_with_an_overlay(self):
        fx = self.fixture()
        expected = [os.path.realpath(fx.lib), *fx.package_libs]
        result = fx.run("PhysProof/A.lean")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(fx.calls()[-1]["lean_path"].split(":"), expected)
        self.assertEqual(fx.run("--olean", "PhysProof/A.lean").returncode, 0)
        self.assertEqual(fx.run("PhysProof/B.lean").returncode, 0)
        self.assertEqual(fx.calls()[-1]["lean_path"].split(":"), [str(fx.overlay), *expected])

    def test_mirror_holds_links_to_import_files_only(self):
        fx = self.fixture()
        result = fx.run("--olean", "PhysProof/A.lean")
        self.assertEqual(result.returncode, 0, result.stderr)
        links = sorted(str(p.relative_to(fx.overlay))
                       for p in fx.overlay.rglob("*") if p.is_symlink())
        self.assertEqual(links, ["PhysProof.olean", "PhysProof/Existing.olean",
                                 "PhysProof/Sub/Deep.olean"])
        for rel in links:
            target = Path(os.path.realpath(fx.lib)) / rel
            self.assertEqual(os.readlink(fx.overlay / rel), str(target))
        dirs = [p for p in fx.overlay.rglob("*") if p.is_dir()]
        self.assertTrue(dirs and not any(p.is_symlink() for p in dirs))
        for name in ("A.olean", "A.ilean"):
            path = fx.overlay / "PhysProof" / name
            self.assertTrue(path.is_file() and not path.is_symlink(), name)
        self.assertTrue((fx.overlay / ".stamp").is_file())
        call = writes_of(fx, "PhysProof/A.lean")[-1]
        out = call["argv"][call["argv"].index("-o") + 1]
        self.assertNotEqual(os.path.dirname(out), str(fx.overlay / "PhysProof"),
                            "lean wrote straight into the overlay, not into a temporary directory")

    def test_failed_compile_removes_the_olean_and_leaves_the_build_alone(self):
        fx = self.fixture()
        self.assertEqual(fx.run("--olean", "PhysProof/A.lean").returncode, 0)
        build_bytes = (fx.lib / "PhysProof/Existing.olean").read_bytes()
        for name in ("A", "Existing"):
            result = fx.run("--olean", f"PhysProof/{name}.lean", env={"STUB_EXIT": "1"})
            self.assertEqual(result.returncode, 1, result.stderr)
            for part in ("olean", "ilean"):
                self.assertFalse(os.path.lexists(fx.overlay / f"PhysProof/{name}.{part}"), name)
        self.assertEqual((fx.lib / "PhysProof/Existing.olean").read_bytes(), build_bytes)
        self.assertEqual(list(fx.overlay.rglob(".lean-check-tmp.*")), [])

    def test_exit_zero_without_an_olean_is_an_error(self):
        fx = self.fixture()
        result = fx.run("--olean", "PhysProof/A.lean", env={"STUB_NO_OUTPUT": "1"})
        self.assertEqual(result.returncode, 2, result.stderr)
        self.assertIn("wrote no A.olean", result.stderr)
        self.assertFalse(os.path.lexists(fx.overlay / "PhysProof/A.olean"))

    def test_default_build_root_is_the_owner_of_the_git_common_dir(self):
        fx = self.fixture()
        worktree = fx.base / "gwt"
        fx.git("worktree", "add", "-q", "-b", "worker", str(worktree))
        result = fx.run("PhysProof/A.lean", worktree=worktree, build_root=False)
        self.assertEqual(result.returncode, 0, result.stderr)
        call = fx.calls()[-1]
        self.assertEqual(call["lean_path"].split(":")[0], os.path.realpath(fx.lib))
        self.assertEqual(os.path.realpath(call["cwd"]), os.path.realpath(worktree))


class ConcurrencyTests(FixtureTestCase):
    def test_two_olean_writers_serialize(self):
        check_writers_serialize(self.fixture(), SCRIPT)

    def test_a_reader_waits_for_the_writer_and_sees_the_new_olean(self):
        check_reader_waits_for_writer(self.fixture(), SCRIPT)

    def test_a_lock_free_reader_sees_old_or_new_and_the_build_root_is_untouched(self):
        for model in ("lean", "inplace"):
            with self.subTest(model):
                check_lockfree_reader_and_build_root(self.fixture(stub_write=model), SCRIPT)

    def test_writers_in_two_worktrees_do_not_wait_for_each_other(self):
        # The control for test_two_olean_writers_serialize: the lock is per overlay.
        fx = self.fixture()
        other = fx.base / "wt2"
        shutil.copytree(fx.wt, other)
        procs = [fx.start("--slots", "4", "--olean", "PhysProof/A.lean", worktree=w,
                          env={"STUB_SLEEP": "1"}) for w in (fx.wt, other)]
        outs = finish(*procs)
        self.assertEqual([p.returncode for p in procs], [0, 0], outs)
        a, b = writes_of(fx, "PhysProof/A.lean")[-2:]
        self.assertNotEqual(a["cwd"], b["cwd"])
        self.assertTrue(overlap(a, b), "writers of two different overlays waited for each other")

    def test_a_killed_writers_temporary_directory_is_cleared(self):
        fx = self.fixture()
        self.assertEqual(fx.run("--olean", "PhysProof/A.lean").returncode, 0)
        leftover = fx.overlay / "PhysProof/.lean-check-tmp.A.dead00"
        leftover.mkdir()
        (leftover / "A.olean").write_bytes(b"partial")
        self.assertEqual(fx.run("--olean", "PhysProof/A.lean").returncode, 0)
        self.assertFalse(leftover.exists())
        self.assertEqual(list(fx.overlay.rglob(".lean-check-tmp.*")), [])


class StaleOverlayTests(FixtureTestCase):
    def test_a_rebuilt_build_olean_is_refused(self):
        check_stale_refused(self.fixture(), SCRIPT)

    def test_an_added_build_module_is_refused_and_reset_recovers(self):
        fx = self.fixture()
        self.assertEqual(fx.run("--olean", "PhysProof/A.lean").returncode, 0)
        fx.write_olean("PhysProof.Added", b"added")
        stale = fx.run("--olean", "PhysProof/B.lean")
        self.assertEqual(stale.returncode, 2, stale.stderr)
        self.assertIn("stale overlay", stale.stderr)
        reset = fx.run("--reset-overlay")
        self.assertEqual(reset.returncode, 0, reset.stderr)
        self.assertFalse(fx.overlay.exists())
        again = fx.run("--olean", "PhysProof/B.lean")
        self.assertEqual(again.returncode, 0, again.stderr)
        self.assertTrue((fx.overlay / "PhysProof/Added.olean").is_symlink())
        self.assertFalse(os.path.lexists(fx.overlay / "PhysProof/A.olean"),
                         "the reset kept an olean compiled against the old build")

    def test_a_moved_head_alone_warns_and_runs(self):
        fx = self.fixture()
        self.assertEqual(fx.run("--olean", "PhysProof/A.lean").returncode, 0)
        (fx.build / "NOTES.md").write_text("a commit that touches no Lean file\n")
        fx.git("add", "NOTES.md")
        fx.git("commit", "-q", "-m", "notes")
        result = fx.run("PhysProof/B.lean")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("warning: the build root's HEAD moved", result.stderr)

    def test_reset_with_a_file_checks_without_the_overlay(self):
        fx = self.fixture()
        self.assertEqual(fx.run("--olean", "PhysProof/A.lean").returncode, 0)
        result = fx.run("--reset-overlay", "PhysProof/B.lean")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertNotIn(str(fx.overlay), fx.calls()[-1]["lean_path"])


class SlotAndTimeoutTests(FixtureTestCase):
    def test_one_slot_serializes_two_checks(self):
        check_one_slot_serializes(self.fixture(), SCRIPT)

    def test_two_slots_let_two_checks_overlap(self):
        # The control for the test above: the stub and the timing can show an overlap.
        self.assertTrue(concurrent_checks(self.fixture(), SCRIPT, 2))

    def test_timeout_exits_124_and_frees_the_slot(self):
        fx = self.fixture()
        check_timeout(fx, SCRIPT)
        started = time.time()
        result = fx.run("--slots", "1", "PhysProof/B.lean")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertLess(time.time() - started, 5)


class UsageTests(FixtureTestCase):
    def assertRefused(self, result, needle):
        self.assertEqual(result.returncode, 2, result.stdout + result.stderr)
        self.assertIn(needle, result.stderr)

    def test_usage_refusals(self):
        fx = self.fixture()
        (fx.wt / "notes.txt").write_text("x\n")
        outside = fx.base / "Outside.lean"
        outside.write_text("-- outside\n")
        self.assertRefused(fx.run(), "no FILE given")
        self.assertRefused(fx.run("PhysProof/Nope.lean"), "no such file")
        self.assertRefused(fx.run(outside), "is not inside the worktree")
        self.assertRefused(fx.run("notes.txt"), "is not a .lean file")
        self.assertRefused(fx.run("PhysProof/A.lean", "PhysProof/B.lean"), "one file at a time")
        self.assertRefused(fx.run("--slots", "0", "PhysProof/A.lean"), "--slots must be a positive")
        self.assertRefused(fx.run("--slots=x", "PhysProof/A.lean"), "--slots must be a positive")
        self.assertRefused(fx.run("--timeout", "-1", "PhysProof/A.lean"), "--timeout must be")
        self.assertRefused(fx.run("--bogus", "PhysProof/A.lean"), "unknown option '--bogus'")
        self.assertRefused(fx.run("--olean", "--reset-overlay"), "--olean needs a FILE")
        self.assertRefused(fx.run("PhysProof/A.lean", "--timeout"), "--timeout needs a value")
        # GNU sleep rejects the first three, which made the old check's slot wait spin;
        # zero spins too. (An empty value means the default, 3.)
        for poll in (".", "1.2.3", "1..", "1.", "-1", "0", "0.00", "3s"):
            self.assertRefused(fx.run("PhysProof/A.lean", env={"LEAN_CHECK_SLOT_POLL": poll}),
                               "LEAN_CHECK_SLOT_POLL must be a positive number")
        self.assertEqual(fx.calls(), [])

    def test_a_positive_decimal_poll_is_accepted(self):
        # The control for the poll refusals above (a free slot means no sleep runs).
        fx = self.fixture()
        for poll in ("3", "0.5", "0.05", "10.25"):
            result = fx.run("PhysProof/A.lean", env={"LEAN_CHECK_SLOT_POLL": poll})
            self.assertEqual(result.returncode, 0, f"{poll}: {result.stderr}")

    def test_header_states_the_limits(self):
        result = subprocess.run(["bash", str(SCRIPT), "--help"], capture_output=True, text=True)
        self.assertEqual(result.returncode, 0)
        for needle in ("Valid only for a change confined to ONE file", "Not a gate",
                       "lean-check-file.sh --print-flags", "scripts/lake-build.sh"):
            self.assertIn(needle, result.stdout)


# ---- mutation ------------------------------------------------------------------------

def mutant_script(directory, edits):
    text = SCRIPT.read_text()
    for old, new in edits:
        expect(text.count(old) == 1, f"mutation anchor occurs {text.count(old)} times: {old!r}")
        text = text.replace(old, new)
    scripts = Path(directory) / "mutant-scripts"
    scripts.mkdir()
    (scripts / "lean-check-worktree.sh").write_text(text)
    shutil.copy(CHECKER, scripts / "lean-check-file.sh")
    return scripts / "lean-check-worktree.sh"


MOVE_CHECK = '\n    if [ "$rc" -eq 0 ] && [ ! -f "$TMP/$BASE.olean" ]; then'
MOVE_STEP = 'if [ "$OLEAN" -eq 1 ]; then' + MOVE_CHECK
MOVE_STEP_OFF = 'if false; then' + MOVE_CHECK
NO_WEAK = {"wt_lakefile": lakefile_without_weak(), "build_lakefile": lakefile_without_weak(),
           "trace_flags": FLAGS_WITHOUT_WEAK}
MUTANTS = {
    # name: ([(anchor, replacement), ...], check, fixture arguments, the check's failure message)
    "hard-coded flags (the scratch wrapper's list)": (
        [('out += [f"flag={f}" for f in flags]',
          'out += [f"flag={f}" for f in ["-DmaxHeartbeats=500000", "-DautoImplicit=false", '
          '"-DrelaxedAutoImplicit=false", "-DmaxSynthPendingDepth=3", "-Dpp.unicode.fun=true", '
          '"-Dweak.linter.mathlibStandardSet=true"]]')],
        check_flags_derived, NO_WEAK, "flags differ from --print-flags"),
    "no lakefile comparison": (
        [("if flags != build_flags:", "if False:")], check_lakefile_options_compared,
        {"wt_lakefile": lakefile_without_weak(), "trace_flags": FLAGS_WITHOUT_WEAK},
        "options mismatch was not refused"),
    "no trace comparison": (
        [("if built != wanted:", "if False:")], check_trace_options_compared,
        {"trace_flags": FLAGS_WITHOUT_WEAK}, "options mismatch was not refused"),
    "no lean commit comparison": (
        [("if r.stdout.strip() != commit:", "if False:")], check_lean_commit_compared, {},
        "toolchain mismatch was not refused"),
    "writers take the shared lock": (
        [("then LOCK_MODE=-x;", "then LOCK_MODE=-s;")], check_writers_serialize, {},
        "two --olean writers overlapped"),
    "readers skip the lock": (
        [("then LOCK_MODE=-x; else LOCK_MODE=-s; fi",
          "then LOCK_MODE=-x; else LOCK_MODE=; fi\n[ -z \"$LOCK_MODE\" ] ||")],
        check_reader_waits_for_writer, {}, "the reader ran during the write"),
    # The scratch wrapper's write: remove the target, then lean -o the target itself, with
    # no temporary directory (so the move step goes too). Under the stub's "lean" model
    # (Lean 4.36.0-rc2's tmp-then-rename) the olean is absent from the rm until lean's
    # rename at the end: the wave-3 failure, and the only state it needs.
    "remove, then write (the scratch wrapper)": (
        [('OUTARGS=(-o "$TMP/$BASE.olean" -i "$TMP/$BASE.ilean")',
          'rm -f "$DEST/$BASE.olean" "$DEST/$BASE.ilean"; '
          'OUTARGS=(-o "$DEST/$BASE.olean" -i "$DEST/$BASE.ilean")'),
         (MOVE_STEP, MOVE_STEP_OFF)],
        check_lockfree_reader_and_build_root, {}, "saw no olean"),
    # lean -o straight onto the mirror link. Real Lean 4.36.0-rc2 renames over the link and is
    # harmless here (test_the_direct_write_mutant_is_harmless_under_leans_own_write); only
    # the pessimistic "inplace" writer goes through the link, so this mutant guards the
    # script's move step against a writer Lean is not.
    "write through the mirror link (inplace writer only)": (
        [('OUTARGS=(-o "$TMP/$BASE.olean" -i "$TMP/$BASE.ilean")',
          'OUTARGS=(-o "$DEST/$BASE.olean" -i "$DEST/$BASE.ilean")'),
         (MOVE_STEP, MOVE_STEP_OFF)],
        check_lockfree_reader_and_build_root, {"stub_write": "inplace"},
        "reached the build root"),
    "no stale check": (
        [('if [ "$saved_state" != "$STATE_NOW" ]; then', "if false; then")],
        check_stale_refused, {}, "a stale overlay was used"),
    "no slot semaphore": (
        [("if flock -n 9; then got=$i; break; fi", "got=$i; break")],
        check_one_slot_serializes, {}, "two checks ran at once with one slot"),
    "no timeout": (
        [('timeout -k 10 "$TIMEOUT" "$LEAN"', '"$LEAN"')], check_timeout, {},
        "expected exit 124"),
}


PREFIX = "lean-check-mutant-"


class MutationTests(unittest.TestCase):
    """Each guard removed from a copy of the script; its check must fail with its own message."""

    def test_each_mutant_is_caught_for_its_own_reason(self):
        for name, (edits, check, kwargs, needle) in MUTANTS.items():
            with self.subTest(name), tempfile.TemporaryDirectory(prefix=PREFIX) as tmp:
                script = mutant_script(tmp, edits)
                fx = Fixture(Path(tmp) / "fx", **kwargs)
                with self.assertRaises(AssertionError) as caught:
                    check(fx, script)
                self.assertIn(needle, str(caught.exception))

    def test_the_unmutated_script_passes_every_mutant_check(self):
        for name, (_, check, kwargs, _) in MUTANTS.items():
            with self.subTest(name), tempfile.TemporaryDirectory(prefix=PREFIX) as tmp:
                check(Fixture(tmp, **kwargs), SCRIPT)

    def test_the_direct_write_mutant_is_harmless_under_leans_own_write(self):
        # The direct -o write passes the reader and build-root check when the writer
        # renames as Lean 4.36.0-rc2 does; the hazard that mutant shows belongs to the
        # "inplace" writer alone, not to real Lean.
        edits = MUTANTS["write through the mirror link (inplace writer only)"][0]
        with tempfile.TemporaryDirectory(prefix=PREFIX) as tmp:
            script = mutant_script(tmp, edits)
            check_lockfree_reader_and_build_root(Fixture(Path(tmp) / "fx"), script)


# ---- opt-in checks against the real build --------------------------------------------

def canonical_build_root():
    explicit = os.environ.get("PHYSPROOF_BUILD_ROOT")
    if explicit:
        return Path(explicit)
    env = {k: v for k, v in os.environ.items() if not k.startswith("GIT_")}
    result = subprocess.run(["git", "-C", str(ROOT), "rev-parse", "--path-format=absolute",
                             "--git-common-dir"], capture_output=True, text=True, env=env)
    if result.returncode != 0:
        return None
    root = Path(result.stdout.strip()).parent
    return root if (root / ".lake/build/lib/lean/PhysProof.olean").is_file() else None


BUILD_ROOT = canonical_build_root()


@unittest.skipUnless(BUILD_ROOT and shutil.which("lean")
                     and (ROOT / "PhysProof/Linter.lean").is_file(),
                     "no built canonical checkout, lean or PhysProof/Linter.lean")
class RealBuildRootTests(unittest.TestCase):
    """Only `lean -g` runs; the elaboration goes to a recording stub."""

    def test_preflight_passes_against_the_real_build(self):
        with tempfile.TemporaryDirectory(prefix="lean-check-worktree-") as tmp:
            record = Path(tmp) / "argv.json"
            stub = Path(tmp) / "lean"
            stub.write_text(f"#!{sys.executable}\nimport json, os, sys\n"
                            "if sys.argv[1:] == ['-g']:\n"
                            "    os.execvp('lean', ['lean', '-g'])\n"
                            f"json.dump(sys.argv[1:], open({str(record)!r}, 'w'))\n")
            stub.chmod(0o755)
            env = {k: v for k, v in os.environ.items() if not k.startswith(("LEAN_CHECK_", "GIT_"))}
            env["LEAN_CHECK_WORKTREE_LEAN"] = str(stub)
            result = subprocess.run(
                ["bash", str(SCRIPT), "--build-root", str(BUILD_ROOT), "--overlay-root",
                 f"{tmp}/overlays", "--slot-dir", f"{tmp}/slots", "PhysProof/Linter.lean"],
                capture_output=True, text=True, env=env, cwd=ROOT, timeout=300)
            self.assertEqual(result.returncode, 0, result.stderr)
            argv = json.loads(record.read_text())
        self.assertEqual(argv[:-2], print_flags(root=ROOT))
        self.assertIn(WEAK, argv)


@unittest.skipUnless(os.environ.get("PHYSPROOF_LIVE_LEAN") == "1",
                     "live Lean check is opt-in: PHYSPROOF_LIVE_LEAN=1")
@unittest.skipUnless(BUILD_ROOT, "no built canonical checkout")
class LiveLeanTests(unittest.TestCase):
    """Real Lean: B imports A, which exists only in the overlay; B has a 101-character line."""

    A = "import Mathlib.Init\n\ndef leanCheckWorktreeLiveA : Nat := 1\n"
    B = ("import PhysProof.LeanCheckWorktreeLiveA\n\n"
         "theorem leanCheckWorktreeLiveB : leanCheckWorktreeLiveA = 1 := rfl\n\n"
         "def leanCheckWorktreeLiveC : Nat :=\n  " + " + ".join(["1"] * 24) + " + 100\n")

    def test_a_two_file_chain_through_the_overlay(self):
        self.assertEqual(max(len(line) for line in self.B.splitlines()), 101)
        with tempfile.TemporaryDirectory(prefix="lean-check-worktree-live-") as tmp:
            wt = Path(tmp) / "wt"
            (wt / "PhysProof").mkdir(parents=True)
            for name in ("lakefile.toml", "lean-toolchain", "lake-manifest.json"):
                shutil.copy(ROOT / name, wt / name)
            (wt / "PhysProof/LeanCheckWorktreeLiveA.lean").write_text(self.A)
            (wt / "PhysProof/LeanCheckWorktreeLiveB.lean").write_text(self.B)
            env = {k: v for k, v in os.environ.items() if k not in ("LEAN_CHECK_WORKTREE_LEAN",)}

            def run(*args):
                return subprocess.run(
                    ["bash", str(SCRIPT), "--worktree", str(wt), "--build-root", str(BUILD_ROOT),
                     "--overlay-root", f"{tmp}/overlays", *args],
                    capture_output=True, text=True, env=env, cwd=wt, timeout=900)

            without = run("PhysProof/LeanCheckWorktreeLiveB.lean")
            self.assertNotEqual(without.returncode, 0, "B passed without A's olean")
            first = run("--olean", "PhysProof/LeanCheckWorktreeLiveA.lean")
            self.assertEqual(first.returncode, 0, first.stdout + first.stderr)
            second = run("PhysProof/LeanCheckWorktreeLiveB.lean")
            self.assertEqual(second.returncode, 0, second.stdout + second.stderr)
            self.assertIn("exceeds the 100 character limit", second.stdout + second.stderr)


@unittest.skipUnless(os.environ.get("PHYSPROOF_LIVE_LEAN") == "1",
                     "live Lean check is opt-in: PHYSPROOF_LIVE_LEAN=1")
@unittest.skipUnless(shutil.which("lean"), "no lean on PATH")
class LiveLeanWriteModelTests(unittest.TestCase):
    """Real Lean on a file with no imports: the premise of the stub's "lean" write model."""

    def test_real_lean_renames_over_a_linked_olean_and_writes_through_a_linked_ilean(self):
        with tempfile.TemporaryDirectory(prefix="lean-check-worktree-live-") as tmp:
            base = Path(tmp)
            shutil.copy(ROOT / "lean-toolchain", base / "lean-toolchain")  # elan picks it
            version = subprocess.run(["lean", "--version"], capture_output=True, text=True,
                                     cwd=base, timeout=300)
            self.assertIn(f"version {VERSION},", version.stdout)
            (base / "LeanCheckWorktreeWrite.lean").write_text("def lcwWrite : Nat := 1\n")
            (base / "out").mkdir()
            (base / "targets").mkdir()
            for part in ("olean", "ilean"):
                (base / "targets" / part).write_text("ORIGINAL\n")
                (base / "out" / f"W.{part}").symlink_to(base / "targets" / part)
            result = subprocess.run(["lean", "-o", "out/W.olean", "-i", "out/W.ilean",
                                     "LeanCheckWorktreeWrite.lean"], capture_output=True,
                                    text=True, cwd=base, timeout=300)
            self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
            olean, ilean = base / "out/W.olean", base / "out/W.ilean"
            self.assertFalse(olean.is_symlink(), "lean -o kept the link")
            self.assertEqual(olean.read_bytes()[:5], b"olean")
            self.assertEqual((base / "targets/olean").read_text(), "ORIGINAL\n",
                             "lean -o wrote through the link")
            self.assertTrue(ilean.is_symlink(), "lean -i replaced the link")
            self.assertNotEqual((base / "targets/ilean").read_text(), "ORIGINAL\n",
                                "lean -i did not write through the link")
            self.assertEqual(sorted(p.name for p in (base / "out").iterdir()),
                             ["W.ilean", "W.olean"], "lean left a temporary file behind")


if __name__ == "__main__":
    unittest.main()
