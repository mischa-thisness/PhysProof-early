#!/bin/bash
# Exercise the actual preflight block without publishing or running Lean.
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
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
start=source.index('# BEGIN LEGACY ATLAS RETENTION GATE')
end=source.index('# END LEGACY ATLAS RETENTION GATE',start)
Path(sys.argv[2]).with_name('retain.sh').write_text(source[start:end])
assert end < source.index('DEPLOY_RESPONSE=$(curl'), 'legacy preservation must precede Worker upload'
assert '/api/atlas/manifest/v2' in source
retention_end=end
start=source.index('# BEGIN ATLAS V2 PUBLICATION GATE')
end=source.index('# END ATLAS V2 PUBLICATION GATE',start)
assert retention_end < start < end < source.index('DEPLOY_RESPONSE=$(curl'), 'complete v2 data must precede the Worker switch'
Path(sys.argv[2]).with_name('publish.sh').write_text(source[start:end])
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
  */atlas_legacy_retention.py)
    printf 'retain\n' >> "$AUDIT_TMP/order"
    [ "$AUDIT_MODE" != retention_failed ] || exit 1
    printf '{"status":"preserved"}\n'
    ;;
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
! grep -q -- '--allow-stale' "$TMP/call"
grep -q 'continued:fresh' "$TMP/valid.log"
echo 'Atlas preflight: stale build blocks publication; valid hash retained; no allow-stale override.'
for actual in fresh old ''; do
  result=$(ATLAS_HASH="$actual" EXPECTED_ATLAS_HASH=fresh bash -c \
    'LAYER4_OK=true; . "$1" >/dev/null; echo "$LAYER4_OK"' _ "$TMP/verify.sh")
  if [ "$actual" = fresh ]; then [ "$result" = true ]; else [ "$result" = false ]; fi
done
echo 'Published atlas: old and missing hashes fail; exact source hash passes.'

# Exercise the actual preservation gate with a failing helper: publication
# after the gate must never run. No credentials or network calls are involved.
for mode in valid retention_failed; do
  : > "$TMP/order"
  if PATH="$TMP/bin:$PATH" AUDIT_TMP="$TMP" AUDIT_MODE="$mode" PROJECT_DIR="$TMP/project" \
    ATLAS_DIR="$TMP/project/.proof-atlas" ACCOUNT_ID=mock KV_NAMESPACE_ID=mock CF_HEADERS_FILE=mock \
    bash -c 'set -euo pipefail; . "$1"; echo worker >> "$AUDIT_TMP/order"' _ "$TMP/retain.sh" > "$TMP/$mode-retain.log" 2>&1; then
    [ "$mode" = valid ] || exit 1
    [ "$(tail -1 "$TMP/order")" = worker ]
  else
    [ "$mode" = retention_failed ] || exit 1
    [ "$(cat "$TMP/order")" = retain ]
  fi
done

# Real publication loop, mocked KV puts: the first new Worker can see only a
# complete v2 manifest. Failure at any stage prevents that Worker switch.
for mode in valid retention_failed blob_failed manifest_failed missing_manifest legacy; do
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
    }; . "$1"; . "$2"; echo worker >> "$AUDIT_TMP/order"' _ "$TMP/retain.sh" "$TMP/publish.sh" > "$TMP/$mode-publish.log" 2>&1; then
    [ "$mode" = valid ] || exit 1
  else
    [ "$mode" != valid ] || { cat "$TMP/$mode-publish.log"; exit 1; }
  fi
  ! grep -qx 'atlas:manifest' "$TMP/order"
  if [ "$mode" = valid ]; then
    printf 'retain\natlas:bin:new\natlas:manifest:v2\nworker\n' > "$TMP/expected-order"
    cmp "$TMP/expected-order" "$TMP/order"
  else
    ! grep -qx worker "$TMP/order"
    ! grep -qx 'atlas:manifest:v2' "$TMP/order"
  fi
done
echo 'Atlas compatibility: retain v1, upload v2 blobs, commit v2 manifest, then switch Worker; every failure blocks Worker; v1 manifest never replaced.'
