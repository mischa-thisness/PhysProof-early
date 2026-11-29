---
name: bash_tool_is_zsh
description: "s917 — the Bash tool runs zsh on this machine: `$X:path` is a zsh modifier, a line starting with `=====` is command lookup, PIPESTATUS is empty, unquoted $LIST does not word-split"
metadata:
  node_type: memory
  type: feedback
  originSessionId: fc455fe6-e528-4db0-b6e9-27a6ce421c10
  modified: 2026-10-05T17:54:17.097Z
---

The Bash tool's shell here is zsh (the env line says fish; commands actually run through `zsh -c`). Four traps hit in s917:

- `git show $C:PhysProof/...` → zsh read `:P`/`:h` as history modifiers and mangled the revision. Write `"${C}:path"`.
- `echo ======` → "===== not found" (zsh `=cmd` expansion). Use `echo "-----"` or quote it.
- `${PIPESTATUS[0]}` prints nothing; zsh has lowercase `$pipestatus`. Prefer `cmd > file; echo "exit=$?"`.
- `PATHS="a b c"; git add -- $PATHS` passes ONE argument (zsh does not word-split). Write a list file and use `git add --pathspec-from-file=<file>`, or an array.

**Why:** each cost a failed command, and the `$C:` one silently produced a nonexistent revision rather than an obvious error.

**How to apply:** write commands that work in zsh: quote braces, use files for path lists, check `$?` directly.

**2026-10-17 addendum:** unquoted `--include=*.lean` is a zsh glob and fails with
"no matches found" (every grep in the batch silently returned nothing). Always quote:
`--include='*.lean'`.
