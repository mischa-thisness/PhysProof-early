#!/usr/bin/env bash
# sorry-scan-incremental.sh — narrow .sorry-db update path (QW-3, s469).
#
# scripts/sorry-scan.sh does a full scan of PhysProof/**/*.lean every
# time it runs (~2-5s on the current source tree). Most autopilot
# cycles touch zero .lean files, so the full scan is wasted work.
#
# This wrapper:
#   1. Enumerates .lean files changed since the named reference
#      (default HEAD~1 via git diff). Adds untracked .lean files too.
#   2. If the change set is empty, exits 0 immediately (no work to do).
#   3. If the change set is small (≤10 files), prints a one-line
#      summary and DELEGATES to scripts/sorry-scan.sh (full scan).
#      This is the conservative path — a per-file partial scan + merge
#      is the proper incremental implementation but is intentionally
#      deferred (see "Why a wrapper, not a refactor" below).
#   4. If the change set is large (>10 files), also delegates to
#      sorry-scan.sh. The threshold can be raised later.
#
# Why a wrapper, not a refactor. scripts/sorry-scan.sh embeds a
# 600-line Python heredoc that walks the tree, parses @dashboard
# blocks, builds per-declaration sorry groupings, validates JSON
# post-write. Splitting that into a per-file partial scanner +
# merge step is real work (~4h with care) and the resulting
# correctness surface is genuinely larger (merge collisions
# between in-flight per-file scans, prev/now skew on rename
# operations, etc.). Until the full-scan wall-time becomes a
# bottleneck, the wrapper that *skips* the scan on no-change is
# the load-bearing 80%-of-the-value 20%-of-the-effort move.
#
# Usage:
#   bash scripts/sorry-scan-incremental.sh                  # diff HEAD~1
#   bash scripts/sorry-scan-incremental.sh --since HEAD~5   # diff HEAD~5
#   bash scripts/sorry-scan-incremental.sh --force          # always full scan
#   bash scripts/sorry-scan-incremental.sh --dry-run        # report only
#
# Hook target: scripts/end-session.sh Phase A could call this in
# place of `bash scripts/sorry-scan.sh` to skip the scan on
# vacuous-cycle iterations (the same iterations the s469 vacuous-
# guard already skips commit+push on).

set -uo pipefail
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
cd "$PROJECT_DIR"

SINCE="HEAD~1"
FORCE=0
DRY_RUN=0
LARGE_THRESHOLD=10

while [ $# -gt 0 ]; do
    case "$1" in
        --since)     SINCE="$2"; shift 2 ;;
        --force)     FORCE=1; shift ;;
        --dry-run)   DRY_RUN=1; shift ;;
        --threshold) LARGE_THRESHOLD="$2"; shift 2 ;;
        *)           echo "unknown arg: $1" >&2; exit 2 ;;
    esac
done

if [ "$FORCE" = "1" ]; then
    echo "  sorry-scan-incremental: --force, delegating to full scan"
    [ "$DRY_RUN" = "0" ] && exec bash "$SCRIPT_DIR/sorry-scan.sh"
    exit 0
fi

# Resolve the change set: tracked changes since $SINCE + untracked .lean files.
CHANGED_TRACKED=$(git diff --name-only --diff-filter=ACMR "$SINCE" 2>/dev/null \
                  | grep -E '\.lean$' \
                  | grep -E '^PhysProof/' \
                  || true)
UNTRACKED_LEAN=$(git ls-files --others --exclude-standard 2>/dev/null \
                 | grep -E '\.lean$' \
                 | grep -E '^PhysProof/' \
                 || true)
CHANGED=$(printf "%s\n%s\n" "$CHANGED_TRACKED" "$UNTRACKED_LEAN" \
          | grep -v '^$' \
          | sort -u)

if [ -z "$CHANGED" ]; then
    CHANGE_COUNT=0
else
    CHANGE_COUNT=$(printf "%s\n" "$CHANGED" | wc -l)
fi

if [ "$CHANGE_COUNT" = "0" ]; then
    echo "  sorry-scan-incremental: no .lean changes since $SINCE — skipping scan"
    exit 0
fi

if [ "$CHANGE_COUNT" -gt "$LARGE_THRESHOLD" ]; then
    echo "  sorry-scan-incremental: $CHANGE_COUNT .lean files changed (> $LARGE_THRESHOLD threshold) — full scan"
else
    echo "  sorry-scan-incremental: $CHANGE_COUNT .lean file(s) changed since $SINCE — full scan (incremental path deferred)"
    echo "$CHANGED" | sed 's/^/    /'
fi

if [ "$DRY_RUN" = "1" ]; then
    echo "  sorry-scan-incremental: --dry-run, not invoking sorry-scan.sh"
    exit 0
fi

exec bash "$SCRIPT_DIR/sorry-scan.sh"
