# R2-verify — exact corrections to R2/LANDING.md

Author: Claude Fable (Linux seat), verifier of unit R2. Written 2026-10-05 (local, -0600).
**Nothing below was run.** It changes the live main checkout; I did not test it there, and hard rule 2
lists the git write commands a scratch-repository test would need. Statements about git's behaviour are
INFERRED from git's documented behaviour and marked so.

## L1 (MAJOR) — the step-3 command block fails as written; replace it

Why (MEASURED facts, INFERRED consequence): in the main checkout `.session-number` is dirty (`913`, HEAD has
`912`), the merge commit changes that path (`912` -> `916`), and step 2's restore list excludes it
(`grep -v -x -e 'JOURNAL/activity.log' -e '.session-number'`). The step-3 block runs
`git -C $MAIN merge --ff-only MERGE` without moving the file; the move is described only in step 4's
prose, after the block. git refuses a fast-forward that would overwrite a locally modified file
(INFERRED). At that point the block has already renamed `JOURNAL/activity.log` away and holds the
appenders' lock; the next lines would then write a log made of the tail alone. The seven dirty paths of
other units (`README.md`, `ROADMAP.md`, four `docs/` files, `.heartbeat-signals.json`) and the two
untracked `JOURNAL/session-913*.svg` files stop the fast-forward in the same way if their units' steps
have not run.

Replace the code block of step 3 by this one (it also carries step 4's two commands, so step 4 keeps only
its explanation):

```
set -e                                                            # stop at the first failing line
# 0. nothing else may be in the way of the fast-forward
git -C $MAIN diff --name-only HEAD MERGE | sort > "$BK/merge-changes.txt"
{ git -C $MAIN diff --name-only HEAD; git -C $MAIN ls-files --others; } | sort -u > "$BK/local-files.txt"
comm -12 "$BK/merge-changes.txt" "$BK/local-files.txt" \
  | grep -v -x -e 'JOURNAL/activity.log' -e '.session-number' > "$BK/still-in-the-way.txt" || true
test ! -s "$BK/still-in-the-way.txt" || { echo "STOP, set these aside first:"; cat "$BK/still-in-the-way.txt"; exit 1; }

exec 9>>$MAIN/.activity-log.lock; flock -w 30 9                   # block the appenders (they wait up to 5 s each)
mv $MAIN/.session-number "$BK/session-number.913"                 # the merge changes this path (912 -> 916)
mv $MAIN/JOURNAL/activity.log "$BK/activity.log.set-aside"        # atomic rename; the path is now absent
git -C $MAIN merge --ff-only MERGE || {                           # on refusal put both files back and stop
    mv "$BK/session-number.913" $MAIN/.session-number
    test -e $MAIN/JOURNAL/activity.log && mv $MAIN/JOURNAL/activity.log "$BK/activity.log.fragment-during-refusal"
    mv "$BK/activity.log.set-aside" $MAIN/JOURNAL/activity.log
    test ! -e "$BK/activity.log.fragment-during-refusal" || cat "$BK/activity.log.fragment-during-refusal" >> $MAIN/JOURNAL/activity.log
    flock -u 9; echo "fast-forward refused; main checkout restored"; exit 1; }
printf '917\n' > $MAIN/.session-number                            # first thing after the merge: nothing may read 916 here
python3 $U/apply.py --tail-since $U/apply-run/snapshot-main.json --merge-ref MERGE \
        --log-file "$BK/activity.log.set-aside" --out "$BK"       # --merge-ref: fix/apply.guards.patch
cat "$BK/activity.log.tail" >> $MAIN/JOURNAL/activity.log         # lines written after apply.py's snapshot, 913 markers -> 917
flock -u 9
```

`git ls-files --others` is used without `--exclude-standard` on purpose: git overwrites an IGNORED
untracked file without asking when a merge brings a tracked file to the same path (INFERRED: the default
`--overwrite-ignore` of `git merge`). MEASURED today: of the paths added by 39e63df19 or d9a7e1e9b, only
`JOURNAL/session-913.svg` and `JOURNAL/session-913.mobile.svg` exist in the main checkout (untracked);
the merge commit adds further paths (continuity records, META evidence), so the check must run against
MERGE itself.

Between the two `mv` lines and the `printf`, `.session-number` is absent. MEASURED by reading the merged
`scripts/_session_continuity.py:182-191`: without `PHYSPROOF_SESSION_ID` the archive step reads
`.session-number`, and on `OSError` sets no `session_id` and `attribution` = `'unassigned'` — better than
`916`. (Gauge telemetry from the two daemons is not archived at all by the merged `emit.sh`.)

## L2 (MAJOR, for the owner and the merge record) — nothing a script reads reserves 917 for the Linux seat

MEASURED: the allocator is `scripts/start-session.sh:66-72` — "highest plain-numeric
`JOURNAL/session-*.md` + 1". It does not read `.session-number`, and it does not read
`JOURNAL/continuity/`. The merge commit holds journals up to 916, `.session-number` = `916`, and no
`JOURNAL/session-917.md` (R3's numbering record reserves 917 in prose only). Once the merge is pushed, a
`make session` on the Mac seat allocates **917** — the number the Linux seat's open session holds in its
working tree. Its first push would then replace the re-keyed 917 row of `.proof-kind-history.jsonl`
(`push-dashboard.sh:1001-1029` upserts the row keyed by `.session-number`), and both seats would write session-917
records: the collision this merge repairs for 913, one number later.
`docs/SESSION-CONTINUITY.md` already says how to prevent it: "The canonical `.session-number` is shared
state, not a concurrent reservation API. … Coordinate separate simultaneous sessions explicitly before
either writes shared lifecycle state."

Add to LANDING.md section 4, and to the merge record, this sentence:

> Session 917 is open on the Linux seat and is reserved only by this note and by the numbering record: the
> allocator (`scripts/start-session.sh:66-72`) reads journal file names, not `.session-number`. **No
> `make session` on the Mac seat until the Linux seat's session-917 close-out commit, which adds
> `JOURNAL/session-917.md`, has been pushed and pulled there.** After that the Mac seat allocates 918.

(The alternative — a `JOURNAL/session-917.md` placeholder inside the merge commit — would make the
allocator skip 917 without any coordination, but it also changes what the close-out gate of the Linux seat
finds; that is the journals unit's and the owner's call, not R2's.)

## L3 (minor) — add to section 6 ("What the session-917 close-out will change")

> - The session-identity reader (`scripts/activity_log.py`) attributes merged lines 3638-3701 to session 916.
>   They are the Linux seat's session-912 close-out tail and contain that session's own `session_end`
>   (line 3639, `session_end | 912 | Loop iteration 2. …`), three `pipeline_step` lines and one
>   `calibration` line (3700). Any per-session figure for 916 recomputed from the log on this machine
>   includes them (`emission-analytics.py` session_stats reads the whole corpus through that reader).
>   `.emission-compliance.json` holds no record for 913-916; once a 917 record exists those four are gaps
>   in the recorded range, and `emission-analytics.py:379-397` runs `backfill-compliance.py --apply` for
>   gaps. NOT verified here: whether that script would write records for 913-916 (I did not read it).
> - The ten leaked test events of 2026-10-04 (`note | observed | This is an actual test observation`,
>   merged lines 7547-7566) lie after the last `session_start` of session 917 (line 6915). `note` is in
>   `MANUAL_ACTIVITY_DEPRECATED`, "Deprecated but still counted" (`emission-compliance.py:77-83`; also
>   `emission-analytics.py:61`, `signal-health.py:34`). At the dry-run snapshot they were 10 of the 21
>   events of the counted manual-activity types in that window (the others: 3 strategy, 3 milestone,
>   2 discovery, 1 insight, 1 counterexample, 1 stuck), and none carries the `||` gloss marker.
>   `emission-compliance.py` measures the window since the last `session_start`, so the session-917
>   compliance record will count them unless the close-out opens a new window; the correction record for
>   the test events should say so.

## L4 (minor) — step 1: say which flag a re-run needs

After "exit 1 = a history input changed, re-run apply" add: "with `--only-built` if REGENERATE.md has
already been executed; then stage again, and check that
`GIT_OPTIONAL_LOCKS=0 git -C $WT diff --name-only` (working tree against index) is empty before
committing — apply.py compares the working files, not the index."
