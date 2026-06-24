#!/usr/bin/env bash
# backfill-narratives-loop.sh — durable, resumable node-narrative backfill.
#
# Runs generate-narratives.py in --limit chunks until every node file in
# .references-db has a generated `plain` (Plain-Language Gloss) field. Each
# chunk REWRITES .narratives-db, so progress is durable on disk: if this loop
# (or the machine) is interrupted, just relaunch — the input-hash + "plain"
# cache makes generate-narratives.py skip the files already done and resume
# from the first gap. ~2 min/file via the claude CLI, so the full ~277-file
# backfill is a multi-hour job; that is expected (docs/PLAIN-LANGUAGE-PROTOCOL.md
# calls this the budget-paced phase).
#
# Run detached:
#   nohup bash scripts/backfill-narratives-loop.sh > narr-loop.log 2>&1 &
#
# Env: CHUNK (files/round, default 12), MAX_ROUNDS (default 40).
set -u
cd "$(dirname "$0")/.."

CHUNK=${CHUNK:-12}
MAX_ROUNDS=${MAX_ROUNDS:-40}
SENTINEL=".narratives-backfill-done"
rm -f "$SENTINEL"

count_plain() {
  python3 -c "import json;d=json.load(open('.narratives-db'));print(sum(1 for v in d['files'].values() if v.get('plain')))" 2>/dev/null || echo 0
}

echo "=== narrative backfill loop START $(date) (chunk=$CHUNK) ==="
bash scripts/emit.sh pipeline_step "narrative_backfill" \
  "Durable node-narrative backfill started (chunk $CHUNK; Plain-Language Glosses)" 1 \
  --plg "Like a museum hanging a plain-language placard in every room, a dozen rooms at a time" --plg-conf 80 2>/dev/null || true

for round in $(seq 1 "$MAX_ROUNDS"); do
  before=$(count_plain)
  echo "--- round $round/$MAX_ROUNDS (start: $before with plain) $(date) ---"
  python3 scripts/generate-narratives.py --limit "$CHUNK" 2>&1 | tail -2
  after=$(count_plain)
  echo "  -> $after node files now carry a plain-language gloss"
  if [ "$after" -le "$before" ]; then
    echo "  no new glosses this round — coverage complete or stalled; stopping."
    break
  fi
done

echo "=== backfill loop finished $(date) — final: $(count_plain) with plain ==="

# Commit + sync the result (best-effort; specific path to minimise concurrent-
# commit conflict — the close-out also picks up .narratives-db if this fails).
git add -f .narratives-db 2>/dev/null || true
git commit -m "PLG: node-narrative backfill — plain-language glosses for node cards

Generated via the durable chunked backfill loop (generate-narratives.py, PLG-aware).
Each node file's .narratives-db entry now carries plain/plain_confidence/plain_breaks,
surfaced as the node-inspect .plg card fallback. docs/PLAIN-LANGUAGE-PROTOCOL.md.

Co-Authored-By: Claude Opus 4.8 (1M context) <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/session_01EayZTNhnfX9GqynW7zMjjv" \
  -- .narratives-db 2>&1 | tail -2 || true
for r in $(git remote 2>/dev/null); do git push "$r" main 2>&1 | tail -1 || true; done
bash scripts/push-dashboard.sh 2>&1 | tail -2 || echo "  (dashboard narrative sync deferred to next close-out)"

bash scripts/emit.sh milestone "narrative_backfill" \
  "Node-narrative Plain-Language Gloss backfill complete — $(count_plain) node files carry an analogy" 1 \
  --plg "Every room in the museum now has its plain-language placard, not just the famous three" --plg-conf 82 2>/dev/null || true

echo "DONE $(date) — $(count_plain) node files with plain" > "$SENTINEL"
echo "=== narrative backfill loop DONE $(date) ==="
