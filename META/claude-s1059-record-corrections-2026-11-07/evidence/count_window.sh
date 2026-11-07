#!/usr/bin/env bash
# Count Lean lines, assert_pure_kernel guards and `example` controls added to
# PhysProof/**/*.lean (root PhysProof.lean excluded) between two commits.
set -euo pipefail
B=${1:-008fad118}; H=${2:-ef1273f89}
lines=0; guards=0; examples=0; theorems=0; added=0; modified=0
cnt() { git show "$1:$2" 2>/dev/null | grep -c "$3" || true; }
while read -r st f; do
  case "$st" in A) added=$((added+1));; M) modified=$((modified+1));; *) echo "unexpected status $st $f" >&2; exit 2;; esac
  nb=$(git show "$B:$f" 2>/dev/null | wc -l || true); nh=$(git show "$H:$f" | wc -l)
  [ "$st" = A ] && nb=0
  lines=$((lines + nh - nb))
  for kind in guards examples theorems; do
    case $kind in guards) pat='^assert_pure_kernel ';; examples) pat='^example';; theorems) pat='^theorem ';; esac
    a=$(cnt "$H" "$f" "$pat"); b=0; [ "$st" = M ] && b=$(cnt "$B" "$f" "$pat")
    eval "$kind=\$(( $kind + a - b ))"
  done
done < <(git diff --name-status "$B" "$H" -- 'PhysProof/*.lean')
# Distinct guarded names present at H and absent at B, over the same files (a duplicate
# or a moved guard would make this differ from the line-count delta above).
newnames=$(git diff --name-status "$B" "$H" -- 'PhysProof/*.lean' | awk '{print $2}' | while read -r f; do
  comm -13 <(git show "$B:$f" 2>/dev/null | grep '^assert_pure_kernel ' | awk '{print $2}' | sort -u || true) \
           <(git show "$H:$f" | grep '^assert_pure_kernel ' | awk '{print $2}' | sort -u)
done | sort -u | wc -l)
echo "window=$B..$H added_modules=$added modified_modules=$modified net_lines=$lines guards=$guards new_guarded_names=$newnames examples=$examples theorems=$theorems"
