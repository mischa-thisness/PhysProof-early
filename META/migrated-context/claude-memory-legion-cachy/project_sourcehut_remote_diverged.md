---
name: project_sourcehut_remote_diverged
description: "RESOLVED (verified 2026-08-06): sourcehut mirror is current through s796. Historical: it was stuck at April-10, diverged 475/4562, with a stale tracking ref making `git push sourcehut` lie \"up-to-date\". Keep the stale-tracking-ref trap knowledge; drop the 'diverged' claim."
metadata: 
  node_type: memory
  type: project
  originSessionId: 752d430c-92b3-464e-bb3a-f5fa461837d7
  modified: 2026-08-12T05:01:56.744Z
---

**RESOLUTION (2026-08-06 full audit, [[full_audit_2026_08_06]]):** the mirror is
**current through s796** — the divergence below was reconciled sometime after
s702. What stays useful is the *mechanism*: a stale local tracking ref makes
`git push sourcehut` report `Everything up-to-date` falsely; always
`git fetch sourcehut` before trusting it. The rest is historical record.

**RE-VERIFIED 2026-08-11 (s808), against the server, not the local ref:**
`git ls-remote sourcehut refs/heads/main` → `f82a5d3e4` = the s807 commit. The
mirror is healthy and automated.

**THE s702 DIVERGENCE WAS PROBABLY NEVER REAL — IT WAS AN AMBIGUOUS REFSPEC.**
`git ls-remote sourcehut main` does not return one ref. It returns TWO, because
the pattern matches any ref ending in `/main`:

    c5b75059d…  refs/heads/lean-quantuminfo/main     <- FIRST line
    f82a5d3e4…  refs/heads/main

`c5b75059` is **`refs/heads/lean-quantuminfo/main`** — a different branch (the
vendored quantumInfo dependency, last touched 2026-04-10), confirmed by
`git for-each-ref --points-at c5b75059d refs/remotes/sourcehut/`. And
`c5b75059` is *exactly* the hash the s702 note below records as proof that
"main" was stuck at April-10. s702 ran the ambiguous form, read the first line,
and diagnosed the wrong branch. The 475/4562 `rev-list --left-right` counts and
the failing `merge-base --is-ancestor` are all consistent with comparing `main`
against an unrelated vendored branch — which is what those numbers would look
like.

I cannot prove `refs/heads/main` was healthy in June from here. What is proved
is that the evidence recorded is what the wrong-ref reading produces, and that
the hash it names belongs to another branch. A false alarm then drove a
"Mischa-only Level 3/4 force-push" recommendation, survived a resolution note,
and still produced a wrong statement from me months later.

**ALWAYS USE THE EXACT REFSPEC: `git ls-remote <remote> refs/heads/main`.** The
bare `main` form is the trap, and any verification added to the close-out
(prop-2026-08-12-004) must use the exact form or it reproduces this bug inside
the check meant to catch it.

**The lesson that cost something, and it was not about sourcehut.** In s808 I
told Mischa the mirror "has been diverged since April" and declined to push on
that basis. The claim came from the ONE-LINE HOOK in `MEMORY.md`, which still
read "s702 — sourcehut/main stuck April-10" while this file's own first line had
said RESOLVED since 2026-08-06. I read the index and never opened the memory it
pointed at — [[feedback_unread_surface_two_failures]] exactly, applied to my own
memory rather than to the repo. Index hooks are summaries written at creation
time; when a memory is later RESOLVED or REVERSED, the hook must be rewritten
too or it becomes a trap that survives the correction. **When a memory's body
and its MEMORY.md hook disagree, the body wins — and fix the hook in the same
edit.**

**2026-06-28 (s702)** — While closing out, tried to honor the
[[feedback_always_use_main]] directive ("push to BOTH origin + sourcehut") and
found sourcehut is **long-diverged and not receiving pushes**.

**The state.** `git ls-remote sourcehut main` → `c5b75059` ("Merge
upgrade/lean-4.30", **2026-04-10**). Local/origin HEAD was `89069998f`
(2026-06-28). `git rev-list --left-right --count c5b75059...HEAD` = **475 4562**
— sourcehut's main has 475 commits not in origin's line, origin has 4562 not in
sourcehut's. `merge-base --is-ancestor` = NO: genuinely diverged, not just behind.

**Why `git push sourcehut main` lies.** It printed `Everything up-to-date` even
though the remote is at c5b75059. Cause: the local tracking ref
`refs/remotes/sourcehut/main` = `89069998f` (today's commit) — **stale**, set
without a successful push. So `git push` compares against the stale local ref,
sees a match, and no-ops. `git fetch sourcehut` would refresh the ref to
c5b75059 and then a normal push would be correctly REJECTED (non-fast-forward).

**Root cause (as diagnosed at s702; the automation half is NO LONGER TRUE).**
At the time, the close-out automation only pushed **origin**, so sourcehut had
silently received nothing since a manual April push. **Superseded (verified
2026-08-11, s808):** `scripts/sync-sourcehut.sh` exists and IS wired in —
`end-session.sh:1658` backgrounds it (waited at :1709), `superend-session.sh:777`
runs it as phase `E_srht`, and `make sync-srht` is the manual entry point. It
pushes `--force-with-lease` behind a rewind guard that refuses any push moving
`sourcehut/main` to a non-descendant unless `FORCE_MIRROR=1`.

**Resolution is Mischa-only (Level 3/4).** Reconciling needs a `git fetch
sourcehut` then a **force-push** of origin's history over sourcehut's divergent
475-commit April line (or a deliberate merge/investigation of what those 475
commits are). Force-pushing a remote's pushed history is Level 3/4 per
AUTONOMY.md — do NOT do it autonomously. Surface it.

**How to apply.** When asked to "push to sourcehut" or to sync remotes: first
`git fetch sourcehut && git ls-remote sourcehut main` to see the true state;
expect the stale-tracking-ref trap. Do not trust `Everything up-to-date` on
sourcehut. If still diverged, surface to Mischa with the count
(`rev-list --left-right --count`) rather than force-pushing.
See [[feedback_always_use_main]], [[feedback_loop_publish_every_iteration]].
