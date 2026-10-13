# Transcript format classification repair

This additive investigation starts at reviewed dependency
`5f0ffba901c0f819bd2577d087e9664c01455af8`, which contains the audited dispatch
hook and its tests pending integration. It uses its own worktree and branch
`codex/docs-transcript-classification`, with registry task
`docs-transcript-classification-2026-10-13`. The frozen session-process audit
claims and evidence remain unchanged. No session identity was borrowed and no
global lifecycle, deployment, ingestion marker or statistics emitter ran.

## Problem and resulting behavior

The verifier treated existing unsupported Codex transcripts and empty or unknown
files as supported sessions with zero reads. Non-object JSON could raise a
traceback. It now classifies structured top-level envelopes before scanning
coverage. Codex, mixed Claude/Codex, empty, wholly unknown, and invalid records
return structured `undetermined` with exit 2 and no awarded read count. The
existing hook intentionally allows that uncertainty with an explicit UNVERIFIED
advisory. This repairs classification; it does not establish Codex reading
coverage or stronger enforcement.

Positively recognized Claude text-only and Bash-only messages still return
`incomplete`, exit 1, with zero reads. Supported full reads, partial reads,
complete tiling and token-cap truncation retain their existing outcomes. A
contradictory message role or malformed Read input yields uncertainty. Quoted or
nested JSON and shell commands are never interpreted as reads or provider
identity. Deeply nested invalid JSON yields a structured verdict.

Claude transcripts contain surrounding metadata. A bounded metadata-only
inspection of one project transcript (317 records, 2,000,613 bytes inspected)
observed assistant, user, attachment, system, queue-operation,
file-history-snapshot, atis-latch and last-prompt record types. To preserve this
compatibility, surrounding object metadata does not invalidate supported Claude
messages. Metadata alone does not identify a supported transcript; explicit
Codex envelopes still make a mixed transcript unsupported. This is a narrow
format classifier, not an exhaustive schema implementation.

Independent review also reproduced a coverage defect: an unknown metadata
object containing a truncation notice could overwrite a genuine partial span
with a full-file span. The scanner now consumes such notices only from the
supported top-level `attachment` envelope. This changes envelope recognition,
not line-range or delivery semantics.

## Validation and review

`validation.json` binds these checks to SHA-256 hashes of the three changed
source/test files; `validation.log` contains their output. All passed:

- `python3 scripts/verify-docs-read.py --self-test`: 20 controls, including
  format uncertainty, honest supported zero-read failure, metadata expansion,
  full reads, partial reads, truncation and tiling. Existing `make test` already
  runs this self-test; no Makefile change is required.
- `python3 tests/test-docs-transcript-classification.py -v`: 8 methods with
  multiple subtests invoking the actual CLI and actual hook in disposable
  isolated fixtures. Stats flags remain fixture-local.
- `python3 tests/test-briefing-dispatch.py`: all 15 existing cases pass.
- `git diff --check`: passes.

`negative-controls.json` and its log show that the new Codex controls fail on the
frozen verifier (5 assertion failures), and that removing the attachment-envelope
filter makes the metadata expansion control fail (1 assertion failure). Both
are expected negative controls in disposable directories, with no errors.

The governance reviewer independently ran the final 8 CLI/hook methods, 20
self-tests and 15 dispatch tests, plus metadata notice, valid tiling and wrong
role controls. The parent relayed a passing review bound to the same three
source hashes in `validation.json`. The earlier parent pass preceded the
attachment filter and is superseded by this final source-bound review.

`actual-rollout-classification.json` records only envelope counters and verdict
metadata from three explicitly named existing Codex harness rollouts. Each
returns incomplete/exit 1/read 0 under frozen base `5f0ffba`; this candidate
returns Codex/undetermined/exit 2 without read credit. Raw transcript payloads
were neither copied nor authored. These observations are not reading receipts;
live record counts can change as those sessions append.

## Preserved limits and handoff

The existing coverage model uses Claude Read requests, requested line ranges,
and special truncation notices. It does not independently authenticate every
tool-result delivery or success. No new parser infers coverage from Codex exec
input, output text, shell commands, summaries or translated transcripts.

Default discovery still chooses the newest Claude transcript for this checkout
and remains advisory across concurrent seats. Runtime callers should supply
their actual transcript path. The ingestion marker's current advisory discovery
and its timestamp do not certify reading. This limitation is now explicit in
`docs/DOCUMENTATION-CONTRACT.md`. Hook availability is not evidence that the
Codex harness adopted a Claude hook.

Only the verifier, documentation contract, new standalone test and this evidence
directory are in scope. The designated integrator owns combined checks,
integration, canonical regeneration and the authorized real lifecycle. No Lean,
scientific statements, product dashboard sources or generated glossary outputs
were changed by this additive repair.
