#!/bin/bash
# deploy-dashboard.sh — Deploy the dashboard worker to Cloudflare
#
# Auth (audit 2026-06-10): prefers a SCOPED API token (CF_API_TOKEN →
# Authorization: Bearer; needs only Workers Scripts:Edit + Workers KV
# Storage:Edit on this account). The account-wide Global API Key is NOT
# accepted (SEC-7, audit 2026-11): a CF_API_KEY in the environment is ignored.
# Credentials are passed via temp file (not CLI args) to avoid `ps aux` exposure.
#
# Exit codes: 0 = deployed + verified; 1 = pre-deploy gate / deploy failure;
#             2 = deployed but post-deploy verification FAILED (site may be
#                 broken, or only its data failed to publish; the verdict line
#                 says which — callers like retry_cmd / loop_publish must see
#                 this).
#
# Usage: ./scripts/deploy-dashboard.sh
#        make deploy

set -euo pipefail

for _deploy_arg in "$@"; do
    case "$_deploy_arg" in
        --force|--force-refresh)
            export FORCE_METRICS_REFRESH=1
            ;;
        *)
            echo "Usage: deploy-dashboard.sh [--force-refresh]" >&2
            exit 2
            ;;
    esac
done

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
WORKER_FILE="$PROJECT_DIR/dashboard/dist/index.js"

# The credential-resolution help below offers ".env" as an option, so read it
# here — but only the keys this script uses, parsed without executing the file
# and without exporting them (SEC-4, audit 2026-11). `set -a; . .env` used to
# hand every secret in .env (session cookies, HA_TOKEN, the sync key, API
# tokens) to npm, esbuild, wrangler and the Python generators below. Children
# that need a value read it themselves (push-dashboard.sh,
# build-search-index.py) or get it passed explicitly.
. "$SCRIPT_DIR/_dotenv.sh"
dotenv_load "$PROJECT_DIR/.env" \
    CF_ACCOUNT_ID CF_KV_NAMESPACE_ID CF_API_TOKEN CF_ANALYTICS_TOKEN \
    CF_UPLOAD_CURL_EXTRA OP_CF_ITEM PHYSPROOF_CRED_FILE PHYSPROOF_DASH_URL \
    PHYSPROOF_EXTRA_WORKERS PHYSPROOF_SMOKE_PORT

# Account and KV namespace ids: CF_ACCOUNT_ID / CF_KV_NAMESPACE_ID override;
# otherwise dashboard/wrangler.toml, which local `wrangler dev` needs anyway,
# is the single place they are written (SEC-21, audit 2026-11).
wrangler_toml_value() {
    sed -n -E "s/^[[:space:]]*$1[[:space:]]*=[[:space:]]*\"([^\"]*)\".*/\\1/p" \
        "$PROJECT_DIR/dashboard/wrangler.toml" 2>/dev/null | head -n 1 || true
}
ACCOUNT_ID="${CF_ACCOUNT_ID:-$(wrangler_toml_value account_id)}"
KV_NAMESPACE_ID="${CF_KV_NAMESPACE_ID:-$(wrangler_toml_value id)}"
if ! [[ "$ACCOUNT_ID" =~ ^[0-9a-f]{32}$ && "$KV_NAMESPACE_ID" =~ ^[0-9a-f]{32}$ ]]; then
    echo "  ❌ ABORT: no valid Cloudflare account or KV namespace id (set CF_ACCOUNT_ID /"
    echo "     CF_KV_NAMESPACE_ID, or check account_id and [[kv_namespaces]] id in dashboard/wrangler.toml)"
    exit 1
fi
WORKER_NAME="physproof-dash"
DOMAIN="physproof.thisness.us"

# ── Pre-build guard: esbuild config ──
# Session 163: minify:false caused blank page. Check before building.
if grep -q '^\s*minify.*false' "$PROJECT_DIR/dashboard/esbuild.config.mjs" 2>/dev/null; then
    echo "  ❌ ABORT: esbuild.config.mjs has minify:false — this WILL cause a blank page"
    echo "  Fix: set minify: true, then re-run: make deploy"
    exit 1
fi
# The esbuild config honours SKIP_PREBUILD=1 for local iteration only: it skips
# the paper regeneration and the exact-hash gates that fail the build closed
# when a published edition is stale. A deploy must never run with it set.
if [ "${SKIP_PREBUILD:-}" = "1" ]; then
    echo "  ❌ ABORT: SKIP_PREBUILD=1 is set — the prebuild regeneration and hash gates would be skipped"
    echo "  Fix: unset SKIP_PREBUILD, then re-run: make deploy"
    exit 1
fi

# BEGIN WORKER ORDERING CHECK (2026-10-11)
# The Worker upload below replaces the live dashboard code, and push-dashboard's
# ordering guard (s920 P2) used to run only for the data sync, after that
# upload. A deploy from a checkout behind the live revision (a main checkout
# that has not pulled, or main while the site runs an unmerged branch, as it
# did on 2026-10-10 with Codex's e32458f17) swapped in older code first and
# only then had its data push refused. Ask the same guard before any work,
# again just before the first upload (the Atlas KV writes), and once more just
# before the Worker upload. The guard reads the live revision from the
# last data sync (/api/history); the Worker upload records none, so another
# checkout's deploy that has uploaded but not yet synced is invisible to it.
# Closing that gap needs a shared publish lock or a revision stamped into the
# Worker (coordination proposal, P4). An unreadable live revision (exit 3) is
# not a refusal: a broken live Worker must not block the deploy that repairs
# it, and the data sync's own check before its POST still fails closed.
# $2, when given, replaces "Nothing was uploaded." in the refusal: a check that
# runs after an upload must say what that upload already changed.
worker_ordering_check() {
    local rc=0
    (cd "$PROJECT_DIR" && DASHBOARD_ORDER_CHECK_ONLY=1 REQUIRE_DASHBOARD_SYNC=1 \
        PHYSPROOF_DASH_URL="${PHYSPROOF_DASH_URL:-https://${DOMAIN}}" \
        bash "$PROJECT_DIR/scripts/push-dashboard.sh") || rc=$?
    case "$rc" in
        0) ;;
        3) echo "  ⚠ ($1) the live revision could not be read (is the live Worker down?); deploying anyway." ;;
        *) echo "  ❌ ABORT ($1): the live dashboard is not at HEAD or an ancestor of HEAD, so this deploy would replace newer live code. ${2:-Nothing was uploaded.}"
           exit 1 ;;
    esac
}
# END WORKER ORDERING CHECK
echo "-> Ordering check (live revision vs HEAD)..."
worker_ordering_check "before the build"

# BEGIN SOURCE ATLAS PREFLIGHT
# Validate compiler freshness and the paired axiom census before publishing
# any code. A previous atlas is not evidence for the current Lean checkout.
ATLAS_DIR="$PROJECT_DIR/.proof-atlas"
ATLAS_METRICS_FILE=$(umask 077 && mktemp /tmp/atlas-metrics-XXXXXX)
# Refresh by default. The --if-needed receipt digest is still incomplete after
# 0ad96ea57 (review 2026-11-13): .unused-hypothesis-report.json,
# .mathlib-contributions.json and dashboard/src/html/papers.js are outside it,
# the produced stores are checked for existence only, and the digest is taken
# after the generators run. A receipt hit could therefore ship stale metrics.
# Opt in with METRICS_REFRESH_IF_NEEDED=1 until those are closed.
ATLAS_REFRESH_FLAG="--force-refresh"
if [ "${METRICS_REFRESH_IF_NEEDED:-0}" = "1" ] && [ "${FORCE_METRICS_REFRESH:-0}" != "1" ]; then
    ATLAS_REFRESH_FLAG="--if-needed"
fi
if ! bash "$PROJECT_DIR/scripts/refresh-dashboard-metrics.sh" "$ATLAS_METRICS_FILE" "$ATLAS_REFRESH_FLAG"; then
    rm -f "$ATLAS_METRICS_FILE"
    echo "  ❌ Source metrics refresh failed — aborting before atlas construction."
    exit 1
fi
rm -f "$ATLAS_METRICS_FILE"
echo "-> Checking source-backed Proof Atlas..."
ATLAS_BUILD_LOG=$(umask 077 && mktemp /tmp/atlas-build-XXXXXX)
if ! python3 "$PROJECT_DIR/scripts/build-proof-atlas.py" --out "$ATLAS_DIR" --summary >"$ATLAS_BUILD_LOG" 2>&1; then
    echo "  ❌ Atlas preflight failed — build current Lean source before deploying."
    tail -8 "$ATLAS_BUILD_LOG"
    rm -f "$ATLAS_BUILD_LOG"
    exit 1
fi
EXPECTED_ATLAS_HASH=$(python3 -c 'import json,sys; m=json.load(open(sys.argv[1])); assert m.get("hash"); print(m["hash"])' "$ATLAS_DIR/manifest.json" || { rm -f "$ATLAS_BUILD_LOG"; exit 1; })
tail -3 "$ATLAS_BUILD_LOG"
rm -f "$ATLAS_BUILD_LOG"
# END SOURCE ATLAS PREFLIGHT

# ── Regenerate paper bundles ──
# dashboard/src/index.js imports the build-time paper/essay assets that only
# scripts/bundle-*.js regenerate; `npm run build` bundles whatever stale
# src/assets/*.js exist (recurring s612/s613 gotcha — Papers/ edits shipped
# stale unless the author remembered the matching bundler). Each bundler is
# idempotent ("Safe to re-run"), so regenerating on every deploy is free.
echo "-> Regenerating paper bundles..."
BUNDLE_COUNT=0
for bundler in "$PROJECT_DIR"/scripts/bundle-*.js; do
    [ -e "$bundler" ] || continue  # glob may match nothing
    if ! node "$bundler"; then
        echo "  ❌ Paper bundler FAILED: scripts/$(basename "$bundler") — aborting deploy"
        exit 1
    fi
    BUNDLE_COUNT=$((BUNDLE_COUNT + 1))
done
echo "   $BUNDLE_COUNT paper bundles regenerated"

# ── Build ──
echo "-> Building dashboard..."
# The build and the local `wrangler dev` below run third-party npm and Python
# code: strip this project's secret variables from their environment even when
# the calling shell exported them.
SECRET_ENV_SCRUB=(-u CF_API_TOKEN -u CF_API_KEY -u CF_ANALYTICS_TOKEN -u PHYSPROOF_SYNC_KEY
                  -u HA_TOKEN -u HYPOTHESIS_API_TOKEN -u AXLE_API_KEY
                  -u CLOUDFLARE_API_TOKEN -u CLOUDFLARE_API_KEY)
(cd "$PROJECT_DIR/dashboard" && env "${SECRET_ENV_SCRUB[@]}" npm run build)

if [ ! -f "$WORKER_FILE" ]; then
    echo "  Build failed: $WORKER_FILE not found"
    exit 1
fi

# Optional exact-source glossary gate. Run after the normal generators/build,
# before credentials or any Worker/data upload. An empty value is an error,
# not an opt-out. No SKIP_* flag bypasses an explicitly requested review gate.
if [ "${PHYSPROOF_GLOSSARY_STRATEGY_SHA256+x}" = x ]; then
    echo "-> Checking reviewed glossary publication inputs..."
    if ! python3 "$PROJECT_DIR/scripts/check-glossary-publication.py"; then
        echo "  ❌ Reviewed glossary publication gate FAILED — nothing uploaded."
        exit 1
    fi
fi

# ── Pre-deploy validation ──
# Two-layer pre-deploy gate:
#   Layer 1: Static JS validation (syntax, brace balance, escaping bugs)
#   Layer 2: Worker startup test (wrangler dev serves valid HTML)
#
# Layer 1 catches the class of bugs that caused blank-page incidents:
# - Session 151: \u0027 in single-quoted strings (esbuild converts to literal ')
# - Session 152: // === separator + function on separate lines (esbuild strips
#   newline, concatenating comment with declaration, commenting out the function)
# - Unclosed functions (brace imbalance), broken regex escapes
# These are invisible to wrangler dev because local KV serves a different page.

echo "-> Pre-deploy JS validation..."
if ! node "$PROJECT_DIR/scripts/validate-dashboard-js.js" "$WORKER_FILE"; then
    echo "  ❌ JS validation FAILED — aborting deploy"
    echo "  Fix the issue, then re-run: make deploy"
    exit 1
fi

# Layer 1.5 (s611): narrative-overclaim gate. A node narrative that asserts
# something is proved when the file still carries open sorrys/axioms would
# publish a FALSE proof-status claim to the live dashboard. Block it the way
# bound-widening blocks a commit. Only genuine OVERCLAIMS are fatal here —
# coverage gaps and pessimistic/stale underclaims are non-blocking. The audit
# fails open if .sorry-db is absent, so it never blocks a clean repo spuriously.
if [ "${SKIP_NARRATIVE_GATE:-}" = "1" ]; then
    echo "-> Pre-deploy narrative gate SKIPPED (SKIP_NARRATIVE_GATE=1)"
elif command -v python3 >/dev/null 2>&1; then
    echo "-> Pre-deploy narrative-overclaim gate..."
    if ! python3 "$PROJECT_DIR/scripts/narrative-audit.py" --gate; then
        echo "  ❌ Narrative OVERCLAIM — a node's narrative hides real sorrys/axioms."
        echo "  Fix it (make narrative-audit), or override with SKIP_NARRATIVE_GATE=1 make deploy"
        exit 1
    fi
fi

echo "-> Pre-deploy Worker startup test..."

# Allow concurrent local projects to keep their dev servers; the smoke test
# must reach the Worker launched here, not an unrelated service on port 8788.
SMOKE_PORT="${PHYSPROOF_SMOKE_PORT:-8788}"

# One EXIT trap for the rest of the deploy, set before the first thing it
# cleans up. A later `trap ... EXIT` replaces an earlier one, so the temp files
# made further down are named here instead of installing traps of their own.
# It also stops wrangler dev: a deploy that died mid-test (a signal, or an
# unguarded command under set -e) used to leave it running on the smoke port.
SMOKE_WRANGLER_PID=""
CF_HEADERS_FILE=""
PROBE_BODY=""
WORKER_METADATA_DIR=""
deploy_cleanup() {
    if [ -n "$SMOKE_WRANGLER_PID" ]; then kill "$SMOKE_WRANGLER_PID" 2>/dev/null || true; fi
    if [ -n "$CF_HEADERS_FILE" ]; then rm -f "$CF_HEADERS_FILE"; fi
    if [ -n "$PROBE_BODY" ]; then rm -f "$PROBE_BODY"; fi
    if [ -n "$WORKER_METADATA_DIR" ]; then
        local metadata_target_dir
        for metadata_target_dir in "$WORKER_METADATA_DIR"/*; do
            [ -d "$metadata_target_dir" ] || continue
            rm -f "$metadata_target_dir/settings.json" "$metadata_target_dir/service.json" "$metadata_target_dir/metadata.json"
            rmdir "$metadata_target_dir" 2>/dev/null || true
        done
        rmdir "$WORKER_METADATA_DIR" 2>/dev/null || true
    fi
}
trap deploy_cleanup EXIT

SMOKE_OK=true
SMOKE_READY=false

# The port must be free before wrangler starts. wrangler dev exits at once when
# it cannot bind, and the checks below would then pass against whatever holds
# the port: another PhysProof wrangler dev (a second worktree or seat,
# tests/dashboard-smoke.js, an orphan) serves the same shell (review
# 2026-10-31). Only "connection refused" (curl exit 7) means the port is free;
# a server that accepts and never answers holds it too.
SMOKE_PORT_PROBE=0
curl -s -o /dev/null --max-time 5 "http://localhost:$SMOKE_PORT/" 2>/dev/null || SMOKE_PORT_PROBE=$?
if [ "$SMOKE_PORT_PROBE" -ne 7 ]; then
    echo "  ❌ FAIL: port $SMOKE_PORT is already in use (curl exit $SMOKE_PORT_PROBE), so the test would not reach this build"
    echo "     Stop the server holding it, or set PHYSPROOF_SMOKE_PORT to a free port."
    SMOKE_OK=false
else
    cd "$PROJECT_DIR/dashboard"
    # --config is mandatory: wrangler 4.x walks up the tree and would otherwise
    # pick up /home/mischa/projects/PhysProof/wrangler.papers.jsonc (the Papers/
    # Pages artifact config) instead of dashboard/wrangler.toml, resulting in a
    # 215-file asset-only worker with no KV binding that 404s all routes.
    env ${SECRET_ENV_SCRUB[@]+"${SECRET_ENV_SCRUB[@]}"} npx wrangler dev --config ./wrangler.toml --port "$SMOKE_PORT" 2>/dev/null &
    SMOKE_WRANGLER_PID=$!
    cd "$PROJECT_DIR"

    # Wait for server (max 30s)
    for i in $(seq 1 60); do
        if curl -sf "http://localhost:$SMOKE_PORT/" >/dev/null 2>&1; then
            SMOKE_READY=true
            break
        fi
        sleep 0.5
    done
    if [ "$SMOKE_READY" = false ]; then
        echo "  ❌ FAIL: Worker did not start within 30s"
        SMOKE_OK=false
    fi
fi

if [ "$SMOKE_READY" = true ]; then
    # --max-time is load-bearing, not decoration: a wedged `wrangler dev`
    # accepts the connection and then never answers, so a curl without a
    # deadline blocks the whole deploy forever instead of failing the gate.
    # Observed 2026-09-07: two deploys hung here for 10+ minutes each, after
    # the server had already served one slow 200. A gate that can hang is a
    # gate that cannot report.
    SMOKE_HTML=$(curl -sf --max-time 60 "http://localhost:$SMOKE_PORT/" 2>/dev/null || echo "")
    SMOKE_LEN=${#SMOKE_HTML}

    # Must return substantial HTML
    if [ "$SMOKE_LEN" -lt 1000 ]; then
        echo "  ❌ FAIL: Worker returned too little content ($SMOKE_LEN bytes)"
        SMOKE_OK=false
    fi

    # Use bash [[ *glob* ]] instead of `echo | grep -q` for these checks.
    # Rationale: set -o pipefail (top of this script) + grep -q on a 1.3 MB
    # body causes grep to close stdin early on match, which SIGPIPEs echo,
    # which pipefail then propagates as a non-zero pipeline exit — flipping
    # `if !` into the "fail" branch even though the content matched.
    # Bash glob match is single-process, so no pipefail interaction.
    shopt -s nocasematch
    if [[ "$SMOKE_HTML" != *"<!DOCTYPE html>"* ]]; then
        echo "  ❌ FAIL: Response missing <!DOCTYPE html>"
        SMOKE_OK=false
    fi
    if [[ "$SMOKE_HTML" != *"<title>"* ]]; then
        echo "  ❌ FAIL: Response missing <title> tag"
        SMOKE_OK=false
    fi
    if [[ "$SMOKE_HTML" == *"internal server error"* ]] \
        || [[ "$SMOKE_HTML" == *"worker threw exception"* ]] \
        || [[ "$SMOKE_HTML" == *"ReferenceError"* ]] \
        || [[ "$SMOKE_HTML" == *"SyntaxError"* ]]; then
        echo "  ❌ FAIL: Worker returned an error response"
        SMOKE_OK=false
    fi
    shopt -u nocasematch

    # The Proof Atlas standalone page rides on the same Worker (a second esbuild
    # stage inlines its script; dashboard/src/atlas/serve.js). A missing route
    # or a broken atlas shell must fail here, not after the deploy.
    ATLAS_HTML_SMOKE=$(curl -sf --max-time 60 "http://localhost:$SMOKE_PORT/atlas" 2>/dev/null || echo "")
    if [[ "$ATLAS_HTML_SMOKE" != *"<!DOCTYPE html>"* ]] || [[ "$ATLAS_HTML_SMOKE" != *"/atlas/atlas."* ]]; then
        echo "  ❌ FAIL: /atlas did not return the Proof Atlas shell (${#ATLAS_HTML_SMOKE} bytes)"
        SMOKE_OK=false
    fi

    # The PhysProof-Argon 3D client rides on the same Worker too (the /argon
    # shell plus the /argon.js bundle, dashboard/src/argon/). A missing route
    # or an empty bundle must fail here, not after the deploy.
    ARGON_HTML_SMOKE=$(curl -sf --max-time 60 "http://localhost:$SMOKE_PORT/argon" 2>/dev/null || echo "")
    if [[ "$ARGON_HTML_SMOKE" != *"<!DOCTYPE html>"* ]] || [[ "$ARGON_HTML_SMOKE" != *"/argon.js"* ]]; then
        echo "  ❌ FAIL: /argon did not return the Argon shell (${#ARGON_HTML_SMOKE} bytes)"
        SMOKE_OK=false
    fi
    # `|| ARGON_JS_BYTES=0` is load-bearing: under set -e and pipefail a failed
    # fetch would otherwise end the deploy with curl's exit code and no FAIL line.
    ARGON_JS_BYTES=$(curl -sf --max-time 60 "http://localhost:$SMOKE_PORT/argon.js" 2>/dev/null | wc -c) || ARGON_JS_BYTES=0
    if [ "${ARGON_JS_BYTES:-0}" -lt 100000 ]; then
        echo "  ❌ FAIL: /argon.js returned ${ARGON_JS_BYTES:-0} bytes (expected the Argon client bundle)"
        SMOKE_OK=false
    fi
fi

# Tear down. Neither status may end the deploy under set -e (that skipped the
# SKIP_PREDEPLOY_SMOKE branch below). kill fails when wrangler has already
# exited; if the checks above ran all the same, something else answered them
# (a server that took the port after the probe), so the test fails. wait
# returns wrangler's own status, 143 when SIGTERM ends it.
if [ -n "$SMOKE_WRANGLER_PID" ]; then
    if ! kill "$SMOKE_WRANGLER_PID" 2>/dev/null && [ "$SMOKE_READY" = true ]; then
        echo "  ❌ FAIL: wrangler dev exited during the test, so what answered on port $SMOKE_PORT may not have been this build"
        SMOKE_OK=false
    fi
    wait "$SMOKE_WRANGLER_PID" 2>/dev/null || true
    SMOKE_WRANGLER_PID=""  # reaped: the EXIT trap must not signal a reused PID
fi

if [ "$SMOKE_OK" = true ]; then
    echo "  ✅ Pre-deploy checks passed (JS valid, Worker started, ${SMOKE_LEN:-0}B HTML)"
elif [ "${SKIP_PREDEPLOY_SMOKE:-0}" = "1" ]; then
    echo "  ⚠️  Pre-deploy smoke test FAILED, but SKIP_PREDEPLOY_SMOKE=1 — continuing."
    echo "     Relying on post-deploy production verification (Layers 1/2/3 below)."
else
    echo "  ❌ Pre-deploy smoke test FAILED — aborting deploy"
    echo "  Fix the issue, then re-run: make deploy"
    echo "  To bypass (post-deploy verification still runs): SKIP_PREDEPLOY_SMOKE=1 make deploy"
    exit 1
fi

# ── Resolve Cloudflare credentials ──
#
# Preferred credential: a SCOPED API token (CF_API_TOKEN) — Workers
# Scripts:Edit + Workers KV Storage:Edit limited to this account — used as
# `Authorization: Bearer`. It is the ONLY credential accepted. The legacy
# Global API Key (X-Auth-Email/X-Auth-Key) was deprecated by the 2026-06-10
# audit and removed by the 2026-11 audit (SEC-7): it grants full account
# control (DNS, tunnels, billing), cannot be scoped, and an unattended loop
# deploy must not hold it.
#
# Four-layer lookup per credential. Layers 1-3 are ALL non-interactive, so an
# unattended deploy never blocks on a human; layer 4 is the last resort.
#
#   1. env var (set in .env or current shell)
#   2. credentials file ($PHYSPROOF_CRED_FILE, default ~/.config/physproof/deploy.env)
#   3. system keyring via `secret-tool` (libsecret / kwallet / gnome-keyring)
#   4. 1Password `op` CLI — REQUIRES prior `op signin` (INTERACTIVE)
#
# Why layer 2 exists (s820): the keyring was the only non-interactive source,
# and it is not in fact session-independent — `secret-tool` needs a running
# keyring daemon reachable over DBUS_SESSION_BUS_ADDRESS *and* an unlocked
# wallet. A deploy from cron, from a systemd unit, from a detached autonomous
# loop started before desktop login, or immediately after a reboot therefore
# fell through to layer 4 and blocked on a prompt nobody was present to
# answer. A plain 0600 file has none of those dependencies: no daemon, no
# bus, no desktop session, no vault. It also works inside agent worktrees,
# which do not carry the repo's .env.
#
# The file holds the SCOPED token only.
#
# Each layer checks the scoped token only. On a
# successful `op` fetch we cache into BOTH the keyring and the file, so the
# next deploy resolves at layer 2. If a credential is ever rotated, the cached
# copies go stale, the API call fails, and the script falls back to `op`.
#
# To wipe the caches manually:
#   rm -f ~/.config/physproof/deploy.env
#   secret-tool clear service physproof-deploy key cf_api_token
#   secret-tool clear service physproof-deploy key cf_api_key   # legacy cache
#   secret-tool clear service physproof-deploy key cf_analytics_token
CF_API_TOKEN="${CF_API_TOKEN:-}"
if [ -n "${CF_API_KEY:-}" ]; then
    echo "  ⚠ CF_API_KEY (Global API Key) is set but no longer accepted — ignoring it. Provide a scoped CF_API_TOKEN."
fi
unset CF_API_KEY
CF_ANALYTICS_TOKEN="${CF_ANALYTICS_TOKEN:-}"
CRED_SOURCE=""
CRED_FILE="${PHYSPROOF_CRED_FILE:-$HOME/.config/physproof/deploy.env}"

# Layer 1: env var (set in .env or shell)
if [ -n "$CF_API_TOKEN" ]; then
    CRED_SOURCE="env (scoped token)"
fi

# Layer 2: credentials file. Values are extracted key-by-key rather than the
# file being `source`d, so a stray line can never execute code in the deploy
# shell. Every branch is written as an explicit if/fi: under `set -e` a bare
# `[ -z "$X" ] && X=...` aborts the script the moment the test is false.
cred_file_get() {
    [ -f "$CRED_FILE" ] || return 0
    grep -m1 -E "^$1=" "$CRED_FILE" 2>/dev/null | cut -d= -f2- || true
}
if [ -f "$CRED_FILE" ]; then
    CRED_FILE_PERMS=$(stat -c '%a' "$CRED_FILE" 2>/dev/null || stat -f '%Lp' "$CRED_FILE" 2>/dev/null || echo "")  # GNU, then BSD (s902)
    case "$CRED_FILE_PERMS" in
        600|400) ;;
        *) echo "  ⚠ $CRED_FILE is mode ${CRED_FILE_PERMS:-unknown} — expected 600. Fix: chmod 600 $CRED_FILE" ;;
    esac
    if [ -z "$CF_API_TOKEN" ];       then CF_API_TOKEN=$(cred_file_get CF_API_TOKEN); fi
    if [ -z "$CF_ANALYTICS_TOKEN" ]; then CF_ANALYTICS_TOKEN=$(cred_file_get CF_ANALYTICS_TOKEN); fi
    if [ -z "$CRED_SOURCE" ]; then
        if [ -n "$CF_API_TOKEN" ]; then
            CRED_SOURCE="cred file (scoped token)"
        fi
    fi
fi

# Layer 3: system keyring (libsecret) — scoped token first.
# `timeout -s KILL 5` is load-bearing: on a LOCKED keyring `secret-tool` blocks
# on the libsecret unlock prompt indefinitely (2026-06-15: a deploy hung 32 min
# here in a headless context with no GUI to answer the prompt). The 2>/dev/null
# || true was written assuming a fast failure; the timeout makes that true so a
# locked/absent keyring falls through to the 1Password layer in ~5 s.
if [ -z "$CRED_SOURCE" ] && command -v secret-tool >/dev/null 2>&1; then
    CF_API_TOKEN=$(timeout -s KILL 5 secret-tool lookup service physproof-deploy key cf_api_token 2>/dev/null || true)
    if [ -n "$CF_API_TOKEN" ]; then
        CRED_SOURCE="keyring (scoped token)"
    fi
fi

# Analytics token rides along from the keyring whenever it isn't set yet
if [ -z "$CF_ANALYTICS_TOKEN" ] && command -v secret-tool >/dev/null 2>&1; then
    CF_ANALYTICS_TOKEN=$(timeout -s KILL 5 secret-tool lookup service physproof-deploy key cf_analytics_token 2>/dev/null || true)
fi

# Layer 4: 1Password (INTERACTIVE — requires prior `op signin`)
# OP_CF_ITEM names the 1Password item (id or title) that holds the "Deploy API
# Token" and "Analytics API Token" fields. Each machine sets it in its own .env
# or shell; the repository carries no item id (SEC-21, audit 2026-11). Unset,
# this layer is skipped.
OP_CF_ITEM="${OP_CF_ITEM:-}"
if [ -z "$CRED_SOURCE" ]; then
    if [ -n "$OP_CF_ITEM" ]; then
        echo "-> Fetching Cloudflare credentials from 1Password..."
    else
        echo "-> 1Password layer skipped: OP_CF_ITEM is not set (.env or shell)."
    fi
    # `timeout -s KILL 20` is load-bearing, for the same reason layer 2 above
    # carries one (2026-06-15: a locked keyring hung a deploy 32 min). When the
    # 1Password desktop app wants an unlock/biometric authorization and there
    # is no one to answer it — a detached deploy, a cron run, an autonomous
    # loop — `op item get` blocks INDEFINITELY. Layer 2 was given a timeout at
    # the time and layer 3 was not, so the hang simply moved one layer down:
    # s789 reproduced it, and it is the likeliest cause of the 2026-08-04
    # deploy that built its bundle and never advanced `.last-lean-sync`.
    # 20 s is generous for an unlocked vault and still fails fast enough that
    # the operator gets the credential-options message instead of a silent
    # stall. Scoped token only ("Deploy API Token" field on the Cloudflare
    # item); the Global API Key field is never read.
    CF_API_TOKEN=""
    if [ -n "$OP_CF_ITEM" ]; then
        CF_API_TOKEN=$(timeout -s KILL 20 op item get "$OP_CF_ITEM" --fields label="Deploy API Token" --reveal 2>/dev/null || echo "")
    fi
    if [ -n "$CF_API_TOKEN" ]; then
        CRED_SOURCE="1password (scoped token)"
    fi
    if [ -z "$CRED_SOURCE" ]; then
        echo "  ❌ Could not read a Cloudflare credential."
        echo ""
        echo "  Your options (any one):"
        echo "    1. Restore the credentials file (PREFERRED — the only option that"
        echo "       survives a locked keyring, a headless boot and a cron context):"
        echo "         install -m 600 /dev/null $CRED_FILE"
        echo "         printf 'CF_API_TOKEN=%s\\n' '<scoped token>' >> $CRED_FILE"
        echo "    2. Sign in to 1Password:         op signin  (then re-run: make deploy)"
        echo "       with OP_CF_ITEM=<item id or title> set in .env or the shell"
        echo "    3. Cache into system keyring:    echo 'TOKEN' | secret-tool store --label='PhysProof CF Deploy Token' service physproof-deploy key cf_api_token"
        echo "    4. Set in .env:                  CF_API_TOKEN=<scoped token>  CF_ANALYTICS_TOKEN=<token>"
        echo "       (the Global API Key / CF_API_KEY is no longer accepted)"
        echo ""
        echo "  Mint a fresh scoped token (Workers Scripts:Edit + Workers KV"
        echo "  Storage:Edit on this account only) at:"
        echo "    https://dash.cloudflare.com/profile/api-tokens"
        echo ""
        echo "  After option 2 succeeds, the credential is auto-cached to both the"
        echo "  keyring and $CRED_FILE, and future deploys will not prompt again."
        exit 1
    fi
    # timeout: op blocks indefinitely on a locked vault, and it forks the
    # `op daemon` that pinned the loop lock in the s786 fd-8 incident. Its
    # three sibling calls above all carry this bound; this one was left bare.
    CF_ANALYTICS_TOKEN=$(timeout -s KILL 20 op item get "$OP_CF_ITEM" --fields label="Analytics API Token" --reveal 2>/dev/null || echo "")

    # Opportunistically cache to keyring so next deploy skips op entirely.
    # Cache failure is loud but non-fatal (set -e would otherwise abort the
    # deploy over a keyring hiccup — the credential itself is already in hand).
    if command -v secret-tool >/dev/null 2>&1; then
        printf '%s' "$CF_API_TOKEN" | secret-tool store --label='PhysProof CF Deploy Token' service physproof-deploy key cf_api_token 2>/dev/null \
            && echo "  cached scoped token to system keyring (future deploys will skip op)" \
            || echo "  ⚠ keyring cache failed — next deploy will refetch from op"
        if [ -n "$CF_ANALYTICS_TOKEN" ]; then
            printf '%s' "$CF_ANALYTICS_TOKEN" | secret-tool store --label='PhysProof CF Analytics Token' service physproof-deploy key cf_analytics_token 2>/dev/null || true
        fi
    fi

    # Also persist to the credentials file (layer 2), so the NEXT deploy
    # resolves with no keyring daemon, no D-Bus and no 1Password at all. The
    # keyring cache above only helps inside a live, unlocked desktop session;
    # this is the copy that survives cron, a headless boot and a detached loop.
    # Scoped token only.
    if [ -n "$CF_API_TOKEN" ]; then
        if mkdir -p "$(dirname "$CRED_FILE")" 2>/dev/null; then
            chmod 700 "$(dirname "$CRED_FILE")" 2>/dev/null || true
            if (
                umask 077
                {
                    echo "# PhysProof unattended deploy credentials (auto-cached from 1Password)."
                    echo "# Scoped token only."
                    echo "CF_API_TOKEN=$CF_API_TOKEN"
                    if [ -n "$CF_ANALYTICS_TOKEN" ]; then
                        echo "CF_ANALYTICS_TOKEN=$CF_ANALYTICS_TOKEN"
                    fi
                } > "$CRED_FILE"
            ) 2>/dev/null; then
                chmod 600 "$CRED_FILE" 2>/dev/null || true
                echo "  cached scoped token to $CRED_FILE (future deploys need neither keyring nor 1Password)"
            else
                echo "  ⚠ could not write $CRED_FILE — next deploy may need op again"
            fi
        fi
    fi
fi

echo "  credentials resolved via: $CRED_SOURCE"
if [ -z "$CF_ANALYTICS_TOKEN" ]; then
    echo "  ⚠ No Analytics API Token available — analytics page will not work"
fi

# Write auth headers to temp file to avoid exposing the credential in ps aux
# Create with restrictive permissions from the start (no race window); the
# EXIT trap (deploy_cleanup) removes it.
CF_HEADERS_FILE=$(umask 077 && mktemp /tmp/cf-headers-XXXXXX)
printf 'Authorization: Bearer %s\n' "$CF_API_TOKEN" > "$CF_HEADERS_FILE"

# Preflight (s902): a 7 MB multipart PUT with a token the account refuses does
# not come back as a 403 — Cloudflare closes the stream early and `curl -sf`
# reports exit 56/92 with no body, which reads as a network fault. A one-line
# authorised GET first turns that into the real error. On the Mac satellite
# the cached token was active (verify OK) yet had no Workers/KV scope on this
# account; the message below names the cache file so a stale one is not
# silently preferred over an updated 1Password item.
PREFLIGHT=$(curl -s --connect-timeout 10 --max-time 30 -H @"$CF_HEADERS_FILE" \
    "https://api.cloudflare.com/client/v4/accounts/${ACCOUNT_ID}/workers/scripts?per_page=1" 2>/dev/null || echo "")
if ! echo "$PREFLIGHT" | python3 -c "import json,sys; d=json.load(sys.stdin); sys.exit(0 if d.get('success') else 1)" 2>/dev/null; then
    echo "  ❌ Preflight failed: the credential (${CRED_SOURCE}) cannot list Workers scripts on account ${ACCOUNT_ID}."
    echo "$PREFLIGHT" | python3 -c "import json,sys; d=json.load(sys.stdin); [print('     API:', e.get('code'), e.get('message')) for e in d.get('errors',[])]" 2>/dev/null || echo "     (no JSON body — network or TLS failure before the API answered)"
    echo "  The token must carry Workers Scripts:Edit + Workers KV Storage:Edit ON THIS ACCOUNT."
    echo "  If it came from the cache file, update or delete it so 1Password is re-read: $CRED_FILE"
    exit 1
fi

# Read deployment state before any upload. /settings carries the bindings;
# service metadata carries the applied migration tag (the /settings schema
# does not). A failed/malformed read is never interpreted as an empty tag.
# Keep response bodies and the secret-bearing multipart metadata off stdout.
WORKER_METADATA_DIR=$(umask 077 && mktemp -d /tmp/physproof-worker-metadata-XXXXXX)
prepare_worker_metadata() {
    local target="$1"
    case "$target" in
        ""|*[!a-zA-Z0-9_-]*) echo "  ❌ Invalid Worker deployment target"; return 1 ;;
    esac
    local target_dir="$WORKER_METADATA_DIR/$target"
    mkdir -p "$target_dir" || return 1
    if ! curl -fsS --connect-timeout 10 --max-time 30 -H @"$CF_HEADERS_FILE" \
        "https://api.cloudflare.com/client/v4/accounts/${ACCOUNT_ID}/workers/scripts/${target}/settings" \
        -o "$target_dir/settings.json"; then
        echo "  ❌ Could not read Worker settings; upload blocked"
        return 1
    fi
    if ! curl -fsS --connect-timeout 10 --max-time 30 -H @"$CF_HEADERS_FILE" \
        "https://api.cloudflare.com/client/v4/accounts/${ACCOUNT_ID}/workers/services/${target}" \
        -o "$target_dir/service.json"; then
        echo "  ❌ Could not read Worker migration state; upload blocked"
        return 1
    fi
    CF_ANALYTICS_TOKEN="$CF_ANALYTICS_TOKEN" python3 "$PROJECT_DIR/scripts/dashboard-worker-metadata.py" \
        --worker "$target" --primary "$WORKER_NAME" --kv-namespace "$KV_NAMESPACE_ID" \
        --compatibility-date "2025-12-01" \
        --settings "$target_dir/settings.json" --service "$target_dir/service.json" \
        --output "$target_dir/metadata.json"
}
# Validate every public writer before the first upload. Keep each result so
# neither primary nor extra uploads can accidentally use another target's state.
for PREFLIGHT_WORKER in "$WORKER_NAME" ${PHYSPROOF_EXTRA_WORKERS-physproof-argon}; do
    if ! prepare_worker_metadata "$PREFLIGHT_WORKER"; then
        echo "  ❌ Worker metadata preflight failed — nothing uploaded."
        exit 1
    fi
done

kv_put_file() {
    local key="$1"
    local file="$2"
    # Optional 3rd arg: expiration TTL in seconds (KV drops the key after it).
    # Used for the content-hashed Proof Atlas blobs so old hashes age out
    # instead of accumulating one set per deploy; never below 24 h (the HTML
    # is cached up to 1 h and the manifest swr up to 1 h).
    local ttl_qs=""
    if [ -n "${3:-}" ]; then ttl_qs="?expiration_ttl=$3"; fi
    curl -sf ${CF_UPLOAD_CURL_EXTRA:-} --connect-timeout 10 --max-time 300 -X PUT \
        "https://api.cloudflare.com/client/v4/accounts/${ACCOUNT_ID}/storage/kv/namespaces/${KV_NAMESPACE_ID}/values/${key}${ttl_qs}" \
        -H @"$CF_HEADERS_FILE" \
        -H "Content-Type: application/octet-stream" \
        --data-binary "@${file}" >/dev/null 2>&1
}

# Count individual PUT failures. The Atlas gate below makes any failure fatal
# before Worker upload; later supporting-data syncs continue to post-deploy
# verification so one failed optional item does not suppress the remaining checks.
KV_FAIL=0
kv_put() {
    kv_put_file "$1" "$2" "${3:-}" || { echo "  ⚠ KV put failed: $1"; KV_FAIL=$((KV_FAIL + 1)); }
}

# Ask the ordering guard again here, before the first KV write, not only before
# the Worker upload (audit 2026-10-31). Every deploy writes the same
# atlas:manifest:v2 key, and the first check ran minutes ago, before the
# refresh, the Atlas build, the bundlers, the build and the startup test. A
# refusal that came only after the Atlas writes left the newer live Worker
# serving this checkout's older Atlas while the message said nothing was uploaded.
worker_ordering_check "before the Atlas upload"

# Sync the Proof Atlas (/atlas) — the declaration-level GPU graph payload.
# scripts/build-proof-atlas.py reads the .ilean files Lean already wrote plus
# the honesty databases and emits .proof-atlas/ (gitignored): a content-hashed
# gzipped binary (atlas:bin:<hash>), per-continent detail shards
# (atlas:detail:<hash>:d<k>) and LAST the v2 manifest (atlas:manifest:v2) so a client
# never sees a manifest pointing at blobs that are not there yet. Wrapped
# after strict source preflight above; a failed upload keeps the previous
# complete atlas and blocks the Worker upload. Hashed blobs carry
# a 180-day TTL (kv-manifest.txt
# lists them; the manifest key has none). Contract: dashboard/src/atlas/data/format.js.
# BEGIN ATLAS V2 PUBLICATION GATE
echo "-> Syncing Proof Atlas before the Worker switch..."
ATLAS_MANIFEST_UPLOADED=0
ATLAS_FAILS_BEFORE=$KV_FAIL
if [ -s "$ATLAS_DIR/manifest.json" ]; then
    if [ -s "$ATLAS_DIR/kv-manifest.txt" ] && [ -s "$ATLAS_DIR/manifest.json" ]; then
        ATLAS_PUTS=0
        # Gate the manifest on the blobs actually landing (2026-08-24, heartbeat
        # 615): writing blobs-first only protects against dying EARLY — it does
        # nothing when a blob put fails transiently and the manifest put then
        # succeeds, which produced exactly the dangling atlas:bin pointer the
        # ordering was designed to prevent (hash a9a882f1050a, ~1 h outage).
        # If any blob put failed, keep the PREVIOUS manifest: clients stay on
        # the old, complete atlas, and the next deploy re-puts everything.
        while IFS=$'\t' read -r akey afile; do
            [ -z "$akey" ] && continue
            case "$akey" in
                atlas:manifest)
                    # The v1 Atlas is retired (2026-10-31): nothing serves this
                    # key any more, and its frozen data stays in KV untouched.
                    echo "   ❌ kv-manifest.txt names the retired v1 key atlas:manifest — refusing to write it (is the Atlas builder out of date?)."
                    exit 1 ;;
                atlas:manifest:v2)
                    if [ "$KV_FAIL" -gt "$ATLAS_FAILS_BEFORE" ]; then
                        echo "   ⚠ atlas manifest NOT updated — $((KV_FAIL - ATLAS_FAILS_BEFORE)) blob put(s) failed; keeping the previous manifest so no client sees a dangling pointer (blobs retry next deploy)"
                    else
                        kv_put "$akey" "$ATLAS_DIR/$afile"
                        if [ "$KV_FAIL" -eq "$ATLAS_FAILS_BEFORE" ]; then ATLAS_MANIFEST_UPLOADED=1; fi
                    fi ;;
                *)              kv_put "$akey" "$ATLAS_DIR/$afile" 15552000 ;;
            esac
            ATLAS_PUTS=$((ATLAS_PUTS + 1))
        done < "$ATLAS_DIR/kv-manifest.txt"
        echo "   atlas: $ATLAS_PUTS KV puts (hash $(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["hash"])' "$ATLAS_DIR/manifest.json" 2>/dev/null))"
    else
        echo "   ⚠ .proof-atlas/kv-manifest.txt or manifest.json missing — atlas not synced"
        KV_FAIL=$((KV_FAIL + 1))
    fi
else
    echo "   ⚠ preflight atlas missing — keeping the previously published atlas"
    KV_FAIL=$((KV_FAIL + 1))
fi

if [ "$KV_FAIL" -gt "$ATLAS_FAILS_BEFORE" ] || [ "$ATLAS_MANIFEST_UPLOADED" -ne 1 ]; then
    echo "  ❌ Complete v2 Atlas was not published — Worker upload blocked."
    exit 1
fi
# END ATLAS V2 PUBLICATION GATE

# ── Deploy worker only after complete v2 data exists ──
# The Atlas is already live at this point, so a refusal here says so.
worker_ordering_check "before the Worker upload" "This checkout's Atlas ($EXPECTED_ATLAS_HASH) is already published and the live Worker now serves it: redeploy the live revision to restore its Atlas."
echo "-> Deploying $WORKER_NAME to account $ACCOUNT_ID..."

# CF_UPLOAD_CURL_EXTRA (s902): extra curl flags for the large uploads, e.g.
# "--http1.1 --limit-rate 400k" in .env on a link that resets a 7 MB burst
# (the Mac satellite: exit 56/92 at 0 bytes unpaced, 200 OK paced). Empty by
# default, so legion is unchanged. Word-split on purpose.
# The structured helper preserves existing bindings/secrets and adds the
# primary SQLite namespace only when its validated migration tag is absent.
DEPLOY_RESPONSE=$(curl -s ${CF_UPLOAD_CURL_EXTRA:-} --connect-timeout 10 --max-time 300 -X PUT \
    "https://api.cloudflare.com/client/v4/accounts/${ACCOUNT_ID}/workers/scripts/${WORKER_NAME}" \
    -H @"$CF_HEADERS_FILE" \
    -F "metadata=@${WORKER_METADATA_DIR}/${WORKER_NAME}/metadata.json;type=application/json;filename=metadata.json" \
    -F "script=@${WORKER_FILE};type=application/javascript+module;filename=index.js"
)

if echo "$DEPLOY_RESPONSE" | python3 -c "import json,sys; d=json.load(sys.stdin); sys.exit(0 if d.get('success') else 1)" 2>/dev/null; then
    echo "-> Deployed successfully to https://${DOMAIN}/"
else
    echo "  Deploy failed:"
    echo "$DEPLOY_RESPONSE" | python3 -c "import json,sys; d=json.load(sys.stdin); print(json.dumps(d.get('errors',[]),indent=2))" 2>/dev/null || echo "$DEPLOY_RESPONSE"
    exit 1
fi

# ── Additional Worker services carrying the same bundle (2026-10-25) ──
# physproof-argon.thisness.us is a second Worker service, bound to the same KV
# namespace, that Gemini 4 Argon created outside this script on 2026-10-22; it
# kept serving an older bundle (no feed-SVG sanitizer, site-wide WebAssembly
# directive) because nothing here re-uploaded it. The merged Worker already
# dispatches on that hostname (isArgonHost in src/index.js), so the same
# script and bindings are pushed to every name in PHYSPROOF_EXTRA_WORKERS.
# A failure here is recorded while the remaining verification continues, then
# makes the final verdict fail: an old event writer cannot complete the cutover.
EXTRA_WORKERS_FAILED=""
for EXTRA_WORKER in ${PHYSPROOF_EXTRA_WORKERS-physproof-argon}; do
    [ -n "$EXTRA_WORKER" ] || continue
    # One namespace owns all events. An extra Worker gets an external binding
    # to WORKER_NAME, never a local SQLite creation migration.
    echo "-> Deploying the same bundle to extra Worker $EXTRA_WORKER..."
    # The `|| ...` after the command substitution is load-bearing: under
    # `set -e` a curl transport failure (exit 7/28/56/92; the s902 comment above
    # documents 56/92 on this very upload from the Mac satellite) would otherwise
    # abort the script here, after the primary Worker is live and before the KV
    # data sync and the verification layers. A transport failure must take the
    # recorded-failure branch below like an HTTP-level failure does.
    EXTRA_RESPONSE=$(curl -sS ${CF_UPLOAD_CURL_EXTRA:-} --connect-timeout 10 --max-time 300 -X PUT \
        "https://api.cloudflare.com/client/v4/accounts/${ACCOUNT_ID}/workers/scripts/${EXTRA_WORKER}" \
        -H @"$CF_HEADERS_FILE" \
        -F "metadata=@${WORKER_METADATA_DIR}/${EXTRA_WORKER}/metadata.json;type=application/json;filename=metadata.json" \
        -F "script=@${WORKER_FILE};type=application/javascript+module;filename=index.js"
) || EXTRA_RESPONSE="{\"success\":false,\"errors\":[{\"message\":\"curl exit $?\"}]}"
    if echo "$EXTRA_RESPONSE" | python3 -c "import json,sys; d=json.load(sys.stdin); sys.exit(0 if d.get('success') else 1)" 2>/dev/null; then
        echo "   ✅ $EXTRA_WORKER updated"
    else
        echo "   ❌ $EXTRA_WORKER upload failed (live-event namespace cutover incomplete):"
        echo "$EXTRA_RESPONSE" | python3 -c "import json,sys; d=json.load(sys.stdin); print(json.dumps(d.get('errors',[]),indent=2))" 2>/dev/null | head -5 || echo "$EXTRA_RESPONSE" | head -c 300
        EXTRA_WORKERS_FAILED="$EXTRA_WORKERS_FAILED $EXTRA_WORKER"
    fi
done

# ── Sync supporting data to KV ──

# Sync CLAUDE.md (the worker reads the "claude-md" key for /api/claude-md).
# Reference docs are deliberately NOT synced here: the worker's /api/doc
# handler reads "doc-<name>" keys (routes.js), which push-dashboard.sh —
# invoked below before Layer 4 — writes via /api/sync. The old deploy-time
# loop wrote orphaned "doc:<NAME>" keys the worker never reads.
echo "-> Syncing CLAUDE.md to KV..."
if [ -f "$PROJECT_DIR/CLAUDE.md" ]; then
    kv_put "claude-md" "$PROJECT_DIR/CLAUDE.md"
    echo "   CLAUDE.md synced"
fi

# Sync Lean files — INCREMENTAL (robustness fix, heartbeat 397).
# Re-uploading all ~310 .lean files every deploy is ~15 min of KV round-trips
# and was the close-out cycle's slowest step: a caller timeout mid-sync could
# orphan a whole cycle (proof committed but session left mid-warm-start). We now
# upload only the .lean files that changed since the last *successful* sync,
# tracked by a marker SHA in `.last-lean-sync`. Steady state is seconds, not
# minutes. Escape hatches: FORCE_FULL_LEAN_SYNC=1 forces a full re-sync;
# SKIP_LEAN_SYNC=1 skips the lean sync entirely.
echo "-> Syncing Lean files to KV..."
LEAN_MARKER="$PROJECT_DIR/.last-lean-sync"
# Emit repo-relative paths (PhysProof/...) for every .lean file.
_lean_all_rel() {
    find "$PROJECT_DIR/PhysProof" -name '*.lean' -type f | while IFS= read -r f; do
        echo "${f#$PROJECT_DIR/}"
    done
    # The root import file sits beside the PhysProof/ directory, not inside it,
    # so `find PhysProof/` never saw it and it was absent from KV — the header
    # logo's "view root import file" link had nothing to fetch.
    [ -f "$PROJECT_DIR/PhysProof.lean" ] && echo "PhysProof.lean"
    return 0
}
LEAN_TOTAL=$(_lean_all_rel | wc -l | tr -d ' ')
if [ "${SKIP_LEAN_SYNC:-0}" = "1" ]; then
    echo "   ⏭ lean sync skipped (SKIP_LEAN_SYNC=1)"
else
    # Decide full vs. incremental.
    LEAN_FULL=0
    LEAN_PREV=""
    if [ "${FORCE_FULL_LEAN_SYNC:-0}" = "1" ] || [ ! -f "$LEAN_MARKER" ]; then
        LEAN_FULL=1
    else
        LEAN_PREV="$(cat "$LEAN_MARKER" 2>/dev/null || echo '')"
        if [ -z "$LEAN_PREV" ] || ! git -C "$PROJECT_DIR" cat-file -e "${LEAN_PREV}^{commit}" 2>/dev/null; then
            LEAN_FULL=1   # missing / rebased-away marker → full re-sync
        fi
    fi
    LEAN_TMP=$(mktemp)
    if [ "$LEAN_FULL" = "1" ]; then
        _lean_all_rel > "$LEAN_TMP"
    else
        # Changed since marker (committed + working-tree) ∪ untracked .lean.
        { git -C "$PROJECT_DIR" diff --name-only "$LEAN_PREV" -- PhysProof PhysProof.lean 2>/dev/null || true
          git -C "$PROJECT_DIR" ls-files --others --exclude-standard -- 'PhysProof/*.lean' 2>/dev/null || true
          # Always re-push the root import file. It is one small file, it is the
          # header logo's target, and because it was excluded from the sync for
          # this long a diff-driven pass would never notice it is absent from KV.
          [ -f "$PROJECT_DIR/PhysProof.lean" ] && echo "PhysProof.lean"
        } | grep '\.lean$' | sort -u > "$LEAN_TMP" || true
    fi
    LEAN_FAIL_BEFORE=$KV_FAIL
    LEAN_SYNCED=0
    while IFS= read -r rel; do
        [ -n "$rel" ] || continue
        f="$PROJECT_DIR/$rel"
        [ -f "$f" ] || continue   # skip deletions (stale KV key is harmless)
        kv_put "lean-file:${rel}" "$f"
        LEAN_SYNCED=$((LEAN_SYNCED + 1))
    done < "$LEAN_TMP"
    rm -f "$LEAN_TMP"
    # Advance the marker only if every put this pass succeeded, so a failed
    # upload is retried next deploy (the old marker still diffs it in).
    if [ "$KV_FAIL" -eq "$LEAN_FAIL_BEFORE" ]; then
        git -C "$PROJECT_DIR" rev-parse HEAD > "$LEAN_MARKER" 2>/dev/null || true
    else
        echo "   ⚠ $((KV_FAIL - LEAN_FAIL_BEFORE)) lean put(s) failed — marker NOT advanced (retry next deploy)"
    fi
    if [ "$LEAN_FULL" = "1" ]; then
        echo "   $LEAN_SYNCED/$LEAN_TOTAL Lean files synced (full)"
    else
        echo "   $LEAN_SYNCED/$LEAN_TOTAL Lean files synced (incremental; $((LEAN_TOTAL - LEAN_SYNCED)) unchanged skipped)"
    fi
fi

# Sync the declaration index — rides with the Lean files because it is derived
# from them (name -> file:line for all ~8k declarations, plus the per-file
# outline, the axiom stratification levels, and the honest-count detector
# marks). Served lazily at /api/decl-index; deliberately NOT in the /api/state
# payload, which per session 738 sits ~55 KB under the 8 MB cap. A skipped
# index only warns (the live one then lags this code), and the verdict names it.
echo "-> Syncing declaration index..."
DECL_INDEX_OK=true
if python3 "$PROJECT_DIR/scripts/build-decl-index.py"; then
    if [ -s "$PROJECT_DIR/.decl-index.json" ]; then
        kv_put "decl-index" "$PROJECT_DIR/.decl-index.json"
    else
        echo "   ⚠ .decl-index.json empty — skipped"
        DECL_INDEX_OK=false
    fi
else
    echo "   ⚠ decl-index build failed — keeping the previously synced index"
    DECL_INDEX_OK=false
fi

# Sync papers from .papers-db to KV (paper:<path> keys)
echo "-> Syncing papers..."
PAPERS_DB="$PROJECT_DIR/.papers-db"
if [ -f "$PAPERS_DB" ]; then
    PAPER_COUNT=0
    PAPER_SYNC_DIR=$(mktemp -d /tmp/paper-sync-dir-XXXXXX)
    python3 -c "
import json, os, sys
db_path, out_dir = sys.argv[1], sys.argv[2]
try:
    db = json.load(open(db_path))
except Exception:
    sys.exit(0)
manifest = []
for idx, f in enumerate(sorted(db.get('files', {}))):
    html = (db['files'][f] or {}).get('paper', '')
    if html:
        fn = f'paper_{idx}.html'
        with open(os.path.join(out_dir, fn), 'w', encoding='utf-8') as fh:
            fh.write(html)
        manifest.append(f'{fn}\t{f}')
with open(os.path.join(out_dir, 'manifest.tsv'), 'w', encoding='utf-8') as mf:
    mf.write('\n'.join(manifest) + ('\n' if manifest else ''))
" "$PAPERS_DB" "$PAPER_SYNC_DIR" 2>/dev/null || true
    if [ -f "$PAPER_SYNC_DIR/manifest.tsv" ]; then
        while IFS=$'\t' read -r paper_fn paper_path; do
            [ -n "$paper_fn" ] || continue
            paper_tmp="$PAPER_SYNC_DIR/$paper_fn"
            if [ -s "$paper_tmp" ]; then
                kv_put "paper:${paper_path}" "$paper_tmp"
                PAPER_COUNT=$((PAPER_COUNT + 1))
            fi
        done < "$PAPER_SYNC_DIR/manifest.tsv"
    fi
    rm -rf "$PAPER_SYNC_DIR"
    echo "   $PAPER_COUNT papers synced"
else
    echo "   (no .papers-db found)"
fi

if [ "$KV_FAIL" -gt 0 ]; then
    echo "  ⚠ $KV_FAIL KV put(s) failed — those keys are stale on the live site;"
    echo "    re-run 'make deploy' (or scripts/push-dashboard.sh for data) to retry."
fi

# ── Search index (2026-10-25) ──
# Until now only superend-session.sh rebuilt the live search index, so every
# module landed between super-sessions was unsearchable (0 hits for modules
# that /api/file served). Rebuild it from the sources just deployed. The
# builder reads PHYSPROOF_DASH_URL / PHYSPROOF_SYNC_KEY from .env and shards
# the upload when the index outgrows one KV value. A failure is reported and
# does not flip PROD_OK: a stale index is not a broken site.
echo "-> Rebuilding the live search index..."
SEARCH_INDEX_OK=true
SEARCH_INDEX_LOG=$(umask 077 && mktemp /tmp/search-index-deploy-XXXXXX)
if python3 "$PROJECT_DIR/scripts/build-search-index.py" > "$SEARCH_INDEX_LOG" 2>&1; then
    { grep -E 'Total chunks|Index built' "$SEARCH_INDEX_LOG" | sed 's/^/   /' | tail -3; } || true
else
    SEARCH_INDEX_OK=false
    echo "  ⚠ search index rebuild failed (live index unchanged):"
    tail -n 3 "$SEARCH_INDEX_LOG" | sed 's/^/     /'
fi
rm -f "$SEARCH_INDEX_LOG"

# ── Post-deploy verification (4 layers) ──
#
# Layer 1: curl — HTML structure (fast, catches total failures; non-blocking)
# Layer 2: JS syntax — extract inline JS from live page, run through V8
# Layer 3: Puppeteer — full headless browser render (catches runtime JS crashes)
# Layer 4: API route probes — runs after the data sync below (so
#          /api/session/<latest> sees fresh data)
#
# Layers 2–4 gate PROD_OK, and PROD_OK gates the EXIT CODE (audit 2026-06-10:
# pre-fix the script exited 0 on a broken site, so retry_cmd in superend and
# loop_publish in session-loop recorded success and never retried).
# Missing Puppeteer fails Layer 3; data sync and the remaining checks still run.

echo "-> Post-deploy verification..."
sleep 5  # Pause for Cloudflare edge propagation (2s was too short, caused false failures)

PROD_HTML=$(curl -sf --connect-timeout 10 --max-time 30 "https://${DOMAIN}/?_deploy_check=$(date +%s)" 2>/dev/null || echo "")
PROD_LEN=${#PROD_HTML}
PROD_TITLE=$(echo "$PROD_HTML" | grep -o '<title>[^<]*</title>' || echo "no title")
PROD_OK=true

# Layer 1: HTML structure (non-blocking — edge propagation can cause transient misses)
# Session 394 fix (heartbeat 146): Layer 1 warnings are informational only;
# they do not propagate to PROD_OK so Layers 2 and 3 remain the authoritative
# gates for POST-DEPLOY ISSUES. Pre-394 every transient edge-propagation miss
# in Layer 1 flipped PROD_OK to false and triggered POST-DEPLOY ISSUES even
# when Layers 2 and 3 (the substantive checks) passed cleanly.
LAYER1_OK=true
if [ "$PROD_LEN" -lt 1000 ]; then
    echo "  \u26A0 WARN: Production response is small ($PROD_LEN bytes) — edge may still be propagating"
    LAYER1_OK=false
fi
# Bash glob match, not `echo | grep -q` — same rationale as the pre-deploy
# SMOKE_HTML checks above: grep -q on the ~1.3 MB body closes stdin on match,
# SIGPIPEs echo, and pipefail flips a successful match into the warn branch.
for marker in "app-shell" "id=\"header\"" "id=\"content\""; do
    if [[ "$PROD_HTML" != *"$marker"* ]]; then
        echo "  \u26A0 WARN: Production missing '$marker' — edge may still be propagating"
        LAYER1_OK=false
    fi
done

if [ "$LAYER1_OK" = true ]; then
    echo "  \u2705 Layer 1 (HTML structure): $PROD_LEN bytes, $PROD_TITLE"
else
    echo "  \u26A0 Layer 1 warnings — likely edge propagation delay (retry: curl -sf https://${DOMAIN}/)"
fi

# Layer 2: Extract and validate client-side JS from live page (all inline JS
# blocks AND every external /assets/*.js bundle referenced in the HTML).
LAYER2_OK=true
JS_TMP=$(mktemp /tmp/deploy-js-check-XXXXXX)
JS_TMP_DIR=$(mktemp -d /tmp/deploy-js-check-dir-XXXXXX)
# Capture the exit status with `|| RC=$?`: under set -e a bare invocation
# aborts the whole script when the extractor sys.exit(1)s (e.g. PROD_HTML
# empty after a transient edge failure), making the graceful LAYER2_OK=false
# branch below dead code — and a plain `$?` check after it never runs.
JS_EXTRACT_RC=0
printf '%s' "$PROD_HTML" > "${JS_TMP_DIR}/page.html"
python3 - "$JS_TMP_DIR" <<'LAYER2_EXTRACT_PY' > "$JS_TMP" 2>"${JS_TMP_DIR}/extract.err" || JS_EXTRACT_RC=$?
import json
import os
import re
import sys

out_dir = sys.argv[1]
with open(os.path.join(out_dir, "page.html"), "r", encoding="utf-8", errors="replace") as pf:
    html = pf.read()

SCRIPT_TAG_RE = re.compile(r"<script\b([^>]*)>(.*?)</script>", re.DOTALL | re.IGNORECASE)
SRC_ATTR_RE = re.compile(r"""\bsrc\s*=\s*(?:"([^"]+)"|'([^']+)'|([^\s>]+))""", re.IGNORECASE)
TYPE_ATTR_RE = re.compile(r"""\btype\s*=\s*(?:"([^"]+)"|'([^']+)'|([^\s>]+))""", re.IGNORECASE)
JS_TYPES = {
    "",
    "module",
    "text/javascript",
    "application/javascript",
    "ecmascript",
    "text/ecmascript",
    "application/ecmascript",
}

inline_scripts = []
external_assets = []
seen_ext = set()

for m in SCRIPT_TAG_RE.finditer(html):
    attrs, body = m.group(1), m.group(2)
    tm = TYPE_ATTR_RE.search(attrs)
    stype = ((tm.group(1) or tm.group(2) or tm.group(3)) if tm else "").strip().lower()
    is_module = stype == "module"
    sm = SRC_ATTR_RE.search(attrs)
    if sm:
        src_val = (sm.group(1) or sm.group(2) or sm.group(3) or "").strip()
        clean_path = src_val.split("?", 1)[0].split("#", 1)[0]
        if src_val.startswith("/assets/") and clean_path.endswith(".js") and src_val not in seen_ext:
            seen_ext.add(src_val)
            external_assets.append({"src": src_val, "clean_path": clean_path, "is_module": is_module})
        continue
    if stype not in JS_TYPES:
        continue
    if not body.strip():
        continue
    idx = len(inline_scripts)
    ext_suffix = "mjs" if is_module else "js"
    fname = f"inline-{idx}.{ext_suffix}"
    fpath = os.path.join(out_dir, fname)
    raw = body.encode("utf-8")
    with open(fpath, "wb") as fh:
        fh.write(raw)
    inline_scripts.append({
        "label": f"inline[{idx}]",
        "path": fpath,
        "bytes": len(raw),
        "is_module": is_module,
    })

max_inline = max((s["bytes"] for s in inline_scripts), default=0)
if not external_assets and max_inline < 1000:
    print("ERROR: No substantial inline or /assets/*.js script found", file=sys.stderr)
    sys.exit(1)

manifest = {
    "inline": inline_scripts,
    "external": external_assets,
    "max_inline_bytes": max_inline,
}
with open(os.path.join(out_dir, "manifest.json"), "w", encoding="utf-8") as fh:
    json.dump(manifest, fh)
for idx, item in enumerate(external_assets):
    ext_suffix = "mjs" if item["is_module"] else "js"
    print(f"{idx}\t{ext_suffix}\t{item['src']}")
sys.exit(0)
LAYER2_EXTRACT_PY

# An extraction failure means the syntax check did not run. It does not gate
# (an empty page after an edge flake is Layer 1's and Layer 3's to judge), but
# the verdict names it instead of implying the client JS was checked.
LAYER2_CHECKED=true
if [ "$JS_EXTRACT_RC" -ne 0 ]; then
    echo "  ⚠ Layer 2 (JS syntax): Could not extract client JS"
    LAYER2_OK=false
    LAYER2_CHECKED=false
else
    LAYER2_FETCH_ERR=""
    if [ -s "$JS_TMP" ]; then
        while IFS=$'\t' read -r EXT_IDX EXT_SUFFIX EXT_SRC; do
            [ -n "$EXT_SRC" ] || continue
            EXT_FILE="${JS_TMP_DIR}/ext-${EXT_IDX}.${EXT_SUFFIX}"
            if ! curl -sf --max-time 15 "https://${DOMAIN:-physproof.thisness.us}${EXT_SRC}" > "$EXT_FILE" 2>/dev/null || [ ! -s "$EXT_FILE" ]; then
                LAYER2_FETCH_ERR="Failed to fetch external bundle ${EXT_SRC}"
                break
            fi
        done < "$JS_TMP"
    fi

    if [ -n "$LAYER2_FETCH_ERR" ]; then
        echo "  ❌ Layer 2 (JS syntax): $LAYER2_FETCH_ERR"
        LAYER2_OK=false
        PROD_OK=false
    else
        # Capture node's exit status with `|| JS_NODE_RC=$?`, as Layer 3 does
        # for Puppeteer. The Worker is already live here, so under set -e a
        # node that is missing (127), killed (137, e.g. the OOM killer) or
        # crashed ended the deploy on the spot: no Layer 3, no data sync, no
        # Layer 4, temp files left in /tmp, and an exit status that is not the
        # documented 2 (a 1 even claims the failure was pre-deploy). The
        # checker below exits 0 on every path it means to reach, so a nonzero
        # status means it did not finish: Layer 2 fails, even after a PASS
        # line, and verification continues.
        JS_NODE_RC=0
        JS_CHECK=$(node - "$JS_TMP_DIR" <<'LAYER2_NODE_JS' 2>&1
const vm = require('vm');
const fs = require('fs');
const path = require('path');
const { execFileSync } = require('child_process');

const dir = process.argv[2];
const manifest = JSON.parse(fs.readFileSync(path.join(dir, 'manifest.json'), 'utf8'));
let totalBytes = 0;
const targets = [];

for (const inl of manifest.inline) {
  targets.push({ label: inl.label, file: inl.path, isModule: inl.is_module, bytes: inl.bytes });
  totalBytes += inl.bytes;
}

let maxExtBytes = 0;
for (let i = 0; i < manifest.external.length; i++) {
  const ext = manifest.external[i];
  const suffix = ext.is_module ? 'mjs' : 'js';
  const fpath = path.join(dir, `ext-${i}.${suffix}`);
  let buf;
  try {
    buf = fs.readFileSync(fpath);
  } catch (e) {
    console.log(`FAIL:fetch:${ext.src}:missing fetched file`);
    process.exit(0);
  }
  if (/^\/assets\/app\.[^/]+\.js$/.test(ext.clean_path) && buf.length < 1000) {
    console.log(`FAIL:size:${ext.src}:app bundle too small (${buf.length} bytes < 1000)`);
    process.exit(0);
  }
  if (buf.length > maxExtBytes) maxExtBytes = buf.length;
  targets.push({ label: ext.src, file: fpath, isModule: ext.is_module, bytes: buf.length });
  totalBytes += buf.length;
}

if (manifest.external.length > 0 && manifest.max_inline_bytes < 1000 && maxExtBytes < 1000) {
  console.log(`FAIL:size:external /assets/*.js bundle too small (${maxExtBytes} bytes < 1000)`);
  process.exit(0);
}

for (const t of targets) {
  try {
    if (t.isModule) {
      execFileSync(process.execPath, ['--check', t.file], { stdio: 'pipe' });
    } else {
      const code = fs.readFileSync(t.file, 'utf8');
      new vm.Script(code, { filename: t.label });
    }
  } catch (e) {
    const msg = (e && e.stderr ? e.stderr.toString('utf8') : (e && e.stack ? e.stack : String(e))).trim();
    const m = msg.match(/:(\d+)/);
    const firstLine = (e && e.message ? e.message.split('\n')[0] : msg.split('\n')[0]);
    console.log(`FAIL:${t.label}:${m ? m[1] : '?'}:${firstLine}`);
    process.exit(0);
  }
}

console.log(`PASS\t${totalBytes}\t${manifest.external.length}\t${manifest.inline.length}`);
LAYER2_NODE_JS
) || JS_NODE_RC=$?
        if [ "$JS_NODE_RC" -ne 0 ]; then
            echo "  ❌ Layer 2 (JS syntax): node checker exited ${JS_NODE_RC} (missing node, a kill or a crash); its output is not a verdict, so the client JS is unverified"
            { printf '%s\n' "$JS_CHECK" | tail -n 5 | sed 's/^/     /'; } || true
            LAYER2_OK=false
            PROD_OK=false
        else
            case "$JS_CHECK" in
                PASS$'\t'*)
                    IFS=$'\t' read -r _ JS_SIZE EXT_CNT INL_CNT <<< "$JS_CHECK"
                    if [ "${EXT_CNT:-0}" -gt 0 ]; then
                        echo "  ✅ Layer 2 (JS syntax): ${JS_SIZE} bytes (${EXT_CNT} external /assets/*.js + ${INL_CNT} inline), no errors"
                    else
                        echo "  ✅ Layer 2 (JS syntax): ${JS_SIZE} bytes, no errors"
                    fi
                    ;;
                *)
                    echo "  ❌ Layer 2 (JS syntax): $JS_CHECK"
                    LAYER2_OK=false
                    PROD_OK=false
                    ;;
            esac
        fi
    fi
fi
rm -rf "$JS_TMP_DIR"
rm -f "$JS_TMP"

# Layer 3: Full Puppeteer smoke test against production
LAYER3_OK=true
SMOKE_TEST="$PROJECT_DIR/tests/dashboard-smoke.js"
if [ -f "$SMOKE_TEST" ] && node -e "require('$PROJECT_DIR/tests/node_modules/puppeteer')" 2>/dev/null; then
    echo "  Running Puppeteer smoke test against production..."
    # Capture failure without aborting under set -e: this is post-deploy,
    # so data sync + Layer 4 must still run and the final exit must be 2.
    # The runner already distinguishes hard failures from soft warnings.
    PUPPETEER_EXIT=0
    PUPPETEER_OUTPUT=$(node "$SMOKE_TEST" --url "https://${DOMAIN}" --skip-server 2>&1) || PUPPETEER_EXIT=$?

    # Positive evidence is required. A launch failure used to pass here as
    # "0 passed, 0 failed" because its nonzero exit was ignored and no core
    # FAIL lines existed. Anchors keep diagnostics from posing as results.
    PASS_COUNT=$(printf '%s\n' "$PUPPETEER_OUTPUT" | grep -c '^  ✓ PASS:' || true)
    FAIL_COUNT=$(printf '%s\n' "$PUPPETEER_OUTPUT" | grep -c '^  ✗ FAIL:' || true)
    FATAL_COUNT=$(printf '%s\n' "$PUPPETEER_OUTPUT" | grep -c '^FATAL:' || true)
    COMPLETE_COUNT=$(printf '%s\n' "$PUPPETEER_OUTPUT" | grep -Ec '^(All assertions passed\.|All hard assertions passed \([0-9]+ soft warnings?\)\.)$' || true)

    # Each required assertion must actually PASS once; absence or WARN is
    # not validation. grep -c consumes all input (no pipefail/SIGPIPE trap).
    CORE_PASS=true
    for core_check in "#app-shell" "#header" "#content"; do
        CORE_COUNT=$(printf '%s\n' "$PUPPETEER_OUTPUT" | grep -Ec "^  ✓ PASS: ${core_check} exists and is visible [(]" || true)
        if [ "$CORE_COUNT" -ne 1 ]; then
            echo "  ❌ Layer 3: missing unique PASS for $core_check"
            CORE_PASS=false
        fi
    done

    if [ "$PUPPETEER_EXIT" -eq 0 ] && [ "$PASS_COUNT" -gt 0 ] && \
        [ "$FAIL_COUNT" -eq 0 ] && [ "$FATAL_COUNT" -eq 0 ] && \
        [ "$COMPLETE_COUNT" -eq 1 ] && [ "$CORE_PASS" = true ]; then
        echo "  ✅ Layer 3 (Puppeteer): $PASS_COUNT passed, $FAIL_COUNT failed (core checks OK)"
    else
        echo "  ❌ Layer 3 (Puppeteer): verification FAILED (exit $PUPPETEER_EXIT; $PASS_COUNT passed, $FAIL_COUNT failed; completion markers: $COMPLETE_COUNT)"
        printf '%s\n' "$PUPPETEER_OUTPUT" | tail -12
        LAYER3_OK=false
        PROD_OK=false
    fi
else
    echo "  ❌ Layer 3 (Puppeteer): required smoke runner or tests/puppeteer dependency unavailable"
    LAYER3_OK=false
    PROD_OK=false
fi

# Sync sorry-db + audit data BEFORE Layer 4 so the API probes validate fresh
# data, and so the data push completes even when verification will fail the
# deploy below. Failure to publish current source data fails verification.
# FULL_JOURNAL_PUSH=1: a deploy sends every journal, so one that another
# checkout overwrote (invisible to the incremental upload, deploy-09) is
# repaired; make sync and make end stay incremental. The push names what
# failed after its publish (DASHBOARD_FAILURE_CAUSES_OUT), and DATA_FAILURES
# carries that to the verdict, which tells a data failure from a code one.
echo "-> Syncing to dashboard..."
CODE_CHECKS_OK=$PROD_OK  # Layers 2 and 3, the only gates before this point
DATA_FAILURES=""
SYNC_CAUSES_FILE=$(umask 077 && mktemp /tmp/deploy-sync-causes-XXXXXX) || SYNC_CAUSES_FILE=""
SYNC_RC=0
REQUIRE_DASHBOARD_SYNC=1 SKIP_BUILD=1 FULL_JOURNAL_PUSH=1 DASHBOARD_FAILURE_CAUSES_OUT="$SYNC_CAUSES_FILE" \
    bash "$PROJECT_DIR/scripts/push-dashboard.sh" 2>&1 || SYNC_RC=$?
if [ "$SYNC_RC" -ne 0 ]; then
    PROD_OK=false
    SYNC_CAUSES=" $(tr '\n' ' ' < "${SYNC_CAUSES_FILE:-/dev/null}" 2>/dev/null || true) "
    case "$SYNC_CAUSES" in *" freshness "*) DATA_FAILURES="$DATA_FAILURES; pushed but not live (the push's fidelity check, table above)" ;; esac
    case "$SYNC_CAUSES" in *" journal-upload "*) DATA_FAILURES="$DATA_FAILURES; session journal upload incomplete" ;; esac
    case "$SYNC_CAUSES" in *" journal-not-served "*) DATA_FAILURES="$DATA_FAILURES; newest session journal not served after the push" ;; esac
    if [ -n "$DATA_FAILURES" ]; then
        echo "   ❌ Source data sync failed after its publish: ${DATA_FAILURES#; }"
    else
        echo "   ❌ Source data sync failed (push-dashboard.sh exit $SYNC_RC; its lines above say why)"
        DATA_FAILURES="; source data sync failed (push-dashboard.sh exit $SYNC_RC)"
    fi
fi
[ -z "$SYNC_CAUSES_FILE" ] || rm -f "$SYNC_CAUSES_FILE"
if [ "$KV_FAIL" -gt 0 ]; then
    PROD_OK=false
    DATA_FAILURES="$DATA_FAILURES; $KV_FAIL KV put(s) failed (those keys are stale)"
fi

# Layer 4: API route probes. Layers 1–3 only exercise the HTML shell — the
# Puppeteer smoke short-circuits /api/* with empty JSON — so a routes.js
# regression (e.g. the s576 allowlist gotcha: handler exists, dispatch 404s)
# passed every gate. Probe the key data routes directly: HTTP 200, non-empty
# body, JSON/XML shape. Two attempts per route to ride out edge flakes.
LAYER4_OK=true
PROBE_BODY=$(umask 077 && mktemp /tmp/deploy-api-probe-XXXXXX)  # deploy_cleanup removes it

probe_route() {
    # $1 = path, $2 = json|jsonobj|xml (jsonobj: a JSON object with at least
    # one key; /api/intelligence answers {} when its KV key was never written)
    local route="$1" kind="$2" attempt code
    for attempt in 1 2; do
        : > "$PROBE_BODY"  # truncate so a failed curl can't pass on stale bytes
        # `|| code=000` (reassignment, not `|| echo`) — curl emits the -w 000
        # itself on failure, and an appended echo would yield $'000\n000'
        code=$(curl -s --max-time 15 -o "$PROBE_BODY" -w '%{http_code}' "https://${DOMAIN}${route}" 2>/dev/null) || code="000"
        if [ "$code" = "200" ] && [ -s "$PROBE_BODY" ]; then
            case "$kind" in
                json) python3 -c "import json,sys; json.load(open(sys.argv[1]))" "$PROBE_BODY" 2>/dev/null && return 0 ;;
                jsonobj) python3 -c "import json,sys; d=json.load(open(sys.argv[1])); sys.exit(0 if isinstance(d, dict) and d else 1)" "$PROBE_BODY" 2>/dev/null && return 0 ;;
                xml)  [ "$(head -c 5 "$PROBE_BODY")" = "<?xml" ] && return 0 ;;
            esac
        fi
        [ "$attempt" = 1 ] && sleep 3
    done
    echo "  ❌ Layer 4 (API): ${route} → HTTP ${code}, $(wc -c < "$PROBE_BODY") bytes, or body failed ${kind} parse (2 attempts)"
    return 1
}

PROBE_COUNT=0
# s920 (header freshness, design L2): the header also reads intelligence,
# progress, roadmap, session continuity and universe metrics, each from its own
# route; a dispatch or shape regression on any of them blanks header pills.
for spec in "/api/state?include=:json" "/api/heartbeats:json" "/heartbeats.xml:xml" "/api/atlas/manifest/v2:json" \
            "/api/intelligence:jsonobj" "/api/progress:jsonobj" "/api/roadmap:jsonobj" \
            "/api/session-continuity:jsonobj" "/api/universe-metrics:jsonobj"; do
    probe_route "${spec%:*}" "${spec##*:}" || LAYER4_OK=false
    PROBE_COUNT=$((PROBE_COUNT + 1))
done
# Argon client on the primary host (/argon), then the root of every extra
# Worker updated above: each must answer 200 with the Argon shell and the
# sanitizer library tag, since the stale second service served a bundle without
# it (2026-10-25). Reported, not gating: the extra hostnames are optional
# infrastructure whose routing lives outside this script. Each failure, the
# primary /argon included, is named on the verdict line.
ARGON_PRIMARY_OK=true
ARGON_PROBE_BODY=$(curl -s --max-time 20 "https://${DOMAIN}/argon" 2>/dev/null || echo "")
if [[ "$ARGON_PROBE_BODY" == *"<!DOCTYPE html>"* ]] && [[ "$ARGON_PROBE_BODY" == *"dompurify"* ]]; then
    echo "  ✅ Layer 4 (API): https://${DOMAIN}/argon → Argon shell with sanitizer tag"
else
    echo "  ⚠ Layer 4 (API): https://${DOMAIN}/argon → ${#ARGON_PROBE_BODY} bytes, shell or sanitizer tag missing"
    ARGON_PRIMARY_OK=false
fi
EXTRA_PROBES_FAILED=""
for EXTRA_WORKER in ${PHYSPROOF_EXTRA_WORKERS-physproof-argon}; do
    [ -n "$EXTRA_WORKER" ] || continue
    case " $EXTRA_WORKERS_FAILED " in *" $EXTRA_WORKER "*) continue ;; esac
    ARGON_PROBE_BODY=$(curl -s --max-time 20 "https://${EXTRA_WORKER}.thisness.us/" 2>/dev/null || echo "")
    if [[ "$ARGON_PROBE_BODY" == *"<!DOCTYPE html>"* ]] && [[ "$ARGON_PROBE_BODY" == *"dompurify"* ]]; then
        echo "  ✅ Layer 4 (API): https://${EXTRA_WORKER}.thisness.us/ → Argon shell with sanitizer tag"
    else
        echo "  ⚠ Layer 4 (API): https://${EXTRA_WORKER}.thisness.us/ → ${#ARGON_PROBE_BODY} bytes, shell or sanitizer tag missing (hostname routing is outside this script)"
        EXTRA_PROBES_FAILED="$EXTRA_PROBES_FAILED $EXTRA_WORKER"
    fi
done
# Proof Atlas binary: the manifest names the current hash; the blob must come
# back 200, gzip-encoded (the Worker stores it pre-compressed and serves it
# with encodeBody:'manual' because Cloudflare does not compress
# application/octet-stream) and under the 1 MiB budget. Only probed when the
# manifest matches the exact preflight payload; an old or missing atlas is
# not a successful deployment of the current source.
ATLAS_HASH=$(curl -s --max-time 15 "https://${DOMAIN}/api/atlas/manifest/v2" 2>/dev/null | python3 -c 'import json,sys
try:
    m=json.load(sys.stdin); print(m.get("hash","") if m.get("published",True) else "")
except Exception: print("")' 2>/dev/null)
# BEGIN ATLAS HASH VERIFICATION
if [ "$ATLAS_HASH" != "$EXPECTED_ATLAS_HASH" ]; then
    echo "  ❌ Layer 4 (API): atlas hash '${ATLAS_HASH:-missing}' does not match source preflight '$EXPECTED_ATLAS_HASH'"
    LAYER4_OK=false
fi
# END ATLAS HASH VERIFICATION
if [ -n "$ATLAS_HASH" ]; then
    # Measure the bytes actually delivered, not a header: Cloudflare serves this
    # route WITHOUT content-length (verified in production), so the earlier
    # header-derived check treated "no length" as a pass and the size budget
    # silently never ran -- green because blind. curl's size_download is the
    # compressed transfer size when --compressed is NOT used, which is exactly
    # what the budget is about. The headers still carry the encoding assertion,
    # and a floor catches an empty or error body served with a 200.
    ATLAS_PROBE=$(curl -s --max-time 25 -H 'Accept-Encoding: gzip' -o /dev/null \
        -w '%{http_code} %{size_download}' "https://${DOMAIN}/api/atlas/bin/${ATLAS_HASH}" 2>/dev/null) || ATLAS_PROBE="000 0"
    ATLAS_CODE=${ATLAS_PROBE%% *}
    ATLAS_LEN=${ATLAS_PROBE##* }
    ATLAS_ENC=$(curl -sI --max-time 20 -H 'Accept-Encoding: gzip' "https://${DOMAIN}/api/atlas/bin/${ATLAS_HASH}" 2>/dev/null \
        | tr -d '\r' | awk -F': ' 'tolower($1)=="content-encoding" {print tolower($2)}')
    if [ "$ATLAS_CODE" = "200" ] && [ "$ATLAS_ENC" = "gzip" ] && [ "${ATLAS_LEN:-0}" -gt 1000 ] && [ "${ATLAS_LEN:-0}" -le 1048576 ]; then
        echo "  ✅ Layer 4 (API): /api/atlas/bin/${ATLAS_HASH} → 200 gzip ${ATLAS_LEN} bytes (budget 1048576)"
    else
        echo "  ❌ Layer 4 (API): /api/atlas/bin/${ATLAS_HASH} → HTTP ${ATLAS_CODE:-000}, encoding '${ATLAS_ENC:-none}', ${ATLAS_LEN:-0} bytes (expected 200 + gzip, 1 KB < size <= 1 MiB)"
        LAYER4_OK=false
    fi
    PROBE_COUNT=$((PROBE_COUNT + 1))
else
    echo "  ❌ Layer 4 (API): no atlas published — expected $EXPECTED_ATLAS_HASH"
    LAYER4_OK=false
fi
# The hash label and the bin probe above compare no bytes. The complete
# readback, which integrators used to run by hand after a deploy (audit
# 2026-10-31), compares the live v2 manifest, the binary and every detail shard
# with the .proof-atlas files this deploy uploaded, recomputes the bundle hash
# and re-reads the manifest. Any non-zero exit fails Layer 4: 1 = missing or
# different content, 2 = the local reference is invalid, 3 = the live site could
# not be read, which is not a verification either. Exit 3 alone gets a second
# attempt, like probe_route, to ride out an edge flake; it needs a receipt path
# of its own, since the checker never overwrites one. Content and reference
# failures would not change on a re-read.
# BEGIN ATLAS PUBLICATION READBACK
ATLAS_RECEIPT_DIR=$(mktemp -d "${TMPDIR:-/tmp}/atlas-readback-XXXXXX" 2>/dev/null) || ATLAS_RECEIPT_DIR=""
if [ -z "$ATLAS_RECEIPT_DIR" ]; then
    echo "  ❌ Layer 4 (API): Atlas readback not run (no temp directory for its receipt)"
    LAYER4_OK=false
else
    ATLAS_READBACK_TRIES=""
    for ATLAS_READBACK_ATTEMPT in 1 2; do
        ATLAS_RECEIPT="$ATLAS_RECEIPT_DIR/receipt-$ATLAS_READBACK_ATTEMPT.json"
        ATLAS_READBACK_RC=0
        python3 "$PROJECT_DIR/scripts/check-atlas-publication.py" --expected-dir "$ATLAS_DIR" \
            --url "https://${DOMAIN}" --output "$ATLAS_RECEIPT" >/dev/null || ATLAS_READBACK_RC=$?
        if [ "$ATLAS_READBACK_RC" -ne 3 ] || [ "$ATLAS_READBACK_ATTEMPT" = 2 ]; then break; fi
        ATLAS_READBACK_TRIES=", 2 attempts"
        sleep 3
    done
    if [ "$ATLAS_READBACK_RC" -eq 0 ]; then
        echo "  ✅ Layer 4 (API): Atlas readback matches .proof-atlas (manifest, binary, every detail shard)"
        rm -rf "$ATLAS_RECEIPT_DIR"
    else
        echo "  ❌ Layer 4 (API): Atlas readback failed (check-atlas-publication.py exit ${ATLAS_READBACK_RC}${ATLAS_READBACK_TRIES})"
        if [ -s "$ATLAS_RECEIPT" ]; then
            python3 -c 'import json,sys
for i in json.load(open(sys.argv[1])).get("issues", [])[:5]: print("     %s %s: %s" % (i.get("status"), i.get("asset"), i.get("message")))' \
                "$ATLAS_RECEIPT" 2>/dev/null || true
            echo "     receipt: $ATLAS_RECEIPT"
        else
            rm -rf "$ATLAS_RECEIPT_DIR"
        fi
        LAYER4_OK=false
    fi
fi
PROBE_COUNT=$((PROBE_COUNT + 1))
# END ATLAS PUBLICATION READBACK
# Latest session route. Keyed on the newest journal that actually EXISTS on
# disk, not on .session-number.
#
# .session-number holds the CURRENT, in-flight session, whose journal is written
# at close-out. Probing it mid-session asserted that a file nobody has written
# yet is live, so every deploy during a running session failed Layer 4 and made
# `make deploy` exit non-zero — with a message telling the operator the site may
# be broken and to consider rolling back. The deploy was always fine; the check
# was asking the wrong question. A cried-wolf gate is worse than no gate,
# because the next real Layer 4 failure reads as the usual noise.
#
# The journal-file question is the one worth asking: push-dashboard.sh ran just
# above and pushed whatever journals exist, so the newest of those must now be
# retrievable. If it isn't, the sync genuinely failed: it still fails Layer 4,
# and the verdict counts it with the data failures, not the code checks.
LATEST_SESSION=$({ ls "$PROJECT_DIR"/JOURNAL/session-*.md 2>/dev/null || true; } \
    | sed -n 's#.*/session-0*\([0-9][0-9]*\)\.md$#\1#p' \
    | sort -n | tail -1)
LAYER4_ROUTES_OK=$LAYER4_OK  # every Layer 4 check but the newest journal
if [ -n "$LATEST_SESSION" ]; then
    if ! probe_route "/api/session/${LATEST_SESSION}" "json"; then
        LAYER4_OK=false
        case "$DATA_FAILURES" in
            *"newest session journal not served"*) ;;  # the push said so already
            *) DATA_FAILURES="$DATA_FAILURES; newest session journal not served (/api/session/${LATEST_SESSION})" ;;
        esac
    fi
    PROBE_COUNT=$((PROBE_COUNT + 1))
    # Informational only: an in-flight session with no journal yet is the normal
    # mid-session state, never a deploy failure.
    CUR_SESSION=$(tr -cd '0-9' < "$PROJECT_DIR/.session-number" 2>/dev/null || true)
    if [ -n "$CUR_SESSION" ] && [ "$CUR_SESSION" != "$LATEST_SESSION" ]; then
        echo "  ℹ Layer 4 (API): probed session ${LATEST_SESSION} (newest journal on disk); session ${CUR_SESSION} is still in flight"
    fi
else
    echo "  ⚠ Layer 4 (API): no JOURNAL/session-N.md found — skipping /api/session/<latest> probe"
fi

if [ "$LAYER4_OK" = true ]; then
    echo "  ✅ Layer 4 (API routes): $PROBE_COUNT routes OK"
else
    PROD_OK=false
fi

# Layer 5 (s920, design L2 + §3): header freshness, full tier. For every
# header stat it compares the LIVE value with what the push above SHIPPED and
# with a value RE-DERIVED in a sandbox independently of the refresh helper.
# "Verified live" includes "the numbers it shows are the current ones", so any
# non-zero exit fails the deploy verdict: 1 = a FIDELITY / STALE / REGRESSED
# row, 2 = instrument failure (never a pass), 3 = inconclusive only (the tree
# moved since the ship, or a build is running), which is not a verification.
# BEGIN HEADER FRESHNESS GATE
FRESHNESS_CHECK="$PROJECT_DIR/scripts/check-dashboard-freshness.py"
LAYER5_OK=true
if [ -f "$FRESHNESS_CHECK" ]; then
    echo "-> Layer 5: header freshness (live vs shipped vs fresh)..."
    # The check's sandbox copies with GNU cp's --reflink option, which BSD cp
    # (the macOS default) rejects; the check would then exit 2 on every deploy
    # from such a seat. When the cp on PATH lacks it and GNU cp is installed as
    # gcp (Homebrew coreutils), run the check with gcp as its cp. Otherwise
    # name the cause up front. Neither branch changes the verdict below.
    FRESHNESS_PATH="$PATH"
    FRESHNESS_CP_DIR=$(mktemp -d "${TMPDIR:-/tmp}/deploy-freshness-cp-XXXXXX" 2>/dev/null) || FRESHNESS_CP_DIR=""
    if [ -n "$FRESHNESS_CP_DIR" ] && : > "$FRESHNESS_CP_DIR/probe" \
       && ! cp -a --reflink=auto -- "$FRESHNESS_CP_DIR/probe" "$FRESHNESS_CP_DIR/probe.copy" >/dev/null 2>&1; then
        FRESHNESS_GCP=$(command -v gcp 2>/dev/null || true)
        if [ -n "$FRESHNESS_GCP" ] && mkdir -p "$FRESHNESS_CP_DIR/bin" && ln -s "$FRESHNESS_GCP" "$FRESHNESS_CP_DIR/bin/cp"; then
            FRESHNESS_PATH="$FRESHNESS_CP_DIR/bin:$PATH"
            echo "  (cp on this seat has no --reflink option; running the check with GNU cp from $FRESHNESS_GCP)"
        else
            echo "  ⚠ cp on this seat has no GNU --reflink option and gcp is not installed; the check's sandbox copy will fail (exit 2). Install GNU coreutils (brew install coreutils)."
        fi
    fi
    FRESHNESS_RC=0
    PATH="$FRESHNESS_PATH" python3 "$FRESHNESS_CHECK" --tier full --url "https://${DOMAIN}" --root "$PROJECT_DIR" \
        --json "$PROJECT_DIR/.dashboard-freshness.json" || FRESHNESS_RC=$?
    if [ -n "$FRESHNESS_CP_DIR" ]; then rm -rf "$FRESHNESS_CP_DIR"; fi
    case "$FRESHNESS_RC" in
        0) echo "  ✅ Layer 5 (header freshness): every header stat is current" ;;
        1) echo "  ❌ Layer 5 (header freshness): stale, overwritten or rolled-back header stats (exit 1; table above, .dashboard-freshness.json)"
           PROD_OK=false ;;
        2) echo "  ❌ Layer 5 (header freshness): the check itself failed (exit 2, instrument failure; not a pass)"
           PROD_OK=false ;;
        3) echo "  ❌ Layer 5 (header freshness): inconclusive only (exit 3: the tree moved since the push, or a build is running). Re-run: make dashboard-freshness"
           PROD_OK=false ;;
        *) echo "  ❌ Layer 5 (header freshness): unexpected exit $FRESHNESS_RC"
           PROD_OK=false ;;
    esac
    [ "$FRESHNESS_RC" -eq 0 ] || LAYER5_OK=false
else
    echo "  ❌ Layer 5 (header freshness): scripts/check-dashboard-freshness.py is missing, so header freshness is unverified"
    PROD_OK=false
    LAYER5_OK=false
fi
# END HEADER FRESHNESS GATE

# ── Final verdict — gates the exit code ──
# A stale index, missing shell or skipped syntax check only warns, but a clean
# "verified and live" line used to hide them. An extra Worker upload failure
# is a hard failure: an old event writer may still use KV instead of the DO.
# Name them on the verdict line itself. Layer 1 stays off it by design: its
# misses are expected during edge propagation, and Layer 3 checks the same
# markers and gates.
DEPLOY_WARNINGS=""
[ -n "${EXTRA_WORKERS_FAILED:-}" ] && DEPLOY_WARNINGS="$DEPLOY_WARNINGS; extra Worker upload failed:${EXTRA_WORKERS_FAILED:-}"
[ -n "${EXTRA_PROBES_FAILED:-}" ] && DEPLOY_WARNINGS="$DEPLOY_WARNINGS; extra Worker shell missing:${EXTRA_PROBES_FAILED:-}"
[ "${ARGON_PRIMARY_OK:-true}" = true ] || DEPLOY_WARNINGS="$DEPLOY_WARNINGS; /argon shell or sanitizer tag missing on ${DOMAIN}"
[ "${SEARCH_INDEX_OK:-true}" = true ] || DEPLOY_WARNINGS="$DEPLOY_WARNINGS; search index not rebuilt (live index unchanged)"
[ "${DECL_INDEX_OK:-true}" = true ] || DEPLOY_WARNINGS="$DEPLOY_WARNINGS; declaration index not rebuilt (live index unchanged)"
[ "${LAYER2_CHECKED:-true}" = true ] || DEPLOY_WARNINGS="$DEPLOY_WARNINGS; client JS syntax not checked (Layer 2 could not extract it)"
# A deploy that failed only on its data (the push, KV puts, the newest journal)
# failed no check of the deployed code, and rolling the code back would not
# re-send the data: say so instead of the rollback advice. A new gate that sets
# PROD_OK=false must also clear one of these three flags.
SITE_CHECKS_OK=true
[ "${CODE_CHECKS_OK:-true}" = true ] && [ "${LAYER4_ROUTES_OK:-true}" = true ] && [ "${LAYER5_OK:-true}" = true ] \
    || SITE_CHECKS_OK=false
if [ -n "${EXTRA_WORKERS_FAILED:-}" ]; then
    echo "-> ❌ POST-DEPLOY VERIFICATION FAILED: live-event namespace cutover incomplete"
    echo "   Extra Worker upload failed:${EXTRA_WORKERS_FAILED}. An old writer may still use the legacy store."
    echo "   Quiesce event writers, repair the extra upload, then reconcile any legacy-only events before resuming."
    [ -z "${DATA_FAILURES:-}" ] || echo "   Data publication failed too: ${DATA_FAILURES#; }"
    exit 2
elif [ "$PROD_OK" = true ] && [ -n "$DEPLOY_WARNINGS" ]; then
    echo "-> ⚠ Dashboard verified and live at https://${DOMAIN}/, with warnings: ${DEPLOY_WARNINGS#; }"
elif [ "$PROD_OK" = true ]; then
    echo "-> ✅ Dashboard verified and live at https://${DOMAIN}/"
elif [ -n "${DATA_FAILURES:-}" ] && [ "$SITE_CHECKS_OK" = true ]; then
    echo "-> ❌ POST-DEPLOY VERIFICATION FAILED: data publication: ${DATA_FAILURES#; }"
    echo "   No check of the deployed code failed (client JS, browser render, the other API routes, header freshness); a rollback would not re-send this data."
    echo "   Re-run make deploy (or bash scripts/push-dashboard.sh for the data alone) and confirm the data lands."
    [ -z "$DEPLOY_WARNINGS" ] || echo "   Warnings: ${DEPLOY_WARNINGS#; }"
    exit 2
else
    echo "-> ❌ POST-DEPLOY VERIFICATION FAILED"
    [ -z "${DATA_FAILURES:-}" ] || echo "   Data publication failed too: ${DATA_FAILURES#; }"
    [ -z "$DEPLOY_WARNINGS" ] || echo "   Warnings: ${DEPLOY_WARNINGS#; }"
    echo "   The site may be broken. Check https://${DOMAIN}/ immediately."
    echo "   To rollback: git stash dashboard changes, rebuild, redeploy."
    exit 2
fi
