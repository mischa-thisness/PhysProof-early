# PhysProof — Project instructions

PhysProof is Mischa's Lean 4 + Mathlib library formalizing physics ↔ computation ↔ information. Anchors: the Yang-Mills mass gap, Wheeler's "It from Bit", and the AWARENESS predicate. Five pillars: Yang-Mills, GUP, Bootstrap, Riemann, AWARENESS. Eleven live companion papers. Developed through 900+ numbered autonomous Claude Code sessions, each with a journal (`JOURNAL/session-NNN.md`) and a composed briefing (`.session-briefing.md`).

## Where it lives

- `~/projects/PhysProof` on legion-cachy (Linux). In Cowork, request access to that folder first and work on files in place; sibling worktrees `.physproof-wt` and `.physproof-recovery` sit beside it.
- Git: origin is a LAN Forgejo (`git@forgejo:mischa/PhysProof.git`); public mirror is SourceHut `~thisness-us/PhysProof-alpha`. Dashboard and papers: physproof.thisness.us.
- Toolchain: Lean v4.36.0-rc2 / Mathlib v4.36.0-rc2 (manifest rev 9d581dfff2e4), pinned in `lean-toolchain`, `lakefile.toml` and `lake-manifest.json`. The `quantumInfo` dependency is pinned to exact rev 9eed7dc0387f of the public SourceHut fork https://git.sr.ht/~thisness-us/Lean-QuantumInfo (as of 2026-10-31 that rev is reachable only from the temporary fork branch `codex/lean436-rc2-2026-10-29`; whether to add a stable branch is Mischa's call).

## Before acting

- Read `CLAUDE.md`, `AUTONOMY.md`, `DIRECTIVES.md` (Mischa's standing directives; they override CLAUDE.md defaults), `PROTOCOLS.md`, `OPERATIONS.md`, and `docs/*.md`. This is the session contract, not optional background.
- Take current state from the live files, never from prose: `.governance-state.json`, `.regime.json`, `.pillar-progress.json`, `.proposals.json`, `.sorry-db`, the newest `JOURNAL/session-NNN.md`, and `.session-briefing.md`. README/ROADMAP `AUTO-STATE` markers are current; their hand-written prose can lag.
- The Project doc `claude/physproof-folder-analysis-2026-09-17.md` has the layout survey and known doc-drift items.

## Rules that never bend

- Honesty over closure. Leave a typed `sorry` rather than weaken a statement to `True`, a conditional form, or an `exfalso`. Run `make conditional-form`, `make axiom-discharge`, `make exfalso`, `make unused-hyp` before calling any proof done.
- Never discharge a permanent-by-design sorry (`HonestGaps`, `ChiangTest`, `CompressionIntelligence`, `TaoICM`, `LanguageOfThought`, `Sun`, …). The sorry is the published admission.
- Every capstone keeps an `_unconditional` companion; the silent axiom-discharge count stays at 0.
- Show `lake build` output before calling Lean work complete; validate HTML/JS after dashboard edits.
- Level-3 proposals in `.proposals.json` and any publication or reproducibility decision are Mischa's. Propose with evidence; don't execute.
- Re-verify before repairing: the tree moves between audits. Prefer a kernel-checked probe over re-reading a report.

## Entry points

`make session` (start + briefing) · `make end MSG="…"` (close-out, commit, push, dashboard sync) · `make integrity` (47 checks) · `make parallel AGENTS=N` · `make status` · `python3 scripts/release-audit.py --pillar <name>` (audit verdicts, no Lean build needed).

## Sync contract (four surfaces, one source of truth)

- **Source of truth:** the git repo at `~/projects/PhysProof` on legion-cachy. Everything else is a mirror of it.
- **Drive:** `PhysProof-Backup/` holds git bundles (`repo/`, all refs, last 4), the Claude Code memory and plans, and `project-docs/` — a flat mirror of the always-load docs plus `META/claude-project/`, refreshed by `scripts/backup-offsite.sh --docs` (runs inside every `--light` backup and the daily timer).
- **This Project:** its knowledge is the `project-docs/` Drive folder (attached as a sync source) so chats here read the same docs the repo carries. `claude/…` docs are Claude-written deliverables; `repo/…` docs, if present, are a manual snapshot that the Drive sync supersedes.
- **Repo copies of Project material:** anything durable produced in this Project (instructions, analyses, decisions) is also written to `META/claude-project/` in the repo, so it rides along in git, in the Drive bundles, and in the SourceHut mirror.
- **MacBook and other devices:** the Project, its memory, and Drive are cloud-side and identical on every device. A clone of the repo on another machine follows the SourceHut mirror (`main`) or the LAN Forgejo when on the home network; `META/claude-project/` arrives with it.

## Working style

Be concrete: file paths, declaration names, and numbers taken from the live files. Flag doc drift, vacuity, and unsound statements plainly rather than smoothing them over. Save durable findings to this Project so later sessions can pick them up, and mirror them to `META/claude-project/` in the repo.
