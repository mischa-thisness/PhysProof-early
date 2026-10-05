# X2n content-truth table (merged tree at THEIRS2 = 39e63df19). OLD = text in the merge worktree now. A = policy (A) m-suffix; B = policy (B) Mac numbers stand, Linux s913 work closes as 917.
Merged-tree facts used (MEASURED, staged worktree PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean, 4936 lines; conditional on the running lake build going green):
  section StonePortB L2949-3708: BorelPVM.stoneGroupB L3158, generator_stoneGroupB L3424, generator_stoneGroupB_domain L3442, stonesEquivB L3677
  stones_theorem_bijection_nontrivial_axiom L3750 (body: `exact ⟨stonesEquivB, fun G => (stonesEquivB.symm G).property, fun A => stonesEquivB_generator A⟩` = main's route)
  section StoneNativeBorelMac L3827-4448: BorelPVM.unitaryGroup L4127, UnboundedOperator.IsSelfAdjoint.eq_of_symmetric_extension L4196, BorelPVM.unitaryGroup_generator L4232, BorelPVM.mem_unitaryGroup_generator_domain L4243, stones_theorem_forward_nativeBorel L4270, assert_pure_kernel ...unitaryGroup_eq_stoneGroupB L4446
  stones_theorem_unconditional L4851; BorelGradeUnbounded.lean spectral_theoremB_operator L656; BorelSpectralSupport.lean present (staged A).

## T1 dashboard/src/html/glossary.js line 1147 (1 occurrence)  — presents the Mac route as THE retirement, "session 914"
OLD: content-truth/glossary-stone.old.txt
A:   content-truth/glossary-stone.new.A.txt   ("The Linux seat (session 913, 2026-09-29)" ... "The Mac seat (session 914m, 2026-10-03/04)")
B:   content-truth/glossary-stone.new.B.txt   ("The Linux seat (2026-09-29, commit b17079352, closed out as session 917)" ... "The Mac seat (session 914, 2026-10-03/04)")
Both variants: esbuild exit 0 + validate-dashboard-js.js pass (build-with-glossary-patch-{A,B}.out). Supersedes fleet-1 X2-A2 (which replaced the Mac names; they now exist in the merged tree).

## T2 docs/AXIOM-LEDGER.md line 103
OLD: | `stones_theorem_bijection_nontrivial_axiom` — **retired s914 by a pure-kernel theorem at the same type; native Borel spectral evolution and full generator-domain equality complete the correspondence** | 43 (at s887; historical) | Layer 1 |
A:   | `stones_theorem_bijection_nontrivial_axiom` — **retired s913 (Linux seat, 2026-09-29, b17079352) by a pure-kernel theorem at the same type (`stonesEquivB`); proved independently in s914m (Mac seat, 2026-10-03/04, 3af4a3c40) by native Borel spectral evolution and full generator-domain equality** | 43 (at s887; historical) | Layer 1 |
B:   | `stones_theorem_bijection_nontrivial_axiom` — **retired 2026-09-29 by the Linux seat (b17079352, closed out as s917) with a pure-kernel theorem at the same type (`stonesEquivB`); proved independently in s914 (Mac seat, 2026-10-03/04, 3af4a3c40) by native Borel spectral evolution and full generator-domain equality** | 43 (at s887; historical) | Layer 1 |

## T3 dashboard/src/html/spectral-gap.html line 112
OLD: Heartbeats 672–673 follow the mathematical surprise
A:   Heartbeats <N672>–<N673> follow the mathematical surprise     where N672/N673 = the numbers the heartbeats.md resolution gives the Mac heartbeats dated 2026-09-27 19:49 ("the world outside the window") and 2026-09-27 20:45 ("a control changed; the lesson did not arrive"). If the Mac block 672..679 is shifted by +2: "Heartbeats 674–675".
B:   no change (Mac 672–673 stand; main's 672/673 of 2026-09-29 move above 679).
Unchanged under both: line 108 "foundation revision 32aa06acd" + BorelSpectralSupport.lean links (file is in the merged tree at that path; true as the Mac seat's 2026-09-27 revision); line 111 "Session 912 records ..." (the Mac seat appended 271 lines to JOURNAL/session-912.md, staged M in the worktree; main did not touch that journal); line 117 date.

## T4 data/progress-evidence.json (hand-reviewed; the generator shows every annotation panel "stale" until reviewed_revision's Lean fingerprint equals the tree's — do not bump reviewed_revision mechanically)
T4a line 8   OLD: "label": "Session 914 · Stone correspondence",
             A:   "label": "Session 914m · Stone correspondence (Mac-seat route)",
             B:   "label": "Session 914 · Stone correspondence (Mac-seat route)",
    "session": 914 (lines 9, 61, 171, 200): keep the integer under both policies (progress.js:262 compares it numerically via poCount; "914m" is not a number).
T4b line 54 "limits" of comparison stone-914 — append one sentence (both policies, only the session token differs):
             A: " In the merged tree the canonical retirement of this axiom is the Linux seat's (session 913, 2026-09-29, b17079352, section StonePortB); this comparison measures the Mac seat's independent line 261de203b → 3af4a3c40, kept in section StoneNativeBorelMac."
             B: same with "(2026-09-29, b17079352, closed out as session 917, section StonePortB)".
T4c landmarks[0] "stone": "session": 914 presents the landmark as reached in 914. A/B: add to its "limits": " First proved pure-kernel on 2026-09-29 (Linux seat, b17079352); proved independently on 2026-10-03/04 (Mac seat, 3af4a3c40)." Unpinned line: "line": 3639 -> 4851 (stones_theorem_unconditional).
T4d landmarks[2] "borel-spectral" and reuse_candidates[2], unpinned: "line": 401 -> 656 (BorelPVM.spectral_theoremB_operator in BorelGradeUnbounded.lean; main's file is canonical; main proved it 2026-09-25, 000be0c94; the Mac seat 2026-09-27, 6f4e0e1d2).
T4e revision-pinned refs (retirement 3271, retirement_before 3079, promoted 3271/3639, scope_gains 3199/2418/401/3172/3161/3125, all carrying "revision": 3af4a3c40… or 261de203b…): correct AT their pinned revision; leave. Merged-tree lines for the same names, for reference: 3750 / — / 3750, 4851 / 4270 / 2317 / 656 / 4243 / 4232 / 4196.
T4f line 371 "Movement is compared from before session 914" -> A: "before session 914m"; B: no change.
T4g line 26 "the session 913 and 914 full-build records" -> A: "the session 913m and 914m full-build records"; B: no change.

## T5 dashboard/src/assets/bootstrap-paper.js (OURS; 6 x "session 913") and objectivity-geometry-paper.js (1 x "text: session 913") — generated from Papers/ (papers export)
A: no change (main's session 913 keeps its number).
B: every "session 913" there denotes the Linux seat's work that would close as 917, while "913" would then mean a Mac session (2026-10-03, generator uniqueness). Each must be re-worded in the Papers/ source and re-exported, e.g. "Version 0.2 — 2026-09-29 (session 913)" -> "Version 0.2 — 2026-09-29 (session 917)". Belongs to the papers unit; listed here because the bundle ships these assets.

## T6 generated state shipped to the dashboard (regenerate, never hand-edit)
.progress-observatory.json: source_revision 89dc79c94 (Mac tree), contains "Session 914", 49 Mac-line "line": 3xxx values -> regenerate after the merge commit + build with `python3 scripts/build-progress-observatory.py --output .progress-observatory.json`.
.session-continuity.json: source_revision 89dc79c94 -> regenerate with `python3 scripts/build-session-continuity.py --output .session-continuity.json` (MEASURED in scratch: rebuilt report equals the committed one except generated_at and source_revision, 0 warnings).

## T7 connected session records (JOURNAL/continuity/*.json, JOURNAL/events/916/*.json) — keyed by session_id "913".."916", heartbeat ids "678"/"679"; doc rule: "Never edit or delete stored records."
B: nothing to change. The Linux closeout as 917 needs its own capsule (scripts/_session_continuity.py:336 `legacy=session_id.isdigit() and int(session_id)<916`; client session-continuity.js:264 `parseInt(sid,10)>=916 ? 'Required reader capsule missing ...'`).
A: three MEASURED/READ breakages unless the records are re-keyed (which the contract forbids) or superseded by follow-up records:
  (1) capsule map is keyed by bare session id: the reader would show the Mac capsule "One complete generator determines one motion" (key "913") on the LINUX journal #913, and none on #913m (scCapsuleFor(scSid(session))).
  (2) renaming JOURNAL/session-913..916.md to *m.md: rebuild gives 7 `missing_evidence` warnings and evidence_valid=false on all four capsules (policyA-sim, session-continuity.policyA-rename-only.json); once the Linux seat writes its own JOURNAL/session-913.md the 913 capsule's evidence path would resolve to the wrong journal instead.
  (3) heartbeat follow-ups match by number (subject {kind:'heartbeat', id:'678'} / '679'; scHeartbeatFollowups compares e.label||e.n): after renumbering the Mac block they attach to different heartbeats (with a +2 shift: to Mac 676 and 677).
  Also the events already in the live KV ring carry session_id "916"; an archive copy re-keyed to "916m" with the same event_id is flagged "Conflicting event identity" by scMergeEvents.
