# Startup failure marker follow-up

Independent review of aggregate candidate `997b0f9474a35740f668f8aca18fc7b0122f742c`
reproduced a regression: creating `.session-start-incomplete` at startup entry
caused the real briefing self-audit to classify every healthy current startup
as a previous failed run. The review was read-only; this repair is in the
original claimed lifecycle worktree on predecessor
`302b8467faf8d303dfdf1ca2fa12ae286ae1defa`.

The startup EXIT handler now records a failed exit, including explicit scanner
failure, and preserves the original exit status. It appends diagnostics to
existing failure evidence, leaves that evidence visible during composition,
and removes it only after successful completion. Temporary-directory cleanup
shares the handler and only uses a directory allocated by this invocation.
A rejected noncanonical checkout still returns before installing the handler.
Uncatchable process termination (for example SIGKILL) cannot write this marker;
this remains failure evidence rather than a lifecycle lease.

Validation uses disposable local repositories, real startup and self-audit,
and stubs for builds, publishers and other helpers. No real session, build,
daemon, LLM or publication was run. Four new behavioral tests cover healthy
startup without a false warning, prior failed-start evidence visible to the
composer until success, explicit scanner failure with retained history, and
early errexit preserving status while rejecting inherited cleanup paths.

## `python3 scripts/tests/test-session-lifecycle.py`

Exit 0

```text
............................
----------------------------------------------------------------------
Ran 28 tests in 5.073s

OK
```

## `python3 tests/test-session-workflow.py`

Exit 0

```text
.......................
----------------------------------------------------------------------
Ran 23 tests in 0.296s

OK
```

## `bash -n scripts/start-session.sh`

Exit 0

```text
```

## `git diff --check`

Exit 0

```text
```

