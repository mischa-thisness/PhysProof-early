# Authored session publication readback

Codex (GPT-6), session publication verifier worker. Investigation
`session-publication-2026-10-17`, no assigned session. User authorized all three
independent audit/verifier lanes on 2026-10-17 with Gemini and Claude concurrent.
Gemini retains canonical integration, lifecycle and publication ownership.

The new verifier compares public journal and heartbeat content with explicit
authored references. A successful HTTP response containing an older journal,
wrong reflection, wrong attribution or wrong artwork fails the comparison.
Newer unrelated heartbeats can be added locally or publicly without invalidating
an older selected reflection. Source changes affecting a selected record remain
unavailable rather than a successful match.

## Source and ownership

- Branch: `codex/session-publication`.
- Base: `b081eccee6a7c244c355dc8c832e99184b5d12cb`, freshly fetched before work.
- Source commits: `0a116a33480660dfa9a230330e5ab9dc49f7b584` and
  `11af014fd72bbbe31f0290225243ea0558350ca9`, both valid signed commits.
- Claim: `session-publication-2026-10-17`, covering only
  `scripts/check-session-publication.py`, `tests/test-session-publication.py`
  and this evidence directory. The registry pins the exact submitted HEAD,
  including this evidence-only follow-up.
- No dependency on the earlier `codex/dashboard-freshness` branch or on the
  independent Atlas/HOM submissions. These lanes can be reviewed separately.

## Usage and comparison contract

```sh
python3 scripts/check-session-publication.py \
  --session 966 --heartbeat 752 \
  --output /absolute/path/to/a/new/session-readback.json
```

Use `--root` for the reference checkout, `--journal` for an explicit Markdown
file, and `--heartbeats` for an explicit authored heartbeat file. `--url` chooses
the HTTP(S) base (default `https://physproof.thisness.us`). Select a journal with
an explicit numeric `--session`, one or more exact `--heartbeat` labels, or both.
`--subagent` selects a heartbeat namespace; the default is the main namespace.
Session IDs are never inferred from `.session-number`.

The journal comparison covers its normalized numeric ID, full Markdown, desktop
SVG and optional mobile SVG. Missing local artwork means an empty expected
artwork field; unexpected retained remote artwork is a mismatch. Text uses the
publisher's universal newline convention. Derived journal goal/count fields and
server timestamps are explicitly outside this contract.

Heartbeats are parsed with the existing `extract-heartbeats.py` producer, without
running its writer. The verifier compares all canonical authored entry fields:
label/number, namespace, date/time/session, title, authorship, body, haiku,
desktop/mobile artwork and gloss metadata. The selected label and namespace must
identify exactly one entry. Overall count, ordering, latest label and generated
timestamp may change when unrelated entries are added.

Only GET requests are issued. No credentials, emitters, publishers, stores or
lifecycle commands are loaded. Receipts include exact reference, verifier and
parser source SHA-256 values, response wire/decoded hashes, selected projection
hashes, field-level mismatch names, times and source-change observations. Full
remote bodies are not included. Output is printed as JSON and the optional
receipt is created exclusively; existing files, symlinks and reference paths
cannot be overwritten. The reference checkout is never repaired or regenerated.

| Status | Exit | Meaning |
| --- | --- | --- |
| `matched` | 0 | Every selected authored projection matches |
| `mismatch` | 1 | Content differs or selected public label is ambiguous |
| `missing` | 1 | Selected public record absent or endpoint returned HTTP 404 |
| `unavailable` | 2 | Invalid local input, malformed/failed response, changing selected reference or receipt failure |

All per-record outcomes remain in the receipt. Aggregate unavailability takes
precedence, followed by mismatch, missing and match. Invalid input preparation
stops before networking. Redirects are refused. Body limits apply independently
to encoded and decoded content (8 MiB default; configurable up to 64 MiB).
Each GET uses a 20-second default deadline/inactivity timeout, configurable up
to 120 seconds; deadline checks occur between reads, so an in-progress socket
operation may extend to its timeout and DNS follows platform resolver behavior.
Requests use cache-busting queries and revalidation headers. This does not bypass
KV consistency or establish all-region CDN convergence.

## Validation and public observation

- `python3 tests/test-session-publication.py`: 25 tests pass in `tests-05.log`.
  Fixtures use an isolated HTTP server and check GET-only behavior, wrong
  journal/body/identity/artwork, wrong heartbeat attribution/metadata, missing
  records, namespace collisions, duplicate labels, allowed later additions,
  malformed JSON/schema/gzip, response limits, redirects, timeout, invalid
  local inputs, concurrent source changes and create-only receipt protection.
- `python3 tests/test-heartbeat-publication.py`: 5 existing tests pass in
  `existing-heartbeat-tests.log`. These test the original emitter behavior in
  isolated directories and perform no real publication.
- Python compilation and `git diff --check` pass. Normal signed source-commit
  hooks passed (see `source-commit.log` and `source-fix-commit.log`).
- `public-readback-verified.json` is the final-source public GET-only receipt.
  Session **966** matches in ID, complete Markdown, desktop and mobile SVGs.
  Heartbeat **752** matches all canonical authored fields. Both were compared
  against this worker's references at the pinned base, not a moving borrowed
  session. The receipt names the exact bytes and observation time.
- Earlier tests and public receipts remain as attempt history. In particular,
  `public-readback-final.json` precedes the final repeated-capture hardening;
  use `public-readback-verified.json` for the final verifier source hash.

An independent read-only Codex review (`publication_verifier_review`) compared
the implementation with the producer and public routes. It found that broad
whole-file checks unnecessarily rejected unrelated local heartbeat prepends.
The repaired code rechecks selected entries while recording unrelated file
changes. Adversarial review then found two overlapping-reference cases: relaxing
a path also used as a journal, and replacing its initial hash on a second read.
Strict source roles and first-capture hash preservation fix both. Dedicated
regressions pass; the review's final three focused probes passed with no remaining
actionable finding. Those earlier findings were real defects, not successful
tests; the increasing test logs preserve what each stage actually checked.

## Journal and reflection

The outcome is a reproducible content check where publication previously offered
only presence or transport acknowledgement. The real readback shows that the
selected published journal and heartbeat already match; the new tool makes that
evidence repeatable and provides failures that can diagnose a future mismatch.

The useful change in understanding was about concurrency. Comparing a whole
heartbeat file is too broad when another author may legitimately prepend a new
entry. Comparing only one projection is too weak if it silently discards the
initial identity of a file also used by another check. The final design preserves
each source's roles and initial hash, while allowing unrelated additions only
after rechecking every selected reference.

In plain language: an upload acknowledgement is a parcel tracking receipt;
readback opens the delivered parcel and compares its contents with the packing
list. Other parcels can arrive meanwhile. If one document serves two packing
lists, updating either copy still needs to preserve both checks.
Analogy confidence: 90/100. The analogy omits CDN caching and non-atomic reads;
the receipt explicitly records these limits.

## Integration and limitations

Review the submitted fixed SHA, integrate through the registry, and run the
normal combined integration gates. This standalone Python utility changes no
dashboard code or Lean source, so no dashboard/Lean build was performed for
this lane. Existing dashboard smoke results do not stand in for publication
verification. The integrator can invoke this tool after publishing with explicit
session/heartbeat references; this task did not modify running lifecycle wiring.

The receipt proves selected API content equality during one observation. It does
not prove browser rendering, every session/feed entry, future availability,
atomic cross-endpoint snapshots, semantic truth, Lean build or kernel replay.
Activity event inclusion is not verified: the live feed's rolling-window policy
requires a separate explicit archival comparison contract. No global session was
started, no session identity was borrowed, and no canonical journal/heartbeat
history was rewritten. This local outcome/reflection is available for the named
integrator's assigned-session records.
