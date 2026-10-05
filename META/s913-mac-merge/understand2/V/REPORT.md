# UNIT V — Mac seat deployment vs. pushed tree (fleet 2)

All HTTP is GET-only against https://physproof.thisness.us; request log: live/requests.log. Scratch exports: tree-39e63df19, tree-89dc79c94, tree-631aefbb9 (git archive of scripts tests docs Makefile META/{session-continuity,dashboard-progress}-2026-10-04 dashboard/src JOURNAL heartbeats.md .session-continuity.json).

## F1 (MEASURED 23:47-23:48Z) session-continuity report
- live /api/session-continuity: sha256 f62ac7695dc06a7c307b003e97bc8d96de6f3873f39f678e49687d701ec27fa3, source_revision 89dc79c94a27d80edaf2bf729399596d19abba31, generated_at 2026-10-04T23:29:56Z, sessions 913..916, 4 followups (1 resolved, 3 verified, all evidence_valid, none conflict), warnings [].
- JSON-equal to .session-continuity.json at 39e63df19 (tip). NOT equal to the file at 89dc79c94 (that file says source_revision 631aefbb9) or at 631aefbb9 (says 3a630b6bc): each commit carries the report generated at its parent, so the tip file is the one generated at 89dc79c94. sha matches state-sync-receipt.json continuity_report_sha256 exactly.
## F2 (MEASURED) /api/state
- state.git_hash = 89dc79c94, lastSync = synced_at = 2026-10-04T23:30:06.904Z, build_status clean. Tip is 39e63df19, one commit later (receipt-archive commit only). State sync therefore reflects 89dc79c94, not the tip.
## F3 (MEASURED) application shell
- live /live?session=916 minus Cloudflare bootstrap: sha256 06c9065acafb63a1806855dabbfe2cd5df2499ccf8b918828fde29f8a04ea63f; byte-identical to buildSpaHtml() run from dashboard/src at 631aefbb9, 89dc79c94 and 39e63df19 (dashboard/ and scripts/ are unchanged across 631aefbb9..39e63df19). Matches both receipts' application_shell_sha256.
- Negative control (MEASURED): the same build from bcf4c0c76 (THEIRS1) gives 2b015313..., from local main fa82c1040 gives beca84de... — so the comparison discriminates. But the build from 3a630b6bc ALSO gives 06c9065a...: `git diff 3a630b6bc 39e63df19 -- dashboard` is empty. The shell proves "dashboard source of 3a630b6bc..39e63df19", not specifically 631aefbb9.
- The worker exposes NO revision of its own code (grep of dashboard/src/index.js, api/*.js for gitHead/git_hash/BUILD/revision: only `body.git_hash` stored from the state-sync POST, routes.js:671,724). Server-side route code is therefore not byte-verifiable from outside; only the inlined SPA shell (2.17 MB) and route behaviour are.
- Route table (static extraction, routes-tip.txt vs routes-ours.txt): tip has 4 routes local main lacks: /api/progress, /api/session-continuity, /explain/spectral-gap(/). None ours-only. Live answers 200 on /api/progress and /api/session-continuity -> live worker is from the Mac line (>= session 915/916 code), INFERRED consistent with 3a630b6bc..tip.
## F4 (MEASURED) heartbeats
- live /api/heartbeats: count 678, latest_label 679, generated 2026-10-04T23:29:56Z. `entries` list is EXACTLY equal to extract-heartbeats.py output on heartbeats.md at 39e63df19 and at 631aefbb9 (heartbeats.md unchanged between them).
- vs local main fa82c1040 (672 entries, latest 673): every label <= 671 identical; live has 674..679 that main lacks; labels 672 and 673 DIFFER:
  - 672 live = Mac "the world outside the window" (2026-09-27 19:49, session 912); main = "the other ledger" (2026-09-29, session 913)
  - 673 live = Mac "a control changed; the lesson did not arrive" (2026-09-27 20:45, session 912); main = "the disguise was a derivative" (2026-09-29, session 913)
  So the Mac seat's 672/673 are live; this machine's 672/673 have never been public (or were overwritten).
## F5 (MEASURED) session 916 journal
- /api/session/916 markdown, svg, svg_mobile each byte-equal to JOURNAL/session-916.{md,svg,mobile.svg} at 39e63df19 (and 631aefbb9).
## F6 (MEASURED) journals / session ids
- /api/sessions: 915 ids, all numeric, 001..916 with only 908 missing (no JOURNAL/session-908.md on either side; /api/session/908 -> 404). Suffixed ids are not served: /api/session/902m and /911m -> 404.
- Every fetched session has pushed_at 2026-10-04T23:26:44-45Z (one bulk journal push in the 631aefbb9 release).
- Served text vs files (markdown, svg, mobile svg all three agree in each row):
  | id | live equals | note |
  | 902,903,904,905 | JOURNAL/session-NNNm.* (identical at OURS and tip) | Mac-seat journal with the s905 provenance banner; this machine's session-NNN.md is NOT served |
  | 911 | JOURNAL/session-911m.* | same shadowing |
  | 906, 910 | session-NNN.* (same both sides) | control: unsuffixed sessions serve normally |
  | 912 | tip's session-912.md only (svgs equal both sides) | Mac line appended +271/-9 lines to session-912.md after BASE (6 commits, 1f52934cd..b5dbc9c23); main's 912.md is the BASE text |
  | 913,914,915,916 | tip's session-NNN.* | Mac-line sessions; main has no committed session-913.md |
- ROOT CAUSE of the shadowing (MEASURED by reading): scripts/push-dashboard.sh, 39e63df19 line 1371 and fa82c1040 line 1328, identical on both seats: `m = re.search(r'session-(\d+)', path)` / `sid = m.group(1)` over `sorted(glob.glob('JOURNAL/session-*.md'))`. `session-902m.md` yields sid 902 and sorts AFTER `session-902.md` ('.' < 'm'), so within the bulk push the m-file overwrites the unsuffixed one. Any deploy from EITHER seat (or the merged tree) reproduces this. Consequence for policy (A): renaming the Mac journals to session-913m..916m while a Linux session-913.md exists would publish the Mac text under id 913 and hide the Linux 913 journal, exactly as now for 902-905/911 — unless the regex is fixed.
## F7 (MEASURED) Lean file store / decl-index
- /api/decl-index: generated 2026-10-04T23:21:20Z; 450 files. Rebuilt with scripts/build-decl-index.py on an export of 631aefbb9 (Lean identical at 39e63df19): fields f, ns, o, marks, axioms, imports, importedBy EXACTLY equal to live. (`prov` not comparable: it needs the Mac checkout's git log; my export has none. `generated` is a timestamp.)
- File sets (lean-compare.out): live == tip (450) == merged worktree/index (450) == union(tip, main). main fa82c1040 has 449: lacks only PhysProof/Analysis/UnboundedOperator/BorelSpectralSupport.lean. main has no file that live lacks. Neither side deleted a BASE file.
- /api/state leanFileIndex has 446 entries because it is keyed by BASENAME (push-dashboard.sh:1096-1099): PhysProof.lean (not globbed), and one of each duplicate-basename pair (Basic.lean, Spectrum.lean, QuantumInfoBridge.lean) are missing. Pre-existing, not a deploy defect.
- lean-file:* KV is put-only (deploy-dashboard.sh:596 `[ -f "$f" ] || continue   # skip deletions (stale KV key is harmless)`): no deploy deletes a file body; what a deploy from a narrower tree removes is the file's entry in decl-index / leanFileIndex, and it overwrites bodies of files it has.
- Declarations (regex-level, build-decl-index on exports; examples excluded): live 11315 named; main 11448; merged worktree (as staged at the time of my copy) 11485.
  - main not in merged: 0. live not in main: 38 (26 StonesTheorem, 7 BorelSpectralSupport, 3 BorelGradeUnbounded, 2 DiagonalRepresents) -> decl-live-not-ours.tsv.
  - live not in merged by (file,name): 5 -> decl-live-not-merged.tsv; 4 of them exist in the merged tree in another file (moved: 3 to StonesTheorem.lean, diagOpMax_eq_unbOperatorB to BorelGradeUnbounded.lean). ONE name disappears entirely: `PhysProof.diag_representsBW` (tip DiagonalRepresents.lean:540, with assert_pure_kernel at :556). Fleet-1 L3a/H record this as deliberate (identical statement to main's `diagOpMax_representsBW`). Effect of a merged-tree deploy: that one public name stops resolving.
  - merged not in live: 175 (new on deploy) -> decl-merged-not-live.tsv.
## F8 (MEASURED) Mac verifiers re-run on Linux
Both scripts were READ first: they issue only `curl ... --max-redirs 0` GETs to 5 routes, call `git rev-parse HEAD` and `git ls-remote origin refs/heads/main`, and write one receipt beside themselves. I ran the UNMODIFIED scripts inside tree-39e63df19 with a PATH shim (shim/git) answering those two git questions from fixed values (no repo, no network to sourcehut); heartbeats.json regenerated in the scratch tree by scripts/extract-heartbeats.py. Outputs: verifier-runs/.
| run | HEAD given | remote given | result |
| statesync-A | 89dc79c94 | 39e63df19 (real sourcehut/main now) | every assertion through line 55 passes; fails only at line 57 `ls-remote ... == head` (tip moved one commit after the Mac check: a later state change, not a falsehood) |
| statesync-B | 39e63df19 | 39e63df19 | fails line 36 `report['source_revision'] == head` (live report binds 89dc79c94; the tip commit was never state-synced) |
| statesync-D (counterfactual remote = 89dc79c94, the value at the Mac's check) | 89dc79c94 | 89dc79c94 | `PASS state sync ...`, exit 0. Regenerated receipt differs from the committed state-sync-receipt.json ONLY in verified_at and cloudflare_bootstrap_sha256 (per-request Cloudflare ray/timestamp script). continuity_report_sha256 f62ac769..., application_shell_sha256 06c9065a... identical. Committed receipt restored in scratch afterwards. |
| publication-C | 631aefbb9 | - | fails line 38 `Report does not bind this release revision`: the live report was replaced by the 23:30 state sync. Not reproducible now by construction. |
- publication-receipt.json piecewise: application_shell_sha256 06c9065a... REPRODUCED; journal 916 x3 and heartbeat 679 exact REPRODUCED (unchanged since); continuity_report_sha256 1d1b0053... NOT REPRODUCIBLE: no committed file serialises to it. The only committed report with source_revision 631aefbb9 (the blob at 89dc79c94) compact-serialises (the worker's serialisation, proven on the current report) to b54c5d14... and holds 12 session-916 events and all 4 followups, whereas the receipt says archived_session_events 11 and the two publication followups were recorded at 23:27:06Z, after the 23:26:12Z receipt. So the report that was live at 23:26 was regenerated before being committed and is not preserved anywhere in git. Side observation: `source_revision` is HEAD at generation time, not a digest of the inputs — the 89dc79c94 blob says source_revision 631aefbb9 while containing records that first exist in commit 89dc79c94.
- Portability note: on this machine `origin` is NOT sourcehut (remotes: origin, sourcehut); `git ls-remote origin` in these verifiers would test the wrong remote here, and both hard-code session 916 / heartbeat 679.
## F9 (MEASURED) atlas, progress
- /api/atlas/manifest: generated 2026-10-04T23:20:43Z, hash ec6b2db5bbda, sources.gitHead 631aefbb9..., sessionNumber 916, declIndexGenerated 23:20:25Z. .proof-atlas/ is untracked on the Mac: content UNCHECKABLE from here beyond this self-description.
- /api/progress: JSON-equal to .progress-observatory.json at 39e63df19 (source_revision 89dc79c94).

## SURFACE TABLE (live at 2026-10-04 23:47-23:53Z vs pushed tip 39e63df19)
| surface | live value | expected at tip | verdict |
|---|---|---|---|
| Worker/app code | no self-reported revision exists; SPA shell sha 06c9065a...; routes /api/progress, /api/session-continuity present | buildSpaHtml at tip = 06c9065a... | EXACT for the shell; equals dashboard source of 3a630b6bc..39e63df19 (identical across those 4 commits). Server routes: behaviour-consistent, bytes UNCHECKABLE |
| /api/state | git_hash 89dc79c94, lastSync 23:30:06.904Z, build clean, done 649 / open 7 (+1 orphan) / permanent 32 | 39e63df19 | ONE COMMIT BEHIND tip (tip = receipt-archive commit, never synced). Matches state-sync receipt |
| /api/session-continuity | sha f62ac769..., source_revision 89dc79c94, sessions 913-916, 4 followups, 0 warnings | .session-continuity.json at tip | EXACT (JSON-equal; compact bytes) |
| /api/progress | source_revision 89dc79c94 | .progress-observatory.json at tip | EXACT |
| /api/heartbeats | 678 entries, latest 679, generated 23:29:56Z | extract of heartbeats.md at tip | EXACT (entries list equal) |
| /api/sessions | 915 ids, 001-916 minus 908 | 847 journal files at tip -> 841 numeric ids (+74 older ids 499-572 live in KV only) | consistent; ids 499-572 exist live but in NEITHER tree's JOURNAL (KV-only history; a put-only store keeps them) |
| /api/session/913..916 | Mac journals | JOURNAL/session-913..916 at tip | EXACT (md + both svgs) |
| /api/session/902-905, 911 | the session-NNNm.* (Mac-seat) text | tip has both NNN and NNNm | Mac text shadows this machine's NNN journal (push regex, F6) |
| /api/session/912 | Mac-extended 912 | tip session-912.md | EXACT at tip; differs from main's 912.md |
| /api/decl-index | generated 23:21:20Z, 450 files, 11315 named decls | build-decl-index at 631aefbb9 (= tip Lean) | EXACT on f/ns/o/marks/axioms/imports/importedBy; prov unchecked |
| /api/atlas/manifest | gitHead 631aefbb9, session 916, hash ec6b2db5bbda | untracked on Mac | self-described only; UNCHECKABLE |

## ITEM 3 LISTS
(a) Lean files live but absent from local main fa82c1040: PhysProof/Analysis/UnboundedOperator/BorelSpectralSupport.lean (1). Local-main files absent live: none. Union(tip, main) = merged worktree = live (450): the merged tree IS a superset of what is live at file level. Declaration level: 1 live name absent from the merged tree (`PhysProof.diag_representsBW`, deliberate per fleet-1 L3a/H); 38 live names absent from main (decl-live-not-ours.tsv); 171 main names not live (decl-ours-not-live.tsv); 175 merged names not live (decl-merged-not-live.tsv).
(b) Heartbeats 672, 673 live = the Mac seat's (titles in F4). Main's 672 "the other ledger" and 673 "the disguise was a derivative" are not public.
(c) Session ids: 902, 903, 904, 905, 911 -> Mac seat's journal (file session-NNNm.md) is served; 913 -> Mac seat's journal (main has no committed session-913.md); 912 -> Mac-extended text.

## ITEM 4 — honesty of the Mac seat's publication claims
REPRODUCED now:
- VALIDATION.md "At 23:30 UTC, verify-state-sync.py passed for source snapshot 89dc79c94..., retaining application revision 631aefbb9... It compared the complete report, both new followups, unchanged application HTML, journal, artworks, heartbeat" — all reproduced (run D; run A shows only the remote tip has since moved).
- session-continuity-publication-followup-s916 "the complete public continuity report matched its generated snapshot" — true now for the 89dc79c94 snapshot.
- heartbeat-679-publication-followup-s916: application HTML, journal 916 + both artworks, heartbeat 679 match — reproduced. "SourceHut main matched that revision [631aefbb9]" — true only at 23:26; 631aefbb9 is an ancestor of the present tip (later state change).
- "later metadata commits do not constitute another application deployment" — consistent: shell unchanged, state hash 89dc79c94, atlas gitHead still 631aefbb9.
- "It does not relabel either verified revision as the archival commit" — true: nothing live claims 39e63df19.
NOT CHECKABLE: the 23:26 full-report equality (sha 1d1b0053..., overwritten and never committed); `make deploy` exit 0 / 16 browser checks / logs under /tmp on the Mac; live-browser inspections; heartbeat-678 followup's b40deb8b3 release (superseded; its receipt's shell sha 2b015313... does equal my rebuild of the shell at bcf4c0c76's dashboard source, which supports it); server-side Worker code identity.
IMPRECISE, not false: "application revision 631aefbb9" — no check distinguishes it from 3a630b6bc (dashboard/ byte-identical; the shell sha is the same), and no check covers Worker route code at all. The receipt proves "HEAD was 631aefbb9 and the served shell equals that tree's shell".
FALSE: none found.

## SIDE FINDING (MEASURED, this machine)
The local PostToolUse hook is currently prompting this seat to "write Heartbeat 674 (the next global monotonic number)". 674 is already public (Mac, 2026-10-03 "The domain is only half the rule"). Until the merge lands, any heartbeat written here collides.
Scratch exports (tree-*, declx-*) deleted after use to keep this directory small; all are reproducible with git archive as described at the top. Kept: live/ (raw GET bodies), verifier-runs/, shim/, receipts-committed/, decl-index.rebuilt-*.json, heartbeats.rebuilt-*.json, lean-*.txt, decl-*.tsv, routes-*.txt.
