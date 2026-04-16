#!/bin/bash
# sync-nature.sh — Lightweight sync of Claude.Nature.md to dashboard KV
#
# Pushes just the nature file + metadata to /api/claude-nature (POST).
# Safe to call from post-commit hooks — fast, no side effects on other KV keys.
#
# Usage: ./scripts/sync-nature.sh
# Called automatically by post-commit hook when Claude.Nature.md changes.

set -uo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(cd "$DIR/.." && pwd)"

# Load .env
if [ -f "$PROJECT_DIR/.env" ]; then
    set -a
    source "$PROJECT_DIR/.env"
    set +a
fi

DASH_URL="${PHYSPROOF_DASH_URL:-}"
SYNC_KEY="${PHYSPROOF_SYNC_KEY:-}"

if [ -z "$DASH_URL" ] || [ -z "$SYNC_KEY" ]; then
    exit 0  # Silent skip — no creds, no sync
fi

NATURE_FILE="$PROJECT_DIR/Claude.Nature.md"
if [ ! -f "$NATURE_FILE" ]; then
    exit 0
fi

# Build metadata + payload via Python (reuses push-dashboard.sh logic)
cd "$PROJECT_DIR"
PAYLOAD=$(python3 -c "
import json, os, subprocess, sys
from datetime import datetime

nature_file = 'Claude.Nature.md'
with open(nature_file) as f:
    content = f.read()[:260000]

meta = {
    'updated_at': datetime.now().isoformat(),
    'added_lines': 0, 'removed_lines': 0,
    'added_sections': [], 'removed_sections': [],
    'changed_sections': [], 'is_new': False, 'mtime_iso': '',
}

try:
    meta['mtime_iso'] = datetime.fromtimestamp(os.path.getmtime(nature_file)).isoformat()
except Exception:
    pass

def _headings(text):
    hs = []
    for line in text.splitlines():
        s = line.rstrip()
        if s.startswith('### '):
            hs.append(('h3', s[4:].strip()))
        elif s.startswith('## '):
            hs.append(('h2', s[3:].strip()))
    return hs

cur_headings = _headings(content)

# Get previous version for diff
head_text = ''
try:
    head_text = subprocess.check_output(
        ['git', 'show', 'HEAD:Claude.Nature.md'],
        stderr=subprocess.DEVNULL, timeout=5).decode('utf-8', 'replace')
except Exception:
    pass

prev_text = ''
if head_text and content.strip() != head_text.strip():
    prev_text = head_text
else:
    try:
        log_out = subprocess.check_output(
            ['git', 'log', '-n', '2', '--pretty=format:%H', '--', 'Claude.Nature.md'],
            stderr=subprocess.DEVNULL, timeout=5).decode('utf-8', 'replace')
        commits = [c for c in log_out.strip().split('\n') if c]
        if len(commits) >= 2:
            prev_text = subprocess.check_output(
                ['git', 'show', f'{commits[1]}:Claude.Nature.md'],
                stderr=subprocess.DEVNULL, timeout=5).decode('utf-8', 'replace')
    except Exception:
        pass

if not prev_text:
    meta['is_new'] = True
    meta['added_lines'] = len(content.splitlines())
    meta['added_sections'] = [h[1] for h in cur_headings]
else:
    prev_headings = _headings(prev_text)
    cur_set = {h[1]: h[0] for h in cur_headings}
    prev_set = {h[1]: h[0] for h in prev_headings}
    meta['added_sections'] = [h for h in cur_set if h not in prev_set]
    meta['removed_sections'] = [h for h in prev_set if h not in cur_set]
    import difflib
    diff = list(difflib.unified_diff(
        prev_text.splitlines(), content.splitlines(), lineterm='', n=0))
    meta['added_lines'] = sum(1 for l in diff if l.startswith('+') and not l.startswith('+++'))
    meta['removed_lines'] = sum(1 for l in diff if l.startswith('-') and not l.startswith('---'))
    def _slice_by_h3(text):
        out = {}
        cur_name, cur_buf = None, []
        for line in text.splitlines():
            if line.startswith('### '):
                if cur_name is not None:
                    out[cur_name] = '\n'.join(cur_buf)
                cur_name = line[4:].strip()
                cur_buf = []
            elif cur_name is not None:
                cur_buf.append(line)
        if cur_name is not None:
            out[cur_name] = '\n'.join(cur_buf)
        return out
    prev_slices = _slice_by_h3(prev_text)
    cur_slices = _slice_by_h3(content)
    changed = []
    for name, body in cur_slices.items():
        if name in prev_slices and prev_slices[name] != body \
           and name not in meta['added_sections']:
            changed.append(name)
    meta['changed_sections'] = changed

print(json.dumps({'content': content, 'meta': meta}))
" 2>/dev/null) || exit 0

# POST to dedicated endpoint
HTTP_CODE=$(printf 'X-Sync-Key: %s\n' "$SYNC_KEY" | curl -s -X POST "${DASH_URL}/api/claude-nature" \
    -H "Content-Type: application/json" \
    -H @- \
    -d "$PAYLOAD" \
    --max-time 8 \
    -o /dev/null \
    -w '%{http_code}' 2>/dev/null) || true

if [ "$HTTP_CODE" = "200" ]; then
    echo "  Claude.Nature.md synced to dashboard"
else
    echo "  Claude.Nature.md sync failed (HTTP $HTTP_CODE)" >&2
fi
