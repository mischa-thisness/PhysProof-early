---
name: project_audit_2026_06_10
description: "Comprehensive audit (s647) — 91 confirmed findings, P0-P2 executed; what changed, what remains, new invariants to respect"
metadata: 
  node_type: memory
  type: project
  originSessionId: d8ce231c-dfee-428c-8854-6db2986c9601
---

**2026-06-10/11 comprehensive audit + remediation.** Report:
`META/comprehensive-audit-2026-06-10.md` (+ findings JSON). 177-agent
audit → 91 confirmed findings (5 high); 15-agent fix fleet executed
Phases 0–2 + quick wins; commit `9c460437` (52 files) + Phase 0 commits.

**New invariants (do not regress):**
- `sorry-scan.sh`: disappeared files → status `orphaned`, NEVER `done`;
  corrupt DB = loud exit 1 (no silent wipe); count-floor guard
  (`SORRY_SCAN_ALLOW_DONE_DROP=1` override); flock on `.sorry-db.lock`.
- `lake-build.sh`: flock timeout exits **75** (never builds unlocked);
  real exit codes in `.last-build-output.exit` sidecar.
- `end-session.sh`: s575 staged-index guard auto-unstages foreign
  entries (`ALLOW_PRESTAGED_COMMIT=1` to keep pre-staged work — pre-stage
  + that var replaces the old "git add then make end" flow); runs
  `tests/test_paradigm_data.py` as a core step; offsite light backup on close.
- Hooks live in tracked `.githooks/` (`core.hooksPath`); `make install-hooks`
  after any re-clone — `.git/hooks` is no longer the source of truth.
- Deploy: scoped CF token (keyring `cf_api_token`, Bearer) — the Global
  API Key is OUT of the keyring (1Password only). Token id d9ac422f…,
  Workers Scripts Write + Workers KV Storage Write, account-scoped.
  Deploy now exits non-zero on post-deploy verification failure and
  probes 4 API routes (Layer 4). Paper bundles auto-regenerate in deploy.
- `emit.sh` limits lines carry `ts:EPOCH` (appended field); budget-guard
  uses it for exact staleness. activity.log appends/rotation share
  `.activity-log.lock` flock.
- Offsite backup: `scripts/backup-offsite.sh` (gdrive bundles all-refs,
  memory+plans sync); daily systemd user timer `physproof-backup.timer`;
  memory/ and ~/.claude/plans are now git repos. `sync-sourcehut.sh`
  refuses mirror rewinds (`FORCE_MIRROR=1` override).
- MathJax pinned 3.2.2 + SRI in all Papers/*/index.html — editing a paper
  header must preserve the integrity attribute; bundles regenerate via deploy.

**Gotchas learned during execution:**
- `git commit -- <pathspec>` commits the WORKTREE state of those paths,
  silently undoing a prior `git rm --cached` — stage-then-verify
  `git diff --cached --name-status` before committing untracking changes.
- A persisted `cd dashboard` made an append land in `dashboard/.gitignore`
  instead of root — use absolute paths in compound commands.
- Workflow rate-limit deaths: findings with zero collected verifier
  votes must be re-queued as "unverified", never counted as rejected.

**Open items (audit backlog, roughly by value):**
- [Mischa] Rotate the Global API Key itself (CF dashboard; keyring copy
  already cleared). [Mischa] git-filter-repo history purge (~240 MB:
  2 workerd binaries + re-committed logs) — needs both-remote re-clone.
  [Mischa] Pin/vendor `../Lean-QuantumInfo` (fresh clone cannot build);
  commit its dirty SteinsLemma.lean. [Mischa] CC0 vs 40 Apache-header
  files contradiction (NOTICE.md documents it). [Mischa] 5.2 GB
  `dashboard/.planning/physproof-studio` delete/relocate.
- Audit the 24 historical `done` entries with missing files (scan warns
  every run; includes haags_theorem, confinement_implies_mass_gap).
- Phase 3 leftovers: paper HTML → KV (bundle 4.15 MB), telemetry POST
  batching. Phase 5: wire remaining orphaned tests, sourcehut .builds CI,
  golden-corpus test for sorry-db writers. `budget-capsule.py` limits
  regex never matched real lines (pre-existing dead code). `lake exe
  cache get` automation on toolchain bumps. update-sorry.py/attempt-log.py
  still unlocked writers (sorry-scan is locked).
