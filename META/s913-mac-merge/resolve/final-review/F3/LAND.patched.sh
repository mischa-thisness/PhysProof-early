#!/usr/bin/env bash
# LAND.sh — land the two-seat merge on the Linux seat's main checkout.
#
#   LAND.sh land      fast-forward main to the merge branch, keeping every local file
#   LAND.sh oleans    replace main's .lake/build with the merged tree's (reflink copy) and
#                     confirm with a no-op build
#   LAND.sh push      push main to origin and sourcehut (fast-forward only), verify both tips
#
# Rehearsal: MAIN=<scratch clone> BK=<dir on the same filesystem> LAND.sh land   (nothing here is
# specific to the real checkout except the defaults below; see final-review/F3/REPORT.md).
# LAND_TEST_BEFORE_FF=<shell snippet> is evaluated just before the fast-forward, ONLY when MAIN is
# not the real checkout (to rehearse the refusal path).
#
# What "keeping every local file" means.  The main checkout holds the Linux seat's open
# session state: 55 dirty tracked files and two untracked art files.  Every one is copied to
# $BK before anything is touched.  Then:
#   - dirty copies of paths the merge changes are reset to main's blob; they are either
#     folded into the merge commit (history stores, unioned by resolve/R2/apply.py from these
#     very files) or stale session-start snapshots of regenerable reports;
#   - JOURNAL/activity.log (appended every minute by the daemons through emit.sh) is set
#     aside under the appenders' own lock, the merged file lands, and the lines written
#     after R2's snapshot are appended to it with their session markers re-keyed 913 -> 917;
#   - .session-number becomes 917 in the working tree the moment the merge has landed (the
#     merge commit carries 916, the last closed session);
#   - the Linux seat's art for its open session moves to JOURNAL/session-917*.svg (the merge
#     tracks the Mac seat's art at the 913 names).
set -euo pipefail

MAIN=${MAIN:-/home/mischa/projects/PhysProof}
WT=${WT:-/home/mischa/projects/.physproof-merge-s913}
MERGE=${MERGE:-s913-merge-mac}
U=${U:-$WT/META/s913-mac-merge/resolve/R2}
SNAP=${SNAP:-$U/apply-run/snapshot-main.json}
EXPECT_HEAD=${EXPECT_HEAD:-fa82c1040671766f7d8db3a61dba8cbed1644aa0}
EXPECT_MAC=${EXPECT_MAC:-39e63df195091d87b8829e7a62c4c1ccb5e77f15}
EXPECT_CODEX=${EXPECT_CODEX:-d9a7e1e9b}
REAL_MAIN=/home/mischa/projects/PhysProof
BK=${BK:-/home/mischa/projects/.physproof-merge-s913-landing-backup}
say() { printf '%s\n' "$*"; }
die() { say "STOP: $*"; exit 1; }

land() {
  [ "$(git -C "$MAIN" rev-parse --abbrev-ref HEAD)" = main ] || die "$MAIN is not on main"
  [ "$(git -C "$MAIN" rev-parse HEAD)" = "$EXPECT_HEAD" ] || die "main is not at $EXPECT_HEAD (someone committed, or it already landed)"
  local MSHA; MSHA=$(git -C "$MAIN" rev-parse "$MERGE^{commit}")
  git -C "$MAIN" merge-base --is-ancestor "$EXPECT_HEAD" "$MSHA" || die "$MERGE does not descend from main"
  git -C "$MAIN" merge-base --is-ancestor "$EXPECT_MAC" "$MSHA" || die "$MERGE does not contain the Mac line $EXPECT_MAC"
  git -C "$MAIN" merge-base --is-ancestor "$EXPECT_CODEX" "$MSHA" || die "$MERGE does not contain the codex branch $EXPECT_CODEX (two-parent merge commit?)"
  [ -z "$(git -C "$MAIN" diff --cached --name-only)" ] || die "main has staged changes"
  [ "$(git -C "$WT" rev-parse HEAD)" = "$MSHA" ] || die "$WT HEAD is not $MERGE"
  [ -z "$(git -C "$WT" status --porcelain --untracked-files=no)" ] || die "$WT has uncommitted tracked changes (a daemon started there? see F3 report D1)"
  if pgrep -u "$USER" -af 'emit-sysmetrics\.py|push-inverter\.sh' | grep -F -- "$WT/" >/dev/null; then die "a metrics daemon is running from $WT; stop it and restart the daemons from $MAIN first"; fi
  [ ! -e "$BK" ] || die "$BK exists (a previous landing attempt?); inspect it and move it away"
  # every history input of the merge must still be what apply.py read (activity.log may have grown)
  local vs
  vs=$(python3 "$U/apply.py" --main "$MAIN" --verify-snapshot "$SNAP" 2>&1) \
    || { say "$vs"; die "a history-bearing file in $MAIN changed after the merge was built; nothing was touched"; }
  mkdir -p "$BK"
  printf '%s\n' "$vs" > "$BK/verify-snapshot.out"
  [ "$(stat -c %d "$BK")" = "$(stat -c %d "$MAIN/JOURNAL")" ] || { rm -f "$BK/verify-snapshot.out"; rmdir "$BK"; die "$BK is not on the filesystem of $MAIN (the set-aside rename must be atomic)"; }

  # 1. back up every local file the landing can touch
  git -C "$MAIN" -c core.quotepath=off diff --name-only HEAD | sort > "$BK/dirty-tracked.txt"
  # exit 1 = "file changed as we read it" (activity.log is being appended; it is set aside under the lock below)
  ( cd "$MAIN" && tar -cf "$BK/main-dirty-tracked.tar" -T "$BK/dirty-tracked.txt" ) || [ $? -eq 1 ] || die "backup tar failed"
  [ "$(tar -tf "$BK/main-dirty-tracked.tar" | wc -l)" = "$(wc -l < "$BK/dirty-tracked.txt")" ] || die "backup tar does not hold every dirty tracked file"
  git -C "$MAIN" status --porcelain > "$BK/status-before.txt"
  for f in JOURNAL/session-913.svg JOURNAL/session-913.mobile.svg; do
    if [ -f "$MAIN/$f" ]; then cp -p "$MAIN/$f" "$BK/"; fi
  done
  ( cd "$BK" && sha256sum main-dirty-tracked.tar session-913*.svg 2>/dev/null > SHA256SUMS || true )
  say "backup: $(wc -l < "$BK/dirty-tracked.txt") dirty tracked files -> $BK/main-dirty-tracked.tar"

  # 2. the Linux seat's art -> session 917 (only while it is untracked here)
  if [ -f "$MAIN/JOURNAL/session-913.svg" ] && ! git -C "$MAIN" ls-files --error-unmatch JOURNAL/session-913.svg >/dev/null 2>&1; then
    [ ! -e "$MAIN/JOURNAL/session-917.svg" ] && [ ! -e "$MAIN/JOURNAL/session-917.mobile.svg" ] || die "session-917 art already exists"
    mv -n "$MAIN/JOURNAL/session-913.svg" "$MAIN/JOURNAL/session-917.svg"
    if [ -f "$MAIN/JOURNAL/session-913.mobile.svg" ]; then mv -n "$MAIN/JOURNAL/session-913.mobile.svg" "$MAIN/JOURNAL/session-917.mobile.svg"; fi
    say "moved the Linux seat's session art to JOURNAL/session-917*.svg"
  fi

  # 3. what is in the way of the fast-forward
  git -C "$MAIN" diff --name-only HEAD "$MSHA" | sort > "$BK/merge-changes.txt"
  git -C "$MAIN" ls-files --others | sort > "$BK/untracked-all.txt"          # ignored files included on purpose
  comm -12 "$BK/merge-changes.txt" "$BK/untracked-all.txt" > "$BK/in-the-way-untracked.txt"
  if [ -s "$BK/in-the-way-untracked.txt" ]; then say "untracked files the merge would overwrite:"; cat "$BK/in-the-way-untracked.txt"; die "set them aside first"; fi
  comm -12 "$BK/merge-changes.txt" "$BK/dirty-tracked.txt" > "$BK/in-the-way.txt"
  grep -v -x -e 'JOURNAL/activity.log' -e '.session-number' "$BK/in-the-way.txt" > "$BK/static.txt" || true
  # wait for a quiet moment: the daemons append a burst about once a minute; start 3-20 s after one
  local age i
  for i in $(seq 1 90); do
    age=$(( $(date +%s) - $(stat -c %Y "$MAIN/JOURNAL/activity.log") ))
    if [ "$age" -ge 3 ] && [ "$age" -le 20 ]; then break; fi
    sleep 1
  done
  exec 9>>"$MAIN/.activity-log.lock"
  flock -w 30 9 || die "could not take $MAIN/.activity-log.lock (nothing was changed except the art move)"
  if [ -s "$BK/static.txt" ]; then
    ( cd "$MAIN" && xargs -d '\n' -a "$BK/static.txt" git checkout HEAD -- )
    say "reset $(wc -l < "$BK/static.txt") dirty copies of paths the merge changes (all in the backup)"
  fi

  # 4. the fast-forward, with the appenders of activity.log blocked (lock taken above)
  local had_sn=0 t0; t0=$(date +%s)
  if [ -f "$MAIN/.session-number" ]; then mv "$MAIN/.session-number" "$BK/session-number.before"; had_sn=1; fi
  mv "$MAIN/JOURNAL/activity.log" "$BK/activity.log.set-aside"
  restore() {
    if [ "$had_sn" = 1 ]; then mv "$BK/session-number.before" "$MAIN/.session-number"; fi
    if [ -e "$MAIN/JOURNAL/activity.log" ]; then mv "$MAIN/JOURNAL/activity.log" "$BK/activity.log.fragment-during-refusal"; fi
    cp -p "$BK/activity.log.set-aside" "$MAIN/JOURNAL/activity.log"
    if [ -e "$BK/activity.log.fragment-during-refusal" ]; then cat "$BK/activity.log.fragment-during-refusal" >> "$MAIN/JOURNAL/activity.log"; fi
    if [ -s "$BK/static.txt" ]; then ( cd "$MAIN" && tar -xf "$BK/main-dirty-tracked.tar" -T "$BK/static.txt" ); fi
  }
  if [ -n "${LAND_TEST_BEFORE_FF:-}" ] && [ "$(cd "$MAIN" && pwd -P)" != "$REAL_MAIN" ]; then eval "$LAND_TEST_BEFORE_FF"; fi
  if ! git -C "$MAIN" merge --ff-only "$MSHA" > "$BK/ff.out" 2>&1; then
    restore || say "RESTORE INCOMPLETE: finish by hand from $BK (session-number.before, activity.log.set-aside, main-dirty-tracked.tar)"
    flock -u 9; cat "$BK/ff.out"
    die "fast-forward refused; the main checkout is back as it was (art already moved to session-917*.svg; backup in $BK)"
  fi
  printf '917\n' > "$MAIN/.session-number"      # first thing after the merge: nothing here may read 916
  if python3 "$U/apply.py" --main "$MAIN" --tail-since "$SNAP" --merge-ref "$MSHA" --log-file "$BK/activity.log.set-aside" --out "$BK" > "$BK/tail.out" 2>&1; then
    cat "$BK/activity.log.tail" >> "$MAIN/JOURNAL/activity.log"
    say "appended $(wc -l < "$BK/activity.log.tail") activity lines written after the merge snapshot"
  else
    flock -u 9; cat "$BK/tail.out"
    die "merge landed, but the activity tail was NOT appended: the pre-landing log is $BK/activity.log.set-aside"
  fi
  flock -u 9
  say "locked section took $(( $(date +%s) - t0 )) s (appenders give up waiting after 5 s and append unserialized)"
  # the landed log must be: merge blob + (tail and whatever was appended since)
  if ! git -C "$MAIN" show "$MSHA:JOURNAL/activity.log" | cmp -s - <(head -c "$(git -C "$MAIN" cat-file -s "$MSHA:JOURNAL/activity.log")" "$MAIN/JOURNAL/activity.log"); then
    say "WARNING: the landed activity.log does not start with the merge commit's blob; compare with $BK/activity.log.set-aside"
  fi
  say "landed: main is now $(git -C "$MAIN" rev-parse --short HEAD); .session-number = $(cat "$MAIN/.session-number")"
  git -C "$MAIN" status --porcelain --untracked-files=no > "$BK/status-after.txt" || true
  say "dirty tracked files after landing: $(wc -l < "$BK/status-after.txt") (expected: activity.log, .session-number, runtime files)"
}

oleans() {
  [ -d "$WT/.lake/build" ] || die "no build directory in $WT"
  [ "$(git -C "$MAIN" rev-parse HEAD)" = "$(git -C "$WT" rev-parse HEAD)" ] || die "main and the merge worktree are not at the same commit"
  [ -z "$(git -C "$WT" status --porcelain --untracked-files=no -- PhysProof PhysProof.lean lakefile.lean lake-manifest.json lean-toolchain)" ] || die "$WT has uncommitted Lean changes"
  [ -z "$(git -C "$MAIN" status --porcelain --untracked-files=no -- PhysProof PhysProof.lean lakefile.lean lake-manifest.json lean-toolchain)" ] || die "$MAIN has uncommitted Lean changes"
  [ -f "$WT/.build-clean-stamp" ] && [ -z "$(find "$WT/PhysProof" "$WT/PhysProof.lean" -name '*.lean' -newer "$WT/.build-clean-stamp" -print -quit)" ] || die "$WT build is not verified clean for its current sources"
  ! pgrep -u "$USER" -x lake >/dev/null || die "a lake process is running; wait for it"
  local ts; ts=$(date +%Y%m%dT%H%M%S)
  cp -a --reflink=always "$WT/.lake/build" "$MAIN/.lake/build.merged-$ts"
  mv "$MAIN/.lake/build" "$MAIN/.lake/build.pre-merge-$ts"
  mv "$MAIN/.lake/build.merged-$ts" "$MAIN/.lake/build"
  say "swapped .lake/build (previous build kept as .lake/build.pre-merge-$ts)"
  ( cd "$MAIN" && LAKE_NO_EMIT=1 LAKE_BUILD_REASON="post-merge confirmation (expected no-op)" bash scripts/lake-build.sh > "$BK/post-landing-build.out" 2>&1 ) || { tail -5 "$BK/post-landing-build.out"; die "post-landing build failed"; }
  grep -E 'Build completed|Found [0-9]+ errors' "$BK/post-landing-build.out" | tail -2
  say "modules rebuilt by the confirmation build: $(grep -c -E '^[✔ℹ⚠] \[[0-9]+/[0-9]+\] Built PhysProof' "$BK/post-landing-build.out" || true)"
}

push() {
  local H; H=$(git -C "$MAIN" rev-parse HEAD)
  [ "$(git -C "$MAIN" rev-parse --abbrev-ref HEAD)" = main ] || die "not on main"
  git -C "$MAIN" log --format='%h %G? %s' "$EXPECT_HEAD..$H" --first-parent | cut -c1-110
  local ro rs
  ro=$(git -C "$MAIN" ls-remote origin refs/heads/main | cut -c1-40)
  rs=$(git -C "$MAIN" ls-remote sourcehut refs/heads/main | cut -c1-40)
  [ -n "$ro" ] && [ -n "$rs" ] || die "could not read both remote tips; nothing pushed"
  # both remotes must still be where the merge was built from, or already at H (re-run)
  [ "$ro" = "$EXPECT_HEAD" ] || [ "$ro" = "$H" ] || die "origin/main is $ro, not $EXPECT_HEAD; nothing pushed"
  [ "$rs" = "$EXPECT_MAC" ] || [ "$rs" = "$H" ] || die "sourcehut/main is $rs, not $EXPECT_MAC: the Mac seat pushed after the merge was built; nothing pushed"
  say "pushing $H to sourcehut and origin"
  git -C "$MAIN" push sourcehut "$H:refs/heads/main" > "$BK/push-sourcehut.out" 2>&1 || { cat "$BK/push-sourcehut.out"; die "sourcehut push failed; origin NOT pushed"; }
  git -C "$MAIN" push origin "$H:refs/heads/main" > "$BK/push-origin.out" 2>&1 || { cat "$BK/push-origin.out"; die "origin push failed AFTER sourcehut was updated; re-run push"; }
  ro=$(git -C "$MAIN" ls-remote origin refs/heads/main | cut -c1-40)
  rs=$(git -C "$MAIN" ls-remote sourcehut refs/heads/main | cut -c1-40)
  say "origin:    $ro"; say "sourcehut: $rs"; say "local:     $H"
  [ "$ro" = "$H" ] && [ "$rs" = "$H" ] || die "a remote tip differs from local main"
}

case "${1:-}" in
  land) land ;;
  oleans) oleans ;;
  push) push ;;
  *) say "usage: LAND.sh land|oleans|push"; exit 64 ;;
esac
