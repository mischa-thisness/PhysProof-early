---
name: push_publishes_everyone_beneath
description: "s889-B — in a shared branch, ANY seat's push publishes every unpushed commit beneath it; 'I haven't pushed' is never a statement about whether your work is public"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: eb56890b-ab49-4ecf-bc64-caa3d7e94a45
  modified: 2026-08-30T21:17:37.270Z
---

**s889-B (2026-08-30).** I told the user and a peer seat "nothing was pushed at any
point". True when said. Ten minutes later my seven Session B commits were on
`origin/main` — because the peer pushed *its own* two-file heartbeat commit, which
sat on top of mine on the same branch. `git push` moves the **branch ref**, not
your commit; everything reachable beneath the pushed tip goes public with it.
Verified from my side with `git branch -r --contains <my-first-sha>` (contained)
and `git reflog show origin/main` (moved "by push" to the peer's commit).

**Why it matters beyond git trivia.** "Not pushed yet" gets used as an
availability claim — *this is still reversible, still private, still mine to
amend*. In a shared tree that claim has a hidden dependency on every other seat's
behaviour. A statement that is true when uttered and false minutes later through
no act of your own is worth flagging as conditional at the time, not defending
afterwards.

**How to apply.**
- Never say "nothing was pushed" flat in a multi-seat session. Say "nothing was
  pushed **by me**; anything under another seat's next push goes public with it."
- Before assuming a local commit is still private, check
  `git branch -r --contains <sha>` — not `git log`, which happily shows public and
  private commits identically.
- History rewriting (amend/reset) on a shared branch is only safe against commits
  you have *just* confirmed are unpushed, and the window can close between the
  check and the rewrite.
- Corollary from the same close-out: `scripts/end-session.sh` has a
  foreign-staged-entry guard with a **keep-list**, and a path outside it gets
  unstaged as "another seat's work" — permanently, for a *new* file, since the
  re-stage step only reaches tracked paths, and the script then pushes. Before
  letting a close-out push, diff `git show --stat HEAD` against your intended file
  list. (s889 fixed the list to include `reports/*`, `.lei-audit-shards/*`,
  `ROADMAP.md`, `OPERATIONS.md`, `PROTOCOLS.md`; the fix ships unexercised because
  that close-out ran with `ALLOW_PRESTAGED_COMMIT=1`.)

Related: [[commit_pathspec_not_index]], [[concurrent_committer_main]],
[[closeout_via_make_end]], [[git_add_new_files]], [[listagents_before_editing]].
