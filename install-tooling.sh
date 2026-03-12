#!/bin/bash
# install-tooling.sh — Install continuous learning tooling into PhysProof project
# 
# Run from the PhysProof project root:
#   bash /path/to/install-tooling.sh
#
# This copies all scripts, creates directories, and sets up the workflow.
# Safe to re-run — won't overwrite JOURNAL entries or .sorry-db annotations.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "═══ Installing PhysProof Continuous Learning Tooling ═══"
echo "Target: $(pwd)"
echo ""

# Check we're in a Lean project
if [ ! -f "lakefile.toml" ] && [ ! -f "lakefile.lean" ]; then
    echo "WARNING: No lakefile found. Are you in the project root?"
    read -p "Continue anyway? [y/N] " -n 1 -r
    echo
    [[ $REPLY =~ ^[Yy]$ ]] || exit 1
fi

# Create directories
echo "→ Creating directories..."
mkdir -p scripts JOURNAL

# Copy scripts
echo "→ Installing scripts..."
for script in sorry-scan.sh lean-oracle.sh start-session.sh end-session.sh update-claude-context.sh; do
    if [ -f "$SCRIPT_DIR/scripts/$script" ]; then
        cp "$SCRIPT_DIR/scripts/$script" "scripts/$script"
        echo "   ✓ scripts/$script"
    fi
done

for script in next-target.py update-sorry.py; do
    if [ -f "$SCRIPT_DIR/scripts/$script" ]; then
        cp "$SCRIPT_DIR/scripts/$script" "scripts/$script"
        echo "   ✓ scripts/$script"
    fi
done

chmod +x scripts/*.sh

# Install Makefile (merge if exists)
if [ -f "Makefile" ]; then
    echo "→ Makefile exists — backing up to Makefile.bak and replacing"
    cp Makefile Makefile.bak
fi
cp "$SCRIPT_DIR/Makefile" Makefile
echo "   ✓ Makefile"

# Install lessons-learned if not exists
if [ ! -f "JOURNAL/lessons-learned.md" ]; then
    cp "$SCRIPT_DIR/JOURNAL/lessons-learned.md" JOURNAL/lessons-learned.md
    echo "   ✓ JOURNAL/lessons-learned.md (new)"
else
    echo "   ○ JOURNAL/lessons-learned.md (kept existing)"
fi

# Add to .gitignore
echo "→ Updating .gitignore..."
touch .gitignore
for entry in ".last-build-output" ".sorry-db.tmp" ".session-briefing.md" ".lake/" "build/"; do
    if ! grep -qF "$entry" .gitignore 2>/dev/null; then
        echo "$entry" >> .gitignore
        echo "   + $entry"
    fi
done

# Initial sorry scan
echo "→ Running initial sorry scan..."
bash scripts/sorry-scan.sh 2>/dev/null || echo "   (scan skipped — no .lean files yet?)"

echo ""
echo "═══ Installation Complete ═══"
echo ""
echo "Quick start:"
echo "  make session     — prepare for a Claude Code session"
echo "  make build       — build with structured error analysis"  
echo "  make targets     — see highest-impact proof targets"
echo "  make scan        — rescan sorry's"
echo "  make end         — wrap up session (scan + commit + summary)"
echo "  make stats       — full project statistics"
echo ""
echo "In Claude Code:"
echo "  'Read .session-briefing.md and CLAUDE.md. Pick the top sorry and work on it.'"
echo ""
