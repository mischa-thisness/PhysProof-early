# F1 — prose and claims: final review of the staged two-seat merge

Reviewer: independent final-review unit F1, 2026-10-05 (MDT). Read-only on both checkouts; no lake, no network.
Method: merge-authored text isolated per file as "lines of the staged blob present on none of fa82c1040 / 39e63df19 /
d9a7e1e9b"; every count below recomputed from the index (`git show :PATH`), git history, or the evidence files.
MEASURED = I ran the check. INFERRED = reasoned from measured facts.

Verdict: READY-WITH-FIXES. Nothing found that makes the tree wrong; two sentences of the permanent record are
contradicted by their own evidence (D1, D2), one class of newly authored text contradicts the numbering decision (D3),
the rest are imprecisions. All fixes to MERGE-RECORD.md / COMMIT-MSG.txt are text-only. Fixes inside .lean files are
comment-only but change file hashes: they need a rebuild before the "build green on the staged tree" claim holds again;
the alternative for those is to disclose them in MERGE-RECORD open item 4 (text given in D3).

## Defects

D1 MAJOR — MERGE-RECORD.md:139-140 "the Linux seat's 672/673 were never public."
  MEASURED: the same paragraph quotes `.sync-heartbeats.log` `2026-09-29T16:52:11Z OK http=200 bytes=2666657` ...
  `17:33:57Z OK http=200 bytes=2670398`; scripts/sync-heartbeats.sh (fa82c1040) lines 90-99 is
  `curl -sS -X POST "${DASH_URL}/api/heartbeats" --data-binary @"$HB_FILE"` and logs `OK http=200 bytes=$PAYLOAD_BYTES`
  on success. The public dashboard accepted the Linux seat's heartbeat payload within a minute of each of its 672 and
  673. Nothing in the evidence shows they were not served. The claim occurs only here (not in the s917 records, not in
  COMMIT-MSG).
  FIX (replace the sentence "Mac's published feed at the merge held its own 672–679; the Linux seat's 672/673 were never public."):
  "Each of those is a POST of the heartbeats payload to `/api/heartbeats` that the dashboard accepted, within a minute
  of the Linux seat's 672 and 673, so the two were in all likelihood served under those numbers from 2026-09-29 until
  the Mac seat's next heartbeat sync (2026-10-03); no read-back was taken then and none is possible now. The Mac seat's
  published feed at the merge held its own 672–679."

D2 MAJOR — MERGE-RECORD.md:198-203 "Detectors regenerated on the merged tree, against both parents: conditional-form 24
  (24 / 24) ... " and COMMIT-MSG.txt:95-96 "conditional-form 24, axiom-discharge 65, exfalso 1, identical to both parents".
  MEASURED: `git diff --name-only 93871365e fa82c1040 --` over the nine report files prints nothing: main's committed
  reports at fa82c1040 ARE the fork point's (generated 2026-09-26T01:21-01:23Z, .audit-db 2026-09-25T18:30, before all 17
  of main's commits; e.g. its stratification still says total_axioms 149). The only regeneration-on-a-parent in the
  evidence is R2-verify/regen_control_run.out, on 39e63df19. So the main-side figure is the fork point's, not a
  measurement of main's tree. Merged-tree values themselves are correct (MEASURED from the staged files: 24 / undisclosed
  0; 65; 1 / high 0; high 9; 202; A 5, B 25, critical 0; audit 36; 449 modules, 1,078 edges).
  FIX record: replace "against both parents" by "against the report files each parent has committed (the Mac line's
  regenerate identically on its own tree, `resolve/R2-verify/regen_control_diff.out`; `main`'s are the fork point's,
  generated 2026-09-26Z before its 17 commits, and no detector was run on `main`'s tree)".
  FIX commit message: replace "identical to both parents" by "equal to the Mac line's and to the fork point's reports
  (main had not regenerated its own)".

D3 MAJOR — newly authored text uses the retired label as a session number.
  MEASURED: StonesTheorem.lean:181 (NARRATIVE block) "The full correspondence is pure kernel since session 913." and
  :4850 "pure kernel since session 913." are on no parent. In the merged numbering session 913 is the Mac seat's
  2026-10-03 session (uniqueness only; its bijection is session 914) and the Linux proof is session 917. Further
  merge-authored `s913`: StonesTheorem.lean +6 (lines 11, 54, 55, 62, 2859-area rewrap excluded), MathLibDebt.lean +2
  (284, 788), scripts/emit.sh +2 (60, 744). MERGE-RECORD item 4 says the mentions "were not rewritten" and counts only
  main's; it is silent on the ones this merge adds. The glossary and AXIOM-LEDGER rows written by the same merge do say
  "recorded as session 917".
  FIX A (needs a rebuild): line 181 -> "The full correspondence is pure kernel since 2026-09-29 (Linux seat, working
  label s913, recorded as session 917)."; line 4850 -> "(session 247); axiom-backed since session 250, pure kernel since
  2026-09-29 (working label s913, recorded as session 917). -/".
  FIX B (no rebuild; do this in any case): MERGE-RECORD item 4, see D10 for the full replacement text.

D4 MINOR — "independently" / "could not see".
  MEASURED: merge-base(fa82c1040, 39e63df19) = 93871365e; neither side contains the other's commits; main-checkout
  reflog of `sourcehut/main` has no fetch between the push of 93871365e (2026-09-25 19:35:27) and
  `fetch -q sourcehut: fast-forward` to b5dbc9c23 at 2026-09-29 11:34:20, 16 s after main's last commit (11:34:04);
  `sourcehut/main` never held a Linux commit after 93871365e. Both lines worked from META/s912-unbounded-scope/PLAN.md
  at the fork point, which names all three targets and sketches the Stone port (PLAN.md:139-142) and the elementary
  uniqueness argument (PLAN.md:126). So "independent" = separately executed from a shared plan.
  MERGE-RECORD.md:18 "Neither seat could see the other's work after it" is stronger than that.
  FIX record line 18-19: "Neither seat had the other's commits while it worked: the Mac seat pushes only to
  `sourcehut`, the Linux seat pushed nothing there after the fork point, and its first fetch of the Mac line
  (`sourcehut/main` reflog, 2026-09-29 11:34:20) came 16 seconds after its last commit;"
  FIX record line 14 and COMMIT-MSG:10-11: "the same three results proved separately from the shared s912 plan".
  Lean docstrings that say "independent(ly)" (StonesTheorem.lean:11, 70, 186, 2861, 3787, 4482; BorelSpectralSupport
  :19, :284; ItFromBitBridge:527; MathLibDebt:283-284, 784; PhysProof.lean:967; detect-allsets :262) are true in that
  sense; leave them, the record now defines the word.

D5 MINOR — "19 commits ... its sessions 913–916" (MERGE-RECORD.md:14; COMMIT-MSG.txt:1, 9-10).
  MEASURED: 7 of the 19 are 2026-09-27 (1f52934cd .. b5dbc9c23), made while the Mac's `.session-number` was 912 (its
  heartbeats 672, 673 carry "session 912"; R1-verify/provenance-evidence.txt). They include two of the "three results"
  (6f4e0e1d2 calculus, 32aa06acd support). Sessions 913–916 are the 12 commits of 2026-10-03/04.
  FIX record: "19 commits, 2026-09-27 .. 10-04: its 2026-09-27 continuation of session 912 (7 commits) and its sessions
  913–916 (12 commits)". FIX commit line 9-10 likewise; title may stay.

D6 MINOR — dashboard/src/html/glossary.js:1147 "The Mac seat (session 914, 2026-10-03/04)"; docs/AXIOM-LEDGER.md:103
  "proved independently in s914 (Mac seat, 2026-10-03/04, 3af4a3c40)".
  MEASURED: 2026-10-03 is the Mac's session 913 (68b72f3cb, uniqueness); 3af4a3c40 is 2026-10-04 only (session 914).
  FIX glossary: "The Mac seat (sessions 913–914, 2026-10-03/04)". FIX ledger: "proved independently in the Mac seat's
  sessions 913–914 (2026-10-03/04, 68b72f3cb and 3af4a3c40)". (glossary edit: re-run the bundle build + validator.)

D7 MINOR — MERGE-RECORD.md:40 and COMMIT-MSG.txt:55 "commits `000be0c94..fa82c1040`": as a git range that is 16
  commits and excludes 000be0c94 itself. FIX: "`93871365e..fa82c1040` (17 commits, 000be0c94 through fa82c1040)".

D8 MINOR — scripts/emit.sh:60 "eight test events went live that way" vs the record (8 flushed, 6 public; MEASURED
  resolve/R3/checks/incident-payload-copies.tsv: 6 True / 2 False). FIX: "eight test payloads were flushed to production
  that way, six of them public". emit.sh:748 "against 14 authored events": the source (understand2/X1a/REPORT.md:61)
  says "14 authored/lifecycle lines since its last session_start". FIX: "against 14 authored or lifecycle lines".

D9 MINOR — MERGE-RECORD.md:213-217. MEASURED: the ledger file has 1,666 rows; class `hand` has 835, not 58. The 889 /
  617 / 190 / 58 / 12 / 6 / 6 figures are right for the paths that differ on a line (recomputed: union of the three
  diffs = 889; every class agrees with the staged blob, 0 mismatches); the other 777 rows are files this merge adds
  (766 under META/s913-mac-merge/, 11 s917 records), also classed `hand`.
  FIX: append "The ledger has 1,666 rows: these 889 and the 777 files the merge itself adds (766 evidence files, 11
  continuity records), which it also classes `hand`."

D10 MINOR — MERGE-RECORD.md:246-249 "144 mentions in 31 files of `main` (Lean comments 92, paper sources 17, scripts
  12, docs 8) and seven in two paper assets". MEASURED (`git grep -o s913`, excluding META, JOURNAL, heartbeats.md):
  main 116 in 21 files (Lean 92, scripts 12, docs 8, Papers 1, .process-experiments.jsonl 3); with `[sS]913|session 913`
  155 in 32 files (Papers 18, dashboard 7). 92+17+12+8 = 129, not 144. Merged tree: 137 in 26 files (Lean 100, scripts
  16). FIX (replaces item 4 body, also closes D3-B):
  "`s913` (and, in four places of StonesTheorem.lean, 'session 913') in living text means the Linux seat's work that is
  session 917. `git grep -o s913` outside META/, JOURNAL/ and heartbeats.md finds 116 on `main` (Lean 92, scripts 12,
  docs 8, others 4) and 137 on the merged tree: the merge itself wrote ten more in the Stone header and docstrings, the
  debt ledger notes and `scripts/emit.sh`, and two spelled 'session 913' (StonesTheorem.lean:181, :4850). None was
  rewritten; a relabel pass is a separate, reviewable change."

D11 MINOR — MERGE-RECORD.md:163-165 list (32) reads as exhaustive. MEASURED: all 32 equal the Mac blob; three more
  root stores also carry the Mac value unchanged and are not regenerated here: `.emission-compliance.json`,
  `.journal-quality.json`, `.mathlib-contributions.json` (ledger class one-sided-mac). FIX: append "Also at the Mac
  line's value, as one-sided histories: `.emission-compliance.json`, `.journal-quality.json`, `.mathlib-contributions.json`."

D12 MINOR — MERGE-RECORD.md:173 "measured ... 2026-10-05" covers items measured 2026-10-04: headline_axioms.out
  (mtime 2026-10-04 18:49; its own header says 2026-10-04), dashboard-build.out / dashboard-validate.out (18:50), unit V
  (stated). BorelGradeUnbounded.lean and MathLibDebt.lean were last written 2026-10-05 08:20, after the headline check;
  build-3.log (08:24) rebuilt them and its root/in-file pins cover the 18 names. FIX heading: "## Verification
  (measured on the merged tree in the worktree, 2026-10-04 and 2026-10-05)"; FIX axiom-closure bullet: add "(run
  2026-10-04 18:49 against the second build; the same closures are pinned by `assert_pure_kernel` in the final build of
  2026-10-05)".

D13 MINOR — MERGE-RECORD.md:191-194 "Controls of the other seat, re-run here ... both report `passed: true`".
  MEASURED: no output of a merged-tree run is saved under resolve/; the staged
  META/session-912-continuation/proof-controls.json is byte-identical to d9a7e1e9b's own receipt, so the file cannot
  show a re-run. FIX: save the two runner outputs under resolve/orchestrator-checks/ and cite them, or reword to
  "re-run by the orchestrator on the merged tree (output not saved; the Codex receipt regenerated byte-identically)".

D14 MINOR — MERGE-RECORD.md:45-46 "`.session-number` is ... 917 in the Linux seat's working tree". MEASURED now: 913
  (/home/mischa/projects/PhysProof/.session-number); LAND.sh:95 writes 917 at landing. FIX: "and becomes 917 in the
  Linux seat's working tree when the merge lands there (LAND.sh)".

D15 MINOR — MERGE-RECORD.md:159-160 "three expirations of 2026-10-04": resolved_at 2026-10-04T00:32:05Z, i.e.
  2026-10-03 18:32 MDT (Mac session 913); the record is otherwise in MDT. FIX: "three expirations (resolved_at
  2026-10-04T00:32:05Z, 2026-10-03 local)".

D16 MINOR — MERGE-RECORD.md:265-267 "(named in the Mac line's journals ...)". MEASURED: `preserve-offdiag-299cd7a2`
  occurs only in META/stone-borel-2026-10-04/VALIDATION.md:108 and META/stone-uniqueness-2026-10-03/TODO.md:39; the
  journals (session-913.md:227, session-915.md:176) name the dirty PLAN.md and an unnamed "preservation branch".
  FIX: "(named in the Mac line's journals 913 and 915 and in `META/stone-borel-2026-10-04/VALIDATION.md`, ...)".

D17 MINOR (Lean comments; only if rebuilding for D3-A) — StonesTheorem.lean:3801 "Each identification is checked
  below": the six `expOp_*` / `stoneOpB_*` pairs have no example (they hold by `expOp_eq_stoneOpB`, statements
  identical by inspection). FIX: "Each identification other than the `expOp_*` lemmas (immediate from
  `expOp_eq_stoneOpB`) is checked below." :3818 "the one edit to the Mac text in this section": two Mac theorems were
  also turned into `example`s (disclosed two sentences later). FIX: "the one edit to a Mac proof in this section".
  BorelSpectralSupport.lean:26-27 "same statement": `local_band_shift_bound` states it with `let` binders. FIX: "(same
  statement up to its `let` binders; ...". BorelGradeUnbounded.lean:1373-1374 "public under this name until the two
  lines were merged": it still is. FIX: "public under this name on the Mac line since then".

D18 MINOR — docs/DISASTER-RECOVERY.md:24 "a fetch from it succeeded on 2026-10-04": not verifiable (origin/main reflog
  ends at the push of fa82c1040, 2026-09-29 11:34:09; FETCH_HEAD was last written by the sourcehut fetch). FIX: "and
  its last recorded update there is the push of fa82c1040 on 2026-09-29" unless the fetch output was saved.

## Checked and sound (MEASURED unless marked)
- Fork point, 17 / 19 / 6 commits, date ranges, all cited commit hashes, dates and what each introduced (heartbeats
  672/673/674-677, 6f4e0e1d2, 32aa06acd, 460a785f1 adds BGU §10, 68b72f3cb, 3af4a3c40, b17079352).
- StonesTheorem.lean: 0 sorry tokens and 0 axiom declarations after comment stripping; every declaration and section
  named in merge-authored prose exists; 27 Mac declarations in section StoneNativeBorelMac; each "is / has the
  statement of" claim is the statement of an example or theorem in the file (except D17); the retired name's statement
  is StonesBijectionNontrivialProperty and the Mac proof is an example of exactly that type.
- BorelGradeUnbounded: 54 shared names, identical statements, 52 identical proofs (recomputed); alias same statement
  and same proof term as the Mac's; control example is the Mac's closing example of DiagonalRepresents.lean.
- DiagonalRepresents import cycle claim; BorelSpectralSupport pairings (except the `let` nit); ItFromBitBridge scope and
  second-proof paragraphs; MathLibDebt 54 entries (main 54, Mac 55, Codex 56) and the three notes; PhysProof.lean "20
  exact duplicates, including both assert_axiom_retired lines", every pin named; assert_not_axiom semantics.
- Axioms: by_level 55/22/69/1 = 147; axiom declaration set equals main's; exactly the two named retired since the
  fork; 450 Lean files; 18 headline closures in the saved output.
- activity.log 7,937 = 3,221 + 64 + 416 (byte-identical) + 4,236; 40 re-keyed lines; leak lines 7547-7566 and 7568.
- Stores: 337 / 105 / 107 / 97 / 864; heartbeats.md = Mac file + six entries above 679 (prefix and suffix equal);
  Mac journals, art, 12 records, 12 event files, TEMPLATE identical; session-912.md Codex 30 lines.
- Eleven s917 records: every input key equal to continuity-inputs/, only `recorded_at` added; every evidence path in
  the index.
- DISASTER-RECOVERY Linux note (remotes, active timer, script exits before copying, manifest absent) except D18;
  detect-allsets notes; BorelGradeCalculus rewording; emit.sh routing quote; open items 1, 2, 3, 5, 6, 9, 10.
- COMMIT-MSG agrees with MERGE-RECORD wherever both state a figure.

## Not checked
- Owner's words and decisions (no transcript read); unit V's live-site comparison; `make test`, build and lint beyond
  reading the saved logs; "nine header and docstring corrections" count; the gate behaviour in open item 7; the strict
  heartbeat-lint claim (R1-verify parser outputs are untracked); physics content of the corrected e^{-Δ|t|} sentence;
  the six provenance lines, the session-912 note and the Codex journal banner (out of scope).
