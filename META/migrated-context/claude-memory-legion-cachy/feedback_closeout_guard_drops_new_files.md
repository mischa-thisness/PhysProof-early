---
name: closeout_guard_drops_new_files
description: "s889 — end-session.sh's foreign-staged-entry guard silently DROPS pre-staged NEW files outside its keep-list, permanently (git_add_tracked only re-stages tracked paths) and then pushes; diff `git show --stat HEAD` against the intended file list before any close-out publishes"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: d9b72bab-3a84-44b4-a8b2-387bc9f6de8d
  modified: 2026-08-30T22:52:23.147Z
---

**s889 — a bare `make end` would have published a journal citing a directory
that existed nowhere in the repository.**

`scripts/end-session.sh` snapshots the index before close-out and classifies
every pre-staged path as FOREIGN unless it matches a keep-list (added s575 to
stop sweeping a concurrent seat's work; refined s671). Foreign entries get
`git restore --staged`. The keep-list carried `JOURNAL/*`, `docs/*`, `META/*`,
`tests/*`, `scripts/*` — but **not `reports/*`**, so 29 of the LEI audit's 32
staged deliverables (14 shard JSONs, 15 report markdowns) were about to be
unstaged, then committed-around and pushed at `end-session.sh:1684`.

**The compounding half, which is what makes it silent.** Unstaging a **new**
file drops it permanently — it stays on disk looking fine and never enters the
object database, because `git_add_tracked` re-stages only ALREADY-TRACKED
paths (`git diff --name-only`).

**Corrected s890 — a tracked file is not safe either.** The first version of
this note said unstaging a tracked file "merely defers it to the next commit".
It does miss the commit it was staged for, and nothing says so: the guard's
`git restore --staged` runs *after* `git_add_tracked`, so nothing re-adds it.
The s890 close-out reported success, committed 68 files, and silently left out
`.heartbeat-signals.json` and `.process-experiments.jsonl` — the latter
carrying `pexp-890-01`, the process experiment that session had just written.
Recovered only by diffing `git show --name-only HEAD` against the intended
file list. So the rule below is not a nicety for new files; run it every time.

**Fixed in s889** by adding `reports/*`, `.lei-audit-shards/*` and the
always-load root docs (`ROADMAP.md`, `OPERATIONS.md`, `PROTOCOLS.md`) to the
keep-list — but **that fix shipped unexercised**: the close-out ran with
`ALLOW_PRESTAGED_COMMIT=1` rather than gamble a bad publish on an untested
path. A fix that has never failed once is not yet known to work.

**How to apply.** Before letting any close-out push, diff `git show --stat HEAD`
against the file list you intended to ship — do not infer it from "the files
are staged". When a session's deliverable lands anywhere outside the keep-list,
either extend the list or run `ALLOW_PRESTAGED_COMMIT=1 make end`. Verify the
patched keep-list at the next close-out that actually exercises it.

**The general shape:** a guard written against one failure mode (s575, sweeping
a neighbour's work) acquired a second, opposite failure mode (destroying its
own session's output), and the s671 refinement had already caught one instance
of exactly this and fixed only the directory in front of it. Ask of any
exclusion guard: *what does it do to something that exists only in my index?*
Sibling of [[commit_pathspec_not_index]] and [[the_guard_may_be_a_theorem]];
the shared-tree context is [[concurrent_committer_main]].
