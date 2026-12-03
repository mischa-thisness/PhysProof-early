#!/bin/bash
# session-loop.sh — Autonomous session loop orchestrator
#
# Chains start→(yield for proof work)→end→start→... until the 5-hour
# token budget is genuinely exhausted (rate-limit hit or user-driven
# `make loop-end`), a hard error occurs, or the SVG smoke gate fails.
#
# CHARTER POLICY (s397, docs/YANG-MILLS-CONSTRUCTION.md): the loop
# always runs until tokens exhaust. PhysProof commits to building all
# Yang-Mills mathematics in-house; the charter's 15-layer / ~100k-LOC
# construction queue is always non-empty. "No attackable sorry"
# (regime=LAND) is therefore informational — the loop continues on
# charter build-queue work rather than halting. The only programmatic
# stops are: regime_error (fail-closed), SVG smoke gate, a lifecycle
# step failing (end-session.sh / start-session.sh non-zero, fail-closed
# since the 2026-06-10 audit), or user end.
#
# NOTE: The 5-hour rate-limit window's "remaining minutes" is a *reset
# countdown*, NOT a measure of remaining work capacity. When the window
# elapses, the token allowance refreshes to 100%. Window time is reported
# as informational telemetry only — never as a stop trigger. Real
# constraints are content-based (no attackable work) or rate-limit hits
# (429/529), not "85% of window elapsed." (Reframed 2026-04-24, session 320.)
#
# The loop doesn't keep a shell process alive during proof work. It:
#   1. Runs start-session (cold or warm)
#   2. Writes .session-loop-yield sentinel
#   3. Exits 0 — Claude Code does proof work
#   4. Claude re-invokes with "resume" to run end→start→yield
#
# Usage:
#   bash scripts/session-loop.sh start              # cold start, yield
#   bash scripts/session-loop.sh resume "msg"       # end --warm, start --warm, yield
#   bash scripts/session-loop.sh end "msg"          # final end (no restart)
#
# The Makefile wires this as: make loop

set -uo pipefail
. "$(dirname "$0")/_session-lib.sh"

ACTION="${1:-start}"
MSG="${2:-"loop session"}"

case "$ACTION" in
    start|resume|end) require_canonical_lifecycle "loop $ACTION" || exit 1 ;;
    budget) ;;
    *) echo "Unknown loop action: $ACTION" >&2; exit 1 ;;
esac
cd "$PROJECT_DIR"

# ── Reset-countdown reporter ─────────────────────────────────────────
# Reports the 5-hour rate-limit window state as INFORMATIONAL TELEMETRY.
# Never returns 1 — window state does not stop the loop.
#
# The 5h window is a rate-limit reset cycle: when it elapses, the token
# allowance refreshes to 100%. "Remaining minutes" is a countdown to
# refresh, not a measure of work capacity. Shorter remaining = closer
# to a full reset = MORE tokens available shortly, not fewer.
#
# Loop stop signals are: regime_error (fail-closed), SVG smoke gate,
# a failed lifecycle step (end/start-session non-zero, fail-closed),
# user `make loop-end`. Rate-limit hits (429/529) are handled by the
# calling agent (retry/wait or pivot activity). Per the s397 charter,
# regime=LAND is informational only — charter build-queue work is
# always available, so "no attackable sorry" does not halt the loop.
#
# Returns: always 0 (telemetry only — never a stop trigger).
# Prints: reset-countdown status line.
#
# Format in activity.log: [HH:MM:SS] limits |  | 5h:USED/CAP/SECS,7d:USED/CAP/SECS
# (Reframed 2026-04-24, session 320 — was previously a budget-stop gate.)
check_budget() {
    # The first arg used to be a threshold percent; it's now ignored.
    # Kept for callsite compatibility.
    local _ignored_legacy_threshold="${1:-}"

    local latest
    latest=$(grep '^\[.*\] limits' JOURNAL/activity.log 2>/dev/null | tail -1)
    if [ -z "$latest" ]; then
        echo "  Reset countdown: unknown (no limits data in activity.log)"
        return 0
    fi

    # Extract 5h window: "5h:USED/CAP/SECS_REMAINING"
    local five_h
    five_h=$(echo "$latest" | grep -oP '5h:\K[0-9]+/[0-9]+/[0-9]+')
    if [ -z "$five_h" ]; then
        echo "  Reset countdown: unknown (could not parse limits)"
        return 0
    fi

    local used cap secs_left
    IFS='/' read -r used cap secs_left <<< "$five_h"

    local pct_elapsed=0
    if [ "$cap" -gt 0 ] 2>/dev/null; then
        pct_elapsed=$((used * 100 / cap))
    fi
    local mins_left=$((secs_left / 60))

    echo "  Reset countdown: ${mins_left}m until allowance refresh (currently ${pct_elapsed}% of window elapsed; ${used}/${cap})"

    # Window state never stops the loop — this is telemetry only.
    return 0
}

# ── Stop-reason logger ───────────────────────────────────────────────
# Record every non-trivial exit / return in session-loop.sh with a
# structured reason. Answers "why did the loop stop when it shouldn't?"
# without wading through logs. Written to JOURNAL/activity.log and
# .session-loop-stops.log (tail-able).
log_stop_reason() {
    local kind="$1"; shift
    local detail="$*"
    local ts
    ts=$(date '+%Y-%m-%d %H:%M:%S')
    # Storm dedup (2026-08-06 audit): a retry loop stuck on one gate once
    # wrote 1,079 identical svg_overlap lines in two days (2026-05-23/24) —
    # 96% of the log — which then skewed every later stop-reason statistic.
    # An identical kind repeating within 10 minutes logs once with a
    # counter marker instead of a new line each retry.
    local last_line last_kind
    last_line=$(tail -1 .session-loop-stops.log 2>/dev/null || echo "")
    last_kind=$(printf '%s' "$last_line" | grep -oP 'stop_reason=\K[a-z_]+' || echo "")
    if [ "$last_kind" = "$kind" ]; then
        local last_ts last_epoch now_epoch
        last_ts=$(printf '%s' "$last_line" | grep -oP '^\[\K[0-9-]+ [0-9:]+')
        last_epoch=$(date -d "$last_ts" +%s 2>/dev/null || echo 0)
        now_epoch=$(date +%s)
        if [ $((now_epoch - last_epoch)) -lt 600 ]; then
            # Same reason within 10 min: annotate the last line's repeat
            # count rather than appending a duplicate.
            if printf '%s' "$last_line" | grep -q ' (xrepeat '; then
                local n
                n=$(printf '%s' "$last_line" | grep -oP ' \(xrepeat \K[0-9]+')
                sed -i "\$s/ (xrepeat ${n})\$/ (xrepeat $((n + 1)))/" .session-loop-stops.log 2>/dev/null || true
            else
                sed -i "\$s/\$/ (xrepeat 2)/" .session-loop-stops.log 2>/dev/null || true
            fi
            return 0
        fi
    fi
    echo "[$ts] stop_reason=$kind | $detail" >> .session-loop-stops.log 2>/dev/null || true
    bash scripts/emit.sh pipeline_step "loop_stop" "kind=$kind | $detail" 2>/dev/null || true
}

# ── Regime check ─────────────────────────────────────────────────────
# Session 308: ask scripts/regime-detect.py whether the session is in
# PROOF / HOUSEKEEPING / LAND. Emits the regime to the dashboard.
#
# CHARTER POLICY (s397): regime=LAND is informational only — it does
# not halt the loop. PhysProof commits to building all Yang-Mills
# mathematics in-house (docs/YANG-MILLS-CONSTRUCTION.md); the charter's
# 32-axiom L2 build queue + 15 construction layers are always non-empty,
# so "no attackable sorry" simply redirects the iteration toward
# charter-build-queue work. The only return-non-zero path here is
# regime_error (fail-closed): regime-detect.py producing no output
# indicates a real tooling failure and is the safe stop.
#
# Run `make build-queue` mid-iteration to see the charter priority order.
check_regime() {
    # regime-detect.py uses regime-coded exit codes (0=PROOF, 1=HOUSEKEEPING,
    # 2=LAND) when run without --loop-gate. In --json mode the JSON payload
    # is the source of truth; the exit code is informational only. Capture
    # the output and validate by parsing — DO NOT trip on the exit code.
    local regime_json
    regime_json=$(python3 scripts/regime-detect.py --json 2>/dev/null || true)
    if [ -z "$regime_json" ]; then
        # Real error: detector produced no output. Fail-closed.
        echo "  !! Regime: unknown (regime-detect.py produced no JSON — stopping loop)"
        log_stop_reason "regime_error" "regime-detect.py failed, loop stopping (fail-closed)"
        return 1
    fi
    local regime
    # No default (was '.get("regime","PROOF")'): a payload that is valid JSON but
    # MISSING the regime key (a half-broken detector emitting {"error":...}) must
    # NOT read as a healthy PROOF regime. An empty regime falls through to the
    # fail-closed guard below, mirroring the empty-stdout branch. (2026-06-18)
    regime=$(echo "$regime_json" | python3 -c "import sys,json; print(json.load(sys.stdin).get('regime',''))" 2>/dev/null)
    local reason
    reason=$(echo "$regime_json" | python3 -c "import sys,json; print(json.load(sys.stdin).get('reason',''))" 2>/dev/null)
    # regime_error is the explicit fail-closed verdict regime-detect.py emits as
    # VALID JSON (e.g. a corrupt .sorry-db). It must stop the loop the same way an
    # unparseable payload does — previously it fell through to the return-0 tail
    # and the loop kept cycling on a detector that had given up. (2026-06-18)
    if [ -z "$regime" ] || [ "$regime" = "regime_error" ]; then
        echo "  !! Regime: ${regime:-unknown} (detector failed / fail-closed verdict — stopping loop)"
        log_stop_reason "regime_error" "regime-detect.py returned '${regime:-<empty>}' (${reason:-no reason}), loop stopping (fail-closed)"
        return 1
    fi

    echo "  Regime: ${regime} — ${reason}"
    bash scripts/emit.sh pipeline_step "regime" "${regime}: ${reason}" 2>/dev/null || true

    if [ "$regime" = "LAND" ]; then
        # Charter policy (s397): LAND is informational — charter
        # build-queue work is always available. Continue the loop;
        # the iteration's task is to pick from `make build-queue`.
        echo "  ⓘ  Regime=LAND — no attackable sorrys / no housekeeping signals, but"
        echo "      the s397 charter keeps the loop running on in-house construction"
        echo "      work. See docs/YANG-MILLS-CONSTRUCTION.md §3 (build-queue priority)"
        echo "      or run \`make build-queue\` for the current target list."
        log_stop_reason "regime_land_informational" "loop continues on charter build queue (s397 policy)"
        return 0
    fi
    return 0
}

# ── Loop publish ─────────────────────────────────────────────────────
# Directive (2026-06-04, s615): the loop ALWAYS commits + pushes + deploys
# after a session iteration, so every iteration's work is durable on the
# git remote AND visible on the live dashboard. end-session.sh already
# commits and runs `git push origin main` + a dashboard *data* sync — but
# (1) when the loop runs on a non-`main` branch its hardcoded `push origin
# main` is a no-op that leaves the iteration's real commits unpushed, and
# (2) it never runs `make deploy`, so dashboard *code* + the full journal
# push never go live (the directive-drift audit logged "0 deploys"). This
# helper closes both gaps: it pushes the CURRENT branch and deploys.
#
# Review gate (SEC-7, audit 2026-11): by default the loop no longer writes
# the public main or redeploys the live site on its own say-so. In branch
# mode (PHYSPROOF_LOOP_PUBLISH unset or "branch", see loop_publish_mode in
# _session-lib.sh) it pushes HEAD to the loop/* review branch
# ($PHYSPROOF_LOOP_BRANCH, default loop/main), opens a pull request into main
# when none is open, and skips the deploy: the integrator merges and deploys.
# PHYSPROOF_LOOP_PUBLISH=main restores the s615 push-main-and-deploy flow and
# needs PHYSPROOF_COORDINATION_ROLE=integrator exported explicitly.
#
# Resilient by design: a push or deploy failure logs loudly and emits a
# pipeline event, but NEVER halts the loop (the next iteration retries).
# Loop-stop signals remain budget/regime/SVG/user only (s397 charter).
# Skip with LOOP_SKIP_PUBLISH=1 (e.g. offline / no creds).

# Open a pull request from the loop's review branch into main unless one is
# already open (a later push updates it). Fail-soft: without gh, or without
# gh auth, it says what to do by hand and the loop continues.
loop_open_pr() {
    local branch="$1" open=""
    if [ "${LOOP_SKIP_PR:-0}" = "1" ]; then
        echo "   ⓘ pull request step skipped (LOOP_SKIP_PR=1)"
        return 0
    fi
    if ! command -v gh >/dev/null 2>&1; then
        echo "   ⓘ gh not installed — open a pull request from $branch into main by hand"
        return 0
    fi
    open=$(timeout 30 gh pr list --head "$branch" --base main --state open \
        --json number --jq 'length' 8>&- 2>/dev/null || echo "")
    if [ "$open" = "0" ]; then
        if timeout 60 gh pr create --base main --head "$branch" \
            --title "loop: autonomous session work $(date -u +%Y-%m-%d)" \
            --body "Commits from the autonomous session loop (scripts/session-loop.sh, branch mode). Review, merge with a merge commit so the loop's local main stays fast-forwardable, then deploy with \`make deploy\`." \
            8>&- 2>&1 | sed 's/^/   /'; then
            echo "   ✓ opened a pull request from $branch into main"
        else
            echo "   !! could not open a pull request from $branch — open it by hand"
            bash scripts/emit.sh pipeline_step "loop_pr_fail" \
                "gh pr create for $branch failed" 8>&- 2>/dev/null || true
        fi
    elif [ -n "$open" ]; then
        echo "   ✓ pull request from $branch is open; this push updated it"
    else
        echo "   !! could not query pull requests (gh auth?) — check $branch by hand"
    fi
}

loop_publish() {
    if [ "${LOOP_SKIP_PUBLISH:-0}" = "1" ]; then
        echo "-> Loop publish SKIPPED (LOOP_SKIP_PUBLISH=1)"
        return 0
    fi
    local cur_branch mode target push_ref compare_ref
    cur_branch=$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo main)
    mode=$(loop_publish_mode)
    if [ "$mode" = "branch" ]; then
        target=$(loop_review_branch)
        push_ref="HEAD:refs/heads/$target"
        compare_ref="refs/remotes/origin/$target"
        echo "-> Loop publish: push '$cur_branch' to review branch '$target' + pull request (no deploy)..."
    else
        if ! is_integrator; then
            echo "-> Loop publish REFUSED: PHYSPROOF_LOOP_PUBLISH=main needs PHYSPROOF_COORDINATION_ROLE=integrator"
            bash scripts/emit.sh pipeline_step "loop_push_refused" \
                "main-mode loop publish without an explicit integrator role; nothing pushed or deployed" 8>&- 2>/dev/null || true
            return 0
        fi
        target="$cur_branch"
        push_ref="HEAD"
        compare_ref='@{u}'
        echo "-> Loop publish: push '$cur_branch' + deploy (main mode, s615 directive)..."
    fi
    # pipefail is set (top of file), so `git push | sed` reports the PUSH's
    # exit status, not sed's — push_ok is honest.
    local push_ok=0
    if git push origin "$push_ref" 8>&- 2>&1 | sed 's/^/   /'; then
        echo "   ✓ pushed $cur_branch to origin/$target"
        push_ok=1
    else
        echo "   !! push failed for $cur_branch — will retry next iteration"
        bash scripts/emit.sh pipeline_step "loop_push_fail" \
            "git push of $cur_branch to $target failed after the iteration" 8>&- 2>/dev/null || true
    fi

    # ── Durability escalation (2026-06-18) ────────────────────────────
    # Push is fail-soft, but a PERSISTENTLY failing push must not stay a
    # transient feed event while every iteration's proofs pile up only on
    # local disk (origin Forgejo shares the working-tree disk — audit H-3).
    # Count consecutive iterations with unpushed commits; escalate to a
    # sticky `stuck` at >=2, and force a FULL off-site repo bundle now (the
    # 7-day --auto timer is exactly wrong when the remote is what is down).
    local ahead=0
    ahead=$(git rev-list --count "$compare_ref..HEAD" 2>/dev/null || echo 0)
    if [ "${ahead:-0}" -gt 0 ] 2>/dev/null; then
        local div_count=0
        div_count=$(cat "$PROJECT_DIR/.push-divergence-count" 2>/dev/null | grep -E '^[0-9]+$' || echo 0)
        div_count=$((div_count + 1))
        echo "$div_count" > "$PROJECT_DIR/.push-divergence-count"
        echo "   ⚠ $ahead commit(s) ahead of upstream; unpushed-iteration streak=$div_count"
        if [ "$div_count" -ge 2 ]; then
            bash scripts/emit.sh stuck "loop_push_divergence" \
                "$ahead commit(s) unpushed for $div_count consecutive iterations — remote may be down; proofs live only on local disk" 8>&- 2>/dev/null || true
            echo "   -> forcing FULL off-site repo bundle (remote unreachable; --auto 7-day timer too slow here)"
            timeout 600 bash scripts/backup-offsite.sh --full 8>&- 2>&1 | tail -3 | sed 's/^/   /' || \
                echo "   !! full off-site bundle also failed — local disk is the only copy"
        fi
    else
        # Fully pushed (or no upstream to compare) — clear the divergence streak.
        rm -f "$PROJECT_DIR/.push-divergence-count" 2>/dev/null || true
    fi

    # make deploy = code + data + full journal push + post-deploy verify.
    # PHYSPROOF_DASH_URL is required by the downstream data sync.
    # Provenance-lag guard (2026-06-18): if the push failed AND commits are
    # unpushed, the live dashboard would advance to a state no git remote
    # backs (the public "done" counts would lead every off-machine copy).
    # Skip the deploy in that window; the next successful push re-enables it.
    if [ "$mode" = "branch" ]; then
        if [ "$push_ok" -eq 1 ]; then
            loop_open_pr "$target"
        fi
        echo "   ⏭ deploy SKIPPED — branch mode; the integrator deploys after the pull request merges"
    elif [ "$push_ok" -eq 0 ]; then
        echo "   ⏭ deploy SKIPPED — push failed; remote source verification is unavailable"
        bash scripts/emit.sh pipeline_step "loop_deploy_skip" \
            "deploy skipped: $ahead commit(s) unpushed (provenance-lag guard)" 8>&- 2>/dev/null || true
    elif PHYSPROOF_DASH_URL="${PHYSPROOF_DASH_URL:-https://physproof.thisness.us}" \
        bash scripts/deploy-dashboard.sh 8>&- 2>&1 | tail -12 | sed 's/^/   /'; then
        echo "   ✓ deployed to live dashboard"
    else
        echo "   !! deploy failed — will retry next iteration (investigate if persistent)"
        bash scripts/emit.sh pipeline_step "loop_deploy_fail" \
            "make deploy failed after the iteration" 8>&- 2>/dev/null || true
    fi
    # Offsite light backup (memory + plans, audit 2026-06-10 H-4) after each
    # publish. Fail-soft by design: a failed backup never halts the loop, but
    # must be visible on the feed — not only in this console log.
    if bash scripts/backup-offsite.sh --light 8>&- 2>&1 | sed 's/^/   /'; then
        echo "   ✓ offsite light backup (memory + plans)"
    else
        echo "   !! offsite light backup FAILED — will retry next iteration"
        bash scripts/emit.sh pipeline_step "loop_backup_fail" \
            "backup-offsite.sh --light failed after the iteration" 8>&- 2>/dev/null || true
    fi
}

# ── SVG gate: block-or-degrade (2026-06-18) ──────────────────────────
# The SVG smoke gate must not WEDGE an unattended autonomous loop forever on a
# cosmetic SVG defect ("no human available"). Give the agent SVG_DEGRADE_AFTER
# (default 3) resume attempts to hand-fix the SVG; on the Nth consecutive
# failure for THIS session SVG, DEGRADE: write an honest placeholder if the SVG
# is missing, emit svg_degraded, and CONTINUE proof work (the proof is the
# mission; the art is secondary). Interactive `make end` keeps its own hard
# SVG_MISSING_BLOCK — a human is present there to fix it.
#
# Args: <reason> <human_msg> <svg_path> <missing:0|1>.
# Under the attempt budget: prints the block banner and `exit 1` (loop stops,
# state preserved). At/over the budget: degrades and `return 0` (sets the global
# SVG_DEGRADED=1 so the caller skips re-smoking a freshly written placeholder).
svg_block_or_degrade() {
    local reason="$1" msg="$2" svg="$3" missing="$4"
    local threshold=${SVG_DEGRADE_AFTER:-3}
    local cfile="$PROJECT_DIR/.svg-gate-fail-count"
    local prev_file="" prev_n=0
    if [ -f "$cfile" ]; then
        prev_file=$(awk '{print $1}' "$cfile" 2>/dev/null)
        prev_n=$(awk '{print $2+0}' "$cfile" 2>/dev/null)
    fi
    local n=1
    [ "$prev_file" = "$svg" ] && n=$((prev_n + 1))
    printf '%s %s\n' "$svg" "$n" > "$cfile"

    if [ "$n" -lt "$threshold" ]; then
        echo ""
        echo "  ╭─────────────────────────────────────────────────────────────╮"
        echo "  │  ⚠ LOOP BLOCKED — SVG: $msg"
        echo "  │  $(basename "$svg") — attempt $n/$threshold before auto-degrade."
        echo "  │  Fix the SVG (docs/SVG-PROTOCOL.md) before resuming, else it"
        echo "  │  auto-degrades and the loop continues on proof work."
        echo "  ╰─────────────────────────────────────────────────────────────╯"
        log_stop_reason "$reason" "$(basename "$svg"): $msg (attempt $n/$threshold before auto-degrade)"
        bash scripts/emit.sh stuck "svg_smoke" "loop paused: $(basename "$svg") $msg (attempt $n/$threshold)" 2>/dev/null || true
        exit 1
    fi

    # At/over budget → degrade rather than wedge.
    echo "  ⚠ SVG auto-degrade: $(basename "$svg") failed $n times ($msg) — continuing on proof work."
    if [ "$missing" = "1" ]; then
        local sid
        sid=$(basename "$svg" | grep -oE '[0-9]+' | head -1 || echo "")
        cat > "$svg" <<SVGPLACEHOLDER
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 900 300">
  <rect width="900" height="300" fill="#0b0e14"/>
  <text x="450" y="158" font-family="monospace" font-size="26" fill="#8aa0b4" text-anchor="middle">session ${sid} — session art deferred (auto-degraded)</text>
</svg>
SVGPLACEHOLDER
        echo "     wrote honest placeholder ($(basename "$svg"))"
    fi
    SVG_DEGRADED=1
    bash scripts/emit.sh pipeline_step "svg_degraded" "$(basename "$svg") auto-degraded after $n failures ($msg) — loop continues on proof work" 2>/dev/null || true
    rm -f "$cfile" 2>/dev/null || true
    return 0
}

# ── Single-writer lock (2026-06-18) ──────────────────────────────────
# Serialize the mutating loop actions. Two concurrent `resume` calls (an
# orphaned background resume + a foreground one, or two terminals) otherwise
# interleave end-session/start-session against the shared
# .session-loop-state.json, .session-number, .sorry-db, and git index — the
# s575 concurrent-committer hazard. lake-build.sh already flocks builds; the
# loop driver did not. `budget` is read-only telemetry and is exempt.
# Non-blocking: a second iteration exits 0 cleanly rather than racing.
#
# CRUCIAL (mirrors start-daemons.sh): the lock fd must NOT be inherited by the
# long-lived metric daemons we spawn, or the lock stays held for the daemon's
# whole lifetime and every later iteration skips. Each `start-daemons.sh`
# invocation below closes fd 8 with `8>&-`.
#
# The rule is ANY long-lived spawn, not just our own daemons (2026-08-02, s786).
# `deploy-dashboard.sh` falls through to the 1Password `op` CLI when the keyring
# has no cf_api_token; `op` forks a persistent `op daemon` that inherited fd 8
# and pinned the lock after the s785 iteration exited. Every later `resume` then
# skipped at the flock with exit 0 — a silent wedge, since a skipped iteration
# looks identical to a clean no-op. The deploy invocation now closes fd 8 too.
# Symptom to recognise: `flock -n .session-loop.lock true` fails while no
# session-loop.sh is running; `sudo lsof .session-loop.lock` names the squatter.
if [ "$ACTION" != "budget" ]; then
    exec 8>"$PROJECT_DIR/.session-loop.lock"
    if ! flock -n 8; then
        echo "  ⏸ Another loop iteration is in progress (holds .session-loop.lock) — skipping."
        log_stop_reason "loop_lock_contended" "another session-loop.sh action holds the lock; exiting 0 cleanly"
        exit 0
    fi
    export PHYSPROOF_LOOP_ACTIVE=1
fi

case "$ACTION" in
    start)
        # Cold start: first iteration of a loop
        rm -f .loop-start-ok .session-loop-yield
        echo "╔══════════════════════════════════════════════════════════════╗"
        echo "║  SESSION LOOP — iteration 1 (cold start)                   ║"
        echo "╚══════════════════════════════════════════════════════════════╝"

        # Emit immediately — dashboard shows loop is alive before anything else runs
        # (8>&- on every backgrounded/long-lived spawn: a child that outlives
        # the iteration must never inherit the .session-loop.lock fd — the
        # s786 op-daemon wedge class.)
        bash scripts/emit.sh pipeline_step "loop" "autonomous proof loop starting (cold start, iteration 1)" 1 8>&- 2>/dev/null &

        # AXLE readiness pulse — advisory 2nd oracle availability on the live feed
        if python3 -c "import sys; sys.path.insert(0,'scripts'); import axle; sys.exit(0 if axle.is_enabled() else 1)" 2>/dev/null; then
            bash scripts/emit.sh pipeline_step "axle:loop" "AXLE advisory oracle active for this loop — disprove pre-flight + sorry2lemma available" 1 8>&- 2>/dev/null &
        fi

        # Snapshot sorry-db for auto-journal diffing
        snapshot_sorry_db

        if ! bash scripts/start-session.sh 8>&-; then
            log_stop_reason "start_session_failed" "cold start-session.sh failed; no loop state or yield created"
            exit 1
        fi
        if [ -f .briefing-degraded ] && [ "${ALLOW_DEGRADED_BRIEFING:-0}" != "1" ]; then
            log_stop_reason "briefing_degraded" "cold start produced a degraded briefing; no loop state or yield created"
            exit 1
        fi
        bash scripts/start-daemons.sh 8>&- 2>/dev/null || true  # 8>&-: don't leak the loop lock into the daemons

        # Write loop state.
        # s470 fix: use .session-number (authoritative, set by
        # start-session.sh) rather than `wc -l` on JOURNAL/, which
        # confuses count with max session number whenever stub gaps
        # appear. Falls back to filesystem max if .session-number is
        # missing.
        LOOP_STATE_SID=$(cat .session-number 2>/dev/null \
            | grep -E '^[0-9]+$' | head -1)
        if [ -z "${LOOP_STATE_SID:-}" ]; then
            LOOP_STATE_SID=$(ls -1 JOURNAL/session-*.md 2>/dev/null \
                | sed 's|JOURNAL/session-0*||; s|\.md$||' \
                | grep -E '^[0-9]+$' \
                | sort -n | tail -1 || echo 1)
        fi
        write_loop_state "$(printf '%03d' "${LOOP_STATE_SID:-1}")" "true" 1

        # Write autonomous loop protocol for Claude to follow
        cat > .session-loop-protocol.md << 'PROTOCOL'
# Autonomous Proof Loop Protocol

You are running in a fully autonomous proof loop. No human is in the loop.
People are watching the live dashboard. EMIT CONSTANTLY — your reasoning,
decisions, discoveries, and progress are the content that attracts viewers.

Every action you take should produce a visible event on the dashboard.

## EMISSION RULES (non-negotiable)

Emit using: `bash scripts/emit.sh TYPE TARGET "message" [depth]`

**Emit IMMEDIATELY when you:**
- Acknowledge the loop: `emit.sh session_start SESSION_ID "autonomous loop: [your strategy]"`
- Choose a target: `emit.sh strategy TARGET "selected because: [reasoning]"`
- Form a plan: `emit.sh strategy TARGET "approach: [what you will try and why]"`
- Read a file and understand it: `emit.sh insight TARGET "file structure: [what you see]"`
- Start an attempt: `emit.sh attempt TARGET "trying: [specific tactic/approach]"`
- Write code: `emit.sh code TARGET "key change: [what and why]"`
- Hit an error: `emit.sh error TARGET "build error: [what went wrong]"`
- Learn something: `emit.sh discovery TARGET "learned: [reusable insight]"`
- Find a pattern: `emit.sh pattern TARGET "pattern: [what generalizes]"`
- Succeed: `emit.sh proved TARGET "proved via [method]. [lines] lines."`
- Get stuck: `emit.sh stuck TARGET "blocked: [why]. classified: [type]"`
- Pivot to new target: `emit.sh pivot TARGET "moving on because: [reason]. next: [new target]"`
- Recalibrate difficulty: `emit.sh difficulty_revision TARGET "was [old], actually [new] because [why]"`
- Note reset countdown: `emit.sh pipeline_step reset_countdown "Nm until refresh, N% of window elapsed"` (informational; never gates work)
- Start a cycle: `emit.sh pipeline_step loop "cycling: [summary of iteration]"`

**Audience events (3-5 per iteration, depth=1, write for a general audience):**
- `emit.sh explain TARGET "what this theorem means in physics: [plain language]" 1`
- `emit.sh connection TARGET "this connects to [bigger picture] because [why]" 1`
- `emit.sh struggle TARGET "the hard part is [what] because [why it matters]" 1`

**Target: 25-40 events per iteration.** Every 2-3 minutes of work should produce an event.

## PROTOCOL (follow for each iteration)

### 1. Orient + Emit
- Read `.session-briefing.md` — start with the **Session objective (THIS SESSION)** section at the very top: it names your #1 target, ranked fallbacks, and the success metric. The structured form is in `.session-execution-plan.json` (keys: `primary`, `fallbacks`, `regime`, `active_pillar`).
- EMIT the chosen objective immediately: `./scripts/emit.sh strategy "$SESSION_ID" "Objective: prove <primary> (regime <R>, pillar <P>); fallbacks <f1>, <f2>"`
- Then read the rest — knowledge, integrity, sorry breakdown
- EMIT which targets you're considering and why (explain the ranking to viewers)

### 2. Select target
Priority order:
1. Top-ranked ready sorry from briefing (highest impact score)
2. Skip targets with 2+ failed attempts in "Target knowledge" dead ends
3. Prefer targets where nearby sorrys were recently proved (momentum)
4. Prefer files with 3+ open sorrys (batch opportunity)
- EMIT your selection with reasoning: why this target, what you know about it

### 3. Investigate + Emit
- Read the target file and surrounding context
- Check `.sorry-db`: `python3 -c "import json; s=[x for x in json.load(open('.sorry-db'))['sorrys'] if 'TARGET_NAME' in x.get('name','')]; print(json.dumps(s[0], indent=2) if s else 'not found')"`
- EMIT what you see: file structure, dependencies, what's needed
- EMIT your approach before writing any code
- If the statement looks wrong (vacuous, circular, false), EMIT that finding
- **AXLE pre-flight (advisory, if enabled).** If AXLE is active (the loop emitted an `axle:loop` pulse at start), and the target statement is elaborable in the active env (Mathlib-only leaves under the stock env; any decl once a custom env is baked — see META/axle-integration-proposal-2026-06-08.md), counterexample-probe it: `python3 scripts/axle.py disprove <file> --names <NAME> --emit`. A non-empty `disproved_theorems` is a statement BUG — it auto-emits `counterexample` and you skip the target. Fail-soft and NEVER the gate (most PhysProof statements need the Track-A custom env to elaborate).

### 4. Prove + Emit (under the Effort Protocol)
- Edit the file, try the approach
- Use `bash scripts/lake-build.sh PhysProof.Module.Name` for fast iteration
- EMIT after each build attempt: what happened, what you learned
- **Log every attempt** to `.sorry-db`: `python3 scripts/attempt-log.py <name> --session $SESSION_ID --strategy '<prefix>:<what>' --result <fail|partial|success> --reason '<why>'`
  - Strategy prefixes (the attempt ladder): `mathlib-lookup:`, `direct:`, `decomposition:`, `alt:`, `parallel:`, `verification:`, `probe:`, `axle:`, `POSTMORTEM`
- On success: `emit.sh proved TARGET "method"` + `python3 scripts/update-sorry.py TARGET --status done`
- **AXLE atomize (advisory, if enabled, on stuck).** `python3 scripts/axle.py sorry2lemma <file> --emit` lifts the open goal/sorry into named leaf lemmas you can attack separately (Track-B: works today on Mathlib-only leaves; emits `strategy`). Advisory — re-verify every leaf locally; AXLE output is "compiles", not "correct".
- On stuck: BEFORE pivoting, check effort verdict: `make effort TARGET=<name>`
  - **RED verdict = KEEP TRYING**, regardless of how blocked it feels. Climb the next ladder step.
  - YELLOW = most thresholds met, pivot is acceptable
  - GREEN = all thresholds met + post-mortem written, pivot is authorized
- Classify only after ladder-exhausted (architectural/circular/false/build-queue). Classification requires a **named** referent — for build-queue items, name the in-house file we will build it in (charter §1) plus the missing lemma. "Needs infrastructure" alone is banned — see docs/EFFORT-PROTOCOL.md vocabulary ban.
- **No silent sorry fallback.** Before any `sorry`, log POSTMORTEM: `attempt-log.py <name> --strategy POSTMORTEM --result fail --reason '<4-part: tried / errored / would-unblock / next-session>'`
- **Time is not the bail trigger.** Tokens-as-quota: per-target floors TRIVIAL 10–30k, EASY 50–100k, MEDIUM 100–300k, HARD 300k–1M. If under the floor and thinking of bailing, keep going.

### 5. Budget check (informational telemetry)
Run: `bash scripts/session-loop.sh budget`
- EMIT the result
- Budget output is telemetry only — the script never stops the loop on it.
  The only loop stops are: regime_error (fail-closed), the SVG smoke gate,
  a failed end/start lifecycle step (fail-closed), a genuine rate-limit hit
  (429/529), or user `make loop-end`.
- If you have energy for another target: go back to step 2
- There is NO time-based cutoff — the 5h window resets automatically

### 5.5. Compose session SVG — MANDATORY before cycling

Before invoking resume, hand-author `JOURNAL/session-NNN.svg` with the Write
tool. **No template. No `scripts/generate-session-svg.py` — that path is
deprecated and will exit nonzero.** Compose fresh from this iteration's
journal content. Required properties:

- `viewBox 0 0 900 300`
- Structurally unique (not a gauge-ring-waveform motif repeat)
- Embed physics/computation/information concepts INTO the art:
  * what the session's theorem or finding MEANS (mechanism, not name)
  * the conceptual link (gauge invariance, PVM spectrum, Landauer floor,
    symmetric-tensor contraction, bit-from-it translation, …)
  * a visible connection to bits / computation / information
- Buddy creature optional; if included, it must carry session-specific
  meaning rather than decoration
- All placed content must fit inside the 900×300 viewport
  (the deprecated template overflowed 58px off-left in the pangolin bug)

Example motifs (pick one that fits the session's actual work):
- Yang-Mills: non-abelian commutator as intersecting field-line curvature
- FockSpace: symmetric tensor contracting to a rank bound
- ItFromBit: a bit pattern dissolving into a geometric observable
- Landauer: kT ln(2) as a thermodynamic floor below an erasure event
- PVM: projection lattice resolving a continuous spectrum

After the SVG is written, the smoke validator runs automatically during
`end-session.sh` (non-blocking, will warn on overflow / template smell).

### 6. Cycle
Run: `bash scripts/session-loop.sh resume "N proved, M attempted: [names]"`
- **Step 5.5 must be done first — resume does NOT auto-generate SVGs.**
- This auto-generates your journal, warm-ends, reports the reset countdown
  (informational), warm-starts.
- **Charter policy (s397):** the loop runs until the 5h token budget
  genuinely exhausts (rate-limit hit, handled by retry/pivot), the SVG
  smoke gate fails, regime-detect.py fails (fail-closed), an end/start
  lifecycle step fails (fail-closed), or the user runs `make loop-end`.
  Regime=LAND is informational — when no
  attackable sorrys / no housekeeping signals remain, the iteration
  picks from `make build-queue` (in-house construction queue per
  docs/YANG-MILLS-CONSTRUCTION.md). The 5h window-remaining is a
  reset countdown (informational telemetry), never a capacity cap.
- New briefing is ready after warm-start. Go back to step 1.

## KEY RULES
- **Write honest proofs.** `sorry` is always the right answer when the work doesn't yet close — preserve every type signature.
- **Speak as you work.** If you're thinking, emit what you're thinking; the live feed is the externally-visible reasoning trace.
- **Tokens are abundant.** The 5h window's "remaining minutes" is a reset countdown — when it elapses, the allowance refreshes. Per-target effort minimums are governed by `docs/EFFORT-PROTOCOL.md`; window time stays informational. Before any `sorry` fallback: run `make effort TARGET=<name>`. RED verdict means KEEP TRYING.
- **Log every attempt** with `scripts/attempt-log.py` using the strategy-prefix convention (mathlib-lookup / direct / decomposition / alt / parallel / verification / probe / axle / POSTMORTEM). Logged attempts are earned attempts.
- **Vocabulary ban.** "Mathlib-blocked" / "needs infrastructure" / "circular" / "false" / "too hard" / "stuck" each require a concrete named referent (specific missing lemma, exact Lean error, concrete counterexample). For "Mathlib-blocked" specifically: also name the in-house build target file + LOC per docs/YANG-MILLS-CONSTRUCTION.md §3 — Mathlib upstream is not the retirement plan. The named referent is the warrant.
- **Pivot fast between strategies, persist long on the target.** Same strategy failing twice → escalate to the next ladder step rather than tactic-tuning. 3 strategies exhausted → `make prove TARGET=<name>` for 3 parallel agents.
- Trust the target ranking — it accounts for impact, difficulty, dependencies.
- When you learn something reusable, emit it as `pattern` or `discovery`.
- Build errors are content too — emit them, viewers learn from the process.
- The dashboard is your audience. Make every session tell a story.
PROTOCOL

        # s803: positive completion signal for the Makefile's
        # "AUTONOMOUS PROOF LOOP — ACTIVE" banner. The loop lock above is
        # non-blocking by design, so a contended `start` exits 0 after a
        # single line — without this sentinel a skipped iteration and a real
        # cold start are indistinguishable to the caller, and the banner
        # announced the loop was running either way.
        : > .session-loop-yield
        : > .loop-start-ok

        echo ""
        echo "  Autonomous loop ready. Protocol: .session-loop-protocol.md"
        ;;

    resume)
        # Warm restart: end current session, check budget, start next
        read_loop_state || true
        ITER=$((LOOP_ITERATION + 1))

        # ── F1.2 — Empty-cycle gating ───────────────────────────────
        # If nothing happened since the last tick (no commits, no proofs,
        # < 30 min wall-clock), don't run the full end→start cycle. Just
        # record the skip and exit 0. The session number does NOT advance.
        if ! loop_cycle_is_meaningful; then
            echo "  ⏭  Empty cycle — no work since last tick."
            echo "     HEAD=$(git rev-parse --short HEAD 2>/dev/null), done=${LOOP_TICK_DONE_COUNT}, age=${LOOP_AGE_S:-?}s"
            bash scripts/emit.sh pipeline_step "loop_empty_skip" \
                "iteration $ITER skipped — no work signals" 2>/dev/null || true
            # Re-arm the yield sentinel so the next resume re-enters the loop.
            : > .session-loop-yield
            exit 0
        fi

        echo "╔══════════════════════════════════════════════════════════════╗"
        echo "║  SESSION LOOP — iteration $ITER (warm restart)                ║"
        echo "╚══════════════════════════════════════════════════════════════╝"

        # Check/generate journal for current session.
        #
        # CURRENT_SESSION must reflect the session number that
        # start-session.sh actually allocated, not the count of committed
        # journals. The previous `wc -l` implementation was the root
        # cause of the "sessions 469/470 lost their journals" pattern
        # (see JOURNAL/session-470.md § "What we advanced" + JOURNAL/
        # session-469.md preamble): `wc -l` returns 468 whenever the
        # highest committed journal is session-468.md, so the loop
        # asks `generate-auto-journal.py --session 468`, finds 468.md
        # already exists, skips, and never creates a stub for session
        # 469. End-session.sh subsequently has nothing to stage. The
        # session counter in `.session-number` advances every iteration
        # via start-session.sh, but the file system never catches up.
        #
        # Fix (s470): read `.session-number` (authoritative bookkeeping
        # written by start-session.sh:88) when available; fall back to
        # the previous `wc -l` heuristic only if the file is missing.
        if [ -f .session-number ]; then
            CURRENT_SESSION=$(cat .session-number 2>/dev/null \
                | grep -E '^[0-9]+$' | head -1)
        fi
        if [ -z "${CURRENT_SESSION:-}" ]; then
            # Fallback: max session number on disk (NOT count — `wc -l`
            # was the original bug). Honest about non-contiguous gaps.
            CURRENT_SESSION=$(ls -1 JOURNAL/session-*.md 2>/dev/null \
                | sed 's|JOURNAL/session-0*||; s|\.md$||' \
                | grep -E '^[0-9]+$' \
                | sort -n | tail -1 || echo 1)
            CURRENT_SESSION=${CURRENT_SESSION:-1}
        fi
        EXPECTED_JOURNAL="JOURNAL/session-$(printf '%03d' "$CURRENT_SESSION").md"
        if [ ! -f "$EXPECTED_JOURNAL" ]; then
            echo ""
            echo "  ⚠ No journal at $EXPECTED_JOURNAL — auto-generating STUB."
            echo "    Write real journals BEFORE cycling (feedback: feedback_write_journals.md)"
            echo ""
            python3 scripts/generate-auto-journal.py --session "$CURRENT_SESSION" 2>&1 | sed 's/^/   /'
            # generate-auto-journal SKIPS (writes nothing) when its work-signal
            # heuristic sees "no work" — which would advance the session number
            # with NO paired journal (the 469/470 loss, via the heuristic door).
            # Re-check, and if still absent FORCE an --allow-empty stub so every
            # advanced number keeps a record. The end-session phantom guard still
            # collapses a genuine no-work stub, so this can't inflate the history.
            if [ ! -f "$EXPECTED_JOURNAL" ]; then
                echo "   ⚠ auto-journal wrote nothing (no work signals) — forcing --allow-empty stub"
                python3 scripts/generate-auto-journal.py --session "$CURRENT_SESSION" --allow-empty 2>&1 | sed 's/^/   /'
            fi
        else
            echo "-> Journal exists: $EXPECTED_JOURNAL"
        fi

        # SVG smoke gate (added 2026-04-29). Sessions 340-357 silently
        # shipped 12 SVGs with text overlaps because end-session.sh's
        # warning was buried in the log. Block the cycle here when the
        # latest session SVG has overlaps or sub-floor fonts. Hand-fixing
        # the SVG before resume is the cost; over-the-shoulder review of
        # past sessions has been the actual cost.
        # Avoid `ls -t JOURNAL/session-*.md | head -1` under `set -o pipefail`:
        # once JOURNAL/ exceeds one pipe buffer, `head -1` closes stdin early,
        # `ls` exits 141 (SIGPIPE), and the fallback silently breaks or skips
        # the SVG layout/smoke gate.
        SVG_GATE_LATEST_J=$(python3 -c 'import glob, os
fs = glob.glob("JOURNAL/session-*.md")
print(max(fs, key=lambda p: (os.path.getmtime(p), p)) if fs else "")' 2>/dev/null || echo "")
        if [ -n "$SVG_GATE_LATEST_J" ]; then
            SVG_GATE_LATEST_SVG="${SVG_GATE_LATEST_J%.md}.svg"
            # s613 audit: sessions 610-611 cycled with no paired SVG because
            # this gate only validated EXISTING files (the `[ -f ]` below had
            # no else branch). A missing SVG now blocks the loop the same way
            # an overlapping one does — hand-compose before resuming.
            # block-or-degrade (2026-06-18): under SVG_DEGRADE_AFTER attempts this
            # exit-1s (loop stops, agent re-composes); past the budget it degrades
            # and continues so a cosmetic SVG defect can't wedge an unattended loop.
            SVG_DEGRADED=0
            if [ ! -f "$SVG_GATE_LATEST_SVG" ] && [ "${ALLOW_MISSING_SVG:-0}" != "1" ]; then
                svg_block_or_degrade "svg_missing" "missing session SVG (never authored)" "$SVG_GATE_LATEST_SVG" 1
            fi
            if [ -f "$SVG_GATE_LATEST_SVG" ] && [ "${SVG_DEGRADED:-0}" != "1" ]; then
                # --strict blocks on overlap / sub-floor font / oversize /
                # mobile-illegibility / PARSE-ERROR / UNSAFE-ANIMATION (the last
                # two always-blocking even without --strict). The twin / sketch /
                # contrast gates are opt-in via SVG_STRICT_FLAGS. Scoped to the
                # single latest SVG, so prior sessions are grandfathered.
                SVG_SMOKE_RC=0
                SVG_SMOKE_OUT=$(python3 scripts/smoke-session-svg.py --strict ${SVG_STRICT_FLAGS:-} "$SVG_GATE_LATEST_SVG" 2>&1) || SVG_SMOKE_RC=$?
                if [ "$SVG_SMOKE_RC" -ne 0 ]; then
                    if grep -q 'UNSAFE-ANIMATION' <<< "$SVG_SMOKE_OUT"; then
                        SVG_STOP_REASON="svg_unsafe_anim"
                        SVG_STOP_MSG="unsafe/non-declarative animation (renders broken)"
                    elif echo "$SVG_SMOKE_OUT" | grep -q 'PARSE-ERROR'; then
                        SVG_STOP_REASON="svg_parse_error"
                        SVG_STOP_MSG="unparseable SVG (broken markup)"
                    elif echo "$SVG_SMOKE_OUT" | grep -q 'MOBILE-TWIN-MISSING'; then
                        SVG_STOP_REASON="svg_twin_missing"
                        SVG_STOP_MSG="missing mobile twin (ALLOW_MISSING_TWIN=1 to override)"
                    else
                        SVG_STOP_REASON="svg_overlap"
                        SVG_STOP_MSG="text overlap / sub-floor font / oversize"
                    fi
                    svg_block_or_degrade "$SVG_STOP_REASON" "$SVG_STOP_MSG" "$SVG_GATE_LATEST_SVG" 0
                else
                    # Passed → reset the per-file attempt counter.
                    rm -f "$PROJECT_DIR/.svg-gate-fail-count" 2>/dev/null || true
                fi
            fi
        fi

        # End current session (warm = skip redundant integrity checks).
        # Fail-closed (audit 2026-06-10): end-session.sh exits 1 on a core
        # integrity failure or a failed commit. Swallowing that let the loop
        # advance the iteration, publish a stale HEAD, and yield as if the
        # cycle were clean. Mirror the SVG-gate stop shape: loud banner,
        # log_stop_reason, exit 1, loop state preserved so a fixed `resume`
        # re-enters cleanly (regime_error-style teardown would orphan the
        # still-open session).
        if ! bash scripts/end-session.sh --warm "$MSG" 8>&-; then  # 8>&-: Phase E backgrounds network jobs
            echo ""
            echo "  !! LOOP STOPPED — end-session.sh --warm exited non-zero (fail-closed)."
            echo "     The session did NOT close cleanly; nothing was published."
            echo "     Investigate (core integrity step / commit failure), then re-run:"
            echo "     bash scripts/session-loop.sh resume \"$MSG\""
            log_stop_reason "end_session_failed" "end-session.sh --warm exited non-zero, loop stopping (fail-closed)"
            exit 1
        fi

        # s615 directive: always commit + publish after a session
        # iteration. end-session.sh committed; loop_publish pushes to the
        # review branch and opens a pull request (branch mode, default), or
        # pushes main and deploys (main mode, explicit integrator only).
        loop_publish

        # ── Zero-commit streak (2026-06-18) ──────────────────────────
        # This is the SINGLE per-iteration owner of consecutive_zero_commit_iters
        # — the input to regime-detect.py's anti-spin LAND-redirect branch, which
        # was dead because nothing wrote the field. Compare current HEAD to the
        # tick sha read at the TOP of this resume (LOOP_TICK_HEAD_SHA = previous
        # cycle's head): unchanged after a full end→publish cycle ⇒ this iteration
        # committed nothing (a 30-min forced empty cycle) ⇒ increment; a real
        # commit ⇒ reset. write_loop_state preserves the field, so this stays the
        # only place it moves.
        LOOP_CUR_HEAD=$(git rev-parse HEAD 2>/dev/null || echo "")
        if [ -n "$LOOP_CUR_HEAD" ] && [ "$LOOP_CUR_HEAD" = "${LOOP_TICK_HEAD_SHA:-}" ]; then
            update_zero_commit_streak zero
        else
            update_zero_commit_streak committed
        fi

        # Session 269: inter-iteration calibration emit. Every resume emits
        # a `calibration` event comparing plan vs. outcome for the iteration
        # that just closed. Gives the live feed visible "thinking out loud"
        # between iterations, rather than a silent jump from session_end to
        # next session_start. The MSG argument already carries the
        # iteration summary Claude wrote in the resume invocation.
        #
        # Emission-floor enforcement (2026-05-20 audit): tally the manual
        # cognitive events the just-closed iteration emitted (excluding
        # retro: backfill and subagent: events) and fold the count into the
        # calibration event. Chronic under-emission — on the order of one
        # manual event per session — had drawn 9 consecutive "critical"
        # meta-reviews without being surfaced where the loop could see it.
        # Now every cycle carries the count, and a sub-floor iteration also
        # prints a console warning. Informational only: never blocks the
        # loop (run-until-tokens-exhaust, charter s397).
        EMIT_FLOOR=10
        ITER_MANUAL=$(awk '/^\[.*\] session_start/{c=0;next} /^\[[0-9:]*\] (strategy|discovery|pivot|stuck|connection|pattern|insight|explain|milestone|calibration|counterexample) \| / && $0 !~ /\| (retro:|subagent:)/ {c++} END{print c+0}' JOURNAL/activity.log 2>/dev/null || echo 0)
        # Heartbeat 214 (s468, 2026-05-24): suppress the calibration emit when
        # the iteration produced zero manual cognitive events. When a cycle
        # runs without real work, emitting an "iteration N closed (0 manual
        # cognitive events)" event is feed spam. Keep the console warning so a
        # human-driven loop still sees the floor message.
        if [ "${ITER_MANUAL:-0}" -ge 1 ]; then
            bash scripts/emit.sh calibration "loop_iter_${ITER}" \
                "[auto] iteration $LOOP_ITERATION closed (${ITER_MANUAL} manual cognitive events, floor ${EMIT_FLOOR}): $MSG" 1 2>/dev/null || true
        fi
        if [ "${ITER_MANUAL:-0}" -lt "$EMIT_FLOOR" ]; then
            echo "  ⚠ Emission floor: iteration $LOOP_ITERATION emitted only ${ITER_MANUAL:-0}/${EMIT_FLOOR} manual cognitive events."
            echo "    The live feed is the project's externally-visible reasoning trace —"
            echo "    emit more next iteration (strategy / discovery / insight / pivot / ...)."
        fi

        # Reset countdown — informational only (never stops the loop).
        # The 5h window's "remaining minutes" is a refresh countdown, not
        # a capacity cap. (Reframed 2026-04-24, session 320.)
        check_budget

        # Charter policy (s397): regime check no longer halts on LAND.
        # The loop runs until the 5h token budget is genuinely exhausted
        # (rate-limit hit), the SVG smoke gate fails, regime-detect.py
        # itself fails (fail-closed), or the user runs `make loop-end`.
        # check_regime now only returns non-zero on regime_error.
        if ! check_regime; then
            emit_pipeline "loop" "loop stopping: regime_error (regime-detect.py failed) after $ITER iterations"
            rm -f .session-loop-state.json .session-loop-yield .session-start-sorry-db
            echo ""
            echo "  Loop stopped after $ITER iterations (regime_error — fail-closed)."
            echo "  regime-detect.py failed to produce a verdict. Investigate before"
            echo "  resuming. See docs/LAND-CRITERIA.md (s397 charter section) for the"
            echo "  current loop-stop policy."
            exit 0
        fi

        # Snapshot sorry-db for next session's auto-journal
        snapshot_sorry_db

        # Start next session (warm = skip build/integrity if unchanged).
        # Fail-closed (audit 2026-06-10): a failed warm-start means the next
        # iteration would work from a stale briefing. Stop loudly instead of
        # yielding; the previous session already ended + published cleanly.
        if ! bash scripts/start-session.sh --warm 8>&-; then
            echo ""
            echo "  !! LOOP STOPPED — start-session.sh --warm exited non-zero (fail-closed)."
            echo "     The previous session ended + published cleanly, but no fresh"
            echo "     briefing exists. Fix the start failure, then re-enter with:"
            echo "     bash scripts/session-loop.sh start"
            log_stop_reason "start_session_failed" "start-session.sh --warm exited non-zero, loop stopping (fail-closed)"
            exit 1
        fi

        # Briefing-degraded gate (2026-06-18). A compose-briefing.py crash is
        # swallowed by start-session.sh's fallback (it writes a STALE/MINIMAL
        # briefing and exits 0), so the `if !` guard above cannot catch the most
        # likely start-time failure. The fallback now drops a .briefing-degraded
        # sentinel; treat it like the SVG gate — stop fail-closed so the loop
        # never cycles blind on a stale briefing + an unrefreshed
        # .session-execution-plan.json pointing at last session's target.
        if [ -f .briefing-degraded ] && [ "${ALLOW_DEGRADED_BRIEFING:-0}" != "1" ]; then
            echo ""
            echo "  ╭─────────────────────────────────────────────────────────────╮"
            echo "  │  ⚠ LOOP STOPPED — DEGRADED BRIEFING"
            echo "  │  compose-briefing.py crashed; start-session.sh fell back to a"
            echo "  │  STALE/MINIMAL briefing. The loop would steer on the previous"
            echo "  │  session's target. Fix the composer (.composer-crash.log), then:"
            echo "  │  bash scripts/session-loop.sh start"
            echo "  │  (override with ALLOW_DEGRADED_BRIEFING=1)"
            echo "  ╰─────────────────────────────────────────────────────────────╯"
            log_stop_reason "briefing_degraded" "compose-briefing.py crashed; refusing to cycle on a stale briefing (fail-closed)"
            bash scripts/emit.sh stuck "briefing" "loop paused: degraded briefing (composer crash)" 2>/dev/null || true
            exit 1
        fi
        bash scripts/start-daemons.sh 8>&- 2>/dev/null || true  # 8>&-: don't leak the loop lock into the daemons

        # Update loop state.
        # s470 fix: same .session-number-first lookup as the resume
        # branch above. Avoids the wc-l count-vs-max confusion.
        LOOP_STATE_SID=$(cat .session-number 2>/dev/null \
            | grep -E '^[0-9]+$' | head -1)
        if [ -z "${LOOP_STATE_SID:-}" ]; then
            LOOP_STATE_SID=$(ls -1 JOURNAL/session-*.md 2>/dev/null \
                | sed 's|JOURNAL/session-0*||; s|\.md$||' \
                | grep -E '^[0-9]+$' \
                | sort -n | tail -1 || echo 1)
        fi
        write_loop_state "$(printf '%03d' "${LOOP_STATE_SID:-1}")" "true" "$ITER"

        echo ""
        echo "  Loop iteration $ITER ready — do proof work, then: bash scripts/session-loop.sh resume \"what you did\""
        ;;

    end)
        # Final end: close the loop cleanly
        read_loop_state || true

        echo "╔══════════════════════════════════════════════════════════════╗"
        echo "║  SESSION LOOP — final end (iteration $LOOP_ITERATION)            ║"
        echo "╚══════════════════════════════════════════════════════════════╝"

        # Check/generate journal for current session.
        # s470: read `.session-number` (authoritative bookkeeping written
        # by start-session.sh:88); fall back to max session-NNN on disk
        # if missing. Same fix as the resume branch above — see that
        # branch's comment block for the full failure mode.
        if [ -f .session-number ]; then
            CURRENT_SESSION=$(cat .session-number 2>/dev/null \
                | grep -E '^[0-9]+$' | head -1)
        fi
        if [ -z "${CURRENT_SESSION:-}" ]; then
            CURRENT_SESSION=$(ls -1 JOURNAL/session-*.md 2>/dev/null \
                | sed 's|JOURNAL/session-0*||; s|\.md$||' \
                | grep -E '^[0-9]+$' \
                | sort -n | tail -1 || echo 1)
            CURRENT_SESSION=${CURRENT_SESSION:-1}
        fi
        EXPECTED_JOURNAL="JOURNAL/session-$(printf '%03d' "$CURRENT_SESSION").md"
        if [ ! -f "$EXPECTED_JOURNAL" ]; then
            echo ""
            echo "  ⚠ No journal at $EXPECTED_JOURNAL — auto-generating STUB."
            echo "    Write real journals BEFORE ending (feedback: feedback_write_journals.md)"
            echo ""
            python3 scripts/generate-auto-journal.py --session "$CURRENT_SESSION" 2>&1 | sed 's/^/   /'
        else
            echo "-> Journal exists: $EXPECTED_JOURNAL"
        fi

        # Full end (cold = all integrity checks).
        # Fail-closed (audit 2026-06-10): same exit-code capture as the
        # resume branch — a failed final end must not publish or tear down
        # loop state as if the session had closed cleanly.
        if ! bash scripts/end-session.sh "$MSG" 8>&-; then  # 8>&-: Phase E backgrounds network jobs
            echo ""
            echo "  !! FINAL END ABORTED — end-session.sh exited non-zero (fail-closed)."
            echo "     Loop state preserved; investigate, then re-run:"
            echo "     bash scripts/session-loop.sh end \"$MSG\""
            log_stop_reason "end_session_failed" "end-session.sh (final end) exited non-zero, teardown aborted (fail-closed)"
            exit 1
        fi

        # s615 directive: always commit + publish after an iteration —
        # applies to the final end too (see loop_publish for the modes).
        loop_publish

        # Clean up loop state
        rm -f .session-loop-state.json .session-loop-yield .session-start-sorry-db
        echo ""
        echo "  Loop complete after $LOOP_ITERATION iterations."
        ;;

    budget)
        # Report the 5h reset countdown (informational telemetry).
        # Always exits 0 — the window state never gates anything.
        # The legacy second arg (threshold %) is accepted but ignored.
        check_budget "${2:-}"
        exit 0
        ;;

    *)
        echo "Usage: session-loop.sh [start|resume|end|budget] [message]"
        echo ""
        echo "  start          Cold start first session, yield for proof work"
        echo "  resume MSG     Warm end→start, yield (auto-stops only on regime_error, SVG-gate, lifecycle failure, or rate-limit)"
        echo "  end MSG        Final end, teardown loop state"
        echo "  budget         Report the 5h reset countdown (informational; never gates work)"
        exit 1
        ;;
esac
