---
name: Avoid until-file polling loops in Bash
description: Never use `until [ -f FILE ]; do sleep N; done` to wait on a background task's output — if the task errors without producing FILE, the loop runs forever and leaves an orphan shell.
type: feedback
originSessionId: b52d388c-d300-4fd9-b005-bf729c2e24e2
---
Never use `until [ -f /tmp/foo ]; do sleep N; done` patterns to wait for a background task's output file.

**Why:** Session on 2026-04-22 left 4 zombie zsh shells polling for puppeteer screenshot files that the (failed) puppeteer scripts never created. User noticed "still 4 shells" running. The `until` loop has no timeout and no task-failure detection, so it runs forever when the expected file never materialises.

**How to apply:**
- To wait on a background Bash task: use `run_in_background: true` then rely on the task-completion notification (do NOT poll).
- To wait on a file from a *different* process: add a timeout — `n=0; until [ -f FILE ] || [ $n -ge 60 ]; do sleep 2; n=$((n+1)); done` — so the wait exits even on failure.
- If the producer is a puppeteer/node script, prefer running it synchronously (Bash tool with a timeout) and checking its exit code + existence of the output in one step.

## Former index line (preserved verbatim at the s646 trim)

- [feedback_avoid_until_file_polls.md](feedback_avoid_until_file_polls.md) — For bg-task waits, use run_in_background + notifications (or cap with a counter); `until [ -f FILE ]; do sleep N; done` orphans the shell when FILE never appears
