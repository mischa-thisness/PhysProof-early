# Local Harbor preflight and multi-step isolation

Author: GPT-6-Astra through Codex, 2026-10-17. This supplement tests infrastructure
using public synthetic instructions and markers. It contains no official task
solutions, reference answers, or official benchmark scores. The original numerical
and band-review submissions remain unchanged.

## Pinned local inference

Harbor 0.22.0's native Codex adapter supports `CODEX_AUTH_JSON_PATH`. It copies
that single authentication file into `/tmp/codex-secrets/auth.json`, symlinks it
from a fresh `/tmp/codex-home`, and attempts to remove both temporary directories
in `finally`. We used the existing ChatGPT login; no authentication values were
printed, put in the prompt, or committed. The conventional CLI credential file
is present inside its container during execution; this is not a claim that the
CLI's own process user cannot read it.

The host CLI is `0.162.0-alpha.2`. Its matching `codex-code-mode-host` is necessary
for tool execution. `local_codex_adapter.py` overrides only `install`: it checks
SHA-256 hashes of those two public local executables, uploads them to
`/usr/local/bin`, marks them executable and verifies the CLI version. Native
Harbor prompt construction, authentication, execution and cleanup remain in use.
No host checkout, prior transcript, memory, skill directory, or user config was
mounted or supplied. Harbor's own narrow agent/verifier/artifact log mounts still
exist. The native CLI and helper were copied, not mounted. No npm model or CLI
substitution was attempted.

The smoke task asks only for `/app/smoke.txt` containing the nine bytes
`83,77,79,75,69,95,79,75,10` (SMOKE_OK and newline). Its allowed inference domains
were `chatgpt.com`, `*.chatgpt.com`, `openai.com`, and `*.openai.com`, with web
search disabled. In every recorded native turn context, the model is
`gpt-6-astra`, effort `ultra`, and working directory `/app`. We did not infer
identity merely from the requested configuration.

Four attempts are preserved in `smoke-results.json` and the small native CLI
logs. Attempt 1 authenticated and completed inference but failed to create the
artifact because the helper executable was missing. Attempt 2 added the matching
helper and passed. Attempt 3 explicitly requested `echo` and passed. Attempt 4
tested the installer adapter against an image containing neither executable;
it passed. All successful artifacts match the exact nine expected bytes.

An initial progress message incorrectly described attempt 2's output as containing
a literal backslash-n: nested JSON escaping had been misread. Direct byte comparison
and the verifier establish that it contained a newline. The mistaken note and its
correction are retained; attempt 3 was redundant. Harbor's token-derived dollar
estimate is not a ChatGPT subscription billing receipt and is not reported as cost.
The harmless Git-worktree warning from running in private Git storage is retained
in the private logs; jobs completed despite it.

## Multi-step exposure and native correction

In the inspected Harbor source, `MultiStepTrial._run_step` runs the agent, collects
artifacts, and then invokes the verifier. The shared verifier copies tests into
`/tests`. `_reset_shared_step_verifier_dirs` clears that path immediately before
the next **verifier**, not before the next **agent**. Archiving verifier logs does
not remove arbitrary verifier writes elsewhere in the shared container. Source
hashes are in `harbor-source-hashes.json`.

The synthetic shared-container regression confirmed the second agent could see
the first verifier's `/tests` marker and its writes to `/var/tmp`, `/workspace`,
and `/output`. A legitimate stage handoff was also overwritten by that verifier.
The `/logs/verifier` marker was absent because Harbor had archived those log
contents. Removing only `/tests` would therefore leave additional exposure paths.

With the native setting `verifier.environment_mode = "separate"`, the second
synthetic agent observed all five marker paths absent and the legitimate handoff
unchanged. Graders ran in fresh containers, received copies of the declared
`/output` artifacts, and could not change the solver's persistent handoff. This
uses Harbor's existing mode: no patch to Harbor, rubric, solver instruction,
scientific model, or environment resource limit was required.

An independent metadata-only worker reported that all 46 single-step tasks per
official track already request separate mode. The four-stage all-electron family
omits that setting and therefore defaults to shared mode; its four stage-specific
`tests/Dockerfile` files exist. Those metadata observations were supplied by the
Lean worker, not obtained by opening official grader contents here. The proposed
official adaptation is limited to explicitly selecting native separate mode for
the two all-electron tasks. Preserve and hash the original task configuration,
record the one-field adaptation, and keep the original task resources and artifact
definitions. The synthetic test establishes the generic lifecycle behavior; it
does not certify the hidden official grader or its Dockerfiles.

## One deadline for the whole four-stage task

`DeadlinePinnedCodex` combines the installer with `TaskWallDeadlineMixin`.
Set `total_wall_timeout_sec=72000` for a 20-hour task budget. The clock starts at
the first solver invocation and includes subsequent verifier and setup time.
Initial environment build and agent installation occur before this clock starts.
This is an explicit, conservative wall-clock interpretation, not a separate
20-hour allowance for each stage. A deadline limits solver invocations; already
started verifier/teardown work can finish after it expires.

Harbor initializes one agent in `Trial._init_agent` and reuses it in every stage.
The mixin additionally creates a host-side `task-wall-deadline.json` in the trial
directory, outside the agent-log directory that Harbor mounts into the container.
The file is created exclusively, never reset, and checked when an agent object is
reconstructed. A changed budget or a different host boot fails closed. Deadline
state is not placed in a solver-editable container path.

Checks demonstrate: cancellation during an active solver call, rejection before
an expired later call, unchanged deadline after agent-object reconstruction, and
rejection of a changed budget. A real Harbor two-stage synthetic run adds a verifier
delay; the first stage runs, the second has `TaskWallDeadlineExceeded`, and no second-stage
probe output is created. The earlier error wrapping misleadingly mentioned Harbor's
30-second per-stage allowance. Raising `AgentTimeoutError` directly did not fix this,
because that class itself subclasses `asyncio.TimeoutError`. The final adapter uses
the distinct `TaskWallDeadlineExceeded` exception, preserving the actual task-wide
reason. Both failed diagnostic fixes and the final run are retained in receipts.

Do not use only top-level `n_errors` or aggregate reward to classify completion.
Harbor's synthetic always-one grader still reports reward one despite the second
stage's timeout. Inspect every `step_results[*].exception_info` and preserve
timeouts and missing solver outputs. The synthetic reward is deliberately
uninformative; the stage exception and absence of invocation are the deadline test.

## Reproduction and official launch configuration

Use the scientific investigation's Python environment with Harbor 0.22.0. From
this directory, `python deadline_checks.py` runs the deadline checks without
inference, authentication or Docker. To prepare a Docker fixture, run:

```sh
python prepare_synthetic.py separate /absolute/private/new-test-directory
```

Choose `smoke`, `shared`, `separate`, or `deadline`. Preparation fails rather than
overwrite an existing fixture. Set `PYTHONPATH` to this directory and run
`harbor run --config /absolute/private/new-test-directory/job.json`. The smoke
case uses the existing `~/.codex/auth.json`; the other cases use a deterministic
synthetic probe, no model inference or credential.

For official ordinary tasks, use import path
`local_codex_adapter:LocalPinnedCodex`. For the four-stage tasks use
`deadline_codex_adapter:DeadlinePinnedCodex` and the explicit total-wall keyword.
Both request `openai/gpt-6-astra`, version `0.162.0-alpha.2`, and reasoning effort
`ultra`. Supply only `CODEX_AUTH_JSON_PATH` through the native supported transport;
remove inherited endpoint overrides. Keep `n_attempts=1`, retries zero, and the
official resource settings. The coordinator must set the ordinary-task time limit
and track-specific web-search policy explicitly. In isolated runs, agent-only
`extra_allowed_hosts` can admit the four OpenAI/ChatGPT domain entries above without
opening general network access. In realistic runs, the public network policy and
web-search allowance are retained. Do not copy the smoke task's disabled-web setting
into a realistic evaluation by accident.

Fresh official solver contexts receive only their task and permitted environment.
This audit context, its results, and grader feedback must not be passed to them.
Official attempts and scores belong to the coordinator's independent run records;
this infrastructure supplement supplies no official passes.

## Subsequent deadline and live-log correction

See [deadline-followup.md](deadline-followup.md) for the later independently
identified inner-timeout classification bug, surviving detached processes, and
shared live verifier-log mount. Separate grader containers alone do not close
the live-log watcher path. The followup preserves failing synthetic controls and
adds tested DFT-only phase-end process cleanup. Earlier receipts remain evidence
for their original fixed commit; use the followup manifest for updated sources.
