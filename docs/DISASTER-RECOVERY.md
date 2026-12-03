# Disaster Recovery

*Created 2026-06-10 (audit Phase 0); operational topology refreshed in session
914 on 2026-10-04. The comprehensive audit at
`META/comprehensive-audit-2026-06-10.md` described the Linux setup then:
`origin` pointed to Forgejo on the same machine and disk. That historical
finding does not describe this Mac's current remotes.*

On `/Users/m/projects/PhysProof-alpha`, `git remote -v` identifies both
`origin` and `sourcehut` as `git@git.sr.ht:~thisness-us/PhysProof-alpha`
for fetch and push. They name the **same off-machine repository**, not two
independent copies. The Zima/Proxmox homelab is decommissioned; it is not a
recovery target. Drive locations below are configured destinations: the
session-914 rclone probes and backup attempt returned Google Drive's
shared-client quota403, so they did not verify current Drive contents or
complete a new rclone backup. An additive connector snapshot was subsequently
uploaded and downloaded with an identical SHA256; see the verified snapshot
below. That fallback does not establish that rclone or a daily schedule works.

> **Seat note — Linux seat (added at the two-seat merge of 2026-10-05).** The
> two paragraphs above describe the Mac seat. On the Linux seat
> (`/home/mischa/projects/PhysProof`) `origin` is
> `git@forgejo:mischa/PhysProof.git`, a different remote from `sourcehut`, and
> it answered `git ls-remote` on 2026-10-05 with `main` at `fa82c1040`, the Linux
> seat's last push; `physproof-backup.timer` is an
> active systemd user timer there (nightly), so the "Historical Linux
> automation" wording below does not describe that machine. Whether the
> Zima/Proxmox homelab named above is decommissioned was not checked from the
> Linux seat. Since this merge the rewritten `scripts/backup-offsite.sh` runs on
> both seats: it requires an explicit plans manifest (`backup-plans.list`, see
> the restore steps below) and exits 1 before copying anything when the
> manifest is absent, which is the state of the Linux seat at the merge.

## What exists, where

| Asset | Primary | Copies | Mechanism |
|---|---|---|---|
| Git repo | working tree, this disk | SourceHut via `origin` / `sourcehut`; a successful full backup additionally produces an all-refs Drive bundle | Git push; `backup-offsite.sh --full` for bundles (Drive verification pending) |
| Project memory corpus (~/.claude/projects/KEY/memory) | this disk | configured Drive destination `memory/KEY`; current copy unverified | `backup-offsite.sh --light` (existing git history copied if present) |
| Project plans | dedicated directory or explicit selection from ~/.claude/plans | configured Drive destination `plans/KEY`; current copy unverified | `backup-offsite.sh --light` |
| State DBs (.sorry-db etc.) | working tree | in git history (committed every session) | session lifecycle |
| Dashboard data | Cloudflare KV | derived — regenerable from the repo | `push-dashboard.sh` |
| Secrets (.env) | this disk, 0600 | **none, deliberately** | recover by rotation (below) |
| Git hooks | `.githooks/` (tracked) | in git | `make install-hooks` after clone |
| Session transcripts (~/.claude/projects/...) | this disk | no backup provided by this script (457 MB was the June audit measurement) | — |
| Always-load docs + `META/claude-project/` | working tree (in git) | configured Drive destination `project-docs`, used by the claude.ai "PhysProof" Project; current contents unverified | `backup-offsite.sh --docs` (also inside `--light`); see `META/claude-project/README.md` |

## Backup operations

### Verified light snapshot — 2026-10-04

The private `PhysProof-Backup` folder contains
`physproof-s914-light-snapshot-20261004T182516Z.zip` (480,974 bytes), uploaded
with the connected Drive tool. A fresh raw download matched SHA256
`0259af277d1911e3cf1cc249c54a72a797db9de71f12bd1e18fa1bd848acb9d7`.
It contains 9 project memory files, 3 selected plans, 48 project documents,
and a manifest of source paths and per-file hashes. One plan is a recovered
copy, explicitly identified with its reconstruction provenance in the manifest.
Extract to a staging directory, verify the manifest, and choose destinations
deliberately. The archive preserves the project key under `memory/` and
`plans/`; it is not a Git bundle and does not cover session transcripts.

The namespaced rclone folders listed above were not updated by this fallback.

### Routine commands

- `bash scripts/backup-offsite.sh --light` — memory + plans + project docs → `gdrive:PhysProof-Backup`. Wired into the session lifecycle; successful transfer and remote readback are required before treating the backup as verified.
- `bash scripts/backup-offsite.sh --docs` — project docs only (CLAUDE/AUTONOMY/DIRECTIVES/PROTOCOLS/OPERATIONS/ROADMAP/README/CONTRIBUTING + `docs/*.md` + `META/claude-project/*.md`) → `gdrive:PhysProof-Backup/project-docs`. Added 2026-09-18; the claude.ai Project reads its knowledge from that folder.
- `bash scripts/backup-offsite.sh --full` — light + `git bundle --all` of the repo → `gdrive:PhysProof-Backup/repo` (keeps last 4).
- Historical Linux automation used `physproof-backup.timer`. On a Linux host,
  inspect it with `systemctl --user list-timers physproof-backup.timer` before
  relying on it. No daily timer has been verified on this Mac; the verified
  wiring is the session lifecycle. `--auto` attempts a full bundle when the
  last successful full-backup stamp is more than seven days old.

### Portable project sources (session 914)

The script resolves the main Git checkout even when invoked from a managed
worktree. `KEY` is that checkout's physical absolute path with each
non-ASCII-alphanumeric character replaced by `-`, matching the usual Claude
project directory. For `/Users/m/projects/PhysProof-alpha`, it is
`-Users-m-projects-PhysProof-alpha`. The Claude config root defaults to
`~/.claude`; `CLAUDE_CONFIG_DIR` overrides it.

- Memory defaults to `CONFIG/projects/KEY/memory`.
- Plans default to the main checkout's `.claude/plans` when that directory
  exists. Otherwise the source is `CONFIG/plans`, filtered by the required
  `CONFIG/projects/KEY/backup-plans.list`: one exact relative filename per
  line, including spaces when present. This explicit list prevents other
  projects' global plans from being uploaded. Empty lists, missing selected
  files, absolute paths, `..` components, and `.env`/`.git` entries fail.
- `PHYSPROOF_BACKUP_MEMORY_DIR` and `PHYSPROOF_BACKUP_PLANS_DIR` select
  explicit source directories. An explicit plans directory is treated as
  dedicated to this project; `PHYSPROOF_BACKUP_PLANS_FILES` can restrict it
  to a manifest. That variable also overrides the default global-plan list.
- `PHYSPROOF_BACKUP_REMOTE` overrides `gdrive:PhysProof-Backup` (a local
  directory is useful for an offline recovery test).
- `PHYSPROOF_BACKUP_PRIVATE_REMOTE` is where memory, plans and repo bundles
  go (default: `PHYSPROOF_BACKUP_REMOTE`). Point it at an rclone `crypt`
  remote that wraps a Drive folder, so Google holds only ciphertext (SEC-20,
  audit 2026-11):
  `rclone config create physproof-crypt crypt remote=gdrive:PhysProof-Crypt password=<obscured> password2=<obscured>`
  then `PHYSPROOF_BACKUP_PRIVATE_REMOTE=physproof-crypt:`. Keep the crypt
  passwords outside Drive (1Password); without them the backup cannot be
  read. Until the private remote is a crypt remote every run prints an
  `UNENCRYPTED` warning; `PHYSPROOF_BACKUP_REQUIRE_CRYPT=1` turns that into a
  failure before any transfer. Project docs always stay plaintext on
  `PHYSPROOF_BACKUP_REMOTE/project-docs`, where the claude.ai Project reads them.
  Copies made before the switch remain plaintext under
  `gdrive:PhysProof-Backup/{memory,plans,repo}`: delete them once a crypt
  backup has been verified.

All selected source directories and manifest entries are checked before any
transfer. Missing inputs fail visibly; `--docs` remains independent of memory
and plans. The backup reads sources without initializing, staging, or committing
their Git repositories. It excludes `.env*` files and temporary Git objects.

Light backups use `rclone copy`, preserving remote-only files. Memory and plans
are placed under `memory/KEY` and `plans/KEY`, so a new Mac checkout cannot
overwrite any older Linux corpus at the legacy folder roots. Existing files
within the same `KEY` are updated; this is a current copy, not versioned file
retention. Docs also retain remote-only files; remove obsolete published
knowledge copies only as an explicitly reviewed cleanup. Full bundles retain
their existing last-four retention policy.

Regression check: `python3 tests/test-backup-offsite.py` uses real Git and
rclone against isolated local directories, including paths with spaces,
managed worktrees, absent inputs, scoped plans, and remote-file preservation.

## Restore: laptop dies entirely

1. **Repo:** `git clone git@git.sr.ht:~thisness-us/PhysProof-alpha` restores
   the refs available on SourceHut. Verify required branches/tags rather than
   assuming every local ref was pushed. If a readable full Drive bundle is
   available, `rclone copy gdrive:PhysProof-Backup/repo/<newest>.bundle .`,
   clone it with `git clone physproof-<ts>.bundle PhysProof`, and verify it
   from the clone with `git -C PhysProof bundle verify /absolute/path/physproof-<ts>.bundle`.
   Set the new clone's `origin` to the SourceHut URL. Bundle availability and
   freshness must be checked; the session-914 rclone failure established neither.
2. **Hooks (silently lost on any re-clone):** `make install-hooks`
   (sets `core.hooksPath .githooks`). Without this, gitleaks, the
   bound-widening gate, and the sorry-db guard ALL silently vanish.
3. **Memory + plans:** after confirming a successful backup exists, choose
   the original checkout's `KEY`, not the new restore location's key. The
   configured Mac memory restore command is:
   `rclone copy gdrive:PhysProof-Backup/memory/-Users-m-projects-PhysProof-alpha "$HOME/.claude/projects/-Users-m-projects-PhysProof-alpha/memory"`.
   The corresponding plans destination is
   `gdrive:PhysProof-Backup/plans/-Users-m-projects-PhysProof-alpha`;
   restore them to a dedicated project directory or explicitly select their
   filenames in a new `backup-plans.list`. The historical Linux backup layout
   used the roots `gdrive:PhysProof-Backup/memory` and `.../plans`; do not combine
   those legacy roots recursively with a namespaced restore. Existing `.git`
   history, when present, can be checked with `git log`. When
   `PHYSPROOF_BACKUP_PRIVATE_REMOTE` is a crypt remote, recreate it first
   with the same passwords and read memory, plans and bundles through it
   (`physproof-crypt:memory/KEY`, `physproof-crypt:repo/<newest>.bundle`)
   instead of the `gdrive:` paths above.
4. **Secrets — rotate, do not restore:**
   - Cloudflare: create a new scoped API token (Workers Scripts:Edit + Workers KV Storage:Edit); revoke the old one in the dashboard. 1Password holds the account login.
   - Sync key (`X-Sync-Key`): generate a new value per writer, register it in the worker secret `SYNC_KEYS` (`wrangler secret put SYNC_KEYS`; format in `dashboard/README.md`) or, for the legacy single key, `wrangler secret put SYNC_KEY`, and set it in that writer's `.env`.
   - Recreate `.env` from `.env.example`; `chmod 600 .env`.
5. **Lean toolchain:** `lake exe cache get` before the first build (hours vs minutes).
6. **Lean-QuantumInfo:** no sibling checkout is needed. `lakefile.toml` requires the public compatibility fork `https://git.sr.ht/~thisness-us/Lean-QuantumInfo` at an exact revision (recorded in `lake-manifest.json`), and Lake fetches it into `.lake/packages/quantumInfo`.
7. **Daemons + worktree build cache:** `bash scripts/start-daemons.sh`; in a worker worktree without a `.lake`, `scripts/setup-worktree.sh` copies the main checkout's `.lake` (copy-on-write where the filesystem supports it) and refuses a symlinked `.lake`. No quantumInfo symlink is involved.

## Restore: single corrupted state DB

`.sorry-db` and siblings are committed every session — `git log --oneline -- .sorry-db` and `git checkout <good-commit> -- .sorry-db`. The scanner refuses to run against an unparseable DB (audit fix) instead of wiping it; `.sorry-db.bak` is only trusted if the main file parsed when it was written.

## Known gaps (accepted or open)

- Session transcripts are not covered by this backup; the June audit accepted
  that risk. Its 457 MB figure was a measurement then, not a current size.
- Other repositories are outside this plan.
- `origin` and `sourcehut` provide one remote copy. SourceHut's mirror helper
  publishes `main`; full bundles are intended to preserve all local refs,
  but their current Drive availability and freshness remain unverified.
- The session-914 default plan manifest names a source file that disappeared
  during investigation. Preflight correctly rejects that manifest. A recovered
  copy with provenance was staged separately for review; restoring it or
  changing the intended selection requires an explicit decision.
