set -euo pipefail

PROJECT_DIR="/home/mischa/projects/PhysProof"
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
MEM_REMOTE="$REMOTE/memory/$PROJECT_KEY"
PLANS_REMOTE="$REMOTE/plans/$PROJECT_KEY"
STAMP="$HOME/.cache/physproof-backup-full.stamp"
KEEP_BUNDLES=4
MODE="${1:---auto}"
RCLONE_ARGS=(--contimeout 10s --timeout 30s --retries 2 --low-level-retries 2)

# Top-level files mirrored by docs_sync (docs/*.md and META/claude-project/*.md
# are added by glob). Keep this list in step with CLAUDE.md § Reference Documents.
DOCS_TOPLEVEL=(CLAUDE.md AUTONOMY.md DIRECTIVES.md PROTOCOLS.md OPERATIONS.md ROADMAP.md README.md CONTRIBUTING.md)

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
        echo "backup-offsite: selected plan missing or unreadable: $PLANS_DIR/$plan" >&2
        return 1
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
      echo "backup-offsite: project plans manifest is empty: $PLANS_FILES" >&2
      return 1
    fi
  fi
}
echo "PROJECT_DIR=$PROJECT_DIR"; echo "PROJECT_KEY=$PROJECT_KEY"; echo "MEM_DIR=$MEM_DIR"; echo "PLANS_DIR=$PLANS_DIR"; echo "PLANS_FILES=$PLANS_FILES"; echo "MEM_REMOTE=$MEM_REMOTE"; echo "PLANS_REMOTE=$PLANS_REMOTE"; preflight_light; echo "preflight exit=$?"
