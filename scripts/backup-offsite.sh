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
#   bash scripts/backup-offsite.sh --light   # memory + plans + project docs (~2 MB, seconds)
#   bash scripts/backup-offsite.sh --full    # light + full git bundle of the repo (~300 MB)
#   bash scripts/backup-offsite.sh --docs    # project docs only (see docs_sync below)
#   bash scripts/backup-offsite.sh           # light always; full when the last
#                                            # full bundle is older than 7 days
#
# What is deliberately NOT backed up: .env (secrets are recoverable by
# rotation; copying them to cloud storage widens the blast radius).
#
# 2026-09-18 (Cowork session, at Mischa's request): `docs_sync` added to the
# light path. It mirrors the session-contract docs (CLAUDE.md, AUTONOMY.md,
# DIRECTIVES.md, PROTOCOLS.md, OPERATIONS.md, ROADMAP.md, README.md,
# CONTRIBUTING.md, docs/*.md) plus META/claude-project/ to
# gdrive:PhysProof-Backup/project-docs. That Drive folder is the live source
# the claude.ai "PhysProof" Project syncs its knowledge from, so every chat
# in that Project (desktop, MacBook, phone, Cowork) reads the same docs the
# repo carries. See META/claude-project/README.md for the sync contract.
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REMOTE="gdrive:PhysProof-Backup"
MEM_DIR="$HOME/.claude/projects/-home-mischa-projects-PhysProof/memory"
PLANS_DIR="$HOME/.claude/plans"
STAMP="$HOME/.cache/physproof-backup-full.stamp"
KEEP_BUNDLES=4
MODE="${1:---auto}"

# Top-level files mirrored by docs_sync (docs/*.md and META/claude-project/*.md
# are added by glob). Keep this list in step with CLAUDE.md § Reference Documents.
DOCS_TOPLEVEL=(CLAUDE.md AUTONOMY.md DIRECTIVES.md PROTOCOLS.md OPERATIONS.md ROADMAP.md README.md CONTRIBUTING.md)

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
  docs_sync
}

docs_sync() {
  # Mirror the always-load docs to a flat, small Drive folder that the claude.ai
  # Project syncs from. Staged through a temp dir so rclone never has to walk
  # the working tree (.lake alone is hundreds of thousands of files). `sync`
  # (not `copy`) so renamed/deleted docs disappear from the mirror too.
  local stage n
  stage=$(mktemp -d)
  mkdir -p "$stage/docs" "$stage/META/claude-project"
  for f in "${DOCS_TOPLEVEL[@]}"; do
    [ -f "$PROJECT_DIR/$f" ] && cp "$PROJECT_DIR/$f" "$stage/$f"
  done
  cp "$PROJECT_DIR"/docs/*.md "$stage/docs/" 2>/dev/null || true
  cp "$PROJECT_DIR"/META/claude-project/*.md "$stage/META/claude-project/" 2>/dev/null || true
  n=$(find "$stage" -type f | wc -l)
  rclone sync "$stage" "$REMOTE/project-docs" -q
  rm -rf "$stage"
  echo "backup-offsite: docs sync done ($n files → $REMOTE/project-docs)"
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
  --docs)  docs_sync ;;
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
  *) echo "usage: backup-offsite.sh [--light|--docs|--full|--auto]" >&2; exit 2 ;;
esac
