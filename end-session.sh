#!/bin/bash
# Convenience wrapper — delegates to scripts/end-session.sh
exec bash scripts/end-session.sh "${1:-session update}"
