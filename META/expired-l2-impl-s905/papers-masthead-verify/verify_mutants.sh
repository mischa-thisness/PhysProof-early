#!/bin/bash
# Each mutant against the test(s) aimed at its branch. CAUGHT = the test failed.
P=/tmp/claude-1000/-home-mischa-projects-PhysProof/710e9aae-01fb-434a-830c-2541e5a2ff92/scratchpad/pm905
cd "$P" || exit 2
M=runs/mut
SUB=/awareness,/in-verse,/yang-mills
v() { # label expect(pass|fail) args...
  local label="$1" expect="$2"; shift 2
  local out; out=$(node verify.js "$@" 2>&1); local rc=$?
  local got=pass; [ $rc -ne 0 ] && got=fail
  local verdict
  if [ "$expect" = fail ]; then [ "$got" = fail ] && verdict=CAUGHT || verdict=MISSED; else [ "$got" = pass ] && verdict=CONTROL-OK || verdict=CONTROL-BROKEN; fi
  echo "== $label: $verdict"
  echo "$out" | grep -E '^(PASS|FAIL)' | sed 's/^/     /' | cut -c1-260
}
# CSS mutants
v "control after-bundle T1a"   pass --after runs/after --tests T1a
v "M1 block deleted"           fail --after $M/M1_block_deleted --tests T1a
v "M2 unboosted at old line 206" fail --after $M/M2_unboosted_at_206 --tests T1a
v "M3 option A only (no B rules)" fail --after $M/M3_option_A_only --tests T1a
v "M7 disclaimer hidden"       fail --after $M/M7_disclaimer_hidden --tests T1a
v "M8 dateline hidden"         fail --after $M/M8_dateline_hidden --tests T1a
v "control after-bundle T2"    pass --before runs/before --after runs/after --tests T2
v "M4 no viewport query"       fail --before runs/before --after $M/M4_no_viewport_query --tests T2
v "M5 width-only query"        fail --before runs/before --after $M/M5_width_only_query --tests T2
v "control after-bundle T3"    pass --before runs/before --after runs/after --tests T3
v "M6 essays included"         fail --before runs/before --after $M/M6_essays_included --tests T3
FLOOR=/awareness,/objectivity-geometry,/einselection-coarse-grained
v "control after-bundle T8"    pass --before runs/before --after runs/after --papers $FLOOR --tests T8
v "M9 plan-literal .byline"    fail --before runs/before --after $M/M9_plan_literal_byline --papers $FLOOR --tests T8
# harness fixture + mutants
v "control fixture T6"         pass --fixture $M/F_missing_selector --tests T6
v "H1 missing reads as 0"      fail --fixture $M/H1_missing_reads_as_zero --tests T6
v "H1b missing finding dropped" fail --fixture $M/H1b_missing_finding_dropped --tests T6
v "control subset T4,T5"       pass --after $M/HCTL_subset --papers $SUB --tests T4,T5
v "H2 no title fallback"       fail --after $M/H2_no_title_fallback --papers $SUB --tests T4
v "H3 fold vs width"           fail --after $M/H3_fold_vs_width --papers $SUB --tests T4
v "H4 declaration removed"     fail --after $M/H4_declaration_removed --papers $SUB --tests T5
if [ -f $M/H5_fold_gated/report.json ]; then
  v "H5 fold leaks into gate"  fail --after $M/H5_fold_gated --papers $SUB --tests T5
else
  echo "== H5: not run yet"
fi
