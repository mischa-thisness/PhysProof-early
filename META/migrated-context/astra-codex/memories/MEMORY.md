<!-- PhysProof/Astra-scoped extract from ~/.codex/memories/MEMORY.md (personal/unrelated sections omitted) -->

# Task Group: Computer History recap and evidence-grounded workflow characterization

scope: Create playful, evidence-based retrospectives of recorded computer activity, shortcuts, work patterns, and writing style; do not turn partial event history into exhaustive behavioral claims.
applies_to: cwd=/Users/m/projects/PhysProof-alpha; reuse_rule=use for Computer History/Skysight recap requests across the user's Mac workflow; recheck current recording coverage and explicit event evidence for a new period.

## Task 1: Produce a fun Computer History recap with light roast, success

### rollout_summary_files

- rollout_summaries/2026-10-14T03-00-08-dXmW-computer_history_fun_recap.md (cwd=/Users/m/projects/PhysProof-alpha, rollout_path=/Users/m/.codex/sessions/2026/10/13/rollout-2026-10-13T21-00-10-01a1385a-5d11-7253-9beb-153cf50b2372.jsonl, updated_at=2026-10-14T03:03:46+00:00, explicit keyboard evidence inspected before characterization)

### keywords

- Computer History, Skysight, light roast, shortcut evidence, ⌘V, Option+left/right, Command+left/right, clipboard, Claude, ChatGPT/Codex, Muse, Ghostty

## Reusable knowledge

- For shortcut claims, inspect explicit keyboard records rather than inferring favorites from application UI. The inspected interval recorded ⌘V 21 times; Option+left/right 76; Command+left/right 27; ⌘Delete 21; ⌘C 8; ⌘T 2; ⌘W 4; ⌘= 8; and ⌘0 4. Counts are recorded events, not all keystrokes or definitive favorites. [Task 1]
- Supported workflow characterization: the user moves among PhysProof, Vallecitos operations/solar planning, public-records work, annotation/source recovery, and AI tools. Human-facing writing is revised for factual support, links, tone, recipient context, and responsibility boundaries; machine-facing prompts can be terse, such as “updates?” and “okay, add what you can to the app.” [Task 1]

## Failures and how to do differently

- Gmail and Notion delegated tasks hit usage limits, so the source review was incomplete. Report that gap and do not describe the checklist as exhaustive or updated until the Page is reconciled and read back. [Task 1]
- The controller retained an unintended hourly America/Los_Angeles schedule. Inspect controller and worker configuration, remove/adjust redundant scheduling, then verify an actual scheduled run and Page readback before claiming daily refresh works. [Task 2]

# Task Group: PhysProof quantum Darwinism entropy-oracle qualification

scope: Explain the paper's entropy assumptions and what its Lean theorems do and do not establish about physical realizability.
applies_to: cwd=/Users/m/projects/PhysProof-alpha; reuse_rule=check the current paper and Lean source before relying on line numbers or the present formal assumptions.

## Task 1: Explain “nothing beyond nonnegativity and subadditivity”, success

### rollout_summary_files

- rollout_summaries/2026-10-07T01-22-33-73Kb-explain_entropy_oracle_qualification.md (cwd=/Users/m/projects/PhysProof-alpha, rollout_path=/Users/m/.codex/sessions/2026/10/06/rollout-2026-10-06T19-22-33-01a113f4-8214-7f23-a873-e554ff83af23.jsonl, updated_at=2026-10-07T22:57:13+00:00, thread_id=01a113f4-8214-7f23-a873-e554ff83af23, source-backed interpretation)

### keywords

- QDarwinismSetup, Redundancy.lean, einselection-coarse-grained, nonnegativity, subadditivity, entropy oracles, fragmentMutualInfo_nonneg, hsystem_entropy, machine-self-kernal

## Reusable knowledge

- `PhysProof/Foundations/QuantumDarwinism/Redundancy.lean:202-265` defines `QDarwinismSetup` with fragment and system-fragment entropy functions, nonnegativity assumptions for both, and `S_system_fragment F ≤ system_entropy + S_fragment F`. `system_entropy` is tied to a density operator by `hsystem_entropy`; fragment and composite assignments are not derived from a shared global state. [Task 1]
- `fragmentMutualInfo_nonneg` follows directly from subadditivity because `I(S:F) = S(S) + S(F) - S(SF)`. The qualification in `Papers/einselection-coarse-grained/index.html:194-198` describes algebraic consequences of these inequalities, not a proof that supplied entropies are physically realizable or mutually consistent. [Task 1]

## Failures and how to do differently

- The exact label `[machine-self-kernal]` was not found in the project. Treat “machine-self-kernel” only as a provisional interpretation, not verified repository terminology. [Task 1]

# Task Group: PhysProof-alpha session continuity, live activity, and publication verification

scope: Implement or audit linked journal, heartbeat, activity, and reader records while preserving exact publication and evidence boundaries.
applies_to: cwd=/Users/m/projects/PhysProof-alpha; reuse_rule=rerun current state-sync, publication, API, and browser checks; exact revisions and live routes are time-specific.

## Task 1: Implement and verify session-916 linked research records and public reader, success

### rollout_summary_files

- rollout_summaries/2026-10-03T23-01-49-P79t-physproof_session_continuity_publication_verification.md (cwd=/Users/m/projects/PhysProof-alpha, rollout_path=/Users/m/.codex/sessions/2026/10/03/rollout-2026-10-03T17-01-50-01a10400-9580-7830-a51f-d3cf1b25f4af.jsonl, updated_at=2026-10-04T23:33:15+00:00, thread_id=01a10400-9580-7830-a51f-d3cf1b25f4af, committed, pushed, and exact publication/state verification completed)

### keywords

- session-916, session-continuity, JOURNAL/session-916.md, heartbeat 679, publication-receipt.json, state-sync-receipt.json, verify-state-sync.py, reader focus, SourceHut HTTP 418, 631aefbb, 89dc79c9

## User preferences

- when authorizing autonomous PhysProof work, the user said “do it to it! emit live activity often and dont forget a journal entry and heartbeat” -> emit meaningful progress events during execution and treat durable journal/heartbeat records as acceptance criteria. [Task 1]
- preserve authored status, browser/tool checks, publication checks, and Lean/kernel evidence as separate categories rather than compressing them into “verified.” [Task 1]

## Reusable knowledge

- The live reader is `https://physproof.thisness.us/live?session=916&investigation=session-continuity`; it supports session/investigation filtering, reader-focus toggling, original heartbeat text beside dated follow-ups, and attributed activity milestones. [Task 1]
- Exact application publication was verified at `631aefbb923840a360d3ee9c0c7ffa8d7587349e`; later state sync at `89dc79c94a27d80edaf2bf729399596d19abba31` verified unchanged application HTML plus the continuity report, follow-ups, journal/artworks, heartbeat 679, and SourceHut main. Later metadata/state commits are not a new application deployment. [Task 1]
- Closeout checks include `python3 scripts/session-record.py check --session 916`, `python3 META/session-continuity-2026-10-04/verify-state-sync.py`, `make deploy`, API checks, and browser AX/DOM inspection. [Task 1]

## Failures and how to do differently

- Plain curl to a pinned SourceHut receipt returned HTTP 418 from a bot challenge; do not count it as publication evidence. Continue with browser verification or another valid verification surface. [Task 1]
- If a browser selector such as `Exit reader focus` is absent, inspect current DOM/AX state before retrying; UI controls are state-dependent. Do not silently represent the reported missing selected-plan backup file as resolved. [Task 1]

# Task Group: macOS machine security, performance, and reliability audit

scope: Resume the evidence-first Mac audit from its captured baseline and turn verified findings into a prioritized remediation plan only when authorized.
applies_to: cwd=/Users/m; reuse_rule=re-collect current metrics and separately label current observations versus inherited July findings; the audit itself is read-only unless the user authorizes changes.

## Failures and how to do differently

- The collection rollout ended before findings, fixes, utilities, or prioritization. Continue from the baseline, classify severity, and distinguish verified current facts from inherited July observations. [Task 1]
- Automated `--full` scans silently fail under launchd because noninteractive sudo and/or ClamAV prerequisites are absent. Verify interactively with `sudo -v && ~/.local/bin/security-audit.sh --full` and make automated failure loud before trusting it. [Task 1]
- Do not modify the host during an audit without explicit authorization; retain the read-only baseline workflow. [Task 1]

# Task Group: PhysProof-alpha spectral-support retirement and public spectral-gap explainer

scope: Continue or audit the spectral-support proof-debt retirement, its project records, and the deployed interactive explainer; distinguish observed review/displayed checks from independently rerun validation.
applies_to: cwd=/Users/m/projects/PhysProof-alpha; reuse_rule=use this for the current spectral-support/explainer arc, but recheck source, production version, API/browser checks, and data-record synchronization live.

## Task 1: Review PhysProof governance and retire refuted planning debt, partial

### rollout_summary_files
- rollout_summaries/2026-09-22T02-18-15-8ZEx-physproof_review_and_spectral_gap_explainer_repair.md (cwd=/Users/m/projects/PhysProof-alpha, rollout_path=/Users/m/.codex/sessions/2026/09/21/rollout-2026-09-21T20-18-15-01a0c6e8-1adc-7b80-9d53-af2ac8efa3c5.jsonl, updated_at=2026-10-03T23:48:09+00:00, thread_id=01a0c6e8-1adc-7b80-9d53-af2ac8efa3c5, full build verified; sharp-bound continuation not landed)

### keywords
- mathlib_debt_spectralMeasure_vanishes_off_spectrum, BorelSpectralSupport.lean, spectral-support-retirement-2026-09-27, run-controls.py, JOURNAL/session-912.md, coverage-parser false-positive, dashboard metrics

## Task 2: Repair, publish, and interactively test “Seeing beyond the cutoff”, success

### rollout_summary_files
- rollout_summaries/2026-09-22T02-18-15-8ZEx-physproof_review_and_spectral_gap_explainer_repair.md (cwd=/Users/m/projects/PhysProof-alpha, rollout_path=/Users/m/.codex/sessions/2026/09/21/rollout-2026-09-21T20-18-15-01a0c6e8-1adc-7b80-9d53-af2ac8efa3c5.jsonl, updated_at=2026-10-03T23:48:09+00:00, thread_id=01a0c6e8-1adc-7b80-9d53-af2ac8efa3c5, commit b5dbc9c23 pushed and live verification passed)

### keywords
- Seeing beyond the cutoff, spectral-gap explainer, META/spectral-gap-explainer-2026-09-27, dashboard/src/html/spectral-gap.html, client-app.js, site-registry.js, 127.0.0.1:18789, Reveal next pair, Postgraduate, phone width

## Task 3: Clarify explainer after end-to-end feedback, success

### rollout_summary_files
- rollout_summaries/2026-09-22T02-18-15-8ZEx-physproof_review_and_spectral_gap_explainer_repair.md (cwd=/Users/m/projects/PhysProof-alpha, rollout_path=/Users/m/.codex/sessions/2026/09/21/rollout-2026-09-21T20-18-15-01a0c6e8-1adc-7b80-9d53-af2ac8efa3c5.jsonl, updated_at=2026-10-03T23:48:09+00:00, thread_id=01a0c6e8-1adc-7b80-9d53-af2ac8efa3c5, visible-selector repair and phone-width verification passed)

### keywords
- explanation needed more clarity, understanding-level selector, level-dependent lesson labels, uncertain conclusions, physproof-explainer-clarity-todos.md, heartbeats.md, session-912, data-record synchronization

## User preferences
- when requesting the live explainer, the user asked to “deploy the explainer, make it live, and increase its visual appeal” -> for PhysProof public explanations, carry local work through public deployment and make the presentation visually engaging. [Task 2]
- after exercising the complete 24-of-24 reveal sequence, the user said “the explanation needed more clarity” and the “understanding-level selector did not appear to produce a meaningful change” -> make level changes visibly substantive, explain the interaction before asking the audience to infer it, and retain this as a regression condition. [Task 3]
- when the user said “I dont get it” and the selector seemed ineffective -> verify visible user experience at the control, not just DOM/event behavior; preserve explicit limits such as “certificate failed” being inconclusive rather than gaplessness. [Task 3]

## Reusable knowledge
- The selected spectral-support target was intended to replace `mathlib_debt_spectralMeasure_vanishes_off_spectrum`: prove an interval outside an operator spectrum has zero spectral projection using a resolvent estimate/local vanishing and a measure-support extension. The reviewed source was `PhysProof/Analysis/UnboundedOperator/BorelSpectralSupport.lean`; audit material was in `META/spectral-support-retirement-2026-09-27/` with `README.md` and `run-controls.py`. [Task 1]
- Review evidence separated current proof/Atlas figures from stale operational telemetry. A coverage parser was treating diagnostic-string text as declarations; parser-regression coverage and refreshed publication metrics were still described as remaining work. [Task 1]
- The explainer’s artifacts are `META/spectral-gap-explainer-2026-09-27/index.html`, `STORYBOARD.md`, and `VERIFICATION.md`; dashboard integration touched `dashboard/src/html/client-app.js`, `dashboard/src/lib/site-registry.js`, `dashboard/src/index.js`, `dashboard/esbuild.config.mjs`, and later `dashboard/src/html/spectral-gap.html`. Its explanatory core is that identical finite compressions can have different infinite tails, so finite data alone cannot determine a spectral gap. [Task 2]
- Local preview was at `127.0.0.1:18789`; public interaction testing selected “Postgraduate,” entered finite compression, and reached all 24 continuation pairs. The later direct rollout verified all scene × level combinations, phone width, controls, overflow, console, and live deployment for `b5dbc9c23`. [Task 2][Task 3]
- `weighted_stepFun_L2_convergence` was kernel-refuted and deleted; `docs/pillar-criteria.json` was corrected to `retired_blocker`. Do not revive it as a Mathlib contribution; audit JSON/Markdown planning surfaces separately because Lean-only scans miss them. `JOURNAL/session-907.md` records `BorelGradeCalculus.lean` and an 8755-job full build. [Task 1]
- The deployed repair places explanation near the level selector, adds level-specific headings/readouts and plain-language examples, and verified all scene × explanation-level combinations at phone width, controls, overflow, and console state. `bash scripts/deploy-dashboard.sh` performs Atlas/source preflight, Worker smoke tests, Cloudflare deploy, KV sync, and live checks. [Task 2][Task 3]

## Failures and how to do differently

- Cloudflare’s error 1010 rejected Python `urllib` by browser signature. Use the corrected `curl -q --path-as-is --max-redirs 0` gate; expected Access redirects count, 403 does not. [Task 1]
- A locked 1Password lookup stalled backup; use bounded lookup and the documented scoped keychain-token fallback. Never call a disabled deployment “activated” or a pilot complete. [Task 1]

# Task Group: PhysProof-alpha macOS daemon portability and runtime-state migration

scope: Repair duplicate telemetry daemons and cross-platform session tooling without confusing sandbox validation with a landed change.
applies_to: cwd=/Users/m/projects/PhysProof-alpha; reuse_rule=inspect current git/process/runtime-file state first; this rollout was not committed or pushed.

## Task 1: Repair duplicate metrics daemons and macOS portability, partial

### rollout_summary_files
- rollout_summaries/2026-09-27T15-58-34-OVFl-physproof_macos_daemon_fix.md (cwd=/Users/m, rollout_path=/Users/m/.codex/sessions/2026/09/27/rollout-2026-09-27T09-58-34-01a0e396-ef00-7381-8349-7bac1eab2877.jsonl, updated_at=2026-09-27T23:48:21+00:00, thread_id=01a0e396-ef00-7381-8349-7bac1eab2877, sandbox-validated but uncommitted)

## Reusable knowledge
- Causes: Linux-only `/proc`, GNU `stat -c` throttles/watchdogs on macOS, and tracked lock/state files whose inode replacement permitted duplicates. Keep `.sysmetrics.lock`, `.push-inverter.lock`, `.daemon-registry.json`, and `.emit-stats-done` ignored/untracked; close-out code must not restage them. [Task 1]
- Use `/proc` on Linux and `ps`/`psutil` on macOS; match framework Python case-insensitively. Use BSD `stat -f`, `date -r`/`date -v`, portable ERE, and Bash-3.2-compatible syntax. Resolve the main checkout from worktrees before daemon-state access. [Task 1]
- Snapshot “registry was missing” once before ensuring either daemon; close inherited fd 201 in the inverter loop sleep. Untrack/commit runtime files on Linux before `git pull --no-rebase`; cleanup needs `git rm --cached -f --ignore-unmatch`. [Task 1]

## Failures and how to do differently
- Gmail returned `Transport closed` once; retry the same targeted call once before reporting a source unavailable. Slack was not connected and had no tools; unattended runs must report that plainly rather than wait for connection or claim combined coverage. [Task 1]

# Task Group: PhysProof-alpha spectral-integral construction road

scope: Extend Lean spectral-theory infrastructure after refuting the original PVM sampling primitive, with explicit trust grades.
applies_to: cwd=/Users/m/projects/PhysProof-alpha; reuse_rule=re-elaborate/build current checkout; distinguish compiler-trusted from kernel-pure.

## Task 1: Land road-001 U3a constructions, success

### rollout_summary_files
- rollout_summaries/2026-09-20T02-28-36-6fw5-physproof_session_905_road_001_u3a_spectral_integral.md (cwd=/Users/m/projects/PhysProof-alpha, rollout_path=/Users/m/.codex/sessions/2026/09/19/rollout-2026-09-19T20-28-36-01a0bca4-df6d-7533-a5d0-b919a0621631.jsonl, updated_at=2026-09-18T02:08:15+00:00, thread_id=01a0bca4-df6d-7533-a5d0-b919a0621631, root build/dashboard verified)

## User preferences
- use “probe-then-promote”: scratch `lake env lean` elaboration before isolated worktrees. Label `native_decide` inheritance compiler-trusted, not kernel-pure. [Task 1]

## Reusable knowledge
- `pvmIntegralOp` requires strong convergence of fixed left-endpoint `stepApprox`, so cell averages cannot simply substitute. `DyadicFiltration.lean` provides Borel exhaustion/L² convergence; `DyadicAveragedSampling.lean` proves one-point-rule failures; `OffDiagOperator.lean` provides pure-kernel `offDiagOp`, avoiding refuted `weighted_stepFun_L2_convergence`. [Task 1]
- `BFFuelBoundedMeets` has 23 `native_decide` axioms. Root verification: `LAKE_NO_EMIT=1 bash scripts/lake-build.sh` -> 8750 jobs/lint passed. [Task 1]

## Failures and how to do differently
- Per-module builds missed `const_one_bdd`; full root build caught it. Scan full namespace/reconcile cross-worktree prose. If Xcode license blocks make, invoke underlying scripts. [Task 1]

# Task Group: Claude Code environment maintenance and PhysProof Mac validation

scope: Reversible Claude cleanup and resource-safe sourcehut/Lean validation.
applies_to: cwd=/Users/m/projects/PhysProof-alpha; reuse_rule=versions, SHAs, generated reports need live verification.

## Task 1: Audit Claude Code and refresh sourcehut satellite, partial

### rollout_summary_files
- rollout_summaries/2026-09-20T02-28-36-GuVg-claude_code_doctor_cleanup_physproof.md (cwd=/Users/m/projects/PhysProof-alpha, rollout_path=/Users/m/.codex/sessions/2026/09/19/rollout-2026-09-19T20-28-36-01a0bca4-df41-7460-9911-e24e0eb20e06.jsonl, updated_at=2026-09-18T18:12:35+00:00, thread_id=01a0bca4-df41-7460-9911-e24e0eb20e06, cleanup verified)
- rollout_summaries/2026-09-20T02-28-36-yB0m-physproof_mac_satellite_source_refresh.md (cwd=/Users/m/projects/PhysProof-alpha, rollout_path=/Users/m/.codex/sessions/2026/09/19/rollout-2026-09-19T20-28-36-01a0bca4-df29-7f83-8b29-8d7b4dff161a.jsonl, updated_at=2026-09-20T01:43:00+00:00, thread_id=01a0bca4-df29-7f83-8b29-8d7b4dff161a, later build unverified)

### keywords
- disabledMcpServers, agentchattr, sourcehut, git rev-list --left-right --count, LEAN_NUM_THREADS=4, .last-build-output.exit

## Reusable knowledge
- Sourcehut parity is only `0 0` from fetch + `git rev-list --left-right --count main...sourcehut/main`; refetch before reporting. Mac build: `LEAN_NUM_THREADS=4 LAKE_NO_EMIT=1 bash scripts/lake-build.sh`; inspect output/exit file. [Task 1]
