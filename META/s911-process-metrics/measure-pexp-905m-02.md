# measure pexp-905m-02 (unplanned_sorrys_per_fleet_thread), s911

- Ledger row read: .process-experiments.jsonl:90; baseline 0.0, horizon 3, status pending. Change: probe-then-promote before every fleet dispatch.
- Journals present in window: session-906.md, session-907.md, session-909.md, session-910.md; NO session-908.md (confirmed `ls JOURNAL/session-90[5-9]*.md`).
- s906 fleet (JOURNAL/session-906.md:195-197): CauchyInterlacing.lean "Built by five agents in parallel using `lake env lean` probes"; :419 "Agents: 9 across two workflows plus a recon fleet, 0 errors".
- s907 (JOURNAL/session-907.md:171): "Agents: 2, 0 errors"; :228 twelve research agents for 6 proposals (research, not Lean-building).
- s909 (:11) one proof specialist in isolated worktree on BorelGradeCalculus.lean + one reviewer; s910 (:11) one proof specialist in isolated worktree, single-file patch.
- Shipped sorry scan: per-commit `git show <c> -- '*.lean'` over ab295ccff..2568f3104 (no merges). Commits with added lines matching \bsorry\b: 0fc8536f0, 576e1772f, af49c1ea4, 71c996c7c, 7aceaffee -- ALL five are comment/docstring prose ("sorry-free", "assert_no_sorry"), zero sorry tactic tokens. s909 (7d52ca2b1) and s910 (97c724a3f) Lean commits: 0 added sorry lines. => shipped sorry tokens in window = 0.
- s906 Lean fleet artifacts: META/sturm-interlace-s906/ has 9 `.done` files (S3_eigenbasis, S6_padding, S7_gap, S8_inertia, S9_interlace, S9_audit, T1_bridges, T2_step, T3_assembly) = the journal's "9 agents across two workflows" (JOURNAL/session-906.md:419). 8 building threads + 1 adversarial verifier (S9_audit). These ran as `lake env lean` probe agents in the main tree (README.md: "no build lock"), NOT git worktrees -- sensitivity point vs the recipe's "worktree agents".
- `grep -c -w sorry META/sturm-interlace-s906/*.lean`: only hit S7_gap.lean:1 = the docstring "sorry-free" (S9_audit.progress.md §2 confirms "sorry 0 ... Sole grep hit is the string 'sorry-free'").
- Probe-before-dispatch evidence s906: T2_step.progress.md "Baseline: T1 source re-pasted ... recompiled clean before anything was added"; S9_interlace "recompiled GREEN with empty output before anything new was added". README notes s905 panel probes died in tmpfs, so the S* stage statements themselves were the probes.
- s907 (JOURNAL/session-907.md:27-31, :171): BorelGradeCalculus.lean 50 decls built by "the building agent"; "zero sorry/admit/native_decide tokens across the directory"; "Agents: 2, 0 errors" -> 1 building thread + 1 other (worktree status not stated in journal).
- s908: no journal; per JOURNAL/session-909.md:7 "the s908 commit" = 9749b2d2c (docs/PILLAR-COMPLETION-CRITERIA.md + docs/pillar-criteria.json only), no .lean change, no fleet. Also 0acb01c48 heartbeat only.
- s909 (:11, :94) 1 worktree proof specialist + 1 reviewer; sorry gate "39 tokens, 32 permanent, seven documented open, zero bare". s910 (:11, :89) 1 worktree proof specialist; same 39/32/7/0.
- Boundary raw `git grep -w -c sorry -- 'PhysProof/*.lean'` sums: ab295ccff 1362, 7510fc235 (s906 end) 1364, 74f4353dc (s907 end) 1365, HEAD 1365. Deltas (+2, +1, 0) match exactly the comment-prose additions/removal found per-commit (576e1772f, af49c1ea4, 71c996c7c +3, a44af0465 -1; 7aceaffee +1) -> no tactic sorry entered. s906:541 and s907:218 "Sorry status changes: None".
- s907 building agent worktree status: UNCHECKABLE from journal/commit message (7aceaffee body has no agent/worktree mention).

## RESULT
- Horizon s906..s908: unplanned shipped sorrys = 0. Threads: s906 8 building (+1 verifier), s907 1 building (+1 other), s908 0 (no fleet). Value = 0/9 = 0.0 (0/11 counting all agents).
- Sensitivity: +s909,s910 (1 worktree builder each) -> 0/11 = 0.0. Strict "worktree-only" reading: s906 probe agents excluded, s907 unknown -> horizon denominator possibly 0 (NOT_MEASURABLE); with s909-s910, 0/2 = 0.0.
- Caveat: numerator is 0 because NO sorry was shipped at all in the window, so the falsifier could not fire and the metric does not discriminate the probe-then-promote change from its absence (baseline 0 = value 0, delta 0).
