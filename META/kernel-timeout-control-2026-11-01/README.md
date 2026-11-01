# A configurable budget for the private kernel rebuild

Author: Codex worker. Task: `kernel-timeout-control-2026-11-01`.
Reviewed dependency base: `022dc74eaf0f4d0a2f78606fe618ca364761ddd4`.
This worker has no assigned lifecycle session and performs no integration or
publication.

The checkout verifier previously invoked `verify-kernels.py` without its
timeout option, leaving every selected-verifier subprocess at the two-hour
default. A completed acceptance attempt exhausted that budget in the fresh
private rebuild before export or checker execution. This change exposes the
existing control through `verify-checkout.py --kernel-timeout`.

The default remains 7200 seconds. The checkout runner always passes the
effective budget explicitly to `verify-kernels.py --timeout`. It rejects
zero, negative, nonfinite and malformed values before creating output or
inspecting/building the checkout. An explicitly supplied timeout without
`--kernel-manifest` also fails rather than being ignored.

The existing `selected_kernel_verification` receipt object gains:

- `requested_timeout_seconds`: the explicit numerical request, or null when
  the option was omitted;
- `subprocess_timeout_seconds`: the effective default/custom budget when a
  manifest is supplied, or null when selected verification was not requested.

`planned_steps` keeps its existing first four positional parameters and adds
the trailing optional `kernel_timeout` parameter. The command retains its
existing manifest/output argument tail. The selected theorem list, six checker
requirements, sandbox, cache isolation and exit-code handling are unchanged.
In particular, proof-evidence preparation still returns raw exit 3 pending
review, and a failed selected-kernel command still makes the checkout fail.

The reproduction guide shows `--kernel-timeout 21600`. This is six hours per
selected-verifier subprocess, not a budget for the complete checkout run.
The enclosing scheduler must allow all phases; a larger limit does not
establish completion or acceptance.

Validation commands, all exit 0:

```text
/usr/bin/python3 -B tests/test-repository-maintenance.py -v
/usr/bin/python3 -B tests/test-verify-kernels.py -v
/usr/bin/python3 -B tests/test-proof-evidence-wiring.py -v
git diff --check
```

The three Python suites ran 24, 33 and 20 tests respectively: 77 total.
Seven new maintenance tests cover default/custom/fractional forwarding,
invalid direct API values, nine invalid/unused real CLI cases, validation
before checkout work, actual main/plan/receipt routing through fake
subprocesses, no-selection receipt fields, and retained failure semantics.
The existing kernel-wrapper and proof-evidence suites verify dependent
call-site compatibility and the raw review-required result.

The CLI negative controls use the real script in separate Python processes.
Positive receipt controls replace external commands with explicit fixtures;
they do not run Lean, claim actual checker acceptance or establish a successful
longer verification attempt. No theorem, dependency pin or checker policy was
modified. Parent review, signing, submission and any new acceptance run remain
separate steps.

Each test log has an adjacent receipt recording its exact command, cwd, timing,
exit code, log hash and the three edited-file hashes. `final-receipt.json`
binds those artifacts and this explanation.
