#!/usr/bin/env bash
# PhysProof quick status dashboard — reads cached data, runs in <2s
set -euo pipefail

ROOT="$(git -C "$(dirname "$0")" rev-parse --show-toplevel)"
cd "$ROOT"

# ── Helpers ──────────────────────────────────────────────────────────────────

# Human-readable relative time from epoch seconds
age_str() {
  local mtime="$1"
  local now
  now=$(date +%s)
  local diff=$(( now - mtime ))
  if   (( diff < 60 ));   then echo "${diff}s ago"
  elif (( diff < 3600 )); then echo "$(( diff / 60 ))m ago"
  elif (( diff < 86400 )); then echo "$(( diff / 3600 ))h ago"
  else echo "$(( diff / 86400 ))d ago"
  fi
}

# Extract a top-level numeric field from .sorry-db stats using grep+sed (no jq dependency)
sorry_stat() {
  local key="$1"
  sed -n '/"stats"/,/\}/p' "$ROOT/.sorry-db" 2>/dev/null \
    | grep "\"$key\"" | head -1 | sed 's/[^0-9]//g'
}

# ── 1. Branch + last commit ──────────────────────────────────────────────────

branch=$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo "detached")
last_commit=$(git log -1 --format='%h %s' 2>/dev/null || echo "no commits")
# Truncate long subjects
if (( ${#last_commit} > 60 )); then
  last_commit="${last_commit:0:57}..."
fi

# ── 2. Build state ──────────────────────────────────────────────────────────

olean_dir="$ROOT/.lake/build/lib/lean"
if [[ -d "$olean_dir" ]]; then
  # Use newest olean as proxy for last build time
  olean_mtime=$(find "$olean_dir" -name '*.olean' -printf '%T@\n' 2>/dev/null \
    | sort -rn | head -1 | cut -d. -f1)
  if [[ -z "$olean_mtime" ]]; then
    build_state="NOT BUILT"
  else
    # Find newest .lean file in project
    newest_lean=$(find "$ROOT/PhysProof" "$ROOT/PhysProof.lean" -name '*.lean' -printf '%T@\n' 2>/dev/null \
      | sort -rn | head -1 | cut -d. -f1)
    if [[ -z "$newest_lean" ]]; then
      newest_lean=0
    fi
    if (( olean_mtime >= newest_lean )); then
      build_state="fresh ($(age_str "$olean_mtime"))"
    else
      build_state="STALE (built $(age_str "$olean_mtime"), src changed $(age_str "$newest_lean"))"
    fi
  fi
else
  build_state="NOT BUILT"
fi

# ── 3. Sorry counts ─────────────────────────────────────────────────────────

if [[ -f "$ROOT/.sorry-db" ]]; then
  s_open=$(sorry_stat "total")
  s_done=$(sorry_stat "done")
  s_ready=$(sorry_stat "ready")
  s_stuck=$(sorry_stat "stuck")
  sorry_line="${s_open:-?} open | ${s_done:-?} done | ${s_ready:-?} ready | ${s_stuck:-?} stuck"
else
  sorry_line="no .sorry-db"
fi

# ── 4. Last journal ─────────────────────────────────────────────────────────

last_journal=$(ls -t "$ROOT"/JOURNAL/session-*.md 2>/dev/null | head -1)
if [[ -n "$last_journal" ]]; then
  jname=$(basename "$last_journal")
  jmtime=$(stat -c %Y "$last_journal" 2>/dev/null || stat -f %m "$last_journal" 2>/dev/null)
  journal_line="$jname ($(age_str "$jmtime"))"
else
  journal_line="none"
fi

# ── 5. Stale worktrees ──────────────────────────────────────────────────────

wt_dir="$ROOT/.claude/worktrees"
if [[ -d "$wt_dir" ]]; then
  wt_count=$(find "$wt_dir" -mindepth 1 -maxdepth 1 -type d 2>/dev/null | wc -l)
  if (( wt_count > 0 )); then
    worktree_line="$wt_count stale"
  else
    worktree_line="clean"
  fi
else
  worktree_line="clean"
fi

# ── 6. Dashboard sync age ───────────────────────────────────────────────────

emit_file="$ROOT/.emit-stats-done"
if [[ -f "$emit_file" ]]; then
  emit_mtime=$(stat -c %Y "$emit_file" 2>/dev/null || stat -f %m "$emit_file" 2>/dev/null)
  dashboard_line="synced $(age_str "$emit_mtime")"
else
  dashboard_line="never synced"
fi

# ── 7. Integrity warnings ───────────────────────────────────────────────────

audit_file="$ROOT/.audit-db"
if [[ -f "$audit_file" ]]; then
  # Count findings by severity from the JSON
  critical=$(grep -c '"severity": "CRITICAL"' "$audit_file" 2>/dev/null || true)
  high=$(grep -c '"severity": "HIGH"' "$audit_file" 2>/dev/null || true)
  medium=$(grep -c '"severity": "MEDIUM"' "$audit_file" 2>/dev/null || true)
  warn_total=$(( critical + high + medium ))
  if (( warn_total > 0 )); then
    parts=()
    (( critical > 0 )) && parts+=("${critical} critical")
    (( high > 0 ))     && parts+=("${high} high")
    (( medium > 0 ))   && parts+=("${medium} medium")
    integrity_line=$(IFS=', '; echo "${parts[*]}")
  else
    integrity_line="0 warnings"
  fi
else
  integrity_line="no .audit-db"
fi

# ── Output ───────────────────────────────────────────────────────────────────

printf '\n'
printf '  PhysProof Status\n'
printf '  %-14s%s\n' "Branch:" "$branch ($last_commit)"
printf '  %-14s%s\n' "Build:" "$build_state"
printf '  %-14s%s\n' "Sorrys:" "$sorry_line"
printf '  %-14s%s\n' "Journal:" "$journal_line"
printf '  %-14s%s\n' "Worktrees:" "$worktree_line"
printf '  %-14s%s\n' "Dashboard:" "$dashboard_line"
printf '  %-14s%s\n' "Integrity:" "$integrity_line"
printf '\n'
