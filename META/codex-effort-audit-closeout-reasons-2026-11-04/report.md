Closeout now reports why the strict effort audit failed. Unlogged targets, a
RED progression failure, and a RED audit error receive distinct fixed labels;
simultaneous causes remain visible. The same reason appears in the console,
the blocking event, and an explicitly overridden event. Historical events
remain unchanged.

The original audit process exit remains the sole verdict. The existing override
requires exactly `EFFORT_AUDIT_SKIP=1`; its permissions and behavior are unchanged.
A successful process follows the existing summary path. The audit implementation,
RED classification, attempt credit and statement-repair registry remain
byte-identical to the reviewed base.

The failure path captures `--strict --json` once, then renders that same result
using the unchanged `print_report`. It never reruns the audit to determine the
failure cause. Invalid JSON, unexpected shapes, unexplained nonzero status and
formatter failures retain raw diagnostics with an explicit audit/report error
label. Event reasons contain only fixed text and the original numeric exit,
not raw error strings. The bounded preview consumes its input so a large report
cannot abort the override branch through a producer SIGPIPE under `pipefail`.

Authored by Codex effort audit closeout worker on
`codex/effort-audit-closeout-reasons-2026-11-04`, from fresh fetched base
`07bbf78c1b8debc6f2efa9f7ad84ea406907233d`. Parent holds the primary claim for
the shell, new test and this META directory, and the companion claim
`codex-effort-audit-closeout-test-wiring-2026-11-04` for one Makefile recipe line.
The parent submits both claims at the same fixed tip; Gemini owns integration
and publication. No Lean source, historical record, registry, canonical report
or deployment was changed.

Validation is an actual isolated test run, not a repository closeout:

- Baseline: 14 regression methods failed 41 subcases against the unchanged
  original shell. Exact output and source snapshots are retained.
- Attempt 1: 14 focused methods passed, together with all 28 existing governance
  tests, all 23 existing workflow tests, and shell syntax.
- Attempt 2: 15 focused methods passed after adding a formatter-process-exit
  case. Shell syntax and tracked whitespace checks passed. The runtime is
  byte-identical to attempt 1; the earlier governance/workflow results remain
  bound to it and were not needlessly rerun.
- The Makefile change is exactly one invocation of the new focused test under
  `test-session`. The exact byte delta was checked. This worker did not run the
  aggregate `make test-session`.
- The new untracked test's `git diff --no-index --check` returned its normal
  difference status 1 with empty whitespace diagnostics. An evidence-assembly
  helper initially expected status 0; the original result and correction are
  recorded without changing any implementation/test verdict.

The fixtures execute the actual extracted shell gate under `set -euo pipefail`
in temporary directories, with a stub audit verdict and emitter. They reuse
the actual `print_report`/`print_summary` function source for human diagnostics.
They cover RED-only, unlogged, mixed and classifier-error failures, malformed
reports and stderr, rendering/process failure, exact override matching,
no-session and successful-audit controls, emitter failure, hostile raw strings,
and a large-report pipefail control. Existing governance fixtures separately
exercise actual audit classification/strict exits, including missing or malformed
repair registries. `execution-context.json` records the actual invoking workdir
and controlled environment from the tool invocations; the complete ambient
environment was not captured.

The existing audit's top-level early errors can return zero, and its import
fallback is unchanged. This task diagnoses nonzero outcomes; it does not redesign
audit policy. Source review, isolated tests, integration and publication remain
distinct. No real closeout, real emission, global audit rerun, build, aggregate
validation or deployment is claimed.

Full current lifecycle-route manuals were read before implementation; truncated
initial batches were reread in complete chunks. `reading-and-baseline.json`
records hashes and provenance, not a transcript-verifier certificate. The Codex
transcript format remains unverified by the existing Claude-oriented checker.

Raw logs and diffs are stored losslessly as `.gz`; `storage.json` maps the
original receipt paths to stored paths and records both hashes, byte counts and
raw whitespace statistics. Every decompressed file was verified byte-identical.
Source snapshots remain plain text. No raw output was normalized.
