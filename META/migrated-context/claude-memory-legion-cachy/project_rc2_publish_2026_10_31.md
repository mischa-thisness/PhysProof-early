---
name: rc2-publish-2026-10-31
description: "**2026-10-31** — RC2 f3f5a99 PUBLISHED by the Claude publish thread: SourceHut verified, main .lake swapped to the verified clean-clone build (old kept as *.v430-2026-10-31), make deploy exit 0 at 21:47Z (atlas 770,304 B, freshness 28 OK); doc fixes submitted 2cb56d213 and merged by the integrator thread; search index NOT refreshed (27.8 MB > 24 MiB cap)"
metadata:
  node_type: memory
  type: project
  originSessionId: 23eed475-b3d7-46cb-898b-14e9ace872e0
  modified: 2026-10-31T17:29:47.618Z
---

Mischa's "do all of this" (17:20Z 2026-10-31, relayed by coordinator) authorized: clean public build, ff main,
rebuild, SourceHut push, `make deploy`, version-doc fixes; Codex owns its registry tasks and the QuantumInfo pin.

State found 17:20Z: main checkout = origin/main = f3f5a99fc4a8 (Gemini ff'd it 17:08Z); SourceHut main 52e2b955;
live dashboard 52e2b955 (synced 10-28); main .lake still v4.30 (mathlib 0c154d67). The 13 lean436-rc2-* prep tasks
were ALREADY integrated by Gemini (17:08Z, 97 closures). Still open: 36 `active` Oct-23/24 lean436-* Codex claims
(33 on codex/handoff/upgrade/lean436-combined-2026-10-23) + 5 `submitted` (lean436-qi-extras/-limsupinf/-relative,
lean436-quantuminfo-2026-10-23, lean436-neural-handoff-tool-2026-10-29).
- QuantumInfo fork IS public: https://git.sr.ht/~thisness-us/Lean-QuantumInfo, 9eed7dc0 reachable only from
  temporary branch codex/lean436-rc2-2026-10-29 (old pin on physproof-lean-4.30). Project instructions' "Forgejo
  LAN-only fork" line is stale.
- Codex deleted its mailbox heartbeat automation (coordinate-physproof-upgrade-agents) at 17:17Z, so mailbox mail
  to Codex waits for a Codex turn.
- Mailbox msgs sent (sender claude): codex 0d9bf243 (intent + stale claims + stable branch), gemini 58592d5b.
- Registry: claimed claude-rc2-version-docs-2026-10-31 (docs/MATHLIB-BLOCKERS-REPORT.md,
  META/claude-project/PROJECT-INSTRUCTIONS.md, META/claude-rc2-publish-2026-10-31) in worktree
  .claude/worktrees/admiring-torvalds-b86a44, token in ~/.local/state/physproof-claims/. README.md (says v4.36.0-rc1,
  wrong) and docs/GOTCHAS.md are blocked by stale Codex claims lean436-active-version-notes / -docs-followup.
- Clean verify: ~/projects/PhysProof-scratch/rc2-public-verify-2026-10-31/ (run-verify.sh, run-verify.log,
  verification-f3f5a99fc4a8/receipt.json). Bulk clone from SourceHut + 184 RC2 commits fetched from local by SHA.
- Disk: /home 95% used, ~54 GB free at start.

**Why:** a later thread would otherwise redo the registry/mailbox survey or re-claim. **How to apply:** check the
receipt and registry before repeating; related [[lean436-rc2-e8-seat]], [[agent-mailbox-2026-10-31]],
[[integration-2026-10-23]].

**Outcome 21:50Z.** SourceHut main = f3f5a99 (anon ls-remote 21:21Z). Main .lake: build/packages/config moved to
`.lake/*.v430-2026-10-31` (~16 GB, deletion = Mischa's call) and replaced by reflink copies of the clean clone's
.lake; wrapper build 20,407 jobs exit 0 (replay). `make deploy` 21:24:54–21:47:07Z exit 0, Layers 1-5 green, atlas
6666f6655a03 770,304 B (< 786,432), freshness full tier 28 OK; live /api/history+state = f3f5a99fc, build clean.
Pre-deploy snapshot: ~/projects/PhysProof-scratch/rc2-publish-2026-10-31/pre-deploy-snapshot-20261031T212243Z.
- Clean public clone (receipt sha 4bf7d85f…, passed=false): build exit 0, but integrity (omnibus 1-line stale; 2 new
  Axioms.MathLibDebt->Analysis upward imports; 57 vs 50 `import Mathlib`), dashboard-build (materials-technology
  bound to commit 18a794490, which no ref contains, so PUBLIC CLONES CANNOT BUILD THE DASHBOARD), glossary-test
  (new-module-review debt), smoke (follows) fail. ScanChecks leaf took 5114 s from source.
- Docs submitted at 2cb56d213 (claude-rc2-version-docs-2026-10-31 and -b); integrator thread "Land waiting branches
  and deploy" (worktree angry-moser-82aa72, branch claude/integrate-2026-10-31) merged it as 934963af8 and owns main
  now, with the 1 MiB atlas budget Mischa approved 21:17Z.
- build-search-index.py refused: 27,808,370 B > 25,165,824 B; live index unchanged (sharded index on the Oct-25
  branch should fix).
- Codex: independent cold build of f3f5a99 PASSED (20,407 jobs, 8,923 s); final statement-preservation verdict
  pending a rebuilt 52e baseline. Codex will NOT move the QuantumInfo pin (Mischa told it not to); recommends
  physproof-lean-4.36 at 9eed7dc0. Off-LAN QI fetch unverified by anyone.
- Mailbox "claude" route still points at the retired E8 session; peers' mail to claude is not hook-delivered.
- Two stale 4.30 checkouts symlink main's .lake/packages (worktree distracted-raman-12109e, ~/projects/.physproof-merge-s913).
- claude.ai Project instructions still say 4.30.0-rc1; replacement text is in META/claude-project/PROJECT-INSTRUCTIONS.md:9 (in 2cb56d213).

**22:30Z.** Integrator thread deployed main 8662eb646 (includes my docs 2cb56d213; freshness 28 OK). Mischa approved
(a) stable QuantumInfo branch `physproof-lean-4.36` at 9eed7dc0 on the SourceHut fork and (b) deleting
`.lake/{build,packages,config}.v430-2026-10-31` (~15.7 GB, no users found). The auto-mode classifier denied BOTH for
this thread ("Create Public Surface", "Irreversible Local Destruction"), even after Mischa's chat go-ahead, and it
also denied a post_message that contained a pasteable rm command. Commands were handed to Mischa. After the branch
exists: update META/claude-project/PROJECT-INSTRUCTIONS.md:9 (it says the rev is reachable only from the temporary
codex/ branch) and hand that commit to the integrator. The pin is exact-SHA, so lakefile.toml and the manifest need no
change. The LAN Forgejo QI fork has neither branch.

**23:05Z.** Mischa pushed `physproof-lean-4.36` -> 9eed7dc0 to the SourceHut QI fork (anon ls-remote verified).
Doc follow-up SUBMITTED: task claude-qi-stable-branch-doc-2026-10-31, head bb097b228 (branch
claude/qi-stable-branch-doc-2026-10-31, base origin/main 8662eb646): PROJECT-INSTRUCTIONS.md:9 + docs/REPRODUCIBILITY.md
name the stable branches. Handed to the integrator thread. Earlier tasks claude-rc2-version-docs(-b) are
released/integrated in main 8662eb646. Old .lake/*.v430-2026-10-31 still present (deletion left to Mischa).
