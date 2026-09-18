# META/claude-project — mirror of the claude.ai "PhysProof" Project

*Created 2026-09-18 in a Cowork session at Mischa's request.*

This directory is the repo-side copy of material that originates in the
claude.ai Project named **PhysProof** (the Project that Claude chats, the
desktop app on legion-cachy and the MacBook, and Cowork sessions all attach
to). The Project itself is cloud state; putting its durable output here means
it is versioned in git, carried in the Drive bundles, and present in any clone.

## What lives here

| File | Origin | Refreshed when |
|---|---|---|
| `PROJECT-INSTRUCTIONS.md` | The Project's custom-instructions text | whenever the instructions change in the app — paste the new text here too |
| `folder-analysis-YYYY-MM-DD.md` | Read-only survey of this repo done in a Cowork session | on request; each survey is a dated file, older ones stay |
| `README.md` (this file) | The sync contract | when the contract changes |

Anything else a Project session produces that is worth keeping (decision
records, audits, handoff prompts) goes here under a dated, descriptive name.

## The four surfaces and how they stay in step

```
repo (~/projects/PhysProof, legion-cachy)  ← source of truth
  ├─ git push ──────────────► LAN Forgejo (origin) · SourceHut mirror (main)
  ├─ backup-offsite.sh --full ► gdrive:PhysProof-Backup/repo/  (git bundles, all refs, last 4)
  ├─ backup-offsite.sh --light ► gdrive:PhysProof-Backup/{memory,plans}/
  └─ backup-offsite.sh --docs  ► gdrive:PhysProof-Backup/project-docs/
                                   ├─ CLAUDE.md AUTONOMY.md DIRECTIVES.md PROTOCOLS.md
                                   │  OPERATIONS.md ROADMAP.md README.md CONTRIBUTING.md
                                   ├─ docs/*.md
                                   └─ META/claude-project/*.md
                                          │
                                          ▼  (Project knowledge → "Sync from Google Drive")
                               claude.ai Project "PhysProof"
                                 ├─ knowledge: project-docs/ (live, via Drive sync)
                                 ├─ claude/…  (Claude-written deliverables)
                                 ├─ instructions (paste from PROJECT-INSTRUCTIONS.md)
                                 └─ memory (Project-scoped, cloud-side)
                                          │
                                          ▼  identical on every device
                               desktop app (legion-cachy) · MacBook app · phone · Cowork
```

- `--docs` runs inside every `--light` backup, so the session lifecycle and the
  daily `physproof-backup.timer` both refresh the Drive mirror. Run it by hand
  after editing any always-load doc if you want the Project current immediately:
  `bash scripts/backup-offsite.sh --docs`.
- The Drive mirror is a **flat copy**, not a git checkout — no history, no
  `.lake`, no state files. It exists only to feed the Project's knowledge.
- If the Project ever holds a manual `repo/…` snapshot of these docs (uploaded
  before the Drive sync was attached), delete that snapshot once the Drive
  sync is live so the two don't disagree.
- On another machine (the MacBook), the Project and Drive need nothing; a
  local clone follows SourceHut (`main`) or the LAN Forgejo. `make install-hooks`
  after any fresh clone, per `docs/DISASTER-RECOVERY.md`.

## What is deliberately not mirrored

`.env`, `.sorry-db` and the other state DBs, journals, heartbeats, Lean source.
The Project needs the contract docs, not the tree; everything else is reachable
through the repo itself.
