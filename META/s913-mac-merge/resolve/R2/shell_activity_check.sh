#!/bin/bash
# R2 shell_activity_check.sh (READ-ONLY on both checkouts): verifies the MERGED
# JOURNAL/activity.log of a dry run with git show / head / tail / cmp / diff / sed only,
# i.e. without any apply.py code.
#   bash shell_activity_check.sh DRYRUN_DIR SCRATCH_DIR
# Reads: DRYRUN_DIR/tree/JOURNAL/activity.log, DRYRUN_DIR/snapshot-main.json,
#        DRYRUN_DIR/activity-rewrites.tsv, the main checkout's JOURNAL/activity.log,
#        blobs of BASE and THEIRS2.  Writes: four temp files under SCRATCH_DIR.
set -u
DRY="$1"; S="$2"
R=/home/mischa/projects/PhysProof
BASE=93871365e; THEIRS2=39e63df19
M="$DRY/tree/JOURNAL/activity.log"
NB=$(git -C "$R" show "$BASE:JOURNAL/activity.log" | wc -l)
NT=$(git -C "$R" show "$THEIRS2:JOURNAL/activity.log" | wc -l)
BY=$(python3 -c "import json,sys;print(json.load(open(sys.argv[1]))['files']['JOURNAL/activity.log']['bytes_used'])" "$DRY/snapshot-main.json")
echo "# shell-level check of MERGED JOURNAL/activity.log (git, head, tail, cmp, diff, sed only; no apply.py code)"
echo "BASE lines $NB; THEIRS2 lines $NT; MERGED lines $(wc -l < "$M"); main bytes used (snapshot) $BY"
head -n "$NT" "$M" | cmp - <(git -C "$R" show "$THEIRS2:JOURNAL/activity.log") \
    && echo "cmp: first $NT MERGED lines == THEIRS2 blob  -> OK"
head -c "$BY" "$R/JOURNAL/activity.log" | head -n "$NB" | cmp - <(git -C "$R" show "$BASE:JOURNAL/activity.log") \
    && echo "cmp: first $NB main lines == BASE blob  -> OK"
head -c "$BY" "$R/JOURNAL/activity.log" | tail -n +$((NB+1)) > "$S/local.block"
tail -n +$((NT+1)) "$M" > "$S/merged.local"
echo "local block lines $(wc -l < "$S/local.block"); MERGED tail lines $(wc -l < "$S/merged.local")"
diff --unchanged-line-format= --old-line-format='%dn
' --new-line-format= "$S/local.block" "$S/merged.local" > "$S/difflines.txt"
NDIFF=$(wc -l < "$S/difflines.txt")
echo "lines that differ: $NDIFF"
awk -F'\t' 'NR>1 && $1 ~ /^[0-9]+$/ {print $3}' "$DRY/activity-rewrites.tsv" > "$S/listed.txt"
cmp "$S/difflines.txt" "$S/listed.txt" \
    && echo "differing local-block line numbers == activity-rewrites.tsv column local_block_line ($(wc -l < "$S/listed.txt") lines)  -> OK"
PAIRS=$(paste -d'\n' \
    <(diff "$S/local.block" "$S/merged.local" | grep '^< ' | cut -c3- | sed -E 's/91[37]/91X/g') \
    <(diff "$S/local.block" "$S/merged.local" | grep '^> ' | cut -c3- | sed -E 's/91[37]/91X/g') \
    | uniq -c | awk '$1==2' | wc -l)
echo "old/new pairs equal once every 913|917 is masked: $PAIRS of $NDIFF"
echo "bytes: local block $(wc -c < "$S/local.block"), MERGED tail $(wc -c < "$S/merged.local") (equal: every rewrite is 3->7 in place)"
echo "leak lines in MERGED (line number, text; first/last of each run and the two lines after):"
sed -n '7547,7568p' "$M" | cut -c1-90 | nl -v7547 | sed -n '1p;10p;11p;20p;21p;22p'
