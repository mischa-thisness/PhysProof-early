# UNIT R3 — landing-time steps for the Linux seat's session art (task item d)

These steps act on the LIVE main checkout `/home/mischa/projects/PhysProof`. Unit R3 ran none
of them. They are for the orchestrator (or the owner) at landing time.

## Why, and why BEFORE the merge lands

MEASURED 2026-10-05:

- The main checkout holds two UNTRACKED files, the Linux seat's own art for its open session:

  | file | bytes | sha256 | git blob |
  |---|---|---|---|
  | `JOURNAL/session-913.svg` | 6722 | `d78c464112969fa9ad7c23002406c490ee86043f8110b487d3a500f8455993b1` | `24876bf1e817fb49ababff005eef945c0dcd79f9` |
  | `JOURNAL/session-913.mobile.svg` | 6517 | `8cacfb8a9b62a55e3fdc27b39723857dff9cd9e6068d479c4ba46d22f4626903` | `566d93a2f297a05076e4f82c82e5969fcd06ed57` |

  Both are byte-identical to fleet-1 S2's backups
  (`META/s913-mac-merge/understand/S2/backup/session-913.svg`, `…/session-913.mobile.svg`; same sha256).
- The merged tree TRACKS files of the same two names: the Mac seat's art for ITS session 913
  (blobs `0e2e67b32eb5f86332d2fcd2a757ecf2f5e8cf4a` and `e63de95cc79d3360f49a8a670aa31e77b505489e`
  at `39e63df19`; different images).
- So git will refuse to move the main checkout onto the merge commit while the untracked
  files are there ("untracked working tree files would be overwritten"), and a forced
  checkout would destroy the Linux art. INFERRED from git's documented behaviour; not
  tested on the live checkout.
- `scripts/push-dashboard.sh:1384-1394` pairs `JOURNAL/session-NNN.md` with
  `session-NNN.svg` / `session-NNN.mobile.svg` by file name, so art left under the name 913
  would be published as the art of the Mac seat's session 913.

Under the owner's decision ("Mac numbers stand") the Linux seat's open session is 917, so
its art belongs at `JOURNAL/session-917.svg` and `JOURNAL/session-917.mobile.svg`.

## The move (run BEFORE the main checkout is moved onto the merge commit)

```sh
cd /home/mischa/projects/PhysProof

# 0. preconditions: sources untracked and present, targets absent
git ls-files --error-unmatch JOURNAL/session-913.svg JOURNAL/session-913.mobile.svg 2>/dev/null \
  && { echo "STOP: already tracked here (the merge has landed?)"; exit 1; }
test -f JOURNAL/session-913.svg && test -f JOURNAL/session-913.mobile.svg || { echo "STOP: art missing"; exit 1; }
test ! -e JOURNAL/session-917.svg && test ! -e JOURNAL/session-917.mobile.svg || { echo "STOP: 917 art exists"; exit 1; }
sha256sum JOURNAL/session-913.svg JOURNAL/session-913.mobile.svg   # record; expected values in the table above

# 1. the move (no overwrite)
mv -n JOURNAL/session-913.svg        JOURNAL/session-917.svg
mv -n JOURNAL/session-913.mobile.svg JOURNAL/session-917.mobile.svg

# 2. verify: same bytes under the new names, old names gone
sha256sum JOURNAL/session-917.svg JOURNAL/session-917.mobile.svg
test ! -e JOURNAL/session-913.svg && test ! -e JOURNAL/session-913.mobile.svg && echo "old names free"
```

If the sha256 values at step 0 differ from the table, the art was edited after this
measurement (the checkout is live). That is not an error: move it anyway and record the new
hashes; the S2 backups then hold the older version.

After the merge has landed in the main checkout:

```sh
cd /home/mischa/projects/PhysProof
git hash-object JOURNAL/session-913.svg JOURNAL/session-913.mobile.svg
#   expect 0e2e67b32eb5f86332d2fcd2a757ecf2f5e8cf4a and e63de95cc79d3360f49a8a670aa31e77b505489e (the Mac seat's tracked art)
git status --short -- JOURNAL/session-917.svg JOURNAL/session-917.mobile.svg
#   expect two "??" lines: the Linux art stays UNTRACKED until session 917's close-out commits it
```

The 917 files are deliberately left untracked: the repository's close-out (`make end`)
commits a session's journal and art; committing them in the merge commit would publish art
for a session that has no journal or capsule yet.

## The number 913 inside the art (reported; the art was NOT edited)

MEASURED (`grep -n 913`), two occurrences per file, both the same footer string (once in the
file's layout-table comment, once in the rendered `<text>`):

- `JOURNAL/session-913.svg` lines 25 and 77:
  `Session 913 · StonesTheorem.lean §StonePortB · BorelGradeUnbounded.lean §10, §11b, §12 · supp E ⊆ σ was first proved on the Mac line (2026-09-27)`
- `JOURNAL/session-913.mobile.svg` lines 28 and 83:
  `Session 913 · StonesTheorem §StonePortB`

After the move the visible footer of the session-917 art reads "Session 913". Whether to
change it to 917 (for example "Session 917 (working label s913)") is the artist's edit at
session 917's close-out; the numbering-map record covers the label either way.

## Scripts

MEASURED in the merge worktree (`grep` over `scripts/`, `Makefile`, `tests/`, `dashboard/src`):

- No script hard-codes the art's file name or the number 913 for art. Art is addressed by
  pattern: `scripts/push-dashboard.sh:1384-1394` (journal path with `.md` replaced),
  `scripts/smoke-session-svg.py:632,963` and `scripts/lei-audit.py:751,779`
  (`JOURNAL/session-*.svg`, twin = stem + `.mobile.svg`), `scripts/directive-audit.py:246`.
- The only hard-coded `session-913` strings are Mac-line tests that read the Mac seat's
  JOURNAL/session-913.md (`tests/test-session-workflow.py:110,119,125,131,135,187`) and fixture
  event targets `session_913` in `tests/session-continuity-rendering.js:17,19`. Under "Mac
  numbers stand" both stay correct: JOURNAL/session-913.md is the Mac journal.
- NOT checked: whether `scripts/smoke-session-svg.py` passes on the two files under their new
  names (no repository script was run on the live checkout; the file content is unchanged by
  a rename, and that checker's twin rule needs only `session-917.mobile.svg` beside
  `session-917.svg`, which the move preserves).

## Related landing hazards seen while doing this unit (not R3 deliverables)

- The main checkout's `.session-number` is `913` (MEASURED). The orchestrator's decision (b)
  writes 917 into that working tree at landing. Until then every emit from the main checkout
  falls back to session id 913 (`scripts/_session_continuity.py`, `prepare_event`), which
  after the merge is the Mac seat's session.
- The main checkout's hook text shown to agents during this run proposed "Heartbeat 674 (the
  next global monotonic number)". After the merge 674 is taken (Mac main line) and the next
  free number is 686. Whatever computes that hint reads pre-merge state; do not write a
  heartbeat from the main checkout before it has landed the merged `heartbeats.md`.
- The main checkout's `JOURNAL/activity.log` holds 28 lines mentioning `session_913` /
  `session-913` (MEASURED 2026-10-05) from the Linux seat's open session. They are that
  seat's working label, covered by the numbering-map record; not edited.
