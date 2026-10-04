# Session continuity UI — implementation and local verification

The live reader now connects journals, heartbeats and recorded activity through
one session selection and an explicit investigation selection. Historical source
records remain intact. This report describes local UI verification in the
isolated session-continuity worktree, not a deployment or Lean verification.

## Owned files

- `dashboard/src/html/session-continuity.js`: scoped styles, report reader,
  attribution, identity checks, follow-ups, capsules and shared controls.
- `dashboard/src/html/client-app.js`: existing live-page integration, journal
  titles, filtered collections, lenses/history/source-viewer integration and
  legacy editorial-score labeling.
- `dashboard/src/html/shell.js`: scoped style injection.
- `tests/session-continuity-rendering.js`: semantic rendering controls.
- `tests/session-continuity-browser.js`: real Worker/browser interactions.
- This report.

## Reader behavior

`/live?session=914&investigation=stone-correspondence&panel=journals&reader=1`
is directly addressable. Each parameter is optional. Changing an investigation
selects all its linked sessions; the session selector can narrow that selection.
Back/forward restores selection, expanded records and reading position. Both
selectors and native detail controls work from the keyboard.

An authored reader capsule and title precede the journal's full technical
record. The latter keeps the original prose, code and artwork behind an
expandable control. YAML frontmatter is omitted from the reading body. Titles
fall back to the loaded Markdown H1, then the source summary. Missing required
capsules for session 916 onward, historical legacy capsules and an unavailable
report have distinct notices. Conflicting capsules expose all recorded versions.

Reader focus retains a compact current-session label and exit control. Session
and investigation settings, context and pending checks collapse into native
details. Journal/heartbeat/event prose uses proportional type; code remains
monospace. The controls support light/dark themes, reduced motion and 320px
width. An inline `||` analogy is removed only when it duplicates the separately
displayed PLG text.

Activity shows explicit, bounded-inferred or unassigned session attribution.
An unclosed legacy start anchor cannot assign an unbounded history. Explicit
investigations group nonconsecutive steps; reviewed exact session/target links
are labeled separately. A reused target in an unrelated session does not merge.
Recorded target, finding, pending check and last-update time remain separate
from live-worker, proof, publication or replay claims. Decisions explicitly
assigned to another investigation are excluded; unassigned decisions from a
linked session are labeled session-level context.

Follow-ups preserve the original warning, decision or heartbeat and append the
recorded date, author, session, status and evidence. Ambiguous matches,
conflicting event identities, invalid evidence or unverified original identity
cannot affirmatively resolve an alert. The original session-915 editorial
warning and heartbeat-678 date wording remain visible beside their later
follow-ups. Historical numeric editorial scores are labeled as legacy
quantity-based samples; absent future values are not plotted as zero.

## Event identity and API boundary

The module fetches schema-version-1 `/api/session-continuity`, retaining a prior
snapshot with an explicit notice after a failed refresh. Original records remain
usable without a report. Archived events are merged with the current ring by
stable event ID, and archive payloads are preserved for display.

Archive SHA-256 values are computed once during report fetch with WebCrypto.
Canonicalization matches the backend: recursively sort object keys and exclude
only top-level `received_at` and `_identity_sha256`. Original `attribution`,
nested fields, Unicode and numeric values remain part of the fingerprint.
Archive/ring merging checks the fingerprint and the exact known server display
normalization (message/target limits and hypothesis promotion). Different
originals remain conflicting even when truncation produces the same display.
If hashing or a fingerprint is unavailable, normalized matches are labeled
identity-unverified and cannot resolve an alert. This does not convert record
identity into scientific verification.

Safe public evidence paths follow the producer's path contract; traversal,
hidden paths and unsafe URLs are rejected. Lean evidence opens the existing
rich source viewer, preserving the selected session when it closes. Other
repository evidence links to the report's source revision.

## Validation

The focused renderer suite first failed on the new missing hash helper, then
passed after implementation. It checks bounded attribution, nonconsecutive
grouping, valid reserved-property IDs such as `constructor`, immutable dated
follow-ups, ambiguous/conflicting matches, missing evidence, distinct missing
capsule states, investigation-scoped decisions, safe evidence paths, PLG
deduplication and original-payload identity controls. Identity controls cover
emitter-style attribution, absent legacy attribution, nested `received_at`,
Unicode, a fractional progress value and conflicting hidden suffixes.

Final local commands, using bundled Node 24, completed successfully:

```text
node tests/session-continuity-rendering.js
PASS session continuity rendering: attribution bounds, linked investigations,
immutable followups, evidence controls, journal reading, PLG deduplication

npm --prefix dashboard run build
atlas-gloss-gen: 36 entries
atlas client: 243692 chars, hash e2f71063df88

node tests/session-continuity-browser.js
PASS session continuity browser: direct link, three coordinated collections,
history, linked investigations, original warnings/heartbeat + dated followup,
lenses, reader focus, keyboard, 320/390/1440 dark/light, reduced motion,
failed/legacy records

git diff --check
(no errors)
```

The browser suite serves the actual Worker and assembled UI with controlled API
fixtures, original session-913–915 journals and original heartbeat text. It
asserts visible collection changes, authored collapsed headers, rich source
content, query preservation, lenses, keyboard controls, phone selectors,
overflow, errors and request-loop bounds. It builds a temporary continuity
report if the generated report is absent, so a clean clone can run with the
authored records, Python, dashboard/test dependencies and Chrome installed.
Optional external fonts/scripts are isolated; source syntax highlighting falls
back to readable plain code in the test.

Screenshots were saved under `/tmp/physproof-session-continuity/`. The final
`reader-320-light.png` was visually inspected: no horizontal overflow, compact
collapsed focus controls, readable title and opening outcome on the first
screen. Desktop and phone dark/light states also passed browser geometry checks.

Root owns the full regression umbrella, independent review, canonical
integration, publication and release receipts. No deployment is asserted here.
