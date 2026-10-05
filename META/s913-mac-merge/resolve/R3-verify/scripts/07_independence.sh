#!/usr/bin/env bash
REPO=/home/mischa/projects/PhysProof
echo "== the 17 local commits"
git -C $REPO log --reverse --date=iso-strict --format='%h %ad %s' 93871365e..fa82c1040 | cut -c1-200
echo "== local commits whose message or diff mentions the Mac line / sourcehut / BorelSpectralSupport"
for c in $(git -C $REPO rev-list --reverse 93871365e..fa82c1040); do
  n=$(git -C $REPO show --format='%B' $c | grep -c -i -E 'mac line|mac seat|sourcehut|BorelSpectralSupport|mac_|codex|the Mac' )
  echo "$(git -C $REPO log -1 --format='%h %ad' --date=iso-strict $c) hits=$n"
done
echo "== files named mac_* or mentioning Mac in tree at fa82c1040 under META/s913-*"
git -C $REPO ls-tree -r --name-only fa82c1040 -- META | grep -i -E 'mac' | head -20
echo "== untracked main-checkout files (mtime) mentioning mac"
ls -la --time-style=full-iso $REPO/META/s913-integrate/ 2>/dev/null | head -30
echo "== remotes"
git -C $REPO remote -v
echo "== origin/main reflog"
git -C $REPO reflog show --date=iso refs/remotes/origin/main | head -12
echo "== does THEIRS2 tree/journals mention the Linux seat's s913 work?"
for f in JOURNAL/session-913.md JOURNAL/session-914.md JOURNAL/session-915.md JOURNAL/session-916.md; do
  echo "$f: $(git -C $REPO show 39e63df19:$f | grep -c -i -E 'linux seat|origin/main|b17079352|StonePortB|stoneGroupB|github')"
done
git -C $REPO grep -n -i -E 'StonePortB|stoneGroupB|stonesEquivB' 39e63df19 -- PhysProof | head -5
echo "(end grep)"
