#!/bin/bash
# push-dashboard.sh — Push current state to the PhysProof dashboard
#
# Usage: ./scripts/push-dashboard.sh
# Called automatically by end-session.sh, or run manually.
#
# Requires .env in project root (git-ignored):
#   PHYSPROOF_DASH_URL=https://physproof.thisness.us
#   PHYSPROOF_SYNC_KEY=<sync key>
#
# To deploy code changes to the dashboard itself, use: make deploy

set -euo pipefail

# Load .env if present
if [ -f .env ]; then
    set -a
    source .env
    set +a
fi

DASH_URL="${PHYSPROOF_DASH_URL:-}"
SYNC_KEY="${PHYSPROOF_SYNC_KEY:-}"

if [ -z "$DASH_URL" ]; then
    echo "⚠ PHYSPROOF_DASH_URL not set. Skipping dashboard sync."
    echo "  Set it in .env or your shell profile."
    exit 0
fi

if [ -z "$SYNC_KEY" ]; then
    echo "⚠ PHYSPROOF_SYNC_KEY not set. Skipping dashboard sync."
    exit 0
fi

# Reject non-HTTPS URLs to avoid sending SYNC_KEY in plaintext
case "$DASH_URL" in
    https://*) ;;
    *)
        echo "⚠ PHYSPROOF_DASH_URL must use https://. Skipping."
        exit 0
        ;;
esac

echo "-> Syncing to dashboard..."

# Gather state (skip lake build if SKIP_BUILD is set — used by post-commit hook)
BUILD_STATUS="${BUILD_STATUS:-unknown}"
if [ -z "${SKIP_BUILD:-}" ]; then
    if bash scripts/lake-build.sh 2>&1 | grep -qE "^error:|: error:"; then
        BUILD_STATUS="broken"
    else
        BUILD_STATUS="clean"
    fi
fi

GIT_HASH=$(git rev-parse --short HEAD 2>/dev/null || echo "unknown")

# Build payload to temp file to avoid shell quoting issues with large JSON
PAYLOAD_FILE=$(mktemp /tmp/physproof-sync-XXXXXX.json)
CLEANUP_FILES="$PAYLOAD_FILE"
trap 'rm -f $CLEANUP_FILES' EXIT

PAYLOAD_FILE="$PAYLOAD_FILE" BUILD_STATUS="$BUILD_STATUS" GIT_HASH="$GIT_HASH" python3 -c "
import json, sys, os

sorry_db = {'stats': {}, 'sorrys': []}
if os.path.isfile('.sorry-db'):
    with open('.sorry-db') as f:
        sorry_db = json.load(f)

audit_db = {}
if os.path.isfile('.audit-db'):
    with open('.audit-db') as f:
        audit_db = json.load(f)

claude_md = ''
if os.path.isfile('CLAUDE.md'):
    with open('CLAUDE.md') as f:
        claude_md = f.read()[:50000]

readme = ''
if os.path.isfile('README.md'):
    with open('README.md') as f:
        readme = f.read()[:50000]

fun100 = ''
if os.path.isfile('FUN-100-DONE.md'):
    with open('FUN-100-DONE.md') as f:
        fun100 = f.read()

crazy200 = ''
if os.path.isfile('CRAZY-200-DONE.md'):
    with open('CRAZY-200-DONE.md') as f:
        crazy200 = f.read()

curious300 = ''
if os.path.isfile('CURIOUS-300-DONE.md'):
    with open('CURIOUS-300-DONE.md') as f:
        curious300 = f.read()

deep400 = ''
if os.path.isfile('DEEP-400-DONE.md'):
    with open('DEEP-400-DONE.md') as f:
        deep400 = f.read()

references = {}
if os.path.isfile('.references-db'):
    with open('.references-db') as f:
        references = json.load(f)

narratives = {}
if os.path.isfile('.narratives-db'):
    with open('.narratives-db') as f:
        narratives = json.load(f)

payload = {
    'sorry_db': sorry_db,
    'audit': audit_db,
    'build_status': os.environ.get('BUILD_STATUS', 'unknown'),
    'git_hash': os.environ.get('GIT_HASH', 'unknown'),
    'claude_md': claude_md,
    'readme': readme,
    'fun100': fun100,
    'crazy200': crazy200,
    'curious300': curious300,
    'deep400': deep400,
    'references': references,
    'narratives': narratives,
}
with open(os.environ['PAYLOAD_FILE'], 'w') as f:
    json.dump(payload, f)
" 2>/dev/null

if [ ! -s "$PAYLOAD_FILE" ]; then
    echo "  Failed to build payload. Skipping."
    exit 1
fi

# Cloudflare KV values have a 25MB limit. Fail at 5MB as a safety net.
PAYLOAD_SIZE=$(stat -c%s "$PAYLOAD_FILE" 2>/dev/null || stat -f%z "$PAYLOAD_FILE" 2>/dev/null || echo 0)
if [ "$PAYLOAD_SIZE" -gt 5242880 ]; then
    echo "  ❌ Payload too large (${PAYLOAD_SIZE} bytes > 5MB). Truncate CLAUDE.md or sorry-db."
    exit 1
fi

# Resolve DNS via Cloudflare to avoid local DNS overrides
DASH_HOST=$(echo "$DASH_URL" | sed 's|https://||;s|/.*||')
DASH_IP=$(dig +short "$DASH_HOST" @1.1.1.1 2>/dev/null | head -1)
RESOLVE_OPT=""
if [ -n "$DASH_IP" ]; then
    RESOLVE_OPT="--resolve ${DASH_HOST}:443:${DASH_IP}"
fi
export _RESOLVE_OPT="$RESOLVE_OPT"

# Push to worker
RESPONSE=$(curl -s -w "\n%{http_code}" $RESOLVE_OPT -X POST "${DASH_URL}/api/sync" \
    -H "Content-Type: application/json" \
    -H "X-Sync-Key: ${SYNC_KEY}" \
    -d "@${PAYLOAD_FILE}" 2>/dev/null || echo -e "\n000")

HTTP_CODE=$(echo "$RESPONSE" | tail -1)
BODY=$(echo "$RESPONSE" | head -1)

if [ "$HTTP_CODE" = "200" ]; then
    echo "  ✅ Dashboard synced (${DASH_URL})"
else
    echo "  ❌ Sync failed (HTTP $HTTP_CODE): $BODY"
fi

# Bridge .claude/sessions/ → JOURNAL/ (skip if already done by caller)
if [ -z "${SKIP_BRIDGE:-}" ]; then
    python3 scripts/bridge-journals.py 2>/dev/null || true
fi

# Push ALL session journals with full markdown content (single bulk request)
# Skip if SKIP_JOURNALS is set (used by start-session.sh — journals haven't changed)
if [ -n "${SKIP_JOURNALS:-}" ]; then
    echo "-> Skipping journal push (SKIP_JOURNALS set)"
    exit 0
fi
echo "-> Pushing session journals..."
# Use a temp file for the Python script to avoid bash double-quote escaping
# issues with embedded \\n in curl -w and split() arguments.
PUSH_SCRIPT=$(mktemp /tmp/physproof-push-XXXXXX.py)
CLEANUP_FILES="$CLEANUP_FILES $PUSH_SCRIPT"
cat > "$PUSH_SCRIPT" << 'PUSH_PY'
import json, glob, re, os, subprocess, sys
# This script runs from project root; scripts/ is where journal_utils lives
sys.path.insert(0, os.path.join(os.getcwd(), 'scripts'))
from journal_utils import extract_proved_count, extract_goal

files = sorted(glob.glob('JOURNAL/session-*.md'))
if not files:
    print('  No session journals found')
    sys.exit(0)

dash_url = os.environ.get('PHYSPROOF_DASH_URL', '')
sync_key = os.environ.get('PHYSPROOF_SYNC_KEY', '')

if not dash_url or not sync_key:
    print('  ⚠ DASH_URL or SYNC_KEY not set, skipping journal push')
    sys.exit(0)

entries = []
for path in files:
    m = re.search(r'session-(\d+)', path)
    if not m:
        continue
    sid = m.group(1)
    with open(path) as f:
        content = f.read()
    goal = extract_goal(content)
    proved = extract_proved_count(content)
    # Check for companion SVG
    svg_path = path.replace('.md', '.svg')
    svg_content = ''
    if os.path.exists(svg_path):
        with open(svg_path) as sf:
            svg_content = sf.read()
    entries.append({
        'session_id': sid,
        'goal': goal,
        'markdown': content,
        'sorrys_proved': proved,
        'svg': svg_content,
    })

entries.sort(key=lambda e: e['session_id'])

# Push in chunks to avoid 2MB request limit (102 sessions + SVGs > 2MB)
import tempfile, math
CHUNK_SIZE = 15  # ~15 sessions per chunk keeps well under 2MB
chunks = [entries[i:i+CHUNK_SIZE] for i in range(0, len(entries), CHUNK_SIZE)]
resolve_opt = os.environ.get('_RESOLVE_OPT', '')
total_pushed = 0
total_failed = 0

for ci, chunk in enumerate(chunks):
    payload = json.dumps({'sessions': chunk})
    payload_file = tempfile.NamedTemporaryFile(
        mode='w', suffix='.json', prefix='physproof-journals-', delete=False)
    payload_file.write(payload)
    payload_file.close()

    cmd = ['curl', '-s', '-w', '\n%{http_code}']
    if resolve_opt:
        cmd += resolve_opt.split()
    cmd += ['-X', 'POST',
           dash_url + '/api/session',
           '-H', 'Content-Type: application/json',
           '-H', 'X-Sync-Key: ' + sync_key,
           '-d', '@' + payload_file.name]
    try:
        r = subprocess.run(cmd, capture_output=True, timeout=30, text=True)
        lines = r.stdout.strip().split('\n')
        code = lines[-1] if lines else '?'
        if code == '200':
            total_pushed += len(chunk)
        else:
            total_failed += len(chunk)
            print(f'  ⚠ Chunk {ci+1}/{len(chunks)} failed (HTTP {code})')
    except Exception as e:
        total_failed += len(chunk)
        print(f'  ⚠ Chunk {ci+1}/{len(chunks)} error: {e}')
    finally:
        os.unlink(payload_file.name)

if total_failed == 0:
    print(f'  ✅ Pushed {total_pushed} session journals ({len(chunks)} chunks)')
else:
    print(f'  ⚠ Pushed {total_pushed}/{total_pushed+total_failed} journals ({total_failed} failed)')
PUSH_PY
python3 "$PUSH_SCRIPT" || echo "  Session journal push failed"

# Push Hypothesis annotations if inbox exists
if [ -f ".hypothesis-inbox.json" ]; then
    echo "-> Pushing Hypothesis annotations..."
    ANN_PAYLOAD_FILE=$(mktemp /tmp/physproof-annotations-XXXXXX.json)
    export ANN_PAYLOAD_FILE
    CLEANUP_FILES="$CLEANUP_FILES $ANN_PAYLOAD_FILE"

    python3 -c "
import json, os, hashlib

inbox_path = '.hypothesis-inbox.json'
with open(inbox_path) as f:
    raw = json.load(f)

annotations = []
for ann in raw:
    doc = ann.get('document', {})
    titles = doc.get('title', [])
    # Extract quote from selectors
    quote = ''
    for target in ann.get('target', []):
        for sel in target.get('selector', []):
            if sel.get('type') == 'TextQuoteSelector':
                quote = sel.get('exact', '')
                break
    annotations.append({
        'id': ann.get('id', hashlib.md5(ann.get('uri', '').encode()).hexdigest()[:12]),
        'uri': ann.get('uri', ''),
        'doc_title': titles[0] if titles else '',
        'quote': quote,
        'comment': ann.get('text', '').strip(),
        'created': ann.get('created', '')[:10],
        'tags': [t for t in ann.get('tags', []) if t not in ('phys', 'phys-ingested')],
        'source_context': ann.get('source_context', {}),
        'relevance': ann.get('relevance', None),
        'session_id': '',
    })

with open(os.environ['ANN_PAYLOAD_FILE'], 'w') as f:
    json.dump({'annotations': annotations}, f)
" 2>/dev/null

    if [ -s "$ANN_PAYLOAD_FILE" ]; then
        ANN_RESPONSE=$(curl -s -w "\n%{http_code}" $RESOLVE_OPT -X POST "${DASH_URL}/api/annotations" \
            -H "Content-Type: application/json" \
            -H "X-Sync-Key: ${SYNC_KEY}" \
            -d "@${ANN_PAYLOAD_FILE}" 2>/dev/null || echo -e "\n000")
        ANN_CODE=$(echo "$ANN_RESPONSE" | tail -1)
        if [ "$ANN_CODE" = "200" ]; then
            echo "  ✅ Annotations synced"
        else
            echo "  ⚠ Annotation sync failed (HTTP $ANN_CODE)"
        fi
    fi
fi
