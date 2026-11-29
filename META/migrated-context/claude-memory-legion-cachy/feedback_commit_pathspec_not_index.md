---
name: commit_pathspec_not_index
description: "s889-B — `git add <paths>` + `git commit` still commits the WHOLE INDEX; to avoid sweeping a peer seat's staged files you must use `git commit -- <paths>`"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: eb56890b-ab49-4ecf-bc64-caa3d7e94a45
  modified: 2026-08-30T20:38:09.549Z
---

**s889-B (2026-08-30).** I promised the concurrent close-out seat I would commit
"explicit named pathspecs, no `-A`, no `git add .`" so its staged journal/LEI
artifacts would not ride along. I then ran `git add <my 4 files>` followed by
`git commit -F -` — and swept **32 of the peer's staged files** into my commit
anyway. Caught it by running `git show --stat HEAD` right after committing.

**Why:** `git add <paths>` only *adds* to the index; `git commit` with no
pathspec commits **the entire index**, including everything anyone else staged.
"Explicit pathspecs on `git add`" is NOT the same guarantee as "explicit
pathspecs on the commit". Pre-commit hooks make it worse: the doc-freshness
guard auto-heals AUTO-STATE markers in README/ROADMAP/OPERATIONS/docs and
*stages them*, so even a solo commit can pick up files you never touched.

**How to apply:** when any other seat may have staged files (check
`git diff --cached --name-only` first), commit with a pathspec-limited commit:
```
git commit -F - -- path/one path/two      # commits WORKING-TREE version of these paths only
```
Caveat: a pathspec commit only reaches paths git already knows, so an
**untracked new file must be `git add`-ed first** (`git commit -- <new file>`
errors with "did not match any file(s) known to git"). Add just that file, then
still commit with the `-- <paths>` limit so the rest of the index stays put.
It leaves the rest of the index staged and untouched. Recovery if you already
swept (and have not pushed): `git reset --soft HEAD~1` restores the index
exactly as it was, peer's staging intact, then re-commit with `-- <paths>`.
Always verify with `git show --stat HEAD` before moving on — the sweep is
invisible in the commit command's own output.

Related: [[project_concurrent_committer_main]], [[listagents_before_editing]],
[[git_add_new_files]].
