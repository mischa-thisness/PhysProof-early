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
! grep -q -- '--allow-stale' "$TMP/call"
grep -q 'continued:fresh' "$TMP/valid.log"
echo 'Atlas preflight: stale build blocks publication; valid hash retained; no allow-stale override.'
for actual in fresh old ''; do
  result=$(ATLAS_HASH="$actual" EXPECTED_ATLAS_HASH=fresh bash -c \
    'LAYER4_OK=true; . "$1" >/dev/null; echo "$LAYER4_OK"' _ "$TMP/verify.sh")
  if [ "$actual" = fresh ]; then [ "$result" = true ]; else [ "$result" = false ]; fi
done
echo 'Published atlas: old and missing hashes fail; exact source hash passes.'
