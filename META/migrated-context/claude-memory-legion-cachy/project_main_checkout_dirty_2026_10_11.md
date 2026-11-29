---
name: main-checkout-dirty-2026-10-11
description: "2026-10-11 — main checkout carried 106 uncommitted entries from several seats; session 936 (Codex) unclosed; Codex NOT locked out (window reset early) and works in main with full access; .codex/config.toml holds a plaintext AXLE key (now gitignored + gitleaks rules since df34353c3); loop-start's first resume fails without a 937 capsule"
metadata:
  node_type: memory
  type: project
  originSessionId: e7f9b55b-6baa-4e54-a53d-3a269c072741
  modified: 2026-10-11T16:00:08.362Z
---

On 2026-10-11 a thread asked to run `make loop-start`. An attribution workflow traced every uncommitted entry in `/home/mischa/projects/PhysProof` (at cc33cded1), with an adversarial re-check of each group. The full report is `/mnt/project-files/main-checkout-uncommitted-2026-10-11.md`.

- **Codex lockout: CORRECTED.** Codex hit its usage limit 2026-10-10 13:37 MDT and the rollout then said resets_at 2026-10-16 11:14 MDT, but its weekly window was replaced early, from 2026-10-11T04:07:50Z (usage 0-1%). It answered Mischa from the main checkout at 2026-10-11 10:07 MDT (read-only that time). Every Codex thread and subagent starts with cwd = the live main checkout, danger-full-access, approval never; 57 of 70 October rollouts ran there, and 10-06..10-09 it committed, pushed and ran make deploy there. A stale `resets_at` in an old rollout is not current state: check the newest rollout's rate_limits before calling Codex unavailable.
- **Session 936 is unclosed.** A Codex-launched `session-loop.sh resume` opened it on 2026-10-09 17:45 MDT. `session-record.py check --session 936` fails with "conflicting claims or missing evidence". Since the lockout, events from Claude threads have been tagged 936.
- **Irreplaceable files.**
  - 16 untracked `research_notes/` + `reports/` files: Codex compassion research from 2026-10-09, thread 01a122d6. Local copies only. The lifecycle never stages them.
  - 9 untracked `JOURNAL/events/936/*.json` from Claude threads. The only other byte-exact copy is in the dirty `.session-continuity.json`, and every refresh rebuilds that file.
- **Never commit `.codex/config.toml`.** It holds the AXLE API key in plain text. The `.agents/skills/*` files, like that config, come from the Codex app's "import from Claude Code" sync. That sync re-creates them if they are deleted. Since df34353c3 (2026-10-11) `.codex/config.toml` is gitignored (.gitignore:49) and `.gitleaks.toml` has rules that flag the key; before that merge the scan had no rules.
- **Lifecycle facts.**
  - A cold start in main POSTs a live dashboard sync built from the dirty tree.
  - The first `session-loop.sh resume` stops at the continuity gate (end-session.sh:116-125) unless a session-937 journal and an authored capsule exist. `.session-loop-protocol.md` never asks for a capsule.
  - If the gate passes, `git_add_tracked` sweeps all dirty tracked files plus everything under `JOURNAL/` with no ownership check.
  - `compose-briefing.py` runs `backfill-compliance.py --apply` on every briefing. `refresh-dashboard-metrics.sh:120-123` calls that backfill a gated owner decision.

**Why:** these are cross-seat facts a cold session would otherwise rediscover at the cost of about 16 agents.
**How to apply:** before any lifecycle run or loop cycle in main, check `git status`/`git log` for changes you did not make and `ls -t ~/.codex/sessions/$(date +%Y/%m/%d)/` for live Codex rollouts; if Codex touched the checkout, stop and say so rather than sweeping its work. Also, re-run `git status --short --untracked-files=all` and compare it with the report. Commit the irreplaceable sets by explicit pathspec, crediting their authors. Never stage `.codex/`. Related: [[lifecycle_not_concurrent_safe]], [[codex_worktrees]].
