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
# Source selection and recovery paths are documented in docs/DISASTER-RECOVERY.md.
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
# Encryption (SEC-20, audit 2026-11): memory, plans and git bundles go to
# PHYSPROOF_BACKUP_PRIVATE_REMOTE (default: the main remote). Point it at an
# rclone `crypt` remote that wraps the Drive folder, e.g.
#   rclone config create physproof-crypt crypt remote=gdrive:PhysProof-Crypt \
#       password=<obscured> password2=<obscured>
#   PHYSPROOF_BACKUP_PRIVATE_REMOTE=physproof-crypt:
# so the cloud copy is ciphertext. While it is not a crypt remote the script
# warns on every run; PHYSPROOF_BACKUP_REQUIRE_CRYPT=1 makes that a failure
# before any transfer. The project docs stay plaintext on the main remote:
# they are public repo files that the claude.ai Project reads directly.
#
# 2026-09-18 (Cowork session, at Mischa's request): `docs_sync` added to the
# light path. It copies the session-contract docs (CLAUDE.md, AUTONOMY.md,
# DIRECTIVES.md, PROTOCOLS.md, OPERATIONS.md, ROADMAP.md, README.md,
# CONTRIBUTING.md, docs/*.md) plus META/claude-project/ to
# gdrive:PhysProof-Backup/project-docs. That Drive folder is the live source
# the claude.ai "PhysProof" Project syncs its knowledge from, so every chat
# in that Project (desktop, MacBook, phone, Cowork) reads the same docs the
# repo carries. See META/claude-project/README.md for the sync contract.
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
# A managed worktree shares the main checkout's project memory. Git lists the
# main checkout first; preserve spaces and resolve it before forming the key.
MAIN_DIR=$(git -C "$PROJECT_DIR" worktree list --porcelain 2>/dev/null | sed -n '1s/^worktree //p') || MAIN_DIR=""
if [ -n "$MAIN_DIR" ]; then PROJECT_DIR="$(cd "$MAIN_DIR" && pwd -P)"; fi
PROJECT_KEY=$(printf '%s' "$PROJECT_DIR" | LC_ALL=C sed 's/[^a-zA-Z0-9]/-/g')
CONFIG_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
PROJECT_CONFIG="$CONFIG_DIR/projects/$PROJECT_KEY"
REMOTE="${PHYSPROOF_BACKUP_REMOTE:-gdrive:PhysProof-Backup}"
MEM_DIR="${PHYSPROOF_BACKUP_MEMORY_DIR-$PROJECT_CONFIG/memory}"
PLANS_FILES="${PHYSPROOF_BACKUP_PLANS_FILES:-}"
if [ "${PHYSPROOF_BACKUP_PLANS_DIR+x}" = x ]; then
  PLANS_DIR="$PHYSPROOF_BACKUP_PLANS_DIR"
elif [ -d "$PROJECT_DIR/.claude/plans" ]; then
  PLANS_DIR="$PROJECT_DIR/.claude/plans"
else
  PLANS_DIR="$CONFIG_DIR/plans"
  # Global plans can belong to unrelated projects. Require an explicit list;
  # do not infer ownership from names, keywords, or the current agent's home.
  PLANS_FILES="${PHYSPROOF_BACKUP_PLANS_FILES:-$PROJECT_CONFIG/backup-plans.list}"
fi
PRIVATE_REMOTE="${PHYSPROOF_BACKUP_PRIVATE_REMOTE:-$REMOTE}"
PRIVATE_REMOTE="${PRIVATE_REMOTE%/}"
MEM_REMOTE="$PRIVATE_REMOTE/memory/$PROJECT_KEY"
PLANS_REMOTE="$PRIVATE_REMOTE/plans/$PROJECT_KEY"
STAMP="$HOME/.cache/physproof-backup-full.stamp"
KEEP_BUNDLES=4
MISSING_PLANS=0   # listed plan files that no longer exist (warned, skipped, counted)
MODE="${1:---auto}"
RCLONE_ARGS=(--contimeout 10s --timeout 30s --retries 2 --low-level-retries 2)

# Top-level files mirrored by docs_sync (docs/*.md and META/claude-project/*.md
# are added by glob). Keep this list in step with CLAUDE.md § Reference Documents.
DOCS_TOPLEVEL=(CLAUDE.md AUTONOMY.md DIRECTIVES.md PROTOCOLS.md OPERATIONS.md ROADMAP.md README.md CONTRIBUTING.md)

command -v rclone >/dev/null || { echo "backup-offsite: rclone not installed" >&2; exit 1; }

# Is the private destination an rclone crypt remote? A plain path (no
# "name:" prefix) is local storage, not a cloud copy, and counts as not
# encrypted. `rclone listremotes --long` prints "name: type" per remote.
private_remote_is_crypt() {
  local name type
  case "$PRIVATE_REMOTE" in
    /*|./*|../*|[A-Za-z]:[\\/]*) return 1 ;;
    *:*) name="${PRIVATE_REMOTE%%:*}" ;;
    *) return 1 ;;
  esac
  type=$(rclone listremotes --long 2>/dev/null | awk -v n="$name:" '$1 == n { print $2; exit }')
  [ "$type" = crypt ]
}

# Called before any memory, plans or bundle transfer.
CRYPT_CHECKED=0
check_private_encryption() {
  [ "$CRYPT_CHECKED" = 0 ] || return 0
  if private_remote_is_crypt; then
    CRYPT_CHECKED=1
    return 0
  fi
  if [ "${PHYSPROOF_BACKUP_REQUIRE_CRYPT:-0}" = 1 ]; then
    echo "backup-offsite: PHYSPROOF_BACKUP_REQUIRE_CRYPT=1 but $PRIVATE_REMOTE is not an rclone crypt remote; nothing copied" >&2
    echo "Set PHYSPROOF_BACKUP_PRIVATE_REMOTE to a crypt remote (see the header of this script)." >&2
    return 1
  fi
  echo "backup-offsite: WARNING memory, plans and repo bundles go UNENCRYPTED to $PRIVATE_REMOTE; set PHYSPROOF_BACKUP_PRIVATE_REMOTE to an rclone crypt remote (docs/DISASTER-RECOVERY.md)" >&2
  CRYPT_CHECKED=1
}

preflight_light() {
  local d plan parent count=0
  for d in "$MEM_DIR" "$PLANS_DIR"; do
    if [ -z "$d" ] || [ ! -d "$d" ] || [ ! -r "$d" ]; then
      echo "backup-offsite: source directory missing or unreadable: $d" >&2
      return 1
    fi
  done
  if [ -n "$PLANS_FILES" ]; then
    if [ ! -f "$PLANS_FILES" ] || [ ! -r "$PLANS_FILES" ]; then
      echo "backup-offsite: project plans manifest missing or unreadable: $PLANS_FILES" >&2
      echo "List only this project's relative plan filenames, or set PHYSPROOF_BACKUP_PLANS_DIR to a dedicated directory." >&2
      return 1
    fi
    while IFS= read -r plan || [ -n "$plan" ]; do
      [ -n "$plan" ] || continue
      case "$plan" in
        /*|..|../*|*/../*|*/..) echo "backup-offsite: invalid relative plan path: $plan" >&2; return 1 ;;
        .env*|*/.env*|.git/*|*/.git/*) echo "backup-offsite: excluded plan path: $plan" >&2; return 1 ;;
      esac
      if [ ! -f "$PLANS_DIR/$plan" ] || [ ! -r "$PLANS_DIR/$plan" ]; then
        # A plan listed in the manifest that has since been deleted must not
        # stop the memory and docs backup (session 1016's close-out failed on
        # exactly this, 2026-10-25). Warn, count it, and keep going; the
        # summary line below counts the stale manifest entries. A manifest
        # whose every entry is missing still fails below (no partial copy).
        echo "backup-offsite: WARNING selected plan missing or unreadable, skipped: $PLANS_DIR/$plan (prune it from $PLANS_FILES)" >&2
        MISSING_PLANS=$((MISSING_PLANS + 1))
        continue
      fi
      # Rclone skips symlinked directories too, even with --files-from-raw.
      # A selected leaf behind one must fail rather than report a partial backup.
      parent="$plan"
      while [ "$parent" != . ]; do
        if [ -L "$PLANS_DIR/$parent" ]; then
          echo "backup-offsite: selected plan traverses a symlink: $PLANS_DIR/$plan" >&2
          return 1
        fi
        parent=$(dirname "$parent")
      done
      count=$((count + 1))
    done < "$PLANS_FILES"
    if [ "$count" -eq 0 ]; then
      # Partial staleness proceeds (warned above); a manifest with no present
      # plan still fails before any transfer, per docs/DISASTER-RECOVERY.md.
      if [ "$MISSING_PLANS" -gt 0 ]; then
        echo "backup-offsite: no usable manifest entries ($MISSING_PLANS listed plan(s) missing): $PLANS_FILES" >&2
      else
        echo "backup-offsite: project plans manifest is empty: $PLANS_FILES" >&2
      fi
      return 1
    fi
  fi
}

light_backup() {
  local plan_args=(--exclude '.git/objects/tmp_*' --exclude '.env*')
  # Validate every source before copying anything. Backup reads source files;
  # it never initializes, stages, or commits the user's memory/plans repos.
  preflight_light
  check_private_encryption
  if [ -n "$PLANS_FILES" ]; then plan_args=(--files-from-raw "$PLANS_FILES"); fi
  echo "backup-offsite: memory $MEM_DIR → $MEM_REMOTE"
  echo "backup-offsite: plans $PLANS_DIR → $PLANS_REMOTE${PLANS_FILES:+ (manifest: $PLANS_FILES)}"
  # Copy preserves remote-only files; the project key keeps this Mac's MEMORY.md
  # and any existing .git history separate from the legacy Linux corpus.
  rclone copy "$MEM_DIR" "$MEM_REMOTE" "${RCLONE_ARGS[@]}" --exclude '.git/objects/tmp_*' --exclude '.env*' -q
  rclone copy "$PLANS_DIR" "$PLANS_REMOTE" "${RCLONE_ARGS[@]}" "${plan_args[@]}" -q
  docs_sync
  if [ "$MISSING_PLANS" -gt 0 ]; then
    echo "backup-offsite: light backup done with $MISSING_PLANS stale manifest entr$([ "$MISSING_PLANS" -eq 1 ] && echo y || echo ies) skipped (memory + plans → $PRIVATE_REMOTE, project docs → $REMOTE)"
  else
    echo "backup-offsite: light backup done (memory + plans → $PRIVATE_REMOTE, project docs → $REMOTE)"
  fi
}

docs_sync() {
  # Copy the always-load docs to a flat, small Drive folder that the claude.ai
  # Project syncs from. Staged through a temp dir so rclone never has to walk
  # the working tree (.lake alone is hundreds of thousands of files). Remote-only
  # documents are retained; deleting obsolete copies is a separate operation.
  local stage n
  stage=$(mktemp -d)
  mkdir -p "$stage/docs" "$stage/META/claude-project"
  for f in "${DOCS_TOPLEVEL[@]}"; do
    [ -f "$PROJECT_DIR/$f" ] && cp "$PROJECT_DIR/$f" "$stage/$f"
  done
  cp "$PROJECT_DIR"/docs/*.md "$stage/docs/" 2>/dev/null || true
  cp "$PROJECT_DIR"/META/claude-project/*.md "$stage/META/claude-project/" 2>/dev/null || true
  n=$(find "$stage" -type f | wc -l)
  local rc=0
  rclone copy "$stage" "$REMOTE/project-docs" "${RCLONE_ARGS[@]}" -q || rc=$?
  rm -rf "$stage"
  [ "$rc" -eq 0 ] || return "$rc"
  echo "backup-offsite: docs copy done ($n files → $REMOTE/project-docs)"
}

full_backup() {
  local ts bundle
  check_private_encryption
  ts=$(date +%Y%m%d-%H%M%S)
  bundle=$(mktemp -d)/physproof-${ts}.bundle
  # --all: every branch and tag, not just main (audit: only main was mirrored).
  git -C "$PROJECT_DIR" bundle create "$bundle" --all --quiet
  git -C "$PROJECT_DIR" bundle verify "$bundle" >/dev/null
  rclone copy "$bundle" "$PRIVATE_REMOTE/repo" -q
  rm -f "$bundle"; rmdir "$(dirname "$bundle")" 2>/dev/null || true
  # Retention: keep the newest $KEEP_BUNDLES bundles.
  rclone lsf "$PRIVATE_REMOTE/repo" --include 'physproof-*.bundle' | sort | head -n -$KEEP_BUNDLES | \
    while read -r old; do rclone deletefile "$PRIVATE_REMOTE/repo/$old" -q; done
  mkdir -p "$(dirname "$STAMP")"; date +%s > "$STAMP"
  echo "backup-offsite: full bundle physproof-${ts}.bundle → $PRIVATE_REMOTE/repo (keeping last $KEEP_BUNDLES)"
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
