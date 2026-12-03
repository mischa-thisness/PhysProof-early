#!/usr/bin/env bash
# Exercise the real wrapper with a fake lake; no Lean or network commands run.
set -euo pipefail
REPO=$(cd "$(dirname "$0")/.." && pwd)
BASH_BIN=$(command -v bash)
CASE_DIR=$(mktemp -d "${TMPDIR:-/tmp}/physproof-envcheck-test.XXXXXX")
trap 'rm -rf "$CASE_DIR"' EXIT
mkdir -p "$CASE_DIR/bin" "$CASE_DIR/scripts" \
    "$CASE_DIR/.lake/lean4checker/.lake/build/bin" \
    "$CASE_DIR/.lake/build/lib/lean" "$CASE_DIR/.lake/packages"
cp "$REPO/scripts/envcheck.sh" "$CASE_DIR/scripts/envcheck.sh"
cp "$REPO/scripts/_lean_sources.py" "$CASE_DIR/scripts/_lean_sources.py"
cp "$REPO/scripts/lean4checker-revision" "$CASE_DIR/scripts/lean4checker-revision"
# Force the legacy fallback without letting a real elan probe the fake
# toolchain (which can attempt network access). Bundled mode has its own suite.
printf '#!/usr/bin/env bash\nexit 1\n' > "$CASE_DIR/bin/elan"
chmod +x "$CASE_DIR/bin/elan"
export FIXTURE_CHECKER_REV=$(cat "$CASE_DIR/scripts/lean4checker-revision")
cat > "$CASE_DIR/bin/git" <<'FAKEGIT'
#!/usr/bin/env bash
if [ "${3:-}" = rev-parse ] && [ "${4:-}" = HEAD ]; then
    printf '%s\n' "$FIXTURE_CHECKER_REV"
    exit 0
fi
echo "Unexpected git call in offline fixture: $*" >&2
exit 99
FAKEGIT
chmod +x "$CASE_DIR/bin/git"
printf 'test-toolchain\n' > "$CASE_DIR/lean-toolchain"
cp "$CASE_DIR/lean-toolchain" "$CASE_DIR/.lean4checker-stamp"
touch "$CASE_DIR/.lake/lean4checker/.lake/build/bin/lean4checker"
printf 'initial artifact\n' > "$CASE_DIR/.lake/build/lib/lean/Fixture.olean"
cat > "$CASE_DIR/bin/lake" <<'FAKE'
#!/usr/bin/env bash
set -euo pipefail
printf '%s\n' "$@" > checker-args
printf 'called\n' >> checker-calls
echo 'Found 12 modules to check'
case "${FAKE_MODE:-clean}" in
    clean) exit 0 ;;
    hold)
        python3 - <<'PY' > checker-fd8
import os
try:
    os.fstat(8)
except OSError:
    print("closed")
else:
    print("inherited")
PY
        for ((i = 0; i < 100; i++)); do
            [ ! -e checker-release ] || exit 0
            sleep 0.05
        done
        echo 'error: fixture release timed out'; exit 1 ;;
    error) echo 'lean4checker found a problem in Fixture'; echo 'uncaught exception: fixture failure'; exit 1 ;;
    silent) echo 'fixture process stopped'; exit 3 ;;
    text_error) echo 'error: fixture rejection'; exit 0 ;;
    moved) echo 'changed artifact' >> .lake/build/lib/lean/Fixture.olean; exit 0 ;;
    timeout) exit 124 ;;
    *) exit 99 ;;
esac
FAKE
chmod +x "$CASE_DIR/bin/lake"
export PATH="$CASE_DIR/bin:$PATH"
export ENVCHECK_TIMEOUT=0
unset ENVCHECK_WORKERS
cd "$CASE_DIR"
checks=0
run_expect() {
    local expected=$1
    shift
    local actual=0
    "$BASH_BIN" scripts/envcheck.sh "$@" > report 2>&1 || actual=$?
    if [ "$actual" -ne "$expected" ]; then
        cat report
        echo "FAIL: expected exit $expected, got $actual ($*)" >&2
        exit 1
    fi
    checks=$((checks + 1))
}
classify_expect() {
    python3 - "$REPO/scripts/integrity-summary.py" "$1" <<'PY'
import importlib.util
from pathlib import Path
import sys
spec = importlib.util.spec_from_file_location("integrity_summary", sys.argv[1])
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)
actual = module.classify(Path("report").read_text())
assert actual == sys.argv[2], (actual, Path("report").read_text())
PY
    checks=$((checks + 1))
}
export FAKE_MODE=clean
# A malformed pin fails before replay; an unexpected checkout must attempt
# installation rather than accepting the old binary/toolchain stamp.
printf 'bad-pin\n' > scripts/lean4checker-revision
run_expect 1 --force
grep -q 'invalid lean4checker revision pin' report
printf '%s\n' "$FIXTURE_CHECKER_REV" > scripts/lean4checker-revision
FIXTURE_CHECKER_REV=0000000000000000000000000000000000000000 run_expect 1 --force
grep -q 'Installing lean4checker' report
# Installation is deliberately unavailable in this offline fixture; restore
# the fake executable for the normal cache/replay tests.
mkdir -p .lake/lean4checker/.lake/build/bin
touch .lake/lean4checker/.lake/build/bin/lean4checker
run_expect 0 --force
case "$(uname -s)" in Linux) default_workers=2 ;; *) default_workers=1 ;; esac
grep -q -- "--num-workers=$default_workers" checker-args
grep -q '12 modules' report
run_expect 0
grep -q cached report
[ "$(wc -l < checker-calls | tr -d ' ')" = 1 ]
for artifact in \
    .lake/build/lib/lean/Fixture.olean.private \
    .lake/build/lib/lean/Fixture.olean.server \
    .lake/packages/Dependency.olean \
    .lake/packages/Dependency.olean.private \
    .lake/packages/Dependency.olean.server \
    .lake/lean4checker/.lake/build/bin/lean4checker; do
    before=$(wc -l < checker-calls | tr -d ' ')
    printf 'changed bytes\n' >> "$artifact"
    run_expect 0
    after=$(wc -l < checker-calls | tr -d ' ')
    [ "$after" -eq "$((before + 1))" ]
done
before=$(wc -l < checker-calls | tr -d ' ')
rm .lake/build/lib/lean/Fixture.olean.private
run_expect 0
after=$(wc -l < checker-calls | tr -d ' ')
[ "$after" -eq "$((before + 1))" ]
mkdir linked-package
printf 'linked proof\n' > linked-package/Linked.olean.private
ln -s "$CASE_DIR/linked-package" .lake/packages/linked
ln -s "$CASE_DIR/linked-package" linked-package/cycle
run_expect 0
before=$(wc -l < checker-calls | tr -d ' ')
printf 'changed linked proof\n' >> linked-package/Linked.olean.private
run_expect 0
after=$(wc -l < checker-calls | tr -d ' ')
[ "$after" -eq "$((before + 1))" ]
mv .lake/build/lib/lean held-artifacts
run_expect 1
grep -q 'missing artifact directory' report
mkdir .lake/build/lib/lean
run_expect 1
grep -q 'empty project artifacts' report
rmdir .lake/build/lib/lean
mv held-artifacts .lake/build/lib/lean
ENVCHECK_WORKERS=3 run_expect 0 --force
grep -q -- '--num-workers=3' checker-args
for invalid in 0 -1 nope 1.5; do
    ENVCHECK_WORKERS="$invalid" run_expect 1 --force
    grep -q 'positive integer' report
done

export FAKE_MODE=error
run_expect 1 --force
grep -q 'fixture failure' report
run_expect 1
grep -q cached report
run_expect 0 --summary
grep -q 'FAILED (process exit 1;' report
classify_expect critical
run_expect 1 --async
grep -q cached report
run_expect 0 --summary --async
grep -q 'FAILED (process exit 1;' report
classify_expect critical
run_expect 0 --summary --force

export FAKE_MODE=silent
run_expect 1 --force
grep -q 'fixture process stopped' report
grep -q 'FAILED (process exit 3; 0 diagnosed errors)' report
! grep -q 'ERRORS DETECTED (0' report
run_expect 0 --summary --force
grep -q 'FAILED (process exit 3; 0 diagnosed errors)' report
classify_expect critical
before=$(wc -l < checker-calls | tr -d ' ')
run_expect 0 --summary
grep -q cached report
grep -q 'FAILED (process exit 3; 0 diagnosed errors)' report
classify_expect critical
run_expect 0 --summary --async
grep -q cached report
classify_expect critical
run_expect 1
grep -q cached report
[ "$(wc -l < checker-calls | tr -d ' ')" = "$before" ]
export FAKE_MODE=text_error
run_expect 1 --force

rm -f .envcheck-result
export FAKE_MODE=moved
run_expect 1 --force
grep -q 'NOT a verdict' report
[ ! -f .envcheck-result ]
run_expect 0 --summary --force
grep -q 'NOT a verdict' report
classify_expect warning
[ ! -f .envcheck-result ]

export FAKE_MODE=timeout
run_expect 1 --force
grep -q TIMEOUT report
[ ! -f .envcheck-result ]
run_expect 0 --summary --force
grep -q TIMEOUT report

# A real async cache miss must launch on a PATH with no setsid. Keep the
# wrapper and process boundary real; only the expensive lake replay is fake.
for command in bash cat sed flock python3 rm date grep head sleep nohup stat cut dirname; do
    ln -s "$(command -v "$command")" "$CASE_DIR/bin/$command"
done
export PATH="$CASE_DIR/bin"
if command -v setsid >/dev/null 2>&1; then
    echo 'FAIL: async fixture unexpectedly provides setsid' >&2
    exit 1
fi
wait_for_replay() {
    python3 - "$1" <<'PY'
from pathlib import Path
import sys
import time
expected = int(sys.argv[1])
deadline = time.monotonic() + 5
while time.monotonic() < deadline:
    calls = Path("checker-calls").read_text().count("called\n")
    result = Path(".envcheck-result")
    if calls == expected and result.exists() and not Path(".envcheck.pid").exists():
        break
    time.sleep(0.05)
else:
    print("FAIL: async replay did not complete", file=sys.stderr)
    for path in [Path("report"), Path(".envcheck.log")]:
        if path.is_file():
            print(path.read_text(), file=sys.stderr)
    sys.exit(1)
PY
}
call_count() {
    python3 -c 'from pathlib import Path; print(Path("checker-calls").read_text().count("called\n"))'
}
export FAKE_MODE=clean
before=$(call_count)
run_expect 0 --async
wait_for_replay "$((before + 1))"
grep -q 'CLEAN (12 modules verified)' .envcheck-result
grep -q 'CLEAN' .envcheck.log

# A cache hit must not launch; --force must reach the detached child and
# really replay identical artifacts instead of returning that same cache.
before=$(call_count)
run_expect 0 --async
grep -q cached report
[ "$(call_count)" -eq "$before" ]
run_expect 0 --async --force
wait_for_replay "$((before + 1))"

# Hold a session-loop-style fd open while launching. The child must not
# inherit it, and an in-flight replay must remain distinguishable from CLEAN.
export FAKE_MODE=hold
before=$(call_count)
run_expect 0 --async --force 8>session-loop-lock
python3 - <<'PY'
from pathlib import Path
import time
deadline = time.monotonic() + 5
while (not Path("checker-fd8").exists() or not Path("checker-fd8").read_text().strip()) and time.monotonic() < deadline:
    time.sleep(0.05)
assert Path("checker-fd8").read_text().strip() == "closed", "child inherited fd 8"
PY
run_expect 0 --async --force
grep -q 'IN PROGRESS' report
[ "$(call_count)" -eq "$((before + 1))" ]
: > checker-release
wait_for_replay "$((before + 1))"

# Retain actual child diagnostics, not only a count from --summary.
export FAKE_MODE=error
before=$(call_count)
run_expect 0 --async --force
wait_for_replay "$((before + 1))"
grep -q 'fixture failure' .envcheck.log

# Missing child interpreter is a launch failure, never a successful STARTED
# status. The already-running parent uses its captured absolute bash path.
rm "$CASE_DIR/bin/bash"
before=$(call_count)
run_expect 1 --async --force
grep -q 'LAUNCH FAILED' report
if grep -q 'STARTED IN BACKGROUND' report; then
    echo 'FAIL: failed launch reported STARTED' >&2
    exit 1
fi
[ "$(call_count)" -eq "$before" ]
grep -q 'bash' .envcheck.log
printf 'envcheck wrapper: %s checks passed (fake checker only)\n' "$checks"
