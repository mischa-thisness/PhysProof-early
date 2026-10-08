#!/bin/bash
# Sandbox-only curl shim: serves FAKE_HISTORY_FILE for GET /api/history and
# captures POST /api/sync into FAKE_CAPTURE, answering FAKE_SYNC_CODE.
url="" data="" wfmt="" post=0 hdr_stdin=0
while [ $# -gt 0 ]; do
  case "$1" in
    -w) wfmt="$2"; shift ;;
    -d|--data|--data-binary) data="$2"; shift ;;
    -X) [ "$2" = POST ] && post=1; shift ;;
    -H) [ "$2" = "@-" ] && hdr_stdin=1; shift ;;
    --connect-timeout|--max-time|-o) shift ;;
    http*://*) url="$1" ;;
  esac
  shift
done
echo "$url post=$post" >> "$FAKE_CAPTURE/curl.calls"
code=200
case "$url" in
  */api/history) body=$(cat "$FAKE_HISTORY_FILE") ;;
  */api/sync)
    [ "$hdr_stdin" = 1 ] && cat > "$FAKE_CAPTURE/headers.txt"
    [ "${data#@}" != "$data" ] && cp "${data#@}" "$FAKE_CAPTURE/body.json"
    code="${FAKE_SYNC_CODE:-200}"
    body="{\"ok\":true,\"timestamp\":\"${FAKE_SYNC_TS:-2026-10-07T05:00:00.000Z}\"}" ;;
  *) code=404; body='{}' ;;
esac
printf '%s' "$body"
case "$wfmt" in *http_code*) printf '\n%s' "$code" ;; esac
exit 0
