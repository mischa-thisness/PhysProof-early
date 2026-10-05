#!/usr/bin/env bash
REPO=/home/mischa/projects/PhysProof
R1=/home/mischa/projects/.physproof-merge-s913/META/s913-mac-merge/resolve/R1/heartbeats.merged.md
echo "== heading lines for heartbeats 670..690 per version"
for ref in fa82c1040 39e63df19 d9a7e1e9b; do
  echo "--- $ref"
  git -C $REPO show $ref:heartbeats.md | grep -n -E '^#{1,3} .*(Heartbeat|heartbeat) *6(6[89]|7[0-9]|8[0-9])' | cut -c1-200
done
echo "--- R1 merged"
grep -n -E '^#{1,3} .*(Heartbeat|heartbeat) *6(6[89]|7[0-9]|8[0-9])' $R1 | cut -c1-200
echo "== provenance lines in R1 merged"
grep -n 'Provenance (merged' $R1 | cut -c1-420 | head -30
