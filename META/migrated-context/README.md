# Migrated Multi-Agent Context Archive (`META/migrated-context/`)

*Assembled 2026-11-28 during the SourceHut (`~thisness-us/PhysProof-alpha`) → GitHub (`mischa-thisness/PhysProof`) migration.*

This directory preserves the complete, deduplicated, secret-scrubbed operational memory, session digests, plans, audits, and research annotations recovered from Mischa's offline Samsung drive (`F:\`), `legion-cachy` backups, pre-wipe MacBook (`book`) archives, and `m-book` exports — bringing **Claude (Claude Fable)**, **Astra (GPT-6 Astra / Codex)**, **Gemini (Argon / Antigravity / AI Studio)**, **Muse**, and **Hypothesis (`phys.is.thisness.us`)** context into the repository itself so future sessions on any machine start with the full institutional memory.

Start with **[SYNTHESIS.md](SYNTHESIS.md)** for a distilled executive onboarding brief across all seats, invariants, and open principal decisions.

---

## Directory Inventory

| Directory | Source Provenance | Contents | Files |
|---|---|---|---:|
| [`claude-memory-legion-cachy/`](claude-memory-legion-cachy/) | `F:\PhysProof-Backup\memory\` + `drive-mirror-unsynced\PhysProof-Backup\memory\` (2026-04 to 2026-11-18) | Deduplicated Claude Code auto-memory corpus from `legion-cachy` (`MEMORY.md`, `user_profile.md`, `feedback_*.md`, `project_*.md`, `reference_*.md`). | 325 |
| [`claude-memory-mac-satellite/`](claude-memory-mac-satellite/) | `F:\Backups\2026-11-18_mac-pre-wipe-backup\archives\claude-home.tar.gz` | Mac satellite Claude Code memories (`PhysProof-alpha/`, `PhysProof-legacy/`, and PhysProof-relevant `shared/` notes on sync architecture, deploy, gotchas, and s954 parallel programmes). | 18 |
| [`claude-project-context/`](claude-project-context/) | `F:\PhysProof — Claude Project Context\*.docx` + `m-book:/Users/mischa/Documents/mischa-claude-memory-export.md` | Markdown conversions of the 5 claude.ai/Cowork Project knowledge docs (Orientation, Cowork Project Instructions, Instruction-File Map, Honest-Count Framework, Working Agreement) + PhysProof-scoped extract from Mischa's `thisness` claude.ai account export (2026-11-21). | 6 |
| [`claude-plans/`](claude-plans/) | `F:\PhysProof-Backup\plans\` + `physproof-s914-light-snapshot-20261004T182516Z.zip` | Lean cylindrical measure skeletons (`cylindrical-*.lean`) and Mac s914 P-vs-NP / ingestion plans. | 6 |
| [`astra-codex/`](astra-codex/) | `F:\Backups\2026-11-18_mac-pre-wipe-backup\archives\codex.tar.gz` | GPT-6 Astra / Codex PhysProof-scoped memories (`MEMORY.md`, `memory_summary.md`, `raw_memories.md`), 8 PhysProof rollout summaries (Sept–Oct 2026), and readable Markdown digests of 3 Astra/Codex JSONL sessions. | 14 |
| [`gemini-antigravity/`](gemini-antigravity/) | `F:\Backups\2026-11-18_mac-pre-wipe-backup\archives\gemini.tar.gz` + installed `physproof-lean` plugin | Antigravity IDE PhysProof brain artifacts (`repo_summary.md`, `implementation_plan.md`, `task.md`), readable digests of March 31 Gemini CLI sessions, and the Antigravity `lean-epistemic-auditor` / `/lean-audit` specification. | 9 |
| [`google-ai-studio/`](google-ai-studio/) | `F:\Google AI Studio\` (March–April 2026) | Clean Markdown renders of 5 foundational physics/PhysProof AI Studio sessions (*PhysProof: A Critical Analysis*, *DRAM Hacking*, *Pointer States*, *Constructive Proofs*, *Time Symmetry*) plus early milestone logs (`FUN-100` through `DEEP-400`) and historical `CLAUDE.md`/`README.md` snapshots. | 11 |
| [`muse/`](muse/) | `F:\Muse\chats\physproof.md` + `F:\Muse\workspace\goals\physproof-verification-on-mac\` | Full 30-message independent critical audit of `PhysProof-alpha` and its Yang–Mills claim (2026-10-12) plus Mac verification goal. | 2 |
| [`work-summaries/`](work-summaries/) | `F:\Work Summaries\2026-11-{04,07,09} Work Summary.docx` | Strictly PhysProof-scoped lines extracted from Mischa's daily work summaries (Nov 4, 7, 9, 2026). | 3 |
| [`hypothesis-phys-is-thisness-us/`](hypothesis-phys-is-thisness-us/) | `m-book:/Users/mischa/Documents/hypothesis-export-phys.is.thisness.us-2026-11-24/` | Complete export of 248 curated Hypothesis annotations across 59 pages (`physproof.thisness.us`, `arxiv.org`, `docdrop.org`, `git.sr.ht`, March–October 2026), including principal directives and cross-seat notes. | 3 |
| [`worktree-rescue/`](worktree-rescue/) | `F:\Backups\2026-11-18_mac-pre-wipe-backup\archives\worktree-rescue.tar.gz` | 4 uncommitted Mac worktree patch sets (`claude-s954-D1` + `_seat_role.sh`, `codex-assumption-visibility`, `codex-borel-sharp-bound`, `codex-borel-symbol-linearity`) preserved verbatim for inspection before any manual merge. | 13 |

---

## Hygiene & Epistemic Boundaries

1. **Historical context, not live build evidence.** Files in this directory are dated historical memories, conversations, audits, and rescued patches. Per `AGENTS.md` and `docs/REPRODUCIBILITY.md`, live counts and theorem status come strictly from the current Lean source, `.sorry-db`, `.governance-state.json`, and kernel-checked `lake build` receipts.
2. **Scrubbing & scope filtering.** Unrelated personal, administrative, and non-PhysProof items (e.g., Vallecitos facilities/HR, KT-Kitchen, Signal/SMS personal tooling) were omitted; operational 1Password item IDs, Cloudflare account/token/KV hex identifiers, `op://` URIs, and Tailscale IPs were replaced with `[REDACTED-*]` placeholders.
3. **Git archive tags for unmerged branches.** In addition to these text artifacts, 43 unmerged `legion-cachy` branches from `physproof-20261118-180106.bundle` are preserved under `refs/tags/archive/legion-cachy-2026-11-18/*`, and 5 unique Mac checkout branches from `projects.tar.gz` are preserved under `refs/tags/archive/mac-2026-11-19/*`.
