# R2 — LANDING.md: what the landing step must do for the files in R2's scope

Author: Claude Fable (Linux seat), unit R2. Written 2026-10-05 (local, -0600).
**Nothing below was run by this unit** (hard rules 1, 2, 4: no write to the main checkout, no git write command). Every command that changes the main checkout is marked UNTESTED. `MAIN=/home/mischa/projects/PhysProof`, `WT=/home/mischa/projects/.physproof-merge-s913`, `U=$WT/META/s913-mac-merge/resolve/R2`, `MERGE` = the merge commit.

## 0. Why landing needs steps at all (MEASURED)

`git merge --ff-only` (or any checkout of MERGE) refuses to update a tracked path whose working copy is dirty when the merge changes that path. In the main checkout 48 dirty tracked paths are in R2's scope (`dryrun/landing-notes.tsv`, rebuilt by every apply.py run):

- **7 paths the merge commit does not change** (merged content == OURS' blob): `.auto-emit-state.json`, `.daemon-registry.json`, `.emit-stats-done`, `.last-build-emit`, `.sysmetrics.lock` (runtime) and `.modesty-audit-report.json`, `.warrant-empty-report.json` (neither line changed them). Git leaves these alone; the daemons keep writing three of them. Nothing to do.
- **41 paths the merge commit changes.** Their dirty copies must be out of the way before landing:
  - 39 are stores whose dirty copy is either folded into MERGED (`.proof-kind-history.jsonl`, `.retrospective.json`, `.proof-metrics-db`, `.sorry-db` — CHECK.out proves every record is in MERGED) or a stale session-start snapshot holding no history (`regen_audit.out`); none of them is written by a running daemon (mtimes of the 48 in `snapshot-main.json`: 35 at 2026-09-29 10:xx, 8 at 2026-09-29 11:xx, 1 at 2026-09-25 19:xx, 1 at 2026-10-04 16:xx = `.sysmetrics.lock`, 3 at 2026-10-05 = `.daemon-registry.json`, `.emit-stats-done`, `JOURNAL/activity.log`);
  - `JOURNAL/activity.log` (appended by the daemons through `scripts/emit.sh`) — step 3;
  - `.session-number` — step 4.

The other 7 of the 55 dirty tracked paths (`README.md`, `ROADMAP.md`, `docs/*`, `.heartbeat-signals.json`) are outside R2.

## 1. Before the merge commit is created

```
python3 $U/apply.py --apply --worktree $WT --out $U/apply-run          # rebuilds every union from MAIN's current files
python3 $U/apply.py --verify-snapshot $U/apply-run/snapshot-main.json  # immediately before committing; exit 1 = a history input changed, re-run apply
```
`apply-run/snapshot-main.json` records what was read from the main checkout (size, line count, sha256, mtime per file; for `activity.log` the byte offset `bytes_used`). **Keep it: step 3 needs it.** apply.py does not stage; stage the paths it lists (or pass `--stage`).

## 2. Set the 39 static dirty copies aside (UNTESTED; orchestrator / owner)

```
BK=/home/mischa/projects/.physproof-merge-s913-main-backup-$(date +%Y%m%dT%H%M%S); mkdir -p "$BK"
awk -F'\t' 'NR>1 && $5 !~ /^LEAVE/ {print $1}' $U/apply-run/landing-notes.tsv > "$BK/paths.txt"     # 41 paths
( cd $MAIN && cp -p --parents $(cat "$BK/paths.txt") "$BK"/ )                                        # backup of all 41 dirty copies
grep -v -x -e 'JOURNAL/activity.log' -e '.session-number' "$BK/paths.txt" > "$BK/static.txt"       # 39 paths
git -C $MAIN checkout HEAD -- $(cat "$BK/static.txt")                                               # dirty copies -> OURS' blobs (backup holds them)
```
The backup directory is outside both checkouts. Nothing is lost: the backup holds every dirty copy byte for byte.

## 3. JOURNAL/activity.log — land without losing a line the daemons write (UNTESTED)

MEASURED facts this relies on:
- every append goes through `emit.sh`'s `log_activity`, which takes `flock -w 5` on `$PROJECT_DIR/.activity-log.lock` and then does `printf '%s\n' "$1" >> "$ACTIVITY_LOG"` (main's `scripts/emit.sh:53-67`; same code in the merged `emit.sh:74-88`); on a lock wait over 5 s it appends anyway ("appending unserialized");
- `>>` opens the file per line, so no writer keeps a descriptor across the swap;
- the merged file is exactly `THEIRS2 + main[BASE-prefix .. bytes_used)` with the listed marker rewrites, so the lines the daemons add after the snapshot are exactly `main[bytes_used ..)`.

INFERRED (git behaviour, not tested here): git updates a tracked path whose working file is *missing* without complaint (unpack-trees treats ENOENT as up to date).

```
exec 9>>$MAIN/.activity-log.lock; flock -w 30 9                      # block the appenders (they wait up to 5 s each)
mv $MAIN/JOURNAL/activity.log "$BK/activity.log.set-aside"           # atomic rename; the path is now absent
git -C $MAIN merge --ff-only MERGE                                   # lands everything, writes the merged activity.log
python3 $U/apply.py --tail-since $U/apply-run/snapshot-main.json --log-file "$BK/activity.log.set-aside" --out "$BK"
cat "$BK/activity.log.tail" >> $MAIN/JOURNAL/activity.log            # the lines written after apply.py's snapshot, 913 markers -> 917
flock -u 9
```
`--tail-since` refuses (exit 2) if the set-aside file does not start with the snapshotted bytes. If the fast-forward takes more than 5 s an `emit.sh` call may give up waiting and append "unserialized": if it creates `JOURNAL/activity.log` before git writes it, the merge stops with a local-changes error on that one path — move the fragment into `$BK`, append its lines after the tail, and repeat the merge. If landing is done differently (reset, checkout of a branch), the invariant to keep is the same: *landed file = MERGE's blob + main's bytes after `bytes_used`*.

Check afterwards (read-only):
```
git -C $MAIN show MERGE:JOURNAL/activity.log | cmp - <(head -c $(git -C $MAIN cat-file -s MERGE:JOURNAL/activity.log) $MAIN/JOURNAL/activity.log)   # landed file starts with MERGE's blob
```
After landing the file is dirty again (tail + new daemon lines). That is the normal state of this file between close-outs.

## 4. .session-number — write 917 into the MAIN checkout's working tree (UNTESTED)

The merge commit carries `916` (THEIRS2's blob; apply.py never writes this file — CHECK.out part 4 shows a fake worktree's copy untouched). In the main checkout the file is dirty (`913`, the open session's working label), so it is among the paths set aside in step 2's backup; move it away with the others or right before the merge (`mv $MAIN/.session-number "$BK/session-number.913"`), then **immediately after the fast-forward**:

```
printf '917\n' > /home/mischa/projects/PhysProof/.session-number
```
The file is then dirty against MERGE (917 vs 916) until the session-917 close-out commits it — the repository's normal state during an open session (`scripts/start-session.sh:190` writes N at a session start; the close-out commits it).

What reads the file there (MEASURED by grep of the merged `scripts/`, unless marked):
- **the close-out gate** — `scripts/end-session.sh:103-104` sets `CURRENT_SID` from it and line 118 runs `session_helpers.py continuity-check --session "$CURRENT_SID" --phase close`. Fleet-2 X1a simulated (not re-run here): with `916` or `913` in the file the gate exits 0 **on the Mac seat's journal and capsule**, so a local `make end` would commit and emit under a Mac session; with `917` it exits 1 until `JOURNAL/session-917.md` and a 917 capsule exist. **No `make end` on this machine before the file says 917.**
- **event attribution** — `scripts/_session_continuity.py:184` (`sid=(Path(root)/'.session-number').read_text().strip()`) is the fallback identity for `emit.sh`; the two running daemons (`emit-sysmetrics.py --interval 30`, pid 7194; `push-inverter.sh --loop 60`, pid 7214, both started from the main checkout) call `emit.sh` continuously. Until the file says 917 their events carry `913` or `916`, both of which are Mac sessions in the merged history. This has been true of `913` since the Mac line published its session 913; the window in which the file reads `916` is the time between the fast-forward and the `printf`.
- `scripts/push-dashboard.sh:1001` (the key of the `.proof-kind-history.jsonl` row it upserts — the re-keyed 917 row is replaced at the first push), `:117`; `scripts/emit-heartbeat.sh:216`; `scripts/attempt-log.py:30` / `road.py:66` / `brute-prove.py:436` (session stamped on new records); `scripts/update-doc-state.py:91` and `check-doc-freshness.py:154` (AUTO-STATE "current session"); `scripts/temporal-check.sh:89`; `scripts/compose-briefing.py:91`; `scripts/session-loop.sh:414,623`; `scripts/deploy-dashboard.sh:968`; `scripts/build-proof-atlas.py:1951`.
- NOT a reader: session allocation. `scripts/start-session.sh:66-72` takes "highest plain-numeric `JOURNAL/session-*.md` + 1" = 917 after landing (apply.py checks this against THEIRS2's tree). So a `make session` after landing would also write 917 — but it would start a *new* session rather than continue the open one; whether the open local session is closed as 917 directly or re-opened is the owner's / close-out unit's call, not R2's.

## 5. After landing (read-only checks)

```
git -C $MAIN status --porcelain --untracked-files=no     # expected dirty: activity.log, .session-number, the 7 LEAVE paths, plus non-R2 paths handled by their units
python3 $U/independent_check.py $U/apply-run              # the union proof still holds against main's files as they were read (compares the apply-run tree)
```
The correction record for the leaked test events can cite the merged log's lines **7547-7566 and 7568** (see REPORT.md §4; these numbers are stable because the lines lie before the snapshot offset, and are recomputed in every apply-run's CHECK.out).

## 6. What the session-917 close-out will change in R2's stores (INFERRED from the writers)

- `.proof-kind-history.jsonl`: the 917 row (now the re-keyed local row dated 2026-09-29, with `merge_rekey`) is replaced by a fresh row; the provenance field goes with it. The `merge_variants` note on row 912 stays.
- `.retrospective.json` (105 records) and `.proof-metrics-db` (107) are trimmed to the last 100 by their writers, as after the s905 merge.
- every REGENERABLE file gets this machine's value for the merged tree.
