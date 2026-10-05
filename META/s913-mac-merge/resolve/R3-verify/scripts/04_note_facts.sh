#!/usr/bin/env bash
REPO=/home/mischa/projects/PhysProof
R=/home/mischa/projects/.physproof-merge-s913/META/s913-mac-merge/resolve/R3
V=/home/mischa/projects/.physproof-merge-s913/META/s913-mac-merge/resolve/R3-verify
echo "== quote vs BASE lines 293-303"
python3 - <<'PY'
V='/home/mischa/projects/.physproof-merge-s913/META/s913-mac-merge/resolve/R3-verify/blobs/'
R='/home/mischa/projects/.physproof-merge-s913/META/s913-mac-merge/resolve/R3/'
base=open(V+'base912.md',encoding='utf-8').read().split('\n')
m=open(R+'session-912.merged.md',encoding='utf-8').read().split('\n')
q=[l for l in m[640:] if l.startswith('>')]
print('quoted lines',len(q))
orig=base[292:303]
print('orig first/last:',repr(orig[0][:40]),repr(orig[-1][:40]))
ok=[ql==('> '+ol) for ql,ol in zip(q,orig)]
print('all 11 equal "> "+BASE line:',all(ok) and len(q)==11, ok)
PY
echo "== commit dates"
for c in 93871365e 000be0c94 9639d6d50 460a785f1 b17079352 fa82c1040 a0d7bbc2f 6f4e0e1d2 32aa06acd 68b72f3cb 3af4a3c40 39e63df19 d9a7e1e9b b5dbc9c23; do
  git -C $REPO log -1 --date=iso-strict --format='%h | author %ad | commit %cd | %an | %s' $c | cut -c1-260
done
echo "== ancestry"
git -C $REPO merge-base fa82c1040 39e63df19
git -C $REPO merge-base --is-ancestor d9a7e1e9b 39e63df19 && echo "CODEX IS ancestor of THEIRS2" || echo "CODEX not ancestor of THEIRS2"
git -C $REPO merge-base --is-ancestor b5dbc9c23 39e63df19 && echo "b5dbc9c23 is ancestor of THEIRS2"
git -C $REPO rev-list --count b5dbc9c23..d9a7e1e9b
git -C $REPO rev-list --count 93871365e..fa82c1040
git -C $REPO rev-list --count 93871365e..39e63df19
echo "000be0c94 parent: $(git -C $REPO rev-parse --short=9 000be0c94^)"
echo "== local commits by date"
git -C $REPO log --date=short --format='%ad' 93871365e..fa82c1040 | sort | uniq -c
echo "== reflog sourcehut/main"
git -C $REPO reflog show --date=iso refs/remotes/sourcehut/main | head -20
echo "== reflog codex branch"
git -C $REPO reflog show --date=iso refs/remotes/sourcehut/codex/session-replay-strong-convergence | head
echo "== heartbeat mentions in merged 912 journal"
grep -n -i 'heartbeat' $R/session-912.merged.md | cut -c1-220
