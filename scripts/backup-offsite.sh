#!/usr/bin/env bash
# backup-offsite.sh — off-machine backup of the PhysProof corpus (audit 2026-06-10, Phase 0)
#
# Closes the audit's two HIGH durability findings:
#   H-3: 'origin' (local Forgejo) shares the working tree's physical disk —
#        the only off-machine git copy was the sourcehut mirror.
#   H-4: the cross-session memory corpus (~/.claude/.../memory) and plan
#        files (~/.claude/plans) had ZERO copies anywhere.
#
# Destination: the pre-existing, proven `gdrive:` rclone remote (private).
# The zimaboard Forgejo (192.168.8.126) was unreachable on 2026-06-10;
# if it comes back, add it as a second git remote too (see
# docs/DISASTER-RECOVERY.md).
#
# Usage:
#   bash scripts/backup-offsite.sh --light   # memory + plans only (~1 MB, seconds)
#   bash scripts/backup-offsite.sh --full    # light + full git bundle of the repo (~300 MB)
#   bash scripts/backup-offsite.sh           # light always; full when the last
#                                            # full bundle is older than 7 days
#
# What is deliberately NOT backed up: .env (secrets are recoverable by
# rotation; copying them to cloud storage widens the blast radius).
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REMOTE="gdrive:PhysProof-Backup"
MEM_DIR="$HOME/.claude/projects/-home-mischa-projects-PhysProof/memory"
PLANS_DIR="$HOME/.claude/plans"
STAMP="$HOME/.cache/physproof-backup-full.stamp"
KEEP_BUNDLES=4
MODE="${1:---auto}"

command -v rclone >/dev/null || { echo "backup-offsite: rclone not installed" >&2; exit 1; }
rclone listremotes 2>/dev/null | grep -q '^gdrive:$' || { echo "backup-offsite: gdrive remote not configured" >&2; exit 1; }

light_backup() {
  # Commit any drift in the memory/plans repos so the backup is a clean snapshot.
  for d in "$MEM_DIR" "$PLANS_DIR"; do
    [ -d "$d/.git" ] || { echo "backup-offsite: $d is not a git repo (run git init per DISASTER-RECOVERY.md)" >&2; continue; }
    if [ -n "$(git -C "$d" status --porcelain)" ]; then
      git -C "$d" add -A
      git -C "$d" -c user.name=mischa -c user.email=mischa@thisness.us \
        commit -qm "auto-snapshot $(date -Iseconds)" || true
    fi
  done
  # Sync the directories (including .git history) to the private remote.
  rclone sync "$MEM_DIR"   "$REMOTE/memory" --exclude '.git/objects/tmp_*' -q
  rclone sync "$PLANS_DIR" "$REMOTE/plans"  --exclude '.git/objects/tmp_*' -q
  echo "backup-offsite: light backup done (memory + plans → $REMOTE)"
}

full_backup() {
  local ts bundle
  ts=$(date +%Y%m%d-%H%M%S)
  bundle=$(mktemp -d)/physproof-${ts}.bundle
  # --all: every branch and tag, not just main (audit: only main was mirrored).
  git -C "$PROJECT_DIR" bundle create "$bundle" --all --quiet
  git -C "$PROJECT_DIR" bundle verify "$bundle" >/dev/null
  rclone copy "$bundle" "$REMOTE/repo" -q
  rm -f "$bundle"; rmdir "$(dirname "$bundle")" 2>/dev/null || true
  # Retention: keep the newest $KEEP_BUNDLES bundles.
  rclone lsf "$REMOTE/repo" --include 'physproof-*.bundle' | sort | head -n -$KEEP_BUNDLES | \
    while read -r old; do rclone deletefile "$REMOTE/repo/$old" -q; done
  mkdir -p "$(dirname "$STAMP")"; date +%s > "$STAMP"
  echo "backup-offsite: full bundle physproof-${ts}.bundle → $REMOTE/repo (keeping last $KEEP_BUNDLES)"
}

case "$MODE" in
  --light) light_backup ;;
  --full)  light_backup; full_backup ;;
  --auto)
    light_backup
    last=0; [ -f "$STAMP" ] && last=$(cat "$STAMP" 2>/dev/null || echo 0)
    if [ $(( $(date +%s) - last )) -gt $(( 7*24*3600 )) ]; then
      full_backup
    else
      echo "backup-offsite: full bundle fresh (<7d), skipping"
    fi
    ;;
  *) echo "usage: backup-offsite.sh [--light|--full|--auto]" >&2; exit 2 ;;
esac
