#!/usr/bin/env bash
# pantograph-pickle.sh — Proof state checkpointing for cross-session resume
#
# Saves and loads Pantograph goal states + environments so that partial proof
# progress can survive across Claude Code sessions. Integrates with .sorry-db
# to track checkpoint metadata per sorry.
#
# Usage:
#   pantograph-pickle.sh save  <sorry_name> <state_id> <module_name>
#   pantograph-pickle.sh load  <sorry_name>
#   pantograph-pickle.sh list
#   pantograph-pickle.sh prune [--max-age N]
#
# Examples:
#   # Save proof state for spectral_theorem after closing 3 of 5 subgoals
#   pantograph-pickle.sh save spectral_theorem 7 PhysProof.Analysis.UnboundedOperator.SpectralTheorem
#
#   # Resume in next session
#   pantograph-pickle.sh load spectral_theorem
#
#   # See all checkpoints
#   pantograph-pickle.sh list
#
#   # Remove checkpoints older than 3 sessions
#   pantograph-pickle.sh prune --max-age 3

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
CHECKPOINT_DIR="$PROJECT_DIR/.proof-checkpoints"
SORRY_DB="$PROJECT_DIR/.sorry-db"
PANTOGRAPH_INVOKE="$SCRIPT_DIR/pantograph-invoke.sh"

# ── Helpers ──────────────────────────────────────────────────────────────────

die() { echo "ERROR: $*" >&2; exit 1; }

# Determine current session number from latest journal file
current_session() {
    local latest
    latest=$(ls "$PROJECT_DIR/JOURNAL/session-"*.md 2>/dev/null \
        | sed 's/.*session-\([0-9]*\)\.md/\1/' \
        | sort -n \
        | tail -1)
    echo "${latest:-0}"
}

# Sanitize sorry name for filesystem use (replace spaces/special chars)
sanitize_name() {
    echo "$1" | tr ' /:' '___'
}

# ── Save mode ────────────────────────────────────────────────────────────────

do_save() {
    local sorry_name="${1:?Usage: pantograph-pickle.sh save <sorry_name> <state_id> <module_name>}"
    local state_id="${2:?Missing state_id}"
    local module_name="${3:?Missing module_name}"

    local safe_name
    safe_name=$(sanitize_name "$sorry_name")

    mkdir -p "$CHECKPOINT_DIR"

    local goal_path="$CHECKPOINT_DIR/${safe_name}.goal.olean"
    local env_path="$CHECKPOINT_DIR/${safe_name}.env.olean"
    local meta_path="$CHECKPOINT_DIR/${safe_name}.meta.json"

    # Verify pantograph-invoke.sh exists
    [[ -x "$PANTOGRAPH_INVOKE" ]] || die "pantograph-invoke.sh not found at $PANTOGRAPH_INVOKE"

    # Verify sorry-db exists
    [[ -f "$SORRY_DB" ]] || die ".sorry-db not found at $SORRY_DB"

    echo "Saving checkpoint for '$sorry_name' (state $state_id, module $module_name)..."

    # Create a temporary file for commands
    local cmd_file
    cmd_file=$(mktemp)
    trap "rm -f '$cmd_file'" EXIT

    # Build the command sequence:
    # 1. goal.save — serialize the goal state
    # 2. env.save — serialize the environment
    cat > "$cmd_file" <<EOF
goal.save {"id": $state_id, "path": "$goal_path"}
env.save {"path": "$env_path"}
EOF

    # Run Pantograph with the module, feeding commands via stdin.
    # Pantograph prints "ready." first, then one JSON response per command.
    local output
    output=$("$PANTOGRAPH_INVOKE" "$module_name" < "$cmd_file" 2>&1) || {
        echo "Pantograph output:" >&2
        echo "$output" >&2
        die "Pantograph failed during save"
    }

    # Parse responses (skip the "ready." line)
    local goal_response env_response
    goal_response=$(echo "$output" | grep -v '^ready\.' | sed -n '1p')
    env_response=$(echo "$output" | grep -v '^ready\.' | sed -n '2p')

    # Check for errors in responses
    if echo "$goal_response" | jq -e '.error' >/dev/null 2>&1; then
        die "goal.save failed: $goal_response"
    fi
    if echo "$env_response" | jq -e '.error' >/dev/null 2>&1; then
        die "env.save failed: $env_response"
    fi

    # Verify files were created
    [[ -f "$goal_path" ]] || die "goal.save did not create $goal_path"
    [[ -f "$env_path" ]] || die "env.save did not create $env_path"

    local session_num
    session_num=$(current_session)
    local timestamp
    timestamp=$(date -Iseconds)

    # Write metadata sidecar
    jq -n \
        --arg name "$sorry_name" \
        --arg module "$module_name" \
        --argjson state_id "$state_id" \
        --argjson session "$session_num" \
        --arg timestamp "$timestamp" \
        --arg goal_path "$goal_path" \
        --arg env_path "$env_path" \
        '{
            name: $name,
            module: $module,
            state_id: $state_id,
            session: $session,
            timestamp: $timestamp,
            goal_path: $goal_path,
            env_path: $env_path
        }' > "$meta_path"

    # Update .sorry-db with checkpoint info
    local tmp_db
    tmp_db=$(mktemp)
    jq --arg name "$sorry_name" \
       --arg goal_path "$goal_path" \
       --arg env_path "$env_path" \
       --argjson session "$session_num" \
       --arg timestamp "$timestamp" \
       '
       .sorrys |= map(
           if (.name == $name or .decl_name == $name) then
               .checkpoint = $goal_path |
               .checkpoint_env = $env_path |
               .checkpoint_session = $session |
               # Initialize strategy_evolution if missing, then append
               .strategy_evolution = ((.strategy_evolution // []) + [{
                   session: $session,
                   approach: "checkpoint saved",
                   result: "in-progress",
                   timestamp: $timestamp
               }])
           else . end
       )
       ' "$SORRY_DB" > "$tmp_db" && mv "$tmp_db" "$SORRY_DB"

    local goal_size env_size
    goal_size=$(du -h "$goal_path" | cut -f1)
    env_size=$(du -h "$env_path" | cut -f1)

    echo "Checkpoint saved:"
    echo "  Goal state: $goal_path ($goal_size)"
    echo "  Environment: $env_path ($env_size)"
    echo "  Session: $session_num"
    echo "  Metadata: $meta_path"
    echo ""
    echo "To resume in a future session:"
    echo "  $0 load '$sorry_name'"
}

# ── Load mode ────────────────────────────────────────────────────────────────

do_load() {
    local sorry_name="${1:?Usage: pantograph-pickle.sh load <sorry_name>}"

    local safe_name
    safe_name=$(sanitize_name "$sorry_name")

    local goal_path="$CHECKPOINT_DIR/${safe_name}.goal.olean"
    local env_path="$CHECKPOINT_DIR/${safe_name}.env.olean"
    local meta_path="$CHECKPOINT_DIR/${safe_name}.meta.json"

    [[ -f "$goal_path" ]] || die "No goal checkpoint found: $goal_path"
    [[ -f "$env_path" ]] || die "No env checkpoint found: $env_path"
    [[ -x "$PANTOGRAPH_INVOKE" ]] || die "pantograph-invoke.sh not found at $PANTOGRAPH_INVOKE"

    # Read metadata if available
    local module_name="(unknown)"
    local saved_session="?"
    if [[ -f "$meta_path" ]]; then
        module_name=$(jq -r '.module' "$meta_path")
        saved_session=$(jq -r '.session' "$meta_path")
    fi

    echo "Loading checkpoint for '$sorry_name'..."
    echo "  Saved in session: $saved_session"
    echo "  Module: $module_name"

    # Build command sequence:
    # 1. env.load — restore the environment
    # 2. goal.load — restore the goal state (returns new state ID)
    # 3. goal.print — show the remaining goals
    local cmd_file
    cmd_file=$(mktemp)
    trap "rm -f '$cmd_file'" EXIT

    cat > "$cmd_file" <<EOF
env.load {"path": "$env_path"}
goal.load {"path": "$goal_path"}
EOF

    # Run Pantograph WITHOUT module args — env.load provides the environment
    local output
    output=$("$PANTOGRAPH_INVOKE" < "$cmd_file" 2>&1) || {
        echo "Pantograph output:" >&2
        echo "$output" >&2
        die "Pantograph failed during load"
    }

    # Parse responses (skip "ready.")
    local env_response load_response
    env_response=$(echo "$output" | grep -v '^ready\.' | sed -n '1p')
    load_response=$(echo "$output" | grep -v '^ready\.' | sed -n '2p')

    # Check for errors
    if echo "$env_response" | jq -e '.error' >/dev/null 2>&1; then
        die "env.load failed: $env_response"
    fi
    if echo "$load_response" | jq -e '.error' >/dev/null 2>&1; then
        die "goal.load failed: $load_response"
    fi

    # Extract the new state ID
    local new_state_id
    new_state_id=$(echo "$load_response" | jq -r '.id // empty')

    if [[ -z "$new_state_id" ]]; then
        echo "WARNING: Could not extract state ID from response: $load_response" >&2
        echo "Raw Pantograph output:"
        echo "$output"
        exit 1
    fi

    # Now get goal details via goal.print
    local print_cmd_file
    print_cmd_file=$(mktemp)
    trap "rm -f '$cmd_file' '$print_cmd_file'" EXIT

    cat > "$print_cmd_file" <<EOF
env.load {"path": "$env_path"}
goal.load {"path": "$goal_path"}
goal.print {"stateId": $new_state_id, "goals?": true}
EOF

    local print_output
    print_output=$("$PANTOGRAPH_INVOKE" < "$print_cmd_file" 2>&1) || true

    local goals_json
    goals_json=$(echo "$print_output" | grep -v '^ready\.' | sed -n '3p')

    echo ""
    echo "Checkpoint loaded successfully!"
    echo "  New state ID: $new_state_id"
    echo "  Module: $module_name"

    if [[ -n "$goals_json" ]] && echo "$goals_json" | jq -e '.goals' >/dev/null 2>&1; then
        local goal_count
        goal_count=$(echo "$goals_json" | jq '.goals | length')
        echo "  Remaining goals: $goal_count"
        echo ""
        echo "Goals:"
        echo "$goals_json" | jq -r '.goals[] | "  \(.name): \(.target.pp // .target.sexp // "(no pp)")"'
    fi

    echo ""
    echo "Use state ID $new_state_id to continue proving in Pantograph."
    echo "Example: goal.tactic {\"stateId\": $new_state_id, \"goalId\": 0, \"tactic\": \"...\"}"
}

# ── List mode ────────────────────────────────────────────────────────────────

do_list() {
    if [[ ! -d "$CHECKPOINT_DIR" ]] || [[ -z "$(ls -A "$CHECKPOINT_DIR"/*.goal.olean 2>/dev/null)" ]]; then
        echo "No checkpoints found in $CHECKPOINT_DIR"
        exit 0
    fi

    local current_sess
    current_sess=$(current_session)

    printf "%-35s %-8s %-6s %-10s %-10s\n" "SORRY NAME" "SESSION" "AGE" "GOAL SIZE" "ENV SIZE"
    printf "%-35s %-8s %-6s %-10s %-10s\n" "-----------------------------------" "--------" "------" "----------" "----------"

    for goal_file in "$CHECKPOINT_DIR"/*.goal.olean; do
        local base_name
        base_name=$(basename "$goal_file" .goal.olean)
        local env_file="$CHECKPOINT_DIR/${base_name}.env.olean"
        local meta_file="$CHECKPOINT_DIR/${base_name}.meta.json"

        local sorry_name="$base_name"
        local saved_session="?"
        local age="?"

        if [[ -f "$meta_file" ]]; then
            sorry_name=$(jq -r '.name' "$meta_file")
            saved_session=$(jq -r '.session' "$meta_file")
            if [[ "$saved_session" != "null" && "$saved_session" != "?" ]]; then
                age="$((current_sess - saved_session))s"
            fi
        fi

        local goal_size="?"
        local env_size="?"
        [[ -f "$goal_file" ]] && goal_size=$(du -h "$goal_file" | cut -f1)
        [[ -f "$env_file" ]] && env_size=$(du -h "$env_file" | cut -f1)

        printf "%-35s %-8s %-6s %-10s %-10s\n" \
            "$sorry_name" "$saved_session" "$age" "$goal_size" "$env_size"
    done

    local total
    total=$(ls -1 "$CHECKPOINT_DIR"/*.goal.olean 2>/dev/null | wc -l)
    echo ""
    echo "Total: $total checkpoint(s)"
}

# ── Prune mode ───────────────────────────────────────────────────────────────

do_prune() {
    local max_age=5

    # Parse --max-age N
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --max-age)
                max_age="${2:?--max-age requires a number}"
                shift 2
                ;;
            *)
                die "Unknown option: $1"
                ;;
        esac
    done

    if [[ ! -d "$CHECKPOINT_DIR" ]]; then
        echo "No checkpoint directory found — nothing to prune."
        exit 0
    fi

    local current_sess
    current_sess=$(current_session)
    local removed=0

    for goal_file in "$CHECKPOINT_DIR"/*.goal.olean; do
        [[ -f "$goal_file" ]] || continue

        local base_name
        base_name=$(basename "$goal_file" .goal.olean)
        local env_file="$CHECKPOINT_DIR/${base_name}.env.olean"
        local meta_file="$CHECKPOINT_DIR/${base_name}.meta.json"

        local saved_session=0
        local sorry_name="$base_name"

        if [[ -f "$meta_file" ]]; then
            saved_session=$(jq -r '.session // 0' "$meta_file")
            sorry_name=$(jq -r '.name' "$meta_file")
        fi

        local age=$((current_sess - saved_session))

        if [[ "$age" -gt "$max_age" ]]; then
            echo "Pruning: $sorry_name (session $saved_session, age ${age} sessions)"
            rm -f "$goal_file" "$env_file" "$meta_file"

            # Clear checkpoint fields in .sorry-db
            if [[ -f "$SORRY_DB" ]]; then
                local tmp_db
                tmp_db=$(mktemp)
                jq --arg name "$sorry_name" '
                    .sorrys |= map(
                        if (.name == $name or .decl_name == $name) then
                            del(.checkpoint, .checkpoint_env, .checkpoint_session)
                        else . end
                    )
                ' "$SORRY_DB" > "$tmp_db" && mv "$tmp_db" "$SORRY_DB"
            fi

            ((removed++)) || true
        fi
    done

    echo ""
    if [[ "$removed" -gt 0 ]]; then
        echo "Pruned $removed checkpoint(s) older than $max_age sessions."
    else
        echo "No checkpoints older than $max_age sessions — nothing to prune."
    fi

    # Clean up empty checkpoint directory
    if [[ -d "$CHECKPOINT_DIR" ]] && [[ -z "$(ls -A "$CHECKPOINT_DIR" 2>/dev/null)" ]]; then
        rmdir "$CHECKPOINT_DIR"
        echo "Removed empty checkpoint directory."
    fi
}

# ── Main dispatch ────────────────────────────────────────────────────────────

main() {
    local cmd="${1:-}"
    shift || true

    case "$cmd" in
        save)   do_save "$@" ;;
        load)   do_load "$@" ;;
        list)   do_list "$@" ;;
        prune)  do_prune "$@" ;;
        -h|--help|help|"")
            echo "pantograph-pickle.sh — Proof state checkpointing for cross-session resume"
            echo ""
            echo "Usage:"
            echo "  $0 save  <sorry_name> <state_id> <module_name>"
            echo "  $0 load  <sorry_name>"
            echo "  $0 list"
            echo "  $0 prune [--max-age N]"
            echo ""
            echo "Save mode:"
            echo "  Serializes a Pantograph goal state + environment to .proof-checkpoints/"
            echo "  and records the checkpoint in .sorry-db."
            echo ""
            echo "Load mode:"
            echo "  Restores a previously saved goal state. Prints the new state ID and"
            echo "  remaining goals so you can continue proving."
            echo ""
            echo "List mode:"
            echo "  Shows all checkpoints with session, age, and file sizes."
            echo ""
            echo "Prune mode:"
            echo "  Removes checkpoints older than N sessions (default: 5)."
            echo "  Also cleans up corresponding .sorry-db checkpoint fields."
            ;;
        *)
            die "Unknown command: $cmd (use save, load, list, or prune)"
            ;;
    esac
}

main "$@"
