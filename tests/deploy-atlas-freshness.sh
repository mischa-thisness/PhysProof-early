#!/bin/bash
# Exercise the actual preflight block without publishing or running Lean.
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
# set -e never fires on a `! cmd` line, so a bare `! grep` asserted nothing.
refute() { if "$@"; then echo "FAIL: unexpectedly true: $*"; exit 1; fi; }
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
python3 - "$ROOT/scripts/deploy-dashboard.sh" "$TMP/preflight.sh" <<'PY'
from pathlib import Path
import sys
source=Path(sys.argv[1]).read_text()
start=source.index('# BEGIN SOURCE ATLAS PREFLIGHT')
end=source.index('# END SOURCE ATLAS PREFLIGHT',start)
Path(sys.argv[2]).write_text(source[start:end])
start=source.index('# BEGIN ATLAS HASH VERIFICATION')
end=source.index('# END ATLAS HASH VERIFICATION',start)
Path(sys.argv[2]).with_name('verify.sh').write_text(source[start:end])
# The v1 Atlas is retired (2026-10-31): its retention step must not come back.
assert 'atlas_legacy_retention' not in source and 'LEGACY ATLAS RETENTION' not in source
assert '/api/atlas/manifest/v2' in source
start=source.index('# BEGIN ATLAS V2 PUBLICATION GATE')
end=source.index('# END ATLAS V2 PUBLICATION GATE',start)
assert start < end < source.index('DEPLOY_RESPONSE=$(curl'), 'complete v2 data must precede the Worker switch'
Path(sys.argv[2]).with_name('publish.sh').write_text(source[start:end])
start=source.index('# BEGIN ATLAS PUBLICATION READBACK')
end=source.index('# END ATLAS PUBLICATION READBACK',start)
assert source.index('LAYER4_OK=true') < start < end < source.index('if [ "$LAYER4_OK" = true ]'), 'the readback gates Layer 4'
Path(sys.argv[2]).with_name('readback.sh').write_text(source[start:end])
PY
mkdir -p "$TMP/project/scripts" "$TMP/project/.proof-atlas" "$TMP/bin"
cat > "$TMP/project/scripts/refresh-dashboard-metrics.sh" <<'SH'
#!/bin/bash
printf 'metrics\n' >> "$AUDIT_TMP/order"
[ "$AUDIT_MODE" != metrics_failed ] || exit 1
printf '{}\n' > "$1"
SH
cat > "$TMP/bin/python3" <<'SH'
#!/bin/bash
case "$1" in
  */build-proof-atlas.py)
    printf 'atlas\n' >> "$AUDIT_TMP/order"
    printf '%s\n' "$*" > "$AUDIT_TMP/call"
    if [ "$AUDIT_MODE" = failed ]; then echo 'stale compiler metadata'; exit 3; fi
    printf '{"hash":"fresh"}' > "$PROJECT_DIR/.proof-atlas/manifest.json"
    ;;
  -c) printf 'fresh\n' ;;
  *) exit 5 ;;
esac
SH
chmod +x "$TMP/bin/python3"
for mode in metrics_failed failed valid; do
  : > "$TMP/order"
  if PATH="$TMP/bin:$PATH" AUDIT_TMP="$TMP" AUDIT_MODE="$mode" PROJECT_DIR="$TMP/project" \
    bash -c 'set -euo pipefail; . "$1"; printf "continued:%s\n" "$EXPECTED_ATLAS_HASH"' _ "$TMP/preflight.sh" > "$TMP/$mode.log" 2>&1; then
    [ "$mode" = valid ] || { echo 'FAIL: stale atlas reached publication'; exit 1; }
  else
    [ "$mode" != valid ] || { cat "$TMP/$mode.log"; exit 1; }
  fi
  [ "$(head -1 "$TMP/order")" = metrics ]
  if [ "$mode" = metrics_failed ]; then
    [ "$(wc -l < "$TMP/order" | tr -d ' ')" = 1 ]
  else
    [ "$(tail -1 "$TMP/order")" = atlas ]
  fi
done
refute grep -q -- '--allow-stale' "$TMP/call"
grep -q 'continued:fresh' "$TMP/valid.log"
echo 'Atlas preflight: stale build blocks publication; valid hash retained; no allow-stale override.'
for actual in fresh old ''; do
  result=$(ATLAS_HASH="$actual" EXPECTED_ATLAS_HASH=fresh bash -c \
    'LAYER4_OK=true; . "$1" >/dev/null; echo "$LAYER4_OK"' _ "$TMP/verify.sh")
  if [ "$actual" = fresh ]; then [ "$result" = true ]; else [ "$result" = false ]; fi
done
echo 'Published atlas: old and missing hashes fail; exact source hash passes.'

# Real publication loop, mocked KV puts: the first new Worker can see only a
# complete v2 manifest. Failure at any stage prevents that Worker switch.
for mode in valid blob_failed manifest_failed missing_manifest legacy; do
  printf 'atlas:bin:new\tatlas.bin.gz\n' > "$TMP/project/.proof-atlas/kv-manifest.txt"
  if [ "$mode" = legacy ]; then key=atlas:manifest; else key=atlas:manifest:v2; fi
  if [ "$mode" != missing_manifest ]; then
    printf '%s\tmanifest.json\n' "$key" >> "$TMP/project/.proof-atlas/kv-manifest.txt"
  fi
  : > "$TMP/order"
  if PATH="$TMP/bin:$PATH" AUDIT_TMP="$TMP" AUDIT_MODE="$mode" ATLAS_DIR="$TMP/project/.proof-atlas" \
    PROJECT_DIR="$TMP/project" ACCOUNT_ID=mock KV_NAMESPACE_ID=mock CF_HEADERS_FILE=mock \
    bash -c 'set -euo pipefail; KV_FAIL=0; kv_put() {
      if { [ "$AUDIT_MODE" = blob_failed ] && [[ "$1" == atlas:bin:* ]]; } ||
         { [ "$AUDIT_MODE" = manifest_failed ] && [ "$1" = atlas:manifest:v2 ]; }; then
        KV_FAIL=$((KV_FAIL+1))
      else echo "$1" >> "$AUDIT_TMP/order"; fi
    }; . "$1"; echo worker >> "$AUDIT_TMP/order"' _ "$TMP/publish.sh" > "$TMP/$mode-publish.log" 2>&1; then
    [ "$mode" = valid ] || exit 1
  else
    [ "$mode" != valid ] || { cat "$TMP/$mode-publish.log"; exit 1; }
  fi
  refute grep -qx 'atlas:manifest' "$TMP/order"
  if [ "$mode" = valid ]; then
    printf 'atlas:bin:new\natlas:manifest:v2\nworker\n' > "$TMP/expected-order"
    cmp "$TMP/expected-order" "$TMP/order"
  else
    refute grep -qx worker "$TMP/order"
    refute grep -qx 'atlas:manifest:v2' "$TMP/order"
  fi
done
echo 'Atlas publication: upload v2 blobs, commit v2 manifest, then switch Worker; every failure blocks Worker; retired v1 manifest never written.'

# Layer 4's complete readback, with the checker replaced by a stub: only exit 0
# keeps Layer 4 green, and a failure prints the receipt's issues. READBACK_EXITS
# lists the stub's exit per call (the last repeats). Like the real checker, it
# refuses an --output that already exists. Every other python3 call (the issue
# printer) is the real one; sleep is stubbed so the retry costs no time.
mkdir -p "$TMP/readback-bin"
cat > "$TMP/readback-bin/python3" <<SH
#!/bin/bash
case "\$1" in
  */check-atlas-publication.py)
    printf '%s\\n' "\$*" >> "\$AUDIT_TMP/readback-call"
    n=\$(wc -l < "\$AUDIT_TMP/readback-call")
    out=\$(printf '%s\\n' "\$@" | sed -n '/^--output\$/{n;p;}')
    [ ! -e "\$out" ] || { echo "cannot write receipt: \$out exists" >&2; exit 2; }
    [ "\$AUDIT_MODE" = no_receipt ] || printf '{"issues":[{"status":"mismatch","asset":"/api/atlas/bin/fresh","message":"binary bytes differ"}]}\\n' > "\$out"
    set -- \${READBACK_EXITS:-0}
    while [ \$# -gt 1 ] && [ "\$n" -gt 1 ]; do shift; n=\$((n - 1)); done
    exit "\$1" ;;
  *) exec $(command -v python3) "\$@" ;;
esac
SH
printf '#!/bin/sh\n' > "$TMP/readback-bin/sleep"
chmod +x "$TMP/readback-bin/python3" "$TMP/readback-bin/sleep"
readback() {  # $1 = READBACK_EXITS, $2 = AUDIT_MODE; prints the block's output and verdict
  rm -f "$TMP/readback-call"
  READBACK_EXITS=$1 PATH="$TMP/readback-bin:$PATH" AUDIT_TMP="$TMP" AUDIT_MODE=$2 TMPDIR="${READBACK_TMPDIR:-$TMP}" \
    PROJECT_DIR="$TMP/project" ATLAS_DIR="$TMP/project/.proof-atlas" DOMAIN=dashboard.invalid bash -c \
    'set -euo pipefail; LAYER4_OK=true; PROBE_COUNT=0; . "$1"; echo "verdict:$LAYER4_OK:$PROBE_COUNT"' _ "$TMP/readback.sh"
}
calls() { wc -l < "$TMP/readback-call" | tr -d ' '; }
for rc in 0 1 2 3; do
  log=$(readback "$rc" readback)
  if [ "$rc" = 0 ]; then
    grep -q 'verdict:true:1' <<< "$log"
  else
    grep -q 'verdict:false:1' <<< "$log"
    grep -q "Atlas readback failed (check-atlas-publication.py exit $rc" <<< "$log"
    grep -q 'mismatch /api/atlas/bin/fresh: binary bytes differ' <<< "$log"
    grep -q "receipt: $TMP/atlas-readback-" <<< "$log"
  fi
  grep -q -- "--expected-dir $TMP/project/.proof-atlas --url https://dashboard.invalid --output " "$TMP/readback-call"
  # Only an unreachable site (exit 3) is read again; content and reference
  # failures would not change on a re-read.
  if [ "$rc" = 3 ]; then [ "$(calls)" = 2 ]; else [ "$(calls)" = 1 ]; fi
done
grep -q 'exit 3, 2 attempts)' <<< "$log"
# An edge flake on the first read: the second attempt, with a receipt path of
# its own, decides.
log=$(readback "3 0" readback)
grep -q 'verdict:true:1' <<< "$log"
grep -q 'Atlas readback matches .proof-atlas' <<< "$log"
[ "$(calls)" = 2 ]
[ "$(sed -n 's/.*--output //p' "$TMP/readback-call" | sort -u | wc -l | tr -d ' ')" = 2 ]
log=$(readback "3 1" readback)
grep -q 'verdict:false:1' <<< "$log"
grep -q 'Atlas readback failed (check-atlas-publication.py exit 1, 2 attempts)' <<< "$log"
# A checker that dies before writing its receipt still fails Layer 4.
log=$(readback 2 no_receipt)
grep -q 'verdict:false' <<< "$log"
refute grep -q 'receipt:' <<< "$log"
# No temp directory for the receipt: the readback cannot run, and that fails
# Layer 4 too.
log=$(READBACK_TMPDIR="$TMP/no-such-dir" readback 0 readback)
grep -q 'verdict:false:1' <<< "$log"
grep -q 'Atlas readback not run (no temp directory for its receipt)' <<< "$log"
[ ! -e "$TMP/readback-call" ]
echo 'Atlas readback: Layer 4 runs the complete checker against .proof-atlas, reads again once when the site was unreachable, and fails on any other non-zero exit.'
