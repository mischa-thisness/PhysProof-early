thread_id: 01a0bca4-df29-7f83-8b29-8d7b4dff161a
updated_at: 2026-09-20T01:43:00+00:00
rollout_path: /Users/m/.codex/sessions/2026/09/19/rollout-2026-09-19T20-28-36-01a0bca4-df29-7f83-8b29-8d7b4dff161a.jsonl
cwd: /Users/m/projects/PhysProof-alpha

# PhysProof Mac satellite refreshed from sourcehut, with build and audit findings

Rollout context: In `/Users/m/projects/PhysProof-alpha`, the user asked to “update project from source.” The assistant interpreted this as synchronizing the Mac satellite clone from the sourcehut mirror used by legion-cachy.

## Task 1: Synchronize the Mac clone from sourcehut

Outcome: success

Preference signals:
- The user later asked “what are you actually doing? what does update project from source mean to you?” -> future agents should state the interpretation and intended side effects before performing a broad sync.

Key steps:
- Fetched `sourcehut/main`, discovered local `main` was 0 ahead / 153 behind, and fast-forwarded `392f8df2f` to `7510fc235`.
- Preserved dirty runtime telemetry in a stash rather than discarding it; reverted daemon-generated residue after the build.
- Removed a stale `.git/index.lock` only after confirming no git process was running.
- Refreshed `origin/main` and later detected another 5-commit upstream advance, then fast-forwarded again to `9749b2d2c`.
- Final refs were aligned at `9749b2d2c` for `main`, `origin/main`, and `sourcehut/main` at the time of the second sync.

Failures and how to do differently:
- Initial stash/merge failed because of a stale `.git/index.lock`; check for active git processes before removing it.
- Parallel git operations can race on the index lock; avoid concurrent index-writing/read-heavy git commands in one turn.
- The mirror moved again while the rollout was active; always fetch and check `git rev-list --left-right --count main...sourcehut/main` immediately before declaring the clone current.

Reusable knowledge:
- Mac satellite sync uses the `sourcehut` remote, not direct legion access.
- The Mac’s sessions 902–905 were renamed `902m`–`905m` after the seat merge; unsuffixed session numbers belong to legion.
- The standing parity check is `git fetch sourcehut && git rev-list --left-right --count main...sourcehut/main`, expected to be `0 0` before sessions or deploys.

References:
- Initial sync: `392f8df2f -> 7510fc235`, 153 commits.
- Second sync: `7510fc235 -> 9749b2d2c`, 5 commits; added `PhysProof/Analysis/UnboundedOperator/BorelGradeCalculus.lean` (938 lines).
- Remote parity command: `git rev-list --left-right --count main...sourcehut/main`.

## Task 2: Validate the synchronized Lean project

Outcome: partial

Key steps:
- The full s906 build succeeded with `LEAN_NUM_THREADS=4 LAKE_NO_EMIT=1 bash scripts/lake-build.sh`: 8,754 jobs, 0 errors, 12,714 declarations checked, exit sidecar `0`.
- The uncapped first build was killed after severe swap pressure: Lake spawned roughly 9–10 Lean processes, each around 1.7–2.3 GB, on an 18 GB Mac.
- A capped incremental s907 build was launched with `LEAN_NUM_THREADS=4`; the task notification reported completion, but the final output was not read before the rollout ended.

Failures and how to do differently:
- Lake 5.0.0 does not accept `-j` or `--jobs`; use `LEAN_NUM_THREADS=4` to limit compiler fan-out.
- Do not treat a successful wrapper notification as verified until reading its output and checking `.last-build-output.exit`.

Reusable knowledge:
- Safe Mac build recipe: `LEAN_NUM_THREADS=4 LAKE_NO_EMIT=1 bash scripts/lake-build.sh`.
- `make` is unusable on this Mac because of the Xcode license prompt; invoke underlying scripts directly.

References:
- Successful s906 evidence: `Build completed successfully (8754 jobs).`, `errors: 0`, `.last-build-output.exit = 0`.
- Build marker: `.build-clean-stamp`.

## Task 3: Audit upstream changes for Mac-specific effects

Outcome: partial

Key steps:
- Six read-only audit lenses examined the 153-commit delta. 111 verifier votes over 23 actionable findings produced 21 confirmed findings and 2 refuted/stale premises; the completeness critic failed due to the spend limit.
- Durable findings were recorded in the PhysProof memory files.

Reusable knowledge:
- Fresh checkout mtimes make the new census freshness checks report STALE on Mac. Running warrant/axiom census tools can rewrite tracked `.warrant-empty-report.json` and `.axiom-closure-census.json`; restore them before committing unless intentionally updating them.
- `make genuine-closure-check` is another path that can re-key the tracked census; self-tests are fixture-only and safe.
- The docs contract is live-globbed: four root manuals plus every top-level `docs/*.md`. The untracked `docs/COWORK-PROJECT-INSTRUCTIONS.md` raises the local contract count from 40 to 41.
- `scripts/backup-offsite.sh` should not be run from the Mac; its light mode assumes legion’s memory path, while docs mode can sync local docs to the shared Drive project-docs folder.
- macOS does not support the GNU `date -d` path used for emit queue’s 24-hour horizon; bounded flush limits still work.

Failures and how to do differently:
- The first audit workflow passed promises instead of thunks to `parallel`; fix with `parallel(items.map(x => () => task(x)))`.
- The critic and some verification attempts were lost to the monthly spend limit, so audit completeness remains unverified.

References:
- Audit range: `392f8df2f..7510fc235`.
- Updated memory files: `physproof-sync-architecture.md`, `mac-satellite-session-gotchas.md`, `mac-satellite-deploy.md`, `p-vs-np-paper-followups.md`, and `MEMORY.md`.

Untracked items remained intentionally untouched: `.agents/`, `.codex/`, `AGENTS.md`, `.build-deploy-report.md`, and `docs/COWORK-PROJECT-INSTRUCTIONS.md`.
