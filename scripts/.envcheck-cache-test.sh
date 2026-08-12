#!/bin/bash
# One-shot verification of the envcheck fingerprint cache (s804).
#
# Runs the test that the s803 test series never actually reached: a real replay
# on a QUIET tree, followed by a synchronous run that must hit the cache.
# Deleted after use — this is a test harness, not a project script.
#
#   phase 1  block (zero CPU) until the in-flight lake build releases its lock
#   phase 2  forced replay -> should cache, and must NOT report a moved tree
#   phase 3  sync `make envcheck` -> must hit cache in well under a second
#   phase 4  --async -> must also hit, from a detached/bare-locale child
#
# Writes .envcheck-cache-test.log and, at the very end, .envcheck-cache-test.done

cd /home/mischa/projects/PhysProof || exit 1
LOG=.envcheck-cache-test.log
DONE=.envcheck-cache-test.done
rm -f "$LOG" "$DONE"
exec >"$LOG" 2>&1

fp() {
    { cat lean-toolchain
      stat -c '%s %Y' .lake/lean4checker/.lake/build/bin/lean4checker
      find .lake/build/lib/lean -name '*.olean' -print0 | LC_ALL=C sort -z \
          | xargs -0 -r cat 2>/dev/null | sha256sum
      find .lake/packages -name '*.olean' -printf '%s %T@ %p\n' | LC_ALL=C sort | sha256sum
    } | sha256sum | cut -c1-16
}

echo "=== PHASE 1: waiting for the lake build to finish ==="
date -Is
flock -w 14400 .lake-build.lock -c true && echo "build lock released" || echo "!! waited 4h, giving up"
sleep 5
date -Is
echo "tree fingerprint now: $(fp)"
echo

echo "=== PHASE 2: forced replay on a quiet tree (expect CLEAN, cached) ==="
date -Is
time bash scripts/envcheck.sh --force
echo "--- .envcheck-result after the replay ---"
cat .envcheck-result 2>/dev/null || echo "(NOT WRITTEN — cache was skipped)"
echo "tree fingerprint now: $(fp)"
echo

echo "=== PHASE 3: sync 'make envcheck' (THE test — must be a sub-second cache hit) ==="
date -Is
time make envcheck
echo

echo "=== PHASE 4: --async from a bare-locale detached child (must also hit) ==="
time env -i PATH=/usr/bin:/bin HOME="$HOME" bash scripts/envcheck.sh --summary --async
echo
echo "=== DONE ==="
date -Is
touch "$DONE"
