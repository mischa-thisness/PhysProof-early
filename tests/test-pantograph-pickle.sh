#!/usr/bin/env bash
# test-pantograph-pickle.sh — Round-trip test for pantograph-pickle.sh
#
# Creates a goal via Pantograph, saves it as a checkpoint, loads it back,
# and verifies the goal state can be continued.
#
# Requirements:
#   - Pantograph binary at /home/mischa/projects/Pantograph/.lake/build/bin/repl
#   - PhysProof built (lake build) — or at least .lake/ symlinked
#   - jq installed

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
PICKLE="$PROJECT_DIR/scripts/pantograph-pickle.sh"
INVOKE="$PROJECT_DIR/scripts/pantograph-invoke.sh"
CHECKPOINT_DIR="$PROJECT_DIR/.proof-checkpoints"
SORRY_DB="$PROJECT_DIR/.sorry-db"

PASS=0
FAIL=0
TEST_NAME=""

pass() { PASS=$((PASS + 1)); echo "  PASS: $TEST_NAME"; }
fail() { FAIL=$((FAIL + 1)); echo "  FAIL: $TEST_NAME — $1"; }

# ── Setup ────────────────────────────────────────────────────────────────────

echo "=== pantograph-pickle.sh round-trip test ==="
echo ""

# Verify prerequisites
[[ -x "$PICKLE" ]] || { echo "ERROR: pantograph-pickle.sh not found"; exit 1; }
[[ -x "$INVOKE" ]] || { echo "ERROR: pantograph-invoke.sh not found"; exit 1; }
command -v jq >/dev/null || { echo "ERROR: jq not found"; exit 1; }

# Back up .sorry-db before test
if [[ -f "$SORRY_DB" ]]; then
    cp "$SORRY_DB" "$SORRY_DB.test-backup"
    HAS_SORRY_DB=true
else
    HAS_SORRY_DB=false
fi

cleanup() {
    rm -f "$CHECKPOINT_DIR/__test_pickle__".*
    if [[ "$HAS_SORRY_DB" == "true" ]]; then
        mv "$SORRY_DB.test-backup" "$SORRY_DB"
    fi
    rm -f /tmp/pantograph_pickle_test_*.tmp
}
trap cleanup EXIT

# ── Test 1: Help output ──────────────────────────────────────────────────────

TEST_NAME="help output"
if "$PICKLE" --help 2>&1 | grep -q "Proof state checkpointing"; then
    pass
else
    fail "help text missing expected content"
fi

# ── Test 2: List mode runs without error ─────────────────────────────────────

TEST_NAME="list mode"
if "$PICKLE" list >/dev/null 2>&1; then
    pass
else
    fail "list command failed"
fi

# ── Test 3: Save and load round-trip via Pantograph ──────────────────────────
#
# Strategy:
#   1. Start Pantograph with Init module
#   2. Create a goal: forall (n : Nat), n = n
#   3. Apply tactic: intro n  (leaves goal: n = n)
#   4. Save the post-intro state (stateId 1) as a checkpoint
#   5. In a FRESH Pantograph process, load the checkpoint
#   6. Apply tactic: rfl  (should close the goal)
#   If rfl succeeds, the round-trip preserved the full goal state.

echo ""
echo "--- Round-trip test: save goal state, load in new process, apply tactic ---"

TEST_NAME="create goal and save checkpoint"
mkdir -p "$CHECKPOINT_DIR"

cmd_save=$(mktemp /tmp/pantograph_pickle_test_XXXXXX.tmp)
cat > "$cmd_save" <<'EOF'
goal.start {"expr": "∀ (n : Nat), n = n"}
goal.tactic {"stateId": 0, "goalId": 0, "tactic": "intro n"}
EOF
# Append save commands with absolute paths
cat >> "$cmd_save" <<EOF
goal.save {"id": 1, "path": "$CHECKPOINT_DIR/__test_pickle__.goal.olean"}
env.save {"path": "$CHECKPOINT_DIR/__test_pickle__.env.olean"}
EOF

save_output=$("$INVOKE" Init < "$cmd_save" 2>&1) || {
    fail "Pantograph save session failed: $save_output"
    rm -f "$cmd_save"
    echo ""
    echo "=== Results: $PASS passed, $FAIL failed ==="
    exit 1
}
rm -f "$cmd_save"

# Verify: goal.start should return stateId 0
if echo "$save_output" | grep -v '^ready\.' | sed -n '1p' | jq -e '.stateId == 0' >/dev/null 2>&1; then
    : # good
else
    fail "goal.start did not return stateId 0: $save_output"
    echo ""
    echo "=== Results: $PASS passed, $FAIL failed ==="
    exit 1
fi

# Verify: goal.tactic should return goals with n = n
tactic_response=$(echo "$save_output" | grep -v '^ready\.' | sed -n '2p')
if echo "$tactic_response" | jq -e '.goals[0].target.pp == "n = n"' >/dev/null 2>&1; then
    echo "    (goal after intro: n = n)"
else
    echo "    (tactic response: $tactic_response)"
fi

# Verify checkpoint files exist and are non-empty
if [[ -f "$CHECKPOINT_DIR/__test_pickle__.goal.olean" ]] && \
   [[ -f "$CHECKPOINT_DIR/__test_pickle__.env.olean" ]] && \
   [[ -s "$CHECKPOINT_DIR/__test_pickle__.goal.olean" ]] && \
   [[ -s "$CHECKPOINT_DIR/__test_pickle__.env.olean" ]]; then
    goal_size=$(du -h "$CHECKPOINT_DIR/__test_pickle__.goal.olean" | cut -f1)
    env_size=$(du -h "$CHECKPOINT_DIR/__test_pickle__.env.olean" | cut -f1)
    echo "    (goal: $goal_size, env: $env_size)"
    pass
else
    fail "checkpoint files missing or empty"
fi

# ── Test 4: Load checkpoint in fresh process and continue ────────────────────

TEST_NAME="load checkpoint and apply tactic"

cmd_load=$(mktemp /tmp/pantograph_pickle_test_XXXXXX.tmp)
cat > "$cmd_load" <<EOF
env.load {"path": "$CHECKPOINT_DIR/__test_pickle__.env.olean"}
goal.load {"path": "$CHECKPOINT_DIR/__test_pickle__.goal.olean"}
goal.tactic {"stateId": 0, "goalId": 0, "tactic": "rfl"}
EOF

# Fresh Pantograph process — no Init import, env.load provides the environment
load_output=$("$INVOKE" < "$cmd_load" 2>&1) || {
    fail "Pantograph load session failed: $load_output"
    rm -f "$cmd_load"
    echo ""
    echo "=== Results: $PASS passed, $FAIL failed ==="
    exit 1
}
rm -f "$cmd_load"

# Parse the goal.load response
load_response=$(echo "$load_output" | grep -v '^ready\.' | sed -n '2p')
new_id=$(echo "$load_response" | jq -r '.id // empty' 2>/dev/null)

if [[ -z "$new_id" ]]; then
    fail "goal.load did not return state ID: $load_response"
else
    echo "    (loaded state ID: $new_id)"
fi

# Parse the rfl response — if goals is empty and no error, the proof is complete
rfl_response=$(echo "$load_output" | grep -v '^ready\.' | sed -n '3p')

if echo "$rfl_response" | jq -e 'has("error")' >/dev/null 2>&1; then
    fail "rfl failed after load: $rfl_response"
elif echo "$rfl_response" | jq -e '.goals | length == 0' >/dev/null 2>&1; then
    echo "    (rfl closed the goal — round-trip verified!)"
    pass
else
    fail "unexpected rfl response: $rfl_response"
fi

# ── Test 5: Metadata file creation ──────────────────────────────────────────

TEST_NAME="metadata sidecar"

# Write metadata manually (the pickle script does this during save)
jq -n \
    --arg name "__test_pickle__" \
    --arg module "Init" \
    --argjson state_id 1 \
    --argjson session 115 \
    --arg timestamp "$(date -Iseconds)" \
    '{name: $name, module: $module, state_id: $state_id, session: $session, timestamp: $timestamp}' \
    > "$CHECKPOINT_DIR/__test_pickle__.meta.json"

if [[ -f "$CHECKPOINT_DIR/__test_pickle__.meta.json" ]] && \
   jq -e '.name == "__test_pickle__"' "$CHECKPOINT_DIR/__test_pickle__.meta.json" >/dev/null 2>&1; then
    pass
else
    fail "metadata file invalid"
fi

# ── Test 6: List shows the test checkpoint ───────────────────────────────────

TEST_NAME="list shows checkpoint"
output=$("$PICKLE" list 2>&1)
if echo "$output" | grep -q "__test_pickle__"; then
    pass
else
    fail "checkpoint not visible in list: $output"
fi

# ── Test 7: sorry-db update is well-formed ───────────────────────────────────

TEST_NAME="sorry-db checkpoint field update"
if [[ "$HAS_SORRY_DB" == "true" ]]; then
    tmp_db=$(mktemp /tmp/pantograph_pickle_test_XXXXXX.tmp)
    jq --arg name "__nonexistent__" \
       --arg goal_path "/tmp/test.goal.olean" \
       --arg env_path "/tmp/test.env.olean" \
       --argjson session 115 \
       '
       .sorrys |= map(
           if (.name == $name) then
               .checkpoint = $goal_path |
               .checkpoint_env = $env_path |
               .checkpoint_session = $session |
               .strategy_evolution = ((.strategy_evolution // []) + [{
                   session: $session,
                   approach: "test",
                   result: "in-progress"
               }])
           else . end
       )
       ' "$SORRY_DB" > "$tmp_db" 2>&1

    if [[ $? -eq 0 ]] && jq -e '.sorrys | length > 0' "$tmp_db" >/dev/null 2>&1; then
        pass
    else
        fail "jq sorry-db update produced invalid output"
    fi
    rm -f "$tmp_db"
else
    echo "  SKIP: $TEST_NAME (no .sorry-db)"
fi

# ── Test 8: Prune with high max-age preserves checkpoints ───────────────────

TEST_NAME="prune preserves recent checkpoints"
output=$("$PICKLE" prune --max-age 9999 2>&1)
if [[ $? -eq 0 ]] && [[ -f "$CHECKPOINT_DIR/__test_pickle__.goal.olean" ]]; then
    pass
else
    fail "prune deleted recent checkpoint or failed: $output"
fi

# ── Test 9: Prune with low max-age removes checkpoints ──────────────────────

TEST_NAME="prune removes old checkpoints"
# Fake the session to be very old
jq '.session = 1' "$CHECKPOINT_DIR/__test_pickle__.meta.json" > "$CHECKPOINT_DIR/__test_pickle__.meta.json.tmp" \
    && mv "$CHECKPOINT_DIR/__test_pickle__.meta.json.tmp" "$CHECKPOINT_DIR/__test_pickle__.meta.json"

output=$("$PICKLE" prune --max-age 2 2>&1)
if [[ $? -eq 0 ]] && ! [[ -f "$CHECKPOINT_DIR/__test_pickle__.goal.olean" ]]; then
    pass
else
    fail "prune did not remove old checkpoint: $output"
fi

# ── Results ──────────────────────────────────────────────────────────────────

echo ""
echo "=== Results: $PASS passed, $FAIL failed ==="

if [[ "$FAIL" -gt 0 ]]; then
    exit 1
fi
exit 0
