#!/bin/bash
# end-session.sh — Wrap up a Claude Code session
# Delegates to session-end-full.sh which handles the complete pipeline:
#   sorry scan → CLAUDE.md → bridge journals → git commit/push → dashboard sync
#
# Usage: ./scripts/end-session.sh "What I did this session"

exec bash scripts/session-end-full.sh "${1:-session update}"
