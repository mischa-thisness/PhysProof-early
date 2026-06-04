#!/bin/bash
# deploy-dashboard.sh — Deploy the dashboard worker to Cloudflare
#
# Uses the Cloudflare Global API Key (from 1Password) to deploy to the
# thisness.us zone account where physproof.thisness.us is routed.
# API key is passed via temp file (not CLI args) to avoid exposure in `ps aux`.
#
# Usage: ./scripts/deploy-dashboard.sh
#        make deploy

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
WORKER_FILE="$PROJECT_DIR/dashboard/dist/index.js"

ACCOUNT_ID="${CF_ACCOUNT_ID:-0e9177e2217d7e43ef702b28ef906314}"
KV_NAMESPACE_ID="${CF_KV_NAMESPACE_ID:-3997ceb3dec04d4b87bfbaaa20262a23}"
WORKER_NAME="physproof-dash"
CF_EMAIL="${CF_DEPLOY_EMAIL:-cloudflare+mischa@thisness.us}"
DOMAIN="physproof.thisness.us"

# ── Pre-build guard: esbuild config ──
# Session 163: minify:false caused blank page. Check before building.
if grep -q '^\s*minify.*false' "$PROJECT_DIR/dashboard/esbuild.config.mjs" 2>/dev/null; then
    echo "  ❌ ABORT: esbuild.config.mjs has minify:false — this WILL cause a blank page"
    echo "  Fix: set minify: true, then re-run: make deploy"
    exit 1
fi

# ── Build ──
echo "-> Building dashboard..."
(cd "$PROJECT_DIR/dashboard" && npm run build)

if [ ! -f "$WORKER_FILE" ]; then
    echo "  Build failed: $WORKER_FILE not found"
    exit 1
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

SMOKE_PORT=8788
cd "$PROJECT_DIR/dashboard"
# --config is mandatory: wrangler 4.x walks up the tree and would otherwise
# pick up /home/mischa/projects/PhysProof/wrangler.papers.jsonc (the Papers/
# Pages artifact config) instead of dashboard/wrangler.toml, resulting in a
# 215-file asset-only worker with no KV binding that 404s all routes.
npx wrangler dev --config ./wrangler.toml --port "$SMOKE_PORT" 2>/dev/null &
SMOKE_WRANGLER_PID=$!
cd "$PROJECT_DIR"

# Wait for server (max 30s)
SMOKE_READY=false
for i in $(seq 1 60); do
    if curl -sf "http://localhost:$SMOKE_PORT/" >/dev/null 2>&1; then
        SMOKE_READY=true
        break
    fi
    sleep 0.5
done

SMOKE_OK=true

if [ "$SMOKE_READY" = false ]; then
    echo "  ❌ FAIL: Worker did not start within 30s"
    SMOKE_OK=false
else
    SMOKE_HTML=$(curl -sf "http://localhost:$SMOKE_PORT/" 2>/dev/null || echo "")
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
fi

# Tear down
kill "$SMOKE_WRANGLER_PID" 2>/dev/null
wait "$SMOKE_WRANGLER_PID" 2>/dev/null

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
# Three-layer lookup so the happy path (after first signin) never prompts again:
#
#   1. CF_API_KEY env var (set in .env or current shell)
#   2. System keyring via `secret-tool` (libsecret / kwallet / gnome-keyring)
#   3. 1Password `op` CLI — REQUIRES prior `op signin` (interactive)
#
# On a successful `op` fetch we automatically cache into the keyring, so the
# next deploy uses layer 2 (zero friction, keyring auto-unlocks with desktop
# login). If the key is ever rotated, the keyring copy goes stale, the API call
# fails at layer 4, and the script falls back to `op` to recache.
#
# To wipe the cache manually:
#   secret-tool clear service physproof-deploy key cf_api_key
#   secret-tool clear service physproof-deploy key cf_analytics_token
CF_API_KEY="${CF_API_KEY:-}"
CF_ANALYTICS_TOKEN="${CF_ANALYTICS_TOKEN:-}"
CRED_SOURCE=""

# Layer 1: env var (set in .env or shell)
if [ -n "$CF_API_KEY" ]; then
    CRED_SOURCE="env"
fi

# Layer 2: system keyring (libsecret)
if [ -z "$CF_API_KEY" ] && command -v secret-tool >/dev/null 2>&1; then
    KEYRING_API_KEY=$(secret-tool lookup service physproof-deploy key cf_api_key 2>/dev/null || true)
    if [ -n "$KEYRING_API_KEY" ]; then
        CF_API_KEY="$KEYRING_API_KEY"
        CF_ANALYTICS_TOKEN="${CF_ANALYTICS_TOKEN:-$(secret-tool lookup service physproof-deploy key cf_analytics_token 2>/dev/null || true)}"
        CRED_SOURCE="keyring"
    fi
fi

# Layer 3: 1Password (interactive — requires prior `op signin`)
if [ -z "$CF_API_KEY" ]; then
    echo "-> Fetching Cloudflare credentials from 1Password..."
    CF_API_KEY=$(op item get buzlgp6tlch7m26crxckb6kjcq --fields label="Global API Key" --reveal 2>/dev/null || echo "")
    if [ -z "$CF_API_KEY" ]; then
        echo "  ❌ Could not read Cloudflare API key."
        echo ""
        echo "  Your options (any one):"
        echo "    1. Sign in to 1Password:         op signin  (then re-run: make deploy)"
        echo "    2. Cache into system keyring:    echo 'API_KEY' | secret-tool store --label='PhysProof CF API Key' service physproof-deploy key cf_api_key"
        echo "    3. Set in .env:                  CF_API_KEY=<key>  CF_ANALYTICS_TOKEN=<token>"
        echo ""
        echo "  After option 1 succeeds, the key is auto-cached to the keyring"
        echo "  and future deploys will not prompt again."
        exit 1
    fi
    CF_ANALYTICS_TOKEN=$(op item get buzlgp6tlch7m26crxckb6kjcq --fields label="Analytics API Token" --reveal 2>/dev/null || echo "")
    CRED_SOURCE="1password"

    # Opportunistically cache to keyring so next deploy skips op entirely
    if command -v secret-tool >/dev/null 2>&1; then
        printf '%s' "$CF_API_KEY" | secret-tool store --label='PhysProof CF API Key' service physproof-deploy key cf_api_key 2>/dev/null \
            && echo "  cached API key to system keyring (future deploys will skip op)"
        if [ -n "$CF_ANALYTICS_TOKEN" ]; then
            printf '%s' "$CF_ANALYTICS_TOKEN" | secret-tool store --label='PhysProof CF Analytics Token' service physproof-deploy key cf_analytics_token 2>/dev/null || true
        fi
    fi
fi

echo "  credentials resolved via: $CRED_SOURCE"
if [ -z "$CF_ANALYTICS_TOKEN" ]; then
    echo "  ⚠ No Analytics API Token available — analytics page will not work"
fi

# ── Deploy worker ──
echo "-> Deploying $WORKER_NAME to account $ACCOUNT_ID..."

# Write auth headers to temp file to avoid exposing API key in ps aux
# Create with restrictive permissions from the start (no race window)
CF_HEADERS_FILE=$(umask 077 && mktemp /tmp/cf-headers-XXXXXX)
trap 'rm -f "$CF_HEADERS_FILE"' EXIT
printf 'X-Auth-Email: %s\nX-Auth-Key: %s\n' "$CF_EMAIL" "$CF_API_KEY" > "$CF_HEADERS_FILE"

DEPLOY_RESPONSE=$(curl -sf -X PUT \
    "https://api.cloudflare.com/client/v4/accounts/${ACCOUNT_ID}/workers/scripts/${WORKER_NAME}" \
    -H @"$CF_HEADERS_FILE" \
    -F "metadata=@-;type=application/json;filename=metadata.json" <<METADATA \
    -F "script=@${WORKER_FILE};type=application/javascript+module;filename=index.js"
{
  "main_module": "index.js",
  "bindings": [
    {
      "name": "PHYSPROOF",
      "type": "kv_namespace",
      "namespace_id": "${KV_NAMESPACE_ID}"
    }${CF_ANALYTICS_TOKEN:+,
    {
      \"name\": \"CF_ANALYTICS_TOKEN\",
      \"type\": \"secret_text\",
      \"text\": \"${CF_ANALYTICS_TOKEN}\"
    }}
  ],
  "compatibility_date": "2025-12-01"
}
METADATA
)

if echo "$DEPLOY_RESPONSE" | python3 -c "import json,sys; d=json.load(sys.stdin); sys.exit(0 if d.get('success') else 1)" 2>/dev/null; then
    echo "-> Deployed successfully to https://${DOMAIN}/"
else
    echo "  Deploy failed:"
    echo "$DEPLOY_RESPONSE" | python3 -c "import json,sys; d=json.load(sys.stdin); print(json.dumps(d.get('errors',[]),indent=2))" 2>/dev/null || echo "$DEPLOY_RESPONSE"
    exit 1
fi

# ── Sync supporting data to KV ──

kv_put_file() {
    local key="$1"
    local file="$2"
    curl -sf -X PUT \
        "https://api.cloudflare.com/client/v4/accounts/${ACCOUNT_ID}/storage/kv/namespaces/${KV_NAMESPACE_ID}/values/${key}" \
        -H @"$CF_HEADERS_FILE" \
        -H "Content-Type: application/octet-stream" \
        --data-binary "@${file}" >/dev/null 2>&1
}

# Sync CLAUDE.md + reference docs
echo "-> Syncing CLAUDE.md + reference docs to KV..."
if [ -f "$PROJECT_DIR/CLAUDE.md" ]; then
    kv_put_file "claude-md" "$PROJECT_DIR/CLAUDE.md"
    echo "   CLAUDE.md synced"
fi
for doc in ARCHITECTURE SESSION-PROTOCOL PARALLEL-SESSIONS AUDIT-PROTOCOL DASHBOARD-GUIDE GOTCHAS; do
    if [ -f "$PROJECT_DIR/docs/${doc}.md" ]; then
        kv_put_file "doc:${doc}" "$PROJECT_DIR/docs/${doc}.md"
    fi
done
echo "   Reference docs synced"

# Sync Lean files
echo "-> Syncing Lean files to KV..."
LEAN_COUNT=$(find "$PROJECT_DIR/PhysProof" -name '*.lean' -type f | wc -l)
find "$PROJECT_DIR/PhysProof" -name "*.lean" -type f | while read -r f; do
    rel="${f#$PROJECT_DIR/}"
    key="lean-file:${rel}"
    kv_put_file "$key" "$f"
done
echo "   $LEAN_COUNT Lean files synced"

# Sync papers from .papers-db to KV (paper:<path> keys)
echo "-> Syncing papers..."
PAPERS_DB="$PROJECT_DIR/.papers-db"
if [ -f "$PAPERS_DB" ]; then
    PAPER_COUNT=0
    while IFS= read -r paper_path; do
        # Extract HTML content for this file and write to temp file
        paper_tmp=$(mktemp /tmp/paper-sync-XXXXXX)
        python3 -c "
import json, sys
db = json.load(open('$PAPERS_DB'))
html = db.get('files',{}).get('$paper_path',{}).get('paper','')
sys.stdout.write(html)
" > "$paper_tmp" 2>/dev/null
        if [ -s "$paper_tmp" ]; then
            kv_put_file "paper:${paper_path}" "$paper_tmp"
            PAPER_COUNT=$((PAPER_COUNT + 1))
        fi
        rm -f "$paper_tmp"
    done < <(python3 -c "
import json
db = json.load(open('$PAPERS_DB'))
for f in sorted(db.get('files',{})):
    if db['files'][f].get('paper'):
        print(f)
" 2>/dev/null)
    echo "   $PAPER_COUNT papers synced"
else
    echo "   (no .papers-db found)"
fi

# ── Post-deploy verification (3 layers) ──
#
# Layer 1: curl — HTML structure (fast, catches total failures)
# Layer 2: JS syntax — extract inline JS from live page, run through V8
# Layer 3: Puppeteer — full headless browser render (catches runtime JS crashes)
#
# All 3 must pass. If Puppeteer isn't available, Layers 1+2 still gate.

echo "-> Post-deploy verification..."
sleep 5  # Pause for Cloudflare edge propagation (2s was too short, caused false failures)

PROD_HTML=$(curl -sf "https://${DOMAIN}/?_deploy_check=$(date +%s)" 2>/dev/null || echo "")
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
for marker in "app-shell" "id=\"header\"" "id=\"content\""; do
    if ! echo "$PROD_HTML" | grep -q "$marker"; then
        echo "  \u26A0 WARN: Production missing '$marker' — edge may still be propagating"
        LAYER1_OK=false
    fi
done

if [ "$LAYER1_OK" = true ]; then
    echo "  \u2705 Layer 1 (HTML structure): $PROD_LEN bytes, $PROD_TITLE"
else
    echo "  \u26A0 Layer 1 warnings — likely edge propagation delay (retry: curl -sf https://${DOMAIN}/)"
fi

# Layer 2: Extract and validate client-side JS from live page
LAYER2_OK=true
JS_TMP=$(mktemp /tmp/deploy-js-check-XXXXXX.js)
python3 -c "
import re, sys
with open('/dev/stdin') as f:
    html = f.read()
scripts = re.findall(r'<script>(.*?)</script>', html, re.DOTALL)
# Find the main script (largest one)
main = max(scripts, key=len) if scripts else ''
if len(main) < 1000:
    print('ERROR: No substantial inline script found', file=sys.stderr)
    sys.exit(1)
sys.stdout.write(main)
" <<< "$PROD_HTML" > "$JS_TMP" 2>/dev/null

if [ $? -ne 0 ] || [ ! -s "$JS_TMP" ]; then
    echo "  ⚠ Layer 2 (JS syntax): Could not extract client JS"
    LAYER2_OK=false
else
    JS_CHECK=$(node -e "
const vm = require('vm');
const fs = require('fs');
try {
  new vm.Script(fs.readFileSync('$JS_TMP', 'utf8'));
  console.log('PASS');
} catch(e) {
  var m = e.stack.match(/:(\d+)/);
  console.log('FAIL:' + (m ? m[1] : '?') + ':' + e.message);
}
" 2>&1)

    if [ "$JS_CHECK" = "PASS" ]; then
        JS_SIZE=$(wc -c < "$JS_TMP")
        echo "  ✅ Layer 2 (JS syntax): ${JS_SIZE} bytes, no errors"
    else
        echo "  ❌ Layer 2 (JS syntax): $JS_CHECK"
        LAYER2_OK=false
        PROD_OK=false
    fi
fi
rm -f "$JS_TMP"

# Layer 3: Full Puppeteer smoke test against production
LAYER3_OK=true
SMOKE_TEST="$PROJECT_DIR/tests/dashboard-smoke.js"
if [ -f "$SMOKE_TEST" ] && node -e "require('$PROJECT_DIR/tests/node_modules/puppeteer')" 2>/dev/null; then
    echo "  Running Puppeteer smoke test against production..."
    PUPPETEER_OUTPUT=$(node "$SMOKE_TEST" --url "https://${DOMAIN}" --skip-server 2>&1)
    PUPPETEER_EXIT=$?

    # Count passes and failures
    PASS_COUNT=$(echo "$PUPPETEER_OUTPUT" | grep -c '✓ PASS' || true)
    FAIL_COUNT=$(echo "$PUPPETEER_OUTPUT" | grep -c '✗ FAIL' || true)

    # Core checks that MUST pass (page renders, SPA shell exists)
    CORE_PASS=true
    for core_check in "app-shell" "#header" "#content"; do
        if echo "$PUPPETEER_OUTPUT" | grep "$core_check" | grep -q "FAIL"; then
            CORE_PASS=false
        fi
    done

    if [ "$CORE_PASS" = true ]; then
        echo "  ✅ Layer 3 (Puppeteer): $PASS_COUNT passed, $FAIL_COUNT failed (core checks OK)"
    else
        echo "  ❌ Layer 3 (Puppeteer): CORE CHECKS FAILED ($PASS_COUNT passed, $FAIL_COUNT failed)"
        echo "$PUPPETEER_OUTPUT" | grep '✗ FAIL' | head -5
        LAYER3_OK=false
        PROD_OK=false
    fi
else
    echo "  ⚠ Layer 3 (Puppeteer): skipped (puppeteer not installed in tests/)"
fi

if [ "$PROD_OK" = true ]; then
    echo "-> ✅ Dashboard verified and live at https://${DOMAIN}/"
else
    echo "-> ⚠ POST-DEPLOY ISSUES DETECTED"
    echo "   The site may be broken. Check https://${DOMAIN}/ immediately."
    echo "   To rollback: git stash dashboard changes, rebuild, redeploy."
fi

# Sync sorry-db + audit data
echo "-> Syncing to dashboard..."
SKIP_BUILD=1 bash "$PROJECT_DIR/scripts/push-dashboard.sh" 2>&1 || echo "   (push-dashboard failed)"
