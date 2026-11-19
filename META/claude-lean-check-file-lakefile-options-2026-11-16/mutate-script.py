"""Mutation harness for scripts/lean-check-file.sh: applies each mutant in turn, runs a
test file on it, prints which tests (and subtests) fail, and restores the script.

Run from the repository root:
    python3 META/claude-lean-check-file-lakefile-options-2026-11-16/mutate-script.py [--tests PATH]

--tests defaults to tests/test-lean-check-file.py. M1-M5 are the first round's mutants.
M6-M14 target refusal paths the repair round added tests for; running them against the
first round's test file (see receipt.json) shows those paths were unguarded before.
M15-M17 target what review round 2 added: the precompileModules, precompileLibrary and
srcDir refusals, and the missing-manifest message; they pass the repair round's test file.
"""
import json
import re
import subprocess
import sys

p = 'scripts/lean-check-file.sh'
tests = 'tests/test-lean-check-file.py'
if '--tests' in sys.argv:
    tests = sys.argv[sys.argv.index('--tests') + 1]
orig = open(p).read()
mutants = {
    'M1 weak.-prefixed options dropped (the session-1061 wrapper bug)':
        ('        else:\n            add(name, value)',
         '        elif not name.startswith("weak."):\n            add(name, value)'),
    'M2 bare lake env lean (no lakefile flags)':
        ('env lean "${FLAGS[@]}" "${EXTRA[@]}" "$FILE"', 'env lean "${EXTRA[@]}" "$FILE"'),
    'M3 nested tables not flattened':
        ('            flatten(name, value)', '            pass'),
    'M4 clone guard ignored':
        ('python3 -I - "$ROOT" <<\'PY\' || exit 2', 'python3 -I - "$ROOT" <<\'PY\' || true'),
    'M5 lake runs from the caller cwd, not the project root':
        ('cd "$ROOT" || die "cannot enter $ROOT"', ':'),
    'M6 newline guard removed (a value with a newline splits into two lean arguments)':
        ('    if "\\n" in arg:\n', '    if False:\n'),
    'M7 empty option name accepted (emits -D=1)':
        ('if not isinstance(name, str) or not name:', 'if not isinstance(name, str):'),
    'M8 per-library weakLeanArgs and buildType accepted':
        ('for key in ("leanOptions", "moreLeanArgs", "weakLeanArgs", "buildType"):',
         'for key in ("leanOptions", "moreLeanArgs"):'),
    'M9 scalar leanOptions accepted (silently no options)':
        ('else:\n    die("leanOptions must be a table or an array")', 'else:\n    pass'),
    'M10 unknown command-line option ignored':
        ("-*) die \"unknown option '$1' (pass lean arguments after --)\" ;;", '-*) shift ;;'),
    'M11 failed cd into the root not caught (the pre-repair line; ROOT becomes empty)':
        ('ROOT="$(cd "$ROOT_ARG" && pwd)" || die "cannot enter project root $ROOT_ARG"',
         'ROOT="$(cd "$ROOT_ARG" && pwd)"'),
    'M12 weakLeanArgs/moreLeanArgs type check removed (message-level: still exits 2, by a TypeError)':
        ('    if not isinstance(value, list) or not all(isinstance(v, str) for v in value):\n',
         '    if False:\n'),
    'M13 [[lean_exe]] settings ignored (only [[lean_lib]] checked)':
        ('for kind in ("lean_lib", "lean_exe"):', 'for kind in ("lean_lib",):'),
    'M14 plugins, dynlibs and the precompile settings ignored':
        ("    # Settings that change what lean loads while elaborating: LeanConfig's plugins,\n",
         '    return\n'),
    'M15 precompileModules and precompileLibrary ignored (only precompileImports checked)':
        ('    for key in precompile_keys:\n', '    for key in ("precompileImports",):\n'),
    'M16 srcDir ignored':
        ('    if table.get("srcDir", ".") != ".":\n', '    if False:\n'),
    'M17 missing-manifest message lost (open() traceback, still exit 2 through || exit 2)':
        ('if not os.path.isfile(manifest):\n', 'if False:\n'),
}
results = []
try:
    for name, (a, b) in mutants.items():
        assert orig.count(a) == 1, name
        open(p, 'w').write(orig.replace(a, b))
        r = subprocess.run([sys.executable, tests], capture_output=True, text=True)
        failed = sorted(set(m.strip() for m in re.findall(r'^(?:FAIL|ERROR): (.*)$', r.stderr, re.M)))
        failed = [re.sub(r' \(__main__\.[^)]*\)', '', f) for f in failed]
        results.append({'name': name, 'exit': r.returncode, 'failed': failed,
                        'tail': r.stderr.strip().splitlines()[-1]})
finally:
    open(p, 'w').write(orig)
print(json.dumps({'tests': tests, 'results': results}, indent=1))
