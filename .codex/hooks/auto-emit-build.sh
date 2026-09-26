#!/bin/bash
# PostToolUse hook on Bash — auto-emit a `build` event when a Bash tool call
# ran a bare `lake build` (DASHBOARD-GUIDE § Live Feed: "Build events
# auto-emit via PostToolUse hook on `lake build` — the hook handles it").
#
# Satellite reconstruction (s903, Mac clone). `.gitignore:56` ignores
# `.claude/` and this file is one of the untracked members of that split
# (META/comprehensive-audit-2026-06-10-findings.json, finding on the
# undocumented .claude/ tracked/untracked split), so a fresh clone has
# `.claude/settings.json` pointing at a script that does not exist and every
# Bash call prints "No such file or directory". This copy is deliberately
# conservative:
#
#   - Reads the PostToolUse payload from stdin (`.tool_input.command`,
#     `.tool_response.{stdout,stderr}`); the June-2026 source audit noted the
#     original read `.tool_result`, a field the payload does not carry.
#   - Emits ONLY for a bare `lake build` in the command text. Builds routed
#     through `scripts/lake-build.sh` (the mandated path, AUTONOMY invariant
#     #3) already emit `lakebuild` events themselves — emitting again here
#     would double-count them.
#   - Honours LAKE_NO_EMIT=1 (satellite convention: keep Mac builds off the
#     public feed) and never blocks: always exits 0, output-free.
#
# Input:  JSON on stdin
# Output: none (side effect: one `build` event via scripts/emit.sh)

input=$(cat 2>/dev/null)
[ -z "$input" ] && exit 0
[ "${LAKE_NO_EMIT:-}" = "1" ] && exit 0
command -v jq >/dev/null 2>&1 || exit 0

cmd=$(printf '%s' "$input" | jq -r '.tool_input.command // empty' 2>/dev/null)
[ -z "$cmd" ] && exit 0

# Bare `lake build` only (not lake-build.sh, not `lake env`, not `lake exe`).
case "$cmd" in
    *lake-build.sh*) exit 0 ;;
    *"lake build"*) ;;
    *) exit 0 ;;
esac
# A command that merely mentions LAKE_NO_EMIT is a satellite build; stay quiet.
case "$cmd" in *LAKE_NO_EMIT=1*) exit 0 ;; esac

root=$(git rev-parse --show-toplevel 2>/dev/null) || exit 0
# Worktree guard mirrors emit.sh: emissions belong to the canonical root.
case "$root" in
    */.claude/worktrees/*) root="${root%/.claude/worktrees/*}" ;;
esac
[ -x "$root/scripts/emit.sh" ] || exit 0

out=$(printf '%s' "$input" | jq -r '(.tool_response.stdout // "") + "\n" + (.tool_response.stderr // "")' 2>/dev/null)
[ -z "$out" ] && exit 0

errors=$(printf '%s' "$out" | grep -c -E '^[^ ]+\.lean:[0-9]+:[0-9]+: error' 2>/dev/null)
errors=${errors:-0}
module=$(printf '%s' "$cmd" | sed -n 's/.*lake build[[:space:]]\+\([A-Za-z0-9_.]\+\).*/\1/p' | head -1)
[ -z "$module" ] && module="full"

if printf '%s' "$out" | grep -q -E 'Build completed successfully|Build succeeded' 2>/dev/null; then
    status="PASS"
elif [ "$errors" -gt 0 ] || printf '%s' "$out" | grep -q -E 'error: build failed|Build failed' 2>/dev/null; then
    status="FAIL"
else
    exit 0   # not a terminal build result (e.g. interrupted, cache-only) — nothing to say
fi

warnings=$(printf '%s' "$out" | grep -c -E '\.lean:[0-9]+:[0-9]+: warning' 2>/dev/null)
msg="$status · $module · $errors error(s) · ${warnings:-0} warning(s) (bare lake build via PostToolUse hook)"

( cd "$root" && timeout 6 bash scripts/emit.sh build "$module" "$msg" >/dev/null 2>&1 ) || true
exit 0
