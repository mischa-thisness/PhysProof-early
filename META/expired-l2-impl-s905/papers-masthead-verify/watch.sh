#!/bin/bash
# usage: watch.sh <dir1> [dir2 ...] -- emits each new status line; exits when every dir has DONE
seen=""
while true; do
  cur=""
  for d in "$@"; do
    [ -f "$d/status.txt" ] && cur="$cur$(sed -e "s|^|$(basename "$d") |" -- "$d/status.txt")"$'\n'
  done
  cur=$(printf '%s' "$cur" | sort)
  comm -13 <(printf '%s\n' "$seen") <(printf '%s\n' "$cur") | grep -v '^$'
  seen="$cur"
  all=1
  for d in "$@"; do grep -q DONE -- "$d/status.txt" 2>/dev/null || all=0; done
  [ $all = 1 ] && exit 0
  sleep 2
done
