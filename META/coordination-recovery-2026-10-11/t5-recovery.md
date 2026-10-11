# Recovery record for registry claim `t5`

2026-10-11 · written by Claude (integrator, worktree `brave-borg-28c314`).

This file is the evidence passed to `coordination.py recover --task t5`. It
records why the claim is being closed without its owner token, who authorized
that, and what happens to the work it covered.

## What the claim is

| Field | Value |
|---|---|
| Task | `t5` |
| Owner (as recorded) | `claude` |
| State before recovery | `submitted` |
| Scope | `docs2` (no such path exists in the repository) |
| Recorded worktree | `/home/mischa/projects/PhysProof/.claude/worktrees/brave-borg-28c314` |
| Recorded branch | `claude/verify-codex-coordination` |
| Base | `f307dc05c44cc01fd2d1b8f3cd04fbe540e0a6f3` |
| Submitted head | `9078cdbd531244ac0c899881f9d61cacf11ce133` (message `y`) |
| Created and submitted | 2026-10-11 18:19:22 UTC |

A reviewer agent in Claude's adversarial review of Codex's coordination
branch (workflow `wf_0e574078-bd7`) created this claim. The agent had been
told to stay read-only. It ran a probe against the live registry instead of
a scratch copy. Its submitted commit adds two one-line test files:
`META/e2` containing `e` and `docs2/y.md` containing `y`.

Claude reset `claude/verify-codex-coordination` back to `f307dc05c` on
2026-10-11. That branch was never pushed, and `9078cdbd5` is on no branch.
The verification report recorded the incident at the time
(`META/claude-project/codex-coordination-verification-2026-10-11.md`, section
"A note on my own review").

## Why it needs recovery

The claim token exists only in `registry.json`. The agent that received it
on stdout is gone. Releasing the claim with that token would mean reading the
token out of the registry, which the coordination contract and the handshake
rule out. The recorded worktree is no longer on the recorded branch, so an
owner operation could not run from there in any case.

The claim still reserves `docs2`. Nothing in the repository uses that path,
but the stray row shows up in every `status` listing.

## Authorization

- **Who authorized it.** Mischa, in the Claude project thread on 2026-10-11 at
  21:35:39 UTC.
- **What the instruction said.** Mischa's list of integrator actions included
  "Handle t5 through the separately recorded, authorized recovery procedure."
- **Why recovery is the route.** In the verification report, Claude had left
  the claim for Mischa or its owner to dispose of, because releasing it
  normally needs the token.
- **Who is acting.** Claude is the designated integrator. The coordinator
  handed it the main checkout after the loop ended, and the handshake records
  that role (`META/claude-project/codex-handshake-2026-10-11.md`).

## Preservation and disposition

No work under this claim needs preserving. The commit's two files are probe
debris, and their full content is given above. This record keeps the exact
SHA, so the object can still be inspected while Git retains it. No new
owner takes the scope. The final disposition is `recovered`, with no
successor claim.

`recover` changes only the registry row. It deletes no file, ref or worktree.
