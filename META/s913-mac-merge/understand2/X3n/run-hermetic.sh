#!/usr/bin/env bash
# Runs hermetic tests against the scratch export (own git repo; TMPDIR is its own lakefile-less git repo).
U=$(cd "$(dirname "$0")" && pwd); T=${T:-$U/tree}; OUT=${OUT:-$U/runs}; mkdir -p "$OUT"; cd "$T" || exit 2
export PYTHONDONTWRITEBYTECODE=1 TMPDIR=$U/tmp
for v in $(env | grep -o '^PHYSPROOF_[A-Z_]*'); do unset $v; done
for c in "$@"; do
  n=$(echo "$c" | tr ' /' '__'); s=$(date +%s.%N); timeout 300 $c > "$OUT/$n.out" 2>&1; rc=$?; e=$(date +%s.%N)
  printf '%s | rc=%s | %.1fs | %s\n' "$c" $rc "$(echo "$e - $s" | bc)" "$(grep -v '^$' "$OUT/$n.out" | tail -1 | cut -c1-140)"
done
