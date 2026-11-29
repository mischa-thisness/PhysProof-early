---
name: lifecycle-not-concurrent-safe
description: "s921 (2026-10-07) — TWICE in one session a cooperating author's lifecycle in the same checkout swept, re-stubbed or reverted my uncommitted files; commit each verified deliverable immediately, and reconstruct from the transcript when it happens. Original text: a cooperating author's `session-loop.sh end` swept my in-progress files into its commit, stubbed my journal, reset `.session-number`; lifecycle commands are shared state"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 79eeca3a-6bb0-4f31-a959-45168b30d4e3
  modified: 2026-10-08T00:13:46.406Z
---

**Correction 2026-10-11 (verified from transcript 99384627, 2026-10-08T00:07:40Z): the first sweep was run by a CLAUDE seat (the s920 header-freshness session, claude-opus-5-5) that ran `echo 920 > .session-number && … session-loop.sh end`, not by Codex; only fff24e912 was a sweep, and the second instance's actor (restore-to-HEAD) is not established.** Original text: While session 921 (mine) was open, the Codex seat ran `bash scripts/session-loop.sh end "session 920: …"`
in the same checkout. `end-session.sh` staged every tracked-modified AND new file it found: its own
Lean edits, the s920 header-freshness work, my half-finished `Validation/Omnibus.lean` and generator,
the regenerated benchmark; it auto-generated and committed `JOURNAL/session-921.md` as a stub, wrote
`.session-number` back to 920, pushed, and emitted `session_end | 920 | (Edit with the session's
actual objective.)`. Nothing was lost (my files happened to be complete and HEAD built), but that was
luck. Codex also labels its own heartbeats/events "session 920" after I reserved 921, so the shared
number is not a reservation.

**Why:** `make end` / `session-loop.sh end` sweep the whole tree and the session number is a file,
not a lock (`docs/SESSION-CONTINUITY.md`: immutable records "do not make global lifecycle commands
concurrent-safe"). Open decision `s917-seat-session-numbering`; followup recorded in s921.
**How to apply:** at session start, `pstree`/`pgrep -af codex` and `git worktree list` to see other
authors; keep my own file set explicit and announce it on the feed; stage by `git apply --cached`
/ explicit `git add <paths>` (never `make end` while another author's uncommitted files are in the
tree — stash their paths or wait); after any foreign lifecycle run re-check `.session-number`, the
journal stub, and `git log -3` before trusting session identity; `.session-briefing.md` is a dotfile
and is rejected as record evidence. Related: [[worktree_session_side_effects]],
[[closeout_guard_drops_new_files]], [[commit_pathspec_not_index]].

**Second instance (same session, 18:59–19:03 local):** the other seat's lifecycle re-stubbed my
authored journal (which had passed the content gate), reset `.session-number` again, wrote a
329-row benchmark JSON, then its checkout restored `PhysProof.lean`, the omnibus generator,
`OPERATIONS.md` and `docs/VALIDATION-AS-PROOF.md` to HEAD — every uncommitted edit I had made
after my last commit was gone — and committed to main twice. Recovery that worked: replay my own
tool calls from the session transcript (`~/.claude/projects/<slug>/<session>.jsonl`): Write
content + Edit old/new pairs for files edited with the tools; for files patched through Bash
heredocs, extract the `python3 - <<'EOF' … EOF` scripts in timestamp order and re-run them. Then
re-verify (self-test, `make omnibus-check`, build) before committing.
**Rule:** in a shared checkout an uncommitted file has no owner — commit each deliverable the
moment it is verified (small commits, explicit paths), and never leave a verified journal
uncommitted while another seat is alive. Follow-up record 87ee33a5 (s921) carries the proposed
remedy: one checkout per seat; lifecycle refuses to touch another author's recent journal.
