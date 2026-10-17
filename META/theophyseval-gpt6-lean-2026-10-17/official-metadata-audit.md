# Official TheoPhysEval execution metadata audit

GPT-6-Astra, acting as the claimed Codex Lean worker, audited the official
release supplied by the parent task at revision
`6c6fe63a8c87f15e8fa05f3bcb549a3d44190b5d` on 2026-10-17. This is execution
metadata and harness analysis, not an official benchmark run or score.

The audit opened only the root README, 94 `task.toml` files and 94
`environment/Dockerfile` files from the gated release. It did not open task
instructions, supplied literature, tests, solutions, answer keys, grader code,
or other models' outputs. Exact-path filesystem checks established that the
DFT task and its four steps have verifier Dockerfiles; those files were not
opened. Public-paper text and installed Harbor runtime source were inspected
separately. The allowed 189 metadata files remained unchanged.

## Tasks, stages and resources

Each track has 47 task directories, with exact name correspondence after
removing the isolated suffix: 46 single-stage tasks and one four-stage
`all-electron-to-crystal` task. Thus each track covers 50 stages. The four
`[[steps]]` names, in order, are:

1. `all-electron-atomic-solver`
2. `norm-conserving-pseudopotentials`
3. `separable-pseudopotential-ghosts`
4. `plane-wave-crystal-scf`

The DFT task uses top-level `multi_step_reward_strategy = "mean"` in both
tracks. The isolated `autonomous-de` task also declares this strategy, but
has no steps. Each task exports `/output` to the artifact destination
`output`, excluding `__pycache__`, `*.pyc`, and `.ipynb_checkpoints`. Step
records contain names only; no per-step workdir, timeout, artifact or
handoff override is present. The Docker working directory is `/workspace`.

All 94 configurations use schema 1.4, task version 1.0.0, Linux, 2 CPUs,
4,096 MB memory and 10,240 MB storage. Environment build timeout is 900
seconds and verifier timeout is 600 seconds. Neither value is an agent
execution limit. No released task specifies an agent timeout or token
budget. The README calls for Python >=3.12 and `harbor==0.22.0`, and identifies
`autonomous-de` as requiring manual review.

A simple average of 47 task rewards gives the four-stage DFT task one task's
weight. It is not automatically the same as averaging 50 stage scores.
Any report comparing the paper's 50-problem totals must expose the four
stage outcomes and explicitly specify its denominator and aggregation.

## Paper time limit versus Harbor runtime

The public paper, PDF page 5, Section III (cached text lines 299-305), states
an eight-hour cutoff for ordinary tasks and no cost or token restriction.
Its special rule is: "The multi-task problems of Appendix A 6 were allocated
a total of 20 hours." The public PDF SHA256 is
`720423de39bcab14b31fc3a746ba0215c6ae6feaf9dda8708584560ad55995cb`.

Installed Harbor 0.22.0 does not recover these limits from the released
configs. `models/task/config.py:340` defaults `AgentConfig.timeout_sec` to
`None`. `trial/trial.py:1317` and `trial/multi_step.py:450` return `None` when
both task timeout and job-agent override are unset. This return occurs
before applying `max_timeout_sec`. Consequently, supplying only
`agent.max_timeout_sec=28800` does not impose a timeout on these tasks.

When a finite base exists, `trial/trial.py:475` resolves the limit as
`min(base_sec, max_sec or infinity) * multiplier`. The multiplier comes
after the cap. `trial/trial.py:545` applies the result with `asyncio.wait_for`
to one agent phase. `MultiStepTrial._run` iterates the four stages, and
`_run_step_agent` independently resolves the limit for each stage. An
`override_timeout_sec=72000` therefore permits 20 hours per stage, up to
80 hours across four stages; it does not implement a total 20-hour budget.

The attached reproducible check extracts and executes only those three
pure timeout-resolution methods from the installed source. It verifies:

| Configuration | Observed result |
| --- | --- |
| No timeout fields | Unlimited (`None`) |
| Only max timeout 28,800 | Still unlimited (`None`) |
| Override 28,800, multiplier 1 | 28,800 seconds |
| Four steps, override 72,000 | Four independent 72,000-second limits |
| Override 72,000, max 28,800, multiplier 2 | 57,600 seconds |

For a paper-aligned local preregistration, use explicit
`agent.override_timeout_sec=28800` with both relevant multipliers fixed to
1 for ordinary tasks. DFT needs a separate 72,000-second total budget shared
across all four stages, enforced by the harness without modifying official
task files. At each stage, the agent timeout must be capped by the remaining
shared budget; an exhausted budget must not launch another agent phase.
Do not divide into four fixed five-hour allocations, since that changes
how the solver can allocate its total time.

The paper does not say whether setup, intermediate verification and artifact
transfer count toward its cutoff. The local preregistration must choose and
record that timing boundary. A conservative wall-clock interpretation starts
one monotonic deadline immediately before the first DFT agent phase and does
not reset it between stages, thereby including interstage overhead. A
cumulative-agent-phase clock excludes that overhead and must instead sum all
four measured agent durations. These interpretations must not be silently
interchanged. This audit establishes the need for a shared budget; it does
not implement or certify its enforcement.

## Network and verifier separation

All 47 realistic task environments specify `network_mode = "public"`, with
empty `[agent]` tables. All 47 isolated tasks specify agent
`network_mode = "allowlist"` and `allowed_hosts = []`, while their environment
baseline remains `public`. Thirty-nine also include an empty environment
allowlist; eight omit that redundant field. Effective isolation therefore
depends on Harbor applying the agent-phase policy, not on the baseline
container configuration alone. The paper permits model-provider calls in
the isolated setting; any provider exception must be explicit and tested.

In each track, 46 task configurations explicitly set
`verifier.environment_mode = "separate"`. The only exception is
`all-electron-to-crystal`, whose verifier table contains the 600-second
timeout but no mode or verifier-environment definition; none of its steps
supplies an override. Harbor's `models/task/verifier_mode.py:24` and `:29`
therefore resolve these four DFT stages to `shared`. A generic shared-mode
leakage finding must not be generalized to the other 46 tasks, which already
request separate verifiers. The parallel harness worker is testing a separate
DFT verifier adaptation; this audit has not opened the verifier files or
established the adaptation's runtime behavior.

All 94 agent-environment Dockerfiles have no `COPY` or `ADD` of tests,
solutions or graders, and no sensitive-path mention found by the recorded
scanner. This is a source-level Dockerfile finding, not an end-to-end proof
that all mounts, build contexts and verifier transitions are leak-free.

## Isolated supplied-literature discrepancy

The root README describes isolated tasks as lacking internet access and
supplied background literature. Yet
`tasks-isolated/all-electron-to-crystal-isolated/environment/Dockerfile:76`
contains `COPY papers /workspace/papers`. Line 77 also copies `structure.cif`.
This Dockerfile is byte-identical to its realistic-track counterpart, as are
all 47 corresponding Dockerfile pairs.

The isolated DFT Dockerfile SHA256 is
`2cbfdd0e0bd5e68b697df3a1232e4907b2a4df509ecd583f45a90fd13bcc646a`.
The SHA256 of the exact line 76 bytes including its terminating newline is
`ea7137613db71fdb66a53010a8ad5af3efb2d810f9a86244cc69716ed1f3a3c6`.

No file inside that `papers` directory was opened. This is a documented
packaging discrepancy, not a claim about the directory's content or whether
it supplies answers. Keep the official release unchanged and disclose the
condition; removing supplied input would create a different task variant.

## Scientific environment and pinned agent installation

All agent images pin
`python:3.12.14-slim-bookworm@sha256:d5ae74acb8026b32a2f6deea45003c5bd4e2880700c19c44bda54670ad3eff90`.
Four Dockerfile templates cover each track:

| Tasks per track | Scientific packages |
| --- | --- |
| 43: common template plus autonomous-DE input variant | NumPy 2.5.3, SciPy 1.18.1, SymPy 1.14.0, mpmath 1.3.0, Matplotlib 3.11.2, Numba 0.67.0, llvmlite 0.49.0 |
| 3 Seiberg duality tasks | Common stack plus NetworkX 3.6.1 |
| 1 four-stage DFT task | NumPy 2.5.3, SciPy 1.18.1, Matplotlib 3.11.2 only |

The DFT image installs curl and poppler-utils; the other images additionally
install git and build-essential. All preserve package inventories at
`/opt/benchmark-environment/pip-freeze.txt` and `dpkg-packages.txt`.
The agent Dockerfiles do not install Codex, code-mode-host, Node or npm.

The parallel worker's inspected `LocalPinnedCodex.install` adapter requires
Codex `0.162.0-alpha.2`, checks the two public local executable hashes, uploads
only those executables to `/usr/local/bin`, sets their execute bits and checks
`codex --version`. It does not install or upgrade scientific Python packages
or edit the official Dockerfiles. Its inspected SHA256 is
`4006c86d694a2f76bb18f7bef7f188592d51653601c6f4ff68c33d857aac0c4b`.
The pinned executable hashes in that adapter are:

- `codex`: `3b1015a94344ae22f8556b22ab86f22a2d66a436a36f493a1583088e0831efe1`
- `codex-code-mode-host`: `382d17755b1a8905b8653fc4fe8754e57819656da0bb49232cc4619f925be0dc`

This installation route avoids changing the official science stack and
requires no Node/npm overlay in the inspected adapter. Container compatibility,
authentication, effective network restrictions and actual before/after package
inventory equality belong to the separate harness smoke evidence, not to this
metadata-only audit.

No root LICENSE, LICENCE or COPYING file was present, and the README contains
no explicit license declaration. This is a packaging observation, not a legal
interpretation or permission to redistribute gated task contents.

## Reproduction and evidence boundary

Run `audit_official_metadata.py` with `--official-root`, `--harbor-root`, and
`--public-paper-pdf`. It prints JSON and does not write its inputs. The
committed `official-metadata-audit.json` records hashes of all 189 allowlisted
metadata files, six inspected Harbor source files, the public PDF, grouped
configuration values and the passing pure-method timeout checks. The release
revision comes from the parent's verified download; this worker independently
bound its findings to the listed file hashes rather than claiming to reverify
the complete gated snapshot. No official solver or grader was run.
