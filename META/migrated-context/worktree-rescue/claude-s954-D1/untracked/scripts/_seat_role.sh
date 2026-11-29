#!/bin/bash
# _seat_role.sh — is this checkout the seat that may run the public-emitting
# daemons? (s954, audit finding F-007.)
#
# On 2026-10-12 the Claude Code Stop hook on the Mac satellite started
# emit-sysmetrics.py through .claude/hooks/ensure-daemons.sh ->
# scripts/daemon-watchdog.sh -> scripts/start-daemons.sh with no seat, host or
# role check anywhere in that chain. The daemon ran `emit.sh --stats` every
# 60 s, overwrote the public dashboard's context/vitals gauges under the
# integrator's session and appended telemetry rows to the tracked
# JOURNAL/activity.log — from a worker seat that held no session
# (docs/COORDINATION.md: unassigned investigations must not invoke emitters
# that fall back to .session-number). This helper is the single gate every
# link of that chain consults.
#
# Sourced (bash 3.2 safe, no arrays, no GNU-only tools):
#     . "$(dirname "$0")/_seat_role.sh"
#     physproof_daemon_gate "$PROJECT_DIR" || exit 0
# physproof_seat_role DIR sets PHYSPROOF_SEAT_ROLE (integrator|worker) and
# PHYSPROOF_SEAT_ROLE_REASON and returns 0 iff integrator;
# or run directly for a one-line verdict (exit 0 = integrator, 1 = worker):
#     bash scripts/_seat_role.sh [CHECKOUT_DIR]
#
# A checkout is the INTEGRATOR seat for daemon purposes when ANY of:
#   1. PHYSPROOF_FORCE_DAEMONS=1              — explicit operator override;
#   2. PHYSPROOF_COORDINATION_ROLE=integrator — the designated integrator's
#      own declaration (the same variable coordination.py integrate/recover
#      require, docs/COORDINATION.md "Integrator dispositions");
#   3. the checkout is the PRIMARY worktree of its repository (linked
#      worktrees are worker seats by the coordination contract) AND either
#        a. PHYSPROOF_SESSION_ID is set and equals the canonical
#           .session-number of that same checkout (the integrator reserved
#           the session there; a worker exporting an assigned id in its own
#           worktree does not match, because its tracked .session-number is
#           the committed value), or
#        b. `uname -n` is in the seat allowlist PHYSPROOF_DAEMON_SEATS
#           (default: PHYSPROOF_AUTOSYNC_SEATS if set, else legion-cachy —
#           the same automation host scripts/dashboard-autosync.sh enables
#           itself on by default).
# Otherwise it is a WORKER seat and no daemon may start. The reason is
# exported in PHYSPROOF_SEAT_ROLE_REASON; the gate prints it on one line
# unless PHYSPROOF_DAEMONS_QUIET=1.
#
# .claude/hooks/ensure-daemons.sh (package D2) sources this file by the path
# `scripts/_seat_role.sh` relative to the checkout it runs in.

PHYSPROOF_SEAT_ROLE=""
PHYSPROOF_SEAT_ROLE_REASON=""

_physproof_is_primary_worktree() {
    # 0 iff DIR is the primary worktree (its git dir IS the common dir).
    local dir="$1" gitdir common
    gitdir=$(git -C "$dir" rev-parse --path-format=absolute --git-dir 2>/dev/null) || return 1
    common=$(git -C "$dir" rev-parse --path-format=absolute --git-common-dir 2>/dev/null) || return 1
    [ -n "$gitdir" ] && [ "$gitdir" = "$common" ]
}

_physproof_canonical_session() {
    # The checkout's own .session-number, digits only; empty when absent.
    grep -E '^[0-9]+$' "$1/.session-number" 2>/dev/null | head -1
}

physproof_seat_role() {
    # Usage: physproof_seat_role [CHECKOUT_DIR]. Sets PHYSPROOF_SEAT_ROLE to
    # integrator|worker and PHYSPROOF_SEAT_ROLE_REASON; returns 0 iff integrator.
    local dir="${1:-$(pwd)}" seat seats canonical
    PHYSPROOF_SEAT_ROLE=worker
    if [ "${PHYSPROOF_FORCE_DAEMONS:-0}" = "1" ]; then
        PHYSPROOF_SEAT_ROLE_REASON="PHYSPROOF_FORCE_DAEMONS=1 (explicit override)"
        PHYSPROOF_SEAT_ROLE=integrator; return 0
    fi
    if [ "${PHYSPROOF_COORDINATION_ROLE:-}" = "integrator" ]; then
        PHYSPROOF_SEAT_ROLE_REASON="PHYSPROOF_COORDINATION_ROLE=integrator"
        PHYSPROOF_SEAT_ROLE=integrator; return 0
    fi
    if ! _physproof_is_primary_worktree "$dir"; then
        PHYSPROOF_SEAT_ROLE_REASON="$dir is a linked worktree (worker seat), not the primary checkout"
        return 1
    fi
    canonical=$(_physproof_canonical_session "$dir")
    if [ -n "${PHYSPROOF_SESSION_ID:-}" ] && [ -n "$canonical" ] \
       && [ "$PHYSPROOF_SESSION_ID" = "$canonical" ]; then
        PHYSPROOF_SEAT_ROLE_REASON="PHYSPROOF_SESSION_ID=$PHYSPROOF_SESSION_ID matches the canonical .session-number of $dir"
        PHYSPROOF_SEAT_ROLE=integrator; return 0
    fi
    seat=$(uname -n 2>/dev/null) || seat=""
    seats="${PHYSPROOF_DAEMON_SEATS-${PHYSPROOF_AUTOSYNC_SEATS-legion-cachy}}"
    if [ -n "$seat" ] && [ -n "$seats" ]; then
        case " $seats " in
            *" $seat "*)
                PHYSPROOF_SEAT_ROLE_REASON="host '$seat' is in the daemon seat allowlist (${seats})"
                PHYSPROOF_SEAT_ROLE=integrator; return 0 ;;
        esac
    fi
    if [ -n "${PHYSPROOF_SESSION_ID:-}" ]; then
        PHYSPROOF_SEAT_ROLE_REASON="PHYSPROOF_SESSION_ID=$PHYSPROOF_SESSION_ID does not match the canonical .session-number (${canonical:-none}) of $dir, and host '${seat:-?}' is not in the daemon seat allowlist (${seats:-none})"
    else
        PHYSPROOF_SEAT_ROLE_REASON="no PHYSPROOF_SESSION_ID assigned, PHYSPROOF_COORDINATION_ROLE is not integrator, and host '${seat:-?}' is not in the daemon seat allowlist (${seats:-none})"
    fi
    return 1
}

physproof_daemon_gate() {
    # Usage: physproof_daemon_gate [CHECKOUT_DIR]. Returns 0 when the daemons
    # may start here; otherwise prints one line (unless PHYSPROOF_DAEMONS_QUIET=1)
    # and returns 1. Callers `exit 0` on refusal: a refused worker seat is the
    # correct outcome, not an error.
    physproof_seat_role "${1:-$(pwd)}" && return 0
    if [ "${PHYSPROOF_DAEMONS_QUIET:-0}" != "1" ]; then
        echo "   daemons: not started on this seat (role: $PHYSPROOF_SEAT_ROLE) — ${PHYSPROOF_SEAT_ROLE_REASON}; PHYSPROOF_FORCE_DAEMONS=1 overrides"
    fi
    return 1
}

# Direct invocation: print the verdict and exit with its status.
if [ "${BASH_SOURCE[0]}" = "$0" ]; then
    physproof_seat_role "${1:-$(pwd)}" || true
    echo "$PHYSPROOF_SEAT_ROLE: $PHYSPROOF_SEAT_ROLE_REASON"
    [ "$PHYSPROOF_SEAT_ROLE" = "integrator" ]
fi
