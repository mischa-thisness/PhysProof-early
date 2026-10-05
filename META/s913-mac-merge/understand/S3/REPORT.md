# S3 — heartbeats.md + .heartbeat-signals.json (read-only analysis, 2026-10-04)

All paths relative to /home/mischa/projects/.physproof-merge-s913 unless absolute. Unit dir = META/s913-mac-merge/understand/S3/.

## 1. Heartbeats added since BASE (MEASURED: `git show REF:heartbeats.md`, header + bold date line)

BASE 93871365e: newest = 671 (line 87), 32343 lines, 670 entries.

OURS main (32385 lines, 672 entries):
| # | lines | date line |
| 673 | 87–99 | `**2026-09-29 11:33 · session 913 · the disguise was a derivative**` |
| 672 | 100–128 | `**2026-09-29 10:52 · session 913 · the other ledger**` |

THEIRS sourcehut/main (32460 lines, 677 entries):
| # | lines | date line |
| 678 | 87–95 | `**2026-10-04 14:35 · session 915 · The count can stay still**` |
| 677 | 96–125 | `**2026-10-04 12:41 · session 914 · The whole domain comes back**` |
| 676 | 126–136 | `**2026-10-04 12:23 · session 914 · What the check actually checked**` |
| 675 | 137–147 | `**2026-10-03 18:26 · session 913 · The cost of one shared import**` |
| 674 | 148–172 | `**2026-10-03 17:35 · session 913 · The domain is only half the rule**` |
| 673 | 173–189 | `**2026-09-27 20:45 · session 912 · a control changed; the lesson did not arrive**` |
| 672 | 190–204 | `**2026-09-27 19:49 · session 912 · the world outside the window**` |

Collision set by number: {672, 673}. All seven Mac entries must move (674–678 are free on OURS but the block must stay
contiguous and above OURS' newest; emit-heartbeat.sh requires the next label > max).

NOTE (MEASURED): Mac 672/673 carry the label `session 912`, not 913. The Mac seat CONTINUED session 912 on 2026-09-27
after the fork (`git diff 93871365e sourcehut/main -- JOURNAL/session-912.md`: +271/−9, sections
"## Dashboard audit continuation — 2026-09-27" ...; sourcehut/main:.session-number = 915, BASE = 912). So the Mac line
has FOUR session labels after BASE (912-continuation, 913, 914, 915), not three. 912 is not a colliding number
(OURS did not touch 912 after BASE), so the label is kept as `session 912` here; how the Mac's edits to
JOURNAL/session-912.md are merged is another unit's file.

CODEX branch sourcehut/codex/session-replay-strong-convergence (d9a7e1e9b; 32496 lines) — separate, NOT in this merge.
It shares Mac 672/673 (identical headers) and adds four that never reached sourcehut/main, whose numbers the Mac main
line later REUSED for different heartbeats:
| # | lines | date line |
| 677 | 87–109 | `**2026-09-28 16:40 · session 912 · The full replay finished**` |
| 676 | 110–145 | `**2026-09-28 12:40 · session 912 · Bounded filters, converging outputs**` |
| 675 | 146–183 | `**2026-09-28 12:10 · session 912 · The cost of checking the full specification**` |
| 674 | 184–208 | `**2026-09-28 10:42 · session 912 · The filter settles; the inspector is still working**` |
If the owner later merges CODEX, these four would take 681–684 (same rule). Not included in the deliverable.

Silent Mac edit to the pre-BASE region (MEASURED): THEIRS deleted the single blank line at EOF
(`diff` of the "### Heartbeat 671".."EOF" tails BASE vs THEIRS: `32257d32256 <` only). git auto-merged that into the
worktree file. OURS' tail is byte-identical to BASE (sha256 64396f09…). Whitespace only, no heartbeat text changed.
Preamble lines 1–86 identical on :1 :2 :3 (sha256 b25eaa5a…).

## 2. Precedent and format requirements

Precedent 8b0a50c80 (MEASURED, OURS heartbeats.md, entry 664 = Mac 649):
```
### Heartbeat 664
**2026-09-15 17:09 · session 905m · the average reads the mass where it sits**
> **Provenance (merged s905, 2026-09-18).** Written on the *Mac seat* line as heartbeat 649 (session label suffixed `m` to match the merged journals). Both lines numbered heartbeats 646–650 independently; the Mac line's five were renumbered 661–665 at the merge because every heartbeat parser keys on a unique integer. The date above is when it was written — earlier than 651–660 on this line.
```
i.e. (a) next free integers above main's newest, placed at the TOP of the file even though dated earlier; (b) session
label gets `m`; (c) one blockquote provenance line directly under the bold date line; (d) body untouched — the SVG
aria-label inside 664 still says "heartbeat 649". Journals of the precedent kept the ORIGINAL numbers in prose
(main:JOURNAL/session-902m.md:597 "heartbeat 646", session-904m.md:802 "heartbeat 648") under a file-level provenance banner.
Precedent 3e520c71e: no heartbeat handling needed — heartbeats.md is not in its diff; its Mac parent's newest was 669,
main's 670 (MEASURED `git show 3e520c71e^2:heartbeats.md`).

Scripts (identical on OURS and THEIRS: `git diff --stat main sourcehut/main` over the heartbeat scripts shows only
scripts/sync-heartbeats.sh, a tempfile-hardening change, staged cleanly):
- scripts/_heartbeat_re.py: `^###\s+Heartbeat\s+(?:\(sub-agent\s+(?P<sub>[^)]+)\)\s+)?(?P<num>[0-9]+)\b(?P<rest>.*)$`;
  bash twin `^### Heartbeat [0-9]+`. A letter suffix (`### Heartbeat 672m`) does not match the canonical regex at all
  (no `\b` between a digit and `m`; MEASURED below), so the entry would be swallowed into the previous block. Integers only.
- scripts/extract-heartbeats.py: entries in DOCUMENT order; `latest = entries[0]` (so the first entry in the file must be
  the newest); date/time/session/title read off the first bold date line; `SESSION_RE = session\s+(\d+)`.
- scripts/extract-heartbeat-signals.py: sorts by number descending; session = int of `session\s+(\d+)`.
- scripts/heartbeat-lint.py --strict fails on: > 6 distinct duplicate n (6 historical: 1,2,3,31,92,208), canonical vs
  bash count mismatch, a bodyless entry (<25 prose words) or missing PLG (n ≥ 400) within the last-20 window.
  No date-monotonicity check anywhere.
- scripts/emit-heartbeat.sh: an integer label must be > the largest `^### Heartbeat [0-9]+` in the file; inserts after
  the first `---` under `## Heartbeats`.

## 3. Renumbering

Mac 672→674, 673→675, 674→676, 675→677, 676→678, 677→679, 678→680 (own chronological order preserved).
File order: 680, 679, 678, 677, 676, 675, 674, 673(ours), 672(ours), 671 … — newest-number first, as precedent; the true
chronologically newest entry (Mac 678, 2026-10-04 14:35) is entries[0], so `latest` on the dashboard is right.
Session labels: 913→913m, 914→914m, 915→915m; 912 kept (see §1 NOTE).
Next heartbeat written on main after the merge is 681.

Cross-references to the Mac ORIGINAL numbers on THEIRS (MEASURED: git grep over all files changed BASE..THEIRS; raw
hits in xref-theirs-raw.txt; .sorry-db hits are false positives):
MUST CHANGE (live, user-facing, would point at OURS' different heartbeats after the merge):
- dashboard/src/html/spectral-gap.html:112 `<p>Heartbeats 672–673 follow the mathematical surprise and show how reader feedback changed this explanation.` → `Heartbeats 674–675` (file is new on the Mac line, absent on main).
ANNOTATE (prose; precedent left journal numbers as written, under a provenance banner):
- JOURNAL/session-912.md:552 "Heartbeat 672 records the reasoning and an explicit learning falsifier." ; :604 "Heartbeat 673 records that distinction." (Mac continuation — ambiguous with OURS' 672/673 after merge; the continuation needs a note "Mac heartbeats 672/673 = merged 674/675")
- JOURNAL/session-913.md (→913m):252 "Heartbeat **674**", :256 "Heartbeat **675**" (= merged 676, 677)
- JOURNAL/session-914.md (→914m):246 "heartbeats 676 and 677" (= merged 678, 679)
- JOURNAL/session-915.md (→915m):202 "heartbeat 678" (= merged 680)
- META/stone-uniqueness-2026-10-03/TODO.md:21,22,26 (674, 675); record-checks.log:17 "674 entries (max #675)"; publication-receipt.json:16 `"heartbeat_latest": 675`
- META/stone-borel-2026-10-04/VALIDATION.md:123 (677); publication-receipt.json:18 `"heartbeat_latest": "677"`
- META/dashboard-progress-2026-10-04/publication-receipt.json:27 `"heartbeat_latest": "678"`; verify-publication.py:93,94,119 hard-code label `'678'` (re-running it after the merge compares the wrong entry: merged 678 is Mac 676)
- META/spectral-gap-explainer-2026-09-27/VERIFICATION.md:44 "671 entries, newest label 672"
- files NAMED by original number: META/stone-uniqueness-2026-10-03/heartbeat-674-body.md, heartbeat-675-body.md; META/stone-borel-2026-10-04/heartbeat-676-body.md, heartbeat-677-body.md (dated evidence; keep names)
LEAVE (append-only logs / regenerable): JOURNAL/activity.log:3402,3470,3472,3530,3574,3585; .strategy-index.json:44301,44311,44341; README.md:182 AUTO-STATE heartbeats (677 on THEIRS; regenerates to 679).
No hit in .process-experiments*, docs/, Claude.Nature.md for 672–678 as heartbeat numbers.

## 4. .heartbeat-signals.json

MEASURED: written only by scripts/extract-heartbeat-signals.py (`OUT = ROOT / ".heartbeat-signals.json"`, input
`ROOT / "heartbeats.md"`, ROOT = parent of the script's dir; `make heartbeat-signals`). Purely derived: regenerating
from main:heartbeats.md in a sandbox reproduces main's committed file except line 3 `generated_at` (4 diff lines).
Deterministic except `generated_at` (two runs differ in that line only). The 675 conflict hunks come from
`line_start` shifting for every entry. Output cannot be redirected by a flag, but ROOT follows the script location,
so a copy of scripts/ + heartbeats.md under the unit dir runs with no tracked write (done: sandbox-merged/, sandbox-ours/).
Result for the merged file: heartbeat-signals.merged.run1.json (679 entries, most_recent_number 680).

## 5. Deliverables and check (all MEASURED, outputs on disk)

- heartbeats.top.merged.md — replacement for worktree heartbeats.md lines 1–249 (everything before `### Heartbeat 671` at line 250). sha256 047b0833…, 253 lines.
- heartbeats.full.merged.md — whole resolved file = main:heartbeats.md with the seven Mac entries inserted before `### Heartbeat 673`; 0 lines of main removed; keeps main's EOF blank line. sha256 03402760…, 32510 lines.
- build_and_check.py → check.out: RESULT PASS. 672/672 OURS entries strict-byte exactly once; 677/677 THEIRS bodies
  exactly once (header ignored, provenance line dropped, m-suffix undone, trailing newlines ignored); each of the 9
  new entries merged_count=1; per Mac entry the only changed body line is the bold date line (index 1), unchanged for
  the two session-912 entries; duplicate numbers in merged = the 6 historical ones only.
- sandbox-runs.out: heartbeat-lint --strict on merged: no new duplicate, cross-path 679=679, the 9 new entries all carry
  a PLG and a body (`--recent 9` exit 0). With the default 20 window it exits 1 on `PLG MISSING … #666` — PRE-EXISTING:
  the same lint on main's own file exits 1 with 7 missing (#666, 660, 659, 658, 657, 656, 654). Not caused by the merge.
  extract-heartbeats on merged: 679 entries, latest #680.

## 6. Hypothesis verdict

Holds: OURS' file is the base, the seven Mac entries are ported on top, nothing lost or duplicated. Three places
where "take OURS + port" needs care: (1) Mac 672/673 are labelled session 912, so the "913m/914m/915m" suffix rule
does not cover them; (2) the git auto-merge already took THEIRS' EOF-blank-line deletion outside the conflict hunk —
replacing only the conflict region leaves the file one byte off OURS' tail; (3) spectral-gap.html:112, a cleanly
merged Mac file, cites heartbeat numbers that change meaning.
