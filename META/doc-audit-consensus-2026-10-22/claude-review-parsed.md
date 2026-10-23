```json
{
  "reviewer": "Claude",
  "verified_commit": "be2d9cfa2",
  "overall_verdict": "agree_with_revisions",
  "item_verdicts": {
    "F1": {
      "verdict": "revise",
      "evidence_checked": "python3 -I scripts/update-doc-state.py --dry-run → 'Would update 16 marker(s)' (README 12, ROADMAP 1, PITCHES 2, STRATEGY 1), exit 0. scripts/check-doc-freshness.py has zero AUTO-STATE references; check-doc-staleness.py:197-224 strip_auto_state blanks markers. README.md:189-195 renders 872 / 524957 / '124 axioms'; live renderers give 888 / 530568 / '109 axioms' (ROADMAP.md:17-21 already carries the live values, so the two always-loaded docs currently disagree with each other and neither checker flags it). Makefile:885 doc-freshness keeps rc=1 advisory by design. end-session.sh:930, start-session.sh:294, superend-session.sh:657 already run update-doc-state.py.",
      "note": "Diagnosis confirmed. Three corrections to the fix: (1) the lifecycle already self-heals markers at every start/end, so the stale state is a symptom of state files regenerated after the last main-checkout close-out, and the one-shot refresh is an integrator write on main, not worker work; (2) wiring --check into check-doc-freshness.py makes it advisory (Makefile:880-885 deliberately only fails on rc=2), so if a blocking gate is wanted it must be its own INTEGRITY_CHECKS target; (3) run F2 before the refresh, otherwise the proof-kinds marker re-renders 6. Have --check print key/old/new per marker so the refresh is reviewable."
    },
    "F2": {
      "verdict": "revise",
      "evidence_checked": "scripts/update-doc-state.py:428-431 _PROOF_KIND_KEYS has 6 keys; render_counts_headline() (lines 198-214) reads sorry_transitive; .proof-kind-summary.json counts has 7 kind keys incl. sorry_transitive=7. PROTOCOLS.md:13 'six', :208 'all five detectors', :210 'five bucket cards (genuine / specified / axiom-discharged / vacuous / stuck)'; docs/PROJECT-CONTEXT.md:69 'six buckets'; docs/QUICKSTART.md:94-105 seven rows; docs/AUDIT-PROTOCOL.md:94 seven slashes; COWORK:25 'six'; PITCHES.md:27-29 five; SVG-PROTOCOL.md:308 'five-bucket'; WITNESS-DEPTH.md:136 'four-way (session 247)'. dashboard/src/html/client-app.js proof-kind cards: 7 keys (genuine, specified, axiom_discharged, vacuous, warrant_empty, inhabitation_only, sorry_transitive); no 'stuck' card.",
      "note": "Add sorry_transitive to _PROOF_KIND_KEYS (safe: the renderer verifies keys against the live summary) and fix the comment above it. PROTOCOLS.md:210 needs the card NAMES corrected, not just 5→7 ('stuck' is not a card; sorry-transitive/warrant-empty/inhabitation-only are). PROTOCOLS.md:208 'five detectors' counts detectors, not kinds; verify against `make honesty` before touching. WITNESS-DEPTH.md:136 is a dated s247 statement that was true then (AUDIT-PROTOCOL.md:94 records the s247 four-way split); keep it and append 'now seven kinds' rather than rewriting 4→7. COWORK line 44 ('The six kinds of done') is a fourth site."
    },
    "F3": {
      "verdict": "agree",
      "evidence_checked": "docs/PITCHES.md:127 and docs/STRATEGY.md:36 both pair <!-- AUTO-STATE:counts:stuck -->0 with 'permanent-by-design admissions'. .proof-kind-summary.json counts.stuck=0; .sorry-db stats.permanent=32. render_sorrys_permanent exists (update-doc-state.py:352, registered :470). README.md:193 already uses the correct phrasing ('permanent-by-design admissions are listed separately').",
      "note": "Mirror README.md:193's wording. In STRATEGY.md:36 keep the stuck figure (it is the attackable-stuck count) and add the sorrys:permanent marker for the parenthetical."
    },
    "F4": {
      "verdict": "revise",
      "evidence_checked": "scripts/sync-briefing-doc.py:152-160 refresh_doc_count uses re.sub count=1; --check (lines 185-200) also matches only the first 'renders N' occurrence. .briefing-section-manifest.json count=64; `sync-briefing-doc.py --check` → '✓ in sync (64 sections)' exit 0. docs/BRIEFING-SYSTEM.md:222 '64', :316 '62', :515 '**58**' (a v1/v2/v3/v4 changelog table: 23/44/45/58); :328-330 positions 15/16/20 vs table :257-265 where Confidence frontier=19, Δ=20, histogram=24. README: the '58 `##` sections' claim is at README.md:451, not line 42.",
      "note": "Claim holds; README line number is 451. An AUTO-STATE:briefing-sections renderer reading the manifest count is the right fix for :222, :316 and README:451. Row :515 is a versioned history table (v4 column) and should get a dated note or freshness-ok, not be overwritten."
    },
    "F5": {
      "verdict": "agree",
      "evidence_checked": "docs/AXIOM-DISCHARGE-PROTOCOL.md:114-119, docs/YANG-MILLS-CONSTRUCTION.md:354-356 and :700-702, docs/UPSTREAM-STRATEGY.md:57-61, docs/STRATEGY.md:102-104 all list the four names as live targets. DIRECTIVES.md:162-165 records the s840 deletion. Declaration-level grep over PhysProof/: none of horizontalLift_ode_existence / horizontalLift_ode_uniqueness / cauchySeq_stepApprox_measurable_inner / stepApprox_convergence exists as axiom/theorem/def; pathVelocity_const_coords is a theorem (Geometry/FiberBundle/Connection.lean:818). .sorry-db marks stepApprox_convergence and cauchySeq_stepApprox_* status=done proof_kind=stale (deleted).",
      "note": "AXIOM-DISCHARGE-PROTOCOL.md:110-112 already carries a 're-confirm each is still an open axiom before dispatch' caveat, so the edit there is a dated status note under the existing list, keeping the list as history. Use the v1.0.x revision-log convention for YANG-MILLS-CONSTRUCTION.md."
    },
    "F6": {
      "verdict": "agree",
      "evidence_checked": "docs/YANG-MILLS-CONSTRUCTION.md:396-408 says FockSpace.lean declares no axiom (s919); :412-414 'The two boundedness axioms above as in-house theorems' and build queue #4 (:699-700) still queue them. :550-552 'transferMatrix_eigenvalue_* (4 sorrys)' and queue #6 (:703-704) vs docs/STRATEGY.md:92-94 'all closed'; .sorry-db: operatorLogTransferMatrix def genuine, transferMatrix_eigenvalue_gap theorem genuine (Targets/MassGapFromLattice.lean:842, :1374). grep '^axiom' in Physics/QFT/FreeField/FockSpace.lean: none. Revision log v1.0.1-v1.0.4 at :834-870 confirmed; v1.0.5 is the next slot.",
      "note": "Agree with a dated v1.0.5 entry; keep the original sentences quoted as history as v1.0.1-v1.0.4 do."
    },
    "F7": {
      "verdict": "agree",
      "evidence_checked": "docs/WORKFLOW-MAP.md:266-267 'Stop signals = budget, regime=LAND, regime error — all write to .session-loop-stops.log before returning non-zero' vs :36-40 ('Stops ONLY on regime_error / SVG smoke gate / rate-limit / failed lifecycle step / loop-end'), :200-209, :254-255. AUTONOMY.md:125 invariant 11 matches the informational-only contract. session-loop.sh:143 writes the stops log for every stop_reason kind incl. regime_land_informational.",
      "note": "Rewrite :266-267 to the four real stop signals; note that the stops log also records informational redirects, which is why the old line looked plausible."
    },
    "F8": {
      "verdict": "agree",
      "evidence_checked": "docs/WORKFLOW-MAP.md:142 'Worktree cleanup', :180 'Phase D Cleanup (worktrees)'. docs/SESSION-PROTOCOL.md:186 'retain worktrees and branches for explicit owner-reviewed cleanup after handoff'. AGENTS.md:60-67 and docs/COORDINATION.md:269-270 ('Owner-reviewed cleanup remains the separate procedure'). scripts/end-session.sh:1261-1270 coordination-preserve-worktrees block prints 'Worktrees and branches retained for explicit owner-reviewed cleanup'. WORKFLOW-MAP.md last touched 2026-07-12 (s713).",
      "note": "Agree. Also fix scripts/end-session.sh:27, whose header comment still says '11. Worktree cleanup' (see missed_findings)."
    },
    "F9": {
      "verdict": "revise",
      "evidence_checked": "docs/WORKFLOW-MAP.md:257 'INTEGRITY_CHECKS (22 dims)'; docs/RIGOR-DETECTORS.md:6 '22-dimension integrity system'. scripts/integrity-summary.py:17-40 CHECKS = 22 tuples. Makefile:403 INTEGRITY_CHECKS = 49 targets ($(words)); AUTO-STATE:integrity-checks renders 49 (README.md:451). docs/AUDIT-PROTOCOL.md:3 says 'carry no literal here' for the target count. check-doc-freshness.py:290-323 two-sided fence; neither WORKFLOW-MAP.md nor RIGOR-DETECTORS.md is in its default scan list (:641-667), and 'dims' / '22-dimension' do not match the 'dimensions?' regex anyway. README.md:200 is the compliant model: '22 reported dimensions (frozen — matches integrity-summary.py CHECKS)'.",
      "note": "The conflation is real, but the packet's counts are wrong: INTEGRITY_CHECKS has 49 targets today, not 25 bundle / 38 standalone. Write '22 reported dimensions' for the summary and use the integrity-checks AUTO-STATE marker (or no literal, per AUDIT-PROTOCOL.md:3) for the target count. The fence does not police these two files, so the discipline has to be in the wording itself."
    },
    "F10": {
      "verdict": "revise",
      "evidence_checked": "The OTS text is at README.md:459, not 450, and is a prose sentence in the sessions paragraph, not a table row: 'Since session 468 the Operation Tranquil Stallman (OTS) autopilot has driven multi-session deliverable work; `make ots-start` spawns … (see the OTS section in CLAUDE.md)'. grep ots-start Makefile: no target; grep -i 'tranquil|OTS' CLAUDE.md: nothing. docs/BRIEFING-SYSTEM.md:91 'After OTS … was uninstalled' (s576).",
      "note": "Do not delete the sentence; DIRECTIVES.md:265 reserves negation for preservation cases and the s468-s576 OTS era is provenance. Rewrite it as dated history ('ran s468-s576, uninstalled s576') and drop the dead CLAUDE.md link."
    },
    "F11": {
      "verdict": "revise",
      "evidence_checked": "docs/ARCHITECTURE.md:123 '4 axioms + _unconditional sorry' vs PhysProof/Foundations/Awareness/PhysProof.lean:9-11,22 (axiom-free, sorry-free since s314/s340/s258; no 'axiom' line). ARCHITECTURE.md:495-496 '301-redirect … /api/paradigm remains' vs docs/DASHBOARD-GUIDE.md:32 'gone, not redirected … 404'; dashboard/src/index.js has no 'paradigm'. WORKFLOW-MAP.md:138 'Paradigm data extraction' — end-session.sh has no paradigm step. .state/MIGRATION-SURFACE.md: line 27 is the .sorry-db bucket; paradigm-data is at :136-140 and cites scripts/extract-paradigm-data.py, which no longer exists (only a __pycache__ remains). Makefile:686-690: the file is generated by `make audit-state-paths` (scripts/audit-state-paths.py).",
      "note": "ARCHITECTURE.md:123, :495-496 and WORKFLOW-MAP.md:138 are hand-maintained and can be corrected. MIGRATION-SURFACE.md is a generated report with the wrong line cited; regenerate it with `make audit-state-paths` instead of editing, and note that its stale script references show the snapshot itself is out of date."
    },
    "F12": {
      "verdict": "agree",
      "evidence_checked": "docs/COWORK-PROJECT-INSTRUCTIONS.md:23 names DIRECTIVES, AUTONOMY, CLAUDE (+PROTOCOLS/OPERATIONS) and `.claude/skills/papers-index/SKILL.md`; :25 'six honest-count kinds'; :44 companion doc 'The six kinds of done'. scripts/mandatory_docs.py:21 CORE = AGENTS.md, DIRECTIVES.md, AUTONOMY.md, docs/SESSION-CONTINUITY.md; papers topic (:38) routes to `.agents/skills/papers-index/SKILL.md`; coordination topic = docs/COORDINATION.md. AGENTS.md:9-11 states the s920 core.",
      "note": "Agree. Also fix line 44 and the 'Honest-Count Framework' companion description. Point the papers reference at whichever SKILL copy survives F14's unification (the manifest currently says .agents)."
    },
    "F13": {
      "verdict": "revise",
      "evidence_checked": "ROADMAP.md:141 '## Open items from session 917' with sub-sections to :297; .session-number = 1001. CLAUDE.md:56 actually prints: '`JOURNAL/session-1000.md`, the newest journal, has no next-step section (recognised titles: NEXT_STEP_HEADINGS in scripts/journal_utils.py)'. journal_utils.py:122-130 lists eight recognised titles. JOURNAL/session-1000.md (Agent: Gemini 4 Argon) has only '## Summary of Achievements', '## Verification & Honesty', '## In plain language'.",
      "note": "Framing the s917 section as a dated milestone checklist is fine. The CLAUDE.md half is misdiagnosed: the quoted string does not exist, and the parser is reporting a true fact — the session-1000 journal has no next-steps section. Widening the parser would hide a real omission. The remedy is for the journal's author seat to add the section to its own journal; do not stub another seat's journal."
    },
    "F14": {
      "verdict": "agree",
      "evidence_checked": "Papers/README.md: 24 '- **' rows incl. theophyseval-gpt6, theophyseval-claude; 0 hits for compassionate-intelligence, stochastic-superoptimization AND materials-technology. .agents/skills/papers-index/SKILL.md (97 lines): has those three, 0 hits for theophyseval-*; frontmatter lists 17 slugs. .claude/skills/papers-index/SKILL.md (89 lines): diff shows it lacks heritable-whole, compassionate-intelligence, stochastic-superoptimization, materials-technology and carries older validation-as-proof / objectivity-geometry entries. mandatory_docs.py:38 routes the papers topic to the .agents copy. git log --diff-filter=A: .claude copy created 2026-08-11 (s803, 'moved out of CLAUDE.md'); .agents copy created 2026-09-22 and claims 'Moved verbatim out of the root AGENTS.md'.",
      "note": "Agree, with three additions: Papers/README also omits materials-technology; theophyseval-gemini-4-argon (directory present, dashboard asset present) is in none of the three surfaces; and the unified SKILL must keep the true s803 CLAUDE.md provenance line, not the .agents copy's rewritten one."
    },
    "F15": {
      "verdict": "revise",
      "evidence_checked": "README.md:170 'Six papers' + 6-row table; ROADMAP.md:114-124 9-row table; docs/PITCHES.md:114 'seven published papers'; docs/PILLAR-COMPLETION-CRITERIA.md:195 'Both papers shipped … Already at completion threshold'; docs/QUICKSTART.md:52 AUTO-STATE:papers → 21. update-doc-state.py:374-384 render_papers counts PP_PAPERS in client-app.js (21 entries), deliberately not `ls Papers/`. PP_PAPERS omits theophyseval-gpt6 and theophyseval-gemini-4-argon; Papers/README's 24 rows include yang-mills, bootstrap, gup, riemann, theorem-shorts, which PP_PAPERS does not count.",
      "note": "Counts disagree as claimed, but 'papers' renders the dashboard nav set, which is neither Papers/README's row set nor the Papers/ directory. Define the set first (companion papers reachable from the nav vs everything under Papers/), then markerize. PILLAR-COMPLETION-CRITERIA.md:195 is a two-paper completion threshold, not a count claim — leave it or add a dated note; do not replace with the marker."
    },
    "F16": {
      "verdict": "revise",
      "evidence_checked": "SECURITY-AUDIT.md:3 'Date: 2026-04-12'; :94-96 H9 says .sorry-db was `git rm --cached` + gitignored. Today: `git ls-files .sorry-db` → tracked; .gitignore only lists .sorry-db.tmp/.bak/.lock/.prev-briefing variants. docs/M2-PERCOLATION-COMPARISON.md:3 and docs/STATEMENT-REPAIR-PROTOTYPES.md:3 already open with 'Codex, 2026-10-07, session 920'. docs/POST-PUBLICATION-PLAN.md:1-6 is a living plan and is in mandatory_docs.py's papers topic (:38). check-doc-staleness.py:321-324 ROOT_DOCS excludes SECURITY-AUDIT.md (never scanned), :125-128 SELF_DECLARED_HISTORICAL has two entries, :334 skips them entirely. `check-doc-staleness.py` today: 0 findings, exit 0.",
      "note": "SECURITY-AUDIT.md needs a banner stating the 2026-04-12 snapshot date and that the H9 fix was later reversed (.sorry-db is tracked by design); do not edit H9 itself. Registering it in SELF_DECLARED_HISTORICAL is a no-op because the scanner never reads root files outside ROOT_DOCS. M2 and STATEMENT-REPAIR-PROTOTYPES already self-date; a short banner is harmless. POST-PUBLICATION-PLAN is not a snapshot — a historical banner there mislabels a routed living doc unless Mischa retires it."
    },
    "O1": {
      "verdict": "revise",
      "evidence_checked": "Same evidence as F16: staleness registry is skip-entirely (:334), scanner scope excludes SECURITY-AUDIT.md, current staleness run is clean.",
      "note": "Banner-first, registry-second. Registering a file in SELF_DECLARED_HISTORICAL silences every future finding in it, so only register true snapshots (SECURITY-AUDIT would be a no-op; M2 and STATEMENT-REPAIR-PROTOTYPES are candidates; POST-PUBLICATION-PLAN is not)."
    },
    "O2": {
      "verdict": "revise",
      "evidence_checked": "docs/DASHBOARD-GUIDE.md: 103,156 bytes, 1,133 lines; 10.2% of the 54-file mandatory corpus (1,013,245 bytes = CORE + CLAUDE/PROTOCOLS/OPERATIONS + docs/*.md per mandatory_docs.py:105-107). scripts/verify-docs-read.py:33-35 records it crossed the Read ~25k-token cap in 2026-08. Headings: route table :14-30, '## API Endpoints' :716-739, '### Glossary coverage contract (s936)' :752, '## Shared glossary and surface receipts' :937-994. Lines 106-128 are prose on tags/gzip; 313-339 are Node Inspect Panel troubleshooting; 349-385 are the Node Inspect Panel table. docs/DASHBOARD-GLOSSARY.md exists (4,134 bytes). tests/test-repository-maintenance.py:38,55 only check membership in read/unread lists.",
      "note": "The size and cost claims are right and the token-cap note gives a concrete reason to trim. The cited line ranges are wrong: the overlapping tables are routes (14-30) vs API Endpoints (716-739), and the two glossary sections (752, 937-994) are different contracts (coverage contract vs shared glossary/surface receipts), not duplicates of DASHBOARD-GLOSSARY.md. Diff those exact sections before consolidating, keep the smoke-test and post-deploy sections intact, and re-run `make test` since this file is in the freshness scan list."
    },
    "O3": {
      "verdict": "agree",
      "evidence_checked": "Owner decision: keep DIRECTIVES.md untouched",
      "note": "No proposed fix needs a DIRECTIVES.md edit; the s840 and s356 entries cited are read, not changed."
    },
    "O4": {
      "verdict": "revise",
      "evidence_checked": "Table rows mentioning a make target: OPERATIONS.md 11, docs/SESSION-PROTOCOL.md 35, docs/AUDIT-PROTOCOL.md 36, README.md 1 (README's 31 make mentions at :451-465 are prose and bullets). AUDIT-PROTOCOL's rows are the 'Standalone' column of the 22-dimension check table (:9-45), i.e. part of the per-check schema. OPERATIONS.md is in the freshness scan list and was de-hardcoded in s579 (check-doc-freshness.py:618-623). README.md:200 carries the fenced '22 reported dimensions' literal.",
      "note": "Direction is fine (OPERATIONS as the exhaustive reference), but README has no make table to trim and AUDIT-PROTOCOL's rows are not a duplicate reference. The real overlap is OPERATIONS vs SESSION-PROTOCOL's lifecycle-phase tables. Any trimming must keep README's fenced literals and AUTO-STATE markers and must not add a literal target count anywhere (fence + AUDIT-PROTOCOL.md:3)."
    }
  },
  "missed_findings": [
    {
      "file": "scripts/end-session.sh",
      "lines": "27",
      "issue": "Header comment '11. Worktree cleanup' contradicts the script's own coordination-preserve-worktrees block at lines 1261-1270, which retains worktrees for owner-reviewed cleanup.",
      "proposed_fix": "Change the phase-C comment to 'Worktrees and branches retained (owner-reviewed cleanup)'; include with F8."
    },
    {
      "file": "README.md, ROADMAP.md",
      "lines": "README 189-195 vs ROADMAP 17-21",
      "issue": "The same AUTO-STATE keys render different values on two always-loaded docs (872/524957/124 vs 888/530568/109); both files are in the freshness scan and neither checker flags the disagreement.",
      "proposed_fix": "A --check mode for update-doc-state.py should also assert cross-file parity per key, not only 'needs update'."
    },
    {
      "file": "Papers/README.md, .agents/skills/papers-index/SKILL.md, .claude/skills/papers-index/SKILL.md, dashboard/src/html/client-app.js (PP_PAPERS)",
      "lines": "Papers/README 18-45; SKILL bodies; PP_PAPERS array",
      "issue": "theophyseval-gemini-4-argon (directory and dashboard asset exist) appears in none of the three papers surfaces; theophyseval-gpt6 is missing from PP_PAPERS, so the 'papers' marker (21) undercounts shipped routes; Papers/README also omits materials-technology.",
      "proposed_fix": "Include these slugs in the F14 reconciliation and decide whether PP_PAPERS or Papers/README is the set the 'papers' marker counts."
    },
    {
      "file": ".agents/skills/papers-index/SKILL.md",
      "lines": "16",
      "issue": "'Moved verbatim out of the root AGENTS.md' is a rewritten provenance line; git shows the skill was created 2026-08-11 (s803) from CLAUDE.md (.claude copy line 16) and the .agents copy was added 2026-09-22.",
      "proposed_fix": "Keep the s803 CLAUDE.md provenance in the unified file and add a dated note that the canonical copy moved to .agents/ for the manifest."
    },
    {
      "file": ".state/MIGRATION-SURFACE.md",
      "lines": "42-43, 136-140",
      "issue": "Generated report cites scripts/extract-paradigm-data.py, which no longer exists (only __pycache__ remains); the snapshot is stale as a whole, not just at one line.",
      "proposed_fix": "Regenerate with `make audit-state-paths` as part of F11 instead of hand-editing."
    },
    {
      "file": "docs/COWORK-PROJECT-INSTRUCTIONS.md",
      "lines": "44",
      "issue": "Companion-doc table row 'Honest-Count Framework | The six kinds of done' repeats the stale six-kind count outside lines 1-35.",
      "proposed_fix": "Update to seven kinds alongside F12 and refresh the mirrored Google Doc per the file's own instructions."
    },
    {
      "file": "docs/BRIEFING-SYSTEM.md",
      "lines": "515",
      "issue": "The '**58**' sits in a versioned changelog row (v1 23 / v2 44 / v3 45 / v4 58); overwriting it with the live count would destroy the history the row exists to record.",
      "proposed_fix": "Add a dated 'now 64' note or a freshness-ok-style comment rather than markerizing this cell."
    },
    {
      "file": "PROTOCOLS.md",
      "lines": "210",
      "issue": "The dashboard proof-kind modal renders seven cards (genuine, specified, axiom-discharged, vacuous, warrant-empty, inhabitation-only, sorry-transitive); the line names five and includes 'stuck', which is not a card.",
      "proposed_fix": "Correct the card list, not just the number, as part of F2."
    },
    {
      "file": "docs/AXIOM-DISCHARGE-PROTOCOL.md",
      "lines": "110-112",
      "issue": "The section already carries a 're-confirm each is still an open axiom before dispatch' caveat, so the stale bullets below it are a historical list that was never re-confirmed, not an outright assertion.",
      "proposed_fix": "Add a dated status line under the list (s840 deleted, s906 deleted, s913 proved) rather than removing the bullets."
    }
  ],
  "execution_role_agreement": "agree",
  "execution_notes": "Scope per owner: Slices 1-3 plus O1, O2, O4; DIRECTIVES.md untouched. Ordering: land F2 before the F1 marker refresh so proof-kinds renders 7; run `python3 scripts/update-doc-state.py` only from the integrator's main checkout (workers submit branches; the lifecycle already self-heals markers at start/end). Regenerate .state/MIGRATION-SURFACE.md via `make audit-state-paths` rather than editing. Measure every literal with one command immediately before writing it (live today: 888 files, 530568 LOC, 109 axioms, 49 INTEGRITY_CHECKS targets, 22 summary dimensions, 64 briefing sections, 21 nav papers, 32 permanent). Keep the fence-compliant wording '22 reported dimensions' and never write a literal INTEGRITY_CHECKS count (AUDIT-PROTOCOL.md:3). Preserve provenance everywhere: dated notes and quoted history (YANG-MILLS v1.0.5 style) instead of deletions for F5, F6, F10, F13, F16; do not add a historical banner to POST-PUBLICATION-PLAN.md without an owner decision. After edits run `make doc-freshness`, `python3 scripts/check-doc-staleness.py`, `python3 scripts/sync-briefing-doc.py --check`, `python3 scripts/update-doc-state.py --dry-run`, and `make test`, and report their exit codes verbatim."
}
```