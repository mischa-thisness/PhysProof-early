# Disaster Recovery

*Created 2026-06-10 (audit Phase 0). The 2026-06-10 comprehensive audit
(`META/comprehensive-audit-2026-06-10.md`) found that the project's
durability story was weaker than its vocabulary: `origin` is a Forgejo
instance on **this same machine and disk** (`~/.ssh/config: Host forgejo →
HostName localhost`), so "pushed to origin" was never an off-machine
guarantee. This document records what actually protects the corpus and
how to rebuild a working setup from each surviving piece.*

## What exists, where

| Asset | Primary | Copies | Mechanism |
|---|---|---|---|
| Git repo (all refs) | working tree, this disk | local Forgejo (same disk!), sourcehut (`main` only), **gdrive bundles (all refs)** | `scripts/backup-offsite.sh` + daily systemd user timer |
| Memory corpus (~/.claude/.../memory) | this disk | **git-versioned since 2026-06-10** + gdrive sync | `backup-offsite.sh --light` |
| Plan files (~/.claude/plans) | this disk | git-versioned + gdrive sync | `backup-offsite.sh --light` |
| State DBs (.sorry-db etc.) | working tree | in git history (committed every session) | session lifecycle |
| Dashboard data | Cloudflare KV | derived — regenerable from the repo | `push-dashboard.sh` |
| Secrets (.env) | this disk, 0600 | **none, deliberately** | recover by rotation (below) |
| Git hooks | `.githooks/` (tracked) | in git | `make install-hooks` after clone |
| Session transcripts (~/.claude/projects/...) | this disk | none (457 MB; accepted risk, see audit) | — |
| Always-load docs + `META/claude-project/` | working tree (in git) | `gdrive:PhysProof-Backup/project-docs` (flat mirror, ~1 MB) → synced into the claude.ai "PhysProof" Project's knowledge | `backup-offsite.sh --docs` (also runs inside `--light`); see `META/claude-project/README.md` |

## Backup operations

- `bash scripts/backup-offsite.sh --light` — memory + plans + project docs → `gdrive:PhysProof-Backup` (~2 MB, seconds). Wired into the session lifecycle.
- `bash scripts/backup-offsite.sh --docs` — project docs only (CLAUDE/AUTONOMY/DIRECTIVES/PROTOCOLS/OPERATIONS/ROADMAP/README/CONTRIBUTING + `docs/*.md` + `META/claude-project/*.md`) → `gdrive:PhysProof-Backup/project-docs`. Added 2026-09-18; the claude.ai Project reads its knowledge from that folder.
- `bash scripts/backup-offsite.sh --full` — light + `git bundle --all` of the repo → `gdrive:PhysProof-Backup/repo` (keeps last 4).
- `systemctl --user list-timers physproof-backup.timer` — daily timer, full bundle auto-throttled to weekly. `Persistent=true`, so missed runs fire at next boot.
- The zimaboard Forgejo (`forgejo-zima`, 192.168.8.126) was **unreachable** on 2026-06-10. If it returns: `git remote add zima git@forgejo-zima:mischa/PhysProof.git` and add it to the publish path for a second live git remote.

## Restore: laptop dies entirely

1. **Repo:** `rclone copy gdrive:PhysProof-Backup/repo/<newest>.bundle .`
   then `git clone physproof-<ts>.bundle PhysProof && cd PhysProof && git remote set-url origin <new-remote>`.
   (Or clone from sourcehut: `git clone git@git.sr.ht:~thisness-us/PhysProof-alpha` — `main` only.)
2. **Hooks (silently lost on any re-clone):** `make install-hooks`
   (sets `core.hooksPath .githooks`). Without this, gitleaks, the
   bound-widening gate, and the sorry-db guard ALL silently vanish.
3. **Memory + plans:** `rclone copy gdrive:PhysProof-Backup/memory ~/.claude/projects/-home-mischa-projects-PhysProof/memory` (same for plans). They are git repos; `git log` confirms integrity.
4. **Secrets — rotate, do not restore:**
   - Cloudflare: create a new scoped API token (Workers Scripts:Edit + Workers KV Storage:Edit); revoke the old one in the dashboard. 1Password holds the account login.
   - Home Assistant: issue a new long-lived token from the HA profile page.
   - Sync key (`X-Sync-Key`): generate a new value, set it as the worker secret (`wrangler secret put SYNC_KEY`) and in `.env`.
   - Recreate `.env` from `.env.example`; `chmod 600 .env`.
5. **Lean toolchain:** `lake exe cache get` before the first build (hours vs minutes).
6. **Lean-QuantumInfo sibling:** clone it next to PhysProof (`../Lean-QuantumInfo`) — the lakefile requires it by path (see audit finding on pinning).
7. **Daemons + worktree symlink:** `bash scripts/start-daemons.sh`; the worktree quantumInfo symlink is recreated by `setup-worktree.sh`.

## Restore: single corrupted state DB

`.sorry-db` and siblings are committed every session — `git log --oneline -- .sorry-db` and `git checkout <good-commit> -- .sorry-db`. The scanner refuses to run against an unparseable DB (audit fix) instead of wiping it; `.sorry-db.bak` is only trusted if the main file parsed when it was written.

## Known gaps (accepted or open)

- Session transcripts (457 MB) are single-copy. Accepted for now; revisit if they become load-bearing.
- The local Forgejo's other repos are not covered by this plan.
- sourcehut mirrors `main` only; the gdrive bundle carries all refs and is the authoritative DR copy.
- No system-level snapshots (`snapper`) yet — requires root; candidate follow-up.
