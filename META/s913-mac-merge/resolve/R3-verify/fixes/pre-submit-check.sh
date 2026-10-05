#!/usr/bin/env bash
# R3-verify: READ-ONLY guard to run BEFORE the `session-record.py add` commands of unit R3.
# The tool only checks that evidence paths EXIST (measured: it accepts 01/02 while heartbeats.md still
# carries conflict markers), and stored records are create-only, so the preconditions written as comments
# in SUBMIT-COMMANDS.txt must be checked mechanically.   usage: pre-submit-check.sh ROOT [STAGE_DIR]
# exit 0 = safe to submit; exit 1 = do not submit (each failed check is printed).  Writes nothing.
set -u
ROOT=${1:?usage: pre-submit-check.sh ROOT [STAGE_DIR]}
STAGE=${2:-$ROOT/META/s913-mac-merge/continuity-inputs}
fail=0
ok()  { echo "OK    $*"; }
bad() { echo "FAIL  $*"; fail=1; }
cd "$ROOT" || { echo "FAIL  cannot cd $ROOT"; exit 1; }
# 1. heartbeats.md is the merged file: no markers, six s917 provenance lines, each number 672..685 once
if grep -qE '^(<<<<<<<|=======|>>>>>>>)( |$)' heartbeats.md; then bad "heartbeats.md has conflict markers"; else ok "heartbeats.md has no conflict markers"; fi
n=$(grep -c '^> \*\*Provenance (merged s917, 2026-10-05)\.\*\*' heartbeats.md)
[ "$n" -eq 6 ] && ok "heartbeats.md has 6 s917 provenance lines" || bad "heartbeats.md has $n s917 provenance lines (want 6)"
hbok=1
for k in $(seq 672 685); do
  c=$(grep -c "^### Heartbeat $k\$" heartbeats.md); [ "$c" -eq 1 ] || { bad "heartbeats.md has $c entries '### Heartbeat $k' (want 1)"; hbok=0; }
done
[ "$hbok" -eq 1 ] && ok "heartbeats 672..685 each present exactly once"
if git rev-parse --git-dir >/dev/null 2>&1; then
  u=$(git ls-files -u -- heartbeats.md | wc -l); [ "$u" -eq 0 ] && ok "heartbeats.md is not unmerged in the index" || bad "heartbeats.md is still unmerged in the index ($u stage entries)"
fi
# 2. every evidence path of the inputs about to be submitted exists and is a regular file reached without symlinks
evok=1
for f in "$STAGE"/*.input.json; do
  [ -f "$f" ] || { bad "no staged inputs in $STAGE"; evok=0; break; }
  python3 - "$ROOT" "$f" <<'PY' || { fail=1; evok=0; }
import json,sys,os
root,f=sys.argv[1],sys.argv[2]; r=json.load(open(f)); bad=0
if 'recorded_at' in r: print('FAIL ',os.path.basename(f),'carries recorded_at'); bad=1
for e in r['evidence']:
    p=e.get('path')
    if not p: continue
    cur=root
    for part in p.split('/'):
        cur=os.path.join(cur,part)
        if os.path.islink(cur): print('FAIL ',os.path.basename(f),'evidence traverses symlink',p); bad=1
    if not os.path.isfile(os.path.join(root,p)): print('FAIL ',os.path.basename(f),'evidence missing',p); bad=1
sys.exit(bad)
PY
done
[ "$evok" -eq 1 ] && ok "all evidence paths of the staged inputs exist"
# 3. nothing submitted yet (a second submit of the same id is rejected, but a PARTIAL earlier run would be invisible)
c=$(ls JOURNAL/continuity/*.json 2>/dev/null | wc -l)
[ "$c" -eq 12 ] && ok "JOURNAL/continuity holds the 12 Mac records and nothing else" || bad "JOURNAL/continuity holds $c files (want 12 before the first add)"
# 4. exactly one of the two event-correction forms is staged at top level (never both)
s=$(ls "$STAGE"/0[5-7]-*.input.json 2>/dev/null | wc -l); b=$(ls "$STAGE"/a[1-6]-*.input.json 2>/dev/null | wc -l)
if { [ "$s" -eq 3 ] && [ "$b" -eq 0 ]; } || { [ "$s" -eq 0 ] && [ "$b" -eq 6 ]; }; then ok "one event-correction form staged (selector=$s, by-id=$b)"; else bad "event-correction forms staged: selector=$s by-id=$b (want 3/0 or 0/6)"; fi
# 5. the texts date the merge 2026-10-05 (local date); refuse on any other local day
d=$(date +%F); [ "$d" = "2026-10-05" ] && ok "local date is 2026-10-05" || bad "local date is $d: every text that dates the merge 2026-10-05 (journal note, banner, record author/ids/text, heartbeats provenance lines, MERGE-RECORD) would be wrong"
# 6. the evidence anchor is final (manual): print its last heading so the operator sees whether the commit-time sections were appended
echo "INFO  last headings of MERGE-RECORD.md:"; grep -n '^## ' META/s913-mac-merge/MERGE-RECORD.md | tail -3 | sed 's/^/        /'
[ "$fail" -eq 0 ] && { echo "PRE-SUBMIT: PASS"; exit 0; } || { echo "PRE-SUBMIT: FAIL — do not run session-record.py add"; exit 1; }
