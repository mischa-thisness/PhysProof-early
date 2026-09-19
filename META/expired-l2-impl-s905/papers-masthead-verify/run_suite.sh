#!/bin/bash
# usage: run_suite.sh <port> <outdir> [harness.js] [scope: full|awareness]
# Runs the mobile-audit harness against the scratch server on <port>, in
# chunks that each fit well inside the 300 s cap.
PORT="$1"; OUT="$2"; HARNESS="${3:-/home/mischa/projects/PhysProof/.claude/worktrees/wf_89134ad6-d22-1/tests/dashboard-mobile-audit.js}"; SCOPE="${4:-full}"
WT=/home/mischa/projects/PhysProof/.claude/worktrees/wf_89134ad6-d22-1
export NODE_PATH="$WT/tests/node_modules"
LAND=844x390,740x360,932x430
URL="http://127.0.0.1:$PORT"
mkdir -p "$OUT"
run() { # name widths routes
  local name="$1" widths="$2" routes="$3"
  ( cd "$WT/tests" && timeout 300 node "$HARNESS" --skip-server --url "$URL" --widths "$widths" --routes "$routes" --out "$OUT/$name" > "$OUT/$name.log" 2>&1 )
  echo "$name exit=$?" >> "$OUT/status.txt"
}
: > "$OUT/status.txt"
if [ "$SCOPE" = "awareness" ]; then
  run aw "$LAND" /awareness,/in-verse,/wheeler-universe
  exit 0
fi
run c1 "$LAND" /awareness,/in-verse,/validation-as-proof,/chiang-reply,/cyclic-universe
run c2 "$LAND" /compression-intelligence,/aware-sun,/proof-indigestion,/language-of-thought,/common-model
run c3 "$LAND" /objectivity-geometry,/einselection-coarse-grained,/extractable-fraction,/p-vs-np,/yang-mills
run c4 "$LAND" /bootstrap,/gup,/riemann,/signed-riesz
run ctl 390,1280 /awareness,/in-verse,/validation-as-proof,/einselection-coarse-grained,/yang-mills
run essay "$LAND,390,1280" /wheeler-universe
echo DONE >> "$OUT/status.txt"
