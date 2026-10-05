#!/usr/bin/env bash
REPO=/home/mischa/projects/PhysProof
for c in 1f52934cd 6f4e0e1d2 32aa06acd 47c41d142 74ab2846f b5dbc9c23; do
  echo "################ $c"
  git -C $REPO show --stat --format='%h %ad %s' --date=iso-strict $c -- JOURNAL/session-912.md | head -5
  echo "--- removed lines (-) in this commit:"
  git -C $REPO show --format= -U0 $c -- JOURNAL/session-912.md | grep -E '^(-[^-]|@@)' 
  echo "--- added line count:"
  git -C $REPO show --format= -U0 $c -- JOURNAL/session-912.md | grep -cE '^\+[^+]|^\+$'
done
