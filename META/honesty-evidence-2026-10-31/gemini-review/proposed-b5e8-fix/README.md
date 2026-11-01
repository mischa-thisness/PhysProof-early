# Proposed minimal direct-child status fix

This owner-reviewable patch is based on exact commit `b5e8f4e233acba2e375b6e40d98f6714d1e9d1d9`. It has **not** been applied to production scripts or submitted as a replacement owner commit.

`heavy-job-guard.patch` changes the guard and adds one regression to the existing owner test file. Popen exclusively owns the direct child's wait status. The generic descendant reaper returns while that child is still alive and runs only once Popen has recorded its terminal status. The monitor supplies its Popen instance instead of `None`.

The deliberate tradeoff is that adopted orphan zombies remain unreaped while the direct child is alive. They are reaped during completion/cleanup after the leader exits. Process discovery and TERM/KILL behavior otherwise remain unchanged.

Validation passed:

- Exact old helper **with proc supplied** loses actual child exit 37 in a controlled exit-after-poll/before-generic-reap interleaving; its regression fails as expected with `0 != 37`. This demonstrates why changing only `None` to `proc` would not fix the race.
- Patched helper preserves 37 in that same deterministic interleaving. All **six owner tests** pass, including the five pre-existing tests unchanged.
- End-to-end receipts preserve success 0, failure 37, child SIGTERM 143, and timeout 124.
- The original delayed descendant marker remains absent. An independent SIGTERM-ignoring child in a new session is gone before a queued second job starts, with zero overlapping trace events.
- `git apply --check --whitespace=error-all` and the applied-source `git diff --check` pass against exact baseline bytes in a private temporary Git fixture. Applied bytes equal the tested patched fixture.

Runnable status/owner/patch-application regressions:

```sh
python3 META/honesty-evidence-2026-10-31/gemini-review/proposed-b5e8-fix/run-review-controls.py
```

The separate one-attempt original-marker/session-escape process trace is retained in `independent-controls.json` with all exact commands. It is not needed to rerun the owner tests above; its trace directory should be fresh for another attempt.

The existing five-second cleanup deadline and handling of subreaper/discovery failures are unchanged. This patch does not establish an unbounded guarantee that no descendant can ever survive cleanup. Review is limited to synthetic ordinary Linux process trees and private locks; no Lean build, production job, shared heavy-job lock, registry, or foreign checkout was changed.

Hashes and detailed results are in `review.json`; the prior failed/successful attempt artifacts remain untouched.
