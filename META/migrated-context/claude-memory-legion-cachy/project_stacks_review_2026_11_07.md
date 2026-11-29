---
name: stacks-review-2026-11-07
description: "2026-11-07 Claude review of Axiom Math's Stacks (Lean Stacks Project) for PhysProof; deliverable on branch claude/wonderful-pascal-435ef0, not committed to main; 10-item decision menu with Mischa"
metadata:
  node_type: memory
  type: project
  originSessionId: 0c737024-d877-43f2-83b4-7ee8d63846df
  modified: 2026-11-12T04:47:04.238Z
---

Mischa asked (2026-11-07, Project thread) to "fully ingest and review" https://stacks.axiommath.ai/ and propose how to model PhysProof like it and how to use it.

**Where it lives.** META/claude-project/stacks-axiommath-review-2026-11-07.md and META/claude-project/stacks-axiommath-review-2026-11-07/evidence/. Both are committed as bcba34117, then reconciled with Codex in e0ca629a5; both tasks were SUBMITTED in the registry at e0ca629a5 at 04:3xZ (not pushed) in worktree `.claude/worktrees/wonderful-pascal-435ef0`, branch `claude/wonderful-pascal-435ef0`, base ef1273f89.

**Gitleaks trap.** It flagged a prose phrase of the form "Kind key: …" as generic-api-key; I reworded it rather than bypass the hook.

**Parallel Gemini branch.** `gemini/stacks-modeling-2026-11-07` (ebca18b57, submitted) contains a PhysTagAttribute, linters, two StacksCore ports and a hand-written formalization.yaml. That manifest fails schema v0.4 (it lacks project, automation and review), points its webpage at physproof.org (does not resolve), and claims human_review "statement". The ported files carry "All rights reserved" headers with no NOTICE row. §6 of the review gives integration criteria.

**PhysProof instruments I missed in the first draft** (the reviewers caught them): scripts/edge-provenance-diff.py (74.5% of 835 curated edges have an import path), detect-orphan-premise.py, make statement-audit, and the 365 hash-bound Validation reviews in unified-validation.json. Registry claims `claude-stacks-review-2026-11-07` and `claude-stacks-review-evidence-2026-11-07`; tokens in ~/projects/PhysProof-scratch/claude-stacks-review-2026-11-07/private/. The scratch dir also holds site data, a blobless repo clone and the raw notes. Per the coordinator, nothing was pushed or committed to main. A parallel Codex review exists (claim codex-stacks-review-2026-11-07). I read it only after finishing mine; see Reconciliation below.

**Key findings (verified).**
- The site indexes Stacks commit f8e70c5, which failed `lake build`; it was fixed in 012108f.
- Tag 0F5X is lean_ok on a declaration that Axiom's own docstring calls vacuous (IsGrothendieckAbelian.{max w u v}).
- Tag 0780's Lean statement holds trivially.
- Of Axiom's own tagged declarations, 98.8% are in the unreviewed StacksFrontier tier.
- The repo has no CI, and as of 02:35Z there had been no maintainer response to 11 outside items.
- The fidelity sample (15 tags) graded all faithful; the 95% upper bound on the failure rate is about 18%.
- The conditional-form detector found 0 P→P cases in 739 Stacks theorems, and its positive control passed (4/4). Stacks' "conditional" label means something different, so this is not a blind spot.

**Recommendation given** (16-item menu, §9):
1. Doc-drift fixes and extending edge-provenance-diff to declaration edges.
2. Integrate the Gemini branch with the §6 fixes.
3. An ID pilot (A1 phases 0-1, starting by rolling claim-audit.json out to all papers) with A2 grades.
4. B2, report-only.
Not recommended: a Stacks Lean dependency. Contact with Axiom is Mischa's call (Level 4).

**Doc drift found.**
- POST-PUBLICATION-PLAN.md promises /cite/{sha}, which returns 404.
- AXIOM-LEDGER.md says 163 axioms; live is 101.
- README's "blueprint refresh" does not exist.
- The Project instructions say "47 checks"; there are 49 INTEGRITY_CHECKS.

**How to apply.** Check the menu answers in the thread before acting. Any option touching public counts, IDs-as-permanent or formalization.yaml publication is Mischa's.

Related: [[gap_vs_plumbing_bias]], [[instance_binders_are_not_cosmetic]], [[disguise_test_is_the_worst_case]], [[project_dashboard_audit_2026_10_31]].

**Reconciliation (04:30Z).**
- I read Codex's review (42ca0c2fa) after finishing mine. The two agree on direction and contradict no measured fact.
- From Codex I adopted: result pages (the 3x3 classical-bit page), the PP-QI-0001 ID form, review bound to definitions, AXLE limits, and the gluing pilot (§11).
- Gemini says Mischa approved its four directions in Gemini's own chat.
- A Claude thread, "Integrate and deploy today's seat work", became integrator on Mischa's 04:23Z word.
- Mail sent: 3abffcf8 to Codex (its wake queue_failed twice, so the mail sits queued) and b4ed2d4d to the claude integrator. Messages 11a2c639 and f05541c6 are acked.

**Integrator fixup (05:35Z).**
- The integrator's plan (M3, 12 fixups) at /home/mischa/projects/PhysProof-scratch/claude-loop-2026-11-07/integration-review/integration-plan.md was applied as signed commit dd0a582a0.
- Both tasks were renewed and resubmitted at dd0a582a0; the claims expire about 06:04Z, so renew again if they are still unmerged.
- Lesson: a seat's relayed "Mischa approved" is not a repository record, so write "no repository record exists" rather than "per X".

**Resumed 2026-11-09** (Mischa: "resume, and coordinate with Codex and Gemini").
- Review is on main 2111aff66. Branch claude/wonderful-pascal-435ef0 restarted from origin/main.
- New tasks: claude-stacks-docdrift-2026-11-09 (/cite plan text + README blueprint claims) and claude-edge-provenance-decl-2026-11-09 (edge-provenance-diff --decl). Both submitted at d5af4c7eb, not pushed.
- Decl audit, of 1,192 curated edges:
  - 800 used;
  - 5 command-only;
  - 134 import-without-use;
  - 248 with no import;
  - of the 134: 68 comment-only, 55 with no mention, 4 parallel definitions, 7 possible instance uses.
- Mail sent: 46b51cec to Gemini (no wake; Gemini's chat idle) and 736a0e45 to Codex (wake queue_accepted). No integrator is running (main idle 60 h, 12 submitted rows).
- 6 decisions put to Mischa in-thread: Gemini branch a/b, Codex result pages, ID pilot, local formalization.yaml, axiom-ledger note, an integrator round.
- Claim-base trap: `coordination.py claim --base` must equal the checkout HEAD (a full SHA).

**Mischa's rulings, 2026-11-09T19:15Z: "1a 2y 4y 5y 6y".** Item 3 (the permanent ID pilot) was NOT approved.
- 1a: Gemini's Stacks branch lands with the ports, after content fixes. Mailed as 7923056f; Gemini's chat is idle until Mischa opens it.
- 2y: Codex builds the 10-20 result pages with no permanent IDs, linking Lean names and Validation row IDs. Mailed as 5cb6a8bf (wake accepted).
- 6y: the coordinator routed the integrator round to the thread "Integrate and deploy today's seat work".
- 5y: dated ledger note cf0cea83f. Live axiom count is 96 (L2 23, L3 7, L4 65, L5 1) after the G2/E8 retirements.
- 4y: scripts/generate-formalization-yaml.py at 13babfc15. It refuses to write the repo root. The local draft is at ~/projects/PhysProof-scratch/claude-formalization-yaml-2026-11-09/formalization.yaml (sorry_count 40, 134 axioms, review "agent-reviewed"), and the wording is Mischa's choice when he publishes.
- My five 11-09 tasks are all submitted; the branch head is 13babfc15, not pushed.

**Generator fixup (2026-11-09 ~20:00Z).**
- The integrator rated 13babfc15 land-after-edits (11 findings). Fixed in 3e63b9011, plus my own verifiers' holes: .git dirs and bare repos, hardlinks via temp+rename, --no-optional-locks.
- A3 review fix at 680403546 (new task claude-stacks-review-a3-fix-2026-11-09).
- All six of my 11-09 tasks are submitted. The branch is PUSHED to origin (Forgejo) at 680403546 on the integrator's request.
- Token trap: coordination.py renew/submit may need the token from the ORIGINAL claim file, not from a later submit output; try both.
- Lesson: a write guard keyed to one path is no guard. Test it against .git dirs, bare repos, hardlinks and symlink swaps before calling it safe.

**Second integrator fixup (2026-11-09 ~20:05Z).** Commit fb9bda63b, pushed. docdrift, edge and ledger were resubmitted at fb9bda63b; the generator and the A3 fix remain at 680403546.
- /cite WAS built (s469, b287a714e) and removed 2026-06-02 (b1b89df61).
- Lean 4.36 ileans file #check, example and #eval under the pseudo-declarations _check, _example and _eval, so the corrected split is 776 used, 29 command-only, 134 import-without-use. 17 findings (not 7) have a B that defines instances.
- .sorry-db `generated` is local time with no zone.
- Lesson: check a prose claim like "never existed" with git log -S before writing it.

**Third integrator fixup (2026-11-09 ~20:17Z).** Commit 96b52b6d5, pushed; edge task resubmitted at 96b52b6d5.
- The instance blind spot is up to 43 of the 134 findings: the inst* heuristic finds 17, and a source scan for `instance` and `attribute [instance]` adds 26. 91 findings declare no instance.
- Verified orphan example: Representations.lean:456.
- August baseline like for like: 618/835 (74.0%) cross-module.
- Lesson: an instance check keyed on auto-generated names misses explicit `instance` and `attribute [instance]`; scan the source as well.

**Paused 2026-11-12 01:23Z** on Mischa's "prioritize tokens". All earlier work is on main (768f3ac68). Nothing started after the resume: the open items 3, 6, 7-13 and 18, and the formalization.yaml publish question, are untouched.

**"How do we use Stacks to fortify the math?" answered 2026-11-12** (pause lifted for that question only; still paused after). Answer framed four uses:
- a label-fidelity yardstick: 5/24 Frontier vs 0/8 Core labels overstate, recorded in StacksLabelFidelityTest at 97a815921;
- self-audit finds: the 62→61 phantom axiom, 134+248 suspect curated edges;
- detector test cases: the vacuous-hypothesis pattern (0F5X) and the load-bearing-hypothesis pattern;
- ports/tag attribute that have no consumers yet.

Next-step menu offered, each a yes/no for Mischa:
1. Land 97a815921 plus Gemini's string-scanner fix.
2. Pilot `phys_tag` on about 27 pillar headline theorems (whole / special case / conditional). This is the step that actually hardens claims.
3. Owner review of the 134+248 edges, report first.
4. The two Stacks patterns as report-only detector fixtures.
5. Ports wait for a consumer.
6. Publish formalization.yaml after 1, with the label "agent-reviewed" or "self-assessed".
7. Stacks as a dependency and contacting Axiom stay held.

Check the thread for answers before acting.

**Menu item 2 done, 2026-11-12 ~05:00Z** on Mischa's "do what you think is best and commit push deploy live" (04:10Z). Coordinator: work in the worktree, submit via registry, the integrator lands and deploys.
- Task `claude-headline-scope-ledger-2026-11-12`, SUBMITTED at dc82d3d30 (base fb89bb28c = local main, 28 commits ahead of origin/main, so NOT pushed: a push would publish the integrator's batch).
- New files only: `PhysProof/Util/HeadlineScope.lean` (`headline_scope` command: exact kernel axiom footprint + closed 8-grade vocabulary; refuses `whole` on any axiom), `PhysProof/Axioms/HeadlineScopeLedger.lean` (26 lines = docs/pillar-criteria.json headline_theorems, 3 `#guard_msgs` controls, count pin), `scripts/headline-scope-check.py`, `META/claude-headline-scope-2026-11-12/`.
- Result: clauses 5 (Stone's theorem + 4 cyclic-universe), conditional_on 1 (CPT), toy_model 20, whole 0. 16 kernel-pure, 10 on project axioms. Two agent passes (7 reader+skeptic pairs, wf_86bb7bf9-a2a), same grade on 23/26, second pass lowered 3; no human review.
- I did NOT use Gemini's `phys_tag` attribute: PhysTagAttribute.lean is in Gemini's submitted (held) scope, as is scripts/detect-axiom-discharge.py, so the 62→61 scanner fix stays blocked.
- Verified with bare `lean` against `.worktrees/claude-loop-2026-11-07`'s build via a `cp -as` overlay; wrapper build is the integrator's. Scratch: ~/projects/PhysProof-scratch/claude-headline-scope-2026-11-12 (claim token in private/claim.json).
- Open decisions put to Mischa: split `toy_model` (add `degenerate`); `gapDetectorUnary_correct` toy_model vs whole; point headline list at primed anomaly siblings; gate on the checker.
- Side findings not acted on: YangMillsMassGap.lean cites DOI 10.1007/BF02097397 for a "known" 3D mass gap, but Crossref says it is MRS "Construction of YM_4 with an infrared cutoff" (I checked); stale `@audit … sorryAx` at YangMillsMassGap.lean:966; docs/WITNESS-DEPTH.md:83-84 misdescribes `physproof_isAware_unconditional`.
- Lessons: Lean 4.36 records native_decide as `<decl>._native.native_decide.ax_…`, not `Lean.ofReduceBool`; string patterns and syntax quotations cannot share one `match`; new bare-word syntax tokens become keywords for importers, so parse keys as `ident`; I guessed "seven" and "nine" in prose where the measured values were 16 and 11.
