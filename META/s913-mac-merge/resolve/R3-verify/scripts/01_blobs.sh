#!/usr/bin/env bash
set -u
V=/home/mischa/projects/.physproof-merge-s913/META/s913-mac-merge/resolve/R3-verify
R=/home/mischa/projects/.physproof-merge-s913/META/s913-mac-merge/resolve/R3
REPO=/home/mischa/projects/PhysProof
mkdir -p $V/blobs
for spec in "93871365e:JOURNAL/session-912.md:base912" "fa82c1040:JOURNAL/session-912.md:ours912" "39e63df19:JOURNAL/session-912.md:theirs912" "d9a7e1e9b:JOURNAL/session-912.md:codex912" "d9a7e1e9b:JOURNAL/mac-continuation-912-2026-09-28.md:codexcont"; do
  ref=${spec%%:*}; rest=${spec#*:}; p=${rest%%:*}; n=${rest#*:}
  git -C $REPO show $ref:$p > $V/blobs/$n.md
  echo "$n ref-blob=$(git -C $REPO rev-parse $ref:$p) lines=$(wc -l < $V/blobs/$n.md) hash-object=$(git hash-object --no-filters $V/blobs/$n.md)"
done
echo "merged hash-object:"
git hash-object --no-filters $R/session-912.merged.md $R/mac-continuation-912-2026-09-28.merged.md $R/dryrun-2026-10-05/JOURNAL/session-912.md $R/dryrun-2026-10-05/JOURNAL/mac-continuation-912-2026-09-28.md
wc -l $R/session-912.merged.md $R/mac-continuation-912-2026-09-28.merged.md
python3 - <<'PY'
V='/home/mischa/projects/.physproof-merge-s913/META/s913-mac-merge/resolve/R3-verify/blobs/'
R='/home/mischa/projects/.physproof-merge-s913/META/s913-mac-merge/resolve/R3/'
b=open(V+'base912.md','rb').read(); o=open(V+'ours912.md','rb').read(); t=open(V+'theirs912.md','rb').read(); c=open(V+'codex912.md','rb').read()
m=open(R+'session-912.merged.md','rb').read()
print('base==ours',b==o)
print('codex startswith theirs',c.startswith(t), 'tail lines',c[len(t):].count(b'\n'))
print('merged startswith theirs',m.startswith(t))
print('merged startswith codex',m.startswith(c),'tail lines',m[len(c):].count(b'\n'))
note=open(R+'journal-src/session-912.note-2026-10-05.md','rb').read()
print('tail==note',m[len(c):]==note)
print('theirs ends nl',t.endswith(b'\n'),'codex ends nl',c.endswith(b'\n'))
cc=open(V+'codexcont.md','rb').read(); mc=open(R+'mac-continuation-912-2026-09-28.merged.md','rb').read()
banner=open(R+'journal-src/mac-continuation.banner-2026-10-05.md','rb').read()
print('cont: merged endswith codex',mc.endswith(cc),'prefix==banner',mc[:len(mc)-len(cc)]==banner, 'banner newlines',banner.count(b'\n'))
print('cont first 300:',repr(cc[:300]))
# every theirs line present in merged in order at same index
tl=t.split(b'\n'); ml=m.split(b'\n'); cl=c.split(b'\n')
print('theirs lines identical at same idx', all(tl[i]==ml[i] for i in range(len(tl)-1)))
print('codex lines identical at same idx', all(cl[i]==ml[i] for i in range(len(cl)-1)))
PY
