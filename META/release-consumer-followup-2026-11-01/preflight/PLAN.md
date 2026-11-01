# Public worker-branch acceptance preflight — execution remains pending

Reviewed source base: `9ab92ddc5895c5df0318234e5b35d7b73053e023` in the
`release-consumer-followup-2026-11-01` worktree. This is a read-only interface
and host-readiness assessment plus a proposed capture wrapper. No public clone,
push, Lean build, replay, preparation or admission was executed. The parent
reported that canonical/public main remains `4f5c5ad` and Gemini's repair
acknowledgment is pending; this preflight did not independently query remotes.

## Decision and source gate

A **published worker branch at the final repaired signed SHA** can support the
acceptance run. AGENTS.md explicitly directs workers to sign/push their own
branches; named-integrator ownership reserves main, canonical integration and
deployment. The producer/consumer bind exact commit/tree and the approved HTTPS
repository URL, not a branch called main. No inspected repository rule requires
this validation to wait for a main update. The existing private-LAN worker ref
alone is not public bootstrap evidence.

After the required fixes are reviewed and tests pass, the parent may publish
only its own `codex/...` worker ref to
`https://git.sr.ht/~thisness-us/PhysProof-alpha`, with normal hooks and signing.
Verify the fixed SHA and signer before that push, and independently verify the
anonymous public ref equals that SHA. Keep main/deployment under the existing
integrator. If that exact SHA later fast-forwards main, acceptance stays bound
to the same commit. A later merge or any new commit requires an explicit new
source binding; do not relabel the old receipt. Fast-forwarding is possible only
if main remains an ancestor of the accepted worker SHA.

`.build.yml` contains no branch filter. Whether the remote currently triggers
automatic jobs, has a paid account, or applies external branch filters is
**unknown** here. Do not claim a worker push has no CI side effect, and do not
submit a separate paid job from this plan. Local anonymous public retrieval does
not establish off-LAN retrieval or remote CI execution.

## Observed readiness and limits

- The installed Lean prefix is
  `/home/mischa/.elan/toolchains/leanprover--lean4---v4.36.0-rc2`.
  Its executable reports Lean 4.36.0-rc2 commit
  `b35cb10cf2ced51a2fd1880cfdbf75c71ab7a35a`; `elan which lean` resolves there.
  The six actual checker executables include **`nanoda_bin`**, not `nanoda`.
- Git, elan, make, C/C++ compilers, curl, zstd, rg, Python/PyYAML, Node/npm,
  bubblewrap, flock and timeout are present. Namespace probes with user/PID/net
  isolation and with `--unshare-all` exited 0 using `/usr/bin/true` only.
- `/usr/bin/chromium` is absent. Set
  `PUPPETEER_EXECUTABLE_PATH=/usr/bin/google-chrome-stable` and
  `PUPPETEER_SKIP_DOWNLOAD=true`; that binary reports Chrome 156.0.8078.47.
  This is browser presence/version evidence, not a headless smoke result.
- The observed shared guard status was `free`; a bounded executable-name
  inventory showed no Lean/Lake/checker processes. Available disk was about
  191 GB decimal (178 GiB), RAM about 36.8 GB decimal. These are observations,
  not reservations or a capacity guarantee. Recheck immediately before starting.
- The 18 selected theorem names equal the 18 contract names in order, and the
  actual contract loader accepts the schema. All 10 manifest dependency URLs
  are public HTTPS sources. Their current remote reachability and exact public
  revision availability were not queried; the anonymous bootstrap must establish
  them. The metadata-only check found no operator `.netrc`. A concrete npm
  configuration failure was found and corrected in the proposed wrapper:
  setting both userconfig and globalconfig to `/dev/null` fails with
  `double-loading config`. Userconfig `/dev/null` plus a separate fresh empty
  global config passes `npm --version` (12.2.1). Both outcomes are retained in
  `npm-config-control/`; neither installed dependencies. No remaining known
  deterministic missing-tool/schema/namespace failure was found here. Real
  builds, network/bootstrap, timeouts, integrity
  and smoke can still fail, and pending source fixes remain a reason to wait.

The guard is cooperative and defaults to a Git-common-directory lock. A fresh
clone would otherwise get its **own independent lock**. Set
`PHYSPROOF_HEAVY_LOCK_DIR=/home/mischa/projects/PhysProof/.git/physproof-coordination`
and wrap the entire producer once. `lake-build.sh`, envcheck and the selected
runner do not automatically enter this shared guard. Their local build locks
still apply. Guard worker counts are recorded as advisory configuration, not a
measured resource cap or universal process fence; residual-process limitations
remain. A free status does not authorize taking over another seat.
`LEAN_NUM_THREADS=2` is a requested Lean runtime setting, **not a verified limit
on Lake's concurrent child processes or memory**. The pinned `lake --help` and
bounded Lake source inspection exposed no documented `--jobs` limit to use.
The plan does not infer a hard capacity guarantee from this setting.

## Proposed one-shot capture wrapper

`prepare-public-attempt.py` is **not executed**. The parent must review it before
use. It writes only a new dedicated attempt directory and the documented shared
scheduler lock/receipt when actually invoked. It never pushes, writes main,
deploys, cleans reports, produces an approval, or runs the admission consumer.
It uses a full-history public clone with all advertised refs: no shallow mode,
local clone, local alternate, private fetch, sibling `.lake`, or reused cache.
The environment is constructed from an allowlist, not dumped from the shell.
Actual `HOME` is preserved unchanged. The wrapper refuses an existing `.netrc`
using file metadata only; it reads no credentials. Git global/system config and
credential helpers are disabled. npm userconfig is `/dev/null`, globalconfig is
a new empty file whose hash is retained, and bootstrap receives fresh caches.
The installed Lean toolchain remains an explicit trusted input. The script
checks the anonymous worker ref before checkout and rejects a preexisting
`.lake`, object alternates, changed RC2 pin or unreviewed dependency URL.

Example, **only after the repaired SHA is signed, tested and public**:

```sh
python3 -B META/release-consumer-followup-2026-11-01/preflight/prepare-public-attempt.py \
  --commit "$FINAL_SIGNED_SHA" \
  --branch "$PUBLIC_CODEX_BRANCH" \
  --attempt-root "$NEW_ABSOLUTE_ATTEMPT_DIRECTORY" \
  --toolchain-root /home/mischa/.elan/toolchains/leanprover--lean4---v4.36.0-rc2 \
  --heavy-lock-dir /home/mischa/projects/PhysProof/.git/physproof-coordination \
  --chrome /usr/bin/google-chrome-stable \
  --task "$ACTUAL_ACCEPTANCE_TASK_ID" \
  --workers 2 --envcheck-timeout 7200 --total-timeout 28800 --queue-timeout 1800
```

The new attempt parent must exist outside a checkout and outside `/tmp`. The
wrapper retains `clone.log`, `namespace-probe.log`, `producer.log`, scheduler
receipt and its own `capture-receipt.json`. The producer creates a new `bundle/`
beside `checkout/`; it receives no `--skip-bootstrap`. Source review/signature
validation is a prerequisite, not something this wrapper claims to authenticate.

The guard invokes exactly:

```sh
python3 -B scripts/verify-checkout.py --output "$ATTEMPT/bundle" \
  --kernel-manifest verification/selected-theorems.json --proof-evidence
```

Its order is: public Mathlib cache/npm bootstrap → normal locked full build →
fresh isolated selected-module rebuild and six checkers → statement regression
builds and source catalogue scan → compiled guard controls → all-module
declaration export → one compiled census plus status → one forced ordinary
replay → catalogue classification/integrity → offline/tooling tests → dashboard
build/syntax/glossary/browser smoke. Integrity may reuse the fingerprint-matching
replay cache; it is not a second forced replay. The default selected rebuild
and declaration-export subprocess timeout remains 7,200 seconds. The outer
28,800-second timeout is a finite budget, not a promise of completion.

The only completed preparation outcome accepted by the capture wrapper is
**raw exit 3**, `passed=true`, `overall_status=review_required`,
`publication_admitted=false`, complete successful phases and no errors. The
actual declaration exit 3 remains recorded. Do not convert it to a scientific
pass or overwrite a failed attempt. A new failure requires diagnosis before
another expensive attempt; no automatic retries are built in.

## Cleanup boundary before admission

Keep the original checkout path and its measured `.lake` tree. Admission checks
current compiled bytes and absolute ordinary-replay part paths; a tarball with
rebuild caches omitted cannot replace this checkout. Do not move the checkout,
rewrite receipt paths, regenerate the census, rebuild, or replay after capture.

The producer intentionally changes generated catalogue/reports in this disposable
clone. Before admission, review `changed_tracked_inputs` and `untracked_after`.
Source/configuration changes are a failed attempt. For each other generated
change, preserve its exact bytes and hash externally **before** restoring the
specific tracked path to the tested HEAD. Preserve newly generated untracked
files before any specifically approved removal. The runner automatically copies
only `repo_state` report paths: mixed research-state such as `.sorry-db.json`
needs explicit preservation too. An unrecognized path is not disposable merely
because it is a dotfile. Do not use blanket `git reset`, `git clean`, deletions
of `.lake`, or cleanup in a canonical/foreign checkout.

After this narrow restoration, require a clean Git status and exact HEAD byte/mode
identity. The external census/exports remain the actual measured records. Report
restoration should not change production/pin/artifact bytes; admission will check
that, including a fresh read-only fingerprint query. A dirty tree is a predictable
admission refusal, not a reason to weaken the consumer.

## Minimal explicit provenance and review

The wrapper captures `bundle/public-clone-provenance.captured.json` with
`reviewer=null`, which deliberately **cannot pass admission**. After inspecting
the clone command/environment/log and actual checkout receipt, the reviewer
creates a separate `public-clone-provenance.json` containing:

```json
{
  "schema_version": 1,
  "kind": "public-clone-provenance",
  "source_url": "https://git.sr.ht/~thisness-us/PhysProof-alpha",
  "source_commit": "<exact final SHA>",
  "source_tree": "<exact tree>",
  "checkout_receipt_sha256": "<SHA256 of bundle/receipt.json>",
  "public_only": true,
  "git_config_isolated": true,
  "private_fetch_used": false,
  "clone_log": {"path": "clone.log", "sha256": "<actual SHA256>"},
  "reviewer": "<actual reviewer after inspection>"
}
```

Then create `bundle/review.json`, schema 1, kind `proof-release-review`, with
`source_commit`, `source_tree`, `contract_report_sha256` and
`selected_manifest_sha256`. Its `evidence_sha256` dictionary must contain **exactly
these nine keys**, each bound to the final retained bytes:

| Key | Input |
|---|---|
| `kernel_receipt` | `selected-kernels/receipt.json` |
| `export` | selected export SHA-256 recorded by that kernel receipt |
| `census` | `census/.axiom-closure-census.json` |
| `pure_census` | `census/.axiom-closure-pure.json` |
| `checkout_receipt` | `receipt.json` |
| `envcheck_receipt` | `envcheck/coverage.json` |
| `envcheck_result` | `envcheck/result.txt` |
| `envcheck_log` | `ordinary-envcheck.log` |
| `public_provenance` | the reviewed `public-clone-provenance.json` |

`execution_review` must have `decision="accepted"`, a nonblank actual `reviewer`
and a reason describing inspection of this exact execution evidence. `decisions`
must contain exactly one row for every selected theorem plus every name in
`declarations/report.json` → `comparison.public_review_candidates`, without
duplicates. Each needs `name`, `decision="approved"`, `reviewer`, and a
statement-specific reason preserving hypotheses, conclusion, definitions and
physical scope. These are required eventual values, **not approvals made by this
plan**. `empirical_review.status` is `not_established` or `not_applicable`.

The standard producer does not supply a comparison baseline; it exports all
modules but initial contract decisions concern the 18 selected roots. Full
metadata coverage is not approval of every project theorem or the unresolved
mass-gap premise. If a later run adds a baseline, retain it and use
`--baseline-snapshot` when descriptor basenames collide. Failed/unknown reports,
missing declarations or violations cannot be overridden by approval text.

## Final consumer command, after actual review

Use the same checkout/toolchain and new output file outside both checkout and
bundle. Its parent must already exist. Do not execute until the preceding gates
hold:

```sh
python3 -B "$ATTEMPT/checkout/scripts/validate-proof-release.py" \
  --root "$ATTEMPT/checkout" --bundle "$ATTEMPT/bundle" \
  --toolchain-root /home/mischa/.elan/toolchains/leanprover--lean4---v4.36.0-rc2 \
  --bubblewrap /usr/bin/bwrap --manifest verification/selected-theorems.json \
  --kernel-receipt selected-kernels/receipt.json \
  --census census/.axiom-closure-census.json \
  --pure-census census/.axiom-closure-pure.json \
  --contracts declarations/report.json --review review.json --claim release \
  --checkout-receipt receipt.json --envcheck-receipt envcheck/coverage.json \
  --envcheck-result envcheck/result.txt --envcheck-log ordinary-envcheck.log \
  --public-provenance public-clone-provenance.json \
  --public-url https://git.sr.ht/~thisness-us/PhysProof-alpha \
  --output "$ATTEMPT/admission-attempt-1.json"
```

Require exit 0, `passed=true`, `claim=release`, no errors and the expected exact
commit/tree. Preserve every raw receipt, export and log, the generated-state
backups, explicit review and final checked-input inventory. This consumer checks
consistency/currentness of trusted records; it runs no new kernel and does not
authenticate reviewer identities or establish physical truth. The named
integrator still owns canonical landing, publication and final freshness.


## Optional actual memory boundary for this one attempt

A read-only follow-up found the systemd user manager available (262.1),
`DefaultMemoryAccounting=yes`, cgroup v2, and a delegated user-manager subtree
whose available controllers include `memory` and whose `cgroup.subtree_control`
enables it. No scope was created or resource limit changed during preflight.
This supports the following straightforward optional invocation, subject to the
parent's choice and capture of the live applied limits:

```sh
systemd-run --user --scope \
  --unit=physproof-acceptance-UNIQUE_ATTEMPT_ID \
  --property=MemoryAccounting=yes \
  --property=MemoryHigh=24G --property=MemoryMax=28G \
  -- python3 -B META/release-consumer-followup-2026-11-01/preflight/prepare-public-attempt.py \
  --commit "$FINAL_SIGNED_SHA" --branch "$PUBLIC_CODEX_BRANCH" \
  --attempt-root "$NEW_ABSOLUTE_ATTEMPT_DIRECTORY" \
  --toolchain-root /home/mischa/.elan/toolchains/leanprover--lean4---v4.36.0-rc2 \
  --heavy-lock-dir /home/mischa/projects/PhysProof/.git/physproof-coordination \
  --chrome /usr/bin/google-chrome-stable --task "$ACTUAL_ACCEPTANCE_TASK_ID" \
  --workers 2 --envcheck-timeout 7200 --total-timeout 28800 --queue-timeout 1800
```

The scope encloses clone/preparation and descendant processes; the shared guard
still provides cooperative serialization. This is a transient user unit, not a
global systemd setting. `MemoryHigh` applies memory pressure/reclaim; `MemoryMax`
is a cgroup memory ceiling that can cause OOM termination. It does not cap total
swap and does not guarantee this workload fits 28 GiB. An OOM or missing final
receipt is a failed/incomplete attempt, never acceptance; preserve its partial
logs and inspect the scope outcome. Do not automatically restart with a larger
limit. This preflight did not test creation of that scope or OOM behavior.

While the scope is live, retain the command, its exit and the applied properties:

```sh
systemctl --user show physproof-acceptance-UNIQUE_ATTEMPT_ID.scope \
  --property=ControlGroup --property=MemoryAccounting \
  --property=MemoryCurrent --property=MemoryPeak \
  --property=MemoryHigh --property=MemoryMax --property=Result
```

Capture the live cgroup `memory.high`/`memory.max` bytes at the reported
`ControlGroup` if proof of applied kernel limits is needed. The known numeric
values for 24G/28G are 25,769,803,776 / 30,064,771,072 bytes. Properties may no
longer be available after the transient unit is unloaded, so retain the live
observation rather than inferring enforcement from argv alone. If scope creation
is refused, record that refusal and let the parent decide whether ordinary
available-memory monitoring is sufficient; do not change user-manager/global
configuration or silently claim the cap was active.


## Scheduler/capture gate correction before execution

The original planned wrapper checked the producer's raw exit 3 and checkout
receipt but did not consume `scheduler-receipt.json`. The actual guard can retain
raw exit 3 even when descendant cleanup is incomplete, so that was insufficient
for declaring preparation complete. The revised wrapper independently requires
schema 1, exact task/head/worktree/child-command/seat/agent/resource identity,
exit code 3, `cleanup_complete=true`, `residual_pids=[]`, `timed_out=false`,
`signal=null` and `startup_error=null`. It additionally requires the expected
Linux subreaper, no subreaper/discovery error and the documented advisory-worker
fields. Missing, malformed, duplicate-key and symlink scheduler receipts fail.
The guard's expected status for a normal nonzero child exit 3 is **`failed`**;
requiring `ok` would incorrectly reject the intended review-required outcome.
The original raw producer exit is retained separately from scheduler acceptance.

A second correction delays `prepared=true` until required clone-log/provenance
capture writes and hashes have succeeded. Capture failure leaves `prepared=false`
and a failing wrapper exit while preserving the producer's actual exit 3. This
prevents a capture error from producing a contradictory ready flag.

`test-scheduler-gate.py` exercises these predicates with the actual schema from
a retained guard receipt, explicitly transformed into a **synthetic** exit-3
fixture. It mutates each required field, rejects missing/malformed files and
strict-type ambiguities, and demonstrates that the prior wrapper's real ready
expression accepted both incomplete cleanup and nonempty residuals. It also
checks successful/ineligible capture and an injected capture-write failure.
No guard child, clone or Lean process is started by these tests. A passing
predicate fixture does not establish that real process cleanup occurred.

The prior wrapper and plan are retained as
`prepare-public-attempt.before-scheduler-gate.py` and
`PLAN.before-scheduler-gate.md`; all earlier receipts remain unchanged.
`scheduler-gate-revision-receipt.json` binds this final wrapper revision, tests,
output, guard source and the documentation addendum.


## Current execution cutoff: combined candidate now required

After this bounded wrapper correction, the parent reported verified new registry
state: Gemini integration is active and
`gemini-glossary-and-massgap-2026-11-01` is submitted at
`ad365228d7a33eb8ae8b023b7b5f6b473250afae`, changing the Haag–Kastler mass-gap
definition and glossary/tests. This preflight did not review that new semantic
change. **The next actual heavy execution is deferred until the combined fixed
candidate exists and its semantic review is complete.** Do not run the prepared
example against the earlier worker SHA simply because its infrastructure is ready.

The public worker-source route remains a feasible option in general. The current
planned wrapper deliberately accepts only an own `codex/` public branch. If the
final chosen public ref is main or a Gemini branch, the branch-selector policy
needs a separately reviewed adaptation before execution; no such adaptation was
made in this correction. No main, public ref or heavy workload was changed here.
