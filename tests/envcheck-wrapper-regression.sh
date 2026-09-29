#!/usr/bin/env bash
# Exercise the real wrapper with a fake lake; no Lean or network commands run.
set -euo pipefail
REPO=$(cd "$(dirname "$0")/.." && pwd)
CASE_DIR=$(mktemp -d "${TMPDIR:-/tmp}/physproof-envcheck-test.XXXXXX")
trap 'rm -rf "$CASE_DIR"' EXIT
mkdir -p "$CASE_DIR/bin" "$CASE_DIR/scripts" \
    "$CASE_DIR/.lake/lean4checker/.lake/build/bin" \
    "$CASE_DIR/.lake/build/lib/lean" "$CASE_DIR/.lake/packages"
cp "$REPO/scripts/envcheck.sh" "$CASE_DIR/scripts/envcheck.sh"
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
    bash scripts/envcheck.sh "$@" > report 2>&1 || actual=$?
    if [ "$actual" -ne "$expected" ]; then
        cat report
        echo "FAIL: expected exit $expected, got $actual ($*)" >&2
        exit 1
    fi
    checks=$((checks + 1))
}
export FAKE_MODE=clean
run_expect 0 --force
grep -q -- '--num-workers=1' checker-args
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
ENVCHECK_WORKERS=2 run_expect 0 --force
grep -q -- '--num-workers=2' checker-args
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
grep -q 'ERRORS detected' report
run_expect 1 --async
grep -q cached report
run_expect 0 --summary --async
grep -q 'ERRORS detected' report
run_expect 0 --summary --force

export FAKE_MODE=silent
run_expect 1 --force
grep -q 'fixture process stopped' report
export FAKE_MODE=text_error
run_expect 1 --force

rm -f .envcheck-result
export FAKE_MODE=moved
run_expect 1 --force
grep -q 'NOT a verdict' report
[ ! -f .envcheck-result ]
run_expect 0 --summary --force
grep -q 'NOT a verdict' report
[ ! -f .envcheck-result ]

export FAKE_MODE=timeout
run_expect 1 --force
grep -q TIMEOUT report
[ ! -f .envcheck-result ]
run_expect 0 --summary --force
grep -q TIMEOUT report
printf 'envcheck wrapper: %s checks passed (fake checker only)\n' "$checks"
