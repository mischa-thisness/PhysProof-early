# Attempt 2 wrapper preparation — no attempt launched

This additive wrapper forwards a caller-selected `--kernel-timeout` to the new
`verify-checkout.py --kernel-timeout` interface. It defaults to **21,600 seconds**,
accepts positive finite whole seconds, and records the requested value alongside
the independently selected total, queue and ordinary-envcheck budgets. The
selected verifier applies its timeout per subprocess; this does not promise that
all kernel stages combined finish within six hours.

The whole-producer guard's existing default remains **28,800 seconds**. A future
attempt is planned with explicit `--total-timeout 43200`; setting the kernel
budget does not silently enlarge that guard deadline. The parent separately
owns the proposed **32/48 GiB** external host resource envelope and its measured
capture. This wrapper does not create a systemd scope, install resource limits or
turn its advisory two-worker setting into a measured CPU/RSS cap.

`prepare-public-attempt.attempt-1.py` preserves the exact prior wrapper, SHA-256
`18ffc3baf753856c93b90b093563333678724fbc0929a29d70a6c1a8841a35a1`.
The original sibling `preflight/` remains unchanged. `wrapper-attempt-2.diff`
is the complete original-to-new wrapper diff. The existing scheduler helpers,
required-capture failure gate, eligibility expression and credential environment
are unchanged. The scheduler's recorded child command must now match the
**entire** new producer argv, including the timeout option and value. No fallback
to an old producer or missing timeout is accepted as prepared evidence.

All four timeout options reject zero, negatives, NaN/infinity, fractional/exponent
strings and integers that overflow finite float conversion. Rejection happens in
argument parsing, before filesystem setup, clone or producer execution. Positive
whole seconds are a stricter caller interface than the producer's finite positive
float-seconds option.

Before any real launch, the parent must review the newly landed producer source
and its exact signed public commit, verify the selected public branch points to
that commit, choose a **new** retained attempt directory, and select the external
resource scope. Commit and branch remain required CLI inputs; this directory
asserts no future SHA or branch state. The parent must also review the resulting
real receipts and compiled evidence before admission. `prepared=true` and exit 3
continue to mean complete evidence preparation **pending actual review**.

Illustrative future invocation inside the separately chosen resource scope
(variable values must come from that later review; this command was not run):

```sh
python3 -B META/release-final-acceptance-2026-11-01/preflight-attempt-2/prepare-public-attempt.py \
  --commit "$reviewed_commit" \
  --branch "$reviewed_public_branch" \
  --attempt-root "$new_attempt_root" \
  --toolchain-root "$reviewed_toolchain_root" \
  --heavy-lock-dir "$existing_shared_lock_dir" \
  --task release-final-acceptance-2026-11-01 \
  --workers 2 \
  --kernel-timeout 21600 \
  --total-timeout 43200 \
  --queue-timeout 1800 \
  --envcheck-timeout 7200
```

The wrapper requires a fresh anonymous public clone and rejects a preexisting
project `.lake` or Git object alternate. It does not copy private build caches.
Its producer bootstrap may download the pinned public Mathlib cache, retaining
the existing distinction from an all-dependencies source rebuild.

Executed offline validation:

```sh
cd /home/mischa/.codex/worktrees/release-final-acceptance-2026-11-01/PhysProof
python3 -B META/release-final-acceptance-2026-11-01/preflight-attempt-2/validate-attempt-2.py
```

Exit 0: **67 controls plus 70 inherited scheduler controls passed**. The controls
exercise the actual parser AST, finite-budget defaults and negative cases,
exact actual producer/guard command construction, missing/changed/duplicate
kernel-budget scheduler argv, unchanged capture/eligibility/environment ASTs,
and the actual CLI overflow rejection. Subprocesses were limited to `--help`,
the offline predicate suite, and an intentionally rejected CLI parse. The
retained JSON receipt lists exact commands, test logs and hashes. Test artifacts
are written exclusively; preserve this completed run rather than rerunning over
its sealed files.

No clone, scheduler workload, build, census, kernel replay, cache reuse, release
approval or publication occurred during this preparation. The tests establish
wrapper behavior and receipt consistency, not compatibility with an unreviewed
future producer or successful execution of the next attempt.
