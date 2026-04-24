#!/usr/bin/env bash
# push.sh — single dispatcher for the project's push/deploy scripts.
#
# Before session 311 there were 6 sibling push-* scripts, each with
# distinct purpose but no unified entry point. This dispatcher gives
# one discoverable front door while leaving the underlying scripts
# untouched. Existing callers (end-session.sh, superend-session.sh,
# cron jobs) continue to invoke the specific scripts directly — no
# backward-compat change.
#
# Usage:
#   bash scripts/push.sh <target> [args...]
#   bash scripts/push.sh help
#   bash scripts/push.sh list
#
# Targets:
#   dashboard     — data-only sync (JSON blobs + journals to Cloudflare KV).
#                   Called automatically by end-session.sh Phase E.
#                   Equivalent: scripts/push-dashboard.sh
#   deploy        — deploy the Cloudflare Worker (code changes).
#                   Required when you've touched dashboard/src/.
#                   Equivalent: scripts/deploy-dashboard.sh
#   diagrams      — upload SVG diagrams for the /learn view.
#                   Equivalent: scripts/push-diagrams.sh
#   inverter      — read Renogy 2000W inverter state from Home Assistant
#                   and push as gauge events. Cron-driven in production.
#                   Equivalent: scripts/push-inverter.sh
#   reports       — push research reports from docs/reports/.
#                   Equivalent: scripts/push-reports.sh
#   annotations   — push Hypothesis annotations to the dashboard KV.
#                   Called by push-dashboard.sh; standalone for manual pushes.
#                   Equivalent: scripts/push-annotations.sh
#
# Rule of thumb (the session 311 audit's one-liner):
#   Data changed? → push dashboard.
#   Code changed? → push deploy.

set -u

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$PROJECT_DIR"

usage() {
    sed -n '3,33p' "$0" | sed 's/^# \?//'
}

list_targets() {
    cat <<EOF
Available targets:
  dashboard   → scripts/push-dashboard.sh        [data-only KV sync]
  deploy      → scripts/deploy-dashboard.sh      [Cloudflare Worker deploy]
  diagrams    → scripts/push-diagrams.sh         [SVG diagrams for /learn]
  inverter    → scripts/push-inverter.sh         [Home Assistant inverter data]
  reports     → scripts/push-reports.sh          [research reports]
  annotations → scripts/push-annotations.sh      [Hypothesis annotations]
EOF
}

if [ $# -lt 1 ]; then
    usage; exit 2
fi

TARGET="$1"; shift

case "$TARGET" in
    help|--help|-h)   usage; exit 0 ;;
    list|--list)      list_targets; exit 0 ;;

    dashboard)   exec bash "$PROJECT_DIR/scripts/push-dashboard.sh"   "$@" ;;
    deploy)      exec bash "$PROJECT_DIR/scripts/deploy-dashboard.sh" "$@" ;;
    diagrams)    exec bash "$PROJECT_DIR/scripts/push-diagrams.sh"    "$@" ;;
    inverter)    exec bash "$PROJECT_DIR/scripts/push-inverter.sh"    "$@" ;;
    reports)     exec bash "$PROJECT_DIR/scripts/push-reports.sh"     "$@" ;;
    annotations) exec bash "$PROJECT_DIR/scripts/push-annotations.sh" "$@" ;;

    *)
        echo "push.sh: unknown target '$TARGET'" >&2
        echo "" >&2
        list_targets >&2
        exit 2
        ;;
esac
