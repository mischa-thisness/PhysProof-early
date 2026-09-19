#!/bin/bash
# Produces harness data for every mutant; verification is run separately.
P=/tmp/claude-1000/-home-mischa-projects-PhysProof/710e9aae-01fb-434a-830c-2541e5a2ff92/scratchpad/pm905
WT=/home/mischa/projects/PhysProof/.claude/worktrees/wf_89134ad6-d22-1
export NODE_PATH="$WT/tests/node_modules"
H="$WT/tests/dashboard-mobile-audit.js"
LAND=844x390,740x360,932x430
CTL=/awareness,/in-verse,/validation-as-proof,/einselection-coarse-grained,/yang-mills
OUT="$P/runs/mut"
mkdir -p "$OUT"
: > "$OUT/status.txt"
harness() { # name harness widths routes port
  ( cd "$WT/tests" && timeout 300 node "$2" --skip-server --url "http://127.0.0.1:$5" --widths "$3" --routes "$4" --out "$OUT/$1" > "$OUT/$1.log" 2>&1 )
  echo "$1 harness exit=$?" >> "$OUT/status.txt"
}
serve_start() { # bundle port
  node "$P/serve.mjs" "$P/bundles/$1.mjs" "$2" > "$OUT/$1.serve.log" 2>&1 &
  SPID=$!
  for i in $(seq 1 100); do curl -s -o /dev/null --max-time 2 "http://127.0.0.1:$2/awareness" && break; sleep 0.2; done
}
serve_stop() { kill "$SPID" 2>/dev/null; wait "$SPID" 2>/dev/null; }

# ---- CSS mutants: each on its own server, only the rows its test needs ----
PORT=8800
for M in M1_block_deleted M2_unboosted_at_206 M3_option_A_only M7_disclaimer_hidden M8_dateline_hidden; do
  PORT=$((PORT+1)); serve_start "$M" "$PORT"
  harness "$M" "$H" 844x390 /awareness "$PORT"
  serve_stop
done
for M in M4_no_viewport_query M5_width_only_query; do
  PORT=$((PORT+1)); serve_start "$M" "$PORT"
  harness "$M" "$H" 390,1280 "$CTL" "$PORT"
  serve_stop
done
PORT=$((PORT+1)); serve_start M6_essays_included "$PORT"
harness M6_essays_included "$H" "$LAND,390,1280" /wheeler-universe "$PORT"
serve_stop
PORT=$((PORT+1)); serve_start M9_plan_literal_byline "$PORT"
harness M9_plan_literal_byline "$H" "$LAND" /awareness,/objectivity-geometry,/einselection-coarse-grained "$PORT"
serve_stop

# ---- harness fixture + mutants, against the AFTER server (8792) ----
for HM in F_missing_selector H1_missing_reads_as_zero H1b_missing_finding_dropped; do
  harness "$HM" "$P/hmutants/$HM.js" "$LAND" /awareness 8792
done
harness HCTL_subset "$H" "$LAND" /awareness,/in-verse,/yang-mills 8792
for HM in H2_no_title_fallback H3_fold_vs_width H4_declaration_removed H5_fold_gated; do
  harness "$HM" "$P/hmutants/$HM.js" "$LAND" /awareness,/in-verse,/yang-mills 8792
done
echo DONE >> "$OUT/status.txt"
