#!/bin/bash
# check-line-endings.sh — Fail when an LF-only file carries CR.
#
# .gitattributes stores and checks out LF everywhere (`* text=auto eol=lf`).
# Bash entry points, git hooks, Makefile recipes, lean-toolchain and
# line-anchored greps (check-imports.sh's `^import Mathlib$`) break on CR,
# and evidence tooling hashes working-tree bytes. This gate reads
# `git ls-files --eol` and fails if any of those files is CRLF or mixed in
# the index (i/) or in the working tree (w/). Deliberately CR-bearing
# evidence under META is exempt (`-text` in .gitattributes).
#
# Usage: scripts/check-line-endings.sh   (exit 0 clean, 1 offenders listed)

set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

offenders=$(git ls-files --eol |
    awk -F'\t' '
        {
            split($1, f, /[ \t]+/)
            path = $2
            if (f[3] ~ /^attr\/-text/) next
            if (path ~/\.(sh|lean|py|json)$/ || path ~ /(^|\/)Makefile$/ ||
                path == "lean-toolchain" || path ~ /^\.githooks\//) {
                if (f[1] ~ /crlf|mixed/ || f[2] ~ /crlf|mixed/) print f[1] " " f[2] "  " path
            }
        }')

if [ -n "$offenders" ]; then
    echo "check-line-endings: CR found in LF-only files:" >&2
    echo "$offenders" >&2
    echo "Fix: git add --renormalize . (index), or delete the file and" >&2
    echo "     'git checkout -- <path>' to rewrite it as LF (working tree)." >&2
    exit 1
fi
echo "check-line-endings: OK"
